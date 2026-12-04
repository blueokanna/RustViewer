# RustViewer 使用指南

[English](Home.md)

## Windows x64 下载

RustViewer `v1.0.0+70` 已发布 Windows x64 版。安装请选择 MSI，免安装运行请选择便携 EXE。两种包均未签名。GitHub Actions 运行了 Rust 与 Flutter 测试，并以同一套 Release 编译产物逐文件核验两个包。`SHA256SUMS` 和 `package-verification.json` 记录发行文件的校验值与构建提交。该发行版支持单路由 QUIC 直连码。自动发现公网地址、多路由和局域网 TCP 回退需要更新的构建。[下载](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B70) · [构建与发布记录](https://github.com/blueokanna/RustViewer/actions/runs/46885070993)

## 连接两台设备

### 地址直连

在受控端启用「直连」，并放行入站 UDP 端口，默认为 `21118`。需要局域网 TCP 回退时，放行同号 TCP 端口。从「分享」菜单选择「分享局域网直连码」，选择控制端可达的地址，例如受控端的 Wi-Fi 或以太网地址。通过可信渠道发送 `RV2_…` 直连码。直连码绑定受控端的 Ed25519 身份，受控端仍按密码和本机批准策略授予访问权限。

新版默认原生构建优先尝试 QUIC。私有 IPv4 或唯一本地 IPv6 路由可用时，同一个直连码还可通过 TLS/TCP 连接。TCP 回退仍要求控制端能到达受控端。Windows 上请检查当前防火墙配置文件和 `rustviewer.exe` 实际路径对应的规则。显式阻止规则优先于允许规则。

通过互联网连接时，选择「分享公网直连码」。RustViewer 自动读取受控端活动网卡的公网地址。若受控端使用私有 IPv4，应用依次尝试通过 PCP、NAT-PMP、UPnP IGD 向本机网关申请短期 UDP 租约。监听运行期间会续租，切换网关后会丢弃旧租约，映射不可用时再次分享可触发重试。Android 端申请映射依赖系统提供的 IPv4 默认网关信息。重启监听后请重新分享以申请租约。

如果只用 IPv6，选择「分享纯 IPv6 直连码」。直连码只含受控端的全局 IPv6 地址，生成时跳过 IPv4 映射。先在受控设备本机验证 IPv6 出网，再检查路由器与系统防火墙是否允许发往受控端的 IPv6 入站 UDP。采用路由模式的局域网需要可用于 LAN 的委派前缀。若上游与 LAN 共用前缀，则需要检查 IPv6 中继配置。放行后从另一网络验证实际会话。

已配置 UDP 转发时，选择「分享 UDP 转发地址」，填写外部地址和端口。将该 UDP 端口转发至受控端的监听端口。内外端口不同时，直连码应使用外部端口。

控制端并行尝试直连码中的地址，并在每条路径上验证绑定身份。含多个地址的直连码需要两端都更新。公网地址或映射端口变化后，请重新分享。

停止受控服务会关闭直连监听和入站会话。开启直连时，禁用 UDP 后仍可使用局域网 TCP。默认原生构建跳过会合注册、在线状态查询和 NAT 探测。应用更新等独立功能仍可访问网络。

Windows、macOS、Linux 和 Android 支持作为控制端及受控端。Android 作为受控端时，启动屏幕共享后再复制直连码。iPhone 和 iPad 支持作为控制端，局域网连接需要「本地网络」权限。直连须使用原生应用。

[IPv6 会话验证结果](native-sources.md#ipv6-only-direct-sessions--纯-ipv6-直连) · [自动生成直连码的验证结果](native-sources.md#automatic-internet-invitations--自动生成公网直连码) · [局域网 TCP 验证结果](native-sources.md#pinned-lan-tcp-fallback--局域网身份绑定-tcp-回退)

### 排查 NAT 与 IPv6

1. 先用当前的局域网直连码实际连接受控端。确保受控端正在监听、系统防火墙已放行，且路由器允许局域网设备互通。
2. 排查 IPv4 时，对比路由器的 WAN IPv4 与外部观测到的公网 IPv4。WAN 地址位于私有地址段或 `100.64.0.0/10`，说明还有上游网络。双层 NAT 要逐级转发 UDP，校园网或运营商 NAT 则要确认网络方能否提供公网 IPv4 或入站映射。STUN Binding 回复反映该套接字到 STUN 服务器的 UDP 出口，网关租约反映本地路由器报告的映射。用手机关闭 Wi-Fi 后的蜂窝网络验证外部 UDP 是否能入站。
3. 排查 IPv6 时，先确认受控端有可用的默认路由。Windows 可用 `Get-NetRoute -AddressFamily IPv6 -DestinationPrefix '::/0'` 查看路由状态，用 `Test-NetConnection -ComputerName 2606:4700:4700::1111 -Port 443` 检查 IPv6 出网。在 OpenWrt 或 iStoreOS 检查 WAN6、委派前缀、LAN 路由通告和 IPv6 转发。LAN 获得委派前缀时，检查 WAN 到受控端的 IPv6 UDP 放行规则。校园网只提供一个 WAN6 与 LAN 共用的链路 `/64` 时，核对 RA、NDP 中继设置及校园网的限制。
4. 从独立网络使用实际直连码，依次验证登录、显示桌面、断开和重新连接。排查时分别测试 IPv4 和 IPv6 路径。公网直连码需要一条可达的 UDP 路径。所有直连路径均被阻断时，需要可互通的私有组网或另行部署的中继设施。

在 iStoreOS 路由器终端，`ifstatus wan6`、`ifstatus lan` 和 `ip -6 route show` 可只读查看网络状态。若 IPv6 上游接口名称不同，使用实际名称。查看上游的 `ipv6-prefix` 与 LAN 的 `ipv6-prefix-assignment`。上游提供委派前缀时，确认 LAN 分到了其中的子网，并向 Windows 通告默认路由。只有共享的链路 `/64` 时，在路由器的 DHCP/IPv6 服务中核对上游与 LAN 的 RA 和 NDP 中继。Windows IPv6 出网恢复后，再检查 WAN 到受控端的 IPv6 UDP 放行规则，并用手机蜂窝网络复测。

[校园网及蜂窝实测记录](native-sources.md#campus-nat-check--校园网-nat-排查)

### 兼容构建

Rust 核心的可选 Cargo 功能 `legacy-network` 启用旧版 TCP、设备 ID、局域网发现以及自建会合和中继。构建原生应用时，将 `legacy-network` 加入 Cargo 功能列表。构建 Windows Flutter 应用时，可设置环境变量 `RUSTVIEWER_CARGO_FEATURES=flutter,legacy-network`。在「ID/中继服务器」设置地址和公钥。独立部署的 Web 客户端需要兼容的信令服务，并使用 `--dart-define=RUSTVIEWER_LEGACY_WEB_NETWORK=true` 构建。

## 网络选项

以下键位于桌面服务配置文件 `RustViewer2.toml` 的 `[options]` 节。以系统服务方式安装时，请使用服务账户的配置。编辑文件前先退出应用并停止服务，编辑后重新启动。桌面安装版也支持管理员通过 `rustviewer --option <键> <值>` 设置选项。

| 选项 | 值 |
| --- | --- |
| `direct-server` | 设为 `Y`，允许入站直连会话。 |
| `direct-access-port` | 默认构建的 QUIC 和局域网 TCP 端口，默认为 `21118`。 |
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
