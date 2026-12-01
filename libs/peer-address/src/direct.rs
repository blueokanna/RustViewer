use futures::StreamExt;
pub use libp2p::PeerId;
use libp2p::{
    connection_limits::{self, ConnectionLimits},
    core::{muxing::StreamMuxerBox, ConnectedPoint, Transport},
    identity::{ed25519, Keypair},
    multiaddr::Protocol,
    swarm::{dial_opts::DialOpts, NetworkBehaviour, Stream, SwarmEvent},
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

const SESSION: StreamProtocol = StreamProtocol::new("/rustviewer/session/1");
const ID_PREFIX: &str = "RV2_";

/// A direct QUIC address pinned to the host's public identity.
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
        let socket = socket_from_parts(&mut parts)?;
        let Protocol::P2p(peer) = parts.next()? else {
            return None;
        };
        parts.next().is_none().then(|| Self::new(socket, peer))?
    }

    pub fn is_explicit(input: &str) -> bool {
        input.starts_with(ID_PREFIX)
    }

    pub fn multiaddr(&self) -> Multiaddr {
        quic_address(self.socket).with(Protocol::P2p(self.peer))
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

fn quic_address(socket: SocketAddr) -> Multiaddr {
    Multiaddr::from(socket.ip())
        .with(Protocol::Udp(socket.port()))
        .with(Protocol::QuicV1)
}

fn socket_from_parts<'a>(parts: &mut impl Iterator<Item = Protocol<'a>>) -> Option<SocketAddr> {
    let ip = match parts.next()? {
        Protocol::Ip4(ip) => IpAddr::V4(ip),
        Protocol::Ip6(ip) => IpAddr::V6(ip),
        _ => return None,
    };
    let Protocol::Udp(port) = parts.next()? else {
        return None;
    };
    matches!(parts.next(), Some(Protocol::QuicV1)).then_some(SocketAddr::new(ip, port))
}

#[derive(NetworkBehaviour)]
struct Behaviour {
    limits: connection_limits::Behaviour,
    session: libp2p_stream::Behaviour,
}

fn swarm(key: Keypair) -> Swarm<Behaviour> {
    let mut config = quic::Config::new(&key);
    config.max_concurrent_stream_limit = 1;
    let transport = quic::tokio::Transport::new(config)
        .map(|(peer, muxer), _| (peer, StreamMuxerBox::new(muxer)))
        .boxed();
    Swarm::new(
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
        .with_idle_connection_timeout(Duration::from_secs(8)),
    )
}

pub struct SessionIo {
    // The framing layer stores Send + Sync I/O. Polling uses exclusive access to the stream.
    stream: Mutex<Compat<Stream>>,
    driver: Option<JoinHandle<()>>,
}

impl SessionIo {
    fn new(stream: Stream, driver: Option<JoinHandle<()>>) -> Self {
        Self {
            stream: Mutex::new(stream.compat()),
            driver,
        }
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

pub async fn connect(endpoint: Endpoint, timeout: Duration) -> io::Result<SessionIo> {
    let mut swarm = swarm(Keypair::generate_ed25519());
    let mut control = swarm.behaviour().session.new_control();
    let dial = DialOpts::peer_id(endpoint.peer)
        .addresses(vec![endpoint.multiaddr()])
        .build();
    let connection = dial.connection_id();
    swarm.dial(dial).map_err(io::Error::other)?;
    let stream = tokio::time::timeout(timeout, async {
        loop {
            match swarm.select_next_some().await {
                SwarmEvent::ConnectionEstablished { connection_id, .. } if connection_id == connection => break,
                SwarmEvent::OutgoingConnectionError { connection_id, error, .. } if connection_id == connection => return Err(io::Error::other(error)),
                _ => {}
            }
        }
        let open = control.open_stream(endpoint.peer, SESSION);
        tokio::pin!(open);
        loop {
            tokio::select! {
                result = &mut open => return result.map_err(io::Error::other),
                event = swarm.select_next_some() => {
                    if matches!(event, SwarmEvent::ConnectionClosed { connection_id, .. } if connection_id == connection) {
                        return Err(io::Error::new(io::ErrorKind::ConnectionAborted, "QUIC session closed during negotiation"));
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
    Ok(SessionIo::new(stream, Some(driver)))
}

pub struct Listener {
    swarm: Swarm<Behaviour>,
    incoming: IncomingStreams,
    pending: HashMap<PeerId, (SocketAddr, SocketAddr)>,
}

impl Listener {
    pub fn new(private_seed: &mut [u8]) -> io::Result<Self> {
        let key = Keypair::ed25519_from_bytes(private_seed).map_err(io::Error::other)?;
        let swarm = swarm(key);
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
        })
    }

    pub fn local_peer_id(&self) -> PeerId {
        *self.swarm.local_peer_id()
    }

    pub fn listen_on(&mut self, socket: SocketAddr) -> io::Result<()> {
        self.swarm
            .listen_on(quic_address(socket))
            .map_err(io::Error::other)?;
        Ok(())
    }

    pub async fn accept(&mut self) -> io::Result<(SessionIo, SocketAddr, SocketAddr)> {
        loop {
            tokio::select! {
                event = self.swarm.select_next_some() => self.process(event)?,
                incoming = self.incoming.next() => {
                    let (peer, stream) = incoming.ok_or_else(|| io::Error::other("QUIC stream listener closed"))?;
                    if let Some((local, remote)) = self.pending.remove(&peer) {
                        return Ok((SessionIo::new(stream, None), local, remote));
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
                if let (Some(local), Some(remote)) = (
                    socket_from_parts(&mut local_addr.iter()),
                    socket_from_parts(&mut send_back_addr.iter()),
                ) {
                    self.pending.insert(peer_id, (local, remote));
                }
            }
            SwarmEvent::ConnectionClosed { peer_id, .. } => {
                self.pending.remove(&peer_id);
            }
            SwarmEvent::ListenerClosed { reason, .. } => {
                reason?;
                return Err(io::Error::other("QUIC listener closed"));
            }
            _ => {}
        }
        Ok(())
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

    async fn check_forwarded_port(loopback: IpAddr) -> io::Result<()> {
        let mut seed = [7; 32];
        let mut listener = Listener::new(&mut seed)?;
        listener.listen_on(SocketAddr::new(loopback, 0))?;
        let socket = loop {
            if let SwarmEvent::NewListenAddr { address, .. } =
                listener.swarm.select_next_some().await
            {
                break socket_from_parts(&mut address.iter()).unwrap();
            }
        };
        let peer = *listener.swarm.local_peer_id();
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
        let server = async move {
            let (mut stream, local, remote) = listener.accept().await?;
            assert_eq!(local, socket);
            assert_eq!(remote, external);
            let exchange = async move {
                let mut data = [0; 5];
                stream.read_exact(&mut data).await?;
                assert_eq!(&data, b"frame");
                stream.write_all(b"ack").await?;
                stream.shutdown().await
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
            let error = connect(wrong, Duration::from_secs(3)).await.err().unwrap();
            assert_ne!(error.kind(), io::ErrorKind::TimedOut, "{error}");
            let endpoint = Endpoint::parse(&invitation).unwrap();
            assert_eq!(endpoint.socket_addr(), external);
            assert_eq!(endpoint.peer_id(), peer);
            let mut stream = connect(endpoint, Duration::from_secs(3)).await?;
            stream.write_all(b"frame").await?;
            let mut data = [0; 3];
            stream.read_exact(&mut data).await?;
            assert_eq!(&data, b"ack");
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
