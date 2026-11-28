# RustViewer

<img src="res/rustviewer-mark.svg" width="88" height="88" alt="RustViewer brush mark">

[简体中文](README-ZH.md) · [Wiki](wiki/Home.md) · [Releases](https://github.com/blueokanna/RustViewer/releases)

RustViewer is a remote desktop application with a Rust session core and a Flutter interface. It supports ID-based connections through a rendezvous server, automatic relay fallback and direct TCP access over reachable networks. Session tools include keyboard and mouse control, clipboard sharing, file transfer and chat. Terminal, camera, capture and input capabilities depend on the platform and peer permissions.

## Connect two devices

1. For an ID-based connection, open **ID/Relay Server** on both devices and configure your rendezvous server and its public key. Enter the remote device ID or import its `RV1:` invitation, then authenticate. Use **Connect via relay** if you need to request a relay explicitly.
2. For direct TCP access, enable **Direct IP access** on the receiving device. Enter its reachable host and port or a TCP Multiaddr such as `/ip4/192.0.2.10/tcp/21118`, replacing the example with the receiver’s address and port.

A source build has empty rendezvous defaults unless the distributor defines `RUSTVIEWER_RENDEZVOUS_SERVER` and `RUSTVIEWER_RENDEZVOUS_KEY` when compiling the core. A distributor can also set `RUSTVIEWER_PUBLIC_SERVICE_DOMAIN` to identify its public service domain for API routing decisions. [Server configuration](wiki/Home.md)

## Interface

Light and dark themes use Material 3 color roles and Expressive control shapes. Material Symbols Rounded glyphs interpolate fill, weight and color with selection across mobile navigation, desktop main tabs and device filters. Session toolbar controls animate their shape and icon state. The RustViewer brush mark identifies the launcher, including Android adaptive and themed icons. [Icon definitions](flutter/lib/common/viewer_symbols.dart) · [Android launcher resources](flutter/android/app/src/main/res)

Aurora schedules active springs on one Flutter ticker per isolate and preserves their position and velocity when the destination changes. Navigation uses shared progress for the moving indicator and selected icon states. The indicator stretches between the measured tab bounds. Mobile pages retain their state in separate repaint boundaries, and Flutter’s render flow composites their translation, scale and opacity. Dialog and menu transitions update opacity and transforms at the render-object level. Aurora respects reduced motion and mirrors directional transitions for right-to-left layouts. [Motion implementation](flutter/lib/common/viewer_motion.dart) · [Theme](flutter/lib/common/viewer_theme.dart)

The archived Windows Profile benchmark scrolled a 1,000-device grid eight times at a viewport width of 408 logical pixels. Build-frame P95 was 23.94–28.60 ms for Expressive and 23.62–27.81 ms for the slim baseline. Resident memory after loading the grid was 226–229 MB and 215–222 MB, respectively. [Raw measurements and build hashes](wiki/windows-measurements.json)

## Build archives

The local `1.0.0+68` Release archives include unsigned Windows x64 MSI and portable packages and unsigned APKs for Android ARM64, ARMv7 and x86_64. The wiki records SHA-256 checksums, platform validation and earlier builds, including `1.5.0+68`. [Current builds](wiki/native-sources.md#build-verification--构建验证) · [Historical archives](wiki/native-sources.md#archived-packages--归档安装包)

## Native dependencies

RustViewer uses `tzcraft 0.1.2` for calendar time, `Instant` for elapsed time and Tokio for asynchronous deadlines. [Clock implementation](libs/hbb_common/src/clock.rs)

Courierust handles direct HTTP API requests and HTTP CONNECT framing in the session proxy. `ureq` handles HTTPS with platform certificate verification, proxied API requests, and bounded streaming transfers for recordings. The Cargo lockfile contains 1,003 packages, down from 1,044, and has no `reqwest`, `hyper`, `hyper-util` or `h2`. Address import uses the `multiaddr` types re-exported by `libp2p 0.57.1` with its default features disabled. The shared WebSocket stack uses a single Tungstenite implementation with live receive limits. [HTTP client](src/hbbs_http/http_client.rs) · [Session proxy](libs/hbb_common/src/proxy.rs) · [Address parser](libs/peer-address/src/lib.rs) · [WebSocket transport](libs/hbb_common/src/websocket.rs)

In a Windows loopback HTTP comparison through the production FFI, each MSI core ran twice with 64 requests for a 16 KiB response per run. Request latency P95 was 18.12–22.81 ms for the current core and 16.03–23.32 ms for the archived slim core. [Raw measurements and build hashes](wiki/windows-measurements.json)

The workspace uses local source snapshots for platform and protocol integrations, including the ICE and SCTP extensions used by WebRTC sessions. The Cargo lockfile retains independent Git revisions for `cidre` and `x11`. Optional `hwcodec` and `vram` builds use a local codec snapshot whose redistribution terms remain unverified. [Dependency provenance](wiki/native-sources.md#current-source-layout) · [Cargo lockfile](Cargo.lock)

## Build for Windows x64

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

At Cargo lock `021ca8df…d986`, the Windows x64 Rust suites passed 506 tests, with six ignored. The Flutter suite passed 115 tests. A separate FFI test verified concurrent HTTP responses. Flutter analysis reported zero errors, 19 warnings and 273 informational findings. The runner extracted from the Windows Release MSI passed local TCP, forced relay, automatic relay fallback and incorrect-password rejection. It displayed VP8 video on all three authenticated routes.

The unsigned Android ARM64, ARMv7 and x86_64 Release APKs passed package alignment and native import checks. On API 24, the test-signed ARMv7 copy installed, initialized its native core and completed the Connection → Settings → Connection navigation check. The native core extracted from the current Windows MSI decoded both VP8 screen-sharing markers over direct TCP. [Build verification](wiki/native-sources.md#build-verification--构建验证)

The Linux x86_64 Release core passed a locked, offline cross-build with `linux-pkg-config,flutter` and Ubuntu 24.04 system libraries. The Ubuntu guest verified `--version` through the native entry point. The same core registered the Ayatana tray on Xvfb and Weston with the expected menu and icon pixels. A separate probe read the Xvfb pointer position through the updated `libxdo` loader. [Linux verification](wiki/native-sources.md#build-verification--构建验证)

## License

RustViewer is licensed under the GNU Affero General Public License, version 3. It incorporates RustDesk-derived code and preserves upstream copyright and third-party notices. [Project license](LICENCE) · [Dependency notices](flutter/assets/licenses/native-dependency-notices.txt)
