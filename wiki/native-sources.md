# Native dependency sources · 原生依赖来源

`1.0.0+68-slim` locks 41 packages from the 21 `rustdesk-org` Git repositories below. The manifest column identifies the dependency declaration or workspace patch. The lockfile contains the full commit IDs and package dependency edges. [Cargo.lock](../Cargo.lock)

`libs/hbb_common` 是另一个本地修改过的上游仓库，检出基点为 `d9895ff9cb4c77137fb05ce3161bcf7210177aef`。它按路径参与编译，须在下表的 21 个 Git 来源之外计入。`libs/base` 等本地源码也保留上游署名。此表用于核对依赖来源；逐文件权属仍待核验。[子模块声明](../.gitmodules) · [base 清单](../libs/base/Cargo.toml) · [项目许可证](../LICENCE)

| Repository / 仓库 | Locked packages / 锁定包数 | Revision / 版本 | Manifest / 清单 |
| --- | ---: | --- | --- |
| arboard | 1 | [c7d5781f56](https://github.com/rustdesk-org/arboard/commit/c7d5781f56) | `Cargo.toml` |
| clipboard-master | 1 | [7762d74e38](https://github.com/rustdesk-org/clipboard-master/commit/7762d74e38) | `Cargo.toml` |
| cpal | 1 | [96d4da121b](https://github.com/rustdesk-org/cpal/commit/96d4da121b) | `Cargo.toml` |
| evdev | 1 | [cec616e377](https://github.com/rustdesk-org/evdev/commit/cec616e377) | `Cargo.toml` |
| hwcodec | 1 | [778df1f995](https://github.com/rustdesk-org/hwcodec/commit/778df1f995) | `libs/scrap/Cargo.toml` |
| impersonate-system | 1 | [2f429010a5](https://github.com/rustdesk-org/impersonate-system/commit/2f429010a5) | `Cargo.toml` |
| kcp-sys | 1 | [938eda3e5e](https://github.com/rustdesk-org/kcp-sys/commit/938eda3e5e) | `Cargo.toml` |
| keepawake-rs | 1 | [64d568586d](https://github.com/rustdesk-org/keepawake-rs/commit/64d568586d) | `Cargo.toml` |
| magnum-opus | 1 | [588c6e1f9e](https://github.com/rustdesk-org/magnum-opus/commit/588c6e1f9e) | `Cargo.toml` |
| nokhwa | 5 | [c2f74662b6](https://github.com/rustdesk-org/nokhwa/commit/c2f74662b6) | `libs/scrap/Cargo.toml` |
| parity-tokio-ipc | 1 | [d0ae39bffe](https://github.com/rustdesk-org/parity-tokio-ipc/commit/d0ae39bffe) | `Cargo.toml` |
| rdev | 1 | [a361d86a8b](https://github.com/rustdesk-org/rdev/commit/a361d86a8b) | `Cargo.toml` |
| sysinfo | 1 | [90b1705d90](https://github.com/rustdesk-org/sysinfo/commit/90b1705d90) | `libs/hbb_common/Cargo.toml` |
| tao | 2 | [288c219cb0](https://github.com/rustdesk-org/tao/commit/288c219cb0) | `Cargo.toml` |
| The-Fat-Controller | 1 | [78bb80a8e5](https://github.com/rustdesk-org/The-Fat-Controller/commit/78bb80a8e5) | `libs/enigo/Cargo.toml` |
| tokio-socks | 1 | [bdb9aa3de5](https://github.com/rustdesk-org/tokio-socks/commit/bdb9aa3de5) | `libs/hbb_common/Cargo.toml` |
| tokio-tungstenite | 1 | [c241b11b03](https://github.com/rustdesk-org/tokio-tungstenite/commit/c241b11b03) | `libs/hbb_common/Cargo.toml` |
| tungstenite-rs | 1 | [efce47e536](https://github.com/rustdesk-org/tungstenite-rs/commit/efce47e536) | `Cargo.toml` |
| wallpaper.rs | 1 | [ce4a0cd3f5](https://github.com/rustdesk-org/wallpaper.rs/commit/ce4a0cd3f5) | `Cargo.toml` |
| webrtc | 15 | [49c89bd8d3](https://github.com/rustdesk-org/webrtc/commit/49c89bd8d3) | `Cargo.toml` |
| wezterm | 2 | [80174f8009](https://github.com/rustdesk-org/wezterm/commit/80174f8009) | `Cargo.toml` |

Flutter's lockfile also records eight Git packages from `rustdesk-org`. These provide chat, desktop windows, layouts, cursors, texture rendering and deep links. Flutter 的八个 Git 来源另计，均可在 `flutter/lib` 找到导入位置。[Flutter lockfile](../flutter/pubspec.lock)

## Registry replacements · 独立上游发行版

| Crate | License declared by crate / 清单声明 | Source / 来源 |
| --- | --- | --- |
| machine-uid 0.6.0 | MIT | [Hanaasagi/machine-uid](https://crates.io/crates/machine-uid/0.6.0) |
| fuser 0.16.0 | MIT | [cberner/fuser](https://crates.io/crates/fuser/0.16.0) |
| pulsectl-rs 0.3.2 | GPL-3.0-or-later | [SeaDve/pulsectl-rs](https://crates.io/crates/pulsectl-rs/0.3.2) |
| webm 2.2.1 and webm-sys 2.2.1 | MPL-2.0 | [webm](https://crates.io/crates/webm/2.2.1) · [webm-sys](https://crates.io/crates/webm-sys/2.2.1) |

The bundled libwebm C++ code carries Google's BSD notice and a separate patent grant. The app includes both texts alongside the notices for the replacement crates. [Bundled notices](../flutter/assets/licenses/native-dependency-notices.txt)
