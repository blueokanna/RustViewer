use hbb_common::ResultType;
use nextjson::{NsonDeserialize, Value};

#[cfg(feature = "flutter")]
pub mod account;
pub mod downloader;
mod http_client;
pub mod record_upload;
pub mod sync;
pub(crate) use http_client::proxy_for_requests;
pub(crate) use http_client::{ApiResponse, api_request};
pub(crate) fn download_client() -> ResultType<ureq::Agent> {
    http_client::streaming_client(true)
}

#[derive(Debug)]
pub enum HbbHttpResponse<T> {
    ErrorFormat,
    Error(String),
    DataTypeFormat,
    Data(T),
}

impl<T: for<'de> NsonDeserialize<'de>> HbbHttpResponse<T> {
    pub fn parse(body: &str) -> ResultType<Self> {
        let object: Value =
            nextjson::from_str(body).map_err(|e| hbb_common::anyhow::anyhow!("{e}"))?;
        let Some(map) = object.as_object() else {
            hbb_common::bail!("Expected an API response object");
        };
        if let Some(error) = map.get("error") {
            if let Some(err) = error.as_str() {
                Ok(Self::Error(err.to_owned()))
            } else {
                Ok(Self::ErrorFormat)
            }
        } else {
            match nextjson::from_value(object) {
                Ok(v) => Ok(Self::Data(v)),
                Err(_) => Ok(Self::DataTypeFormat),
            }
        }
    }
}
