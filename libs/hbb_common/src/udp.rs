use crate::ResultType;
use anyhow::{anyhow, Context};
use bytes::{Bytes, BytesMut};
use fast_socks5::{
    client::Socks5Stream, util::target_addr::TargetAddr as RelayAddr, AuthenticationMethod,
    Socks5Command,
};
use futures::{SinkExt, StreamExt};
use protobuf::Message;
use socket2::{Domain, Socket, Type};
use std::net::SocketAddr;
use tokio::{
    io::AsyncReadExt,
    net::{lookup_host, TcpStream, ToSocketAddrs, UdpSocket},
};
use tokio_socks::{IntoTargetAddr, TargetAddr};
use tokio_util::{codec::BytesCodec, udp::UdpFramed};

pub enum FramedSocket {
    Direct(UdpFramed<BytesCodec>),
    ProxySocks(UdpAssociation),
}

pub struct UdpAssociation {
    control: Socks5Stream<TcpStream>,
    datagrams: UdpFramed<BytesCodec>,
}

#[cfg(test)]
mod proxy_tests {
    use super::*;
    use tokio::{io::AsyncWriteExt, net::TcpListener};

    #[tokio::test]
    async fn association_keeps_control_and_round_trips_all_address_types() -> ResultType<()> {
        for authenticated in [false, true] {
            let tcp = TcpListener::bind("127.0.0.1:0").await?;
            let proxy = tcp.local_addr()?;
            let udp = UdpSocket::bind("127.0.0.1:0").await?;
            let port = udp.local_addr()?.port().to_be_bytes();
            let (finish, done) = tokio::sync::oneshot::channel();
            let server = tokio::spawn(async move {
                let (mut stream, _) = tcp.accept().await?;
                assert_eq!(stream.read_u8().await?, 5);
                let mut methods = vec![0; stream.read_u8().await? as usize];
                stream.read_exact(&mut methods).await?;
                let method = if authenticated { 2 } else { 0 };
                assert!(methods.contains(&method));
                stream.write_all(&[5, method]).await?;
                if authenticated {
                    let mut credentials = [0; 5];
                    stream.read_exact(&mut credentials).await?;
                    assert_eq!(&credentials, b"\x01\x01u\x01p");
                    stream.write_all(&[1, 0]).await?;
                }
                let mut request = [0; 10];
                stream.read_exact(&mut request).await?;
                assert_eq!(&request[..8], &[5, 3, 0, 1, 127, 0, 0, 1]);
                stream
                    .write_all(&[5, 0, 0, 1, 127, 0, 0, 1, port[0], port[1]])
                    .await?;
                let expected = [
                    &b"\0\0\0\x01\x7f\0\0\x01\0\x50test"[..],
                    &b"\0\0\0\x04\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\x01\0\x50test"[..],
                    &b"\0\0\0\x03\x09peer.test\0\x50test"[..],
                ];
                for wire in expected {
                    let mut packet = [0; 64];
                    let (n, client) = udp.recv_from(&mut packet).await?;
                    assert_eq!(client.port().to_be_bytes(), request[8..]);
                    assert_eq!(&packet[..n], wire);
                    udp.send_to(wire, client).await?;
                }
                let _ = done.await;
                Ok::<_, std::io::Error>(())
            });
            let username = if authenticated { "u" } else { "" };
            let mut socket =
                FramedSocket::new_proxy(proxy, "127.0.0.1:0", username, "p", 2000).await?;
            for address in ["127.0.0.1:80", "[::1]:80", "peer.test:80"] {
                let addr = address.into_target_addr()?;
                socket.send_raw(b"test", addr.clone()).await?;
                let (data, from) = socket
                    .next_timeout(2000)
                    .await
                    .context("missing UDP reply")??;
                assert_eq!(data.as_ref(), b"test");
                assert_eq!(from, addr);
            }
            finish.send(()).unwrap();
            server.await??;
            assert!(
                tokio::time::timeout(std::time::Duration::from_secs(2), socket.next())
                    .await?
                    .is_none()
            );
        }
        Ok(())
    }
}

impl UdpAssociation {
    async fn connect(
        proxy: impl ToSocketAddrs,
        local: impl ToSocketAddrs,
        username: &str,
        password: &str,
    ) -> ResultType<Self> {
        let auth = if username.trim().is_empty() {
            None
        } else {
            anyhow::ensure!(
                username.len() <= 255 && (1..=255).contains(&password.len()),
                "invalid SOCKS credential length"
            );
            Some(AuthenticationMethod::Password {
                username: username.into(),
                password: password.into(),
            })
        };
        let socket = UdpSocket::bind(local).await?;
        let tcp = TcpStream::connect(proxy).await?;
        let peer = tcp.peer_addr()?;
        let mut control = Socks5Stream::use_stream(tcp, auth, Default::default()).await?;
        let relay = control
            .request(
                Socks5Command::UDPAssociate,
                RelayAddr::Ip(socket.local_addr()?),
            )
            .await?;
        match relay {
            RelayAddr::Ip(mut addr) => {
                if addr.ip().is_unspecified() {
                    addr.set_ip(peer.ip());
                }
                socket.connect(addr).await?;
            }
            RelayAddr::Domain(name, port) => socket.connect((name.as_str(), port)).await?,
        }
        Ok(Self {
            control,
            datagrams: UdpFramed::new(socket, BytesCodec::new()),
        })
    }

    async fn send(&self, payload: &[u8], target: TargetAddr<'_>) -> ResultType<()> {
        let addr = match target {
            TargetAddr::Ip(addr) => RelayAddr::Ip(addr),
            TargetAddr::Domain(name, port) => RelayAddr::Domain(name.into_owned(), port),
        };
        let mut packet = fast_socks5::new_udp_header(addr)?;
        packet.extend_from_slice(payload);
        self.datagrams.get_ref().send(&packet).await?;
        Ok(())
    }

    async fn next(&mut self) -> Option<ResultType<(BytesMut, TargetAddr<'static>)>> {
        let mut control_byte = [0];
        let packet = tokio::select! {
            biased;
            end = self.control.read(&mut control_byte) => return end.err().map(|err| Err(err.into())),
            packet = self.datagrams.next() => packet?,
        };
        Some(match packet {
            Ok((packet, _)) => Self::decode(packet).await,
            Err(err) => Err(err.into()),
        })
    }

    async fn decode(mut packet: BytesMut) -> ResultType<(BytesMut, TargetAddr<'static>)> {
        let (fragment, source, payload) = fast_socks5::parse_udp_request(&packet).await?;
        anyhow::ensure!(fragment == 0, "fragmented SOCKS datagram");
        let source = match source {
            RelayAddr::Ip(addr) => TargetAddr::Ip(addr),
            RelayAddr::Domain(name, port) => TargetAddr::Domain(name.into(), port),
        };
        let header_len = packet.len() - payload.len();
        Ok((packet.split_off(header_len), source))
    }
}

fn new_socket(addr: SocketAddr, reuse: bool, buf_size: usize) -> Result<Socket, std::io::Error> {
    let socket = match addr {
        SocketAddr::V4(..) => Socket::new(Domain::IPV4, Type::DGRAM, None),
        SocketAddr::V6(..) => Socket::new(Domain::IPV6, Type::DGRAM, None),
    }?;
    if reuse {
        // windows has no reuse_port, but its reuse_address
        // almost equals to unix's reuse_port + reuse_address,
        // though may introduce nondeterministic behavior
        // illumos has no support for SO_REUSEPORT
        #[cfg(all(unix, not(target_os = "illumos")))]
        socket.set_reuse_port(true).ok();
        socket.set_reuse_address(true).ok();
    }
    // only nonblocking work with tokio, https://stackoverflow.com/questions/64649405/receiver-on-tokiompscchannel-only-receives-messages-when-buffer-is-full
    socket.set_nonblocking(true)?;
    if buf_size > 0 {
        socket.set_recv_buffer_size(buf_size).ok();
    }
    log::debug!(
        "Receive buf size of udp {}: {:?}",
        addr,
        socket.recv_buffer_size()
    );
    if addr.is_ipv6() && addr.ip().is_unspecified() && addr.port() > 0 {
        socket.set_only_v6(false).ok();
    }
    socket.bind(&addr.into())?;
    Ok(socket)
}

#[cfg(test)]
#[tokio::test]
async fn reusable_ipv4_socket_receives_direct_datagrams() -> ResultType<()> {
    let mut receiver = FramedSocket::new_reuse("127.0.0.1:0", true, 64 * 1024).await?;
    let sender = UdpSocket::bind("127.0.0.1:0").await?;
    sender
        .send_to(b"direct", receiver.local_addr().unwrap())
        .await?;
    let (data, source) = receiver
        .next_timeout(5000)
        .await
        .context("missing UDP packet")??;
    assert_eq!(data.as_ref(), b"direct");
    assert_eq!(source, TargetAddr::Ip(sender.local_addr()?));
    Ok(())
}

impl FramedSocket {
    pub async fn new<T: ToSocketAddrs>(addr: T) -> ResultType<Self> {
        Self::new_reuse(addr, false, 0).await
    }

    pub async fn new_reuse<T: ToSocketAddrs>(
        addr: T,
        reuse: bool,
        buf_size: usize,
    ) -> ResultType<Self> {
        let addr = lookup_host(&addr)
            .await?
            .next()
            .context("could not resolve to any address")?;
        Ok(Self::Direct(UdpFramed::new(
            UdpSocket::from_std(new_socket(addr, reuse, buf_size)?.into())?,
            BytesCodec::new(),
        )))
    }

    pub async fn new_proxy<P: ToSocketAddrs, T: ToSocketAddrs>(
        proxy: P,
        local: T,
        username: &str,
        password: &str,
        ms_timeout: u64,
    ) -> ResultType<Self> {
        let framed = super::timeout(
            ms_timeout,
            UdpAssociation::connect(proxy, local, username, password),
        )
        .await??;
        Ok(Self::ProxySocks(framed))
    }

    #[inline]
    pub async fn send(
        &mut self,
        msg: &impl Message,
        addr: impl IntoTargetAddr<'_>,
    ) -> ResultType<()> {
        let addr = addr.into_target_addr()?.to_owned();
        let send_data = Bytes::from(msg.write_to_bytes()?);
        match self {
            Self::Direct(f) => {
                if let TargetAddr::Ip(addr) = addr {
                    f.send((send_data, addr)).await?
                }
            }
            Self::ProxySocks(f) => f.send(&send_data, addr).await?,
        };
        Ok(())
    }

    // https://stackoverflow.com/a/68733302/1926020
    #[inline]
    pub async fn send_raw(
        &mut self,
        msg: &'static [u8],
        addr: impl IntoTargetAddr<'static>,
    ) -> ResultType<()> {
        let addr = addr.into_target_addr()?.to_owned();

        match self {
            Self::Direct(f) => {
                if let TargetAddr::Ip(addr) = addr {
                    f.send((Bytes::from(msg), addr)).await?
                }
            }
            Self::ProxySocks(f) => f.send(msg, addr).await?,
        };
        Ok(())
    }

    #[inline]
    pub async fn next(&mut self) -> Option<ResultType<(BytesMut, TargetAddr<'static>)>> {
        match self {
            Self::Direct(f) => match f.next().await {
                Some(Ok((data, addr))) => {
                    Some(Ok((data, addr.into_target_addr().ok()?.to_owned())))
                }
                Some(Err(e)) => Some(Err(anyhow!(e))),
                None => None,
            },
            Self::ProxySocks(f) => f.next().await,
        }
    }

    #[inline]
    pub async fn next_timeout(
        &mut self,
        ms: u64,
    ) -> Option<ResultType<(BytesMut, TargetAddr<'static>)>> {
        if let Ok(res) =
            tokio::time::timeout(std::time::Duration::from_millis(ms), self.next()).await
        {
            res
        } else {
            None
        }
    }

    pub fn local_addr(&self) -> Option<SocketAddr> {
        if let FramedSocket::Direct(x) = self {
            if let Ok(v) = x.get_ref().local_addr() {
                return Some(v);
            }
        }
        None
    }
}
