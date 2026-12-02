# RustViewer Wiki

[中文](Home-ZH.md)

## Windows x64 downloads

RustViewer `v1.0.0+69` is available for Windows x64. Choose the MSI for installation or the portable EXE to run without installation. Both packages are unsigned. GitHub Actions ran Rust and Flutter tests and checked both payloads against the same Release bundle. `SHA256SUMS` and `package-verification.json` record the release hashes and build commit. [Download](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B69) · [Build and publish run](https://github.com/blueokanna/RustViewer/actions/runs/46283810242)

## Connect two devices

### Direct address

Enable **Direct QUIC access** on the receiving device and allow inbound UDP on the configured port, `21118` by default. From **Share**, choose **Share local QUIC address** and select an address reachable from the controlling device. Send the `RV2_…` invitation over a trusted channel. It pins the receiver’s Ed25519 identity. The receiver still enforces its password and local approval policy.

For an Internet connection, choose **Share public QUIC address** and enter its reachable public IPv4 or IPv6 address and UDP port. If a router forwards UDP to the receiver, enter the router’s public IP and external port. A connection requires a reachable UDP endpoint. When carrier-grade NAT blocks IPv4, use a reachable IPv6 address if both peers have IPv6 connectivity.

Stopping the receiving service closes its QUIC listener and active incoming sessions. Disabling UDP makes QUIC unavailable. Default native builds skip rendezvous registration, online queries, and NAT probes. In-app updates and other unrelated features can still use network access.

Windows, macOS, Linux and Android support both session roles. Start screen sharing before copying an Android receiver’s QUIC address. iPhone and iPad support the controlling role and request Local Network access for LAN sessions. Use a native client for raw UDP QUIC sessions.

### Legacy builds

The Rust core’s optional `legacy-network` Cargo feature enables legacy TCP, device IDs, LAN discovery and self-hosted rendezvous and relay. Add `legacy-network` to the native build’s Cargo feature list. For the Windows Flutter runner, set `RUSTVIEWER_CARGO_FEATURES=flutter,legacy-network` in the build environment. Configure servers and their public keys under **ID/Relay Server**. The separately hosted Web client requires a compatible signaling deployment and `--dart-define=RUSTVIEWER_LEGACY_WEB_NETWORK=true`.

## Network options

In the desktop service’s `RustViewer2.toml` configuration, the following keys belong under `[options]`. Use the service account’s configuration if the application is installed as a service. Stop the application and service before editing the file, then restart. On an installed desktop, an administrator can also set an option using `rustviewer --option <key> <value>`.

| Option | Value |
| --- | --- |
| `direct-server` | Set to `Y` to enable incoming QUIC sessions. |
| `direct-access-port` | UDP port for incoming QUIC, `21118` by default. |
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
