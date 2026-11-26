# RustViewer Wiki

[中文](Home-ZH.md)

## Connect two devices

Open **ID/Relay Server** in RustViewer settings on both devices. Enter the address of your rendezvous server and the public key from its `id_ed25519.pub` file. If the distributor supplied server settings at build time, both clients can use those defaults. A build with empty defaults requires a server address for ID-based connections.

On the controlling device, enter the remote ID or paste the `RV1:` invitation copied from the other device. Choose **Connect** and complete authentication. The invitation carries the ID. Use the connection menu to request a relay for a session. In automatic mode the client can fall back to the relay when a direct path fails.

For direct access by address, enable **Direct IP access** on the receiving device. Enter its reachable host and port, or a TCP Multiaddr such as `/ip4/192.0.2.10/tcp/21118`. Replace the example address and port with the receiver's settings.

## Configure a distribution

| Setting | Where to set it | Value |
| --- | --- | --- |
| `RUSTVIEWER_RENDEZVOUS_SERVER` | Environment when compiling the Rust core | Default rendezvous host, optionally with a port |
| `RUSTVIEWER_RENDEZVOUS_KEY` | Rust build environment | Public key for that server |
| `RUSTVIEWER_RELEASE_REPOSITORY` | Rust build environment | GitHub `owner/repository` for release discovery |
| `RUSTVIEWER_DOCS_URL` | Rust build environment | HTTPS URL for the documentation home |
| `RUSTVIEWER_WAYLAND_KEYBOARD_HELP_URL` | Flutter `--dart-define` | HTTPS page linked by the Wayland keyboard consent dialog |

The [project README](../README.md) lists server ports, build instructions, archived packages and measurements.

## Upgrade with an existing configuration

Keep your TOML configuration and peer files when upgrading. RustViewer reads saved options, encrypted address books and trusted-device records. Leave the `.download` and `.digest` files together beside an unfinished transfer. The receiver checks the source size and modification time before offering to resume.

The Windows x64 portable EXE and MSI and the unsigned Android ARM64 Release APK are in the `1.0.0+68-slim` archives. The APK requires distributor signing. Each package has a SHA-256 listed in the README. [Packages and test results](../README.md#dependency-cleanup-build-10068) · [Android Debug and Profile packages](../README.md#configuration-and-ipc-build-10068)
