use recurse_x::{
    forward::Forwarder,
    upstream::{Endpoint, Proto},
    Name, RData, Resolver, ResolverConfig, RrType,
};
use std::{io, net::SocketAddr};

/// Resolve a TCP session target through the operator's DNS server.
pub async fn lookup(target: &str, upstream: SocketAddr) -> io::Result<Vec<SocketAddr>> {
    let (host, port) = target
        .rsplit_once(':')
        .filter(|_| super::is_dns_endpoint(target))
        .ok_or_else(|| io::Error::new(io::ErrorKind::InvalidInput, "invalid DNS session target"))?;
    let port: u16 = port.parse().map_err(io::Error::other)?;
    let name = Name::from_ascii(host).map_err(io::Error::other)?;
    let mut config = ResolverConfig::default();
    config.engine.timeout_ms = 1200;
    config.engine.query_budget_ms = 2500;
    config.engine.forwarders = vec![Forwarder::plain(Endpoint::new(
        upstream.ip(),
        upstream.port(),
        Proto::Tcp,
    ))];
    let resolver = Resolver::new(config);
    let query = |kind, name: Name| {
        let resolver = resolver.clone();
        tokio::task::spawn_blocking(move || resolver.resolve(&name, kind))
    };
    let (v6, v4) = tokio::join!(query(RrType::AAAA, name.clone()), query(RrType::A, name));
    let mut addresses = Vec::new();
    for (result, kind) in [(v6, RrType::AAAA), (v4, RrType::A)] {
        let Ok(Ok(answer)) = result else { continue };
        if !answer.rcode.is_noerror() {
            continue;
        }
        addresses.extend(answer.answers.into_iter().filter_map(|record| {
            let ip = match (kind, record.rdata) {
                (RrType::A, RData::A(ip)) => ip.into(),
                (RrType::AAAA, RData::Aaaa(ip)) => ip.into(),
                _ => return None,
            };
            Some(SocketAddr::new(ip, port))
        }));
    }
    if addresses.is_empty() {
        return Err(io::Error::new(
            io::ErrorKind::NotFound,
            "no DNS address for direct session",
        ));
    }
    Ok(addresses)
}

#[cfg(test)]
mod tests {
    use super::*;
    use recurse_x::{Message, Record};
    use std::{
        net::{Ipv4Addr, Ipv6Addr},
        time::Duration,
    };
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };

    #[tokio::test]
    async fn lookup_uses_the_configured_dns_server_and_preserves_the_session_port() -> io::Result<()>
    {
        let dns = TcpListener::bind((Ipv4Addr::LOCALHOST, 0)).await?;
        let server = dns.local_addr()?;
        let serve = async {
            for _ in 0..2 {
                let (mut stream, _) = dns.accept().await?;
                let mut bytes = vec![0; stream.read_u16().await? as usize];
                stream.read_exact(&mut bytes).await?;
                let query = Message::parse(&bytes).map_err(io::Error::other)?;
                let question = &query.questions[0];
                let rdata = match question.qtype {
                    RrType::A => RData::A(Ipv4Addr::LOCALHOST),
                    RrType::AAAA => RData::Aaaa(Ipv6Addr::LOCALHOST),
                    other => panic!("unexpected DNS request {other}"),
                };
                let mut response = Message::new(query.id);
                response.flags = query.flags;
                response.flags.qr = true;
                response.flags.ra = true;
                response.answers.push(Record {
                    name: question.qname.clone(),
                    rr_type: question.qtype,
                    class: question.qclass,
                    ttl: 60,
                    rdata,
                });
                response.questions = query.questions;
                let bytes = response.to_bytes().map_err(io::Error::other)?;
                stream.write_u16(bytes.len().try_into().unwrap()).await?;
                stream.write_all(&bytes).await?;
            }
            Ok(())
        };
        let (_, addresses) = tokio::time::timeout(Duration::from_secs(4), async {
            tokio::try_join!(serve, lookup("desk.test:21118", server))
        })
        .await??;
        assert_eq!(
            addresses,
            [
                "[::1]:21118".parse().unwrap(),
                "127.0.0.1:21118".parse().unwrap()
            ]
        );
        Ok(())
    }
}
