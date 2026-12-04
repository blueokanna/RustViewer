use super::is_public_ip;
use hbb_common::{rand, tokio};
use igd_next::{
    aio::{tokio::search_gateway, Gateway, Provider},
    AddPortError, GatewayIpVersion, PortMappingProtocol, SearchOptions,
};
use std::{
    net::{IpAddr, Ipv4Addr, Ipv6Addr, SocketAddr},
    time::Duration,
};
use tokio::{net::UdpSocket, time};

const MAPPING_PORT: u16 = 5351;
const LIFETIME: u32 = 120;
const UDP: u8 = 17;
const UPNP_TIMEOUT: Duration = Duration::from_secs(5);

#[derive(Clone, Copy, PartialEq, Eq)]
pub(super) struct Route {
    pub local: Ipv4Addr,
    pub gateway: Ipv4Addr,
}

impl Route {
    pub(super) fn current() -> Option<Self> {
        let route = default_route()?;
        (!is_public_ip(route.local.into())
            && !route.local.is_loopback()
            && !route.local.is_unspecified()
            && !route.gateway.is_loopback()
            && !route.gateway.is_unspecified()
            && !route.gateway.is_multicast())
        .then_some(route)
    }

    pub(super) async fn map(
        self,
        internal: u16,
        previous: Option<SocketAddr>,
        nonce: [u8; 12],
    ) -> Option<(SocketAddr, Duration)> {
        let requested = previous.map_or(internal, |address| address.port());
        let pcp_or_nat_pmp = async {
            let socket = UdpSocket::bind((self.local, 0)).await.ok()?;
            socket.set_ttl(1).ok()?;
            socket.connect((self.gateway, MAPPING_PORT)).await.ok()?;
            if let Some(mapping) =
                pcp(&socket, self.local, internal, requested, previous, nonce).await
            {
                return Some(mapping);
            }
            nat_pmp(&socket, internal, requested).await
        };
        if let Some(lease) = pcp_or_nat_pmp.await {
            return Some(lease);
        }
        time::timeout(UPNP_TIMEOUT, async {
            let mut search = SearchOptions::default();
            search.bind_addr = (self.local, 0).into();
            search.gateway_ip_version = GatewayIpVersion::V4;
            let gateway = search_gateway(search).await.ok()?;
            upnp(&gateway, self, internal, requested).await
        })
        .await
        .ok()
        .flatten()
    }
}

async fn upnp(
    gateway: &Gateway<impl Provider>,
    route: Route,
    internal: u16,
    requested: u16,
) -> Option<(SocketAddr, Duration)> {
    if gateway.addr.ip() != IpAddr::V4(route.gateway) {
        return None;
    }
    let IpAddr::V4(external) = gateway.get_external_ip().await.ok()? else {
        return None;
    };
    if !is_public_ip(external.into()) {
        return None;
    }
    let local = (route.local, internal).into();
    let protocol = PortMappingProtocol::UDP;
    let description = "RustViewer QUIC";
    let port = match gateway
        .add_port(protocol, requested, local, LIFETIME, description)
        .await
    {
        Ok(()) => requested,
        Err(AddPortError::PortInUse | AddPortError::SamePortValuesRequired) => gateway
            .add_any_port(protocol, local, LIFETIME, description)
            .await
            .ok()?,
        Err(error) => {
            hbb_common::log::debug!("UPnP UDP mapping unavailable: {error}");
            return None;
        }
    };
    mapping(external, port, LIFETIME)
}

pub(super) fn nonce() -> [u8; 12] {
    rand::random()
}

fn mapping(ip: Ipv4Addr, port: u16, lifetime: u32) -> Option<(SocketAddr, Duration)> {
    (is_public_ip(ip.into()) && port != 0 && lifetime != 0).then(|| {
        (
            SocketAddr::new(ip.into(), port),
            Duration::from_secs(u64::from(lifetime.min(LIFETIME))),
        )
    })
}

async fn exchange<T>(
    socket: &UdpSocket,
    request: &[u8],
    parse: impl Fn(&[u8]) -> Option<T>,
) -> Option<T> {
    let mut buffer = [0; 1101];
    // Retransmit once on loss. Only the connected, on-link gateway can answer.
    for wait in [250, 500] {
        socket.send(request).await.ok()?;
        let result = time::timeout(Duration::from_millis(wait), async {
            loop {
                let length = socket.recv(&mut buffer).await.ok()?;
                if let Some(result) = parse(&buffer[..length]) {
                    return Some(result);
                }
            }
        })
        .await;
        if let Ok(result) = result {
            return result;
        }
    }
    None
}

async fn pcp(
    socket: &UdpSocket,
    local: Ipv4Addr,
    internal: u16,
    requested: u16,
    previous: Option<SocketAddr>,
    nonce: [u8; 12],
) -> Option<(SocketAddr, Duration)> {
    let mut packet = [0; 60];
    packet[..2].copy_from_slice(&[2, 1]); // PCP version 2, MAP
    packet[4..8].copy_from_slice(&LIFETIME.to_be_bytes());
    packet[8..24].copy_from_slice(&local.to_ipv6_mapped().octets());
    packet[24..36].copy_from_slice(&nonce);
    packet[36] = UDP;
    packet[40..42].copy_from_slice(&internal.to_be_bytes());
    packet[42..44].copy_from_slice(&requested.to_be_bytes());
    if let Some(IpAddr::V4(ip)) = previous.map(|address| address.ip()) {
        packet[44..60].copy_from_slice(&ip.to_ipv6_mapped().octets());
    }
    exchange(socket, &packet, |reply| {
        if reply.len() < 24 || reply.len() > 1100 || reply[..2] != [2, 0x81] {
            return None;
        }
        if reply[3] != 0 {
            return Some(None);
        }
        if reply.len() < 60 || reply[24..42] != packet[24..42] {
            return None;
        }
        let ip = Ipv6Addr::from(<[u8; 16]>::try_from(&reply[44..60]).ok()?).to_ipv4_mapped()?;
        Some(mapping(
            ip,
            read_port(&reply[42..44]),
            read_lifetime(&reply[4..8]),
        ))
    })
    .await
    .flatten()
}

async fn nat_pmp(
    socket: &UdpSocket,
    internal: u16,
    requested: u16,
) -> Option<(SocketAddr, Duration)> {
    let ip = exchange(socket, &[0, 0], |reply| {
        if reply.len() == 12 && reply[..4] == [0, 0x80, 0, 0] {
            return Some(Ipv4Addr::from(<[u8; 4]>::try_from(&reply[8..12]).ok()?));
        }
        None
    })
    .await?;
    if !is_public_ip(ip.into()) {
        return None;
    }
    let mut packet = [0; 12];
    packet[1] = 1; // NAT-PMP UDP mapping
    packet[4..6].copy_from_slice(&internal.to_be_bytes());
    packet[6..8].copy_from_slice(&requested.to_be_bytes());
    packet[8..12].copy_from_slice(&LIFETIME.to_be_bytes());
    exchange(socket, &packet, |reply| {
        if reply.len() != 16 || reply[..4] != [0, 0x81, 0, 0] || reply[8..10] != packet[4..6] {
            return None;
        }
        Some(mapping(
            ip,
            read_port(&reply[10..12]),
            read_lifetime(&reply[12..16]),
        ))
    })
    .await
    .flatten()
}

fn read_port(field: &[u8]) -> u16 {
    u16::from_be_bytes(field.try_into().unwrap())
}

fn read_lifetime(field: &[u8]) -> u32 {
    u32::from_be_bytes(field.try_into().unwrap())
}

#[cfg(windows)]
fn default_route() -> Option<Route> {
    use windows::Win32::{
        Foundation::NO_ERROR,
        NetworkManagement::IpHelper::{GetBestRoute2, MIB_IPFORWARD_ROW2},
        Networking::WinSock::{AF_INET, SOCKADDR_INET},
    };
    let mut destination = SOCKADDR_INET::default();
    destination.Ipv4.sin_family = AF_INET;
    destination.Ipv4.sin_addr.S_un.S_addr = u32::from_ne_bytes([192, 0, 2, 1]);
    let mut route = MIB_IPFORWARD_ROW2::default();
    let mut source = SOCKADDR_INET::default();
    // SAFETY: The destination and both writable outputs are valid. The family
    // tags are checked before reading the IPv4 union members.
    unsafe {
        if GetBestRoute2(None, 0, None, &destination, 0, &mut route, &mut source) != NO_ERROR
            || source.si_family != AF_INET
            || route.NextHop.si_family != AF_INET
        {
            return None;
        }
        Some(Route {
            local: Ipv4Addr::from(source.Ipv4.sin_addr.S_un.S_addr.to_ne_bytes()),
            gateway: Ipv4Addr::from(route.NextHop.Ipv4.sin_addr.S_un.S_addr.to_ne_bytes()),
        })
    }
}

#[cfg(target_os = "macos")]
fn default_route() -> Option<Route> {
    let IpAddr::V4(gateway) = default_net::get_default_gateway().ok()?.ip_addr else {
        return None;
    };
    Some(Route {
        local: source_for(gateway)?,
        gateway,
    })
}

#[cfg(target_os = "android")]
fn default_route() -> Option<Route> {
    let gateway = scrap::android::call_main_service_get_by_name("direct_quic_ipv4_gateway")
        .ok()?
        .parse()
        .ok()?;
    Some(Route {
        local: source_for(gateway)?,
        gateway,
    })
}

#[cfg(target_os = "linux")]
fn default_route() -> Option<Route> {
    std::fs::read_to_string("/proc/net/route")
        .ok()?
        .lines()
        .skip(1)
        .filter_map(|line| {
            let fields: Vec<_> = line.split_ascii_whitespace().collect();
            let [_, "00000000", gateway, flags, _, _, metric, "00000000", ..] = fields.as_slice()
            else {
                return None;
            };
            if u32::from_str_radix(flags, 16).ok()? & 3 != 3 {
                return None;
            }
            let gateway = Ipv4Addr::from(u32::from_str_radix(gateway, 16).ok()?.to_ne_bytes());
            Some((metric.parse::<u32>().ok()?, gateway))
        })
        .min_by_key(|(metric, _)| *metric)
        .and_then(|(_, gateway)| {
            Some(Route {
                local: source_for(gateway)?,
                gateway,
            })
        })
}

#[cfg(not(windows))]
fn source_for(gateway: Ipv4Addr) -> Option<Ipv4Addr> {
    let socket = std::net::UdpSocket::bind((Ipv4Addr::UNSPECIFIED, 0)).ok()?;
    // A UDP connect chooses the local interface without sending a packet.
    socket.connect((gateway, MAPPING_PORT)).ok()?;
    match socket.local_addr().ok()?.ip() {
        IpAddr::V4(ip) => Some(ip),
        _ => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[derive(Clone, Debug)]
    struct TestIgd;

    impl Provider for TestIgd {
        async fn send_async(
            url: &str,
            action: &str,
            body: &str,
        ) -> Result<String, igd_next::RequestError> {
            let (response, content) = if action.contains("#GetExternalIPAddress") {
                let ip = if url.ends_with("/private") {
                    "100.64.0.1"
                } else {
                    "8.8.4.4"
                };
                (
                    "GetExternalIPAddressResponse",
                    format!("<NewExternalIPAddress>{ip}</NewExternalIPAddress>"),
                )
            } else {
                assert!(url.ends_with("/public"));
                assert!(action.contains("#AddPortMapping"));
                for (name, value) in [
                    ("NewExternalPort", "30000"),
                    ("NewInternalPort", "21118"),
                    ("NewProtocol", "UDP"),
                    ("NewInternalClient", "192.168.1.20"),
                    ("NewLeaseDuration", "120"),
                ] {
                    assert!(body.contains(&format!("<{name}>{value}</{name}>")));
                }
                ("AddPortMappingResponse", String::new())
            };
            Ok(format!(
                "<s:Envelope xmlns:s='http://schemas.xmlsoap.org/soap/envelope/'><s:Body><u:{response} xmlns:u='urn:schemas-upnp-org:service:WANIPConnection:1'>{content}</u:{response}></s:Body></s:Envelope>"
            ))
        }
    }

    #[tokio::test]
    async fn upnp_renews_the_same_udp_port_and_ignores_private_external_addresses() {
        let route = Route {
            local: Ipv4Addr::new(192, 168, 1, 20),
            gateway: Ipv4Addr::new(192, 168, 1, 1),
        };
        let mut igd = Gateway {
            addr: (route.gateway, 5000).into(),
            root_url: "/root.xml".into(),
            control_url: "/public".into(),
            control_schema_url: "/schema.xml".into(),
            control_schema: [(
                "AddPortMapping".into(),
                [
                    "NewExternalPort",
                    "NewInternalPort",
                    "NewProtocol",
                    "NewInternalClient",
                    "NewLeaseDuration",
                ]
                .map(String::from)
                .to_vec(),
            )]
            .into(),
            service_type: "urn:schemas-upnp-org:service:WANIPConnection:1".into(),
            provider: TestIgd,
        };
        assert_eq!(
            upnp(&igd, route, 21118, 30000).await,
            Some(("8.8.4.4:30000".parse().unwrap(), Duration::from_secs(120)))
        );
        igd.control_url = "/private".into();
        assert_eq!(upnp(&igd, route, 21118, 30000).await, None);
        igd.addr.set_ip(Ipv4Addr::new(192, 168, 1, 2).into());
        igd.control_url = "/public".into();
        assert_eq!(upnp(&igd, route, 21118, 30000).await, None);
    }

    async fn sockets() -> std::io::Result<(UdpSocket, UdpSocket)> {
        let gateway = UdpSocket::bind("127.0.0.1:0").await?;
        let client = UdpSocket::bind("127.0.0.1:0").await?;
        client.connect(gateway.local_addr()?).await?;
        Ok((client, gateway))
    }

    #[tokio::test]
    async fn pcp_requires_the_request_nonce_and_keeps_the_gateway_port() -> std::io::Result<()> {
        let (client, gateway) = sockets().await?;
        let local = Ipv4Addr::new(192, 168, 1, 10);
        let nonce = [7; 12];
        let router = async {
            let mut packet = [0; 60];
            let (size, from) = gateway.recv_from(&mut packet).await?;
            assert_eq!(size, 60);
            assert_eq!(packet[..2], [2, 1]);
            assert_eq!(packet[8..24], local.to_ipv6_mapped().octets());
            assert_eq!(packet[24..36], nonce);
            assert_eq!(packet[36], UDP);
            assert_eq!(read_port(&packet[40..42]), 21118);
            packet[1] = 0x81;
            packet[8..24].fill(0);
            packet[24] = 0;
            packet[42..44].copy_from_slice(&30123u16.to_be_bytes());
            packet[44..60].copy_from_slice(&Ipv4Addr::new(8, 8, 4, 4).to_ipv6_mapped().octets());
            gateway.send_to(&packet, from).await?;
            packet[24] = nonce[0];
            gateway.send_to(&packet, from).await?;
            Ok::<_, std::io::Error>(())
        };
        let (mapping, result) =
            tokio::join!(pcp(&client, local, 21118, 21118, None, nonce), router);
        result?;
        assert_eq!(
            mapping,
            Some(("8.8.4.4:30123".parse().unwrap(), Duration::from_secs(120)))
        );
        Ok(())
    }

    #[tokio::test]
    async fn nat_pmp_discards_carrier_nat_and_validates_the_internal_port() -> std::io::Result<()> {
        for (ip, expected) in [
            ([100, 64, 0, 1], None),
            ([8, 8, 4, 4], Some("8.8.4.4:31234".parse().unwrap())),
        ] {
            let (client, gateway) = sockets().await?;
            let router = async {
                let mut request = [0; 12];
                let (size, from) = gateway.recv_from(&mut request).await?;
                assert_eq!(&request[..size], &[0, 0]);
                let mut reply = [0; 12];
                reply[1] = 0x80;
                reply[8..12].copy_from_slice(&ip);
                gateway.send_to(&reply, from).await?;
                if expected.is_some() {
                    let (size, from) = gateway.recv_from(&mut request).await?;
                    assert_eq!(size, 12);
                    assert_eq!(&request[..2], &[0, 1]);
                    assert_eq!(read_port(&request[4..6]), 21118);
                    let mut reply = [0; 16];
                    reply[1] = 0x81;
                    reply[10..12].copy_from_slice(&31234u16.to_be_bytes());
                    reply[12..16].copy_from_slice(&60u32.to_be_bytes());
                    gateway.send_to(&reply, from).await?;
                    reply[8..10].copy_from_slice(&request[4..6]);
                    gateway.send_to(&reply, from).await?;
                }
                Ok::<_, std::io::Error>(())
            };
            let (mapping, result) = tokio::join!(nat_pmp(&client, 21118, 21118), router);
            result?;
            assert_eq!(
                mapping,
                expected.map(|address| (address, Duration::from_secs(60)))
            );
        }
        Ok(())
    }
}
