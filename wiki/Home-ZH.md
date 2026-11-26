# RustViewer 使用指南

[English](Home.md)

## 连接两台设备

在两端 RustViewer 的设置中打开「ID/中继服务器」，填写会合服务器地址和 `id_ed25519.pub` 中的公钥。若发行版内置了服务器配置，两端可以使用内置值。默认配置为空时，通过设备 ID 连接需要手动填写服务器。

在控制端输入对端 ID，或粘贴从受控端复制的 `RV1:` 邀请码，选择「连接」并完成认证。邀请码仅携带 ID。需要强制中继时，可在连接菜单中选择「通过中继连接」。自动模式下，直连失败后可回退到中继。

通过地址直连时，在受控端启用「直接 IP 访问」。在控制端输入可达的主机和端口，也可使用 `/ip4/192.0.2.10/tcp/21118` 这样的 TCP Multiaddr。请将示例地址和端口换成受控端的实际配置。

## 配置发行版

| 设置 | 设置位置 | 值 |
| --- | --- | --- |
| `RUSTVIEWER_RENDEZVOUS_SERVER` | 编译 Rust 核心时的环境变量 | 默认会合主机，可含端口 |
| `RUSTVIEWER_RENDEZVOUS_KEY` | Rust 构建环境 | 对应服务器的公钥 |
| `RUSTVIEWER_RELEASE_REPOSITORY` | Rust 构建环境 | 发现发行包使用的 GitHub `所有者/仓库名` |
| `RUSTVIEWER_DOCS_URL` | Rust 构建环境 | 文档首页的 HTTPS 地址 |
| `RUSTVIEWER_WAYLAND_KEYBOARD_HELP_URL` | Flutter 的 `--dart-define` | Wayland 键盘授权对话框所链接的 HTTPS 帮助页 |

服务器端口、构建说明、归档包和实测数据见[项目说明](../README-ZH.md)。

## 保留已有配置升级

升级时保留 TOML 配置和对端配置文件。RustViewer 可以读取已有选项、加密通讯录和可信设备记录。未完成的传输应把 `.download` 和 `.digest` 保留在目标文件旁边。接收端核对源文件大小和修改时间后，才会提示是否续传。

Windows x64 便携 EXE、MSI 和 Android ARM64 未签名 Release APK 均已归档到对应平台的 `1.0.0+68-slim` 目录。APK 供发行方签名。README 列有各个包的 SHA-256。[安装包与实测结果](../README-ZH.md#依赖精简构建-10068) · [Android Debug 和 Profile 测试包](../README-ZH.md#10068-配置与-ipc-构建)
