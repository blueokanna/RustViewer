use courierust::courierust_crypto::base64;
use libp2p::{multiaddr::Protocol, Multiaddr};
use nextjson::{NsonDeserialize, NsonSerialize};
use std::net::SocketAddr;

pub mod direct;
pub mod dns;

const PREFIX: &str = "RV1:";
const FRAME_LIMIT: usize = 384;

#[derive(NsonSerialize, NsonDeserialize)]
#[njson(deny_unknown_fields)]
struct Invitation<'a> {
    #[njson(borrow)]
    id: &'a str,
}

fn valid_dns_host(host: &str) -> bool {
    let Some((_, tld)) = host.rsplit_once('.') else {
        return false;
    };
    host.len() <= 253
        && tld.len() >= 2
        && tld.as_bytes()[0].is_ascii_alphabetic()
        && tld.as_bytes()[tld.len() - 1].is_ascii_alphabetic()
        && host.split('.').all(|s| {
            !s.is_empty()
                && !s.starts_with('-')
                && !s.ends_with('-')
                && s.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'-')
        })
        && recurse_x::Name::from_ascii(host).is_ok()
}

pub fn is_dns_endpoint(input: &str) -> bool {
    let Some((host, port)) = input.rsplit_once(':') else {
        return false;
    };
    port.len() <= 5
        && port.bytes().all(|b| b.is_ascii_digit())
        && port.parse::<u16>().is_ok_and(|p| p != 0)
        && valid_dns_host(host)
}

fn valid_id(id: &str) -> bool {
    !id.is_empty()
        && id.len() <= 253
        && id
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || matches!(b, b'-' | b'_'))
}

/// A shareable device ID. Passwords and session tokens never enter the frame.
pub fn invitation(id: &str) -> Option<String> {
    if !valid_id(id) {
        return None;
    }
    let mut frame = [0; FRAME_LIMIT];
    let size = rustbinary::options()
        .with_limit(FRAME_LIMIT as u64)
        .serialize_into_slice(&mut frame, &Invitation { id })
        .ok()?;
    let mut result = String::with_capacity(PREFIX.len() + base64::encoded_len(size));
    result.push_str(PREFIX);
    base64::encode_into(&frame[..size], &mut result);
    Some(result)
}

/// Resolve only explicit import formats. The normal device ID path is handled by the caller.
pub fn import(input: &str) -> Option<String> {
    if let Some(invitation) = direct::Invitation::parse(input) {
        return Some(invitation.to_string());
    }
    if let Some(token) = input.strip_prefix(PREFIX) {
        if token.len() > base64::encoded_len(FRAME_LIMIT) {
            return None;
        }
        let bytes = base64::decode(token.as_bytes()).ok()?;
        let invite: Invitation = rustbinary::options()
            .with_limit(FRAME_LIMIT as u64)
            .with_collection_limit(4)
            .deserialize(&bytes)
            .ok()?;
        return valid_id(invite.id).then(|| invite.id.to_owned());
    }
    if input.len() > 320 {
        return None;
    }
    let addr: Multiaddr = input.parse().ok()?;
    let mut parts = addr.iter();
    let host = parts.next()?;
    let Protocol::Tcp(port) = parts.next()? else {
        return None;
    };
    if port == 0 || parts.next().is_some() {
        return None;
    }
    match host {
        Protocol::Ip4(ip) => Some(SocketAddr::new(ip.into(), port).to_string()),
        Protocol::Ip6(ip) => Some(SocketAddr::new(ip.into(), port).to_string()),
        Protocol::Dns(host) => {
            let host = host.strip_suffix('.').unwrap_or(&host);
            valid_dns_host(host).then(|| format!("{host}:{port}"))
        }
        _ => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn invitations_reject_trailing_data_and_options() {
        let invite = invitation("desk-0042").unwrap();
        assert_eq!(invite, "RV1:CwkCaWQJCWRlc2stMDA0Mv8=");
        assert_eq!(import(&invite).as_deref(), Some("desk-0042"));
        let mut frame = base64::decode(invite[PREFIX.len()..].as_bytes()).unwrap();
        let mut extra = frame[..frame.len() - 1].to_vec();
        extra.extend_from_slice(&[9, 1, b'x', 9, 1, b'y', 255]);
        assert!(import(&format!("{PREFIX}{}", base64::encode(&extra))).is_none());
        frame.push(0);
        assert!(import(&format!("{PREFIX}{}", base64::encode(&frame))).is_none());
        assert!(invitation("id@server?key=value").is_none());
        assert!(import(&format!("{PREFIX}{}", "A".repeat(516))).is_none());
    }

    #[test]
    fn dns_input_and_multiaddr_use_the_same_host_rules() {
        for host in ["desk.example", "a.b-c.example", "desk.xn--p1ai"] {
            let endpoint = import(&format!("/dns/{host}/tcp/443")).unwrap();
            assert!(is_dns_endpoint(&endpoint));
        }
        for addr in [
            "id",
            "test.example:0",
            "test.example:65536",
            "test.example:+22",
            ":22",
            "a..test:22",
            "bad-.test:22",
        ] {
            assert!(!is_dns_endpoint(addr));
        }
    }

    #[test]
    fn direct_addresses_preserve_ports_and_reject_other_transports() {
        for (addr, target) in [
            ("/ip4/127.0.0.1/tcp/21118", "127.0.0.1:21118"),
            ("/dns/desk.example.org/tcp/65535", "desk.example.org:65535"),
            ("/ip6/::1/tcp/42", "[::1]:42"),
        ] {
            assert_eq!(import(addr).as_deref(), Some(target));
        }
        for addr in [
            "/dns/-desk.example/tcp/42",
            "/dns/test.example/tcp/0",
            "/ip4/127.0.0.1/udp/10",
            "/ip4/127.0.0.1/tcp/10/ws",
        ] {
            assert!(import(addr).is_none());
        }
    }

    #[test]
    fn imported_endpoint_reaches_the_advertised_listener() -> std::io::Result<()> {
        use std::{
            io::{Read, Write},
            net::{TcpListener, TcpStream},
            time::Duration,
        };

        let listener = TcpListener::bind((std::net::Ipv4Addr::LOCALHOST, 0))?;
        let addr = listener.local_addr()?;
        let target = import(&format!("/ip4/{}/tcp/{}", addr.ip(), addr.port())).unwrap();
        let mut client =
            TcpStream::connect_timeout(&target.parse().unwrap(), Duration::from_secs(2))?;
        let (mut server, _) = listener.accept()?;
        server.set_read_timeout(Some(Duration::from_secs(2)))?;
        client.write_all(b"RV1")?;
        let mut received = [0; 3];
        server.read_exact(&mut received)?;
        assert_eq!(&received, b"RV1");
        Ok(())
    }
}
