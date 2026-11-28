use crate::clock;
use std::{
    fs::{self, File, OpenOptions},
    io::{self, Write},
    path::{Path, PathBuf},
};
use tzcraft::{Date, Zoned};

const SIZE_LIMIT: u64 = 16 * 1024 * 1024;
const ARCHIVES: usize = 90;

pub(crate) struct FileLog {
    dir: PathBuf,
    base: String,
    _lock: File,
    file: File,
    day: Date,
    size: u64,
}

impl FileLog {
    pub(crate) fn open(dir: PathBuf, name: &str) -> io::Result<Self> {
        fs::create_dir_all(&dir)?;
        // A second process may use the same profile. Hold the slot across rotations.
        for slot in 0u32.. {
            let base = if slot == 0 {
                name.to_owned()
            } else {
                format!("{name}-{slot}")
            };
            let lock = OpenOptions::new()
                .create(true)
                .truncate(false)
                .write(true)
                .open(dir.join(format!("{base}.log.lock")))?;
            match lock.try_lock() {
                Ok(()) => (),
                Err(std::fs::TryLockError::WouldBlock) => continue,
                Err(std::fs::TryLockError::Error(err)) => return Err(err),
            }
            let file = Self::open_current(&dir, &base)?;
            let meta = file.metadata()?;
            let time = clock::ticks_at(meta.modified()?);
            let day = clock::local_at(time)
                .and_then(|z| Ok(z.date()?))
                .map_err(io::Error::other)?;
            return Ok(Self {
                dir,
                base,
                _lock: lock,
                file,
                day,
                size: meta.len(),
            });
        }
        Err(io::Error::other("no free log file slot"))
    }

    fn open_current(dir: &Path, base: &str) -> io::Result<File> {
        OpenOptions::new()
            .create(true)
            .append(true)
            .open(dir.join(format!("{base}_rCURRENT.log")))
    }

    fn write_record(&mut self, record: &[u8], now: Zoned, limit: u64) -> io::Result<()> {
        let day = now.date().map_err(io::Error::other)?;
        if self.size > 0
            && (self.day != day || self.size.saturating_add(record.len() as u64) > limit)
        {
            let stamp = now.format("%Y-%m-%d_%H-%M-%S").map_err(io::Error::other)?;
            let mut archive = self.dir.join(format!("{}_r{stamp}.log", self.base));
            for seq in 1.. {
                if !archive.try_exists()? {
                    break;
                }
                archive = self
                    .dir
                    .join(format!("{}_r{stamp}.restart-{seq:04}.log", self.base));
            }
            let current = self.dir.join(format!("{}_rCURRENT.log", self.base));
            fs::rename(&current, &archive)?;
            self.file = Self::open_current(&self.dir, &self.base).inspect_err(|_| {
                let _ = fs::rename(&archive, &current);
            })?;
            self.size = 0;
            if let Err(err) = self.prune() {
                eprintln!(
                    "Could not remove archived logs in {}: {err}",
                    self.dir.display()
                );
            }
        }
        self.day = day;
        self.file.write_all(record)?;
        self.size = self.size.saturating_add(record.len() as u64);
        Ok(())
    }

    fn prune(&self) -> io::Result<()> {
        let prefix = format!("{}_r", self.base);
        let mut archives = Vec::new();
        for entry in fs::read_dir(&self.dir)? {
            let entry = entry?;
            let name = entry.file_name();
            if let Some(stamp) = name
                .to_str()
                .and_then(|s| s.strip_prefix(&prefix))
                .and_then(|s| s.strip_suffix(".log"))
            {
                let date = match stamp.split_once(".restart-") {
                    Some((date, suffix))
                        if !suffix.is_empty() && suffix.bytes().all(|b| b.is_ascii_digit()) =>
                    {
                        date
                    }
                    Some(_) => continue,
                    None => stamp,
                };
                if date.len() == 19
                    && tzcraft::CivilDateTime::parse_from_str(date, "%Y-%m-%d_%H-%M-%S").is_ok()
                    && entry.file_type()?.is_file()
                {
                    archives.push((entry.metadata()?.modified()?, entry.path()));
                }
            }
        }
        archives.sort_unstable();
        let excess = archives.len().saturating_sub(ARCHIVES);
        for (_, path) in archives.into_iter().take(excess) {
            fs::remove_file(path)?;
        }
        Ok(())
    }
}

impl Write for FileLog {
    fn write(&mut self, data: &[u8]) -> io::Result<usize> {
        self.write_record(
            data,
            clock::local_now().map_err(io::Error::other)?,
            SIZE_LIMIT,
        )?;
        Ok(data.len())
    }

    fn flush(&mut self) -> io::Result<()> {
        self.file.flush()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use tzcraft::{Ticks, Zone};

    #[test]
    fn concurrent_writers_and_rotation_keep_distinct_files() -> io::Result<()> {
        let dir = tempfile::tempdir()?;
        let mut first = FileLog::open(dir.path().into(), "viewer")?;
        let second = FileLog::open(dir.path().into(), "viewer")?;
        assert_ne!(first.base, second.base);
        let today = Zoned::new(Ticks::from_unix_nanos(0), Zone::utc());
        let tomorrow = Zoned::new(Ticks::from_unix_nanos(86_400_000_000_000), Zone::utc());
        for _ in 0..ARCHIVES + 4 {
            first.write_record(b"ab", today, 2)?;
        }
        first.write_record(b"c", tomorrow, 100)?;
        assert_eq!(fs::read(dir.path().join("viewer_rCURRENT.log"))?, b"c");
        assert_eq!(
            fs::read_dir(dir.path())?
                .filter_map(Result::ok)
                .filter(|e| e.file_name().to_string_lossy().starts_with("viewer_r1"))
                .count(),
            ARCHIVES
        );
        Ok(())
    }
}
