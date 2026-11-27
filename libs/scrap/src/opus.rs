//! Float PCM codec used by the capture worker and playback session.
use hbb_common::{
    anyhow::{anyhow, ensure},
    ResultType,
};
use std::{convert::TryFrom, ffi::CStr, ptr::NonNull};

#[allow(non_camel_case_types, non_upper_case_globals, dead_code)]
mod ffi {
    include!(concat!(env!("OUT_DIR"), "/opus_ffi.rs"));
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Channels {
    Mono = 1,
    Stereo = 2,
}

fn check(status: i32) -> ResultType<usize> {
    if status < 0 {
        // libopus returns a static NUL-terminated message for each error code.
        let message = unsafe { CStr::from_ptr(ffi::opus_strerror(status)) };
        return Err(anyhow!(
            "Opus error {} ({status})",
            message.to_string_lossy()
        ));
    }
    Ok(status as usize)
}

pub struct Encoder {
    handle: NonNull<ffi::OpusEncoder>,
    channels: Channels,
}

// The encoder owns its codec state. Encoding requires exclusive access.
unsafe impl Send for Encoder {}

impl Encoder {
    pub fn new(sample_rate: u32, channels: Channels) -> ResultType<Self> {
        let mut status = 0;
        let handle = unsafe {
            ffi::opus_encoder_create(
                i32::try_from(sample_rate)?,
                channels as i32,
                ffi::OPUS_APPLICATION_RESTRICTED_LOWDELAY as i32,
                &mut status,
            )
        };
        check(status)?;
        Ok(Self {
            handle: NonNull::new(handle).ok_or_else(|| anyhow!("missing Opus encoder"))?,
            channels,
        })
    }

    pub fn encode_vec_float(&mut self, pcm: &[f32], max_bytes: usize) -> ResultType<Vec<u8>> {
        let channels = self.channels as usize;
        ensure!(pcm.len() % channels == 0, "incomplete Opus PCM frame");
        let frames = i32::try_from(pcm.len() / channels)?;
        let capacity = i32::try_from(max_bytes)?;
        let mut packet = vec![0; max_bytes];
        let written = unsafe {
            ffi::opus_encode_float(
                self.handle.as_ptr(),
                pcm.as_ptr(),
                frames,
                packet.as_mut_ptr(),
                capacity,
            )
        };
        packet.truncate(check(written)?);
        Ok(packet)
    }
}

impl Drop for Encoder {
    fn drop(&mut self) {
        unsafe { ffi::opus_encoder_destroy(self.handle.as_ptr()) }
    }
}

pub struct Decoder {
    handle: NonNull<ffi::OpusDecoder>,
    channels: Channels,
}

// Playback can move to a different thread between calls. Each call borrows it exclusively.
unsafe impl Send for Decoder {}

impl Decoder {
    pub fn new(sample_rate: u32, channels: Channels) -> ResultType<Self> {
        let mut status = 0;
        let handle = unsafe {
            ffi::opus_decoder_create(i32::try_from(sample_rate)?, channels as i32, &mut status)
        };
        check(status)?;
        Ok(Self {
            handle: NonNull::new(handle).ok_or_else(|| anyhow!("missing Opus decoder"))?,
            channels,
        })
    }

    pub fn decode_float(&mut self, packet: &[u8], pcm: &mut [f32], fec: bool) -> ResultType<usize> {
        let frames = i32::try_from(pcm.len() / self.channels as usize)?;
        let size = i32::try_from(packet.len())?;
        // Opus uses a null packet for packet loss concealment.
        let data = if packet.is_empty() {
            std::ptr::null()
        } else {
            packet.as_ptr()
        };
        let decoded = unsafe {
            ffi::opus_decode_float(
                self.handle.as_ptr(),
                data,
                size,
                pcm.as_mut_ptr(),
                frames,
                i32::from(fec),
            )
        };
        check(decoded)
    }
}

impl Drop for Decoder {
    fn drop(&mut self) {
        unsafe { ffi::opus_decoder_destroy(self.handle.as_ptr()) }
    }
}
