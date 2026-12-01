#[cfg(not(target_os = "ios"))]
use hbb_common::config::Config;
use hbb_common::{
    ResultType, allow_err,
    anyhow::bail,
    config::{self, RENDEZVOUS_PORT},
    log,
    protobuf::Message as _,
    rendezvous_proto::*,
    tokio::{
        self,
        sync::mpsc::{Receiver, Sender, channel},
    },
};

use std::{
    collections::{HashMap, HashSet},
    net::{IpAddr, Ipv4Addr, SocketAddr, UdpSocket},
    sync::Arc,
    time::{Duration, Instant},
};

type Message = RendezvousMessage;

#[cfg(not(target_os = "ios"))]
pub(super) fn start_listening() -> ResultType<()> {
    let addr = SocketAddr::from(([0, 0, 0, 0], get_broadcast_port()));
    let socket = std::net::UdpSocket::bind(addr)?;
    socket.set_read_timeout(Some(std::time::Duration::from_millis(1000)))?;
    log::info!("lan discovery listener started");
    loop {
        let mut buf = [0; 2048];
        if let Ok((len, addr)) = socket.recv_from(&mut buf) {
            if let Ok(msg_in) = Message::parse_from_bytes(&buf[0..len]) {
                match msg_in.union {
                    Some(rendezvous_message::Union::PeerDiscovery(p)) => {
                        if p.cmd == "ping"
                            && config::option2bool(
                                "enable-lan-discovery",
                                &Config::get_option("enable-lan-discovery"),
                            )
                        {
                            let id = Config::get_id();
                            if p.id == id {
                                continue;
                            }
                            if let Some(self_addr) = local_ipv4_for(addr) {
                                let mut msg_out = Message::new();
                                let mut hostname = crate::whoami_hostname();
                                // The default hostname is "localhost" which is a bit confusing
                                if hostname == "localhost" {
                                    hostname = "unknown".to_owned();
                                }
                                let peer = PeerDiscovery {
                                    cmd: "pong".to_owned(),
                                    mac: interface_macs().remove(&self_addr).unwrap_or_default(),
                                    id,
                                    hostname,
                                    username: crate::platform::get_active_username(),
                                    platform: crate::common::platform_name(),
                                    ..Default::default()
                                };
                                msg_out.set_peer_discovery(peer);
                                socket.send_to(&msg_out.write_to_bytes()?, addr).ok();
                            }
                        }
                    }
                    _ => {}
                }
            }
        }
    }
}

#[tokio::main(flavor = "current_thread")]
pub async fn discover() -> ResultType<()> {
    let interfaces = Arc::new(interface_macs());
    let sockets = send_query(&interfaces)?;
    let rx = spawn_wait_responses(sockets, interfaces);
    handle_received_peers(rx).await?;

    log::info!("discover ping done");
    Ok(())
}

#[cfg(not(target_os = "ios"))]
pub fn send_wol(id: String) {
    let interfaces = default_net::get_interfaces();
    for peer in &config::LanPeers::load().peers {
        if peer.id == id {
            for (_, mac) in peer.ip_mac.iter() {
                if let Ok(mac_addr) = mac.parse() {
                    for interface in &interfaces {
                        for ipv4 in &interface.ipv4 {
                            // remove below mask check to avoid unexpected bug
                            // if (u32::from(ipv4.addr) & u32::from(ipv4.netmask)) == (u32::from(peer_ip) & u32::from(ipv4.netmask))
                            log::info!("Send wol to {mac_addr} of {}", ipv4.addr);
                            allow_err!(wol::send_wol(mac_addr, None, Some(IpAddr::V4(ipv4.addr))));
                        }
                    }
                }
            }
            break;
        }
    }
}

#[inline]
fn get_broadcast_port() -> u16 {
    (RENDEZVOUS_PORT + 3) as _
}

fn local_ipv4_for(peer: SocketAddr) -> Option<Ipv4Addr> {
    let socket = UdpSocket::bind((Ipv4Addr::UNSPECIFIED, 0)).ok()?;
    socket.connect(peer).ok()?;
    match socket.local_addr().ok()?.ip() {
        IpAddr::V4(ip) => Some(ip),
        IpAddr::V6(_) => None,
    }
}

fn interface_macs() -> HashMap<Ipv4Addr, String> {
    #[cfg(target_os = "ios")]
    return HashMap::new();
    #[cfg(not(target_os = "ios"))]
    {
        let mut interfaces = HashMap::new();
        for interface in default_net::get_interfaces() {
            let mac = interface
                .mac_addr
                .map(|mac| mac.address())
                .unwrap_or_default();
            for ipv4 in interface.ipv4 {
                interfaces
                    .entry(ipv4.addr)
                    .and_modify(|known: &mut String| {
                        if known.is_empty() {
                            known.clone_from(&mac);
                        }
                    })
                    .or_insert_with(|| mac.clone());
            }
        }
        interfaces.remove(&Ipv4Addr::UNSPECIFIED);
        interfaces
    }
}

fn send_query(interfaces: &HashMap<Ipv4Addr, String>) -> ResultType<Vec<tokio::net::UdpSocket>> {
    let mut msg_out = Message::new();
    // We may not be able to get the mac address on mobile platforms.
    // So we need to use the id to avoid discovering ourselves.
    #[cfg(any(target_os = "android", target_os = "ios"))]
    let id = crate::ui_interface::get_id();
    // `crate::ui_interface::get_id()` will cause error:
    // `get_id()` uses async code with `current_thread`, which is not allowed in this context.
    //
    // No need to get id for desktop platforms.
    // We can use the mac address to identify the device.
    #[cfg(not(any(target_os = "android", target_os = "ios")))]
    let id = "".to_owned();
    let peer = PeerDiscovery {
        cmd: "ping".to_owned(),
        id,
        ..Default::default()
    };
    msg_out.set_peer_discovery(peer);
    let out = msg_out.write_to_bytes()?;
    let maddr = SocketAddr::from(([255, 255, 255, 255], get_broadcast_port()));
    let mut sockets = Vec::new();
    for ip in interfaces.keys().copied().chain([Ipv4Addr::UNSPECIFIED]) {
        let Ok(socket) = UdpSocket::bind((ip, 0)) else {
            continue;
        };
        if socket.set_broadcast(true).is_err() || socket.send_to(&out, maddr).is_err() {
            continue;
        }
        socket.set_nonblocking(true)?;
        sockets.push(tokio::net::UdpSocket::from_std(socket)?);
    }
    if sockets.is_empty() {
        bail!("Could not broadcast LAN discovery on any IPv4 interface");
    }
    log::info!("discover ping sent");
    Ok(sockets)
}

async fn wait_response(
    socket: tokio::net::UdpSocket,
    interfaces: Arc<HashMap<Ipv4Addr, String>>,
    tx: Sender<config::DiscoveryPeer>,
) -> ResultType<()> {
    let bound_ip = match socket.local_addr()?.ip() {
        IpAddr::V4(ip) if !ip.is_unspecified() => Some(ip),
        _ => None,
    };
    let idle = Duration::from_secs(3);
    let mut deadline = tokio::time::Instant::now() + idle;
    let mut buf = [0; 2048];
    while tokio::time::Instant::now() < deadline {
        let Ok(packet) = tokio::time::timeout_at(deadline, socket.recv_from(&mut buf)).await else {
            break;
        };
        let (len, sender) = packet?;
        let Ok(message) = Message::parse_from_bytes(&buf[..len]) else {
            continue;
        };
        let Some(rendezvous_message::Union::PeerDiscovery(peer)) = message.union else {
            continue;
        };
        if peer.cmd != "pong" || !crate::common::is_valid_untrusted_peer_id(&peer.id) {
            continue;
        }
        let local_ip = bound_ip.or_else(|| local_ipv4_for(sender));
        if !peer.mac.is_empty() && local_ip.and_then(|ip| interfaces.get(&ip)) == Some(&peer.mac) {
            continue;
        }
        deadline = tokio::time::Instant::now() + idle;
        let result = config::DiscoveryPeer {
            id: peer.id,
            ip_mac: HashMap::from([(sender.ip().to_string(), peer.mac)]),
            username: peer.username,
            hostname: peer.hostname,
            platform: peer.platform,
            online: true,
        };
        if tx.send(result).await.is_err() {
            break;
        }
    }
    Ok(())
}

fn spawn_wait_responses(
    sockets: Vec<tokio::net::UdpSocket>,
    interfaces: Arc<HashMap<Ipv4Addr, String>>,
) -> Receiver<config::DiscoveryPeer> {
    let (tx, rx) = channel(64);
    for socket in sockets {
        let tx_clone = tx.clone();
        let interfaces = Arc::clone(&interfaces);
        tokio::spawn(async move {
            allow_err!(wait_response(socket, interfaces, tx_clone).await);
        });
    }
    rx
}

async fn handle_received_peers(mut rx: Receiver<config::DiscoveryPeer>) -> ResultType<()> {
    let mut peers = config::LanPeers::load().peers;
    peers.iter_mut().for_each(|peer| {
        peer.online = false;
    });

    let mut response_set = HashSet::new();
    let mut last_write_time: Option<Instant> = None;
    while let Some(mut peer) = rx.recv().await {
        let seen = !response_set.insert(peer.id.clone());
        if let Some(pos) = peers.iter().position(|old| old.is_same_peer(&peer)) {
            if seen {
                peer.ip_mac.extend(peers[pos].ip_mac.drain());
            }
            peers[pos] = peer;
            peers[..=pos].rotate_right(1);
        } else {
            peers.insert(0, peer);
        }
        if last_write_time
            .map(|t| t.elapsed().as_millis() > 300)
            .unwrap_or(true)
        {
            config::LanPeers::store(&peers);
            #[cfg(feature = "flutter")]
            crate::flutter_ffi::main_load_lan_peers();
            last_write_time = Some(Instant::now());
        }
    }

    config::LanPeers::store(&peers);
    #[cfg(feature = "flutter")]
    crate::flutter_ffi::main_load_lan_peers();
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn lan_scan_filters_datagrams_and_closes_after_idle() {
        let scanner = tokio::net::UdpSocket::bind((Ipv4Addr::LOCALHOST, 0))
            .await
            .unwrap();
        let destination = scanner.local_addr().unwrap();
        let responder = tokio::net::UdpSocket::bind((Ipv4Addr::LOCALHOST, 0))
            .await
            .unwrap();
        let interfaces = HashMap::from([(Ipv4Addr::LOCALHOST, "local".to_owned())]);
        let mut responses = spawn_wait_responses(vec![scanner], Arc::new(interfaces));
        responder.send_to(&[0xff], destination).await.unwrap();
        for (cmd, id, mac) in [
            ("ping", "111111111", ""),
            ("pong", "../bad", ""),
            ("pong", "222222222", "local"),
            ("pong", "333333333", ""),
        ] {
            let mut message = Message::new();
            message.set_peer_discovery(PeerDiscovery {
                cmd: cmd.into(),
                id: id.into(),
                mac: mac.into(),
                ..Default::default()
            });
            responder
                .send_to(&message.write_to_bytes().unwrap(), destination)
                .await
                .unwrap();
        }
        let peer = tokio::time::timeout(Duration::from_secs(3), responses.recv())
            .await
            .unwrap()
            .unwrap();
        assert_eq!(peer.id, "333333333");
        assert_eq!(peer.ip_mac.get("127.0.0.1").map(String::as_str), Some(""));
        assert!(
            tokio::time::timeout(Duration::from_secs(5), responses.recv())
                .await
                .unwrap()
                .is_none()
        );
    }
}
