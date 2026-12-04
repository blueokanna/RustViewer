# RustViewer Wiki

[中文](Home-ZH.md)

## Windows x64 downloads

RustViewer `v1.0.0+70` is available for Windows x64. Choose the MSI for installation or the portable EXE to run without installation. Both packages are unsigned. GitHub Actions ran Rust and Flutter tests and checked both payloads against the same Release bundle. `SHA256SUMS` and `package-verification.json` record the release hashes and build commit. This release supports single-route QUIC invitations. Automatic public route discovery, multiple routes and LAN TCP fallback require a newer build. [Download](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B70) · [Build and publish run](https://github.com/blueokanna/RustViewer/actions/runs/46885070993)

## Connect two devices

### Direct address

Enable **Direct access** on the receiving device and allow inbound UDP on the configured port, `21118` by default. Allow inbound TCP on the same port for LAN fallback. From **Share**, choose **Share local invitation** and select an address the controlling device can reach, such as the Wi-Fi or Ethernet address. Send the `RV2_…` invitation over a trusted channel. It pins the receiver’s Ed25519 identity. The receiver still enforces its password and local approval policy.

Current default native builds give QUIC a head start and can use TLS over TCP with the same invitation on private IPv4 and unique-local IPv6 routes. TCP fallback requires a reachable receiver on that network. On Windows, check the firewall profile and both allow and block rules for the exact `rustviewer.exe` path. An explicit block rule takes precedence over an allow rule.

For an Internet connection, choose **Share internet invitation**. RustViewer reads public addresses from active interfaces. With private IPv4, it asks the local gateway for a short UDP lease via PCP, NAT-PMP or UPnP IGD. It renews the lease while the listener runs, drops leases from an old gateway, and refreshes an unavailable lease when you share again. Android mapping depends on whether the OS exposes the default IPv4 gateway. After restarting the listener, share again to request a lease.

To use IPv6 exclusively, choose **Share IPv6-only invitation**. It contains global IPv6 addresses from the receiver and skips IPv4 gateway mapping. Check that the receiver itself can reach the Internet over IPv6, then verify that its router and local firewall allow inbound IPv6 UDP to the receiver. On a routed LAN, the router needs a delegated prefix for that LAN or a correctly configured IPv6 relay if the upstream and LAN share a prefix. Test from another network after configuring access.

If you already configured forwarding, choose **Share forwarded UDP address** and enter the external address and port. Forward UDP to the receiver’s configured listener port. Use the external port in the invitation when it differs from the listener port.

The controller tries the routes concurrently and requires the pinned identity on each one. Both devices need a current build for multiple addresses. Share again when the public address or mapped port changes.

Stopping the receiving service closes its listeners and active incoming sessions. Disabling UDP leaves LAN TCP available when Direct access is enabled. Default native builds skip rendezvous registration, online queries, and NAT probes. In-app updates and other unrelated features can still use network access.

Windows, macOS, Linux and Android support both session roles. Start screen sharing before copying an Android receiver’s invitation. iPhone and iPad support the controlling role and request Local Network access for LAN sessions. Use a native client for direct sessions.

[IPv6 session verification](native-sources.md#ipv6-only-direct-sessions--纯-ipv6-直连) · [Automatic invitation verification](native-sources.md#automatic-internet-invitations--自动生成公网直连码) · [LAN TCP verification](native-sources.md#pinned-lan-tcp-fallback--局域网身份绑定-tcp-回退)

### Troubleshoot NAT and IPv6

1. Confirm a LAN session with a current local invitation. Keep the listener running and check the receiver firewall and whether the router permits communication between devices on the LAN.
2. For IPv4, compare the router’s WAN address with the public address observed externally. A private or `100.64.0.0/10` WAN address indicates an upstream network. In double NAT, each router needs a UDP forwarding rule to the next hop. In carrier or campus NAT, check whether the operator offers inbound forwarding or public IPv4. A successful STUN Binding response describes UDP egress for that socket and destination. A gateway lease describes what the local router reports. Verify ingress from another network, such as a phone with Wi-Fi off.
3. For IPv6, confirm the receiver has a functioning default route. On Windows, `Get-NetRoute -AddressFamily IPv6 -DestinationPrefix '::/0'` shows its state, and `Test-NetConnection -ComputerName 2606:4700:4700::1111 -Port 443` checks basic IPv6 egress. In OpenWrt or iStoreOS, check WAN6 and its delegated prefix, LAN router advertisements, and IPv6 forwarding. With a delegated LAN prefix, check the WAN-to-LAN UDP allow rule for the receiver. If the campus exposes a single on-link `/64` shared by WAN6 and LAN, check the router’s RA and NDP relay configuration and whether the campus permits it.
4. Test the actual invitation from the independent network. Sign in, display the desktop, disconnect and reconnect. When troubleshooting, compare offered IPv4 and IPv6 routes separately. An Internet invitation requires a reachable UDP path. If all direct paths are blocked, access requires a routed private network or separately configured relay infrastructure.

On iStoreOS, `ifstatus wan6`, `ifstatus lan`, and `ip -6 route show` provide a read-only check from the router shell. Use the actual IPv6 upstream interface name if it differs from `wan6`. In `ifstatus`, look for an `ipv6-prefix` on the upstream and an `ipv6-prefix-assignment` on the LAN. If the ISP delegates a prefix, check that LAN receives a subnet from it and advertises a default route to Windows. For a shared on-link `/64`, inspect the upstream and LAN RA and NDP relay settings under the router’s DHCP/IPv6 service. After IPv6 egress succeeds from Windows, check the IPv6 WAN-to-LAN UDP rule and repeat the cellular session test.

[Campus and cellular test results](native-sources.md#campus-nat-check--校园网-nat-排查)

### Legacy builds

The Rust core’s optional `legacy-network` Cargo feature enables legacy TCP, device IDs, LAN discovery and self-hosted rendezvous and relay. Add `legacy-network` to the native build’s Cargo feature list. For the Windows Flutter runner, set `RUSTVIEWER_CARGO_FEATURES=flutter,legacy-network` in the build environment. Configure servers and their public keys under **ID/Relay Server**. The separately hosted Web client requires a compatible signaling deployment and `--dart-define=RUSTVIEWER_LEGACY_WEB_NETWORK=true`.

## Network options

In the desktop service’s `RustViewer2.toml` configuration, the following keys belong under `[options]`. Use the service account’s configuration if the application is installed as a service. Stop the application and service before editing the file, then restart. On an installed desktop, an administrator can also set an option using `rustviewer --option <key> <value>`.

| Option | Value |
| --- | --- |
| `direct-server` | Set to `Y` to enable incoming direct sessions. |
| `direct-access-port` | Port for QUIC and LAN TCP in default builds, `21118` by default. |
| `disable-udp` | Set to `Y` to disable UDP, including incoming and outgoing QUIC. |

Legacy builds also accept the following options.

| Option | Value |
| --- | --- |
| `direct-dns-server` | A self-hosted DNS server that accepts DNS over TCP. Use an IP address and port such as `192.0.2.53:53` or `[2001:db8::53]:53`. RustViewer uses it to query A and AAAA for direct TCP hostnames. Leave it empty to use system resolution. When a proxy is configured, the existing proxy route handles the target. |
| `ice-servers` | Comma-separated STUN or TURN URLs supplied by the operator, for example `stun:stun.example.org:3478`. The empty setting supplies zero STUN and TURN servers. |

## Configure a distribution

| Setting | Where to set it | Value |
| --- | --- | --- |
| `RUSTVIEWER_RENDEZVOUS_SERVER` | Environment when compiling the Rust core | Default rendezvous host, optionally with a port |
| `RUSTVIEWER_RENDEZVOUS_KEY` | Rust build environment | Public key for that server |
| `RUSTVIEWER_PUBLIC_SERVICE_DOMAIN` | Rust build environment | Public service domain for API routing decisions |
| `RUSTVIEWER_RELEASE_REPOSITORY` | Rust build environment | GitHub `owner/repository` for release discovery |
| `RUSTVIEWER_DOCS_URL` | Rust build environment | HTTPS URL for the documentation home |
| `RUSTVIEWER_WAYLAND_KEYBOARD_HELP_URL` | Flutter `--dart-define` | HTTPS page linked by the Wayland keyboard consent dialog |

The project README lists build instructions and verification commands. [Project README](../README.md)

## Upgrade with an existing configuration

Keep your TOML configuration and peer files when upgrading. Recent sessions and favorites remain accessible. Connection suggestions in default builds show saved `RV2_…` addresses. To reconnect to a device saved under a numeric ID or `RV1:` invitation, have the receiver share an `RV2_…` invitation. Leave the `.download` and `.digest` files together beside an unfinished transfer. The receiver checks the source size and modification time before offering to resume.

The Windows x64 QUIC build and older Windows, Android and Linux verification records are organized by Cargo lockfile. [Build verification](native-sources.md#build-verification--构建验证)
