# RustViewer

<img src="res/rustviewer-mark.svg" width="88" height="88" alt="RustViewer brush mark">

[简体中文](README-ZH.md) · [Wiki](wiki/Home.md) · [Releases](https://github.com/blueokanna/RustViewer/releases)

RustViewer is a remote desktop application with a Rust session core and a Flutter interface. It supports ID-based connections through a rendezvous server, automatic relay fallback and direct TCP access over reachable networks. Session tools include keyboard and mouse control, clipboard sharing, file transfer and chat. Terminal, camera, capture and input capabilities depend on the platform and peer permissions.

## Connect two devices

1. For an ID-based connection, open **ID/Relay Server** on both devices and configure your rendezvous server and its public key. Enter the remote device ID or import its `RV1:` invitation, then authenticate. Use **Connect via relay** if you need to request a relay explicitly.
2. For direct TCP access, enable **Direct IP access** on the receiving device. Enter its reachable host and port or a TCP Multiaddr such as `/ip4/192.0.2.10/tcp/21118`, replacing the example with the receiver’s address and port.

A source build has empty rendezvous defaults unless the distributor defines `RUSTVIEWER_RENDEZVOUS_SERVER` and `RUSTVIEWER_RENDEZVOUS_KEY` when compiling the core. A distributor can also set `RUSTVIEWER_PUBLIC_SERVICE_DOMAIN` to identify its public service domain for API routing decisions. [Server configuration](wiki/Home.md)

## Interface

The light and dark themes use Material 3 color roles and Expressive control shapes. Material Symbols Rounded glyphs interpolate fill and weight with selection in mobile navigation and the desktop session toolbar. Launchers use the RustViewer brush mark, with adaptive and themed icon support on Android.

Aurora schedules active springs on one Flutter ticker per isolate. Desktop page movement and tab indicators share progress. Mobile navigation retains visited pages, isolating their repaint work while incoming and outgoing pages translate and fade. Dialogs can reverse during entrance and release focus and input on dismissal. Aurora responds to the system’s reduced-motion setting and mirrors directional transitions for right-to-left layouts. These effects run in Flutter’s rendering pipeline. [Motion implementation](flutter/lib/common/viewer_motion.dart) · [Theme](flutter/lib/common/viewer_theme.dart)

## Build archives

The local Material 3 Expressive `1.0.0+68` protocol archive contains the Windows x64 MSI and portable executable and unsigned APKs for Android ARM64, ARMv7 and x86_64. The archive records SHA-256 checksums, platform validation, and links to earlier builds, including `1.5.0+68`. [Archived packages](wiki/native-sources.md#archived-packages--归档安装包) · [Original Windows measurements](wiki/windows-measurements.json)

## Native dependencies

Courierust handles direct HTTP API requests and HTTP CONNECT framing in the session proxy. `ureq` handles HTTPS and proxied API requests with platform certificate verification, as well as streaming recording uploads and downloads. The locked default runtime dependency trees for Windows x64, Linux x64, both desktop macOS architectures, iOS ARM64 and the three Android ABIs contain no `reqwest`, `hyper`, `hyper-util` or `h2`. The address parser uses `libp2p`’s Multiaddr types.

The workspace includes pinned source snapshots for dependencies with platform or protocol patches. The Cargo lockfile retains independent Git revisions for `cidre` and `x11`. Optional `hwcodec` and `vram` builds use a local codec snapshot whose redistribution terms remain unverified. [Dependency provenance](wiki/native-sources.md#current-source-layout) · [Cargo lockfile](Cargo.lock)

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

Run the locked Rust library tests from the repository root and the Flutter tests from `flutter/` after generating the bridge and resolving Flutter packages.

```text
cargo test --locked -p rustviewer -p hbb_common -p rustviewer-address --lib -- --test-threads=1
cargo test --locked -p rustviewer-portable-packer
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test
flutter test --no-pub
```

Run the Rust library tests serially because configuration tests share files. Set `RUSTVIEWER_TEST_CORE` to an absolute path to the current native library to include the native-backed Flutter tests. The motion suite covers unequal tab widths in both directions, reversal during mobile navigation and dialog entrance, tagged dialog replacement, reduced motion and ticker cleanup. [Current build results](wiki/native-sources.md#current-build-verification--本轮构建验证) · [Validation history and archived packages](wiki/native-sources.md)

## License

RustViewer is licensed under the GNU Affero General Public License, version 3. It incorporates RustDesk-derived code and preserves upstream copyright and third-party notices. [Project license](LICENCE) · [Dependency notices](flutter/assets/licenses/native-dependency-notices.txt)
