use hbb_common::{config, log};
use jni::{
    EnvUnowned,
    errors::{Result as JniResult, ThrowRuntimeExAndDefault},
    objects::{JClass, JString},
    sys::jboolean,
};

use crate::start_server;
use std::sync::{
    Once,
    atomic::{AtomicBool, Ordering},
};

static ANDROID_SERVER: Once = Once::new();
static MEDIA_PROJECTION_READY: AtomicBool = AtomicBool::new(false);

pub(crate) fn media_projection_ready() -> bool {
    MEDIA_PROJECTION_READY.load(Ordering::Acquire)
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_setMediaProjectionReady(
    _env: EnvUnowned,
    _class: JClass,
    ready: jboolean,
) {
    MEDIA_PROJECTION_READY.store(ready, Ordering::Release);
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_startServer(
    mut env: EnvUnowned,
    _class: JClass,
    app_dir: JString,
    home_dir: JString,
    custom_client_config: JString,
) {
    log::debug!("startServer from jvm");
    env.with_env(|env| -> JniResult<()> {
        let app_dir = app_dir.try_to_string(env)?;
        let home_dir = home_dir.try_to_string(env)?;
        let custom_client_config = custom_client_config.try_to_string(env)?;
        *config::APP_DIR.write().unwrap() = app_dir;
        *config::APP_HOME_DIR.write().unwrap() = home_dir;
        if !custom_client_config.is_empty() {
            crate::read_custom_client(&custom_client_config);
        }
        // The Rust runtime outlives individual Android service instances.
        ANDROID_SERVER.call_once(|| {
            std::thread::spawn(|| start_server(true));
        });
        Ok(())
    })
    .resolve::<ThrowRuntimeExAndDefault>();
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_startService(_env: EnvUnowned, _class: JClass) {
    log::debug!("startService from jvm");
    config::Config::set_option("stop-service".into(), "".into());
    crate::rendezvous_mediator::reset_needs_deploy_notification();
    crate::rendezvous_mediator::RendezvousMediator::restart();
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_translateLocale<'local>(
    mut env: EnvUnowned<'local>,
    _class: JClass,
    locale: JString,
    input: JString,
) -> JString<'local> {
    env.with_env(|env| {
        let input = input.try_to_string(env)?;
        let locale = locale.try_to_string(env)?;
        JString::from_str(env, crate::client::translate_locale(input, &locale))
    })
    .resolve::<ThrowRuntimeExAndDefault>()
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_refreshScreen(_env: EnvUnowned, _class: JClass) {
    crate::server::video_service::refresh()
}

/// Close outgoing sessions when the UI goes away but the process may not,
/// so a session cannot outlive the UI that is able to close it.
#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_closeAllSessions(_env: EnvUnowned, _class: JClass) {
    let closed = crate::flutter::sessions::close_all_sessions();
    if closed > 0 {
        log::info!("closed {} outgoing session(s)", closed);
    }
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_getLocalOption<'local>(
    mut env: EnvUnowned<'local>,
    _class: JClass,
    key: JString,
) -> JString<'local> {
    env.with_env(|env| {
        let key = key.try_to_string(env)?;
        JString::from_str(env, crate::ui_interface::get_local_option(key))
    })
    .resolve::<ThrowRuntimeExAndDefault>()
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_getBuildinOption<'local>(
    mut env: EnvUnowned<'local>,
    _class: JClass,
    key: JString,
) -> JString<'local> {
    env.with_env(|env| {
        let key = key.try_to_string(env)?;
        JString::from_str(env, crate::ui_interface::get_builtin_option(&key))
    })
    .resolve::<ThrowRuntimeExAndDefault>()
}

#[unsafe(no_mangle)]
pub extern "system" fn Java_ffi_FFI_isServiceClipboardEnabled(
    _env: EnvUnowned,
    _class: JClass,
) -> jboolean {
    jboolean::from(crate::server::is_clipboard_service_ok())
}
