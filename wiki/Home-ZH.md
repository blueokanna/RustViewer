# RustViewer 使用指南

[English](Home.md)

## Windows x64 下载

RustViewer `v1.0.0+69` 已发布 Windows x64 版。安装请选择 MSI，免安装运行请选择便携 EXE。两种包均未签名。GitHub Actions 运行了 Rust 与 Flutter 测试，并以同一套 Release 编译产物逐文件核验两个包。`SHA256SUMS` 和 `package-verification.json` 记录发行文件的校验值与构建提交。[下载](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B69) · [构建与发布记录](https://github.com/blueokanna/RustViewer/actions/runs/46283810242)

## 连接两台设备

### 地址直连

在受控端勾选「允许 IP 直接访问」，并放行直连端口的 UDP 流量。从分享菜单选择「IP 直接访问 · QUIC」，选择控制端可达的地址。将地址粘贴到控制端的连接输入框并完成认证。地址包含受控端的 Ed25519 对端身份，请通过可信渠道交换。

通过互联网连接时，在受控端选择「分享公网 QUIC 地址」，填写可达的公网 IP 和 UDP 端口。如果通过路由器转发 UDP，请填写路由器的公网 IP 和外部端口。把复制的 `RV2_…` 直连码发给控制端，libp2p QUIC 会直接连接该端点，无需会合或中继服务器。若 NAT 或防火墙阻止入站 UDP，且没有可达地址，可以使用自建会合或中继服务。

UDP/QUIC 与 TCP 监听使用相同端口，默认端口为 `21118`。停止受控端服务会关闭两种监听，禁用 UDP 也会关闭 QUIC。显式 QUIC 地址要求网络直接可达，且连接未配置代理或强制中继。使用 TCP 时，输入受控端可达的主机和端口，或使用 `/ip4/192.0.2.10/tcp/21118` 形式的 Multiaddr。

Windows、macOS、Linux 和 Android 支持作为控制端及受控端。Android 作为受控端时，启动屏幕共享后再复制 QUIC 地址。iPhone 和 iPad 支持作为控制端，局域网连接需要「本地网络」权限。

### 设备 ID 与自建中继

在两端打开「ID/中继服务器」，填写会合服务器地址及 `id_ed25519.pub` 中的公钥。发行方可在构建时提供默认值。在控制端输入远端设备 ID，或粘贴其 `RV1:` 邀请码，选择「连接」并完成认证。直连失败后可回退到已配置的中继。「通过中继连接」会主动请求该路径。RustViewer 不提供托管中继。

会合服务器能按设备 ID 找到受控端时，知道该 ID 的人可以发起会话请求。受控端先执行自身的批准和密码策略，再授予访问权限。Windows 应用优先取运行中服务的 ID，也可回退到本地配置。主页和关于页以一致的空格分组显示 ID，复制时使用无空格的原始值。[验证记录](native-sources.md#desktop-navigation-and-device-id--桌面导航与设备-id)

## 网络选项

以下键位于桌面服务配置文件 `RustViewer2.toml` 的 `[options]` 节。以系统服务方式安装时，请使用服务账户的配置。编辑文件前先退出应用并停止服务，编辑后重新启动。桌面安装版也支持管理员通过 `rustviewer --option <键> <值>` 设置选项。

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

升级时保留 TOML 配置和对端配置文件。桌面应用保留已有设备 ID，并读取已保存的选项与可信设备记录。当前源码中的设备管理提供最近会话、收藏和局域网发现，已移除继承的账户登录入口。未完成的传输应把 `.download` 和 `.digest` 保留在目标文件旁边。接收端核对源文件大小和修改时间后，才会提示是否续传。

Windows x64 QUIC 构建及早期 Windows、Android 和 Linux 验证记录按 Cargo 锁文件归档。[构建验证](native-sources.md#build-verification--构建验证)
