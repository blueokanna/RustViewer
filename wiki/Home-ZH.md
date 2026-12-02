# RustViewer 使用指南

[English](Home.md)

## Windows x64 下载

RustViewer `v1.0.0+69` 已发布 Windows x64 版。安装请选择 MSI，免安装运行请选择便携 EXE。两种包均未签名。GitHub Actions 运行了 Rust 与 Flutter 测试，并以同一套 Release 编译产物逐文件核验两个包。`SHA256SUMS` 和 `package-verification.json` 记录发行文件的校验值与构建提交。[下载](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B69) · [构建与发布记录](https://github.com/blueokanna/RustViewer/actions/runs/46283810242)

## 连接两台设备

### 地址直连

在受控端启用「QUIC 直连」，并放行入站 UDP 端口，默认为 `21118`。从「分享」菜单选择「分享局域网 QUIC 地址」，选择控制端可达的地址。通过可信渠道发送 `RV2_…` 直连码。直连码绑定受控端的 Ed25519 身份，受控端仍按密码和本机批准策略授予访问权限。

通过互联网连接时，选择「分享公网 QUIC 地址」，填写可达的公网 IPv4 或 IPv6 地址及 UDP 端口。如果通过路由器转发 UDP，请填写路由器公网 IP 和外部端口。会话要求受控端入站 UDP 可达。如果运营商级 NAT 阻断 IPv4，且双方具备 IPv6 连通性，可使用可达的 IPv6 地址。

停止受控服务会关闭 QUIC 监听和入站会话。禁用 UDP 会使 QUIC 不可用。默认原生构建跳过会合注册、在线状态查询和 NAT 探测。应用更新等独立功能仍可访问网络。

Windows、macOS、Linux 和 Android 支持作为控制端及受控端。Android 作为受控端时，启动屏幕共享后再复制 QUIC 地址。iPhone 和 iPad 支持作为控制端，局域网连接需要「本地网络」权限。QUIC 直连须使用原生应用。

### 兼容构建

Rust 核心的可选 Cargo 功能 `legacy-network` 启用旧版 TCP、设备 ID、局域网发现以及自建会合和中继。构建原生应用时，将 `legacy-network` 加入 Cargo 功能列表。构建 Windows Flutter 应用时，可设置环境变量 `RUSTVIEWER_CARGO_FEATURES=flutter,legacy-network`。在「ID/中继服务器」设置地址和公钥。独立部署的 Web 客户端需要兼容的信令服务，并使用 `--dart-define=RUSTVIEWER_LEGACY_WEB_NETWORK=true` 构建。

## 网络选项

以下键位于桌面服务配置文件 `RustViewer2.toml` 的 `[options]` 节。以系统服务方式安装时，请使用服务账户的配置。编辑文件前先退出应用并停止服务，编辑后重新启动。桌面安装版也支持管理员通过 `rustviewer --option <键> <值>` 设置选项。

| 选项 | 值 |
| --- | --- |
| `direct-server` | 设为 `Y`，允许入站 QUIC 会话。 |
| `direct-access-port` | 入站 QUIC 的 UDP 端口，默认为 `21118`。 |
| `disable-udp` | 设为 `Y`，禁用 UDP，包括入站和出站 QUIC。 |

兼容构建还支持以下选项。

| 选项 | 值 |
| --- | --- |
| `direct-dns-server` | 支持 TCP DNS 的自建服务器。填写 IP 和端口，例如 `192.0.2.53:53` 或 `[2001:db8::53]:53`。RustViewer 通过它查询 TCP 直连域名的 A 和 AAAA 记录。留空使用系统解析。启用代理时由现有代理路径处理目标地址。 |
| `ice-servers` | 逗号分隔的自配 STUN 或 TURN URL，例如 `stun:stun.example.org:3478`。留空时不配置 STUN 或 TURN 服务器。 |

## 配置发行版

| 设置 | 设置位置 | 值 |
| --- | --- | --- |
| `RUSTVIEWER_RENDEZVOUS_SERVER` | 编译 Rust 核心时的环境变量 | 默认会合主机，可含端口 |
| `RUSTVIEWER_RENDEZVOUS_KEY` | Rust 构建环境 | 对应服务器的公钥 |
| `RUSTVIEWER_PUBLIC_SERVICE_DOMAIN` | Rust 构建环境 | 参与 API 路由判断的公共服务域名 |
| `RUSTVIEWER_RELEASE_REPOSITORY` | Rust 构建环境 | 发现发行包使用的 GitHub `所有者/仓库名` |
| `RUSTVIEWER_DOCS_URL` | Rust 构建环境 | 文档首页的 HTTPS 地址 |
| `RUSTVIEWER_WAYLAND_KEYBOARD_HELP_URL` | Flutter 的 `--dart-define` | Wayland 键盘授权对话框所链接的 HTTPS 帮助页 |

项目说明提供构建步骤和验证命令。[项目说明](../README-ZH.md)

## 保留已有配置升级

升级时保留 TOML 配置和对端配置文件，最近会话和收藏可继续查看。默认构建的连接建议显示已保存的 `RV2_…` 地址。重连按数字 ID 或 `RV1:` 邀请保存的设备时，请让受控端分享 `RV2_…` 直连码。未完成的传输应把 `.download` 和 `.digest` 保留在目标文件旁边。接收端核对源文件大小和修改时间后，才会提示是否续传。

Windows x64 QUIC 构建及早期 Windows、Android 和 Linux 验证记录按 Cargo 锁文件归档。[构建验证](native-sources.md#build-verification--构建验证)
