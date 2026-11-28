use crate::ResultType;
use std::time::{SystemTime, UNIX_EPOCH};
use tzcraft::{Offset, Ticks, Zone, Zoned};

pub(crate) fn ticks_at(time: SystemTime) -> Ticks {
    let nanos = match time.duration_since(UNIX_EPOCH) {
        Ok(elapsed) => elapsed.as_nanos() as i128,
        Err(before) => -(before.duration().as_nanos() as i128),
    };
    Ticks::from_unix_nanos(nanos)
}

/// Query the operating system at the instant being formatted so clock changes,
/// including a daylight-saving transition, apply to the correct record.
pub fn local_now() -> ResultType<Zoned> {
    local_at(ticks_at(SystemTime::now()))
}

pub(crate) fn local_at(ticks: Ticks) -> ResultType<Zoned> {
    Ok(Zoned::new(ticks, Zone::fixed(local_offset(ticks)?)))
}

#[cfg(unix)]
fn local_offset(ticks: Ticks) -> ResultType<Offset> {
    use std::{convert::TryInto, mem::MaybeUninit};
    let seconds: libc::time_t = ticks.timestamp()?.try_into()?;
    let mut local = MaybeUninit::<libc::tm>::uninit();
    // localtime_r initializes the caller-owned output on success.
    let result = unsafe { libc::localtime_r(&seconds, local.as_mut_ptr()) };
    if result.is_null() {
        return Err(std::io::Error::last_os_error().into());
    }
    Ok(Offset::from_seconds(
        unsafe { local.assume_init() }.tm_gmtoff.try_into()?,
    )?)
}

#[cfg(windows)]
fn local_offset(ticks: Ticks) -> ResultType<Offset> {
    use std::convert::TryInto;
    use tzcraft::Date;
    use windows_sys::Win32::{
        Foundation::SYSTEMTIME, System::Time::SystemTimeToTzSpecificLocalTimeEx,
    };
    let civil = ticks.to_civil_utc()?;
    let utc = SYSTEMTIME {
        wYear: civil.year().try_into()?,
        wMonth: civil.month() as u16,
        wDay: civil.day() as u16,
        wHour: civil.hour() as u16,
        wMinute: civil.minute() as u16,
        wSecond: civil.second() as u16,
        ..Default::default()
    };
    let mut local = SYSTEMTIME::default();
    // A null timezone selects the system's dynamic timezone rules.
    if unsafe { SystemTimeToTzSpecificLocalTimeEx(std::ptr::null(), &utc, &mut local) } == 0 {
        return Err(std::io::Error::last_os_error().into());
    }
    let wall = Date::from_ymd(local.wYear.into(), local.wMonth.into(), local.wDay.into())?
        .and_hms(
            local.wHour.into(),
            local.wMinute.into(),
            local.wSecond.into(),
        )?;
    let seconds = wall.to_ticks_utc()?.timestamp()? - ticks.timestamp()?;
    Ok(Offset::from_seconds(seconds.try_into()?)?)
}

/// The existing filename format concatenates milliseconds without a decimal point.
pub fn recording_stamp(time: Zoned) -> ResultType<String> {
    let civil = time.civil()?;
    Ok(format!(
        "{}{:03}",
        civil.format("%Y%m%d%H%M%S")?,
        civil.nanosecond() / 1_000_000
    ))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn recording_and_log_formats_at_local_midnight() -> ResultType<()> {
        let ticks = Ticks::from_unix_seconds(1_709_145_000, 7_654_321)?;
        let time = Zoned::new(ticks, Zone::fixed(Offset::from_seconds(19_800)?));
        assert_eq!(recording_stamp(time)?, "20240229000000007");
        assert_eq!(
            time.format("%Y-%m-%d %H:%M:%S%.6f %:z")?,
            "2024-02-29 00:00:00.007654 +05:30"
        );
        Ok(())
    }

    #[test]
    fn clock_keeps_the_fraction_before_the_epoch() -> ResultType<()> {
        let ticks = ticks_at(UNIX_EPOCH - std::time::Duration::from_millis(250));
        assert_eq!(ticks.timestamp_millis()?, -250);
        assert_eq!(local_at(ticks)?.format("%.6f")?, ".750000");
        Ok(())
    }
}
