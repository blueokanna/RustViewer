use futures::StreamExt;
pub use libp2p::PeerId;
use libp2p::{
    connection_limits::{self, ConnectionLimits},
    core::{
        muxing::StreamMuxerBox,
        transport::{ListenerId, TransportError},
        upgrade, ConnectedPoint, Transport,
    },
    identity::{ed25519, Keypair},
    multiaddr::Protocol,
    swarm::{dial_opts::DialOpts, DialError, NetworkBehaviour, Stream, SwarmEvent},
    Multiaddr, StreamProtocol, Swarm,
};
use libp2p_quic as quic;
use libp2p_stream::IncomingStreams;
use std::{
    collections::HashMap,
    fmt::{self, Display},
    io,
    net::{IpAddr, SocketAddr},
    pin::Pin,
    sync::Mutex,
    task::{Context, Poll},
    time::Duration,
};
use tokio::{
    io::{AsyncRead, AsyncWrite, ReadBuf},
    task::JoinHandle,
};
use tokio_util::compat::{Compat, FuturesAsyncReadCompatExt};
use {libp2p_tcp as tcp, libp2p_tls as tls, libp2p_yamux as yamux};

const SESSION: StreamProtocol = StreamProtocol::new("/rustviewer/session/1");
const ID_PREFIX: &str = "RV2_";
const LAN_TCP_DELAY: Duration = Duration::from_millis(350);

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SessionTransport {
    Quic,
    LanTcp,
}

impl SessionTransport {
    pub fn name(self) -> &'static str {
        match self {
            Self::Quic => "libp2p QUIC",
            Self::LanTcp => "libp2p TLS/TCP",
        }
    }

    fn address(self, socket: SocketAddr) -> Multiaddr {
        let ip = Multiaddr::from(socket.ip());
        match self {
            Self::Quic => ip.with(Protocol::Udp(socket.port())).with(Protocol::QuicV1),
            Self::LanTcp => ip.with(Protocol::Tcp(socket.port())),
        }
    }
}

pub fn is_lan_tcp_ip(ip: IpAddr) -> bool {
    match ip {
        IpAddr::V4(ip) => ip.is_private() || ip.is_loopback(),
        IpAddr::V6(ip) => ip.is_unique_local() || ip.is_loopback(),
    }
}

/// A direct address pinned to the host's public identity.
pub struct Endpoint {
    socket: SocketAddr,
    peer: PeerId,
}

impl Endpoint {
    pub fn socket_addr(&self) -> SocketAddr {
        self.socket
    }

    pub fn peer_id(&self) -> PeerId {
        self.peer
    }

    pub fn public_key(&self) -> Option<[u8; 32]> {
        let hash = self.peer.as_ref();
        if hash.code() != 0 {
            return None;
        }
        libp2p::identity::PublicKey::try_decode_protobuf(hash.digest())
            .ok()?
            .try_into_ed25519()
            .ok()
            .map(|key| key.to_bytes())
    }

    pub fn from_public_key(socket: SocketAddr, key: &[u8]) -> Option<Self> {
        let key = ed25519::PublicKey::try_from_bytes(key).ok()?;
        Self::new(socket, libp2p::identity::PublicKey::from(key).to_peer_id())
    }

    pub fn parse(input: &str) -> Option<Self> {
        if input.len() > 128 {
            return None;
        }
        if let Some(encoded) = input.strip_prefix(ID_PREFIX) {
            let (host, peer) = encoded.rsplit_once('_')?;
            let (ip, port) = host.rsplit_once('_')?;
            let ip = ip.replace('-', ":").parse().ok()?;
            return Self::new(SocketAddr::new(ip, port.parse().ok()?), peer.parse().ok()?);
        }
        if !input.starts_with('/') {
            return None;
        }
        let address: Multiaddr = input.parse().ok()?;
        let mut parts = address.iter();
        let (socket, transport) = socket_from_parts(&mut parts)?;
        if transport == SessionTransport::LanTcp && !is_lan_tcp_ip(socket.ip()) {
            return None;
        }
        let Protocol::P2p(peer) = parts.next()? else {
            return None;
        };
        parts.next().is_none().then(|| Self::new(socket, peer))?
    }

    pub fn is_explicit(input: &str) -> bool {
        input.starts_with(ID_PREFIX)
    }

    pub fn multiaddr(&self) -> Multiaddr {
        self.multiaddr_for(SessionTransport::Quic)
    }

    pub fn multiaddr_for(&self, transport: SessionTransport) -> Multiaddr {
        transport
            .address(self.socket)
            .with(Protocol::P2p(self.peer))
    }

    pub fn new(socket: SocketAddr, peer: PeerId) -> Option<Self> {
        let ip = socket.ip();
        if socket.port() == 0
            || ip.is_unspecified()
            || ip.is_multicast()
            || ip == std::net::Ipv4Addr::BROADCAST
            || matches!(ip, IpAddr::V6(ip) if ip.is_unicast_link_local())
        {
            return None;
        }
        let endpoint = Self { socket, peer };
        endpoint.public_key()?;
        Some(endpoint)
    }
}

impl Display for Endpoint {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "{ID_PREFIX}{}_{}_{}",
            self.socket.ip().to_string().replace(':', "-"),
            self.socket.port(),
            self.peer
        )
    }
}

/// Alternative routes to one pinned host. Single-route invitations retain the RV2 encoding.
pub struct Invitation {
    endpoints: Vec<Endpoint>,
}

impl Invitation {
    // Keep the canonical invitation within the peer ID and filename limits.
    pub const MAX_ENDPOINTS: usize = 4;

    pub fn new(sockets: impl IntoIterator<Item = SocketAddr>, peer: PeerId) -> Option<Self> {
        let mut endpoints: Vec<Endpoint> = Vec::new();
        for socket in sockets {
            if endpoints.iter().any(|endpoint| endpoint.socket == socket) {
                continue;
            }
            if endpoints.len() == Self::MAX_ENDPOINTS {
                return None;
            }
            endpoints.push(Endpoint::new(socket, peer)?);
        }
        (!endpoints.is_empty()).then_some(Self { endpoints })
    }

    pub fn parse(input: &str) -> Option<Self> {
        if let Some(endpoint) = Endpoint::parse(input) {
            return Some(endpoint.into());
        }
        if input.len() > 253 {
            return None;
        }
        let (routes, peer) = input.strip_prefix(ID_PREFIX)?.rsplit_once('_')?;
        let peer = peer.parse().ok()?;
        let mut sockets = Vec::new();
        for route in routes.split('+') {
            if sockets.len() == Self::MAX_ENDPOINTS {
                return None;
            }
            let (ip, port) = route.rsplit_once('_')?;
            sockets.push(SocketAddr::new(
                ip.replace('-', ":").parse().ok()?,
                port.parse().ok()?,
            ));
        }
        Self::new(sockets, peer)
    }

    pub fn primary(&self) -> &Endpoint {
        &self.endpoints[0]
    }

    pub fn is_ipv6_only(&self) -> bool {
        self.endpoints.iter().all(|endpoint| {
            matches!(endpoint.socket.ip(), IpAddr::V6(ip) if ip.to_ipv4_mapped().is_none())
        })
    }

    pub fn has_lan_tcp_route(&self) -> bool {
        self.endpoints
            .iter()
            .any(|endpoint| is_lan_tcp_ip(endpoint.socket.ip()))
    }
}

impl From<Endpoint> for Invitation {
    fn from(endpoint: Endpoint) -> Self {
        Self {
            endpoints: vec![endpoint],
        }
    }
}

impl Display for Invitation {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(ID_PREFIX)?;
        for (index, endpoint) in self.endpoints.iter().enumerate() {
            if index > 0 {
                f.write_str("+")?;
            }
            write!(
                f,
                "{}_{}",
                endpoint.socket.ip().to_string().replace(':', "-"),
                endpoint.socket.port()
            )?;
        }
        write!(f, "_{}", self.primary().peer)
    }
}

fn socket_from_parts<'a>(
    parts: &mut impl Iterator<Item = Protocol<'a>>,
) -> Option<(SocketAddr, SessionTransport)> {
    let ip = match parts.next()? {
        Protocol::Ip4(ip) => IpAddr::V4(ip),
        Protocol::Ip6(ip) => IpAddr::V6(ip),
        _ => return None,
    };
    let (port, transport) = match parts.next()? {
        Protocol::Udp(port) if matches!(parts.next(), Some(Protocol::QuicV1)) => {
            (port, SessionTransport::Quic)
        }
        Protocol::Tcp(port) => (port, SessionTransport::LanTcp),
        _ => return None,
    };
    Some((SocketAddr::new(ip, port), transport))
}

#[derive(NetworkBehaviour)]
struct Behaviour {
    limits: connection_limits::Behaviour,
    session: libp2p_stream::Behaviour,
}

fn verify_peer(peer: PeerId, point: ConnectedPoint) -> io::Result<()> {
    if let ConnectedPoint::Dialer { address, .. } = point {
        // An address with a stale host identity must not win a concurrent dial.
        if !matches!(address.iter().last(), Some(Protocol::P2p(expected)) if peer == expected) {
            return Err(io::Error::new(
                io::ErrorKind::PermissionDenied,
                "direct peer identity mismatch",
            ));
        }
    }
    Ok(())
}

fn swarm(key: Keypair, delay_tcp: bool) -> io::Result<Swarm<Behaviour>> {
    let mut config = quic::Config::new(&key);
    config.max_concurrent_stream_limit = 1;
    let quic = quic::tokio::Transport::new(config)
        .and_then(|(peer, muxer), point| async move {
            verify_peer(peer, point)?;
            Ok((peer, StreamMuxerBox::new(muxer)))
        })
        .map_err(|error| {
            error.either(
                |error| match error {
                    quic::Error::HandshakeTimedOut => {
                        io::Error::new(io::ErrorKind::TimedOut, error)
                    }
                    quic::Error::Io(error) => error,
                    _ => io::Error::other(error),
                },
                |error| error,
            )
        });
    let tcp = tcp::tokio::Transport::new(tcp::Config::default())
        .and_then(move |socket, point| async move {
            let remote = socket_from_parts(&mut point.get_remote_address().iter());
            let local_is_lan = match &point {
                ConnectedPoint::Listener { local_addr, .. } => {
                    socket_from_parts(&mut local_addr.iter())
                        .is_some_and(|(address, _)| is_lan_tcp_ip(address.ip()))
                }
                _ => true,
            };
            if !local_is_lan || !remote.is_some_and(|(address, _)| is_lan_tcp_ip(address.ip())) {
                return Err(io::Error::new(
                    io::ErrorKind::PermissionDenied,
                    "direct TCP requires LAN addresses",
                ));
            }
            if delay_tcp && point.is_dialer() {
                tokio::time::sleep(LAN_TCP_DELAY).await;
            }
            Ok(socket)
        })
        .upgrade(upgrade::Version::V1)
        .authenticate(tls::Config::new(&key).map_err(io::Error::other)?)
        .multiplex(yamux::Config::default())
        .timeout(Duration::from_secs(8))
        .and_then(|(peer, muxer), point| async move {
            verify_peer(peer, point)?;
            Ok((peer, StreamMuxerBox::new(muxer)))
        })
        .map_err(|error| error.either(io::Error::other, |error| error));
    let transport = quic
        .or_transport(tcp)
        .map(|output, _| output.into_inner())
        .map_err(|error| error.into_inner())
        .boxed();
    Ok(Swarm::new(
        transport,
        Behaviour {
            limits: connection_limits::Behaviour::new(
                ConnectionLimits::default()
                    .with_max_pending_incoming(Some(32))
                    .with_max_established_per_peer(Some(1))
                    .with_max_established_incoming(Some(128)),
            ),
            session: libp2p_stream::Behaviour::new(),
        },
        key.public().to_peer_id(),
        libp2p::swarm::Config::with_executor(|future| {
            tokio::spawn(future);
        })
        .with_dial_concurrency_factor(
            std::num::NonZeroU8::new((2 * Invitation::MAX_ENDPOINTS) as u8).unwrap(),
        )
        .with_idle_connection_timeout(Duration::from_secs(8)),
    ))
}

pub struct SessionIo {
    // The framing layer stores Send + Sync I/O. Polling uses exclusive access to the stream.
    stream: Mutex<Compat<Stream>>,
    driver: Option<JoinHandle<()>>,
    remote: SocketAddr,
    transport: SessionTransport,
}

impl SessionIo {
    fn new(
        stream: Stream,
        driver: Option<JoinHandle<()>>,
        remote: SocketAddr,
        transport: SessionTransport,
    ) -> Self {
        Self {
            stream: Mutex::new(stream.compat()),
            driver,
            remote,
            transport,
        }
    }

    pub fn remote_addr(&self) -> SocketAddr {
        self.remote
    }

    pub fn transport(&self) -> SessionTransport {
        self.transport
    }

    fn stream(&mut self) -> Pin<&mut Compat<Stream>> {
        Pin::new(self.stream.get_mut().expect("stream is never locked"))
    }
}

impl Drop for SessionIo {
    fn drop(&mut self) {
        if let Some(driver) = &self.driver {
            driver.abort();
        }
    }
}

impl AsyncRead for SessionIo {
    fn poll_read(
        mut self: Pin<&mut Self>,
        cx: &mut Context<'_>,
        buf: &mut ReadBuf<'_>,
    ) -> Poll<io::Result<()>> {
        self.stream().poll_read(cx, buf)
    }
}

impl AsyncWrite for SessionIo {
    fn poll_write(
        mut self: Pin<&mut Self>,
        cx: &mut Context<'_>,
        buf: &[u8],
    ) -> Poll<io::Result<usize>> {
        self.stream().poll_write(cx, buf)
    }

    fn poll_flush(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<io::Result<()>> {
        self.stream().poll_flush(cx)
    }

    fn poll_shutdown(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<io::Result<()>> {
        self.stream().poll_shutdown(cx)
    }
}

fn dial_error(error: DialError) -> io::Error {
    let kind = |error: &TransportError<io::Error>| match error {
        TransportError::Other(error) => error
            .get_ref()
            .and_then(|inner| inner.downcast_ref::<io::Error>())
            .unwrap_or(error)
            .kind(),
        _ => io::ErrorKind::Other,
    };
    let reason = match &error {
        DialError::WrongPeerId { .. } => io::ErrorKind::PermissionDenied,
        DialError::Transport(routes)
            if routes
                .iter()
                .any(|(_, error)| kind(error) == io::ErrorKind::PermissionDenied) =>
        {
            io::ErrorKind::PermissionDenied
        }
        DialError::Transport(routes)
            if !routes.is_empty()
                && routes
                    .iter()
                    .all(|(_, error)| kind(error) == io::ErrorKind::TimedOut) =>
        {
            io::ErrorKind::TimedOut
        }
        _ => io::ErrorKind::Other,
    };
    io::Error::new(reason, error)
}

pub async fn connect(
    invitation: impl Into<Invitation>,
    timeout: Duration,
    allow_quic: bool,
    allow_lan_tcp: bool,
) -> io::Result<SessionIo> {
    let invitation = invitation.into();
    let peer = invitation.primary().peer;
    let mut swarm = swarm(Keypair::generate_ed25519(), allow_quic)?;
    let mut control = swarm.behaviour().session.new_control();
    let addresses: Vec<_> = invitation
        .endpoints
        .iter()
        .flat_map(|endpoint| {
            [
                allow_quic.then(|| endpoint.multiaddr()),
                (allow_lan_tcp && is_lan_tcp_ip(endpoint.socket.ip()))
                    .then(|| endpoint.multiaddr_for(SessionTransport::LanTcp)),
            ]
            .into_iter()
            .flatten()
        })
        .collect();
    if addresses.is_empty() {
        return Err(io::Error::new(
            io::ErrorKind::Unsupported,
            "no enabled direct transport for this invitation",
        ));
    }
    let dial = DialOpts::peer_id(peer).addresses(addresses).build();
    let connection = dial.connection_id();
    swarm.dial(dial).map_err(dial_error)?;
    let (stream, remote, transport) = tokio::time::timeout(timeout, async {
        let (remote, transport) = loop {
            match swarm.select_next_some().await {
                SwarmEvent::ConnectionEstablished { connection_id, endpoint, .. } if connection_id == connection => {
                    break socket_from_parts(&mut endpoint.get_remote_address().iter())
                        .ok_or_else(|| io::Error::other("invalid connected direct address"))?;
                }
                SwarmEvent::OutgoingConnectionError { connection_id, error, .. } if connection_id == connection => return Err(dial_error(error)),
                _ => {}
            }
        };
        let open = control.open_stream(peer, SESSION);
        tokio::pin!(open);
        loop {
            tokio::select! {
                result = &mut open => return result.map(|stream| (stream, remote, transport)).map_err(io::Error::other),
                event = swarm.select_next_some() => {
                    if matches!(event, SwarmEvent::ConnectionClosed { connection_id, .. } if connection_id == connection) {
                        return Err(io::Error::new(io::ErrorKind::ConnectionAborted, "direct session closed during negotiation"));
                    }
                }
            }
        }
    }).await??;
    let driver = tokio::spawn(async move {
        while !matches!(swarm.select_next_some().await, SwarmEvent::ConnectionClosed { connection_id, .. } if connection_id == connection)
        {
        }
    });
    Ok(SessionIo::new(stream, Some(driver), remote, transport))
}

pub struct Listener {
    swarm: Swarm<Behaviour>,
    incoming: IncomingStreams,
    pending: HashMap<PeerId, (SocketAddr, SocketAddr, SessionTransport)>,
    listeners: Vec<ListenerId>,
}

impl Listener {
    pub fn new(private_seed: &mut [u8]) -> io::Result<Self> {
        let key = Keypair::ed25519_from_bytes(private_seed).map_err(io::Error::other)?;
        let swarm = swarm(key, false)?;
        let incoming = swarm
            .behaviour()
            .session
            .new_control()
            .accept(SESSION)
            .map_err(io::Error::other)?;
        Ok(Self {
            swarm,
            incoming,
            pending: HashMap::new(),
            listeners: Vec::new(),
        })
    }

    pub fn local_peer_id(&self) -> PeerId {
        *self.swarm.local_peer_id()
    }

    pub fn listen_on(&mut self, socket: SocketAddr, transport: SessionTransport) -> io::Result<()> {
        let listener = self
            .swarm
            .listen_on(transport.address(socket))
            .map_err(io::Error::other)?;
        self.listeners.push(listener);
        Ok(())
    }

    pub async fn accept(&mut self) -> io::Result<(SessionIo, SocketAddr, SocketAddr)> {
        loop {
            tokio::select! {
                event = self.swarm.select_next_some() => self.process(event)?,
                incoming = self.incoming.next() => {
                    let (peer, stream) = incoming.ok_or_else(|| io::Error::other("direct stream listener closed"))?;
                    if let Some((local, remote, transport)) = self.pending.remove(&peer) {
                        return Ok((SessionIo::new(stream, None, remote, transport), local, remote));
                    }
                }
            }
        }
    }

    fn process(&mut self, event: SwarmEvent<BehaviourEvent>) -> io::Result<()> {
        match event {
            SwarmEvent::ConnectionEstablished {
                peer_id,
                endpoint:
                    ConnectedPoint::Listener {
                        local_addr,
                        send_back_addr,
                    },
                ..
            } => {
                if let (Some((local, transport)), Some((remote, _))) = (
                    socket_from_parts(&mut local_addr.iter()),
                    socket_from_parts(&mut send_back_addr.iter()),
                ) {
                    self.pending.insert(peer_id, (local, remote, transport));
                }
            }
            SwarmEvent::ConnectionClosed { peer_id, .. } => {
                self.pending.remove(&peer_id);
            }
            SwarmEvent::ListenerClosed { reason, .. } => {
                reason?;
                return Err(io::Error::other("direct listener closed"));
            }
            _ => {}
        }
        Ok(())
    }
}

impl Drop for Listener {
    fn drop(&mut self) {
        for listener in self.listeners.drain(..) {
            self.swarm.remove_listener(listener);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use tokio::io::{AsyncReadExt, AsyncWriteExt};

    #[tokio::test]
    async fn forwarded_ipv4_port_preserves_quic_peer_identity() -> io::Result<()> {
        check_forwarded_port(std::net::Ipv4Addr::LOCALHOST.into()).await
    }

    #[tokio::test]
    async fn forwarded_ipv6_port_preserves_quic_peer_identity() -> io::Result<()> {
        check_forwarded_port(std::net::Ipv6Addr::LOCALHOST.into()).await
    }

    #[tokio::test]
    async fn unanswered_ipv6_handshake_reports_a_timeout() -> io::Result<()> {
        let socket = tokio::net::UdpSocket::bind("[::1]:0").await?;
        let peer = Keypair::generate_ed25519().public().to_peer_id();
        let endpoint = Endpoint::new(socket.local_addr()?, peer).unwrap();
        let error = connect(endpoint, Duration::from_secs(8), true, false)
            .await
            .err()
            .unwrap();
        assert_eq!(error.kind(), io::ErrorKind::TimedOut, "{error}");
        assert!(error
            .get_ref()
            .and_then(|error| error.downcast_ref::<DialError>())
            .is_some());
        Ok(())
    }

    #[tokio::test]
    async fn multiple_routes_ignore_a_stale_identity_and_use_the_correct_host() -> io::Result<()> {
        let mut stale = Listener::new(&mut [1; 32])?;
        let mut host = Listener::new(&mut [2; 32])?;
        let unused = tokio::net::UdpSocket::bind("[::1]:0").await?;
        let stale_address =
            listen_on_ephemeral(&mut stale, std::net::Ipv4Addr::LOCALHOST.into()).await?;
        let host_address =
            listen_on_ephemeral(&mut host, std::net::Ipv6Addr::LOCALHOST.into()).await?;
        let peer = host.local_peer_id();
        let invitation =
            Invitation::new([unused.local_addr()?, stale_address, host_address], peer).unwrap();
        let id = invitation.to_string();
        assert_eq!(crate::import(&id).as_deref(), Some(id.as_str()));
        assert!(Invitation::parse(&format!("RV2_::1_0+127.0.0.1_12_{peer}")).is_none());
        assert!(Invitation::new(["[fe80::1]:1234".parse().unwrap()], peer).is_none());
        tokio::time::timeout(Duration::from_secs(5), async {
            tokio::select! {
                result = async {
                    let (_, stream) = tokio::try_join!(host.accept(), connect(Invitation::parse(&id).unwrap(), Duration::from_secs(4), true, false))?;
                    assert_eq!(stream.remote_addr(), host_address);
                    Ok(())
                } => result,
                result = stale.accept() => {
                    result?;
                    Err(io::Error::other("stale address received the session stream"))
                }
            }
        }).await?
    }

    async fn listen_on_ephemeral(listener: &mut Listener, ip: IpAddr) -> io::Result<SocketAddr> {
        listener.listen_on(SocketAddr::new(ip, 0), SessionTransport::Quic)?;
        loop {
            if let SwarmEvent::NewListenAddr { address, .. } =
                listener.swarm.select_next_some().await
            {
                return socket_from_parts(&mut address.iter())
                    .map(|(socket, _)| socket)
                    .ok_or_else(|| io::Error::other("invalid listener address"));
            }
        }
    }

    async fn check_forwarded_port(loopback: IpAddr) -> io::Result<()> {
        let mut seed = [7; 32];
        let mut listener = Listener::new(&mut seed)?;
        let socket = listen_on_ephemeral(&mut listener, loopback).await?;
        let peer = listener.local_peer_id();
        let endpoint = Endpoint::new(socket, peer).unwrap();
        assert_eq!(
            Endpoint::parse(&endpoint.multiaddr().to_string())
                .unwrap()
                .peer,
            peer
        );
        assert_eq!(
            crate::import(&endpoint.multiaddr().to_string()).unwrap(),
            endpoint.to_string()
        );
        assert_eq!(
            Endpoint::parse(&endpoint.to_string()).unwrap().socket,
            socket
        );
        assert!(Endpoint::parse(&format!("{}/p2p-circuit", endpoint.multiaddr())).is_none());

        // Model an external UDP port on loopback while keeping the QUIC handshake end to end.
        let forwarder = tokio::net::UdpSocket::bind((loopback, 0)).await?;
        let external = forwarder.local_addr()?;
        let advertised = Endpoint::new(external, peer).unwrap();
        let invitation = crate::import(&advertised.multiaddr().to_string()).unwrap();
        let forward = async move {
            let mut client = None;
            let mut packet = [0; 65_536];
            loop {
                let (size, source) = forwarder.recv_from(&mut packet).await?;
                if source == socket {
                    if let Some(client) = client {
                        forwarder.send_to(&packet[..size], client).await?;
                    }
                } else {
                    client = Some(source);
                    forwarder.send_to(&packet[..size], socket).await?;
                }
            }
        };
        let (received, delivered) = tokio::sync::oneshot::channel();
        let server = async move {
            let (mut stream, local, remote) = listener.accept().await?;
            assert_eq!(local, socket);
            assert_eq!(remote, external);
            let exchange = async move {
                let mut data = [0; 5];
                stream.read_exact(&mut data).await?;
                assert_eq!(&data, b"frame");
                stream.write_all(b"ack").await?;
                stream.shutdown().await?;
                delivered.await.map_err(io::Error::other)
            };
            tokio::select! {
                result = exchange => result,
                unexpected = listener.accept() => {
                    unexpected?;
                    Err(io::Error::other("unexpected second session"))
                }
            }
        };
        let client = async move {
            let wrong =
                Endpoint::new(socket, Keypair::generate_ed25519().public().to_peer_id()).unwrap();
            let error = connect(wrong, Duration::from_secs(3), true, false)
                .await
                .err()
                .unwrap();
            assert_ne!(error.kind(), io::ErrorKind::TimedOut, "{error}");
            let endpoint = Endpoint::parse(&invitation).unwrap();
            assert_eq!(endpoint.socket_addr(), external);
            assert_eq!(endpoint.peer_id(), peer);
            let mut stream = connect(endpoint, Duration::from_secs(3), true, false).await?;
            assert_eq!(stream.remote_addr(), external);
            stream.write_all(b"frame").await?;
            let mut data = [0; 3];
            stream.read_exact(&mut data).await?;
            assert_eq!(&data, b"ack");
            received
                .send(())
                .map_err(|_| io::Error::other("listener closed before delivery"))?;
            Ok(())
        };
        tokio::time::timeout(Duration::from_secs(8), async {
            tokio::select! {
                result = async { tokio::try_join!(server, client) } => result.map(|_| ()),
                result = forward => result,
            }
        })
        .await??;
        Ok(())
    }
}
