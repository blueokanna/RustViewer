# RustViewer Wiki

[中文](Home-ZH.md)

## Windows x64 downloads

RustViewer `v1.0.0+69` is available for Windows x64. Choose the MSI for installation or the portable EXE to run without installation. Both packages are unsigned. GitHub Actions ran Rust and Flutter tests and checked both payloads against the same Release bundle. `SHA256SUMS` and `package-verification.json` record the release hashes and build commit. [Download](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B69) · [Build and publish run](https://github.com/blueokanna/RustViewer/actions/runs/46283810242)

## Connect two devices

### Direct address

Select **Enable direct IP access** on the receiving device and allow UDP traffic on its direct-access port. From the share menu, select **Direct IP access · QUIC** and choose an address reachable from the controlling device. Paste the address into the controlling device’s connection field and authenticate. The address carries the receiver’s Ed25519 peer identity. Exchange it over a trusted channel.

For an Internet connection, select **Share public QUIC address** on the receiving device. Enter its reachable public IP and UDP port. If a router forwards UDP to the receiver, enter the router’s public IP and the external port. Share the copied `RV2_…` code with the controlling device. libp2p QUIC connects to that endpoint without a rendezvous server or relay. When a NAT or firewall prevents inbound UDP and no reachable address is available, a self-hosted rendezvous or relay can provide another route.

The port defaults to `21118` and is shared by the UDP/QUIC and TCP listeners. Stopping the receiving service disables both listeners. Disabling UDP also disables QUIC. Explicit QUIC addresses require direct reachability and a connection without a configured proxy or forced relay. For TCP, enter the receiver’s reachable host and port or a Multiaddr such as `/ip4/192.0.2.10/tcp/21118`.

Windows, macOS, Linux and Android support both session roles. Start screen sharing before copying an Android receiver’s QUIC address. iPhone and iPad support the controlling role and request Local Network access for LAN sessions.

### Device ID and self-hosted relay

Open **ID/Relay Server** on both devices and enter the address of your rendezvous server and its public key from `id_ed25519.pub`. A distributor can supply these defaults at build time. Enter the remote ID or paste its `RV1:` invitation, choose **Connect**, and authenticate. The client can fall back to the configured relay when a direct path fails. **Connect via relay** requests that route explicitly. RustViewer provides no hosted relay.

When the rendezvous server can find a device by its ID, someone who knows that ID can request a session. The receiving device applies its approval and password policy before granting access. On Windows the app uses the running service’s ID when available and otherwise reads the local profile. The Home and About pages display the same grouped ID, and copying it omits the spaces. [Verification](native-sources.md#desktop-navigation-and-device-id--桌面导航与设备-id)

## Network options

In the desktop service’s `RustViewer2.toml` configuration, the following keys belong under `[options]`. Use the service account’s configuration if the application is installed as a service. Stop the application and service before editing the file, then restart. On an installed desktop, an administrator can also set an option using `rustviewer --option <key> <value>`.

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

Keep your TOML configuration and peer files when upgrading. The desktop app preserves existing device IDs and reads saved options and trusted-device records. The current source exposes recent sessions, favorites and LAN discovery without the inherited account sign-in. Leave the `.download` and `.digest` files together beside an unfinished transfer. The receiver checks the source size and modification time before offering to resume.

The Windows x64 QUIC build and older Windows, Android and Linux verification records are organized by Cargo lockfile. [Build verification](native-sources.md#build-verification--构建验证)
