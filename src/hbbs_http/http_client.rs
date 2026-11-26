use courierust::{
    courierust_client::{Client, ClientConfig},
    courierust_http::{
        Method,
        header::{HeaderName, HeaderValue},
    },
};
use hbb_common::{
    ResultType,
    anyhow::anyhow,
    bail,
    config::{Config, Socks5Server},
    rendezvous_proto::HeaderEntry,
    tokio,
};
use std::{
    collections::BTreeMap,
    sync::LazyLock,
    time::{Duration, Instant},
};
use ureq::{
    Agent, Proxy,
    tls::{RootCerts, TlsConfig},
};
use url::Url;

const API_TIMEOUT: Duration = Duration::from_secs(12);
const API_BODY_LIMIT: usize = 16 * 1024 * 1024;

fn configured_proxy(config: &Socks5Server) -> ResultType<Proxy> {
    let url = if config.proxy.contains("://") {
        Url::parse(&config.proxy)?
    } else {
        Url::parse(&format!("socks5://{}", config.proxy))?
    };
    if url.host().is_none() || !matches!(url.scheme(), "http" | "https" | "socks5" | "socks5h") {
        bail!("Invalid HTTP client proxy configuration");
    }
    let proxy = Proxy::new(url.as_str())?;
    if config.username.is_empty() && config.password.is_empty() {
        return Ok(proxy);
    }
    Ok(Proxy::builder(proxy.protocol())
        .host(proxy.host())
        .port(proxy.port())
        .username(&config.username)
        .password(&config.password)
        .build()?)
}

pub(crate) fn proxy_for_requests() -> ResultType<Option<Proxy>> {
    match Config::get_socks() {
        Some(config) => Ok(Some(configured_proxy(&config)?)),
        None => Ok(Proxy::try_from_env()),
    }
}

fn agent(
    proxy: Option<Proxy>,
    https_only: bool,
    timeout: Option<Duration>,
    redirects: u32,
) -> ResultType<Agent> {
    #[cfg(target_os = "android")]
    if !hbb_common::config::ANDROID_RUSTLS_PLATFORM_VERIFIER_INITIALIZED
        .load(std::sync::atomic::Ordering::Acquire)
    {
        bail!("Android certificate verifier is unavailable");
    }
    let tls = TlsConfig::builder()
        .root_certs(RootCerts::PlatformVerifier)
        .build();
    let config = Agent::config_builder()
        .tls_config(tls)
        .proxy(proxy)
        .max_redirects(redirects)
        .https_only(https_only)
        .http_status_as_error(false)
        .timeout_connect(Some(API_TIMEOUT))
        .timeout_global(timeout)
        .timeout_per_read(Some(Duration::from_secs(30)))
        .timeout_per_write(Some(Duration::from_secs(30)));
    Ok(config.build().into())
}

pub(super) fn streaming_client(https_only: bool) -> ResultType<Agent> {
    agent(
        proxy_for_requests()?,
        https_only,
        None,
        if https_only { 10 } else { 0 },
    )
}

#[derive(nextjson::NsonSerialize)]
pub(crate) struct ApiResponse {
    pub status_code: u16,
    pub headers: BTreeMap<String, String>,
    pub body: String,
}

impl ApiResponse {
    pub fn into_json(&self) -> ResultType<String> {
        nextjson::to_string(self).map_err(|e| anyhow!("{e}"))
    }
}

fn request(
    url: &str,
    mut method: &str,
    mut body: Option<String>,
    mut headers: Vec<HeaderEntry>,
    proxy: Option<Proxy>,
    deadline: Instant,
) -> ResultType<ApiResponse> {
    let mut url = Url::parse(url)?;
    for _ in 0..=10 {
        if url.host().is_none()
            || !matches!(url.scheme(), "https" | "http")
            || !url.username().is_empty()
            || url.password().is_some()
        {
            bail!("Expected an HTTP(S) API URL without embedded credentials");
        }
        url.set_fragment(None);
        let timeout = deadline
            .checked_duration_since(Instant::now())
            .ok_or_else(|| std::io::Error::from(std::io::ErrorKind::TimedOut))?;
        let uri = url.as_str().parse::<ureq::http::Uri>()?;
        let proxy = proxy.as_ref().filter(|p| !p.is_no_proxy(&uri));
        let response = if url.scheme() == "http" && proxy.is_none() {
            direct_request(&url, method, body.as_deref(), &headers, timeout)?
        } else {
            platform_request(
                &url,
                method,
                body.as_deref(),
                &headers,
                proxy.cloned(),
                timeout,
            )?
        };
        if !matches!(response.status_code, 301 | 302 | 303 | 307 | 308) {
            return Ok(response);
        }
        let Some(location) = response.headers.get("location") else {
            return Ok(response);
        };
        let destination = url.join(location)?;
        if url.scheme() == "https" && destination.scheme() != "https" {
            bail!("Insecure API redirect");
        }
        let same_origin = destination.origin() == url.origin();
        if response.status_code == 303
            || (matches!(response.status_code, 301 | 302) && method == "POST")
        {
            method = "GET";
            body = None;
            headers.retain(|h| {
                !matches!(
                    h.name.to_ascii_lowercase().as_str(),
                    "content-type" | "content-length" | "transfer-encoding" | "content-encoding"
                )
            });
        }
        if !same_origin {
            if method != "GET" || body.is_some() {
                bail!("Cross-origin redirect would forward an API payload");
            }
            headers.clear();
        }
        url = destination;
    }
    bail!("Too many API redirects")
}

fn direct_request(
    url: &Url,
    method: &str,
    body: Option<&str>,
    headers: &[HeaderEntry],
    timeout: Duration,
) -> ResultType<ApiResponse> {
    static CLIENT: LazyLock<Client> = LazyLock::new(|| {
        Client::with_config(ClientConfig {
            max_body: API_BODY_LIMIT,
            max_redirects: 0,
            max_connections_per_host: 0,
            connect_timeout: Some(API_TIMEOUT),
            read_timeout: Some(API_TIMEOUT),
            ..Default::default()
        })
    });
    let method = Method::from_bytes(method.as_bytes())?;
    let mut req = CLIENT.request(url.as_str(), method).timeout(timeout);
    for h in headers {
        req = req.header(
            HeaderName::from_bytes(h.name.as_bytes())?,
            HeaderValue::from_bytes(h.value.as_bytes())?,
        );
    }
    if let Some(data) = body {
        req = req.body(data.to_owned());
    }
    let resp = req.send()?;
    let status = resp.status.as_u16();
    let headers = resp
        .headers
        .iter()
        .map(|(k, v)| {
            (
                k.as_str().to_owned(),
                v.to_str().unwrap_or_default().to_owned(),
            )
        })
        .collect();
    let bytes = resp.body.collect_limited(API_BODY_LIMIT)?;
    Ok(ApiResponse {
        status_code: status,
        headers,
        body: String::from_utf8_lossy(bytes.as_ref()).into_owned(),
    })
}

fn platform_request(
    url: &Url,
    method: &str,
    body: Option<&str>,
    headers: &[HeaderEntry],
    proxy: Option<Proxy>,
    timeout: Duration,
) -> ResultType<ApiResponse> {
    let client = agent(proxy, url.scheme() == "https", Some(timeout), 0)?;
    let mut req = ureq::http::Request::builder()
        .uri(url.as_str())
        .method(method);
    for h in headers {
        req = req.header(&h.name, &h.value);
    }
    let mut resp = match body {
        Some(body) => client.run(req.body(body)?)?,
        None => client.run(req.body(())?)?,
    };
    let status_code = resp.status().as_u16();
    let headers = resp
        .headers()
        .iter()
        .map(|(k, v)| (k.to_string(), v.to_str().unwrap_or_default().to_owned()))
        .collect();
    let bytes = resp
        .body_mut()
        .with_config()
        .limit(API_BODY_LIMIT as u64)
        .read_to_vec()?;
    let body = String::from_utf8(bytes)
        .unwrap_or_else(|e| String::from_utf8_lossy(e.as_bytes()).into_owned());
    Ok(ApiResponse {
        status_code,
        headers,
        body,
    })
}

pub(crate) async fn api_request(
    url: &str,
    method: &str,
    body: Option<String>,
    headers: Vec<hbb_common::rendezvous_proto::HeaderEntry>,
) -> ResultType<ApiResponse> {
    static SLOTS: tokio::sync::Semaphore = tokio::sync::Semaphore::const_new(16);
    let url = url.to_owned();
    let method = method.to_ascii_uppercase();
    if !matches!(method.as_str(), "GET" | "POST" | "PUT" | "DELETE") {
        bail!("Unsupported API method");
    }
    let deadline = Instant::now() + API_TIMEOUT;
    Ok(tokio::time::timeout(API_TIMEOUT, async {
        let slot = SLOTS.acquire().await?;
        tokio::task::spawn_blocking(move || {
            let _slot = slot;
            request(
                &url,
                &method,
                body,
                headers,
                proxy_for_requests()?,
                deadline,
            )
        })
        .await?
    })
    .await??)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::{BufRead, BufReader, Write};
    use std::net::TcpListener;

    #[test]
    fn redirect_drops_cross_origin_headers_and_reads_chunked_body() {
        let origin = TcpListener::bind("127.0.0.1:0").unwrap();
        let target = TcpListener::bind("127.0.0.1:0").unwrap();
        let url = format!("http://{}/start", origin.local_addr().unwrap());
        let location = format!("http://{}/received", target.local_addr().unwrap());
        let worker = std::thread::spawn(move || {
            for (listener, reply, check_headers) in [
                (origin, format!("HTTP/1.1 302 Found\r\nLocation: {location}\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"), false),
                (target, "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\nConnection: close\r\n\r\n2\r\nok\r\n0\r\n\r\n".to_string(), true),
            ] {
                let (mut stream, _) = listener.accept().unwrap();
                stream.set_read_timeout(Some(Duration::from_secs(3))).unwrap();
                let mut reader = BufReader::new(&stream);
                let mut lines = Vec::new();
                loop {
                    let mut line = String::new();
                    if reader.read_line(&mut line).unwrap() == 0 || line == "\r\n" { break; }
                    lines.push(line.to_ascii_lowercase());
                }
                assert_eq!(lines.iter().any(|line| line.starts_with("x-api-key:")), !check_headers);
                stream.write_all(reply.as_bytes()).unwrap();
            }
        });
        let header = HeaderEntry {
            name: "X-API-Key".into(),
            value: "fixture".into(),
            ..Default::default()
        };
        let result = request(
            &url,
            "GET",
            None,
            vec![header],
            None,
            Instant::now() + API_TIMEOUT,
        )
        .unwrap();
        assert_eq!(result.status_code, 200);
        assert_eq!(result.body, "ok");
        worker.join().unwrap();
    }

    #[test]
    fn proxy_credentials_round_trip_literal_percent_and_delimiters() {
        for address in [
            "localhost:1080",
            "socks5h://localhost:1080",
            "https://localhost:8443",
        ] {
            let proxy = configured_proxy(&Socks5Server {
                proxy: address.into(),
                username: "user@host".into(),
                password: "%41+/:".into(),
            })
            .unwrap();
            assert_eq!(proxy.username(), Some("user@host"));
            assert_eq!(proxy.password(), Some("%41+/:"));
        }
    }
}
