#[cfg(not(target_os = "ios"))]
use crate::server::{ConnectionMeta, ServerPtr};
use hbb_common::{
    config::{Config, CONNECT_TIMEOUT},
    tcp, ResultType, Stream,
};
#[cfg(not(target_os = "ios"))]
use hbb_common::{
    config::{keys::OPTION_DIRECT_SERVER, option2bool},
    log, tokio,
};
use rustviewer_address::direct::{self, Endpoint};
#[cfg(not(target_os = "ios"))]
use rustviewer_address::direct::{Listener, PeerId};
use std::{net::SocketAddr, time::Duration};
#[cfg(not(target_os = "ios"))]
use std::{
    net::{IpAddr, Ipv4Addr, Ipv6Addr},
    sync::RwLock,
};

#[cfg(not(target_os = "ios"))]
struct BoundListener {
    port: u16,
    peer: PeerId,
    ipv4: bool,
    ipv6: bool,
}

#[cfg(not(target_os = "ios"))]
static BOUND_LISTENER: RwLock<Option<BoundListener>> = RwLock::new(None);

#[cfg(not(target_os = "ios"))]
struct PublishedListener;

#[cfg(not(target_os = "ios"))]
impl Drop for PublishedListener {
    fn drop(&mut self) {
        *BOUND_LISTENER.write().unwrap() = None;
    }
}

pub(crate) async fn connect(endpoint: Endpoint) -> ResultType<(Stream, Option<Vec<u8>>)> {
    let local = Config::get_any_listen_addr(endpoint.socket_addr().is_ipv4());
    let key = endpoint.public_key().map(|key| key.to_vec());
    let peer = direct::connect(endpoint, Duration::from_millis(CONNECT_TIMEOUT))
        .await
        .map_err(|error| {
            if error.kind() == std::io::ErrorKind::TimedOut {
                hbb_common::anyhow::anyhow!("QUIC connection timed out. Check the remote address, UDP port and firewall.")
            } else {
                error.into()
            }
        })?;
    Ok((
        Stream::Tcp(tcp::FramedStream::from_secure_transport(peer, local)),
        key,
    ))
}

pub(crate) async fn connect_tcp(target: String) -> ResultType<Stream> {
    let upstream = Config::get_option("direct-dns-server");
    if upstream.is_empty() || Config::is_proxy() || !rustviewer_address::is_dns_endpoint(&target) {
        return hbb_common::socket_client::connect_tcp_local(target, None, CONNECT_TIMEOUT).await;
    }
    let upstream: SocketAddr = upstream.parse()?;
    if upstream.port() == 0 || upstream.ip().is_unspecified() || upstream.ip().is_multicast() {
        hbb_common::bail!("Direct DNS server requires a valid IP address and port");
    }
    let stream = hbb_common::timeout(CONNECT_TIMEOUT, async {
        let addresses = rustviewer_address::dns::lookup(&target, upstream).await?;
        let attempt_timeout = CONNECT_TIMEOUT / 2;
        tcp::FramedStream::connect_addresses(addresses, None, attempt_timeout)
            .await?
            .ok_or_else(|| hbb_common::anyhow::anyhow!("Failed to connect to {target}"))
    })
    .await??;
    Ok(Stream::Tcp(stream))
}

#[cfg(not(target_os = "ios"))]
fn direct_port() -> Option<u16> {
    #[cfg(target_os = "android")]
    if !crate::flutter_ffi_android::media_projection_ready() {
        return None;
    }
    (option2bool(
        OPTION_DIRECT_SERVER,
        &Config::get_option(OPTION_DIRECT_SERVER),
    ) && !option2bool("stop-service", &Config::get_option("stop-service"))
        && !crate::platform::installing_service()
        && !crate::is_udp_disabled())
    .then(|| u16::try_from(crate::rendezvous_mediator::get_direct_port()).ok())
    .flatten()
}

#[cfg(not(target_os = "ios"))]
pub(crate) fn shareable_addresses() -> Vec<String> {
    let (port, peer, ipv4, ipv6) = {
        let bound = BOUND_LISTENER.read().unwrap();
        let Some(bound) = bound
            .as_ref()
            .filter(|bound| Some(bound.port) == direct_port())
        else {
            return Vec::new();
        };
        (bound.port, bound.peer, bound.ipv4, bound.ipv6)
    };
    active_ips()
        .into_iter()
        .filter(|ip| if ip.is_ipv4() { ipv4 } else { ipv6 })
        .filter(|ip| !ip.is_loopback())
        .collect::<std::collections::BTreeSet<_>>()
        .into_iter()
        .filter_map(|ip| Endpoint::new(SocketAddr::new(ip, port), peer))
        .map(|endpoint| endpoint.multiaddr().to_string())
        .collect()
}

#[cfg(not(any(windows, target_os = "ios")))]
fn active_ips() -> Vec<IpAddr> {
    default_net::get_interfaces()
        .into_iter()
        .filter(|interface| interface.is_up())
        .flat_map(|interface| {
            interface
                .ipv4
                .into_iter()
                .map(|network| IpAddr::V4(network.addr))
                .chain(
                    interface
                        .ipv6
                        .into_iter()
                        .map(|network| IpAddr::V6(network.addr)),
                )
        })
        .collect()
}

#[cfg(windows)]
fn active_ips() -> Vec<IpAddr> {
    use windows::Win32::{
        Foundation::NO_ERROR,
        NetworkManagement::{
            IpHelper::{
                FreeMibTable, GetIfEntry2Ex, GetUnicastIpAddressTable,
                MibIfEntryNormalWithoutStatistics, MIB_IF_ROW2, MIB_UNICASTIPADDRESS_ROW,
                MIB_UNICASTIPADDRESS_TABLE,
            },
            Ndis::IfOperStatusUp,
        },
        Networking::WinSock::{IpDadStatePreferred, AF_INET, AF_INET6, AF_UNSPEC},
    };

    let mut table: *mut MIB_UNICASTIPADDRESS_TABLE = std::ptr::null_mut();
    // SAFETY: The out-pointer is writable. On success Windows owns the layout
    // of the returned flexible array and requires the caller to free it.
    let status = unsafe { GetUnicastIpAddressTable(AF_UNSPEC, &mut table) };
    if status != NO_ERROR || table.is_null() {
        return Vec::new();
    }

    let mut addresses = Vec::new();
    let mut interfaces = std::collections::HashMap::new();
    // SAFETY: NumEntries describes the initialized rows in this allocation.
    let rows = unsafe {
        std::slice::from_raw_parts(
            std::ptr::addr_of!((*table).Table).cast::<MIB_UNICASTIPADDRESS_ROW>(),
            (*table).NumEntries as usize,
        )
    };
    for row in rows {
        if row.DadState != IpDadStatePreferred || row.SkipAsSource {
            continue;
        }
        let up = interfaces.entry(row.InterfaceIndex).or_insert_with(|| {
            let mut interface = MIB_IF_ROW2 {
                InterfaceIndex: row.InterfaceIndex,
                ..Default::default()
            };
            // SAFETY: GetIfEntry2Ex reads the index and fills this writable row.
            let status =
                unsafe { GetIfEntry2Ex(MibIfEntryNormalWithoutStatistics, &mut interface) };
            status == NO_ERROR && interface.OperStatus == IfOperStatusUp
        });
        if !*up {
            continue;
        }
        // SAFETY: The family tag determines which address member is initialized.
        let ip = unsafe {
            match row.Address.si_family {
                AF_INET => {
                    Ipv4Addr::from(row.Address.Ipv4.sin_addr.S_un.S_addr.to_ne_bytes()).into()
                }
                AF_INET6 => Ipv6Addr::from(row.Address.Ipv6.sin6_addr.u.Byte).into(),
                _ => continue,
            }
        };
        addresses.push(ip);
    }
    // SAFETY: The table came from GetUnicastIpAddressTable and its rows are no longer used.
    unsafe { FreeMibTable(table.cast()) };
    addresses
}

#[cfg(not(target_os = "ios"))]
fn listen(port: u16) -> ResultType<(Listener, PublishedListener)> {
    let (mut secret, public) = Config::get_key_pair();
    let listener = secret
        .get_mut(..32)
        .ok_or_else(|| std::io::Error::other("missing host identity seed"))
        .and_then(Listener::new);
    use hbb_common::sodiumoxide::utils::memzero;
    memzero(&mut secret);
    let mut listener = listener?;
    let peer = listener.local_peer_id();
    let expected =
        Endpoint::from_public_key(SocketAddr::new(Ipv4Addr::LOCALHOST.into(), port), &public);
    if expected.is_none_or(|endpoint| endpoint.peer_id() != peer) {
        hbb_common::bail!("direct QUIC host identity does not match the configured public key");
    }
    let v4 = listener.listen_on(SocketAddr::new(IpAddr::V4(Ipv4Addr::UNSPECIFIED), port));
    let v6 = listener.listen_on(SocketAddr::new(IpAddr::V6(Ipv6Addr::UNSPECIFIED), port));
    let (bound_v4, bound_v6) = (v4.is_ok(), v6.is_ok());
    v4.or(v6)?;
    *BOUND_LISTENER.write().unwrap() = Some(BoundListener {
        port,
        peer,
        ipv4: bound_v4,
        ipv6: bound_v6,
    });
    Ok((listener, PublishedListener))
}

#[cfg(not(target_os = "ios"))]
pub(crate) async fn serve(server: ServerPtr) {
    let mut retry = tokio::time::interval(Duration::from_secs(1));
    loop {
        retry.tick().await;
        let Some(port) = direct_port() else { continue };
        let (mut listener, _published) = match listen(port) {
            Ok(listener) => listener,
            Err(error) => {
                log::warn!("Failed to listen for direct QUIC on UDP port {port}: {error}");
                tokio::time::sleep(Duration::from_secs(5)).await;
                continue;
            }
        };
        log::info!("Direct libp2p QUIC listener started on UDP port {port}");
        loop {
            tokio::select! {
                _ = retry.tick() => {
                    if direct_port() != Some(port) { break; }
                }
                result = listener.accept() => {
                    let (peer, local, remote) = match result {
                        Ok(peer) => peer,
                        Err(error) => {
                            log::warn!("Direct libp2p QUIC listener closed: {error}");
                            break;
                        }
                    };
                    if direct_port() != Some(port) { break; }
                    let stream = Stream::Tcp(tcp::FramedStream::from_secure_transport(peer, local));
                    let server = server.clone();
                    tokio::spawn(async move {
                        if let Err(error) = crate::server::create_tcp_connection(
                            server, stream, remote, false, ConnectionMeta::default(),
                        ).await {
                            log::debug!("Direct libp2p QUIC session ended: {error}");
                        }
                    });
                }
            }
        }
    }
}

#[cfg(all(
    test,
    feature = "flutter",
    any(target_os = "windows", target_os = "linux", target_os = "macos")
))]
mod tests {
    use super::*;
    use crate::{
        client::{Client, Interface, LOGIN_MSG_PASSWORD_WRONG},
        flutter::FlutterHandler,
        ui_session_interface::Session,
    };
    use base::{
        config::keys::OPTION_DISABLE_UDP,
        message_proto::{login_response, message, video_frame, Message},
    };
    use hbb_common::{
        anyhow::Context,
        config::{self, LocalConfig, Socks5Server},
        futures::StreamExt,
        protobuf::Message as _,
        rendezvous_proto::ConnType,
        tokio::io::{AsyncReadExt, AsyncWriteExt},
    };

    type Controller = Session<FlutterHandler>;

    fn controller(id: String, kind: ConnType, force_relay: bool) -> Controller {
        let controller = Controller::default();
        let mut login = controller.lc.write().unwrap();
        login.initialize(id, kind, None, force_relay, None, None, None);
        login.set_option("codec-preference".into(), "vp8".into());
        drop(login);
        controller
    }

    async fn next_message(stream: &mut Stream) -> ResultType<Message> {
        let bytes = stream
            .next_timeout(8000)
            .await
            .context("missing session frame")??;
        Ok(Message::parse_from_bytes(&bytes)?)
    }

    async fn check_tcp_with_custom_dns(port: u16) -> ResultType<()> {
        let dns = tokio::net::TcpListener::bind((Ipv4Addr::LOCALHOST, 0)).await?;
        Config::set_option("direct-dns-server".into(), dns.local_addr()?.to_string());
        let target = format!("desktop-rustviewer.test:{port}");
        let serve_dns = async {
            let mut types = std::collections::BTreeSet::new();
            for _ in 0..2 {
                let (mut stream, _) = dns.accept().await?;
                let size = stream.read_u16().await?;
                let mut query = vec![0; usize::from(size)];
                stream.read_exact(&mut query).await?;
                let question = b"\x12desktop-rustviewer\x04test\x00";
                assert_eq!(&query[12..12 + question.len()], question);
                let end = 12 + question.len() + 4;
                let kind = u16::from_be_bytes(query[end - 4..end - 2].try_into()?);
                types.insert(kind);
                let mut response = query[..end].to_vec();
                response[2..12].copy_from_slice(&[
                    0x81,
                    0x80,
                    0,
                    1,
                    0,
                    u8::from(kind == 1),
                    0,
                    0,
                    0,
                    0,
                ]);
                if kind == 1 {
                    // The answer points at the question name and supplies 127.0.0.1.
                    response.extend_from_slice(&[
                        0xc0, 0x0c, 0, 1, 0, 1, 0, 0, 0, 60, 0, 4, 127, 0, 0, 1,
                    ]);
                }
                stream.write_u16(response.len().try_into()?).await?;
                stream.write_all(&response).await?;
            }
            assert_eq!(types.into_iter().collect::<Vec<_>>(), [1, 28]);
            Ok::<_, hbb_common::anyhow::Error>(())
        };
        let client = async {
            let kind = ConnType::FILE_TRANSFER;
            let ((mut stream, direct, key, _, transport), _) = Client::start(
                &target,
                "",
                "",
                kind,
                controller(target.clone(), kind, false),
            )
            .await?;
            assert!(direct && key.is_none());
            assert_eq!(transport, "TCP");
            assert!(matches!(
                next_message(&mut stream).await?.union,
                Some(message::Union::Hash(_))
            ));
            Ok(())
        };
        let result = tokio::time::timeout(Duration::from_secs(8), async {
            tokio::try_join!(serve_dns, client)
        })
        .await;
        Config::set_option("direct-dns-server".into(), String::new());
        result??;
        println!("Direct TCP session reached the login challenge after A and AAAA queries to the configured TCP DNS server");
        Ok(())
    }

    async fn login(
        id: &str,
        kind: ConnType,
        password: &str,
        key: &[u8],
    ) -> ResultType<(Stream, login_response::Union)> {
        let controller = controller(id.to_owned(), kind, false);
        let ((mut stream, direct, peer_key, kcp, transport), _) =
            Client::start(&controller.get_id(), "", "", kind, controller.clone()).await?;
        assert!(direct && stream.is_secured() && kcp.is_none());
        assert_eq!(transport, "libp2p QUIC");
        assert_eq!(peer_key.as_deref(), Some(key));
        let Some(message::Union::Hash(challenge)) = next_message(&mut stream).await?.union else {
            hbb_common::bail!("expected the session login challenge");
        };
        assert!(
            controller
                .handle_hash(password, challenge, &mut stream)
                .await
        );
        let response = tokio::time::timeout(Duration::from_secs(8), async {
            loop {
                if let Some(message::Union::LoginResponse(response)) =
                    next_message(&mut stream).await?.union
                {
                    return response.union.context("empty session login response");
                }
            }
        })
        .await??;
        Ok((stream, response))
    }

    #[test]
    fn authenticated_lan_session_uses_production_entrypoints() -> ResultType<()> {
        const CHILD: &str = "RUSTVIEWER_TEST_DIRECT_CHILD";
        if std::env::var_os(CHILD).is_none() {
            let status = std::process::Command::new(std::env::current_exe()?)
                .args([
                    "--exact",
                    "peer_direct::tests::authenticated_lan_session_uses_production_entrypoints",
                    "--nocapture",
                ])
                .env(CHILD, "1")
                .status()?;
            assert!(status.success());
            return Ok(());
        }

        crate::common::init_product();
        *config::APP_NAME.write().unwrap() = format!("RustViewerQuicTest{}", std::process::id());
        hbb_common::init_log("");
        let video = std::env::var_os("RUSTVIEWER_TEST_DIRECT_CAPTURE").is_some();
        let password = format!("test-{}", uuid::Uuid::new_v4());
        let socket = std::net::UdpSocket::bind((Ipv4Addr::LOCALHOST, 0))?;
        let port = socket.local_addr()?.port();
        drop(socket);
        Config::set_options(std::collections::HashMap::from([
            (OPTION_DIRECT_SERVER.into(), "Y".into()),
            ("direct-access-port".into(), port.to_string()),
            ("approve-mode".into(), "password".into()),
            (
                "verification-method".into(),
                "use-permanent-password".into(),
            ),
            ("enable-audio".into(), "N".into()),
            ("enable-keyboard".into(), "N".into()),
            ("enable-clipboard".into(), "N".into()),
            ("allow-hide-cm".into(), "Y".into()),
        ]));
        assert!(Config::set_permanent_password(&password));
        std::thread::spawn(|| {
            if let Err(error) = crate::ipc::start("") {
                eprintln!("Main IPC fixture failed: {error:#}");
            }
        });

        tokio::runtime::Runtime::new()?.block_on(async {
            tokio::time::timeout(Duration::from_secs(4), async {
                while crate::ipc::connect(250, "").await.is_err() {
                    tokio::time::sleep(Duration::from_millis(20)).await;
                }
            }).await.context("main IPC fixture did not start")?;
            let mut cm = crate::ipc::new_listener("_cm").await?;
            let (closed, mut closed_sessions) = tokio::sync::mpsc::unbounded_channel();
            let cm = tokio::spawn(async move {
                while let Some(Ok(stream)) = cm.next().await {
                    let closed = closed.clone();
                    tokio::spawn(async move {
                        use crate::ipc::Data;
                        let mut stream = crate::ipc::Connection::new(stream);
                        let mut authorized = false;
                        while let Ok(Some(data)) = stream.next().await {
                            if let Data::Login { authorized: allowed, .. } = data {
                                authorized = allowed;
                            } else if matches!(data, Data::Close) {
                                let _ = closed.send(authorized);
                                break;
                            }
                        }
                    });
                }
            });
            let server = crate::server::new_for_test();
            let tcp_server = cfg!(feature = "legacy-network")
                .then(|| tokio::spawn(crate::rendezvous_mediator::direct_server(server.clone())));
            let quic_server = tokio::spawn(serve(server));
            let addresses = tokio::time::timeout(Duration::from_secs(4), async {
                loop {
                    if BOUND_LISTENER.read().unwrap().is_some() {
                        break shareable_addresses();
                    }
                    tokio::time::sleep(Duration::from_millis(20)).await;
                }
            })
            .await?;
            let shared_over_ipc = tokio::task::spawn_blocking(
                crate::flutter_ffi::main_get_direct_quic_addresses,
            )
            .await?;
            assert_eq!(shared_over_ipc.lines().collect::<Vec<_>>(), addresses);
            let key = Config::get_key_pair().1;
            for address in &addresses {
                let endpoint = Endpoint::parse(address).context("invalid shared QUIC address")?;
                assert_eq!(endpoint.socket_addr().port(), port);
                assert_eq!(
                    endpoint.public_key().as_ref().map(|key| &key[..]),
                    Some(key.as_slice())
                );
            }
            let endpoint = if video {
                let route = std::net::UdpSocket::bind((Ipv4Addr::UNSPECIFIED, 0))?;
                // UDP connect chooses a source address without sending a packet.
                route.connect((Ipv4Addr::new(192, 0, 2, 1), 9))?;
                let local_ip = route.local_addr()?.ip();
                addresses
                    .iter()
                    .filter_map(|address| Endpoint::parse(address))
                    .find(|address| address.socket_addr().ip() == local_ip)
                    .context("no shared QUIC address on the default IPv4 interface")?
            } else {
                Endpoint::from_public_key((Ipv4Addr::LOCALHOST, port).into(), &key)
                    .context("invalid local QUIC address")?
            };
            let shared = endpoint.multiaddr().to_string();
            let id = endpoint.to_string();
            let kind = if video {
                ConnType::DEFAULT_CONN
            } else {
                ConnType::FILE_TRANSFER
            };
            let wrong_key = [1; 32];
            let wrong = Endpoint::from_public_key(endpoint.socket_addr(), &wrong_key)
                .context("invalid alternate identity")?
                .to_string();
            assert!(
                Client::start(&wrong, "", "", kind, controller(wrong.clone(), kind, false))
                    .await
                    .is_err()
            );
            assert!(
                Client::start(&id, "", "", kind, controller(id.clone(), kind, true))
                    .await
                    .is_err()
            );

            let (_, rejected) = login(&id, kind, "incorrect", &key).await?;
            assert!(matches!(rejected, login_response::Union::Error(error) if error == LOGIN_MSG_PASSWORD_WRONG));
            let (mut stream, accepted) = login(&id, kind, &password, &key).await?;
            assert!(matches!(accepted, login_response::Union::PeerInfo(_)), "{accepted:?}");
            if video {
                let mut decoder = scrap::codec::Decoder::new(scrap::CodecFormat::VP8, None);
                let mut image = scrap::ImageRgb::new(scrap::ImageFormat::ARGB, 4);
                let mut texture = scrap::ImageTexture::default();
                let mut pixelbuffer = false;
                let mut chroma = None;
                tokio::time::timeout(Duration::from_secs(12), async {
                    loop {
                        let message = next_message(&mut stream).await?;
                        let Some(message::Union::VideoFrame(frame)) = message.union else {
                            continue;
                        };
                        let Some(frame @ video_frame::Union::Vp8s(_)) = frame.union else {
                            hbb_common::bail!("expected a negotiated VP8 video frame");
                        };
                        if decoder.handle_video_frame(
                            &frame,
                            &mut image,
                            &mut texture,
                            &mut pixelbuffer,
                            &mut chroma,
                        )? {
                            break Ok::<_, hbb_common::anyhow::Error>(());
                        }
                    }
                })
                .await??;
                assert!(image.w > 0 && image.h > 0 && !image.raw.is_empty());
                println!(
                    "Decoded a {}x{} VP8 desktop frame over authenticated libp2p QUIC",
                    image.w, image.h
                );
            }
            drop(stream);
            let reported_close = tokio::time::timeout(Duration::from_secs(8), async {
                while let Some(authorized) = closed_sessions.recv().await {
                    if authorized {
                        return true;
                    }
                }
                false
            })
            .await
            .context("connection manager did not report the authenticated session closing")?;
            assert!(reported_close, "connection manager fixture stopped before session close");

            let session = tokio::task::spawn_blocking(move || {
                crate::flutter::session_add(
                    &uuid::Uuid::new_v4(), &shared, true, false, false, false, false,
                    "", false, String::new(), false, None,
                )
            }).await??;
            assert_eq!(session.get_id(), id);
            assert_eq!(LocalConfig::get_remote_id(), id);

            Config::set_socks(Some(Socks5Server {
                proxy: "127.0.0.1:9".into(),
                ..Default::default()
            }));
            if cfg!(feature = "legacy-network") {
                let proxied = controller(id.clone(), kind, false);
                assert!(Client::start(&id, "", "", kind, proxied).await.is_err());
            } else {
                let (stream, accepted) = login(&id, kind, &password, &key).await?;
                assert!(matches!(accepted, login_response::Union::PeerInfo(_)));
                drop(stream);
                for target in ["123456789", "123456789@127.0.0.1:21116", "127.0.0.1:21118"] {
                    let controller = controller(target.to_owned(), kind, false);
                    let result = Client::start(target, "", "", kind, controller).await;
                    assert!(matches!(result, Err(error) if error.to_string() == "Paste a QUIC address shared by the remote device."));
                }
            }
            Config::set_socks(None);

            Config::set_option(OPTION_DISABLE_UDP.into(), "Y".into());
            assert!(shareable_addresses().is_empty());
            assert!(
                Client::start(&id, "", "", kind, controller(id.clone(), kind, false))
                    .await
                    .is_err()
            );
            tokio::time::timeout(Duration::from_secs(4), async {
                loop {
                    if std::net::UdpSocket::bind((Ipv4Addr::UNSPECIFIED, port)).is_ok() {
                        break;
                    }
                    tokio::time::sleep(Duration::from_millis(20)).await;
                }
            })
            .await?;
            quic_server.abort();
            if let Some(tcp_server) = tcp_server {
                check_tcp_with_custom_dns(port).await?;
                tcp_server.abort();
            }
            cm.abort();
            Ok(())
        })
    }
}
