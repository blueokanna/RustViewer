use super::HbbHttpResponse;
use hbb_common::{ResultType, config::LocalConfig, log};
use nextjson::{FormatDecoder, FormatError};
use nextjson::{NsonDeserialize, NsonSerialize};
use std::{
    collections::BTreeMap,
    sync::{Arc, RwLock},
    time::{Duration, Instant},
};
use url::Url;

lazy_static::lazy_static! {
    static ref OIDC_SESSION: Arc<RwLock<OidcSession>> = Arc::new(RwLock::new(OidcSession::new()));
}

const QUERY_INTERVAL_SECS: f32 = 1.0;
const QUERY_TIMEOUT_SECS: u64 = 60 * 3;

const REQUESTING_ACCOUNT_AUTH: &str = "Requesting account auth";
const WAITING_ACCOUNT_AUTH: &str = "Waiting account auth";
const LOGIN_ACCOUNT_AUTH: &str = "Login account auth";

#[derive(NsonDeserialize, Clone, Debug)]
pub struct OidcAuthUrl {
    code: String,
    #[njson(deserialize_with = "decode_url")]
    url: Url,
}

fn decode_url<'de, D: FormatDecoder<'de>>(decoder: &mut D) -> Result<Url, D::Error> {
    let url = String::nextdecode(decoder)?;
    Url::parse(&url).map_err(|e| D::Error::custom(e.to_string()))
}

#[derive(Debug, NsonDeserialize, NsonSerialize, Default, Clone)]
pub struct DeviceInfo {
    /// Linux , Windows , Android ...
    #[njson(default)]
    pub os: String,

    /// `browser` or `client`
    #[njson(default, rename = "type")]
    pub r#type: String,

    /// Name of the client device,
    /// browser info(name + version) from browser
    #[njson(default)]
    pub name: String,
}

#[derive(Debug, Clone, NsonSerialize, NsonDeserialize, Default)]
pub struct WhitelistItem {
    data: String, // ip / device uuid
    info: DeviceInfo,
    exp: u64,
}

#[derive(Debug, Clone, NsonSerialize, NsonDeserialize, Default)]
pub struct UserInfo {
    #[njson(default, flatten)]
    pub settings: UserSettings,
    #[njson(default)]
    pub login_device_whitelist: Vec<WhitelistItem>,
    #[njson(default)]
    pub other: BTreeMap<String, String>,
}

#[derive(Debug, Clone, NsonSerialize, NsonDeserialize, Default)]
pub struct UserSettings {
    #[njson(default)]
    pub email_verification: bool,
    #[njson(default)]
    pub email_alarm_notification: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, NsonSerialize, NsonDeserialize)]
#[njson(try_from = "i64", into = "i64")]
#[repr(i64)]
pub enum UserStatus {
    Disabled = 0,
    Normal = 1,
    Unverified = -1,
}

#[derive(Debug, Clone, NsonSerialize, NsonDeserialize)]
pub struct UserPayload {
    pub name: String,
    #[njson(default)]
    pub display_name: Option<String>,
    #[njson(default)]
    pub avatar: Option<String>,
    #[njson(default)]
    pub email: Option<String>,
    #[njson(default)]
    pub note: Option<String>,
    #[njson(default)]
    pub status: UserStatus,
    pub info: UserInfo,
    #[njson(default)]
    pub is_admin: bool,
    #[njson(default)]
    pub third_auth_type: Option<String>,
}

#[derive(Debug, Clone, NsonSerialize, NsonDeserialize)]
pub struct AuthBody {
    pub access_token: String,
    #[njson(rename = "type")]
    pub r#type: String,
    #[njson(default)]
    pub tfa_type: String,
    #[njson(default)]
    pub secret: String,
    pub user: UserPayload,
}

pub struct OidcSession {
    state_msg: &'static str,
    failed_msg: String,
    code_url: Option<OidcAuthUrl>,
    auth_body: Option<AuthBody>,
    auth_attempt: u64,
    running: bool,
    query_timeout: Duration,
}

#[derive(NsonSerialize)]
pub struct AuthResult {
    pub state_msg: String,
    pub failed_msg: String,
    pub url: Option<String>,
    pub auth_body: Option<AuthBody>,
}

impl From<UserStatus> for i64 {
    fn from(value: UserStatus) -> Self {
        value as i64
    }
}

impl TryFrom<i64> for UserStatus {
    type Error = &'static str;
    fn try_from(value: i64) -> Result<Self, Self::Error> {
        match value {
            -1 => Ok(Self::Unverified),
            0 => Ok(Self::Disabled),
            1 => Ok(Self::Normal),
            _ => Err("Unknown user status"),
        }
    }
}

impl Default for UserStatus {
    fn default() -> Self {
        UserStatus::Normal
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn legacy_account_response_preserves_wire_fields() {
        let body = r#"{"type":"access_token","access_token":"test","user":{"name":"viewer","status":-1,"info":{"email_alarm_notification":true,"other":{"theme":"dark"},"login_device_whitelist":[{"data":"test-device","info":{"type":"client"},"exp":33}]}}}"#;
        let HbbHttpResponse::Data(auth) = HbbHttpResponse::<AuthBody>::parse(body).unwrap() else {
            panic!("expected a valid account response");
        };
        assert_eq!(auth.user.status, UserStatus::Unverified);
        assert!(auth.user.info.settings.email_alarm_notification);
        assert!(!auth.user.info.settings.email_verification);
        assert_eq!(auth.user.info.other["theme"], "dark");
        let encoded = nextjson::to_value(&auth).unwrap();
        assert_eq!(encoded["type"].as_str(), Some("access_token"));
        assert_eq!(encoded["user"]["status"].as_i64(), Some(-1));
        let info = &encoded["user"]["info"];
        assert_eq!(info["email_alarm_notification"].as_bool(), Some(true));
        assert_eq!(info["login_device_whitelist"][0]["info"]["type"].as_str(), Some("client"));
        assert!(info.get("settings").is_none());
        assert_eq!(
            nextjson::from_str::<UserPayload>(r#"{"name":"a","info":{}}"#)
                .unwrap()
                .status,
            UserStatus::Normal
        );
        assert!(nextjson::from_str::<UserStatus>("3").is_err());
    }

    #[test]
    fn oidc_auth_url_is_validated() {
        assert!(matches!(
            HbbHttpResponse::<OidcAuthUrl>::parse(r#"{"code":"1","url":"relative/path"}"#).unwrap(),
            HbbHttpResponse::DataTypeFormat
        ));
        let response = HbbHttpResponse::<OidcAuthUrl>::parse(
            r#"{"code":"1","url":"https://id.example/login"}"#,
        )
        .unwrap();
        assert!(
            matches!(response, HbbHttpResponse::Data(auth) if auth.url.host_str() == Some("id.example"))
        );
    }
}

impl OidcSession {
    fn new() -> Self {
        Self {
            state_msg: REQUESTING_ACCOUNT_AUTH,
            failed_msg: "".to_owned(),
            code_url: None,
            auth_body: None,
            auth_attempt: 0,
            running: false,
            query_timeout: Duration::from_secs(QUERY_TIMEOUT_SECS),
        }
    }

    fn auth(
        api_server: &str,
        op: &str,
        id: &str,
        uuid: &str,
    ) -> ResultType<HbbHttpResponse<OidcAuthUrl>> {
        let body = nextjson::json!({
            "op": op,
            "id": id,
            "uuid": uuid,
            "deviceInfo": crate::ui_interface::get_login_device_info(),
            "apiDomain": api_server,
        })
        .to_string();
        let resp = crate::post_request_sync(format!("{}/api/oidc/auth", api_server), body, "")?;
        HbbHttpResponse::parse(&resp)
    }

    fn query(
        api_server: &str,
        code: &str,
        id: &str,
        uuid: &str,
    ) -> ResultType<HbbHttpResponse<AuthBody>> {
        let url = Url::parse_with_params(
            &format!("{}/api/oidc/auth-query", api_server),
            &[("code", code), ("id", id), ("uuid", uuid)],
        )?;
        #[derive(NsonDeserialize)]
        struct HttpResponseBody {
            body: String,
        }

        let resp =
            crate::http_request_sync(url.to_string(), "GET".to_owned(), None, "{}".to_owned())?;
        let resp = nextjson::from_str::<HttpResponseBody>(&resp)
            .map_err(|e| hbb_common::anyhow::anyhow!("{e}"))?;
        HbbHttpResponse::parse(&resp.body)
    }

    fn reset(&mut self) {
        self.state_msg = REQUESTING_ACCOUNT_AUTH;
        self.failed_msg = "".to_owned();
        self.running = false;
        self.code_url = None;
        self.auth_body = None;
    }

    fn before_task(&mut self) {
        self.reset();
        self.running = true;
    }

    fn after_task(&mut self) {
        self.running = false;
    }

    fn start_auth_attempt(&mut self) -> u64 {
        self.auth_attempt = self.auth_attempt.wrapping_add(1);
        self.auth_attempt
    }

    fn cancel_auth_attempt(&mut self) {
        self.auth_attempt = self.auth_attempt.wrapping_add(1);
    }

    fn is_current_auth_attempt(&self, auth_attempt: u64) -> bool {
        self.auth_attempt == auth_attempt
    }

    fn auth_attempt_is_current(auth_attempt: u64) -> bool {
        OIDC_SESSION
            .read()
            .unwrap()
            .is_current_auth_attempt(auth_attempt)
    }

    fn set_state_if_current(auth_attempt: u64, state_msg: &'static str, failed_msg: String) {
        let mut session = OIDC_SESSION.write().unwrap();
        if session.is_current_auth_attempt(auth_attempt) {
            session.set_state(state_msg, failed_msg);
        }
    }

    fn sleep(secs: f32) {
        std::thread::sleep(std::time::Duration::from_secs_f32(secs));
    }

    fn auth_task(
        api_server: String,
        op: String,
        id: String,
        uuid: String,
        remember_me: bool,
        auth_attempt: u64,
    ) {
        let auth_request_res = Self::auth(&api_server, &op, &id, &uuid);
        if !Self::auth_attempt_is_current(auth_attempt) {
            return;
        }
        let code_url = match auth_request_res {
            Ok(HbbHttpResponse::<_>::Data(code_url)) => code_url,
            Ok(HbbHttpResponse::<_>::Error(err)) => {
                Self::set_state_if_current(auth_attempt, REQUESTING_ACCOUNT_AUTH, err);
                return;
            }
            Ok(_) => {
                Self::set_state_if_current(
                    auth_attempt,
                    REQUESTING_ACCOUNT_AUTH,
                    "Invalid auth response".to_owned(),
                );
                return;
            }
            Err(err) => {
                Self::set_state_if_current(auth_attempt, REQUESTING_ACCOUNT_AUTH, err.to_string());
                return;
            }
        };

        {
            let mut session = OIDC_SESSION.write().unwrap();
            if !session.is_current_auth_attempt(auth_attempt) {
                return;
            }
            session.set_state(WAITING_ACCOUNT_AUTH, "".to_owned());
            session.code_url = Some(code_url.clone());
        }

        let begin = Instant::now();
        let query_timeout = OIDC_SESSION.read().unwrap().query_timeout;
        while Self::auth_attempt_is_current(auth_attempt) && begin.elapsed() < query_timeout {
            let query_result = Self::query(&api_server, &code_url.code, &id, &uuid);
            if !Self::auth_attempt_is_current(auth_attempt) {
                return;
            }
            match query_result {
                Ok(HbbHttpResponse::<_>::Data(auth_body)) => {
                    let mut session = OIDC_SESSION.write().unwrap();
                    if !session.is_current_auth_attempt(auth_attempt) {
                        return;
                    }
                    if auth_body.r#type == "access_token" {
                        if remember_me {
                            LocalConfig::set_option(
                                "access_token".to_owned(),
                                auth_body.access_token.clone(),
                            );
                            LocalConfig::set_option(
                                "user_info".to_owned(),
                                nextjson::json!({
                                    "name": auth_body.user.name,
                                    "display_name": auth_body.user.display_name,
                                    "avatar": auth_body.user.avatar,
                                    "status": auth_body.user.status
                                })
                                .to_string(),
                            );
                        }
                    }
                    session.set_state(LOGIN_ACCOUNT_AUTH, "".to_owned());
                    session.auth_body = Some(auth_body);
                    return;
                }
                Ok(HbbHttpResponse::<_>::Error(err)) => {
                    if err.contains("No authed oidc is found") {
                        // ignore, keep querying
                    } else {
                        Self::set_state_if_current(auth_attempt, WAITING_ACCOUNT_AUTH, err);
                        return;
                    }
                }
                Ok(_) => {
                    // ignore
                }
                Err(err) => {
                    log::trace!("Failed query oidc {}", err);
                    // ignore
                }
            }
            Self::sleep(QUERY_INTERVAL_SECS);
        }

        if begin.elapsed() >= query_timeout && Self::auth_attempt_is_current(auth_attempt) {
            Self::set_state_if_current(auth_attempt, WAITING_ACCOUNT_AUTH, "timeout".to_owned());
        }
    }

    fn set_state(&mut self, state_msg: &'static str, failed_msg: String) {
        self.state_msg = state_msg;
        self.failed_msg = failed_msg;
    }

    fn wait_stop_querying() {
        let wait_secs = 0.3;
        while OIDC_SESSION.read().unwrap().running {
            Self::sleep(wait_secs);
        }
    }

    pub fn account_auth(
        api_server: String,
        op: String,
        id: String,
        uuid: String,
        remember_me: bool,
    ) {
        let auth_attempt = OIDC_SESSION.write().unwrap().start_auth_attempt();
        Self::wait_stop_querying();
        {
            let mut session = OIDC_SESSION.write().unwrap();
            if !session.is_current_auth_attempt(auth_attempt) {
                return;
            }
            session.before_task();
        }
        std::thread::spawn(move || {
            Self::auth_task(api_server, op, id, uuid, remember_me, auth_attempt);
            OIDC_SESSION.write().unwrap().after_task();
        });
    }

    fn get_result_(&self) -> AuthResult {
        AuthResult {
            state_msg: self.state_msg.to_string(),
            failed_msg: self.failed_msg.clone(),
            url: self.code_url.as_ref().map(|x| x.url.to_string()),
            auth_body: self.auth_body.clone(),
        }
    }

    pub fn auth_cancel() {
        OIDC_SESSION.write().unwrap().cancel_auth_attempt();
    }

    pub fn get_result() -> AuthResult {
        OIDC_SESSION.read().unwrap().get_result_()
    }
}
