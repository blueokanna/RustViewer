# RustViewer

<img src="res/rustviewer-mark.svg" width="88" height="88" alt="RustViewer brush mark">

[简体中文](README-ZH.md) · [Wiki](https://github.com/blueokanna/RustViewer/wiki) · [Releases](https://github.com/blueokanna/RustViewer/releases) · [Windows Actions](https://github.com/blueokanna/RustViewer/actions/workflows/windows.yml)

RustViewer is a remote desktop application with a Rust session core and a Flutter interface. It supports peer-to-peer QUIC and TCP on reachable networks, plus device-ID connections through a self-hosted rendezvous server with automatic relay fallback. Session tools include keyboard and mouse control, clipboard sharing, file transfer and chat. Terminal, camera, capture and input capabilities depend on the platform and peer permissions.

## Connect two devices

1. For direct QUIC on a LAN, select **Enable direct IP access** on the receiving device and allow UDP on the configured port. Open its share menu and select **Direct IP access · QUIC**. Paste the shared address into the connection field on the controlling device and authenticate. The address pins the receiver’s cryptographic identity and is stored as `RV2_…`.
2. For direct QUIC over the Internet, enable the same setting on the receiver. Use a reachable public IPv4 or IPv6 address. If the receiver is behind an IPv4 router, forward an external UDP port to its direct-access port. On the receiver, choose **Share public QUIC address** and enter the public IP and external UDP port. Send the resulting `RV2_…` code to the controlling device. libp2p QUIC connects without a rendezvous server or relay.
3. For direct TCP access, enable the same setting and enter the receiver’s reachable host and port or its TCP Multiaddr, for example `/ip4/192.0.2.10/tcp/21118`.
4. For an ID-based connection, open **ID/Relay Server** on both devices and configure your rendezvous server and its public key. Enter the remote device ID or import its `RV1:` invitation, then authenticate. **Connect via relay** explicitly requests your configured relay.

The receiving device applies its password and local approval settings to every connection path. Spaces in the displayed ID are for readability. The copy button copies the ID without spaces.

Windows, macOS, Linux and Android can act as either peer for `RV2_` sessions. On an Android receiver, turn on **Direct IP access** in **Settings → Share screen**, then start screen sharing before copying the QUIC address. On iPhone and iPad, paste the invitation on the **Connection** page and allow **Local Network** access for LAN sessions. iOS supports the controlling role.

Internet `RV2_` connections require a UDP-reachable receiver. If carrier-grade NAT blocks incoming IPv4, use a reachable IPv6 address and allow the UDP port through the receiver’s firewall.

RustViewer provides no hosted relay. Source builds default to empty rendezvous and ICE settings. Distributors can define `RUSTVIEWER_RENDEZVOUS_SERVER`, `RUSTVIEWER_RENDEZVOUS_KEY` and `RUSTVIEWER_PUBLIC_SERVICE_DOMAIN` when compiling the core. Operators can also configure a TCP DNS resolver for direct TCP hostnames and supply their own STUN or TURN endpoints. [Network configuration](wiki/Home.md)

An Android 17 ARM64 phone authenticated directly to Linux over Wi-Fi and rendered its moving desktop over QUIC. [Device test and screenshot](wiki/native-sources.md#public-quic-invitations--公网-quic-直连码)

## Interface

Light and dark themes use Material 3 color roles and Expressive control shapes. The share, context and session toolbar menus use inset state layers with rounded outer rows. Material Symbols Rounded glyphs interpolate fill, weight and color with selection across mobile navigation, desktop main tabs and device filters. Session toolbar controls animate their shape and icon state. The RustViewer brush mark identifies the launcher, including Android adaptive and themed icons. [Material 3 Expressive](https://m3.material.io/blog/building-with-m3-expressive) · [Icon definitions](flutter/lib/common/viewer_symbols.dart) · [Android launcher resources](flutter/android/app/src/main/res)

The desktop title bar provides Home and Settings navigation. Settings uses a Material navigation drawer. The About page credits blueokanna for RustViewer and identifies the portions derived from RustDesk. Device management includes recent sessions, favorites and LAN discovery. The receiving device manages passwords and shows the incoming request, permissions and approval actions in a Material window.

![Windows Home in the light theme with a test device ID and the connection field](res/screenshots/windows-home-en.png)

![Windows Settings and About in the light theme with the author credit and license](res/screenshots/windows-about-en.png)

These screenshots come from a local Windows x64 Release build running with an isolated test profile and no ID server configured. [Desktop verification](wiki/native-sources.md#desktop-navigation-and-device-id--桌面导航与设备-id)

![Linux Home in the light theme on an Ubuntu Xvfb display](res/screenshots/linux-home-en.png)

The Linux screenshot shows the x64 Release app running on Ubuntu 24.04 under WSL 1 with Xvfb. [QUIC verification](wiki/native-sources.md#public-quic-invitations--公网-quic-直连码)

Aurora schedules active springs on one Flutter ticker per isolate and preserves their position and velocity when the destination changes. Navigation uses shared progress for the moving indicator and selected icon states. The indicator stretches between the measured tab bounds. Mobile pages retain their state in separate repaint boundaries, and Flutter’s render flow composites their translation, scale and opacity. Dialog and menu transitions update opacity and transforms at the render-object level. Aurora respects reduced motion and mirrors directional transitions for right-to-left layouts. [Motion implementation](flutter/lib/common/viewer_motion.dart) · [Theme](flutter/lib/common/viewer_theme.dart)

The archived Windows Profile benchmark scrolled a 1,000-device grid eight times at a viewport width of 408 logical pixels. Build-frame P95 was 23.94–28.60 ms for Expressive and 23.62–27.81 ms for the slim baseline. Resident memory after loading the grid was 226–229 MB and 215–222 MB, respectively. [Raw measurements and build hashes](wiki/windows-measurements.json)

## Build archives

The Windows x64 QUIC validation artifact includes an unsigned MSI, a portable executable, `SHA256SUMS` and a 38-file verification report. The Linux x64 Release bundle was tested under Xvfb. Android validation builds provide unsigned APKs for ARM64, ARMv7 and x86_64. [Windows packages](https://github.com/blueokanna/RustViewer/actions/runs/46674882833/artifacts/15504989816) · [Linux bundle](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15500427184) · [Android APKs](https://github.com/blueokanna/RustViewer/actions/runs/46666726315#artifacts) · [Build verification](wiki/native-sources.md#public-quic-invitations--公网-quic-直连码)

The macOS 12+ validation apps use ad-hoc signing. Both architectures passed the native QUIC address and authenticated session tests on macOS runners. Both apps loaded the bundled Rust core and reported `1.0.0` with `--version` in CI. [Apple Silicon app](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15510320236) · [Intel app](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15512392345)

The iOS 15 ARM64 artifact contains the unsigned controller app. Installing a build on an iPhone or iPad requires Apple signing and provisioning. [iOS app artifact](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15506315618) · [iOS build instructions](flutter/README.md)

The hosted native matrix at `4ea8f22` passed all seven Linux, Android and Apple jobs. [Complete native build](https://github.com/blueokanna/RustViewer/actions/runs/46673016476)

GitHub Release `v1.0.0+69` includes an unsigned Windows x64 MSI, a portable executable, `SHA256SUMS` and the verification report. The published packages use software codecs and were built from `8a17ea6` before public QUIC invitations were added. [Release assets](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B69) · [Hosted build](https://github.com/blueokanna/RustViewer/actions/runs/46283810242)

The Windows x64 toolbar build is archived locally as `1.0.0+68-direct-quic-toolbar-edges-360c1478`. The archive includes the unsigned MSI, portable executable, source snapshot and verification logs. Earlier Windows and Android ARM64, ARMv7 and x86_64 packages have separate records. [Windows toolbar build](wiki/native-sources.md#shared-menus-and-remote-display-toolbar--共享菜单与远程显示工具栏) · [Historical archives](wiki/native-sources.md#archived-packages--归档安装包)

## Native dependencies

RustViewer uses `tzcraft 0.1.2` for calendar time, `Instant` for elapsed time and Tokio for asynchronous deadlines. [Clock implementation](libs/hbb_common/src/clock.rs)

`libp2p 0.57.1` runs identity-pinned QUIC v1 sessions, and `recurse-x 0.2.6` resolves direct TCP hostnames when a self-hosted DNS server is configured. Courierust handles direct HTTP API requests and HTTP CONNECT framing in the session proxy. `ureq` handles HTTPS with platform certificate verification, proxied API requests, and bounded recording uploads. The Cargo lockfile excludes `reqwest`, `hyper`, `hyper-util` and `h2`. The shared WebSocket stack uses Tungstenite with live receive limits. [QUIC transport](libs/peer-address/src/direct.rs) · [DNS resolution](libs/peer-address/src/dns.rs) · [HTTP client](src/hbbs_http/http_client.rs) · [Session proxy](libs/hbb_common/src/proxy.rs) · [WebSocket transport](libs/hbb_common/src/websocket.rs)

In an archived Windows loopback HTTP comparison through the production FFI, each MSI core ran twice with 64 requests for a 16 KiB response per run. Request latency P95 was 18.12–22.81 ms for the `021ca8df…d986` build and 16.03–23.32 ms for the slim build. [Raw measurements and build hashes](wiki/windows-measurements.json)

The workspace uses local source snapshots for platform and protocol integrations, including the ICE and SCTP extensions used by WebRTC sessions. The Cargo lockfile retains independent Git revisions for `cidre` and `x11`. Optional `hwcodec` and `vram` builds use a local codec snapshot whose redistribution terms remain unverified. [Dependency provenance](wiki/native-sources.md#current-source-layout) · [Cargo lockfile](Cargo.lock)

## Build for Windows x64

GitHub Actions builds the Windows x64 Release bundle, runs the Rust and Flutter tests, and verifies the MSI and portable payloads. To publish a build from `main`, run **Windows x64** with **Publish the verified main build to GitHub Releases** enabled. The workflow takes its tag from `flutter/pubspec.yaml`, such as `v1.0.0+68`, and uploads unsigned packages, a verification report and `SHA256SUMS`. [Workflow](.github/workflows/windows.yml)

Use Flutter 3.47.9, Rust with the MSVC toolchain (the workspace declares Rust 1.95), Visual Studio with the C++ desktop workload and Windows SDK, Python 3, Git, Ninja and LLVM. Set `VCPKG_ROOT` to a bootstrapped vcpkg checkout and `LIBCLANG_PATH` to the directory containing `libclang.dll`. In an x64 Visual Studio developer PowerShell, run the following from the project root to build with software codecs.

```powershell
$env:CFLAGS_x86_64_pc_windows_msvc = '/std:c11 /experimental:c11atomics'
$env:VCPKG_INSTALLED_ROOT = "$env:VCPKG_ROOT\installed"
& "$env:VCPKG_ROOT\vcpkg.exe" install --classic aom libjpeg-turbo libvpx libyuv opus `
  --triplet=x64-windows-static --host-triplet=x64-windows-static `
  "--overlay-ports=$PWD\res\vcpkg" "--overlay-triplets=$PWD\res\vcpkg-triplets"
cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked
cargo install cargo-expand --version 1.0.127 --locked
Push-Location flutter
flutter pub get --enforce-lockfile
Pop-Location
python flutter/generate_bridge.py
Push-Location flutter
flutter build windows --debug --no-pub
Pop-Location
```

Launch `flutter/build/windows/x64/runner/Debug/rustviewer.exe` with the DLLs and `data` directory alongside it. Use `--release` to build the `runner/Release` bundle. The Windows Flutter build compiles the Rust core and virtual display library. Android uses separate native build and packaging steps. [Android build instructions](flutter/README.md#f-droid-android-builds)

The native platforms workflow defines a Linux x64 bundle, separate Intel and Apple silicon apps for macOS 12 and later, an unsigned ARM64 app for iOS 15 and later, and unsigned Android APKs for ARM64, ARMv7 and x86_64. Installing the iOS build on a device requires Apple signing and a provisioning profile. [Build workflow](.github/workflows/native-platforms.yml) · [Flutter build instructions](flutter/README.md)

## Verification

Run the locked Rust library tests from the repository root. Generate the bridge and resolve Flutter packages before running analysis and tests from `flutter/`.

```text
cargo test --locked -p rustviewer -p hbb_common -p rustviewer-address --lib -- --test-threads=1
cargo test --locked -p rustviewer-portable-packer
cargo test --locked -p base -p clipboard --lib -- --test-threads=1
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test
flutter test --no-pub
flutter test --no-pub test/native_http_concurrency_test.dart
```

Run the Rust library tests serially because configuration tests share files. Set `RUSTVIEWER_TEST_CORE` to the absolute path of the built native library to enable the native-backed Flutter tests. The motion suite checks indicator geometry in both text directions, icon interpolation, page repaint isolation, interrupted menu and dialog transitions, reduced motion and ticker cleanup.

At Cargo lock `360c1478…756b`, a Windows x64 test rejected an incorrect host identity and password and decoded a 1920 × 1080 VP8 frame over authenticated QUIC to the host’s LAN address on one machine. A local TCP DNS fixture answered A and AAAA queries before the client reached the TCP login challenge. A separate loopback test carried WebRTC data through an authenticated local TURN fixture with relay-only ICE. The Windows x64 Rust suites passed 511 tests with five ignored. The subsequent shared-menu and toolbar builds each passed 119 Flutter tests with their extracted MSI core. [Build verification](wiki/native-sources.md#build-verification--构建验证)

At Cargo lock `021ca8df…d986`, the Windows x64 Rust suites passed 506 tests, with six ignored. The Flutter suite passed 115 tests. A separate FFI test verified concurrent HTTP responses. Flutter analysis reported zero errors, 19 warnings and 273 informational findings. The runner extracted from the Windows Release MSI passed local TCP, forced relay, automatic relay fallback and incorrect-password rejection. It displayed VP8 video on all three authenticated routes.

The archived unsigned Android ARM64, ARMv7 and x86_64 Release APKs passed package alignment and native import checks. On API 24, the test-signed ARMv7 copy installed, initialized its native core and completed the Connection → Settings → Connection navigation check. The Windows MSI core from the same lock decoded both VP8 screen-sharing markers over direct TCP. [Build verification](wiki/native-sources.md#build-verification--构建验证)

The Linux x86_64 Release core passed a locked, offline cross-build with `linux-pkg-config,flutter` and Ubuntu 24.04 system libraries. The Ubuntu guest verified `--version` through the native entry point. The same core registered the Ayatana tray on Xvfb and Weston with the expected menu and icon pixels. A separate probe read the Xvfb pointer position through the updated `libxdo` loader. [Linux verification](wiki/native-sources.md#build-verification--构建验证)

## License

RustViewer is licensed under the GNU Affero General Public License, version 3. It incorporates RustDesk-derived code and preserves upstream copyright and third-party notices. [Project license](LICENCE) · [Dependency notices](flutter/assets/licenses/native-dependency-notices.txt)
