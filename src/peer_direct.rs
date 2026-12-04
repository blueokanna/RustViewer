#[cfg(not(target_os = "ios"))]
use crate::server::{ConnectionMeta, ServerPtr};
#[cfg(not(target_os = "ios"))]
use hbb_common::{
    config::{keys::OPTION_DIRECT_SERVER, option2bool},
    log, tokio,
};
use hbb_common::{
    config::{Config, CONNECT_TIMEOUT},
    tcp, ResultType, Stream,
};
use rustviewer_address::direct::{self, Invitation};
#[cfg(not(target_os = "ios"))]
use rustviewer_address::direct::{Endpoint, Listener, PeerId, SessionTransport};
use std::{net::SocketAddr, time::Duration};
#[cfg(not(target_os = "ios"))]
use std::{
    net::{IpAddr, Ipv4Addr, Ipv6Addr},
    sync::{
        atomic::{AtomicBool, Ordering},
        Arc, RwLock,
    },
};
#[cfg(not(target_os = "ios"))]
use tokio::{
    sync::{watch, Notify},
    time::Instant,
};

#[cfg(not(target_os = "ios"))]
mod gateway;

#[cfg(not(target_os = "ios"))]
struct BoundListener {
    port: u16,
    peer: PeerId,
    quic_enabled: bool,
    ipv4: AtomicBool,
    ipv6: AtomicBool,
    tcp_ipv4: AtomicBool,
    tcp_ipv6: AtomicBool,
    request_mapping: Notify,
    mapping: watch::Sender<Mapping>,
}

#[cfg(not(target_os = "ios"))]
impl BoundListener {
    fn bind_missing(&self, listener: &mut Listener) -> bool {
        let mut listening = false;
        for (transport, ipv4, ipv6, enabled) in [
            (
                SessionTransport::Quic,
                &self.ipv4,
                &self.ipv6,
                self.quic_enabled,
            ),
            (
                SessionTransport::LanTcp,
                &self.tcp_ipv4,
                &self.tcp_ipv6,
                !cfg!(feature = "legacy-network"),
            ),
        ] {
            if !enabled {
                continue;
            }
            for (ip, bound) in [
                (Ipv4Addr::UNSPECIFIED.into(), ipv4),
                (Ipv6Addr::UNSPECIFIED.into(), ipv6),
            ] {
                if !bound.load(Ordering::Relaxed) {
                    let address = SocketAddr::new(ip, self.port);
                    match listener.listen_on(address, transport) {
                        Ok(()) => {
                            bound.store(true, Ordering::Relaxed);
                            log::info!("Direct {} listening on {address}", transport.name());
                        }
                        Err(error) => log::debug!(
                            "Direct {} could not listen on {address}: {error}",
                            transport.name()
                        ),
                    }
                }
                listening |= bound.load(Ordering::Relaxed);
            }
        }
        listening
    }
}

#[cfg(not(target_os = "ios"))]
#[derive(Clone, Copy)]
enum Mapping {
    Pending,
    Unavailable,
    Leased {
        address: SocketAddr,
        expires: Instant,
        route: gateway::Route,
    },
}

#[cfg(not(target_os = "ios"))]
impl Mapping {
    fn address_on(self, current_route: Option<gateway::Route>) -> Option<SocketAddr> {
        match self {
            Self::Leased {
                address,
                expires,
                route,
            } if Some(route) == current_route && expires > Instant::now() => Some(address),
            _ => None,
        }
    }
}

#[cfg(not(target_os = "ios"))]
static BOUND_LISTENER: RwLock<Option<Arc<BoundListener>>> = RwLock::new(None);

#[cfg(not(target_os = "ios"))]
struct PublishedListener;

#[cfg(not(target_os = "ios"))]
impl Drop for PublishedListener {
    fn drop(&mut self) {
        *BOUND_LISTENER.write().unwrap() = None;
    }
}

pub(crate) async fn connect(
    invitation: Invitation,
) -> ResultType<(Stream, Option<Vec<u8>>, &'static str)> {
    let ipv6_only = invitation.is_ipv6_only();
    let quic = !crate::is_udp_disabled();
    let lan_tcp = !cfg!(feature = "legacy-network") && invitation.has_lan_tcp_route();
    let key = invitation.primary().public_key().map(|key| key.to_vec());
    let peer = direct::connect(invitation, Duration::from_millis(CONNECT_TIMEOUT), quic, lan_tcp)
        .await
        .map_err(|error| {
            use std::io::ErrorKind;
            hbb_common::log::debug!("Direct connection failed: {error}");
            let message = match error.kind() {
                ErrorKind::PermissionDenied => "The receiver identity does not match the invitation. Ask the receiver for a fresh invitation.",
                ErrorKind::Unsupported => "This invitation requires UDP. Enable UDP on the controlling device.",
                _ if lan_tcp => "Could not reach the receiver. Check that Direct access is on, both devices can reach each other on the local network, and the receiver firewall allows the direct port.",
                ErrorKind::TimedOut if ipv6_only => "IPv6 QUIC connection timed out. Check IPv6 connectivity on both devices and inbound IPv6 UDP on the receiver and router.",
                ErrorKind::TimedOut => "QUIC connection timed out. Ask the receiver for a current invitation and check inbound UDP on the receiver and router.",
                _ => return error.into(),
            };
            hbb_common::anyhow::anyhow!(message)
        })?;
    let remote = peer.remote_addr();
    let transport = peer.transport().name();
    hbb_common::log::debug!(
        "Direct {transport} connected using IPv{}",
        if remote.is_ipv6() { 6 } else { 4 }
    );
    let local = Config::get_any_listen_addr(remote.is_ipv4());
    Ok((
        Stream::Tcp(tcp::FramedStream::from_secure_transport(peer, local)),
        key,
        transport,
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
fn direct_access() -> Option<(u16, bool)> {
    #[cfg(target_os = "android")]
    if !crate::flutter_ffi_android::media_projection_ready() {
        return None;
    }
    let quic = !crate::is_udp_disabled();
    (option2bool(
        OPTION_DIRECT_SERVER,
        &Config::get_option(OPTION_DIRECT_SERVER),
    ) && !option2bool("stop-service", &Config::get_option("stop-service"))
        && !crate::platform::installing_service()
        && (quic || !cfg!(feature = "legacy-network")))
    .then(|| {
        u16::try_from(crate::rendezvous_mediator::get_direct_port())
            .ok()
            .map(|port| (port, quic))
    })
    .flatten()
}

#[cfg(not(target_os = "ios"))]
fn current_listener() -> Option<Arc<BoundListener>> {
    let access = direct_access()?;
    BOUND_LISTENER
        .read()
        .unwrap()
        .as_ref()
        .filter(|bound| (bound.port, bound.quic_enabled) == access)
        .cloned()
}

#[cfg(not(target_os = "ios"))]
fn listener_ips() -> impl Iterator<Item = IpAddr> {
    let mut seen = std::collections::HashSet::new();
    active_ips()
        .into_iter()
        .filter(|ip| !ip.is_loopback())
        .filter(move |ip| seen.insert(*ip))
}

#[cfg(not(target_os = "ios"))]
fn quic_ips(bound: &BoundListener) -> impl Iterator<Item = IpAddr> {
    let ipv4 = bound.ipv4.load(Ordering::Relaxed);
    let ipv6 = bound.ipv6.load(Ordering::Relaxed);
    listener_ips().filter(move |ip| if ip.is_ipv4() { ipv4 } else { ipv6 })
}

#[cfg(not(target_os = "ios"))]
pub(crate) fn shareable_addresses() -> Vec<String> {
    let Some(bound) = current_listener() else {
        return Vec::new();
    };
    listener_ips()
        .filter_map(|ip| {
            let (quic, tcp) = if ip.is_ipv4() {
                (&bound.ipv4, &bound.tcp_ipv4)
            } else {
                (&bound.ipv6, &bound.tcp_ipv6)
            };
            let transport = if quic.load(Ordering::Relaxed) {
                SessionTransport::Quic
            } else if tcp.load(Ordering::Relaxed) && direct::is_lan_tcp_ip(ip) {
                SessionTransport::LanTcp
            } else {
                return None;
            };
            let endpoint = Endpoint::new(SocketAddr::new(ip, bound.port), bound.peer)?;
            Some(endpoint.multiaddr_for(transport).to_string())
        })
        .collect()
}

#[cfg(not(target_os = "ios"))]
fn is_public_ip(ip: IpAddr) -> bool {
    match ip {
        IpAddr::V4(ip) => !matches!(
            ip.octets(),
            [0 | 10 | 127 | 224..=255, ..]
                | [100, 64..=127, ..]
                | [169, 254, ..]
                | [172, 16..=31, ..]
                | [192, 0, 0 | 2, _]
                | [192, 88, 99, _]
                | [192, 168, ..]
                | [198, 18 | 19, ..]
                | [198, 51, 100, _]
                | [203, 0, 113, _]
        ),
        IpAddr::V6(ip) => {
            let [first, second, ..] = ip.segments();
            (0x2000..0x4000).contains(&first)
                && !matches!(
                    (first, second),
                    (0x2001, 0..=0x01ff | 0x0db8) | (0x2002, _) | (0x3fff, 0..=0x0fff)
                )
        }
    }
}

#[cfg(not(target_os = "ios"))]
pub(crate) async fn public_invitation(ipv6_only: bool) -> String {
    let Some(bound) = current_listener() else {
        return String::new();
    };
    let mut mapped = None;
    if !ipv6_only
        && bound.ipv4.load(Ordering::Relaxed)
        && !quic_ips(&bound).any(|ip| ip.is_ipv4() && is_public_ip(ip))
    {
        let mut lease = bound.mapping.subscribe();
        let mut route = current_gateway_route().await;
        let state = *lease.borrow_and_update();
        if state.address_on(route).is_none() && route.is_some() {
            bound.request_mapping.notify_one();
            let _ = tokio::time::timeout(Duration::from_secs(8), async {
                // Wait for a new result, even if an earlier request found no mapping.
                lease.changed().await?;
                lease
                    .wait_for(|state| !matches!(state, Mapping::Pending))
                    .await?;
                Ok::<_, watch::error::RecvError>(())
            })
            .await;
            route = current_gateway_route().await;
        }
        mapped = lease.borrow().address_on(route);
    }
    if !current_listener().is_some_and(|current| Arc::ptr_eq(&current, &bound)) {
        return String::new();
    }
    let mut addresses: Vec<_> = quic_ips(&bound)
        .filter(|ip| is_public_ip(*ip) && (!ipv6_only || ip.is_ipv6()))
        .collect();
    // Reserve a slot for IPv6 and keep at least one IPv4 route when available.
    addresses.sort_by_key(IpAddr::is_ipv6);
    let ipv6 = addresses.iter().copied().find(IpAddr::is_ipv6);
    let sockets = ipv6
        .map(|ip| SocketAddr::new(ip, bound.port))
        .into_iter()
        .chain(mapped)
        .chain(
            addresses
                .into_iter()
                .filter(|ip| Some(*ip) != ipv6)
                .map(|ip| SocketAddr::new(ip, bound.port)),
        );
    Invitation::new(sockets.take(Invitation::MAX_ENDPOINTS), bound.peer)
        .map(|invitation| invitation.to_string())
        .unwrap_or_default()
}

#[cfg(not(target_os = "ios"))]
async fn current_gateway_route() -> Option<gateway::Route> {
    tokio::task::spawn_blocking(gateway::Route::current)
        .await
        .ok()
        .flatten()
}

#[cfg(not(target_os = "ios"))]
async fn maintain_mapping(bound: Arc<BoundListener>) {
    bound.request_mapping.notified().await;
    let mut previous_route = None;
    let mut nonce = gateway::nonce();
    let mut retry_at = Instant::now();
    let mut requested = true;
    loop {
        let route = current_gateway_route().await;
        if route != previous_route {
            previous_route = route;
            nonce = gateway::nonce();
            retry_at = Instant::now();
            bound.mapping.send_replace(Mapping::Pending);
        }
        let usable = bound.mapping.borrow().address_on(route).is_some();
        if Instant::now() >= retry_at || (requested && !usable) {
            let previous = match *bound.mapping.borrow() {
                Mapping::Leased { address, .. } => Some(address),
                _ => None,
            };
            let obtained = match route {
                Some(route) => route
                    .map(bound.port, previous, nonce)
                    .await
                    .map(|mapping| (route, mapping)),
                None => None,
            };
            let now = Instant::now();
            if let Some((route, (address, lifetime))) = obtained {
                bound.mapping.send_replace(Mapping::Leased {
                    address,
                    expires: now + lifetime,
                    route,
                });
                retry_at = now + lifetime / 2;
            } else {
                let still_leased = matches!(*bound.mapping.borrow(), Mapping::Leased { expires, .. } if expires > now);
                if !still_leased {
                    bound.mapping.send_replace(Mapping::Unavailable);
                }
                retry_at = now + Duration::from_secs(10);
            }
        }
        requested = tokio::select! {
            _ = bound.request_mapping.notified() => true,
            _ = tokio::time::sleep_until(retry_at.min(Instant::now() + Duration::from_secs(3))) => false,
        };
    }
}

#[cfg(not(any(windows, target_os = "ios")))]
fn active_ips() -> Vec<IpAddr> {
    use nix::{ifaddrs::getifaddrs, net::if_::InterfaceFlags};
    getifaddrs()
        .into_iter()
        .flatten()
        .filter(|interface| interface.flags.contains(InterfaceFlags::IFF_UP))
        .filter_map(|interface| {
            let address = interface.address?;
            address
                .as_sockaddr_in()
                .map(|socket| IpAddr::V4(socket.ip()))
                .or_else(|| {
                    address
                        .as_sockaddr_in6()
                        .map(|socket| IpAddr::V6(socket.ip()))
                })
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
        Networking::WinSock::{
            IpDadStatePreferred, IpSuffixOriginRandom, AF_INET, AF_INET6, AF_UNSPEC,
        },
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
        addresses.push((row.SuffixOrigin == IpSuffixOriginRandom, ip));
    }
    // SAFETY: The table came from GetUnicastIpAddressTable and its rows are no longer used.
    unsafe { FreeMibTable(table.cast()) };
    addresses.sort_unstable();
    addresses.into_iter().map(|(_, ip)| ip).collect()
}

#[cfg(not(target_os = "ios"))]
fn listen(
    port: u16,
    quic_enabled: bool,
) -> ResultType<(Listener, Arc<BoundListener>, PublishedListener)> {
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
        hbb_common::bail!("direct host identity does not match the configured public key");
    }
    let bound = Arc::new(BoundListener {
        port,
        peer,
        quic_enabled,
        ipv4: AtomicBool::new(false),
        ipv6: AtomicBool::new(false),
        tcp_ipv4: AtomicBool::new(false),
        tcp_ipv6: AtomicBool::new(false),
        request_mapping: Notify::new(),
        mapping: watch::channel(Mapping::Pending).0,
    });
    if !bound.bind_missing(&mut listener) {
        hbb_common::bail!("could not bind a direct listener on port {port}");
    }
    *BOUND_LISTENER.write().unwrap() = Some(bound.clone());
    Ok((listener, bound, PublishedListener))
}

#[cfg(not(target_os = "ios"))]
pub(crate) async fn serve(server: ServerPtr) {
    let mut retry = tokio::time::interval(Duration::from_secs(1));
    loop {
        retry.tick().await;
        let Some(access @ (port, quic)) = direct_access() else {
            continue;
        };
        let (mut listener, bound, _published) = match listen(port, quic) {
            Ok(listener) => listener,
            Err(error) => {
                log::warn!("Failed to listen for direct sessions on port {port}: {error}");
                tokio::time::sleep(Duration::from_secs(5)).await;
                continue;
            }
        };
        let mapping = maintain_mapping(bound.clone());
        tokio::pin!(mapping);
        let mut rebind_at = Instant::now() + Duration::from_secs(5);
        loop {
            tokio::select! {
                _ = &mut mapping => break,
                _ = retry.tick() => {
                    if direct_access() != Some(access) { break; }
                    if Instant::now() >= rebind_at {
                        bound.bind_missing(&mut listener);
                        rebind_at = Instant::now() + Duration::from_secs(5);
                    }
                }
                result = listener.accept() => {
                    let (peer, local, remote) = match result {
                        Ok(peer) => peer,
                        Err(error) => {
                            log::warn!("Direct listener closed: {error}");
                            break;
                        }
                    };
                    if direct_access() != Some(access) { break; }
                    let transport = peer.transport().name();
                    let stream = Stream::Tcp(tcp::FramedStream::from_secure_transport(peer, local));
                    let server = server.clone();
                    tokio::spawn(async move {
                        if let Err(error) = crate::server::create_tcp_connection(
                            server, stream, remote, false, ConnectionMeta::default(),
                        ).await {
                            log::debug!("Direct {transport} session ended: {error}");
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

    #[test]
    fn internet_invitation_discards_an_expired_lease_or_a_changed_route() {
        let route = gateway::Route {
            local: Ipv4Addr::new(192, 168, 1, 20),
            gateway: Ipv4Addr::new(192, 168, 1, 1),
        };
        let address = "8.8.4.4:30000".parse().unwrap();
        let now = Instant::now();
        let lease = Mapping::Leased {
            address,
            expires: now + Duration::from_secs(30),
            route,
        };
        assert_eq!(lease.address_on(Some(route)), Some(address));
        assert_eq!(lease.address_on(None), None);
        assert_eq!(
            lease.address_on(Some(gateway::Route {
                local: Ipv4Addr::new(192, 168, 1, 21),
                ..route
            })),
            None
        );
        let expired = Mapping::Leased {
            address,
            expires: now,
            route,
        };
        assert_eq!(expired.address_on(Some(route)), None);
    }

    #[test]
    fn only_public_unicast_addresses_are_shared_for_internet_access() {
        for address in [
            "10.0.0.1",
            "100.127.0.1",
            "169.254.10.1",
            "172.16.1.2",
            "192.168.1.2",
            "192.0.2.1",
            "198.18.0.1",
            "198.51.100.1",
            "203.0.113.1",
            "224.0.0.1",
            "::1",
            "fe80::1",
            "fc00::1",
            "::ffff:8.8.8.8",
            "2001:db8::1",
            "2002::1",
            "3fff:fff::1",
        ] {
            assert!(!is_public_ip(address.parse().unwrap()), "{address}");
        }
        for address in ["8.8.8.8", "100.128.0.1", "2001:4860::1", "2606:4700::1"] {
            assert!(is_public_ip(address.parse().unwrap()), "{address}");
        }
    }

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
        expected_transport: SessionTransport,
    ) -> ResultType<(Stream, login_response::Union)> {
        let controller = controller(id.to_owned(), kind, false);
        let ((mut stream, direct, peer_key, kcp, transport), _) =
            Client::start(&controller.get_id(), "", "", kind, controller.clone()).await?;
        assert!(direct && stream.is_secured() && kcp.is_none());
        if Invitation::parse(id).is_some_and(|invitation| invitation.is_ipv6_only()) {
            assert!(stream.local_addr().is_ipv6());
        }
        assert_eq!(transport, expected_transport.name());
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
        check_authenticated_session(
            false,
            false,
            "authenticated_lan_session_uses_production_entrypoints",
        )
    }

    #[test]
    fn authenticated_ipv6_session_uses_production_entrypoints() -> ResultType<()> {
        check_authenticated_session(
            true,
            false,
            "authenticated_ipv6_session_uses_production_entrypoints",
        )
    }

    #[cfg(not(feature = "legacy-network"))]
    #[test]
    fn authenticated_lan_tcp_fallback_uses_production_entrypoints() -> ResultType<()> {
        check_authenticated_session(
            false,
            true,
            "authenticated_lan_tcp_fallback_uses_production_entrypoints",
        )
    }

    fn check_authenticated_session(ipv6_only: bool, tcp_only: bool, test: &str) -> ResultType<()> {
        const CHILD: &str = "RUSTVIEWER_TEST_DIRECT_CHILD";
        if std::env::var_os(CHILD).is_none() {
            let status = std::process::Command::new(std::env::current_exe()?)
                .args([
                    "--exact",
                    &format!("peer_direct::tests::{test}"),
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
        let socket = std::net::UdpSocket::bind((Ipv4Addr::UNSPECIFIED, 0))?;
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
            let expected_transport = if tcp_only { SessionTransport::LanTcp } else { SessionTransport::Quic };
            let udp_blocker = if tcp_only {
                let mut blocker = Listener::new(&mut [3; 32])?;
                blocker.listen_on((Ipv4Addr::UNSPECIFIED, port).into(), SessionTransport::Quic)?;
                Some(blocker)
            } else {
                None
            };
            let ipv6_blocker = if ipv6_only {
                // Reserve the same wildcard socket as the receiver. Windows can
                // bind a wildcard socket alongside a loopback-only socket.
                let mut blocker = Listener::new(&mut [3; 32])?;
                blocker.listen_on((Ipv6Addr::UNSPECIFIED, port).into(), SessionTransport::Quic)?;
                Some(blocker)
            } else {
                None
            };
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
            let bound = tokio::time::timeout(Duration::from_secs(4), async {
                loop {
                    if let Some(bound) = current_listener() {
                        break bound;
                    }
                    tokio::time::sleep(Duration::from_millis(20)).await;
                }
            })
            .await?;
            if tcp_only {
                assert!(!bound.ipv4.load(Ordering::Relaxed));
                assert!(bound.tcp_ipv4.load(Ordering::Relaxed));
            }
            if let Some(blocker) = ipv6_blocker {
                assert!(bound.ipv4.load(Ordering::Relaxed));
                assert!(!bound.ipv6.load(Ordering::Relaxed));
                assert!(public_invitation(true).await.is_empty());
                drop(blocker);
                tokio::time::timeout(Duration::from_secs(9), async {
                    while !bound.ipv6.load(Ordering::Relaxed) {
                        tokio::time::sleep(Duration::from_millis(20)).await;
                    }
                }).await.context("IPv6 listener did not recover after its port became available")?;
                assert!(Arc::ptr_eq(&bound, &current_listener().unwrap()));
            }
            let addresses = shareable_addresses();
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
            let endpoint = if ipv6_only {
                let shared = tokio::task::spawn_blocking(|| {
                    crate::flutter_ffi::main_get_common("public-ipv6-quic-invitation".into())
                }).await?;
                let public = addresses.iter().filter_map(|address| Endpoint::parse(address))
                    .any(|endpoint| endpoint.socket_addr().is_ipv6() && is_public_ip(endpoint.socket_addr().ip()));
                assert_eq!(!shared.is_empty(), public);
                if public {
                    let invitation = Invitation::parse(&shared).context("invalid public IPv6 invitation")?;
                    assert!(invitation.is_ipv6_only());
                    assert_eq!(invitation.primary().public_key().as_ref().map(|key| &key[..]), Some(key.as_slice()));
                }
                if let Some(ip) = std::env::var_os("RUSTVIEWER_TEST_DIRECT_IPV6_ADDRESS") {
                    let ip: Ipv6Addr = ip.to_string_lossy().parse()?;
                    addresses.iter().filter_map(|address| Endpoint::parse(address))
                        .find(|endpoint| endpoint.socket_addr().ip() == IpAddr::V6(ip))
                        .context("requested IPv6 test address is not shared by the receiver")?
                } else {
                    Endpoint::from_public_key((Ipv6Addr::LOCALHOST, port).into(), &key)
                        .context("invalid local IPv6 QUIC address")?
                }
            } else if video {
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
            let shared = endpoint.multiaddr_for(expected_transport).to_string();
            let id = if ipv6_only {
                endpoint.to_string()
            } else {
                Invitation::new(
                    [SocketAddr::new(Ipv6Addr::LOCALHOST.into(), 1), endpoint.socket_addr()], endpoint.peer_id(),
                ).unwrap().to_string()
            };
            let kind = if video {
                ConnType::DEFAULT_CONN
            } else {
                ConnType::FILE_TRANSFER
            };
            let wrong_key = [1; 32];
            let wrong = Endpoint::from_public_key(endpoint.socket_addr(), &wrong_key)
                .context("invalid alternate identity")?
                .to_string();
            let wrong_host = Client::start(&wrong, "", "", kind, controller(wrong.clone(), kind, false)).await;
            assert!(matches!(wrong_host, Err(error) if error.to_string().starts_with("The receiver identity does not match")));
            assert!(
                Client::start(&id, "", "", kind, controller(id.clone(), kind, true))
                    .await
                    .is_err()
            );

            let (_, rejected) = login(&id, kind, "incorrect", &key, expected_transport).await?;
            assert!(matches!(rejected, login_response::Union::Error(error) if error == LOGIN_MSG_PASSWORD_WRONG));
            let (mut stream, accepted) = login(&id, kind, &password, &key, expected_transport).await?;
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
                    "Decoded a {}x{} VP8 desktop frame over authenticated {}",
                    image.w, image.h, expected_transport.name()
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
            if ipv6_only || tcp_only {
                let (stream, accepted) = login(&id, kind, &password, &key, expected_transport).await?;
                assert!(matches!(accepted, login_response::Union::PeerInfo(_)));
                drop(stream);
            }

            let session = tokio::task::spawn_blocking(move || {
                crate::flutter::session_add(
                    &uuid::Uuid::new_v4(), &shared, true, false, false, false, false,
                    "", false, String::new(), false, None,
                )
            }).await??;
            assert_eq!(session.get_id(), endpoint.to_string());
            assert_eq!(LocalConfig::get_remote_id(), endpoint.to_string());
            let input = id.clone();
            let session = tokio::task::spawn_blocking(move || {
                crate::flutter::session_add(
                    &uuid::Uuid::new_v4(), &input, true, false, false, false, false,
                    "", false, String::new(), false, None,
                )
            }).await??;
            assert_eq!(session.get_id(), id);

            Config::set_socks(Some(Socks5Server {
                proxy: "127.0.0.1:9".into(),
                ..Default::default()
            }));
            if cfg!(feature = "legacy-network") {
                let proxied = controller(id.clone(), kind, false);
                assert!(Client::start(&id, "", "", kind, proxied).await.is_err());
            } else {
                let (stream, accepted) = login(&id, kind, &password, &key, expected_transport).await?;
                assert!(matches!(accepted, login_response::Union::PeerInfo(_)));
                drop(stream);
                for target in ["123456789", "123456789@127.0.0.1:21116", "127.0.0.1:21118"] {
                    let controller = controller(target.to_owned(), kind, false);
                    let result = Client::start(target, "", "", kind, controller).await;
                    assert!(matches!(result, Err(error) if error.to_string() == "Paste a direct invitation shared by the remote device."));
                }
            }
            Config::set_socks(None);
            if tcp_server.is_some() {
                check_tcp_with_custom_dns(port).await?;
            }

            Config::set_option(OPTION_DISABLE_UDP.into(), "Y".into());
            if tcp_only {
                tokio::time::timeout(Duration::from_secs(4), async {
                    while current_listener().is_none() {
                        tokio::time::sleep(Duration::from_millis(20)).await;
                    }
                }).await.context("TCP listener did not restart with UDP disabled")?;
                let (stream, accepted) = login(&id, kind, &password, &key, SessionTransport::LanTcp).await?;
                assert!(matches!(accepted, login_response::Union::PeerInfo(_)));
                drop(stream);
            }
            assert!(public_invitation(false).await.is_empty());
            assert!(public_invitation(true).await.is_empty());
            Config::set_option(OPTION_DIRECT_SERVER.into(), "N".into());
            assert!(shareable_addresses().is_empty());
            drop(udp_blocker);
            tokio::time::timeout(Duration::from_secs(4), async {
                while current_listener().is_some() || BOUND_LISTENER.read().unwrap().is_some() {
                    tokio::time::sleep(Duration::from_millis(20)).await;
                }
            }).await.context("direct listener did not stop after disabling access")?;
            assert!(
                Client::start(&id, "", "", kind, controller(id.clone(), kind, false))
                    .await
                    .is_err()
            );
            tokio::time::timeout(Duration::from_secs(4), async {
                loop {
                    if std::net::UdpSocket::bind((Ipv4Addr::UNSPECIFIED, port)).is_ok()
                        && (!ipv6_only || std::net::UdpSocket::bind((Ipv6Addr::UNSPECIFIED, port)).is_ok())
                        && (!tcp_only || std::net::TcpListener::bind((Ipv4Addr::UNSPECIFIED, port)).is_ok())
                    {
                        break;
                    }
                    tokio::time::sleep(Duration::from_millis(20)).await;
                }
            })
            .await.context("direct listener did not release the port after disabling access")?;
            quic_server.abort();
            if let Some(tcp_server) = tcp_server {
                tcp_server.abort();
            }
            cm.abort();
            Ok(())
        })
    }
}
