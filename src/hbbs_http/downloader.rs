use hbb_common::{ResultType, bail};
use std::{
    collections::{HashMap, hash_map::Entry},
    io::{Read, Write},
    path::PathBuf,
    sync::{
        Arc, LazyLock, Mutex,
        atomic::{AtomicBool, Ordering},
    },
    time::Duration,
};

static DOWNLOADS: LazyLock<Mutex<HashMap<String, Arc<Download>>>> = LazyLock::new(Default::default);
const MEMORY_LIMIT: u64 = 64 << 20;

#[derive(Default)]
struct Progress {
    total_size: Option<u64>,
    downloaded_size: u64,
    finished_data: Option<Arc<Vec<u8>>>,
    error: Option<String>,
}

struct Download {
    path: Option<PathBuf>,
    canceled: AtomicBool,
    progress: Mutex<Progress>,
}

pub fn download_file(
    url: String,
    path: Option<PathBuf>,
    auto_del_dur: Option<Duration>,
) -> ResultType<String> {
    let job = Arc::new(Download {
        path,
        canceled: AtomicBool::new(false),
        progress: Default::default(),
    });
    {
        let mut downloads = DOWNLOADS.lock().unwrap();
        match downloads.entry(url.clone()) {
            Entry::Occupied(mut e) => {
                if e.get().progress.lock().unwrap().error.is_none()
                    && !e.get().canceled.load(Ordering::Acquire)
                {
                    if e.get().path != job.path {
                        bail!("This URL is already downloading to another destination");
                    }
                    return Ok(url);
                }
                e.insert(job.clone());
            }
            Entry::Vacant(e) => {
                e.insert(job.clone());
            }
        }
    }
    let id = url.clone();
    let worker = job.clone();
    let started = std::thread::Builder::new()
        .name("download".into())
        .spawn(move || {
            if let Err(error) = worker.transfer(&id) {
                worker.progress.lock().unwrap().error = Some(error.to_string());
            }
            if let Some(delay) = auto_del_dur {
                std::thread::sleep(delay);
                remove_if_current(&id, &worker);
            }
        });
    if let Err(e) = started {
        remove_if_current(&url, &job);
        return Err(e.into());
    }
    Ok(url)
}

impl Download {
    fn check_canceled(&self) -> ResultType<()> {
        if self.canceled.load(Ordering::Acquire) {
            bail!("Download canceled");
        }
        Ok(())
    }

    fn transfer(&self, url: &str) -> ResultType<()> {
        self.check_canceled()?;
        let client = super::download_client()?;
        let response = client
            .get(url)
            .header("accept-encoding", "identity")
            .call()?;
        if !response.status().is_success() {
            bail!("Download returned HTTP {}", response.status());
        }
        let expected = response
            .headers()
            .get("content-length")
            .map(|v| -> ResultType<u64> { Ok(v.to_str()?.parse()?) })
            .transpose()?;
        self.write_body(response.into_body().into_reader(), expected)
    }

    fn write_body(&self, mut stream: impl Read, expected: Option<u64>) -> ResultType<()> {
        if self.path.is_none() && expected.is_some_and(|n| n > MEMORY_LIMIT) {
            bail!("In-memory download exceeds 64 MiB");
        }
        self.progress.lock().unwrap().total_size = expected.filter(|&size| size > 0);
        let mut file = if let Some(path) = &self.path {
            let parent = path
                .parent()
                .filter(|p| !p.as_os_str().is_empty())
                .unwrap_or(std::path::Path::new("."));
            std::fs::create_dir_all(parent)?;
            Some(tempfile::NamedTempFile::new_in(parent)?)
        } else {
            None
        };
        let mut memory = Vec::new();
        let mut buffer = [0; 32 * 1024];
        let mut received = 0u64;
        loop {
            self.check_canceled()?;
            let n = stream.read(&mut buffer)?;
            if n == 0 {
                break;
            }
            received += n as u64;
            if expected.is_some_and(|size| received > size) {
                bail!("Download exceeded its declared size");
            }
            if let Some(file) = &mut file {
                file.write_all(&buffer[..n])?;
            } else {
                if received > MEMORY_LIMIT {
                    bail!("In-memory download exceeds 64 MiB");
                }
                memory.extend_from_slice(&buffer[..n]);
            }
            // The UI treats downloaded_size == total_size as completion. Publish
            // the final byte count only after the destination has been committed.
            if expected != Some(received) {
                self.progress.lock().unwrap().downloaded_size = received;
            }
        }
        if expected.is_some_and(|expected| expected != received) {
            bail!("Incomplete download");
        }
        let mut progress = self.progress.lock().unwrap();
        self.check_canceled()?;
        if let (Some(mut file), Some(path)) = (file, &self.path) {
            file.flush()?;
            file.persist(path)?;
        } else {
            progress.finished_data = Some(Arc::new(memory));
        }
        progress.total_size = Some(received);
        progress.downloaded_size = received;
        Ok(())
    }
}

#[derive(nextjson::NsonSerialize)]
struct DownloadStatus<'a> {
    #[njson(skip_serializing_if = "Option::is_none")]
    data: Option<&'a [u8]>,
    #[njson(skip_serializing_if = "Option::is_none")]
    path: Option<&'a str>,
    #[njson(skip_serializing_if = "Option::is_none")]
    total_size: Option<u64>,
    downloaded_size: u64,
    #[njson(skip_serializing_if = "Option::is_none")]
    error: Option<String>,
}

pub fn get_download_data(id: &str) -> ResultType<String> {
    let Some(job) = DOWNLOADS.lock().unwrap().get(id).cloned() else {
        bail!("Downloader not found");
    };
    let progress = job.progress.lock().unwrap();
    let data = progress.finished_data.clone();
    let status = DownloadStatus {
        data: data.as_deref().filter(|d| !d.is_empty()).map(Vec::as_slice),
        path: job.path.as_deref().and_then(|p| p.to_str()),
        total_size: progress.total_size,
        downloaded_size: progress.downloaded_size,
        error: progress.error.clone(),
    };
    drop(progress);
    nextjson::to_string(&status).map_err(|e| hbb_common::anyhow::anyhow!("{e}"))
}

fn remove_if_current(id: &str, job: &Arc<Download>) {
    let mut jobs = DOWNLOADS.lock().unwrap();
    if jobs.get(id).is_some_and(|active| Arc::ptr_eq(active, job)) {
        jobs.remove(id);
    }
}

pub fn cancel(id: &str) {
    remove(id);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    #[ignore = "requires RUSTVIEWER_TEST_DOWNLOAD_URL (HTTPS) and RUSTVIEWER_TEST_DOWNLOAD_FILE"]
    fn retry_same_url_replaces_failed_job_and_commits_new_body() {
        use std::time::Instant;

        let dir = tempfile::tempdir().unwrap();
        let url = std::env::var("RUSTVIEWER_TEST_DOWNLOAD_URL").unwrap();
        let expected = std::fs::read(std::env::var_os("RUSTVIEWER_TEST_DOWNLOAD_FILE").unwrap()).unwrap();
        assert!(!expected.is_empty());
        let parent = dir.path().join("destination");
        std::fs::write(&parent, b"blocked").unwrap();
        let path = parent.join("update.bin");
        let start = || {
            assert_eq!(download_file(url.clone(), Some(path.clone()), None).unwrap(), url);
            DOWNLOADS.lock().unwrap()[&url].clone()
        };
        let wait = |job: &Download| {
            let deadline = Instant::now() + Duration::from_secs(45);
            loop {
                let state = job.progress.lock().unwrap();
                if state.error.is_some() || state.downloaded_size == expected.len() as u64 { return; }
                drop(state);
                assert!(Instant::now() < deadline, "Download did not finish");
                std::thread::sleep(Duration::from_millis(10));
            }
        };
        let failed = start();
        wait(&failed);
        assert!(failed.progress.lock().unwrap().error.is_some());
        assert_eq!(std::fs::read(&parent).unwrap(), b"blocked");
        std::fs::remove_file(&parent).unwrap();
        let retry = start();
        remove_if_current(&url, &failed);
        wait(&retry);
        let status: nextjson::Value = nextjson::from_str(&get_download_data(&url).unwrap()).unwrap();
        assert!(status.get("error").is_none(), "{status:?}");
        assert_eq!(status.get("downloaded_size").and_then(|n| n.as_u64()), Some(expected.len() as u64));
        assert_eq!(std::fs::read(&path).unwrap(), expected);
        assert_eq!(parent.read_dir().unwrap().count(), 1);
        remove(&url);
    }

    #[test]
    fn file_replacement_requires_a_complete_uncanceled_body() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("update.bin");
        std::fs::write(&path, b"previous").unwrap();
        let job = Download {
            path: Some(path.clone()),
            progress: Default::default(),
            canceled: AtomicBool::new(false),
        };
        assert!(job.write_body(&b"short"[..], Some(10)).is_err());
        assert_eq!(std::fs::read(&path).unwrap(), b"previous");
        job.canceled.store(true, Ordering::Release);
        assert!(job.write_body(&b"canceled"[..], None).is_err());
        assert_eq!(std::fs::read(&path).unwrap(), b"previous");
        job.canceled.store(false, Ordering::Release);
        job.write_body(&b"finished"[..], None).unwrap();
        assert_eq!(std::fs::read(&path).unwrap(), b"finished");
        let progress = job.progress.lock().unwrap();
        assert_eq!(progress.total_size, Some(8));
        assert_eq!(progress.downloaded_size, 8);
        assert_eq!(dir.path().read_dir().unwrap().count(), 1);
    }
}

pub fn remove(id: &str) {
    if let Some(job) = DOWNLOADS.lock().unwrap().remove(id) {
        let _progress = job.progress.lock().unwrap();
        job.canceled.store(true, Ordering::Release);
    }
}
