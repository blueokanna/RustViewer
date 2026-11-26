use hbb_common::{ResultType, bail, config::Config, lazy_static, log};
use scrap::record::RecordState;
use std::{
    fs::File,
    io::{SeekFrom, prelude::*},
    sync::{Arc, Mutex, mpsc::Receiver},
    time::{Duration, Instant},
};
use ureq::Agent;

const MAX_HEADER_LEN: usize = 1024;
const SHOULD_SEND_TIME: Duration = Duration::from_secs(1);
const SHOULD_SEND_SIZE: u64 = 1024 * 1024;

lazy_static::lazy_static! {
    static ref ENABLE: Arc<Mutex<bool>> = Default::default();
}

pub fn is_enable() -> bool {
    ENABLE.lock().unwrap().clone()
}

pub fn run(rx: Receiver<RecordState>) {
    std::thread::spawn(move || {
        let api_server = crate::get_api_server(
            Config::get_option("api-server"),
            Config::get_option("custom-rendezvous-server"),
        );
        let client = match super::http_client::streaming_client(false) {
            Ok(client) => client,
            Err(error) => {
                log::error!("Recording HTTP client: {error}");
                return;
            }
        };
        let mut uploader = RecordUploader {
            client,
            api_server,
            filepath: Default::default(),
            filename: Default::default(),
            upload_size: Default::default(),
            running: Default::default(),
            last_send: Instant::now(),
        };
        loop {
            if let Err(e) = match rx.recv() {
                Ok(state) => match state {
                    RecordState::NewFile(filepath) => uploader.handle_new_file(filepath),
                    RecordState::NewFrame => {
                        if uploader.running {
                            uploader.handle_frame(false)
                        } else {
                            Ok(())
                        }
                    }
                    RecordState::WriteTail => {
                        if uploader.running {
                            uploader.handle_tail()
                        } else {
                            Ok(())
                        }
                    }
                    RecordState::RemoveFile => {
                        if uploader.running {
                            uploader.handle_remove()
                        } else {
                            Ok(())
                        }
                    }
                },
                Err(e) => {
                    log::trace!("upload thread stop: {}", e);
                    break;
                }
            } {
                uploader.running = false;
                log::error!("upload stop: {}", e);
            }
        }
    });
}

struct RecordUploader {
    client: Agent,
    api_server: String,
    filepath: String,
    filename: String,
    upload_size: u64,
    running: bool,
    last_send: Instant,
}
impl RecordUploader {
    fn send(&self, query: &[(&str, &str)], body: Vec<u8>) -> ResultType<()> {
        let mut url = url::Url::parse(&format!("{}/api/record", self.api_server))?;
        url.query_pairs_mut().extend_pairs(query);
        let mut response = self.client.post(url.as_str()).send(body)?;
        if !response.status().is_success() {
            bail!("Recording API returned HTTP {}", response.status());
        }
        let bytes = response
            .body_mut()
            .with_config()
            .limit(64 * 1024)
            .read_to_vec()?;
        if let Ok(nextjson::Value::Object(map)) = nextjson::from_slice(&bytes) {
            if let Some(error) = map.get("error") {
                bail!("Recording API: {:?}", error);
            }
        }
        Ok(())
    }

    fn handle_new_file(&mut self, filepath: String) -> ResultType<()> {
        match std::path::PathBuf::from(&filepath).file_name() {
            Some(filename) => match filename.to_owned().into_string() {
                Ok(filename) => {
                    self.filename = filename.clone();
                    self.filepath = filepath.clone();
                    self.upload_size = 0;
                    self.running = true;
                    self.last_send = Instant::now();
                    self.send(&[("type", "new"), ("file", &filename)], Vec::new())?;
                    Ok(())
                }
                Err(_) => bail!("can't parse filename:{:?}", filename),
            },
            None => bail!("can't parse filepath:{}", filepath),
        }
    }

    fn handle_frame(&mut self, flush: bool) -> ResultType<()> {
        if !flush && self.last_send.elapsed() < SHOULD_SEND_TIME {
            return Ok(());
        }
        let mut file = File::open(&self.filepath)?;
        let end = file.metadata()?.len();
        if end <= self.upload_size || (!flush && end - self.upload_size < SHOULD_SEND_SIZE) {
            return Ok(());
        }
        file.seek(SeekFrom::Start(self.upload_size))?;
        while self.upload_size < end {
            let len = (end - self.upload_size).min(SHOULD_SEND_SIZE) as usize;
            let mut chunk = vec![0; len];
            file.read_exact(&mut chunk)?;
            self.send(
                &[
                    ("type", "part"),
                    ("file", &self.filename),
                    ("offset", &self.upload_size.to_string()),
                    ("length", &len.to_string()),
                ],
                chunk,
            )?;
            self.upload_size += len as u64;
        }
        self.last_send = Instant::now();
        Ok(())
    }

    fn handle_tail(&mut self) -> ResultType<()> {
        self.handle_frame(true)?;
        match File::open(&self.filepath) {
            Ok(mut file) => {
                let mut buf = vec![0u8; MAX_HEADER_LEN];
                match file.read(&mut buf) {
                    Ok(length) => {
                        buf.truncate(length);
                        self.send(
                            &[
                                ("type", "tail"),
                                ("file", &self.filename),
                                ("offset", "0"),
                                ("length", &length.to_string()),
                            ],
                            buf,
                        )?;
                        log::info!("upload success, file: {}", self.filename);
                        Ok(())
                    }
                    Err(e) => bail!(e.to_string()),
                }
            }
            Err(e) => bail!(e.to_string()),
        }
    }

    fn handle_remove(&mut self) -> ResultType<()> {
        self.send(&[("type", "remove"), ("file", &self.filename)], Vec::new())?;
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::{io::BufReader, net::TcpListener};

    #[test]
    fn upload_flushes_contiguous_chunks_then_replaces_the_header() {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let api_server = format!("http://{}", listener.local_addr().unwrap());
        let block = SHOULD_SEND_SIZE as usize;
        let original: Vec<u8> = (0..block * 2 + 37).map(|i| (i % 251) as u8).collect();
        let directory = tempfile::tempdir().unwrap();
        let path = directory.path().join("capture & sample.webm");
        std::fs::write(&path, &original).unwrap();
        let worker = std::thread::spawn(move || {
            for (kind, offset, size) in [
                ("new", 0, 0),
                ("part", 0, block),
                ("part", block, block),
                ("part", 2 * block, 37),
                ("tail", 0, MAX_HEADER_LEN),
            ] {
                let (socket, _) = listener.accept().unwrap();
                socket
                    .set_read_timeout(Some(Duration::from_secs(5)))
                    .unwrap();
                let mut reader = BufReader::new(socket);
                let mut line = String::new();
                reader.read_line(&mut line).unwrap();
                let path = line.split_whitespace().nth(1).unwrap();
                let url = url::Url::parse(&format!("http://localhost{path}")).unwrap();
                let query: std::collections::BTreeMap<_, _> = url.query_pairs().collect();
                assert_eq!(url.path(), "/api/record");
                assert_eq!(query["type"], kind);
                assert_eq!(query["file"], "capture & sample.webm");
                if kind != "new" {
                    assert_eq!(query["offset"], offset.to_string());
                    assert_eq!(query["length"], size.to_string());
                }
                loop {
                    line.clear();
                    assert!(reader.read_line(&mut line).unwrap() > 0);
                    if line == "\r\n" {
                        break;
                    }
                }
                let mut bytes = vec![0; size];
                reader.read_exact(&mut bytes).unwrap();
                assert_eq!(bytes, &original[offset..offset + size]);
                reader
                    .get_mut()
                    .write_all(
                        b"HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\n{}",
                    )
                    .unwrap();
            }
        });
        let client = Agent::config_builder()
            .proxy(None)
            .timeout_global(Some(Duration::from_secs(5)))
            .build()
            .into();
        let mut uploader = RecordUploader {
            client,
            api_server,
            filepath: String::new(),
            filename: String::new(),
            upload_size: 0,
            running: false,
            last_send: Instant::now(),
        };
        uploader
            .handle_new_file(path.to_str().unwrap().to_owned())
            .unwrap();
        uploader.handle_tail().unwrap();
        worker.join().unwrap();
    }
}
