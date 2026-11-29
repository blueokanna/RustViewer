use hbb_common::log;
use std::{
    cell::RefCell,
    io, mem,
    sync::Mutex,
    time::{Duration, Instant},
};
use winapi::{
    shared::{
        minwindef::{DWORD, FALSE},
        windef::HDESK,
        winerror::ERROR_INSUFFICIENT_BUFFER,
    },
    um::{processthreadsapi::GetCurrentThreadId, winnt::GENERIC_WRITE, winuser::*},
};

const ATTACH_ACCESS: DWORD = DESKTOP_READOBJECTS
    | DESKTOP_WRITEOBJECTS
    | DESKTOP_ENUMERATE
    | DESKTOP_CREATEWINDOW
    | DESKTOP_CREATEMENU
    | DESKTOP_HOOKCONTROL
    | DESKTOP_SWITCHDESKTOP
    | GENERIC_WRITE;

thread_local! {
    static INPUT_BINDING: RefCell<Option<InputBinding>> = const { RefCell::new(None) };
}

static LAST_ERROR_LOG: Mutex<Option<Instant>> = Mutex::new(None);

pub fn desktop_changed() -> bool {
    let check = || {
        let input = DesktopHandle::input(DESKTOP_READOBJECTS)?;
        different_desktops(thread_desktop()?, input.0)
    };
    check().unwrap_or(true)
}

pub fn try_change_desktop() -> bool {
    match attach_input_desktop() {
        Ok(true) => {
            log::info!("Desktop switched");
            true
        }
        Ok(false) => false,
        Err(error) => {
            let mut last = LAST_ERROR_LOG.lock().unwrap();
            let now = Instant::now();
            if last.is_none_or(|last| now.duration_since(last) >= Duration::from_secs(3)) {
                log::error!("Failed to switch desktop: {error}");
                *last = Some(now);
            }
            false
        }
    }
}

fn attach_input_desktop() -> io::Result<bool> {
    let current = thread_desktop()?;
    let input = DesktopHandle::input(ATTACH_ACCESS)?;
    if !different_desktops(current, input.0)? {
        return Ok(false);
    }

    INPUT_BINDING.with(|binding| {
        if unsafe { SetThreadDesktop(input.0) } == FALSE {
            return Err(io::Error::last_os_error());
        }
        let mut binding = binding.borrow_mut();
        match binding.as_mut() {
            Some(binding) => binding.input = input,
            None => {
                *binding = Some(InputBinding {
                    original: current,
                    input,
                })
            }
        }
        Ok(true)
    })
}

fn thread_desktop() -> io::Result<HDESK> {
    let desktop = unsafe { GetThreadDesktop(GetCurrentThreadId()) };
    if desktop.is_null() {
        return Err(io::Error::last_os_error());
    }
    Ok(desktop)
}

fn different_desktops(current: HDESK, input: HDESK) -> io::Result<bool> {
    if current == input {
        return Ok(false);
    }

    // Both desktops belong to the process window station.
    let mut current_name = [0; 256];
    let mut input_name = [0; 256];
    Ok(desktop_name(current, &mut current_name)? != desktop_name(input, &mut input_name)?)
}

fn desktop_name<'a>(
    desktop: HDESK,
    buffer: &'a mut [u16],
) -> io::Result<std::borrow::Cow<'a, [u16]>> {
    fn read(desktop: HDESK, buffer: &mut [u16], bytes: &mut DWORD) -> io::Result<()> {
        if unsafe {
            GetUserObjectInformationW(
                desktop.cast(),
                UOI_NAME as i32,
                buffer.as_mut_ptr().cast(),
                mem::size_of_val(buffer) as DWORD,
                bytes,
            )
        } == FALSE
        {
            return Err(io::Error::last_os_error());
        }
        Ok(())
    }

    let mut bytes = 0;
    match read(desktop, buffer, &mut bytes) {
        Ok(()) => Ok(buffer[..bytes as usize / size_of::<u16>()].into()),
        Err(error) if error.raw_os_error() == Some(ERROR_INSUFFICIENT_BUFFER as i32) => {
            let mut name = vec![0; (bytes as usize).div_ceil(size_of::<u16>())];
            read(desktop, &mut name, &mut bytes)?;
            name.truncate(bytes as usize / size_of::<u16>());
            Ok(name.into())
        }
        Err(error) => Err(error),
    }
}

struct DesktopHandle(HDESK);

impl DesktopHandle {
    fn input(access: DWORD) -> io::Result<Self> {
        let handle = unsafe { OpenInputDesktop(0, FALSE, access) };
        if handle.is_null() {
            return Err(io::Error::last_os_error());
        }
        Ok(Self(handle))
    }
}

impl Drop for DesktopHandle {
    fn drop(&mut self) {
        unsafe { CloseDesktop(self.0) };
    }
}

struct InputBinding {
    original: HDESK,
    input: DesktopHandle,
}

impl Drop for InputBinding {
    fn drop(&mut self) {
        // GetThreadDesktop returns a borrowed handle. Restore it before the owned handle closes.
        if thread_desktop().ok() == Some(self.input.0) {
            unsafe { SetThreadDesktop(self.original) };
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ptr::{null, null_mut};

    #[test]
    #[ignore = "requires an interactive Windows window station"]
    fn attaches_to_input_desktop_and_restores_the_previous_binding() {
        std::thread::spawn(|| {
            let original = thread_desktop().unwrap();
            let name: Vec<u16> = format!("RustViewerDesktopTest-{}\0", std::process::id())
                .encode_utf16()
                .collect();
            let private = unsafe {
                CreateDesktopW(
                    name.as_ptr(),
                    null(),
                    null_mut(),
                    0,
                    ATTACH_ACCESS,
                    null_mut(),
                )
            };
            assert!(!private.is_null(), "{}", io::Error::last_os_error());
            let private = DesktopHandle(private);
            assert_ne!(unsafe { SetThreadDesktop(private.0) }, FALSE);
            assert!(desktop_changed());
            assert!(attach_input_desktop().unwrap());
            assert!(!desktop_changed());
            assert!(!attach_input_desktop().unwrap());

            let binding = INPUT_BINDING.with(|binding| binding.borrow_mut().take());
            drop(binding);
            assert_eq!(thread_desktop().unwrap(), private.0);
            assert_ne!(unsafe { SetThreadDesktop(original) }, FALSE);
        })
        .join()
        .unwrap();
    }
}
