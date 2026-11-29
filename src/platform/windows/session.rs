use std::{ffi::c_void, ptr, slice};
use windows::{
    core::PWSTR,
    Win32::System::RemoteDesktop::{
        WTSActive, WTSClientProtocolType, WTSEnumerateSessionsW, WTSFreeMemory,
        WTSGetActiveConsoleSessionId, WTSQuerySessionInformationW, WTSSessionInfoEx, WTSUserName,
        WTSINFOEXW, WTS_INFO_CLASS, WTS_PROTOCOL_TYPE_RDP, WTS_SESSIONSTATE_LOCK,
    },
};

pub(super) fn console_id() -> u32 {
    unsafe { WTSGetActiveConsoleSessionId() }
}

pub(super) fn active_id(include_remote: bool) -> u32 {
    if !include_remote {
        return console_id();
    }

    let mut selected = console_id();
    for (id, kind) in active_sessions() {
        if kind == SessionKind::Console {
            return id;
        }
        selected = id;
    }
    selected
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub(super) enum SessionKind {
    Console,
    Rdp,
    Ica,
}

impl SessionKind {
    pub(super) fn label(self) -> &'static str {
        match self {
            Self::Console => "Console",
            Self::Rdp => "RDP",
            Self::Ica => "ICA",
        }
    }
}

pub(super) fn active_sessions() -> Vec<(u32, SessionKind)> {
    let mut records = ptr::null_mut();
    let mut count = 0;
    if unsafe { WTSEnumerateSessionsW(None, 0, 1, &mut records, &mut count) }.is_err() {
        return Vec::new();
    }
    let _allocation = WtsAllocation(records.cast());
    if records.is_null() {
        return Vec::new();
    }

    // The enumeration owns both the records and their null-terminated station names.
    let records = unsafe { slice::from_raw_parts(records, count as usize) };
    records
        .iter()
        .filter(|record| record.State == WTSActive && !record.pWinStationName.is_null())
        .filter_map(|record| {
            let id = record.SessionId;
            let station = unsafe { record.pWinStationName.to_string() }.ok()?;
            let station = station.to_ascii_lowercase();
            let kind = if station == "console" {
                SessionKind::Console
            } else if station.starts_with("ica") {
                SessionKind::Ica
            } else if station.starts_with("rdp") || uses_rdp(id) {
                SessionKind::Rdp
            } else {
                return None;
            };
            Some((id, kind))
        })
        .collect()
}

fn uses_rdp(id: u32) -> bool {
    // Enhanced sessions can use RDP without an RDP-prefixed station name.
    query(id, WTSClientProtocolType)
        .and_then(|(allocation, bytes)| {
            (bytes >= size_of::<u16>())
                .then(|| unsafe { allocation.0.cast::<u16>().read_unaligned() })
        })
        .is_some_and(|protocol| u32::from(protocol) == WTS_PROTOCOL_TYPE_RDP)
}

pub(super) fn username(id: u32) -> String {
    let Some((allocation, bytes)) = query(id, WTSUserName) else {
        return String::new();
    };
    let code_units =
        unsafe { slice::from_raw_parts(allocation.0.cast::<u16>(), bytes / size_of::<u16>()) };
    let end = code_units
        .iter()
        .position(|&unit| unit == 0)
        .unwrap_or(code_units.len());
    String::from_utf16(&code_units[..end]).unwrap_or_default()
}

pub(super) fn is_locked(id: u32) -> bool {
    let Some((allocation, bytes)) = query(id, WTSSessionInfoEx) else {
        return false;
    };
    if bytes < size_of::<WTSINFOEXW>() {
        return false;
    }
    let info = unsafe { allocation.0.cast::<WTSINFOEXW>().read_unaligned() };
    info.Level == 1
        && unsafe { info.Data.WTSInfoExLevel1.SessionFlags } == WTS_SESSIONSTATE_LOCK as i32
}

fn query(id: u32, class: WTS_INFO_CLASS) -> Option<(WtsAllocation, usize)> {
    if id == u32::MAX {
        return None;
    }
    let mut buffer = PWSTR::null();
    let mut bytes = 0;
    unsafe { WTSQuerySessionInformationW(None, id, class, &mut buffer, &mut bytes) }.ok()?;
    (!buffer.is_null()).then(|| (WtsAllocation(buffer.0.cast()), bytes as usize))
}

struct WtsAllocation(*mut c_void);

impl Drop for WtsAllocation {
    fn drop(&mut self) {
        if !self.0.is_null() {
            unsafe { WTSFreeMemory(self.0) };
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn missing_session_has_no_user_or_lock_state() {
        assert!(username(u32::MAX).is_empty());
        assert!(!is_locked(u32::MAX));
    }

    #[test]
    #[ignore = "requires an interactive Windows logon"]
    fn enumerates_current_console_and_reads_its_username() {
        let id = super::super::get_current_process_session_id().unwrap();
        assert_eq!(active_id(false), id);
        assert_eq!(active_id(true), id);
        assert!(active_sessions().contains(&(id, SessionKind::Console)));
        assert_eq!(username(id), crate::username());
        assert!(super::super::get_available_sessions(true)
            .iter()
            .any(|session| session.sid == id && session.name.ends_with(" (running)")));
    }
}
