use std::io;

#[cfg(unix)]
use hbb_common::tokio::net::UnixListener;
#[cfg(unix)]
pub use hbb_common::tokio::net::UnixStream as Client;
#[cfg(unix)]
pub use hbb_common::tokio::net::UnixStream as Server;

#[cfg(unix)]
pub struct Incoming(UnixListener);

#[cfg(unix)]
impl Incoming {
    pub(super) fn bind(path: &str) -> io::Result<Self> {
        UnixListener::bind(path).map(Self)
    }

    pub async fn next(&mut self) -> Option<io::Result<Server>> {
        Some(self.0.accept().await.map(|(stream, _)| stream))
    }
}

#[cfg(unix)]
pub(super) async fn connect(path: &str) -> io::Result<Client> {
    Client::connect(path).await
}

#[cfg(windows)]
pub use named_pipe::{Client, Incoming, Server};
#[cfg(windows)]
pub(super) use named_pipe::{PipeSecurity, connect};

#[cfg(windows)]
mod named_pipe {
    // The listener rotation and busy retry follow parity-tokio-ipc by Nikolay Volf.
    // See the MIT notice in flutter/assets/licenses/native-dependency-notices.txt.
    use super::io;
    pub use hbb_common::tokio::net::windows::named_pipe::{
        NamedPipeClient as Client, NamedPipeServer as Server,
    };
    use hbb_common::tokio::{
        net::windows::named_pipe::{ClientOptions, ServerOptions},
        time::{Duration, sleep},
    };
    use std::{mem, ptr};
    use windows::{
        Win32::{
            Foundation::{ERROR_PIPE_BUSY, HLOCAL, LocalFree},
            Security::{
                Authorization::{
                    ConvertStringSecurityDescriptorToSecurityDescriptorW, SDDL_REVISION_1,
                },
                PSECURITY_DESCRIPTOR, SECURITY_ATTRIBUTES,
            },
        },
        core::PCWSTR,
    };

    pub(crate) struct PipeSecurity(PSECURITY_DESCRIPTOR);

    impl PipeSecurity {
        pub(crate) fn from_sddl(sddl: &str) -> io::Result<Self> {
            let text: Vec<_> = sddl.encode_utf16().chain([0]).collect();
            let mut descriptor = PSECURITY_DESCRIPTOR::default();
            // SAFETY: `text` is NUL-terminated and `descriptor` is writable.
            unsafe {
                ConvertStringSecurityDescriptorToSecurityDescriptorW(
                    PCWSTR(text.as_ptr()),
                    SDDL_REVISION_1,
                    &mut descriptor,
                    None,
                )
            }
            .map_err(io::Error::other)?;
            Ok(Self(descriptor))
        }
    }

    // SAFETY: The descriptor is a uniquely owned, self-relative LocalAlloc allocation.
    // Windows can use it and free it on any thread.
    unsafe impl Send for PipeSecurity {}

    impl Drop for PipeSecurity {
        fn drop(&mut self) {
            // SAFETY: ConvertStringSecurityDescriptorToSecurityDescriptorW transferred ownership.
            unsafe { LocalFree(Some(HLOCAL(self.0.0))) };
        }
    }

    pub struct Incoming {
        path: String,
        listener: Server,
        security: Option<PipeSecurity>,
    }

    impl Incoming {
        pub(crate) fn bind(path: &str, security: Option<PipeSecurity>) -> io::Result<Self> {
            let listener = create_server(path, true, security.as_ref())?;
            Ok(Self {
                path: path.into(),
                listener,
                security,
            })
        }

        async fn accept(&mut self) -> io::Result<Server> {
            self.listener.connect().await?;
            let next = create_server(&self.path, false, self.security.as_ref())?;
            Ok(mem::replace(&mut self.listener, next))
        }

        pub async fn next(&mut self) -> Option<io::Result<Server>> {
            Some(self.accept().await)
        }
    }

    fn create_server(
        path: &str,
        first: bool,
        security: Option<&PipeSecurity>,
    ) -> io::Result<Server> {
        let mut attributes = security.map(|security| SECURITY_ATTRIBUTES {
            nLength: mem::size_of::<SECURITY_ATTRIBUTES>() as u32,
            lpSecurityDescriptor: security.0.0,
            bInheritHandle: false.into(),
        });
        let attributes = attributes
            .as_mut()
            .map_or(ptr::null_mut(), |attrs| ptr::from_mut(attrs).cast());
        // SAFETY: The attributes, if present, and their descriptor outlive the synchronous call.
        unsafe {
            ServerOptions::new()
                .first_pipe_instance(first)
                .in_buffer_size(65_536)
                .out_buffer_size(65_536)
                .create_with_security_attributes_raw(path, attributes)
        }
    }

    pub(crate) async fn connect(path: &str) -> io::Result<Client> {
        loop {
            match ClientOptions::new().open(path) {
                Err(err) if err.raw_os_error() == Some(ERROR_PIPE_BUSY.0 as i32) => {
                    sleep(Duration::from_millis(50)).await;
                }
                outcome => return outcome,
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use hbb_common::tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        time::{Duration, timeout},
    };

    #[tokio::test]
    async fn accepts_another_connection_while_the_first_is_open() {
        let dir = tempfile::tempdir().unwrap();
        #[cfg(unix)]
        let path = dir.path().join("ipc").to_string_lossy().into_owned();
        #[cfg(windows)]
        let path = format!(
            r"\\.\pipe\rustviewer-transport-test-{}-{}",
            std::process::id(),
            dir.path().file_name().unwrap().to_string_lossy()
        );
        #[cfg(unix)]
        let bind = || Incoming::bind(&path);
        #[cfg(windows)]
        let bind = || {
            let security = crate::ipc::ipc_auth::portable_service_listener_security_attributes()?;
            Incoming::bind(&path, Some(security))
        };

        let mut incoming = bind().unwrap();
        assert!(bind().is_err());
        timeout(Duration::from_secs(5), async {
            let mut first = connect(&path).await.unwrap();
            let mut first_server = incoming.next().await.unwrap().unwrap();
            let mut second = connect(&path).await.unwrap();
            let mut second_server = incoming.next().await.unwrap().unwrap();
            first.write_u8(7).await.unwrap();
            second_server.write_u8(9).await.unwrap();
            assert_eq!(first_server.read_u8().await.unwrap(), 7);
            assert_eq!(second.read_u8().await.unwrap(), 9);
        })
        .await
        .unwrap();
    }
}
