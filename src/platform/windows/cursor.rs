use super::super::{CursorData, ResultType};
use hbb_common::{anyhow::anyhow, bail};
use std::{io, mem, ptr::null_mut};
use winapi::{
    shared::{minwindef::FALSE, windef::*},
    um::{wingdi::*, winuser::*},
};

pub fn get_cursor_data(handle: u64) -> ResultType<CursorData> {
    let icon = IconBitmaps::get(handle as HICON)?;
    let mask = bitmap_info(icon.0.hbmMask)?;
    let monochrome = icon.0.hbmColor.is_null();
    let (width, height) = if monochrome {
        // GetIconInfo stacks the XOR plane below the AND plane for monochrome cursors.
        if mask.bmHeight % 2 != 0 {
            bail!("Invalid monochrome cursor mask height");
        }
        (mask.bmWidth, mask.bmHeight / 2)
    } else {
        let color = bitmap_info(icon.0.hbmColor)?;
        if (color.bmWidth, color.bmHeight) != (mask.bmWidth, mask.bmHeight) {
            bail!("Cursor color and mask dimensions differ");
        }
        (color.bmWidth, color.bmHeight)
    };
    if width <= 0
        || height <= 0
        || icon.0.xHotspot >= width as u32
        || icon.0.yHotspot >= height as u32
    {
        bail!("Invalid cursor dimensions or hotspot");
    }
    let dc = ScreenDc::acquire()?;
    let mut pixels = if monochrome {
        pixel_buffer(width as usize, height as usize)?
    } else {
        color_pixels(dc.0, icon.0.hbmColor, width, height)?
    };

    let (mut width, mut height) = (width as usize, height as usize);
    let (mut hotx, mut hoty) = (icon.0.xHotspot, icon.0.yHotspot);
    if !pixels.chunks_exact(4).any(|pixel| pixel[3] != 0) {
        let mask = CursorMask::read(dc.0, icon.0.hbmMask, mask.bmWidth, mask.bmHeight)?;
        if apply_mask(&mut pixels, &mask, width, height, monochrome) {
            pixels = with_outline(&pixels, width, height)?;
            width += 2;
            height += 2;
            hotx += 1;
            hoty += 1;
        }
    }

    Ok(CursorData {
        id: handle,
        colors: pixels.into(),
        hotx: hotx as _,
        hoty: hoty as _,
        width: width as _,
        height: height as _,
        ..Default::default()
    })
}

struct IconBitmaps(ICONINFO);

impl IconBitmaps {
    fn get(handle: HICON) -> ResultType<Self> {
        let mut info: ICONINFO = unsafe { mem::zeroed() };
        if unsafe { GetIconInfo(handle, &mut info) } == FALSE {
            return Err(io::Error::last_os_error().into());
        }
        Ok(Self(info))
    }
}

impl Drop for IconBitmaps {
    fn drop(&mut self) {
        for bitmap in [self.0.hbmColor, self.0.hbmMask] {
            if !bitmap.is_null() {
                unsafe { DeleteObject(bitmap as _) };
            }
        }
    }
}

struct ScreenDc(HDC);

impl ScreenDc {
    fn acquire() -> ResultType<Self> {
        let dc = unsafe { GetDC(null_mut()) };
        if dc.is_null() {
            return Err(io::Error::last_os_error().into());
        }
        Ok(Self(dc))
    }
}

impl Drop for ScreenDc {
    fn drop(&mut self) {
        unsafe { ReleaseDC(null_mut(), self.0) };
    }
}

fn bitmap_info(handle: HBITMAP) -> ResultType<BITMAP> {
    let mut info: BITMAP = unsafe { mem::zeroed() };
    let size = mem::size_of::<BITMAP>() as i32;
    if unsafe { GetObjectW(handle as _, size, (&mut info as *mut BITMAP).cast()) } != size {
        return Err(io::Error::last_os_error().into());
    }
    Ok(info)
}

fn zero_bytes(length: usize) -> ResultType<Vec<u8>> {
    let mut bytes = Vec::new();
    bytes.try_reserve_exact(length)?;
    bytes.resize(length, 0);
    Ok(bytes)
}

fn pixel_buffer(width: usize, height: usize) -> ResultType<Vec<u8>> {
    let length = width
        .checked_mul(height)
        .and_then(|pixels| pixels.checked_mul(4))
        .ok_or_else(|| anyhow!("Cursor dimensions overflow"))?;
    zero_bytes(length)
}

fn color_pixels(dc: HDC, bitmap: HBITMAP, width: i32, height: i32) -> ResultType<Vec<u8>> {
    // Request a top-down DIB with explicit RGBA channels. BI_RGB leaves the fourth byte unused.
    let mut format: BITMAPV5HEADER = unsafe { mem::zeroed() };
    format.bV5Size = mem::size_of::<BITMAPV5HEADER>() as u32;
    format.bV5Width = width;
    format.bV5Height = -height;
    format.bV5Planes = 1;
    format.bV5BitCount = 32;
    format.bV5Compression = BI_BITFIELDS;
    format.bV5RedMask = 0x00ff_0000;
    format.bV5GreenMask = 0x0000_ff00;
    format.bV5BlueMask = 0x0000_00ff;
    format.bV5AlphaMask = 0xff00_0000;
    let mut pixels = pixel_buffer(width as usize, height as usize)?;
    read_scanlines(
        dc,
        bitmap,
        height,
        &mut pixels,
        (&mut format as *mut BITMAPV5HEADER).cast(),
    )?;
    let channels = [format.bV5RedMask, format.bV5GreenMask, format.bV5BlueMask];
    let mut indices = [0; 3];
    let mut used = 0;
    for (index, mask) in indices.iter_mut().zip(channels) {
        let shift = mask.trailing_zeros();
        if shift >= 32 || shift % 8 != 0 || mask >> shift != 0xff || used & mask != 0 {
            bail!("Unsupported cursor color channels");
        }
        *index = (shift / 8) as usize;
        used |= mask;
    }
    let alpha = ((!used).trailing_zeros() / 8) as usize;
    for pixel in pixels.chunks_exact_mut(4) {
        let rgba = [
            pixel[indices[0]],
            pixel[indices[1]],
            pixel[indices[2]],
            pixel[alpha],
        ];
        pixel.copy_from_slice(&rgba);
    }
    Ok(pixels)
}

fn read_scanlines(
    dc: HDC,
    bitmap: HBITMAP,
    height: i32,
    dest: &mut [u8],
    format: *mut BITMAPINFO,
) -> ResultType<()> {
    let lines = unsafe {
        GetDIBits(
            dc,
            bitmap,
            0,
            height as u32,
            dest.as_mut_ptr().cast(),
            format,
            DIB_RGB_COLORS,
        )
    };
    if lines != height {
        bail!("GDI returned {lines} of {height} cursor scanlines");
    }
    Ok(())
}

#[repr(C)]
struct MaskFormat {
    header: BITMAPINFOHEADER,
    palette: [RGBQUAD; 2],
}

struct CursorMask {
    bytes: Vec<u8>,
    stride: usize,
}

impl CursorMask {
    fn read(dc: HDC, bitmap: HBITMAP, width: i32, height: i32) -> ResultType<Self> {
        let stride = (width as usize).div_ceil(32) * 4;
        let size = stride
            .checked_mul(height as usize)
            .ok_or_else(|| anyhow!("Cursor mask dimensions overflow"))?;
        let mut bytes = zero_bytes(size)?;
        let mut format: MaskFormat = unsafe { mem::zeroed() };
        format.header.biSize = mem::size_of::<BITMAPINFOHEADER>() as u32;
        format.header.biWidth = width;
        format.header.biHeight = -height;
        format.header.biPlanes = 1;
        format.header.biBitCount = 1;
        format.palette[1] = RGBQUAD {
            rgbBlue: 255,
            rgbGreen: 255,
            rgbRed: 255,
            rgbReserved: 0,
        };
        read_scanlines(
            dc,
            bitmap,
            height,
            &mut bytes,
            (&mut format as *mut MaskFormat).cast(),
        )?;
        Ok(Self { bytes, stride })
    }

    fn bit(&self, x: usize, y: usize) -> bool {
        self.bytes[y * self.stride + x / 8] & (0x80 >> (x % 8)) != 0
    }
}

fn apply_mask(
    pixels: &mut [u8],
    mask: &CursorMask,
    width: usize,
    height: usize,
    monochrome: bool,
) -> bool {
    let mut needs_outline = !monochrome;
    for (index, pixel) in pixels.chunks_exact_mut(4).enumerate() {
        let (x, y) = (index % width, index / width);
        if monochrome && mask.bit(x, y + height) {
            pixel[..3].fill(255);
        }
        let keep_background = mask.bit(x, y);
        if keep_background {
            // An AND bit with a non-zero XOR value modifies the background. Approximate it
            // with black and an outline because the wire format only has RGBA pixels.
            let modifies_background = pixel[..3].iter().any(|&value| value != 0);
            pixel.fill(0);
            pixel[3] = if modifies_background { 255 } else { 0 };
            needs_outline |= modifies_background;
        } else {
            pixel[3] = 255;
        }
    }
    needs_outline
}

fn with_outline(pixels: &[u8], width: usize, height: usize) -> ResultType<Vec<u8>> {
    let mut outlined = pixel_buffer(width + 2, height + 2)?;
    let stride = (width + 2) * 4;
    for (y, row) in outlined.chunks_exact_mut(stride).enumerate() {
        for (x, dest) in row.chunks_exact_mut(4).enumerate() {
            if (1..=width).contains(&x) && (1..=height).contains(&y) {
                let offset = ((y - 1) * width + x - 1) * 4;
                let source = &pixels[offset..offset + 4];
                if source[3] != 0 {
                    dest.copy_from_slice(source);
                    continue;
                }
            }
            let visible_neighbor = (y.saturating_sub(2)..=y.min(height - 1)).any(|row| {
                (x.saturating_sub(2)..=x.min(width - 1))
                    .any(|col| pixels[(row * width + col) * 4 + 3] != 0)
            });
            if visible_neighbor {
                dest.fill(255);
            }
        }
    }
    Ok(outlined)
}

#[cfg(test)]
mod tests {
    use super::*;

    struct TestCursor(HCURSOR);

    impl TestCursor {
        fn pixels(&self) -> CursorData {
            assert!(!self.0.is_null(), "{}", io::Error::last_os_error());
            super::get_cursor_data(self.0 as u64).unwrap()
        }
    }

    impl Drop for TestCursor {
        fn drop(&mut self) {
            if !self.0.is_null() {
                unsafe { DestroyCursor(self.0) };
            }
        }
    }

    fn pixel(data: &CursorData, x: usize, y: usize) -> &[u8] {
        let index = (y * data.width as usize + x) * 4;
        &data.colors[index..index + 4]
    }

    #[test]
    fn monochrome_cursor_retains_orientation_and_approximates_inverted_pixels() {
        const WIDTH: usize = 16;
        const HEIGHT: usize = 24;
        let mut and = [0xffu8; WIDTH * HEIGHT / 8];
        let mut xor = [0u8; WIDTH * HEIGHT / 8];
        let row = 3 * WIDTH / 8;
        // Black at x=0, white at x=1, inverted at x=2, transparent from x=3.
        and[row] = 0b0011_1111;
        xor[row] = 0b0110_0000;
        let cursor = TestCursor(unsafe {
            CreateCursor(
                null_mut(),
                7,
                9,
                WIDTH as _,
                HEIGHT as _,
                and.as_ptr().cast(),
                xor.as_ptr().cast(),
            )
        });
        let data = cursor.pixels();
        assert_eq!((data.width, data.height), (18, 26));
        assert_eq!((data.hotx, data.hoty), (8, 10));
        assert_eq!(pixel(&data, 1, 4), [0, 0, 0, 255]);
        assert_eq!(pixel(&data, 2, 4), [255; 4]);
        assert_eq!(pixel(&data, 3, 4), [0, 0, 0, 255]);
        assert_eq!(pixel(&data, 4, 4), [255; 4]);
        assert_eq!(pixel(&data, 5, 4), [0; 4]);
        assert_eq!(pixel(&data, 2, 22), [0; 4]);
    }

    #[test]
    fn color_cursor_preserves_alpha_channels_and_hotspot() {
        const WIDTH: usize = 16;
        const HEIGHT: usize = 20;
        let mut format: BITMAPINFO = unsafe { mem::zeroed() };
        format.bmiHeader.biSize = mem::size_of::<BITMAPINFOHEADER>() as u32;
        format.bmiHeader.biWidth = WIDTH as i32;
        format.bmiHeader.biHeight = -(HEIGHT as i32);
        format.bmiHeader.biPlanes = 1;
        format.bmiHeader.biBitCount = 32;
        let mut data = null_mut();
        let dc = ScreenDc::acquire().unwrap();
        let bitmaps = IconBitmaps(ICONINFO {
            fIcon: FALSE,
            xHotspot: 2,
            yHotspot: 9,
            hbmMask: unsafe {
                CreateBitmap(
                    WIDTH as _,
                    HEIGHT as _,
                    1,
                    1,
                    [0u8; WIDTH * HEIGHT / 8].as_ptr().cast(),
                )
            },
            hbmColor: unsafe {
                CreateDIBSection(dc.0, &format, DIB_RGB_COLORS, &mut data, null_mut(), 0)
            },
        });
        assert!(!bitmaps.0.hbmMask.is_null() && !bitmaps.0.hbmColor.is_null() && !data.is_null());
        let pixels =
            unsafe { std::slice::from_raw_parts_mut(data.cast::<u8>(), WIDTH * HEIGHT * 4) };
        pixels.fill(0);
        let offset = (4 * WIDTH + 3) * 4;
        pixels[offset..offset + 4].copy_from_slice(&[17, 38, 97, 151]);
        let mut info = bitmaps.0;
        let cursor = TestCursor(unsafe { CreateIconIndirect(&mut info) });
        let data = cursor.pixels();
        assert_eq!((data.width, data.height), (16, 20));
        assert_eq!((data.hotx, data.hoty), (2, 9));
        assert_eq!(pixel(&data, 3, 4), [97, 38, 17, 151]);
        assert_eq!(pixel(&data, 3, 15), [0; 4]);
    }
}
