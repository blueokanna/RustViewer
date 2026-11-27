# RustViewer

<img src="res/rustviewer-mark.svg" width="88" height="88" alt="RustViewer brush mark">

[中文说明](README-ZH.md) · [RustViewer Wiki](wiki/Home.md)

RustViewer is a remote desktop client. Its Rust core handles discovery, sessions, capture, input and file transfer. The desktop workspace keeps local credentials beside the connection field and device library. Light and dark schemes share Material 3 shapes. Google Sans and HarmonyOS Sans SC ship with the UI in `flutter/assets/fonts`. Page movement and control feedback use Flutter's frame scheduler and respect system motion preferences.

The HTTP and JSON migration keeps **1.0.0+68**. The original **1.0.0+68** and **1.5.0+68** downloads and measurements remain available below.

## Calendar migration builds 1.0.0+68

| Package | SHA-256 |
| --- | --- |
| [Windows x64 r13 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r13/rustviewer-1.0.0-portable.exe) | `cfd0fc2419228a05673b9b0366b885597acf4f4ebdf37c4b5550e9025bca1762` |
| [Windows x64 r13 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r13/rustviewer-1.0.0-x64.msi) | `378e912b1aa6f2e40d8a2307d9a35905fb93452c7f5d2f4e341751f434afb38b` |
| [Windows x64 r12 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r12/rustviewer-1.0.0-portable.exe) | `267c351e56e2890cee55f299ffb2070a388289a149499be7cf7a61cda6f292e5` |
| [Windows x64 r12 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r12/rustviewer-1.0.0-x64.msi) | `0f6a024e1eb950f13995726151e5ab4e66efd8b699697050ecc343db73c59a17` |
| [Windows x64 r8 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r8/rustviewer-1.0.0-portable.exe) | `930a8dce4741bdc35cbda4014d5b89a8d9eef82b34c00d172b6db4269125eeb7` |
| [Windows x64 r8 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r8/rustviewer-1.0.0-x64.msi) | `5d9c3d964ad6e44a6d604d740c504388bb9cc960cc4ca4664e71953f86be56fe` |
| [Windows x64 r7 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r7/rustviewer-1.0.0-portable.exe) | `52d9af2d1c6cb2e9e05b28e538555f80b1abcce7a43e7e7a5768db6b5d678bf6` |
| [Windows x64 r7 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r7/rustviewer-1.0.0-x64.msi) | `658a149e07cf9386ff0190b5d5430787cfe119dce044ccace48ec5d18771fbcc` |
| [Windows x64 r6 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r6/rustviewer-1.0.0-portable.exe) | `c5936ed13bd6c9a70e2a1ab5997ce06a4ef94b2b5c836d147c67971cb462c7cd` |
| [Windows x64 r6 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r6/rustviewer-1.0.0-x64.msi) | `9030acf168d2258e5c71f2554f3361bd5f7f66916bf232029030ad0f314863ec` |
| [Windows x64 r5 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r5/rustviewer-1.0.0-portable.exe) | `a318a27e591936334aede2757539a5374aea6acddec2d65e9a9c204ff894d1d6` |
| [Windows x64 r5 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r5/rustviewer-1.0.0-x64.msi) | `d43f3e765dfa8d110d86576009e41f1ca763c5762014d364a375dcc58e9eb0d2` |
| [Android ARM64 r5 unsigned Release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-tzcraft-r5/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `e9a4ab5473ba50ce96b271a38c38a31d888abe6b5a2c97ae2c06d3519b9d4939` |
| [Windows x64 r4 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r4/rustviewer-1.0.0-portable.exe) | `6be525e163b7ed74ea0624e966c2a44535f4b7e23bba5dd8542095b5d193b48e` |
| [Windows x64 r4 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r4/rustviewer-1.0.0-x64.msi) | `42966786bae85100dc49810b7ad008693086918b9aabf69cd881e5d84b769589` |
| [Windows x64 r3 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r3/rustviewer-1.0.0-portable.exe) | `40c9aa9d8bf24023afc37435a83bedf2f7bf1124767210a5ef0a223dd775bf33` |
| [Windows x64 r3 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r3/rustviewer-1.0.0-x64.msi) | `622f58a17946153f974c98225c6a0b5b47758ec0e308e4fc8663ab41841736d7` |
| [Windows x64 r2 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r2/rustviewer-1.0.0-portable.exe) | `f360ae76661198d0010a51d3b455f1d1a2524b7252f25062b63df2dcc85e2fd6` |
| [Windows x64 r2 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r2/rustviewer-1.0.0-x64.msi) | `731d651cec146bd1317a320a39c9a960467fff84e02a3b6634fdd0518a2faac9` |
| [Android ARM64 r3 unsigned Release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-tzcraft-r3/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `4813954ebce7aa4badfaa48e6bcc8b238ac991d2812c19a2690e02b3f70dde63` |

The r2 through r5 Windows packages each matched their 97 Release staging files. On the same host, each extracted MSI client passed direct, forced relay, automatic fallback and incorrect-password rejection against a separate receiver. Relay pairing increased by 0, 1, 1 and 0, respectively. All four builds passed 106 Flutter tests and the HTTPS, proxy and timeout checks. The r4 and r5 packages matched all nine brush icon images and four bundled font hashes. The r5 package reuses the r4 Rust DLL and includes `app_links 7.2.2`. [Build provenance](wiki/native-sources.md)

The r6 portable executable and MSI each match all 96 Release staging files. The extracted MSI passed the same four local routing cases and authenticated on cold and warm URI launches and warm `--connect`, with one TCP connection per invocation. All nine brush icon images and four bundled fonts match their source assets. The Flutter suite passed 107 tests with its packaged Rust DLL, which also passed the HTTPS, proxy and timeout checks. [Build provenance](wiki/native-sources.md)

The Android r3 and r5 archives passed package metadata, font, launcher icon and 16 KiB ZIP and ELF alignment checks. A locally signed r3 copy displayed Connection, Chat, Share screen and Settings on the dedicated API 27 ARM64 emulator. The r5 copy authenticated on cold- and warm-start deep links and displayed the Windows peer's chat reply and the Android keyboard. A separate probe exercised the same Opus wrapper at 16 and 48 kHz, in mono and stereo, including packet-loss concealment. Full Android audio capture and playback remain pending. [Build provenance](wiki/native-sources.md)

| Windows workload | `1.0.0+68-slim` | `1.0.0+68-tzcraft-r3` |
| --- | ---: | ---: |
| 1,000 peers, frame build P95 / RSS growth through scrolling | 19.95–24.64 ms / 28.40–29.18 MiB | 22.17–22.88 ms / 25.75–29.41 MiB |
| Local 128 MiB transfer, time / peak working set | 577–597 ms / 5.21–5.95 MiB | 622–638 ms / 5.30 MiB |
| 64 loopback GETs, time / sampled maximum RSS | 268–446 ms / 246.51–247.01 MiB | 415–554 ms / 247.23–247.95 MiB |

Each workload ran twice per version. The grid and HTTP workloads loaded the archived native libraries. The grid used a shared Flutter Profile snapshot and engine. The local transfer probes called production `TransferJob` code and verified all 128 output hashes in every run. [Per-run measurements and binary hashes](wiki/windows-measurements.json)

Windows r7 keeps the r6 Flutter build and packages freshly built Rust and virtual display DLLs. Both packages match all 96 staged files by SHA-256. The extracted MSI passed the four local routing cases and all three link invocations. The r7 Rust DLL passed 107 Flutter tests and the HTTPS, proxy and timeout checks. [Build provenance](wiki/native-sources.md)

Windows r8 rebuilds the Flutter runner with the native monitor query and packages the new Rust configuration codec. Both packages match all 96 staging files by SHA-256. The extracted MSI passed all four local routing cases and all three deep-link invocations. A Release probe verified the main and child window queries on one active monitor. [Build provenance](wiki/native-sources.md)

| Windows workload | `1.0.0+68-slim` | `1.0.0+68-tzcraft-r8` |
| --- | --- | --- |
| 1,000-device list, frame build P95 and RSS after scrolling | 20.60–33.66 ms, 230.86–232.87 MiB | 17.90–34.60 ms, 233.59–236.38 MiB |
| 64 loopback GETs, total time and sampled peak RSS | 71.38–72.47 ms, 239.21–239.92 MiB | 66.67–67.36 ms, 240.09–240.34 MiB |
| 128 MiB download, total time and sampled peak client RSS | 10.49–11.00 s, 246.95–248.97 MiB | 11.14–11.26 s, 245.79–246.80 MiB |
| 128 MiB upload, total time and sampled peak client RSS | 13.74–15.57 s, 246.05–246.90 MiB | 10.96–13.05 s, 249.42–252.34 MiB |

Each r8 comparison used two runs per archived Release core. The device list used one Flutter Profile build, and the network and transfer probes loaded each core through Dart FFI. Linux cross-compilation and an emulator were active on the same host. [Per-run measurements and binary hashes](wiki/windows-measurements.json)

| Windows workload | `1.0.0+68-slim` | `1.0.0+68-tzcraft-r7` |
| --- | ---: | ---: |
| 1,000 peers, frame build P95 / RSS growth through scrolling | 21.60–31.76 ms / 24.33–36.57 MiB | 28.67–35.15 ms / 17.04–27.62 MiB |
| Local 128 MiB transfer, time / peak working set | 0.77–13.57 s / 5.26–5.88 MiB | 0.78–3.49 s / 5.30–6.75 MiB |
| 128 MiB download over a loopback session, time / sampled maximum client RSS | 10.76–10.84 s / 249.08–250.55 MiB | 10.61–10.75 s / 251.26–252.97 MiB |
| 128 MiB upload over a loopback session, time / sampled maximum client RSS | 15.84–15.95 s / 247.91–252.54 MiB | 15.42–17.08 s / 250.77–251.32 MiB |
| 64 loopback GETs, time / sampled maximum RSS | 125–386 ms / 246.57–248.89 MiB | 160–184 ms / 246.65–248.34 MiB |

The r7 grid comparison used a shared Flutter Profile build. The local transfers repeated the same production-code probes as r3. The first transfer on each probe was substantially slower than its second run. MSI packaging and the Android emulator were active during the measurement. [Per-run measurements and binary hashes](wiki/windows-measurements.json)

The loopback sessions loaded both archived DLLs through the same Dart FFI harness and used a common local peer for each transfer direction. Across four uploads and four downloads, every run matched all 128 files by path, size, SHA-256 and modification time to the second. [Per-run transfer results](wiki/windows-measurements.json)

### Original calendar migration archive

| Package | SHA-256 |
| --- | --- |
| [Windows x64 portable EXE](flutter/build/windows/x64/1.0.0+68-tzcraft/rustviewer-1.0.0-portable.exe) | `07ee490dd8653f00a92881f98a9b77a170d26a23642a4bd9f614a19d702a1a7f` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft/rustviewer-1.0.0-x64.msi) | `e7b92b13a83999f0becd9138db3d07f3d56029a673bd70749f789846b1f743f8` |
| [Android ARM64 unsigned Release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-tzcraft/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `d284099d52315b3a909ab25aef561aad9ccf6e15716a5acf03b9d9dfd78b6e6d` |

`tzcraft 0.1.2` provides calendar conversion and formatting for local timestamps, build stamps, logs and recording filenames. The Windows MSI established direct, forced relay and automatic fallback sessions and rejected an incorrect password. Both Windows distributions contain the measured native library. The Android package retains `com.blue.rustviewer`, version code 68 and version name 1.0.0. [Dependency sources](wiki/native-sources.md) · [Measurement runs](wiki/windows-measurements.json)

## Dependency cleanup build 1.0.0+68

| Package | SHA-256 |
| --- | --- |
| [Windows x64 portable EXE](flutter/build/windows/x64/1.0.0+68-slim/rustviewer-1.0.0-portable.exe) | `fb50dc8ee6c474b76f4636d74ff5e09ef29eb515c17efc3f0088134fd3a46534` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-slim/rustviewer-1.0.0-x64.msi) | `1005fb9c5f4792c7326c38427825940e68e1a095b925ea2b0f8adeb7337b3b7f` |
| [Android ARM64 unsigned Release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-slim/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `a2e86412c7e40be12fe77bbf224921d94f8fd3093b5b39c1d115557c3863edaa` |

The cross-platform Cargo lockfile went from 1,168 to 1,146 packages. RustDesk Git dependencies went from 48 packages in 27 repositories to 41 in 21. The Windows x64 default normal dependency tree went from 568 to 565 distinct packages including the root. The project still uses local RustDesk-derived code, including `libs/hbb_common`, and distributes it under the AGPLv3. The Flutter lockfile separately lists eight `rustdesk-org` Git packages. [Dependency sources](wiki/native-sources.md) · [Bundled license notices](flutter/assets/licenses/native-dependency-notices.txt) · [Project license](LICENCE)

Four dependencies now come from their independent upstream releases. `machine-uid 0.6.0` and `fuser 0.16.0` use MIT, `pulsectl-rs 0.3.2` uses GPL-3.0-or-later, and `webm 2.2.1` and `webm-sys 2.2.1` use MPL-2.0. The old and new machine ID implementations returned identical bytes on the Windows test host. FFmpeg decoded all three frames of each VP8, VP9 and AV1 recording with matching timestamps and pixel checksums. The Linux PulseAudio adapter passed a target type check. A native Linux run with PulseAudio and FUSE remains pending.

The client prefers a ready direct connection and starts the grace period when the first relay becomes available. LAN discovery uses Tokio UDP with one interface snapshot per scan and retains the IPv4 `ping`/`pong` protocol. The Windows Release DLL passed 104 Flutter tests. Both Windows packages contained the same 97 files as the verified Release staging directory. Against a separate receiver on the same machine, the MSI client added 0 relay pairings on automatic direct, 1 on forced relay and 1 on automatic fallback. An incorrect password was rejected. Independent-NAT traversal remains unmeasured.

The Android APK uses Flutter and Rust Release builds, version code 68 and the `com.blue.rustviewer` package ID. Its four ARM64 libraries satisfy 16 KiB ZIP and ELF alignment. A locally signed copy displayed the Flutter navigation on an API 27 ARM64 emulator. A separate test app linked the production `SessionWakeLock` implementation. Android's power service reported the partial wake lock after acquisition and its removal after release in the same live process. A battery or suspend-cycle test on a physical device remains pending.

| Windows workload | Previous native archive | Dependency cleanup build |
| --- | --- | --- |
| 1,000 peers, frame build / raster P95 | 17.73–25.05 / 3.58–4.42 ms | 17.80–21.34 / 3.76–4.03 ms |
| Grid RSS growth through scrolling | 27.55–27.83 MiB | 25.75–39.23 MiB |
| Local 128 MiB transfer, time / peak working set | 700–731 ms / 5.21–5.71 MiB | 622–648 ms / 5.35–6.26 MiB |
| 64 loopback GETs, time / sampled maximum RSS | 335–537 ms / 237.20–243.61 MiB | 229–404 ms / 243.16–244.77 MiB |

Each workload ran twice per version in old, new, new, old order. Both sides used the same Flutter benchmark snapshot and HTTP binding. The file-transfer probe verified all 128 destination files in every run. The Release DLL shrank by 1,024 bytes. With the bundled notices, the portable EXE grew by 20,992 bytes and the MSI by 20,654 bytes. [Per-run measurements and hashes](wiki/windows-measurements.json)

## HTTP and JSON migration

Native API calls use `courierust 1.1.3` for direct HTTP and `ureq 3.5.2` for HTTPS, proxies and streaming. HTTPS uses the operating system's certificate verifier. `nextjson 0.1.5` handles account, heartbeat, update and download JSON. Device invitations use `rustbinary 0.1.10`, DNS names are checked with `recurse-x 0.2.6`, and `libp2p 0.57.1` parses TCP Multiaddrs. The Windows x64 native archive's default normal dependency tree contained 568 distinct packages including `rustviewer` itself, compared with 570 in the file-transfer archive and 606 in the baseline.

File downloads stream through a 32 KiB buffer into a temporary file beside the destination. The client replaces the destination after the entire response arrives. Recording uploads use chunks of at most 1 MiB. The file-transfer IPC protocol retains its JSON headers and separate binary data frames. The regression suite reads historical file-transfer messages and a TOML configuration containing saved options.

Distributors can set `RUSTVIEWER_RELEASE_REPOSITORY` to their GitHub `owner/repository` before compiling the core. Builds without a repository skip upstream update discovery. Release tags can include a `v` prefix and build metadata, for example `v1.0.1+69`. The Windows x64 asset names for that tag are `rustviewer-1.0.1-portable.exe` and `rustviewer-1.0.1-x64.msi`.

The Windows migration build passed 47 targeted core tests, four address tests and ten portable-package tests. These cover historical login tokens and account fields, TOTP, redirects, download replacement, upload offsets, IPC and route selection. All 104 Flutter tests passed with `RUSTVIEWER_TEST_CORE` pointing to the Release DLL. Two requests to the same URL completed in reverse order through `HttpService` and each caller received its own status and UTF-8 body. Dart analysis of `lib` and `test` reported zero errors and 15 warnings. The Release DLL fetched a trusted HTTPS resource, rejected a local self-signed certificate, sent the configured CONNECT credentials, propagated the proxy rejection and ended a stalled request after 12,026 ms.

All 11 workspace packages use zero direct dependencies on `reqwest`, `serde`, `serde_json` or `serde_derive`, including build and development dependencies. `Cargo.lock` contains no `reqwest`. Upstream crates including `multiaddr` and WebRTC still require Serde. IPC retains the `t` and `c` fields. Shared configuration uses typed `nextjson` adapters and the TOML parser. Successful saves replace the file atomically. A matching legacy `.digest` and `.download` pair can resume a partial transfer.

### Windows x64 native archive 1.0.0+68

| Package | SHA-256 |
| --- | --- |
| [Portable EXE](flutter/build/windows/x64/1.0.0+68-native/rustviewer-1.0.0-portable.exe) | `42893f92ff41ea2e3ca76d2e43b62670a865ed5a32004a7f8208662bb384b821` |
| [MSI](flutter/build/windows/x64/1.0.0+68-native/rustviewer-1.0.0-x64.msi) | `842635572a2bdf0e66f4f0e3456e6c57a1aa07df66bb5051880183ff46af0c5b` |

This build updates the native log filename and virtual display driver messages. Both packages contain the same 96 files, and all 115 MSI component identifiers match the previous build. The MSI client authenticated over direct, forced relay and fallback relay connections to a separate receiver on the same host. The three runs added 0, 1 and 1 relay pairings. The receiver rejected the incorrect password. Release core `0751db17bec5509009e3e94f311dbfc9aae956373557a1f7da141036e52020bb` passed 104 Flutter tests, verified trusted HTTPS, rejected a self-signed certificate, handled CONNECT credentials and proxy rejection, and stopped a stalled request after 12,066 ms.

| Windows workload | Original 1.0.0+68 | Native archive |
| --- | --- | --- |
| 1,000 peers, frame build / raster P95 | 30.64–47.51 / 4.27–8.11 ms | 25.45–31.11 / 3.87–4.09 ms |
| Grid RSS growth from empty list through scrolling | 10.91–21.50 MiB | 29.28–29.80 MiB |
| Local 128 MiB transfer, time / peak working set | 555–565 ms / 5.15 MiB | 587–598 ms / 5.27 MiB |
| 64 loopback GETs, batch time / sampled maximum RSS | 6.901–6.929 s / 244.05–247.34 MiB | 0.230–0.418 s / 243.45–243.88 MiB |

Each workload ran twice per version, in old, new, new, old order. Builds and an emulator shared the host during the grid comparison. The grid used more memory in both new runs. The standalone production `TransferJob` probes verified every destination file. The HTTP baseline polled for completion every 100 ms. [Per-run measurements and binary hashes](wiki/windows-measurements.json)

### Android ARM64 release build 1.0.0+68

| Package | SHA-256 |
| --- | --- |
| [Unsigned release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-release/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `69f309ffff4a82838bba35033916286de00c65f55db41ba1f64e161f86a97571` |

The APK is ready for distributor signing. Its manifest specifies `com.blue.rustviewer`, version code `68`, minimum API 24 and ARM64. Both Flutter and Rust were built in release mode. The stripped Rust library has SHA-256 `5e233b81d3659fc28c4f42144368075db52aec2091ec5e483ee0202461279cb3`. All four native libraries meet 16 KiB ZIP and ELF load-segment alignment. All four fonts and 15 launcher images match the source assets.

A locally signed copy launched on an API 27 ARM64 emulator. In two runs, a probe with the identical Rust library read the expected loopback HTTP body. The first direct HTTPS request to Maven Central and the first self-signed request timed out in both runs. The second self-signed requests returned `UnknownIssuer` in 69 and 55 ms. CONNECT returned the expected Maven resource with HTTP 200 in 7,071 and 5,815 ms. After clearing the proxy in the second run, two direct requests also returned 200 and the expected body in 5,355 and 5,374 ms.

This Windows cross-build uses the default Flutter features. The optional `hwcodec` build selected Windows Direct3D code for the Android target and failed to compile. The Linux F-Droid build is pending. [F-Droid build commands](flutter/README.md#f-droid-android-builds)

### Windows branding archive 1.0.0+68

| Package | SHA-256 |
| --- | --- |
| [Portable EXE](flutter/build/windows/x64/1.0.0+68-brand/rustviewer-1.0.0-portable.exe) | `a7bdda90a350f51f94ba632e1e45dfb1a999e86f4cf3c15b0dd3ebe4150df578` |
| [MSI](flutter/build/windows/x64/1.0.0+68-brand/rustviewer-1.0.0-x64.msi) | `4616b2c71533dcc1ae31d2824ad101cebfcff30b0922d577e482cd6eefc2787b` |

Both packages contain the same 96 client files. The MSI client authenticated to a separate receiver on the same host over automatic direct, forced relay and fallback relay connections. These added 0, 1 and 1 relay pairings respectively. The receiver denied the incorrect password. Release core `ea538bb65b919ae824b50f3eddce8b8f4d27c335ea242a47c3027b933eee9aa7` passed 104 Flutter tests. It fetched a trusted HTTPS resource, rejected a self-signed certificate, sent configured CONNECT credentials, reported proxy rejection and ended a stalled request after 12,010 ms. The configuration and IPC archive below contains the Android test packages.

| Windows workload | Original 1.0.0+68 | Branding archive |
| --- | --- | --- |
| 1,000 peers, frame build / raster P95 | 17.71–22.17 / 3.15–3.40 ms | 22.55–24.06 / 3.29–4.00 ms |
| Grid RSS growth from empty list through scrolling | 25.41–25.82 MiB | 18.91–28.04 MiB |
| Local 128 MiB transfer, time / peak working set | 592–699 ms / 5.15 MiB | 684–775 ms / 5.27 MiB |
| 64 loopback GETs, batch time / sampled maximum RSS | 6.901–6.902 s / 245.91–246.79 MiB | 0.065–0.235 s / 243.87–245.03 MiB |

Each workload ran in old, new, new, old order. The new grid had higher frame build P95 in this round, with overlapping RSS growth. Local `TransferJob` timings also overlapped, and every run verified all 128 destination hashes. The GET timings include the old binding's 100 ms completion polling interval. [Per-run measurements and binary hashes](wiki/windows-measurements.json)

### Configuration and IPC build 1.0.0+68

| Package | SHA-256 |
| --- | --- |
| [Windows x64 portable EXE](flutter/build/windows/x64/1.0.0+68-config/rustviewer-1.0.0-portable.exe) | `af7c37c59279c0dffac6aeec9f125ff8fcf9c29b7fe0357d745189f02de27f5e` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-config/rustviewer-1.0.0-x64.msi) | `02d3cfaff4d9b46dee19133af1a7dce8dcb56332c18078f3afeb45a458f45443` |
| [Android ARM64 Debug APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-config/app-debug.apk) | `9a87b371d84414605009dad4dbd2534e32e585a611cef2c04294020a2ea77eed` |
| [Android ARM64 Profile APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-config/app-profile.apk) | `5b5fabebb917c0a5d24befaa22c3854e92027ae2421cfb1340ca67a297e185f4` |

Both APKs identify as `com.blue.rustviewer` version `1.0.0` (68), use the Android debug signing certificate and contain the four expected font assets. Their packaged ARM64 core matches the NDK-stripped Rust dev library, SHA-256 `97d956205186e099e159dab630cd7b82f65dd98195971bc017d1ffa207ae4e75`.

Each Windows package yielded 96 files matching the Release directory by SHA-256. The MSI client authenticated to a separate receiver on the same host over automatic direct, forced relay and automatic fallback connections. These runs added 0, 1 and 1 relay pairings respectively. The receiver denied the incorrect password. All 104 Flutter tests passed with the Release core `c31c432ce03db240adaa35edb6e00a3254bf6ceefc5ddb1470dedd23f565ad71`. That core fetched a trusted HTTPS resource, rejected a self-signed certificate, sent configured CONNECT credentials, reported proxy rejection and ended a stalled request after 12,018 ms.

Windows regression tests read legacy IPC and `SyncConfig` envelopes, encrypted address books and device groups, trusted-device hardware IDs and a hardware-codec inventory with a 64-bit signature. Failed serialization and a locked destination each preserved the original config. A transfer resumed a historical partial download, committed the expected bytes and removed the sidecar files. A host-side test of the Linux DRM cursor wire declaration preserved both the historical missing-field default and an explicit `false`.

| Windows workload | Original 1.0.0+68 | Configuration build |
| --- | --- | --- |
| 1,000 peers, frame build / raster P95 | 18.32–19.81 / 3.39–3.47 ms | 18.98–19.36 / 3.34–3.49 ms |
| Grid RSS growth from empty list through scrolling | 22.25–28.36 MiB | 15.14–33.06 MiB |
| Local 128 MiB transfer, time / peak working set | 1.517–5.875 s / 5.66–6.35 MiB | 1.242–3.550 s / 5.29–6.04 MiB |
| 64 loopback GETs, batch time / sampled maximum RSS | 6.943–7.066 s / 249.01–249.12 MiB | 0.115–0.138 s / 244.94–246.49 MiB |

Runs alternated old, new, new, old. The Profile grid used the same viewport and scroll sequence with online queries disabled. File tests exercised `TransferJob` locally and verified all 128 output hashes on every run. Both workloads had overlapping ranges. The GET comparison includes the old binding's 100 ms completion polling interval. [Per-run measurements and binary hashes](wiki/windows-measurements.json)

### File-transfer and WebRTC build 1.0.0+68

| Package | SHA-256 |
| --- | --- |
| [Windows x64 portable EXE](flutter/build/windows/x64/1.0.0+68-file-transfer/rustviewer-1.0.0-portable.exe) | `0fbe58e057c4313394900b8b91466a0d1f21b45b046562c20a7dc4d03c6c7d12` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-file-transfer/rustviewer-1.0.0-x64.msi) | `17374f5743cc2dcec4dce5eeb6e98a487acefd1d8dec4293c3e375fe87ce062b` |
| [Android ARM64 Debug APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-file-transfer/app-debug.apk) | `de6664507158a00dd0518c6d24d3da4ff791aa74795a2379d7b59a9edb822689` |
| [Android ARM64 Profile APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-file-transfer/app-profile.apk) | `8f464c344f886f4a7e455128e5e6f69e3f2537c2a7b1aeb925fde024e24cd49d` |

Both Windows packages matched all 96 Release files by SHA-256. The client extracted from the MSI loaded core `ef8c16a92b23f363f5e872bfe4ef77914e3e2174b2212b13bbf408177cf4c144`. With an independent receiver on the same PC, automatic direct, forced relay and automatic fallback all authenticated, with 0, 1 and 1 new relay pairings. An incorrect password produced no authorized session in ten seconds. All 104 Flutter tests passed with this DLL. Both debug-signed APKs matched the independently stripped ARM64 Rust dev core `e5273777691a3be384ae830caa7f273331b288b130d9f742ad46955c053f2432`.

On Windows, 32 WebRTC tests passed, including SDP and ICE compatibility. File-transfer tests covered legacy task defaults, the `type` and `dataSource` fields, cancellation and a `u64::MAX` file size. After the first HTTPS download failed to create its destination, retrying the same URL wrote the expected 27,018 bytes. In a separate loopback API test, an HTTP 503 triggered TCP fallback. A signed exchange delivered the request body and returned 201. A peer without the exchange received no body and the caller received the original 503.

Each comparison below used four Windows runs in baseline, migrated, migrated, baseline order. Each cell spans two runs. [Per-run measurements and build identifiers](wiki/windows-measurements.json)

| Workload | Baseline | Migrated |
| --- | --- | --- |
| 1,000-device Profile grid, build / raster P95 | 20.39–35.32 / 3.42–5.11 ms | 22.37–26.43 / 3.61–3.91 ms |
| Grid RSS increase from empty to end of scrolling | 18.77–30.16 MiB | 17.66–28.51 MiB |
| File-transfer core, 128 MiB, elapsed / peak working set | 720–724 ms / 5.28–6.18 MiB | 666–777 ms / 5.52–6.37 MiB |
| Native HTTP, 64 sequential 16 KiB GETs, batch time / request P95 | 6.880–6.888 s / 108.87–109.38 ms | 0.206–0.275 s / 15.76–15.94 ms |
| HTTP process maximum RSS sampled after each response | 244.25–244.76 MiB | 247.52–248.20 MiB |

The grid used the HTTP/JSON migration Profile build and mounted 15 cards at each end of the scroll in both versions. That Profile client also decoded encrypted 1920 × 1080 AV1 on all three routes, with individual readings of 7, 9 and 9 fps. The file benchmark linked the previous and migrated `base` libraries into the same driver and passed blocks between a local reader and writer. All 128 output hashes matched. File time and memory ranges overlapped. The HTTP benchmark used the archived and current Release DLLs and their matching Dart bindings against one loopback endpoint. The baseline queried for completion at 100 ms intervals. The shorter response time includes removal of that wait.

### HTTP and JSON migration build 1.0.0+68

| Package | SHA-256 |
| --- | --- |
| [Windows x64 portable EXE](flutter/build/windows/x64/1.0.0+68-rustviewer/rustviewer-1.0.0-portable.exe) | `247220d57dc70e8967ccde3b2aad64b351bf935e591ec73f65048b32057bb79d` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-rustviewer/rustviewer-1.0.0-x64.msi) | `bfef1a896e5c6b53831374fe8a3c25205bda9c62abc98f6404f4f7604e127239` |
| [Android ARM64 Debug APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-rustviewer/app-debug.apk) | `e2c5efcbe4df4d536c6ab5cb2dfa225adcd7e40e80087120eb132a2f341e1d0a` |
| [Android ARM64 Profile APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-rustviewer/app-profile.apk) | `63d57e2192fb2c8cdfaa14000517a72e68c0fabab9da6df9fc164bc3c9c995de` |

Both Windows packages contain 96 files matching the Release directory by SHA-256. The running client loaded `librustviewer.dll` with SHA-256 `399170f112bbe8556276cd0be5249a77115e10841a8527be42153f233d4f9a93`. On the same Windows host it authenticated against an independent receiver using automatic direct, forced relay and automatic relay fallback. The relay recorded 0, 1 and 1 new pairings respectively. An incorrect temporary password produced no authorized session during ten seconds of observation.

Both APKs use Android debug signing and contain the same stripped ARM64 Rust dev core with SHA-256 `c81f3c11f26d40ea53df9f544b22ec3e057c87c9072c8753e25d6b2ffed358e8`. Their package identity, version, SDK levels and all four fonts were verified after extraction.

## Connect to a device

1. Open RustViewer on the device you want to control. Copy its ID or use the share button next to the ID to copy an `RV1:` invitation. An invitation contains the device ID and grants no access by itself.
2. On the controlling device, paste the ID or invitation into the remote ID field and choose **Connect**. Complete the authentication required by the remote device. Both devices must use compatible rendezvous settings for ID-based connections.
3. To connect directly to a reachable host, enable **Direct IP access** on that host and use its configured TCP port. The native client accepts `/ip4/<address>/tcp/<port>`, `/ip6/<address>/tcp/<port>` and `/dns/<hostname>/tcp/<port>` in the same input field. `libp2p` parses the Multiaddr and the native TCP session carries the desktop traffic. Device-ID connections retain the existing rendezvous and relay paths.

For a private deployment, start `hbbs -k _ -r relay.example.org:21117` and `hbbr -k _` in the same key directory. Replace the example host with your relay hostname. Configure both clients with the rendezvous address and public key from `id_ed25519.pub` under **ID/Relay Server**. Standard native connections need TCP 21115–21117 and UDP 21116 on the server. The automatic route negotiates a direct connection where the network permits it and can fall back to the relay. **Connect via relay** in the connection menu requests a relay for a device ID. Rendezvous requests carrying a login token or switch code require the server to complete its signed key exchange.

## Build the Windows x64 Flutter client

Use Flutter **3.47.9**, Rust **1.95** or newer with the MSVC toolchain, Visual Studio with the Desktop development with C++ workload and Windows SDK, Git, LLVM with `libclang.dll`, and vcpkg. Open an x64 Visual Studio developer shell, then set `VCPKG_ROOT` to the bootstrapped vcpkg checkout and `LIBCLANG_PATH` to the directory containing `libclang.dll`. Make Ninja and NASM available on `PATH`. Run the commands from the source root in PowerShell. The manifest pins the native dependency baseline and uses the port overlays under `res/`.

```powershell
if (Test-Path .git) { git submodule update --init --recursive }
$env:CFLAGS_x86_64_pc_windows_msvc = '/std:c11 /experimental:c11atomics'
$env:CMAKE_GENERATOR = 'Ninja'
& "$env:VCPKG_ROOT\vcpkg.exe" install --triplet=x64-windows-static --host-triplet=x64-windows-static "--x-install-root=$env:VCPKG_ROOT\installed"
cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked
cargo install cargo-expand --version 1.0.127 --locked
Push-Location flutter
flutter pub get --enforce-lockfile
Pop-Location
python flutter/generate_bridge.py
Push-Location flutter
flutter build windows --release
Pop-Location
```

The bundled `libs/hbb_common` is based on revision `d9895ff9cb4c77137fb05ce3161bcf7210177aef` and includes RustViewer changes to the default product name and Android certificate verifier. Use the bundled sources when building this revision. The Windows Flutter build compiles the Rust core and virtual-display library. Launch `flutter/build/windows/x64/runner/Release/rustviewer.exe` from the bundle directory with its DLLs and `data` directory. The launcher loads `librustviewer.dll`.

To package the client as one executable, run `python build.py --portable` from the source root. The portable executable's filename includes the Cargo package version. For MSI packaging, run `python res/msi/preprocess.py` in a disposable source copy, then build `res/msi/msi.sln` with Visual Studio 2022 in `Release|x64`. The preprocessor writes WiX inputs and uses the Flutter build number as the fourth version component.

### Archived Windows x64 packages for the original 1.0.0+68

The portable executable reports `1.0.0+68` and the MSI reports `1.0.0.68`. Both are unsigned. Each expands to 96 files that individually match the Release directory by SHA-256. The running Release window loaded its bundled `librustviewer.dll`, SHA-256 `28951bbe423770a42bf89dae8688230861567c1fbe2f18258609fc520e865f41`. The runner and portable launcher each contain all nine images from the source ICO. The four bundled font hashes match the source manifest.

| Package | SHA-256 |
| --- | --- |
| [Portable EXE](flutter/build/windows/x64/1.0.0+68/rustviewer-1.0.0-portable.exe) | `e55ab5ed1dd92543050a8a9ba7d3054b229d440ed8499fcab29fb11c01033b25` |
| [MSI](flutter/build/windows/x64/1.0.0+68/rustviewer-1.0.0-x64.msi) | `425d50ab41f0a295d42b249b4a35c6cb146e85bb824209e2ed74e204b92812bc` |

### Archived Windows x64 packages for 1.5.0+68

Both archived packages are unsigned. Each expands to 96 files. Every uncompressed file matched its `1.5.0+68` Release counterpart by SHA-256.

| Package | SHA-256 |
| --- | --- |
| [Portable EXE](flutter/build/windows/x64/1.5.0+68/rustviewer-1.5.0-portable.exe) | `3b3b48bf2333786895deda92da5f149c30fd058e7c8e938e5edb51e396d826c8` |
| [MSI](flutter/build/windows/x64/rustviewer-1.5.0-x64.msi) | `ec6b1d25993c4988ff9ad3b4c772eebbfacf1700b8ebb459cd24d92f7183c98c` |

## Verify changes

```powershell
cargo test --locked -p rustviewer-address
Push-Location flutter
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
Pop-Location
```

### Archived source verification for the original 1.0.0+68

The Flutter suite passed 102 tests, including a pixel test of the moving indicator between unequal-width tabs in both left-to-right and right-to-left layouts. Dart analysis of `lib` and `test` reported zero errors and 16 warnings. The 26 targeted Rust tests passed on Windows. They covered four address imports and validation cases, three rendezvous handshake cases, 17 transport race cases, CLI link encoding and the RFC 6238 SHA-1 test vector with the configured clock tolerance.

A standalone Dart process loaded the x64 Release `librustviewer.dll` and read version `1.0.0`. It ran a synchronous Chinese translation, received a recent-devices event from Rust and passed a UUID through the generated API. Looking up an unused session returned a zero RGBA length and a null image pointer. On an API 27 ARM64 Android emulator, a Java process loaded `librustviewer.so` and received the expected English and Chinese translations through JNI.

### Archived Windows sessions for the original 1.0.0+68

A Windows Profile client connected by device ID to an independent receiver process on the same PC. The receiver used the `1.0.0` Rust core. Each run used a fresh receiver ID and temporary password with local `hbbs` and `hbbr` 1.1.16. All three sessions authenticated, reported encryption and decoded 1920 × 1080 AV1. The frame rates below are individual client readings.

| Requested route | Observed route | New relay pairings | Frame rate sample |
| --- | --- | --- | --- |
| Automatic | Direct | 0 | 2 fps |
| Forced relay | Relay | 1 | 6 fps |
| Automatic with direct listening disabled on the receiver | Relay | 1 | 4 fps |

The Release client extracted from the MSI authenticated on all three routes. Its first forced-relay request timed out. The retry authenticated and produced one new relay pairing. The receiver recorded no authorized session in the 10 seconds following a wrong temporary password.

A separate direct connection stayed authorized for 300 seconds with zero new relay pairings. Across 30 samples taken about 10 seconds apart, the Release client process used a 400.3–414.9 MiB working set and 509.1–525.1 MiB of private bytes.

### Archived Windows interface measurements for the original 1.0.0+68

On the same PC, each Profile run switched between Home and Settings 12 times. Both versions used the same Flutter 3.47.9 engine binary, Skia and timing script. The run order was `1.5`, `1.0`, `1.0`, `1.5`. The table gives the range across the two runs of each version. Both P95 frame times increased in `1.0.0+68`.

| Home and Settings | 1.5.0+68 | 1.0.0+68 |
| --- | --- | --- |
| Recorded frames per run | 258–264 | 236–237 |
| Build P95 | 3.99–4.48 ms | 4.71–5.02 ms |
| Raster P95 | 2.51–4.64 ms | 6.20–6.22 ms |

The Release main window was launched twice per version with `--no-server` in the same alternating order. Each run recorded three memory samples two seconds apart after the window became responsive.

| Release main window | 1.5.0+68 | 1.0.0+68 |
| --- | --- | --- |
| Time to responsive window | 2.45–3.50 s | 1.95–3.82 s |
| Idle working set | 175.7–180.3 MiB | 187.9–188.6 MiB |
| Idle private bytes | 320.2–338.4 MiB | 329.7–347.6 MiB |

For the device library, both Profile clients ran the same script with 1,000 synthetic recent devices, online queries disabled and a 408-pixel viewport height. Each run scrolled to the bottom and back in eight steps. The order was historical fixed-row, current wrapping, current fixed-row twice, current wrapping, historical fixed-row. The two current layouts shared one binary. The fixed-row layout initially mounted 15 cards and the wrapping layout mounted 11.

| Grid and version | Build P95 | Raster P95 | Working-set increase after scrolling from an empty list |
| --- | --- | --- | --- |
| Fixed-row, 1.5.0+68 | 18.9–37.6 ms | 2.9–49.6 ms | 24.5–27.1 MiB |
| Wrapping, 1.0.0+68 comparison | 36.7–342.4 ms | 3.7–4.8 ms | 67.3–70.5 MiB |
| Fixed-row, 1.0.0+68 release layout | 28.0–41.7 ms | 4.8–13.6 ms | 16.5–44.3 MiB |

Both current fixed-row runs used less additional memory than either wrapping run. Build times varied considerably, and every grid run exceeded a 16.67 ms build budget at P95. The idle and tab measurements also limit any claim of a whole-app performance gain.

### Archived Android ARM64 packages for the original 1.0.0+68

Both APKs identify as `com.blue.rustviewer`, version `1.0.0` (build `68`), with minimum API 24 and target API 36. Both use the Android debug signing certificate. Each contains the four fonts listed in the asset manifest and the same stripped ARM64 Rust dev core. The packaged core's SHA-256 is `ee0faedb9549d5153ab3f629d699ebe0f6973da76494961709f3af904ac6bd78`. All 15 launcher PNGs in each APK matched the corresponding source images pixel for pixel.

The installed Profile APK on the API 27 ARM64 emulator matched the archived package by SHA-256. After startup through the Flutter interface and confirmation in Android's screen capture dialog, Android reported `com.blue.rustviewer` as the active MediaProjection owner.

The `1.0.0+68` Windows Profile client authenticated twice using the emulator's one-time password through a local ADB TCP forward. Both sessions decoded 540 × 960 VP8 and reported `direct=true`, `secure=false`, with one reading of 1 fps each. On the second run, the Windows session window displayed both alternating arrangements of the Android test app's four colors. The first run confirmed decoding only. Physical-device frame rate and end-to-end latency remain unmeasured.

The test packages used NDK 28.2.13676358 and a Rust dev build. With `aarch64-linux-android` installed and the NDK linker, ARM64 vcpkg libraries, static OpenSSL and libsodium configured for that target, run `cargo build --locked --target aarch64-linux-android --lib -p rustviewer --features flutter` from the repository root. Use the NDK's `llvm-strip --strip-debug` on a copy of the resulting `target/aarch64-linux-android/debug/liblibrustviewer.so`.

To build the APK, place that copy in `flutter/android/app/src/main/jniLibs/arm64-v8a/` as `librustviewer.so`, alongside `libc++_shared.so` from the NDK's `sysroot/usr/lib/aarch64-linux-android/`. From `flutter/`, run `flutter pub get --enforce-lockfile` and `flutter build apk --debug --target-platform android-arm64`. For a Flutter Profile build, replace `--debug` with `--profile`.

| Package | SHA-256 |
| --- | --- |
| [Debug APK](flutter/build/app/outputs/flutter-apk/1.0.0+68/app-debug.apk) | `80616d38b2c64601a6187d3785f870ad944bc69aa3726a5331433c6023b0c0ac` |
| [Profile APK](flutter/build/app/outputs/flutter-apk/1.0.0+68/app-profile.apk) | `09dbfdad2fa9ec02792e119cef7175082c0d102516de901f6581afea893c2176` |

### Windows x64 verification for 1.5.0+68

The Flutter 3.47.9 Profile client connected by device ID to a separate Rust receiver. Both ran on one Windows machine with self-hosted `hbbs` and `hbbr` 1.1.16. Each run used a fresh receiver ID and temporary password. The receiver recorded authorization, the client reported a secure session, and the decoder delivered a 1920 × 1080 AV1 image in each case. The relay advertised the machine's LAN address.

| Connection request | Observed route | One video sample |
| --- | --- | --- |
| Automatic | Direct, with no relay pairing | 9 fps |
| Connect via relay | Relayed, with a matching `hbbr` pairing | 9 fps |
| Automatic, with direct TCP listening disabled on the receiver | Relayed, with a matching `hbbr` pairing | 8 fps |

The packaged Release client also authenticated over all three routes. The first forced-relay attempt timed out. The retry authenticated and produced one new relay pairing. A wrong temporary password produced no authorized session during the 10-second observation. A separate automatic connection stayed authorized for 300 seconds with no new relay pairing. Across 30 samples of the client process, its working set ranged from 367.7 to 396.0 MiB and private bytes from 430.3 to 503.1 MiB.

The suite passed 101 Flutter tests and 25 targeted Rust tests covering address import, the required rendezvous handshake, transport races and CLI link encoding. The four bundled font files match the source manifest. Character-map checks covered Latin UI text in Google Sans and Chinese UI text in all three HarmonyOS Sans SC weights. Cross-NAT traversal between independent networks and remote input-to-display latency still require field measurements.

| Measurement | Before redesign (Flutter 3.24.5) | Current (Flutter 3.47.9) |
| --- | --- | --- |
| Home ↔ Settings, 12 animated transitions | 241 frames | 264 frames |
| Build time, median / P95 | 0.37 / 1.25 ms | 0.69 / 2.07 ms |
| Raster time, median / P95 | 1.64 / 2.35 ms | 2.19 / 2.94 ms |
| Build / raster samples over 16.67 ms | 2 / 0 | 0 / 0 |
| Release `--no-server`, responsive main window | 1.02 s | 2.22 s |
| Idle working set, three samples two seconds apart | 144.9–145.4 MiB | 181.2–181.5 MiB |
| Idle private bytes, same samples | 195.9–199.7 MiB | 283.8–287.6 MiB |

Frame timings come from Flutter Profile on the same machine. Idle working set rose by about 36 MiB and both P95 frame times increased from the earlier SDK. In a separate comparison with the same Flutter 3.47.9 Profile client, raster P95 was 2.48–3.54 ms with Skia and 4.83–5.86 ms with Impeller across two runs per backend. The Windows main window uses Skia. Desktop page movement drives the tab underline, and the device library shares a selection animation between its tab indicator and content. The home layout and keyboard focus checks passed in light and dark mode.

For the device library, a Windows Profile probe populated 1,000 synthetic recent devices, disabled online queries and scrolled in eight steps from the top to the bottom and back. With two runs per layout, the fixed-row grid had a build P95 of 32.5–32.7 ms and used 25.4–28.2 MiB more resident memory after scrolling than when empty. The earlier wrapping grid measured 121.5–152.4 ms and 57.4–59.2 MiB respectively. Both layouts used the same cards and viewport. They arranged different numbers of cards per row, and both exceeded the 16.67 ms build budget during rapid scrolling.

In two additional CPU profiles of the fixed-row grid, 116 of 271 and 148 of 427 sampled frame stacks included Flutter's accessibility semantics update. Layout appeared in 101 and 198 stacks respectively. Exporting a CPU profile allocates memory, so the memory comparison above uses separate runs.

An isolated build compared the default grid cache with a zero offscreen cache in four alternating-order runs (default, zero, zero, default). Build P95 fell from 16.75–19.98 ms to 11.28–14.95 ms with zero caching, while the post-scroll memory increase rose from 18.9–20.2 MiB to 31.5–34.9 MiB. The distributed client uses the default cache.

### Earlier direct-IP measurement

With Flutter 3.24.5 the native client opened `/ip4/127.0.0.1/tcp/<port>` in a separate Rust receiver process, authenticated using a temporary password and decoded a 1920 × 1080 AV1 frame. An incorrect password produced no authorized session. Direct IP access uses the existing direct TCP protocol.

### Android ARM64 verification for 1.5.0+68

The four `rustviewer-address` tests passed on an ARM64 Android emulator, including a TCP connection to a local listener through an imported address. An API 27 Java process loaded the full `aarch64-linux-android` debug core and obtained the expected English and Chinese translations through JNI. The debug APK displayed the Flutter home screen. In the Profile APK, a tester enabled **Direct IP access**, opened **Share screen** and accepted Android's screen capture prompt. Android reported `com.blue.rustviewer` as the active MediaProjection owner.

A separate Windows Profile client connected through a local ADB TCP forward using the one-time password displayed on Android. Two sessions decoded 540 × 960 VP8 images and reported `direct=true` and `secure=false`. The client reported 0 fps in the first sample and 1 fps in the second. These individual samples establish decoding on the emulator. Sustained frame rate on a physical Android device remains unmeasured. The project uses minimum API 24, target API 36, NDK 28.2.13676358, Gradle 8.14, AGP 8.11.1 and Kotlin 2.2.20.

Both archived `1.5.0+68` APKs contain the same Rust debug core and use the Android debug signing certificate.

| Package | SHA-256 |
| --- | --- |
| [Debug APK](flutter/build/app/outputs/flutter-apk/1.5.0+68/app-debug.apk) | `130634ab303c64a1278decd56cbdaaf1a57bf752ba66fbe028844a2b46430293` |
| [Profile APK](flutter/build/app/outputs/flutter-apk/1.5.0+68/app-profile.apk) | `18af99c41c0bbf09cfbb82d76e5b7c7b26fbe1215425873bbe6534373d6a807c` |

## Source and licensing

| Path | Responsibility |
| --- | --- |
| `src/`, `libs/base/`, `libs/hbb_common/` | Session control, transport, configuration and protocol |
| `libs/peer-address/` | Bounded invitation frames and Multiaddr parsing |
| `flutter/lib/` | Desktop and mobile interface, shared theme and motion |
| `src/platform/`, `flutter/{windows,linux,macos,ios,android}/` | Platform integration, launchers, permissions and packaging |
| `res/rustviewer-mark.svg` | Source artwork for launcher and tray icons |

The application identifier is `com.blue.rustviewer`. The Rust build checks the release version in `Cargo.toml` against `flutter/pubspec.yaml`. The Flutter build number is tracked separately. Platform integrations include native source required by the current launchers and capture backends.

The address library uses `nextjson 0.1.5` to define the invitation fields, `rustbinary 0.1.10` to encode the bounded payload and `courierust 1.1.3` for Base64. `libp2p 0.57.1` parses explicit TCP Multiaddrs and `recurse-x 0.2.6` checks DNS names on import.

Desktop page movement and its underline share a `PageController`. Device-library content and its indicator share an `AuroraSelection` animation. Each strip paints one indicator between the measured tab bounds. Verification covers these two surfaces. App-wide animation scheduling and rendering, visual fidelity to the reference, whole-app load reduction and a complete Rust/Flutter migration remain open. Linux and Apple desktop sessions, physical Android performance, independent-NAT traversal and input-to-display latency require separate runtime measurements.

RustViewer incorporates work from the RustDesk project. See the [upstream source](https://github.com/rustdesk/rustdesk) and the [GNU Affero General Public License v3](LICENCE).
