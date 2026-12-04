# Native dependency sources · 原生依赖来源

## Desktop navigation and device ID · 桌面导航与设备 ID

The local Windows x64 Release build passed 504 Rust library tests and 126 Flutter tests. Seven Rust tests were ignored. Targeted Dart analysis reported zero errors, two warnings and 65 informational findings. The lockfile contains 1,030 packages and has LF SHA-256 `a9f6956dd5e24eaa3c2898da2d486be1ad22f1cc47cdc0b7a9d05fc71b11a52e`. Locked offline resolution passed for Windows x64, Linux x64, macOS ARM64, and Android x64, ARM64 and ARMv7. [Cargo lockfile](../Cargo.lock)

本机 Windows x64 Release 构建通过 504 项 Rust 库测试和 126 项 Flutter 测试，另有 7 项 Rust 测试忽略。Dart 定向分析报告 0 条错误、2 条警告和 65 条提示。本次 Cargo 锁包含 1,030 个包，LF SHA-256 为 `a9f6956dd5e24eaa3c2898da2d486be1ad22f1cc47cdc0b7a9d05fc71b11a52e`。Windows x64、Linux x64、macOS ARM64 以及 Android x64、ARM64 和 ARMv7 均通过锁定离线依赖解析。[Cargo 锁文件](../Cargo.lock)

The English light and Simplified Chinese dark Windows windows were captured from isolated profiles. The legacy cloud-only device tab layout opened on Recent sessions. Home and About showed the same ID within each profile. The English profile generated a new numeric ID and copied both its ungrouped value and an `RV1:` invitation. The Chinese profile explicitly loaded `987654321` as test data and displayed `987 654 321`. The original screenshot’s runtime configuration and rendezvous registration are unverified. [English screenshots](../README.md#interface) · [Chinese screenshots](../README-ZH.md#界面)

英文浅色和简体中文深色截图来自隔离配置下运行的 Windows 桌面程序。仅启用旧云端设备标签的配置回退到最近会话。每套配置的主页与关于页都显示同一 ID。英文配置生成了新数字 ID，可复制无空格的原始值和 `RV1:` 邀请。中文配置显式加载测试值 `987654321`，界面显示为 `987 654 321`。原截图运行时使用的配置和会合注册仍未查实。[英文截图](../README.md#interface) · [中文截图](../README-ZH.md#界面)

In the Windows Release loopback test, a fixture rendezvous server and relay paired the controlling app with the receiving app using only a test device ID. With either the password or local approval policy, the client received zero VP8 frames during the four-second observation after pairing. It received VP8 after supplying the valid password or after Accept was pressed in the receiving app. The test detected a received frame through initialization of the client's VP8 handler. The profile disabled keyboard, clipboard and audio permissions. [Test result and binary hashes](windows-device-id-verification.json) · [Session authorization](../src/server/connection.rs#L2985) · [Connection manager](../flutter/lib/desktop/pages/server_page.dart)

Windows Release 回环测试用会合与中继夹具，仅凭测试设备 ID 让控制端与受控端建立会话。两种策略下，客户端在配对后的 4 秒观察期内均未收到 VP8。密码策略下提交有效密码后收到 VP8，本机批准策略下受控端点「接受」后收到 VP8。测试通过客户端收到帧并初始化 VP8 处理器的日志判断。测试配置禁用了键盘、剪贴板和音频权限。[测试结果及二进制哈希](windows-device-id-verification.json) · [会话授权](../src/server/connection.rs#L2985) · [连接管理器](../flutter/lib/desktop/pages/server_page.dart)

In a separate run of the same build, the approval window was resized to 300 × 290 physical pixels. Accept stayed visible beneath the scrollable request and permissions. The receiver accepted the request from the shortened window, and the client received VP8. [Test result and binary hashes](windows-device-id-verification.json)

使用同一构建另行将批准窗口缩至 300 × 290 物理像素。「接受」仍显示在可滚动的请求与权限区下方。受控端在缩短的窗口中点「接受」后，客户端收到 VP8。[测试结果及二进制哈希](windows-device-id-verification.json)

The Flutter suite passed 127 tests after adding a connection-card layout regression. The widget test uses long Russian labels and enlarged text to check that the approval buttons remain visible when scrolling permissions. It also checks that voice and switch-sides actions can be reached when they share the action panel. [Widget test](../flutter/test/cm_test.dart)

加入连接卡片布局回归测试后，Flutter 共通过 127 项测试。组件测试使用较长的俄语文案和放大的字体，验证滚动权限区域时批准按钮仍可见，并验证语音通话和反转访问方向共用操作区时均可滚动到达。[组件测试](../flutter/test/cm_test.dart)

The local Rust production-entry test decoded a 1920 × 1080 VP8 frame over explicit libp2p QUIC to a LAN address on the same machine. It checked share IPC, an incorrect receiver identity and password, proxy and forced-relay policies, canonical address persistence and UDP listener shutdown. Device-ID QUIC preference requires a compatible rendezvous service that can forward and authenticate the candidates. End-to-end testing across separate NATs remains pending. [QUIC production-entry test](../src/peer_direct.rs#L392)

本机 Rust 生产入口测试通过显式 libp2p QUIC 连接同机 LAN 地址，并解码了 1920 × 1080 的 VP8 画面。测试覆盖分享 IPC、错误受控端身份及密码、代理与强制中继策略、规范地址持久化，以及 UDP 监听关闭。设备 ID 优先使用 QUIC 仍需能够转发并认证候选地址的兼容会合服务。跨独立 NAT 的端到端测试仍待完成。[QUIC 生产入口测试](../src/peer_direct.rs#L392)

The GitHub-hosted Windows runs and public release have their own inputs. The push runs at `94c2e1e` and `a899437` cover their respective commits. The public `v1.0.0+68` packages were built from `c108382`. [Title-bar and device-ID push run](https://github.com/blueokanna/RustViewer/actions/runs/46275051063) · [Earlier push run](https://github.com/blueokanna/RustViewer/actions/runs/46264718785) · [Public release build](https://github.com/blueokanna/RustViewer/actions/runs/46258976858)

GitHub 托管的 Windows 运行和公开发行版各有独立的构建输入。`94c2e1e` 和 `a899437` 的 push 运行各对应其提交。公开版 `v1.0.0+68` 的安装包构建自 `c108382`。[标题栏与设备 ID 的 push 运行](https://github.com/blueokanna/RustViewer/actions/runs/46275051063) · [前次 push 运行](https://github.com/blueokanna/RustViewer/actions/runs/46264718785) · [公开发行构建](https://github.com/blueokanna/RustViewer/actions/runs/46258976858)

## IPv6-only direct sessions · 纯 IPv6 直连

The receiver can generate an IPv6-only `RV2_` invitation from its active interfaces without requesting an IPv4 mapping. A failed IPv6 listener bind is retried while an existing IPv4 listener stays open. The controller uses the authenticated route’s address family and reports unanswered IPv6 handshakes as timeouts. [Receiver and controller](../src/peer_direct.rs) · [Invitation and transport](../libs/peer-address/src/direct.rs)

受控端可从活动网卡生成纯 IPv6 `RV2_` 直连码，生成时跳过 IPv4 映射。IPv6 绑定失败会自动重试，已有 IPv4 监听继续运行。控制端按通过身份验证的实际路线确定地址族，并对未收到响应的 IPv6 握手显示超时提示。[受控端和控制端](../src/peer_direct.rs) · [直连码和传输](../libs/peer-address/src/direct.rs)

The Windows production-entrypoint test authenticated against the receiver’s global interface IPv6 address on the same PC, rejected a wrong identity and password, decoded a 1920 × 1080 VP8 desktop frame and reconnected. It also verified recovery after the IPv6 UDP port became available and port release after disabling direct access. The Flutter sharing test covered copying an IPv6-only code and the no-address state. Public ingress across the campus network remains unverified.

Windows 生产入口测试使用同一台电脑网卡的全局 IPv6 地址，验证了认证、拒绝错误身份和密码、解码 1920 × 1080 VP8 桌面画面、断开与重连。测试还验证了 IPv6 UDP 端口从占用到释放时自动恢复监听，以及禁用直连后释放端口。Flutter 分享测试覆盖复制纯 IPv6 直连码和无可用地址的状态。校园网公网入站仍待验证。

An Android x86-64 emulator running the earlier single-route-compatible test APK connected to the updated Windows receiver’s global IPv6 address through the emulator’s virtual network. The Android framebuffer showed the Windows test pattern on both the initial connection and a fresh connection after closing the app. The physical Android cellular path remains unverified.

Android x86-64 模拟器使用此前兼容单地址直连码的测试 APK，通过模拟器虚拟网络连接到新版 Windows 受控端的全局 IPv6 地址。首次连接及关闭应用后再次连接，Android 屏幕均显示了 Windows 测试图案。Android 真机蜂窝路径仍待验证。

The default and `legacy-network` Windows builds each passed 344 Rust library tests with six ignored. The final default run used one test thread after the existing interval test failed intermittently in a parallel run. All nine address tests passed. The isolated Windows x64 Release bundle contained 35 files, and all 131 Flutter tests passed with its native DLL. The Android ARM64 test APK passed signature, 16 KiB alignment and embedded native core checks. Its SHA-256 is `0e32a59ad54aeb6f6eaf7347317585c44bc1adce3d0f8b471ed66c88145ac4ae`.

Windows 默认构建和 `legacy-network` 构建各通过 344 项 Rust 库测试，各有 6 项忽略。已有定时器测试在并行运行时偶发失败，默认构建最终以单线程通过。9 项地址库测试全部通过。独立构建的 Windows x64 Release 包含 35 个文件，使用其中的原生 DLL 运行的 131 项 Flutter 测试全部通过。Android ARM64 测试 APK 通过签名、16 KiB 对齐和内置原生核心校验，SHA-256 为 `0e32a59ad54aeb6f6eaf7347317585c44bc1adce3d0f8b471ed66c88145ac4ae`。

In a follow-up on the campus LAN, Windows reported its sole IPv6 default route as `Dead`. It could ping the router’s link-local gateway, while TCP connections to two external IPv6 endpoints on port 443 timed out.

在校园网 LAN 内复测时，Windows 将唯一的 IPv6 默认路由标记为 `Dead`。Windows 可以 ping 通路由器的链路本地网关，但连接两个外部 IPv6 地址的 TCP 443 均超时。

## Automatic internet invitations · 自动生成公网直连码

The Windows x64 Release app generated and copied an `RV2_` invitation with two IPv6 addresses from the receiver’s active interface and one public IPv4 UDP lease. A second share after nearly six minutes on the same listener still included a valid lease. The app requests leases of up to 120 seconds and renews them while listening. The Release UI opened the connection action menu, switched to Favorites, and authenticated and initialized its video decoder in a same-PC session from the pasted invitation. [Connection panel](../flutter/lib/desktop/pages/connection_page.dart) · [Gateway mapping](../src/peer_direct/gateway.rs)

Windows x64 Release 应用生成并复制了 `RV2_` 直连码，包含受控端活动网卡上的两个 IPv6 地址和一个公网 IPv4 UDP 租约。同一监听器持续运行近六分钟后，再次分享仍含有效租约。应用申请最长 120 秒的租约，并在监听期间续租。Release 界面验证了连接操作菜单和收藏切换，并用粘贴的直连码完成同机会话认证及视频解码器初始化。[连接面板](../flutter/lib/desktop/pages/connection_page.dart) · [网关映射](../src/peer_direct/gateway.rs)

The Windows Rust suites passed 343 tests each with default and `legacy-network` features, with six ignored in each run. The default build decoded a 1920 × 1080 VP8 frame, rejected the wrong peer identity and password, reconnected, and released the UDP listener when direct access was disabled. All eight address-library tests and all 131 Flutter tests passed, including the mobile receiver at double text size. Dart analysis reported 240 warnings and informational findings and zero errors. [Native session test](../src/peer_direct.rs) · [Address tests](../libs/peer-address/src/direct.rs) · [Receiver layout tests](../flutter/test/cm_test.dart) · [Mobile toolbar test](../flutter/test/session_toolbar_test.dart)

Windows 默认构建和 `legacy-network` 构建各通过 343 项 Rust 测试，各有 6 项忽略。默认构建解码了 1920 × 1080 VP8 画面，拒绝错误的对端身份和密码，并验证了重新连接与禁用直连时释放 UDP 监听端口。地址库的 8 项测试和 Flutter 的 131 项测试全部通过，涵盖手机受控端两倍文字缩放。Dart 分析报告 240 条警告和提示，0 条错误。[原生会话测试](../src/peer_direct.rs) · [地址测试](../libs/peer-address/src/direct.rs) · [受控端布局测试](../flutter/test/cm_test.dart) · [移动工具栏测试](../flutter/test/session_toolbar_test.dart)

A later Windows rerun decoded the VP8 frame again and exposed an intermittent failure in the existing real-time interval test. That test passed three isolated reruns. All eight address tests passed with the dependencies selected by the combined test run. [Interval test](../src/common.rs#L2826)

后续 Windows 复测再次成功解码 VP8 画面，并遇到一次已有实时定时器测试的间歇失败。该测试单独重跑三次均通过，使用同轮依赖编译的 8 项地址测试也全部通过。[定时器测试](../src/common.rs#L2826)

These results are from local development builds. The published `v1.0.0+70` supports single-route QUIC invitations. [Published release](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B70)

以上结果来自本地开发构建。公开发行版 `v1.0.0+70` 支持单地址 QUIC 直连码。[公开发行版](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B70)

The Android 17 ARM64 phone (PLK110) accepted an in-place update to the local test-signed Release APK at version `1.0.0` (`versionCode` `2070`). The APK read back from the phone matched the built package. The app retained its original installation date and direct QUIC setting. With MediaProjection active, the receiver generated and copied a pinned IPv4 invitation over Wi-Fi. The phone had no public IPv4 interface address, exercising the gateway lookup and mapping path. When the phone switched to cellular, the same running receiver stopped offering the Wi-Fi lease. The invitation became available again after Wi-Fi returned. Stopping the service released MediaProjection. [Android gateway bridge](../flutter/android/app/src/main/kotlin/com/blue/rustviewer/MainService.kt)

Android 17 ARM64 真机 PLK110 原位升级了本地测试签名的 Release APK，版本为 `1.0.0`（`versionCode` 为 `2070`）。从手机读回的 APK 与本地构建一致，安装时间和 QUIC 直连设置均得以保留。受控端取得 MediaProjection 授权后，通过 Wi-Fi 生成并复制了带身份绑定的 IPv4 直连码。手机网卡没有公网 IPv4 地址，因此此次测试覆盖了网关查询和 UDP 映射。切换到蜂窝网络后，同一受控服务继续运行，分享界面停止提供原 Wi-Fi 租约。恢复 Wi-Fi 后重新获得直连码，停止服务后 MediaProjection 已释放。[Android 网关桥接](../flutter/android/app/src/main/kotlin/com/blue/rustviewer/MainService.kt)

The software-codec test APK targets a minimum of Android API 24 and has SHA-256 `201526745a7ccc54487420a7151cd19ba8d694ad19319e100a4e95e7759fbaac`. The separate `flutter,hwcodec` ARM64 APK passed signature and 16 KiB alignment checks, installed in place, matched the readback hash, and initialized the Rust FFI on the same phone. Its SHA-256 is `4dc935ab47963a02b961044d9164d4de950c7f9fdf63730e3548b039e6cbc0c4`. The hardware-codec check covered build, installation and startup.

软件编解码测试包最低支持 Android API 24，SHA-256 为 `201526745a7ccc54487420a7151cd19ba8d694ad19319e100a4e95e7759fbaac`。另行构建的 `flutter,hwcodec` ARM64 APK 通过签名和 16 KiB 对齐校验，在同一手机原位安装，读回哈希一致，并完成 Rust FFI 初始化，SHA-256 为 `4dc935ab47963a02b961044d9164d4de950c7f9fdf63730e3548b039e6cbc0c4`。硬件编解码版验证覆盖构建、安装和启动。

With the phone’s VPN disconnected and Wi-Fi off, PLK110 routed the Windows host’s one IPv4 and two IPv6 candidates over cellular. During a simultaneous trace with a temporary Windows inbound UDP rule, the phone’s cellular interface sent five IPv4 and ten IPv6 datagrams and received no replies. Windows Packet Monitor captured zero UDP packets on port `21118` at the host’s network adapters. The gateway’s NAT-PMP public IPv4 matched the advertised IPv4 candidate. Public ingress and cellular reconnect remain unverified. The capture ended and the temporary firewall rule was removed.

PLK110 断开 VPN 并关闭 Wi-Fi 后，通过蜂窝网络尝试了 Windows 受控端的一个 IPv4 和两个 IPv6 候选地址。两端同时抓包时，手机蜂窝接口发出了 5 个 IPv4 和 10 个 IPv6 数据报，均无回复。Windows 临时放行 UDP 后，网卡层仍未捕获到任何 `21118` 端口的 UDP 包。网关通过 NAT-PMP 返回的公网 IPv4 与直连码内的 IPv4 一致。公网入站及蜂窝重连仍待验证，抓包和临时放行均已结束。

In this test, the receiver’s router had a private campus WAN IPv4 address and reported a public IPv4 through NAT-PMP. No inbound forwarding through the upstream network was observed. The phone and the router reached the same external IPv6 DNS endpoint, while the Windows receiver did not. Cellular probes to the receiver and the router’s IPv6 addresses received no reply. The receiver and the router’s WAN6 address were in the same `/64`. Inspection of prefix delegation, LAN forwarding and NDP relay on the router remains pending.

本次测试中，受控端路由器的 WAN IPv4 是校园网分配的私有地址，并通过 NAT-PMP 返回了公网 IPv4。测试未观察到上游网络的入站转发。手机和路由器都能到达同一个外部 IPv6 DNS 地址，Windows 受控端无法到达。手机经蜂窝网络探测受控端及路由器的 IPv6 地址均无回复。受控端与路由器 WAN6 地址位于同一个 `/64`，路由器的前缀委派、LAN 转发和 NDP 中继配置仍待核对。

## Campus NAT check · 校园网 NAT 排查

On December 3, 2026, the Windows receiver got a successful IPv4 STUN Binding response from `stun.cloudflare.com:3478`. The IPv4 address it observed differed from the public IPv4 returned by iStoreOS in a NAT-PMP public-address query. The STUN test used a temporary outbound UDP socket. It established UDP egress to Cloudflare. Campus public ingress on `21118/UDP` remains unverified after the independent cellular capture above.

2026 年 12 月 3 日，Windows 受控端收到 `stun.cloudflare.com:3478` 的 IPv4 STUN Binding 成功回复。STUN 观测到的公网 IPv4 与 iStoreOS 通过 NAT-PMP 地址查询返回的公网 IPv4 不同。探测使用临时出站 UDP 套接字，验证了到 Cloudflare 的 UDP 出网。此前的独立蜂窝双端抓包尚未验证校园网 `21118/UDP` 公网入站。

The Windows IPv6 default route remained `Dead`, and TCP 443 to two independent IPv6 destinations timed out again. The LuCI request returned HTTP 403 before authenticated configuration could be inspected. No physical Android device was attached to ADB for a new cellular test. [Troubleshooting guide](Home.md#troubleshoot-nat-and-ipv6)

Windows 的 IPv6 默认路由仍为 `Dead`，访问两个外部 IPv6 地址的 TCP 443 再次超时。LuCI 请求返回 HTTP 403，未能查看登录后的路由器配置。本轮 ADB 无真机在线，蜂窝网络会话及重连仍待验证。[排查指南](Home-ZH.md#排查-nat-与-ipv6)

The iStoreOS gateway answered SSDP discovery and a UPnP external-address query. A separate gateway check created, renewed and removed a 120-second UDP lease for a temporary local socket. The gateway confirmed the removal.

iStoreOS 网关响应了 SSDP 发现及 UPnP 外部地址查询。另一次网关检查为临时本地套接字创建并续期了 120 秒 UDP 租约，随后删除租约并向网关确认删除结果。

The current Windows build passed 346 Rust library tests with six ignored and nine address-library tests. The gateway fixtures covered PCP nonce validation, NAT-PMP carrier NAT rejection, short UPnP lease renewal and refusing to share an expired lease or one from a different route. The same-host production entry points decoded a 1920 × 1080 VP8 desktop frame and reconnected over both address families. All 131 Flutter tests passed, including entering an external UDP port and sharing a pinned invitation. All seven direct transport tests also passed with `legacy-network` enabled. [Gateway tests](../src/peer_direct/gateway.rs) · [Native session tests](../src/peer_direct.rs) · [Share dialog test](../flutter/test/public_quic_share_test.dart)

本轮 Windows 构建通过 Rust 库测试 346 项，忽略 6 项，地址库测试 9 项全部通过。模拟网关测试覆盖 PCP nonce 校验、拒绝 NAT-PMP 的运营商 NAT 地址、UPnP 短期租约续期，以及路由变化或租约过期后停止分享。同机生产入口通过 IPv4 和 IPv6 解码 1920 × 1080 的 VP8 桌面帧并重连。131 项 Flutter 测试全部通过，覆盖自定义外部 UDP 端口并分享身份绑定直连码。启用 `legacy-network` 后，7 项直连测试均通过。[网关测试](../src/peer_direct/gateway.rs) · [原生会话测试](../src/peer_direct.rs) · [分享对话框测试](../flutter/test/public_quic_share_test.dart)

The isolated Windows x64 Release bundle contained 35 files and reported `1.0.0`. Its native core matched the Cargo Release output, and all 131 Flutter tests passed again using that DLL. The package includes the UPnP dependency notice.

独立构建的 Windows x64 Release 包含 35 个文件，版本输出为 `1.0.0`。包内原生核心与 Cargo Release 产物一致，使用该 DLL 重新运行的 131 项 Flutter 测试全部通过。包内含 UPnP 依赖许可声明。

The Android ARM64 `flutter,hwcodec` test APK passed v2 and v3 signature verification and the 16 KiB alignment check. Its embedded native core matched the stripped Release build. The APK SHA-256 is `373534cc002bcd1195da82575069563c422b4ab8cc46ee5868a206004d52711b`.

Android ARM64 `flutter,hwcodec` 测试 APK 通过 v2 和 v3 签名校验及 16 KiB 对齐检查。包内原生核心与剥离符号后的 Release 产物一致。APK 的 SHA-256 为 `373534cc002bcd1195da82575069563c422b4ab8cc46ee5868a206004d52711b`。

## Pinned LAN TCP fallback · 局域网身份绑定 TCP 回退

The Windows default build passed 347 Rust library tests with six ignored and all nine address-library tests. The same-host production-entrypoint tests preferred QUIC when it answered and negotiated libp2p TLS over TCP with Yamux when IPv4 UDP went unanswered. They checked the Ed25519 pin and session password, decoded 1920 × 1080 VP8 desktop frames over IPv4 QUIC, IPv6 QUIC and LAN TCP, and verified disconnect, reconnect and listener release. A separate connection succeeded over LAN TCP with UDP disabled. The `legacy-network` build passed all seven focused direct tests with its separate legacy TCP listener. [Production-entrypoint tests](../src/peer_direct.rs) · [Transport tests](../libs/peer-address/src/direct.rs)

Windows 默认构建通过 347 项 Rust 库测试，忽略 6 项，地址库 9 项测试全部通过。同机生产入口测试在 QUIC 有响应时优先使用 QUIC，在 IPv4 UDP 无响应时协商 libp2p TLS/TCP 并使用 Yamux。测试验证了 Ed25519 身份绑定和会话密码，分别通过 IPv4 QUIC、IPv6 QUIC 和局域网 TCP 解码 1920 × 1080 的 VP8 桌面帧，并验证断开、重连和监听释放。关闭 UDP 后单独测试局域网 TCP 也连接成功。启用 `legacy-network` 的构建保留独立的旧版 TCP 监听，7 项直连专项测试全部通过。[生产入口测试](../src/peer_direct.rs) · [传输测试](../libs/peer-address/src/direct.rs)

The isolated Windows x64 Release bundle contained 35 files and reported `1.0.0`. Its Rust core and virtual display DLL matched the Cargo Release outputs. All 131 Flutter tests passed with the packaged core, including the compact connection panel and the forwarded-sharing checks for a TCP-only listener and a private address. The core DLL SHA-256 is `db1d29584c987ed5fe0e93bffaadc528116957e42fd7c2c5f9d68f2edb6ca305`. [Connection layout test](../flutter/test/direct_connection_layout_test.dart) · [Invitation sharing test](../flutter/test/public_quic_share_test.dart)

独立构建的 Windows x64 Release 包含 35 个文件，版本输出为 `1.0.0`。包内 Rust 核心和虚拟显示 DLL 均与 Cargo Release 产物一致。使用包内核心运行的 131 项 Flutter 测试全部通过，覆盖窄窗口连接面板、仅有 TCP 监听时的转发分享限制，以及拒绝使用私有地址生成 UDP 转发直连码。核心 DLL 的 SHA-256 为 `db1d29584c987ed5fe0e93bffaadc528116957e42fd7c2c5f9d68f2edb6ca305`。[连接面板测试](../flutter/test/direct_connection_layout_test.dart) · [直连码分享测试](../flutter/test/public_quic_share_test.dart)

The Android ARM64 Release APK (`flutter,hwcodec`, minimum API 24) passed v2 and v3 test-signature verification, 16 KiB ZIP and ELF alignment checks, and an embedded core hash comparison against the newly built binary. The APK installed on the API 37 PLK110 matched SHA-256 `0a1629f8571e4b86b9446e00a1f0043b100469a7895208d5d8bd65f342bbf089`.

Android ARM64 Release APK（`flutter,hwcodec`，最低 API 24）通过了 v2 和 v3 测试签名校验、ZIP 和 ELF 的 16 KiB 对齐检查，以及包内核心与新编译产物的哈希比对。API 37 的 PLK110 真机上安装的 APK 的 SHA-256 为 `0a1629f8571e4b86b9446e00a1f0043b100469a7895208d5d8bd65f342bbf089`，与测试包一致。

On December 4, the PLK110 used Wi-Fi to authenticate twice over IPv4 QUIC to the packaged Windows receiver at `192.168.100.109:21118`. Each 1272 × 2772 Android framebuffer capture showed a different arrangement of the four Windows test stripes. Both sessions closed through the Android confirmation dialog. The Windows receiver logged connection loss 10.8 and 10.6 seconds after confirmation, respectively. Windows logged AV1 encoding with AOM. The phone’s hardware decoder use remains unverified.

12 月 4 日，PLK110 真机通过 Wi-Fi 上的 IPv4 QUIC 两次连接 `192.168.100.109:21118` 上的 Windows Release 受控端并完成认证。两次 1272 × 2772 的 Android 帧缓冲截图均显示了四条 Windows 测试色带，色带顺序各不相同。两次会话均通过 Android 确认对话框断开，Windows 受控端分别在确认后 10.8 秒和 10.6 秒记录到连接丢失。Windows 日志记录了使用 AOM 进行 AV1 编码，手机是否使用硬件解码仍待验证。

The Android x86-64 Release APK (`flutter`, minimum API 24) passed v2 and v3 test-signature verification and 16 KiB ZIP and ELF alignment checks. Its embedded native core matched the stripped Release build. The package installed on the API 34 emulator matched the APK SHA-256 `fb6a3a7b82f53264e86c0f224781885e5166d6b059b4509cd5f8121b9870d210`.

Android x86-64 Release APK（`flutter`，最低 API 24）通过了 v2 和 v3 测试签名校验以及 ZIP 和 ELF 的 16 KiB 对齐检查。包内原生核心与剥离符号后的 Release 产物一致。API 34 模拟器上已安装的 APK 的 SHA-256 为 `fb6a3a7b82f53264e86c0f224781885e5166d6b059b4509cd5f8121b9870d210`，与测试包一致。

The API 34 emulator authenticated twice to the packaged Windows receiver’s global IPv6 address over QUIC. The Windows log identified an IPv6 QUIC listener connection for both attempts, and a 1080 × 2400 Android framebuffer capture showed all four Windows test stripes each time. The Android confirmation dialog closed both sessions. The Windows receiver detected connection loss about 11 seconds after each confirmation. Both sessions traversed the emulator’s virtual network on the Windows host.

API 34 模拟器通过 QUIC 两次连接到 Windows Release 受控端的全局 IPv6 地址并完成认证。Windows 日志记录了两次 IPv6 QUIC 连接，Android 的 1080 × 2400 帧缓冲画面均显示了 Windows 的四条测试色带。两次会话均通过 Android 确认对话框断开，Windows 受控端各在确认约 11 秒后检测到连接丢失。两次会话均通过 Windows 宿主机上的模拟器虚拟网络。

The same emulator authenticated and rendered the desktop twice through the Windows LAN address `192.168.100.109`. Windows recorded an established TLS/TCP socket on `21118` for each session. The test repeated both sessions with emulator UDP to that address and port dropped. All four sessions displayed a different order of the test stripes, closed through the Android confirmation dialog, and logged closure on the receiver. The scoped emulator rule was removed after testing. The reason the unfiltered IPv4 sessions selected TCP remains unknown.

同一模拟器通过 Windows 局域网地址 `192.168.100.109` 两次完成认证并显示桌面。Windows 每次都在 `21118` 上记录到已建立的 TLS/TCP 套接字。测试对模拟器发往该地址和端口的 UDP 临时丢包后，又成功运行了两次会话。四次会话分别显示了不同顺序的测试色带，均通过 Android 确认对话框断开，受控端日志也记录了会话关闭。测试结束后已删除临时规则。未丢包的 IPv4 会话选择 TCP 的原因仍待确认。

On December 4, Windows reported an `Alive` IPv6 default route and a `Reachable` next-hop neighbor. TCP 443 checks to `2606:4700:4700::1111` and `2001:4860:4860::8888` still timed out. The router’s authenticated prefix delegation, LAN forwarding and RA/NDP settings remain unverified.

12 月 4 日，Windows IPv6 默认路由显示为 `Alive`，下一跳邻居的状态为 `Reachable`，但访问 `2606:4700:4700::1111` 和 `2001:4860:4860::8888` 的 TCP 443 仍超时。路由器登录后的前缀委派、LAN 转发及 RA/NDP 配置仍待核对。

The current Windows build shared an internet invitation with one mapped IPv4 route and two global IPv6 routes. With Wi-Fi off, the PLK110’s cellular interface recorded 25 IPv4 and 50 IPv6 outbound datagrams in 25 seconds and zero replies. The phone’s active VPN interface also recorded those outbound packets. Windows captured zero matching packets at its adapters on `21118/UDP` while both address-family listeners were active and a temporary UDP allow rule covered the exact receiver executable. The Android log recorded `QUIC connection timed out. Ask the receiver for a current invitation and check inbound UDP on the receiver and router.` Authentication over cellular did not start. The test restored Wi-Fi and removed the temporary rule and capture filter.

当前 Windows 构建生成了含一条映射 IPv4 路由和两条全局 IPv6 路由的公网直连码。关闭 Wi-Fi 后，PLK110 的蜂窝接口在 25 秒内记录到发出的 25 个 IPv4 和 50 个 IPv6 数据报，未收到回复。手机上启用的 VPN 接口也记录到了这些出站包。Windows 的 IPv4 和 IPv6 监听均在运行，临时 UDP 允许规则覆盖实际受控端可执行文件，但网卡层未捕获到任何匹配 `21118/UDP` 的包。Android 日志记录了 QUIC 连接超时，提示重新获取直连码并检查受控端及路由器的入站 UDP。蜂窝会话未进入认证。测试结束后恢复了 Wi-Fi 并删除了临时规则和抓包筛选器。

With both Wi-Fi and VPN off, the same phone retried the three routes from that invitation against the same receiver. It sent 21 IPv4 and 42 IPv6 datagrams without a reply and logged the same QUIC timeout. The Windows NIC capture again contained zero packets on `21118/UDP`. The trace was stopped and recovered separately, and the temporary firewall rule and capture filter were removed.

随后关闭 Wi-Fi 和 VPN，同一部手机再次尝试该直连码中的三条路由，目标为同一受控端。手机发出 21 个 IPv4 和 42 个 IPv6 数据报，均无回复，日志再次记录 QUIC 超时。Windows 网卡抓包仍未捕获到任何 `21118/UDP` 包。另行停止抓包并恢复记录后，临时防火墙规则和抓包筛选器均已删除。

During the earlier UU Remote comparison check, GameViewer processes and its service were running. No RustViewer process or TCP/UDP listener on `21118` was present. Windows had an inbound block rule on the Public profile for the standard Release executable and an allow rule for the earlier `nat-direct` test executable. In the December 4 rerun, the campus LAN interface used the Private profile and the `lan-tcp-direct` Release executable had an enabled allow rule on that profile. The earlier RustViewer failure remains unverified.

早先对照检查时，UU 远程的 GameViewer 进程和服务正在运行，当时没有 RustViewer 进程，`21118` 上也没有 TCP 或 UDP 监听。Windows 在公用配置文件中对标准 Release 可执行文件路径有入站阻止规则，对较早的 `nat-direct` 测试路径有允许规则。12 月 4 日重新测试时，校园网侧的局域网接口使用专用配置文件，`lan-tcp-direct` Release 可执行文件在此配置文件中有已启用的允许规则。RustViewer 早先失败的原因仍待验证。

UU Remote Android `4.49.0` and GameViewer Windows `4.50.0.6652` also rendered the test stripes over Wi-Fi on the same PLK110 and Windows PC. The phone selected the PC by name from its UU device list. Simultaneous captures verified direct IPv4 UDP between the two private LAN addresses, with Windows using port `56347` for the main UDP flow during this run. The phone capture also contained TCP packets. The session’s on-screen route label was unavailable in the accessibility dump. The earlier reported `TCP LAN` label remains unverified.

UU 远程 Android `4.49.0` 与 Windows GameViewer `4.50.0.6652` 在同一台 PLK110 和 Windows 电脑上通过 Wi-Fi 显示了测试色带。手机从 UU 设备列表按名称选择该电脑。双端同步抓包确认两个局域网私有 IPv4 地址之间存在直连 UDP，本次测试中 Windows 的主要 UDP 流使用 `56347` 端口。手机抓包还记录了 TCP 包。无障碍界面记录未提供该会话的线路标签。此前报告的 `TCP LAN` 标签仍待验证。

On cellular with Wi-Fi and VPN off, the same UU Remote builds displayed the Windows test stripes on two attempts after the phone selected the same PC. Two intervening attempts did not reach the desktop. The successful repeat captured traffic at both endpoints while the desktop was visible. The phone received its largest UDP flow from a public IPv4 address on port `64076`. That address differed from the RustViewer invitation addresses and from the IPv4 address returned by a fresh Windows STUN Binding request. Both endpoints also exchanged traffic with public endpoints over UDP and TCP `443`. The capture did not establish whether UU Remote relayed the desktop stream or identify its on-screen route label.

关闭 Wi-Fi 和 VPN 后，同一版本的 UU 远程通过蜂窝网络两次连接到同一台电脑并显示了 Windows 测试色带，中间有两次尝试未进入桌面。最后一次成功时在桌面显示期间进行了双端抓包。手机收到的最大 UDP 流来自某公网 IPv4 地址的 `64076` 端口。该地址与 RustViewer 直连码内的地址不同，也与 Windows 重新发起 STUN Binding 请求观测到的公网 IPv4 不同。两端还通过 UDP 和 TCP `443` 与公网端点通信。抓包尚无法确认 UU 远程是否中继了桌面流，也未取得会话界面显示的线路标签。

## Public QUIC invitations · 公网 QUIC 直连码

The local Windows x64 Release build passed 128 Flutter tests. The public address dialog test covers IPv4, bracketed IPv6, invalid input and copying an `RV2_` code with an external UDP port. All seven Rust address tests passed. The IPv4 and IPv6 forwarded-port tests each use two distinct loopback UDP ports, verify the libp2p peer identity and exchange data in both directions. A public Internet path across separate NATs remains unverified. [Share dialog test](../flutter/test/public_quic_share_test.dart) · [QUIC transport tests](../libs/peer-address/src/direct.rs)

本机 Windows x64 Release 构建通过 128 项 Flutter 测试。公网地址对话框测试覆盖 IPv4、带方括号的 IPv6、无效输入以及复制含外部 UDP 端口的 `RV2_` 直连码。7 项 Rust 地址库测试均通过。IPv4 和 IPv6 端口转发测试各使用两个不同的回环 UDP 端口，验证 libp2p 对端身份和双向数据传输。真实公网跨 NAT 路径仍待验证。[分享对话框测试](../flutter/test/public_quic_share_test.dart) · [QUIC 传输测试](../libs/peer-address/src/direct.rs)

The Windows Release production-entry test on the same source verified that QUIC rejected a mismatched peer identity and an incorrect password. With the correct password, it decoded a 1920 × 1080 VP8 desktop frame over a same-machine LAN address. [Rust production-entry test](../src/peer_direct.rs#L392)

同一源码的 Windows Release 生产入口测试验证了 QUIC 拒绝错误对端身份和错误密码。提交正确密码后，测试通过同机 LAN 地址解码了 1920 × 1080 的 VP8 桌面画面。[Rust 生产入口测试](../src/peer_direct.rs#L392)

The local Windows x64 archive `windows-local-74e8e624` was built from `1ec9503`. The unsigned MSI and portable EXE each matched all 38 files in the compiled Release bundle. The executable extracted from the MSI reported `1.0.0`. WiX reported ICE60, ICE61 and ICE84. The archive includes the verification report and `SHA256SUMS`. [Build source](https://github.com/blueokanna/RustViewer/tree/1ec950388d107079a3c3e23c102ed5225e331aa0)

本机 Windows x64 归档 `windows-local-74e8e624` 构建自 `1ec9503`。未签名 MSI 和便携 EXE 各自与编译产物的全部 38 个文件逐项匹配。MSI 解包后的程序输出版本 `1.0.0`。WiX 报告 ICE60、ICE61 和 ICE84。归档包含打包核验报告和 `SHA256SUMS`。[构建源码](https://github.com/blueokanna/RustViewer/tree/1ec950388d107079a3c3e23c102ed5225e331aa0)

| Local Windows x64 file · 本机 Windows x64 文件 | SHA-256 |
| --- | --- |
| `rustviewer-1.0.0-x64.msi` | `2db2415b5cc0aa31cfa4fbf47b7e0ba3760d4b61a782ef7d9a407897f41c64ac` |
| `rustviewer-1.0.0-portable.exe` | `03196374c74fc06119cca2e33e9995172554e8d114d4af98921983c1b4e676c0` |
| `package-verification.json` | `e0bd0eb6c4a0d86bd4779048061b44608ca8161baa6230198c44647346775f8e` |

The GitHub Windows validation run built `1ec9503` with `publish=false`. The MSI was unpacked and the portable executable’s embedded payload was decoded. Each unsigned package matched the 38-file Release manifest, and the executable extracted from the MSI reported `1.0.0`. The downloaded ZIP and packaged files matched their advertised SHA-256 digests. [Windows CI](https://github.com/blueokanna/RustViewer/actions/runs/46657712075) · [Windows artifact](https://github.com/blueokanna/RustViewer/actions/runs/46657712075/artifacts/15495462608)

GitHub 的 Windows 验证运行使用 `publish=false` 构建 `1ec9503`。解包 MSI 并解码便携 EXE 的内嵌文件后，两份未签名安装包均与 38 项 Release 文件清单一致。MSI 解包后的程序输出版本 `1.0.0`。下载的 ZIP 和包文件均与公布的 SHA-256 摘要一致。[Windows CI](https://github.com/blueokanna/RustViewer/actions/runs/46657712075) · [Windows 工件](https://github.com/blueokanna/RustViewer/actions/runs/46657712075/artifacts/15495462608)

| GitHub Windows x64 file · GitHub Windows x64 文件 | SHA-256 |
| --- | --- |
| Artifact ZIP · 工件 ZIP | `b1991906342b0a400b1781652304a9f4ca7f90adab3d9739a6879b1f0b1ad782` |
| `rustviewer-1.0.0-x64.msi` | `9424b20f655714d8425639971d0e28d8563608af3aaee2f7bdbbb580a560189d` |
| `rustviewer-1.0.0-portable.exe` | `05e2978bf1d03956a6b2282248e1c0b455ef9efd2c582437434e0ccb28825bec` |

The Windows validation build at `b38ab8b` also completed with `publish=false`. After downloading the artifact, both unsigned x64 packages matched the 38-file Release manifest, the executable extracted from the MSI reported `1.0.0`, and Windows reported both packages as unsigned. [Windows CI](https://github.com/blueokanna/RustViewer/actions/runs/46664972837) · [Windows packages](https://github.com/blueokanna/RustViewer/actions/runs/46664972837/artifacts/15501550385)

`b38ab8b` 的 Windows 验证构建也使用 `publish=false` 完成。回下载后，两份 x64 包各自与 38 项 Release 文件清单一致，MSI 解包后的程序输出 `1.0.0`，Windows 签名检查显示两份包均未签名。[Windows CI](https://github.com/blueokanna/RustViewer/actions/runs/46664972837) · [Windows 安装包](https://github.com/blueokanna/RustViewer/actions/runs/46664972837/artifacts/15501550385)

| Windows x64 file from `b38ab8b` · `b38ab8b` 的 Windows x64 文件 | SHA-256 |
| --- | --- |
| Artifact ZIP · 工件 ZIP | `f6983a4be986f1a74ce15de53eb7718233cbe6eaabdf7d7a996b477998625b57` |
| `rustviewer-1.0.0-x64.msi` | `76daeb244878923bb5d2310c211f0ab88786d9646959c1acfc991c113f2cf0f7` |
| `rustviewer-1.0.0-portable.exe` | `0fa8b752b267d61c0836da689ab1ee9e7bff788c701e9a771157b9a8d454e6b2` |
| `package-verification.json` | `a869f6970ae4c28408b0082fb70b5348466dd1c2f6dc90b95f52fa41c3766448` |

The Windows x64 run at `98af93b` built with `publish=false` and passed the native QUIC address and production-session tests and all 128 Flutter tests. The downloaded ZIP matched the GitHub artifact digest. The MSI and portable EXE each contained all 38 Release files with matching hashes, and the executable extracted from the MSI reported `1.0.0`. Windows reported both packages as unsigned. [Windows CI](https://github.com/blueokanna/RustViewer/actions/runs/46674882833) · [Windows packages](https://github.com/blueokanna/RustViewer/actions/runs/46674882833/artifacts/15504989816)

`98af93b` 的 Windows x64 任务使用 `publish=false` 完成构建，通过原生 QUIC 地址和生产会话测试以及全部 128 项 Flutter 测试。回下载的 ZIP 匹配 GitHub 工件摘要。MSI 和便携 EXE 各含 38 项 Release 文件，逐项哈希均与清单一致。MSI 解包后的程序输出 `1.0.0`，Windows 签名检查显示两份包均未签名。[Windows CI](https://github.com/blueokanna/RustViewer/actions/runs/46674882833) · [Windows 安装包](https://github.com/blueokanna/RustViewer/actions/runs/46674882833/artifacts/15504989816)

| Windows x64 file from `98af93b` · `98af93b` 的 Windows x64 文件 | SHA-256 |
| --- | --- |
| Artifact ZIP · 工件 ZIP | `af0a8a2a97b12534a9eda510ad0646400527e191e2d97a61b8f5681cd9265bf1` |
| `rustviewer-1.0.0-x64.msi` | `5dd32159c3936f98156df1a6f38617ec9bb405a452cf19bfb31932a6c563ca20` |
| `rustviewer-1.0.0-portable.exe` | `61a5f00da02b2332a923e3f4da97619c82f5475c9ba54fab51db13ebe0fa1f97` |
| `package-verification.json` | `acfb3cfcb1a4a90ec410034b3458ebf4eaba2a512cbdf5f7f7034b9f929c87df` |

The hosted native matrix at `4ea8f22` passed all seven jobs in one run. It produced a Linux x64 bundle, Android APKs for ARM64, ARMv7 and x86_64, macOS apps for Apple Silicon and Intel, and an unsigned iOS ARM64 app. [Complete native CI run](https://github.com/blueokanna/RustViewer/actions/runs/46673016476)

`4ea8f22` 的托管原生矩阵在同一轮通过全部七项任务，生成 Linux x64 应用包、Android ARM64、ARMv7 和 x86_64 APK、Apple Silicon 和 Intel macOS 应用，以及未签名的 iOS ARM64 应用。[完整原生 CI](https://github.com/blueokanna/RustViewer/actions/runs/46673016476)

All seven downloaded artifact ZIPs from this run matched their GitHub SHA-256 digests. The Linux archive contains 37 files, with x86-64 ELF for the executable and main libraries. The three unsigned Android APKs passed integrity, ABI and 16 KiB alignment checks. The Apple archive checks are recorded below. [Native CI artifacts](https://github.com/blueokanna/RustViewer/actions/runs/46673016476#artifacts)

这轮回下载的七个工件 ZIP 均匹配 GitHub 的 SHA-256 摘要。Linux 归档包含 37 个文件，可执行文件和主要动态库为 x86-64 ELF。三份未签名 Android APK 均通过完整性、ABI 和 16 KiB 对齐检查。Apple 应用包的检查结果见下文。[原生 CI 工件](https://github.com/blueokanna/RustViewer/actions/runs/46673016476#artifacts)

| Linux and Android packages from `4ea8f22` · `4ea8f22` 的 Linux 与 Android 应用包 | SHA-256 |
| --- | --- |
| [`rustviewer-linux-x64.tar.gz`](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15503672310) | `9e10cf704c219a5c1b7ba0a926fe90f174bea3ca4519b861e7ee068d559d9174` |
| [`app-arm64-v8a-release.apk`](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15503173009) | `720babeb11cc14d50f05dc2b48ff98200928efc30bb29efc9751d4be2e5d9aaf` |
| [`app-armeabi-v7a-release.apk`](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15502159432) | `c2f00ace1ff07bc2db05b591273932272fe5e4af4f7c843bad6ab8203f5c6373` |
| [`app-x86_64-release.apk`](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15503792490) | `2f293822e02fba050fd513b1ebb048453bc2541d5c4427efa46bede3332b9d65` |

The local Android build packaged the Flutter interface and software-codec cores for ARM64, ARMv7 and x86_64. Each APK contained the four expected native libraries for its ABI. Locally test-signed copies passed APK integrity, v2/v3 signature and 16 KiB ZIP alignment checks. GitHub Actions also built all three APKs from `ce7c71d`. The three downloaded APKs passed ZIP integrity, ELF architecture and 16 KiB alignment checks and were confirmed unsigned. [Android build instructions](../flutter/README.md#f-droid-android-builds) · [Android CI artifacts](https://github.com/blueokanna/RustViewer/actions/runs/46658424708#artifacts)

本机 Android 构建将 Flutter 界面和软件编解码核心打包为 ARM64、ARMv7 和 x86_64 版本。每份 APK 的四个原生库均符合对应 ABI。使用本机测试证书签出的副本通过了 APK 完整性、v2/v3 签名及 16 KiB ZIP 对齐检查。GitHub Actions 也使用 `ce7c71d` 构建了三个 ABI 的 APK。三份回下载的 APK 均通过 ZIP 完整性、ELF 架构和 16 KiB 对齐检查，签名状态均为未签名。[Android 构建说明](../flutter/README.md#f-droid-android-builds) · [Android CI 工件](https://github.com/blueokanna/RustViewer/actions/runs/46658424708#artifacts)

| GitHub Android APK · GitHub Android 安装包 | SHA-256 |
| --- | --- |
| [`arm64-v8a`](https://github.com/blueokanna/RustViewer/actions/runs/46658424708/artifacts/15495206737) | `504f5594dd1db99711e5b76eff24119e8e417a2546bb94e4e0b203236e270e36` |
| [`armeabi-v7a`](https://github.com/blueokanna/RustViewer/actions/runs/46658424708/artifacts/15493984525) | `4622974359e6ed79c217d9f2416560d48853b1883a2a5f74517351624cf290ca` |
| [`x86_64`](https://github.com/blueokanna/RustViewer/actions/runs/46658424708/artifacts/15495436627) | `ac7660ecab62a52e5f3d303ffe7c5419d924539c200f792315a9e9078aeea1c4` |

All three Android jobs also succeeded at `7b298f0`. Each downloaded artifact ZIP matched GitHub's SHA-256 digest. The APKs passed integrity, architecture and 16 KiB alignment checks. Each contained the app, Flutter engine, C++ runtime and RustViewer core for its ABI. All three were unsigned. [Android CI](https://github.com/blueokanna/RustViewer/actions/runs/46666726315)

`7b298f0` 的三个 Android 任务也均通过。回下载的工件 ZIP 均匹配 GitHub 的 SHA-256 摘要。APK 通过完整性、架构和 16 KiB 对齐检查，各自包含对应 ABI 的应用库、Flutter 引擎、C++ 运行库和 RustViewer 核心。三份 APK 均未签名。[Android CI](https://github.com/blueokanna/RustViewer/actions/runs/46666726315)

| Android APK from `7b298f0` · `7b298f0` 的 Android 安装包 | SHA-256 |
| --- | --- |
| [`arm64-v8a`](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15499169328) | `844d05eb6039896d4cf9aae1f30e7d69775d4d75effc1f8fe6588996091813cd` |
| [`armeabi-v7a`](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15500382435) | `d13d86b4ab1c22a3a2e375c57ceac555e0dc1453b05019834275500d459d1e9d` |
| [`x86_64`](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15500356863) | `7e49e9dd89cf7dac9c4a1f7c4f3377c4acffad1533f1eb38b2bf3400e9c52935` |

An Android 17 ARM64 phone installed the local test-signed APK, launched the Flutter UI and completed native FFI initialization. The phone used an `RV2_` address to connect over Wi-Fi to the Ubuntu 24.04 WSL 1 host on the same LAN. It reached the password challenge, authenticated, and rendered two distinct frames of a moving 1440 × 900 Xvfb desktop pattern. The host used an isolated profile with keyboard, clipboard and audio permissions disabled. The tested APK has SHA-256 `da9c3bd0092582ecb25e6c08d05e595502b1322ed24a0f3f107cfe77d01671e3`. [Android session screenshot](../res/screenshots/android-linux-quic.png)

一台 Android 17 ARM64 真机安装了本机测试签名 APK，启动 Flutter 界面并完成原生 FFI 初始化。手机通过 Wi-Fi 使用 `RV2_` 地址连接同一局域网内的 Ubuntu 24.04 WSL 1 主机。会话到达密码验证，认证后手机渲染了两帧不同的 1440 × 900 Xvfb 动态测试画面。受控端使用隔离配置并关闭键盘、剪贴板及音频权限。实测 APK 的 SHA-256 为 `da9c3bd0092582ecb25e6c08d05e595502b1322ed24a0f3f107cfe77d01671e3`。[Android 会话截图](../res/screenshots/android-linux-quic.png)

On Ubuntu 24.04 under WSL 1, the corrected Linux production-entry test passed with and without an X11 display. The Xvfb run decoded a 1440 × 900 VP8 frame over authenticated QUIC to a same-machine LAN address. Both runs reached the TCP login challenge after the configured TCP DNS fixture answered A and AAAA queries. The hosted Ubuntu runner passed all seven address tests, including IPv6. The local IPv6 test returned `EINVAL` under WSL 1. [Linux production-entry fix](https://github.com/blueokanna/RustViewer/commit/2265e95547726831d43b8ce92ef61ae4645587fd) · [Hosted address tests](https://github.com/blueokanna/RustViewer/actions/runs/46657600151/job/142678156941)

Ubuntu 24.04 WSL 1 中，修正后的 Linux 生产入口测试在有 X11 和无显示环境下均通过。Xvfb 测试通过同机 LAN 地址建立认证 QUIC 会话，解码了 1440 × 900 的 VP8 画面。两次测试均在配置的 TCP DNS 夹具应答 A 和 AAAA 查询后抵达 TCP 登录入口。GitHub 托管 Ubuntu 通过了全部 7 项地址库测试，包括 IPv6。本机 WSL 1 的 IPv6 测试返回 `EINVAL`。[Linux 生产入口修正](https://github.com/blueokanna/RustViewer/commit/2265e95547726831d43b8ce92ef61ae4645587fd) · [托管地址测试](https://github.com/blueokanna/RustViewer/actions/runs/46657600151/job/142678156941)

GitHub’s Ubuntu 24.04 x64 runner built the Release bundle from `2265e95` after passing all seven QUIC address tests and the authenticated production session test. The downloaded archive matched the GitHub artifact digest. The 37-file bundle contains an x86-64 ELF executable, Rust core, Flutter engine and app library. It opened its main window and initialized Flutter FFI under Xvfb in WSL 1. The bundled `rustviewer-linux-x64.tar.gz` has SHA-256 `a994412e345c36c6aeab38c0ffff61f291a4a13a48ef2a8fef6665ef41e280ce`. [Linux CI](https://github.com/blueokanna/RustViewer/actions/runs/46661017288/job/142690246708) · [Linux artifact](https://github.com/blueokanna/RustViewer/actions/runs/46661017288/artifacts/15495674263)

GitHub 的 Ubuntu 24.04 x64 runner 通过全部 7 项 QUIC 地址测试及生产会话认证测试后，使用 `2265e95` 生成了 Release 包。下载的归档通过 GitHub 工件摘要校验。包内 37 个文件中的可执行文件、Rust 核心、Flutter 引擎和应用库均为 x86-64 ELF。该包在 WSL 1 的 Xvfb 中打开主窗口并完成 Flutter FFI 初始化。包内 `rustviewer-linux-x64.tar.gz` 的 SHA-256 为 `a994412e345c36c6aeab38c0ffff61f291a4a13a48ef2a8fef6665ef41e280ce`。[Linux CI](https://github.com/blueokanna/RustViewer/actions/runs/46661017288/job/142690246708) · [Linux 工件](https://github.com/blueokanna/RustViewer/actions/runs/46661017288/artifacts/15495674263)

The Linux x64 job at `7b298f0` passed the QUIC address and production-session tests. The downloaded 37-file bundle matched the GitHub artifact digest. Its executable, Rust core, Flutter engine and app library are x86-64 ELF. In WSL 1 under Xvfb, one run initialized Flutter FFI and then aborted on Dart's `munmap` error. A retry opened the main window, completed FFI initialization and stayed running through the eight-second startup check. The `rustviewer-linux-x64.tar.gz` SHA-256 is `7a284405c49394fcf2169919480aa08643e51f70494440eb2ca2df989a4c8309`. [Linux CI](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/job/142710602036) · [Linux bundle](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15500427184)

`7b298f0` 的 Linux x64 任务通过 QUIC 地址及生产会话测试。回下载的 37 文件包匹配 GitHub 工件摘要，可执行文件、Rust 核心、Flutter 引擎和应用库均为 x86-64 ELF。在 WSL 1 的 Xvfb 环境中，首次启动完成 Flutter FFI 初始化后因 Dart `munmap` 错误退出。重试打开主窗口、完成 FFI 初始化，并持续运行至 8 秒启动检查结束。`rustviewer-linux-x64.tar.gz` 的 SHA-256 为 `7a284405c49394fcf2169919480aa08643e51f70494440eb2ca2df989a4c8309`。[Linux CI](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/job/142710602036) · [Linux 应用包](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15500427184)

The local Linux x64 Release bundle from `2265e95` opened its main window and initialized Flutter FFI on Xvfb. The archive contains 37 files. Its native core matches the separately built Release library, and both the executable and core are x86-64 ELF with all dynamic library dependencies resolved on the test system. The SHA-256 for `rustviewer-linux-x64-wsl.tar.gz` is `06f2ddb11be12dcf17e2bdba0e045e5d9ef487c8e04fdbb7de72ffe04d8e230a`. A separate startup attempt in WSL 1 aborted with a Dart `munmap` error. [Linux screenshot](../res/screenshots/linux-home-en.png)

本机使用 `2265e95` 构建的 Linux x64 Release 应用在 Xvfb 中打开主窗口并完成 Flutter FFI 初始化。归档含 37 个文件，原生核心与独立编译的 Release 库一致。可执行文件与核心均为 x86-64 ELF，测试系统可解析全部动态库依赖。`rustviewer-linux-x64-wsl.tar.gz` 的 SHA-256 为 `06f2ddb11be12dcf17e2bdba0e045e5d9ef487c8e04fdbb7de72ffe04d8e230a`。另一次 WSL 1 启动出现 Dart `munmap` 错误并中止。[Linux 截图](../res/screenshots/linux-home-en.png)

The macOS Intel job at `7b298f0` passed all seven QUIC address tests and the authenticated production-session test through the Rust test executable. In the downloaded app, the main executable, service and embedded Rust core are x86-64 Mach-O. The main executable refers to the core at `@rpath/liblibrustviewer.dylib` and searches `@executable_path/../Frameworks`. The ad-hoc signature passed `codesign --verify --deep --strict` in CI. The inner `rustviewer-macos-x64.zip` SHA-256 is `5aabbfe5ed0806f831b916a632231e5b49d574123f6520727a357f6a9d9a7a59`. [Intel macOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/job/142710601255) · [Intel macOS artifact](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15504912106)

`7b298f0` 的 Intel macOS 任务通过 Rust 测试程序完成了 7 项 QUIC 地址测试和生产会话认证测试。回下载的应用主程序、服务及嵌入的 Rust 核心均为 x86-64 Mach-O。主程序通过 `@rpath/liblibrustviewer.dylib` 引用核心，应用包的运行时搜索路径为 `@executable_path/../Frameworks`。临时签名在 CI 中通过 `codesign --verify --deep --strict`。内层 `rustviewer-macos-x64.zip` 的 SHA-256 为 `5aabbfe5ed0806f831b916a632231e5b49d574123f6520727a357f6a9d9a7a59`。[Intel macOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/job/142710601255) · [Intel macOS 工件](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15504912106)

The Apple Silicon job at `4ea8f22` passed the seven QUIC address tests and the authenticated production-session test after rebuilding libvpx for macOS. The downloaded app uses ARM64 Mach-O for its main executable, service and embedded Rust core. It has the same bundle-relative core load path as the Intel app. The ad-hoc signature passed `codesign --verify --deep --strict` in CI. The inner `rustviewer-macos-arm64.zip` SHA-256 is `b020d138a77599305b113af29486f6270012154546a8fed09251911664d1a082`. [Apple Silicon CI](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/job/142733119713) · [Apple Silicon artifact](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15503754381)

`4ea8f22` 的 Apple Silicon 任务为 macOS 重新编译 libvpx 后，通过了 7 项 QUIC 地址测试和生产会话认证测试。回下载的应用主程序、服务和嵌入的 Rust 核心均为 ARM64 Mach-O，核心与 Intel 应用使用相同的包内相对加载路径。临时签名在 CI 中通过 `codesign --verify --deep --strict`。内层 `rustviewer-macos-arm64.zip` 的 SHA-256 为 `b020d138a77599305b113af29486f6270012154546a8fed09251911664d1a082`。[Apple Silicon CI](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/job/142733119713) · [Apple Silicon 工件](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15503754381)

The Intel app from the same `4ea8f22` matrix passed the native QUIC tests. Its downloaded ZIP matched the GitHub artifact digest, and its x86-64 main executable, service and core passed the package checks. The inner `rustviewer-macos-x64.zip` SHA-256 is `9c0bab50ddd6c0100d1d528fd4831186091830c027f38912e70be026c08aa2fa`. [Intel macOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/job/142733119709) · [Intel macOS artifact](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15509012097)

同一轮 `4ea8f22` 矩阵的 Intel 应用通过原生 QUIC 测试。回下载的 ZIP 匹配 GitHub 工件摘要，x86-64 主程序、服务和核心均通过包内容检查。内层 `rustviewer-macos-x64.zip` 的 SHA-256 为 `9c0bab50ddd6c0100d1d528fd4831186091830c027f38912e70be026c08aa2fa`。[Intel macOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/job/142733119709) · [Intel macOS 工件](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15509012097)

The Apple Silicon app from `c9f2b66` passed the native QUIC tests, and the ad-hoc signed executable loaded its embedded Rust core and reported `1.0.0` with `--version` on the hosted macOS runner. The downloaded ARM64 package and its bundle-relative core paths passed inspection. The inner `rustviewer-macos-arm64.zip` SHA-256 is `cee7d2bacb5a277dae776b4ae1d4285a91f92ad9ec72398542b525c509caa2b8`. [Apple Silicon CI](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/job/142736332130) · [Apple Silicon artifact](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15510320236)

`c9f2b66` 的 Apple Silicon 应用通过原生 QUIC 测试。临时签名的应用主程序在托管 macOS runner 上加载嵌入的 Rust 核心，执行 `--version` 后输出 `1.0.0`。回下载的 ARM64 应用包和核心的包内相对路径均通过核验。内层 `rustviewer-macos-arm64.zip` 的 SHA-256 为 `cee7d2bacb5a277dae776b4ae1d4285a91f92ad9ec72398542b525c509caa2b8`。[Apple Silicon CI](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/job/142736332130) · [Apple Silicon 工件](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15510320236)

The Intel app from `c9f2b66` passed the seven QUIC address tests and the authenticated production-session test. The ad-hoc signed executable loaded its embedded Rust core and reported `1.0.0` with `--version` on the hosted Intel macOS runner. The downloaded app passed the x86-64 architecture and bundle-relative core path checks. The inner `rustviewer-macos-x64.zip` SHA-256 is `3908a2ae2878eca8821ca006d017faea73088e7a3b2a463780a54d2787388c8a`. [Intel macOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/job/142736332344) · [Intel macOS artifact](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15512392345)

`c9f2b66` 的 Intel 应用通过 7 项 QUIC 地址测试和生产会话认证测试。临时签名的应用主程序在托管 Intel macOS runner 上加载嵌入的 Rust 核心，执行 `--version` 后输出 `1.0.0`。回下载的应用通过 x86-64 架构和核心的包内相对路径检查。内层 `rustviewer-macos-x64.zip` 的 SHA-256 为 `3908a2ae2878eca8821ca006d017faea73088e7a3b2a463780a54d2787388c8a`。[Intel macOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/job/142736332344) · [Intel macOS 工件](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15512392345)

The iOS job at `4ea8f22` built an unsigned app after linking libyuv's JPEG dependency into the Rust static library. The downloaded app executable is ARM64, targets the iOS 15 device platform, and exports `_session_get_rgba`. The ZIP contains no provisioning profile or app bundle signature. The inner `rustviewer-ios-arm64.zip` SHA-256 is `2d51614648cdb1cf3c6406b8e2d627c9c7bd7059908892f84b7791adcf6261df`. On-device testing requires a signed build and provisioning. [iOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/job/142733119764) · [iOS build artifact](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15505051052)

`4ea8f22` 的 iOS 任务将 libyuv 所需的 JPEG 库链接进 Rust 静态库后，构建了未签名应用。回下载的主程序为 ARM64，目标为 iOS 15 真机平台，并导出 `_session_get_rgba`。ZIP 中没有描述文件或应用包签名。内层 `rustviewer-ios-arm64.zip` 的 SHA-256 为 `2d51614648cdb1cf3c6406b8e2d627c9c7bd7059908892f84b7791adcf6261df`。真机测试需要签名及描述文件。[iOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/job/142733119764) · [iOS 构建工件](https://github.com/blueokanna/RustViewer/actions/runs/46673016476/artifacts/15505051052)

The downloaded iOS app from `c9f2b66` also matched the GitHub artifact digest. The executable targets iOS 15 ARM64 and exports `_session_get_rgba`. The app bundle is unsigned and has no provisioning profile. The inner `rustviewer-ios-arm64.zip` SHA-256 is `cee947f292a7928fb66bc509810c0756466dabef5ad0396f88ab192fa596bdd0`. [iOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/job/142736332096) · [iOS build artifact](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15506315618)

`c9f2b66` 的 iOS 应用回下载后也匹配 GitHub 工件摘要。主程序面向 iOS 15 ARM64 并导出 `_session_get_rgba`。应用包未签名且无描述文件。内层 `rustviewer-ios-arm64.zip` 的 SHA-256 为 `cee947f292a7928fb66bc509810c0756466dabef5ad0396f88ab192fa596bdd0`。[iOS CI](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/job/142736332096) · [iOS 构建工件](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15506315618)

The public Windows `v1.0.0+69` release used commit `8a17ea6`. Its four assets were downloaded and checked against their release digests, package report and file manifest. That release predates these public QUIC invitations. [Release](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B69) · [Release workflow](https://github.com/blueokanna/RustViewer/actions/runs/46283810242)

Windows 公开发行版 `v1.0.0+69` 使用提交 `8a17ea6`。发行后回下载了四项资产，对照发行摘要、打包报告和文件清单核验。该发行版早于本节的公网 QUIC 直连码更新。[发行版](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B69) · [发行工作流](https://github.com/blueokanna/RustViewer/actions/runs/46283810242)

## Current source layout

The following local snapshots replace their former Git entries in Cargo. The revisions identify the source used for the migration. Local changes include manifest adjustments for nested workspaces and target selection in the hardware codec build script.

以下本地源码快照替代了 Cargo 中原有的 Git 依赖。表中的提交标识迁入的源码版本。本地修改包括嵌套工作区的清单调整，以及硬件编解码构建脚本的目标平台判断。

| Source directory · 源码目录 | Locked source revision · 源码修订 | Integration · 用途 |
| --- | --- | --- |
| `libs/hbb_common` | [`74b9645`](https://github.com/rustdesk/hbb_common/tree/74b96452a2f09d270c4c04a1ecb9830f690d0721) | Shared session and configuration code with RustViewer changes · 含 RustViewer 修改的共享会话和配置代码 |
| `third_party/arboard` | [`c7d5781`](https://github.com/rustdesk-org/arboard/tree/c7d5781f563176df9efd8df6287e823fb1b9bed5) | Desktop clipboard formats and Wayland data control · 桌面剪贴板格式与 Wayland 数据控制 |
| `third_party/cpal` | [`96d4da1`](https://github.com/rustdesk-org/cpal/tree/96d4da121b7d949677ac5b6887413a9185fd7f39) | Native audio and macOS ScreenCaptureKit · 原生音频与 macOS ScreenCaptureKit |
| `third_party/kcp-sys` | [`938eda3`](https://github.com/rustdesk-org/kcp-sys/tree/938eda3e5e9757a612385503af7a6cb1189b2cdd) | KCP packet framing, per-session configuration and native KCP source · KCP 报文封装、逐会话配置与原生 KCP 源码 |
| `third_party/nokhwa` | [`c2f7466`](https://github.com/rustdesk-org/nokhwa/tree/c2f74662b6ce117f7f94301693fdfadc0b1ec91a) | Native camera input · 原生摄像头输入 |
| `third_party/rdev` | [`a361d86`](https://github.com/rustdesk-org/rdev/tree/a361d86a8b0245f3618a9efb375c149530a6b599) | Keyboard and pointer integration · 键盘与指针集成 |
| `third_party/tfc` | [`78bb80a`](https://github.com/rustdesk-org/The-Fat-Controller/tree/78bb80a8e596e4c14ae57c8448f5fca75f91f2b0) | Input simulation · 输入模拟 |
| `third_party/tokio-tungstenite` | [`0.30.0`](https://crates.io/crates/tokio-tungstenite/0.30.0) · [`c241b11`](https://github.com/rustdesk-org/tokio-tungstenite/tree/c241b11b03de4881faf1ecd2fe6e867c92f3013b) | Live WebSocket configuration in Tokio · Tokio WebSocket 运行中配置 |
| `third_party/tungstenite` | [`0.30.0`](https://crates.io/crates/tungstenite/0.30.0) · [`efce47e`](https://github.com/rustdesk-org/tungstenite-rs/tree/efce47e5364f00a63302cf07ab1fb13ded478914) | Separate limits for incoming frames and messages · 分别限制接收帧和消息大小 |
| `third_party/webrtc` | [`49c89bd`](https://github.com/rustdesk-org/webrtc/tree/49c89bd8d30e6e62e4c1a96cee38fdc11f79ef63) | WebRTC and SCTP integration · WebRTC 与 SCTP 集成 |
| `third_party/hwcodec` | [`778df1f`](https://github.com/rustdesk-org/hwcodec/tree/778df1f99597722473b29443bac22ae6c23946fe), [`externals 8903740`](https://github.com/rustdesk-org/externals/tree/8903740a1f47884906a6e347ad3d8d56304d9771) | Optional hardware codecs. Redistribution terms for the crate snapshot are unverified · 可选硬件编解码，crate 快照的再分发许可尚待确认 |

The AMF and Intel Media SDK directories include their upstream license files. The NVIDIA sources carry terms in their file headers. The pinned `hwcodec` crate has no license file or Cargo license field. Its upstream licensing question was open without replies on November 28, 2026. Windows signed-driver names and legacy serialized identifiers are compatibility data. The default Cargo features use software codecs. [AMF license](../third_party/hwcodec/externals/AMF_v1.4.35/LICENSE.txt) · [Media SDK license](../third_party/hwcodec/externals/MediaSDK_22.5.4/LICENSE) · [Pinned crate manifest](https://github.com/rustdesk-org/hwcodec/blob/778df1f99597722473b29443bac22ae6c23946fe/Cargo.toml) · [Upstream licensing question](https://github.com/rustdesk-org/hwcodec/issues/10)

AMF 和 Intel Media SDK 目录附有上游许可证。NVIDIA 源码的许可条款见各文件头部。固定版本的 `hwcodec` crate 缺少许可证文件及 Cargo 许可字段。截至 2026 年 11 月 28 日，上游许可问题仍处于开放状态且无回复。Windows 签名驱动名称及历史序列化标识属于兼容数据。Cargo 默认特性使用软件编解码。[AMF 许可证](../third_party/hwcodec/externals/AMF_v1.4.35/LICENSE.txt) · [Media SDK 许可证](../third_party/hwcodec/externals/MediaSDK_22.5.4/LICENSE) · [固定版本的 crate 清单](https://github.com/rustdesk-org/hwcodec/blob/778df1f99597722473b29443bac22ae6c23946fe/Cargo.toml) · [上游许可问题](https://github.com/rustdesk-org/hwcodec/issues/10)

The current lockfile’s Git dependencies are `cidre 0.4.0` and `cidre-macros 0.1.0` at `f05c4288`, and `x11 2.19.0` at `c2e9bfaa`. The 42 Cargo manifests passed a case-insensitive scan for `rustdesk` and the former Git URLs. The UPnP IGD dependency `igd-next` brings `hyper`, `hyper-util` and `h2` into the lockfile. The public release used the earlier 1,032-package lockfile, SHA-256 `360c14786af495654d58c45305d7fd21f3338157b29930bd91d5184a9269756b` with LF line endings. At that lock, offline dependency resolution with `flutter,hwcodec,vram` passed for Windows x64 and ARM64, Linux x64 and ARM64, macOS x64 and ARM64, iOS ARM64, and Android x64, ARM64 and ARMv7. [Current lockfile](../Cargo.lock) · [Release lockfile](https://github.com/blueokanna/RustViewer/blob/c108382391df37f7e43283190d73b2b81a9dcd2a/Cargo.lock)

当前 Git 依赖为 `f05c4288` 的 `cidre 0.4.0` 和 `cidre-macros 0.1.0`，以及 `c2e9bfaa` 的 `x11 2.19.0`。42 份 Cargo 清单通过对 `rustdesk` 及原 Git URL 的大小写无关扫描。UPnP IGD 依赖 `igd-next` 将 `hyper`、`hyper-util` 和 `h2` 加入锁文件。公开发行版使用较早的 1,032 包锁文件，按 LF 换行计算的 SHA-256 为 `360c14786af495654d58c45305d7fd21f3338157b29930bd91d5184a9269756b`。使用该锁且启用 `flutter,hwcodec,vram` 时，Windows、Linux 和 macOS 的 x64 与 ARM64，iOS ARM64，以及 Android x64、ARM64 与 ARMv7 均通过锁定离线依赖解析。[当前锁文件](../Cargo.lock) · [发行版锁文件](https://github.com/blueokanna/RustViewer/blob/c108382391df37f7e43283190d73b2b81a9dcd2a/Cargo.lock)

The application and its `libs` crates declare no direct `serde`, `serde_derive` or `serde_json` dependencies. The `arboard`, `hwcodec`, `rdev` and WebRTC snapshots retain Serde declarations, including optional and test dependencies. [Workspace manifest](../Cargo.toml) · [Cargo lockfile](../Cargo.lock)

应用及 `libs` 下的 crate 未直接声明 `serde`、`serde_derive` 或 `serde_json`。`arboard`、`hwcodec`、`rdev` 和 WebRTC 快照仍有 Serde 声明，其中包含可选依赖及测试依赖。[工作区清单](../Cargo.toml) · [Cargo 锁文件](../Cargo.lock)

| Rust target · Rust 目标 | Release lock default runtime packages by name and version · 发行版锁的默认运行时包数（按名称及版本） |
| --- | ---: |
| `x86_64-pc-windows-msvc` | 481 |
| `x86_64-unknown-linux-gnu` | 600 |
| `x86_64-apple-darwin` | 512 |
| `aarch64-apple-darwin` | 511 |
| `aarch64-apple-ios` | 408 |
| `aarch64-linux-android` | 430 |
| `armv7-linux-androideabi` | 428 |
| `x86_64-linux-android` | 431 |

The archived Android API 21 snapshot used a 999-package lockfile, SHA-256 `89fd686057c18e3eacc5f121bb4a2f5edcad7ca0a871a06fe729cded63058e0e`. It resolved the same eight targets offline and used `libp2p 0.57.1` to access `multiaddr` types. The subsequent lockfiles `d4f0a94e…aaf` and `39c0e686…a3fa` also passed eight-target offline resolution. With lockfile `9f3acc17…56ae`, the Windows `hbb_common` library passed 103 tests with default features and 135 with WebRTC enabled, with one DNS64 test ignored in each run.

Android API 21 归档快照使用含 999 个包的锁文件，SHA-256 为 `89fd686057c18e3eacc5f121bb4a2f5edcad7ca0a871a06fe729cded63058e0e`。该快照在相同八个目标上通过离线解析，并通过 `libp2p 0.57.1` 使用 `multiaddr` 类型。后续锁文件 `d4f0a94e…aaf` 和 `39c0e686…a3fa` 也通过了八目标离线解析。使用锁文件 `9f3acc17…56ae` 时，Windows 的 `hbb_common` 库默认特性通过 103 项测试，启用 WebRTC 后通过 135 项，两轮各有 1 项 DNS64 测试被忽略。

The production address parser uses the `Multiaddr` and `Protocol` types re-exported by `libp2p 0.57.1` with default features disabled. Its four address tests passed at locks `39c0e686…a3fa` and `0758b434…1297`. The local WebSocket forks keep live frame and message limits and bounded read growth. Their MIT notices are included in the Flutter assets. [Native dependency notices](../flutter/assets/licenses/native-dependency-notices.txt)

生产地址解析器使用 `libp2p 0.57.1` 重新导出的 `Multiaddr` 和 `Protocol` 类型，并关闭默认特性。锁 `39c0e686…a3fa` 和 `0758b434…1297` 均通过四项地址测试。WebSocket 本地分支保留运行中调整帧和消息上限的能力，以及有界的接收缓冲区增长。Flutter 资源已附上 MIT 声明。[原生依赖声明](../flutter/assets/licenses/native-dependency-notices.txt)

RustViewer implements Windows input desktop detection and thread attachment in Rust using Win32. An interactive Windows test attached a worker thread to the input desktop, verified that a repeated attach kept the binding, and restored the thread's previous desktop. The source review still identifies inherited rendezvous and session protocols, VNC-derived process token selection, MediaPortal-derived installer code and the snapshots listed above. [Windows desktop implementation](../src/platform/windows/desktop.rs) · [Rendezvous protocol](../libs/hbb_common/protos/rendezvous.proto) · [Session protocol](../libs/base/protos/message.proto) · [Windows service code](../src/platform/windows.cc) · [MSI project](../res/msi/README.md)

RustViewer 使用 Rust 调用 Win32，检测输入桌面并绑定工作线程。本机 Windows 交互测试验证了工作线程切换到输入桌面、重复调用时保持绑定，以及恢复线程原桌面。来源审查仍列有继承的会合与会话协议、源自 VNC 的进程令牌选择、源自 MediaPortal 的安装器代码，以及上表中的源码快照。[Windows 桌面实现](../src/platform/windows/desktop.rs) · [会合协议](../libs/hbb_common/protos/rendezvous.proto) · [会话协议](../libs/base/protos/message.proto) · [Windows 服务代码](../src/platform/windows.cc) · [MSI 工程](../res/msi/README.md)

Windows session enumeration, username lookup and lock-state queries use the Unicode Win32 Remote Desktop Services APIs directly from Rust. A local interactive test confirmed the active console session, its username and its entry in the session picker. RDP and Citrix session selection still need interactive coverage. [Windows session implementation](../src/platform/windows/session.rs)

Windows 会话枚举、用户名查询和锁屏状态查询由 Rust 直接调用 Win32 远程桌面服务的 Unicode API。本机交互测试核对了当前控制台会话、用户名和会话选择器中的条目。RDP 与 Citrix 会话选择仍待交互验证。[Windows 会话实现](../src/platform/windows/session.rs)

## Build verification · 构建验证

### GitHub-hosted Windows x64 release · GitHub 托管 Windows x64 发行版

GitHub Actions built and tested `v1.0.0+68` at `c108382391df37f7e43283190d73b2b81a9dcd2a`. The Windows job verified 38 files in each unsigned package against its compiled Release bundle and ran `--version` from the extracted MSI, which reported `1.0.0`. The second attempt reran the publish job and reused artifact `15310557591`. It checked all four uploaded asset digests before publishing. [Windows build](https://github.com/blueokanna/RustViewer/actions/runs/46258976858/job/141334039796) · [Publish job](https://github.com/blueokanna/RustViewer/actions/runs/46258976858/job/141346458753) · [Release](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B68)

GitHub Actions 使用提交 `c108382391df37f7e43283190d73b2b81a9dcd2a` 构建并测试了 `v1.0.0+68`。Windows 任务以编译产物为基准，逐项核验两个未签名包各自的 38 个文件。解包 MSI 后运行 `--version`，输出 `1.0.0`。第二次尝试仅重跑发布任务，复用工件 `15310557591`，并在公开发行版前核对全部四项上传资产的摘要。[Windows 构建](https://github.com/blueokanna/RustViewer/actions/runs/46258976858/job/141334039796) · [发布任务](https://github.com/blueokanna/RustViewer/actions/runs/46258976858/job/141346458753) · [发行版](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B68)

The Windows build passed 500 Rust library tests with five ignored, three isolated subprocess checks and 120 Flutter tests. A separate push run at the same commit also completed compilation, testing and packaging. [Release build and tests](https://github.com/blueokanna/RustViewer/actions/runs/46258976858/job/141334039796) · [Push run](https://github.com/blueokanna/RustViewer/actions/runs/46258975622)

Windows 构建通过了 500 项 Rust 库测试，另有 5 项忽略。3 项隔离子进程检查和 120 项 Flutter 测试也通过了。同一提交的 push 运行另行通过了编译、测试和打包。[发行构建与测试](https://github.com/blueokanna/RustViewer/actions/runs/46258976858/job/141334039796) · [Push 运行](https://github.com/blueokanna/RustViewer/actions/runs/46258975622)

After publication, a separate Windows check downloaded all four assets from their public URLs. It matched their SHA-256 digests against GitHub metadata and verified the three entries in `SHA256SUMS`. It compared all 38 files in each package with the build receipt and ran `--version` from the downloaded MSI's extracted executable. The downloaded portable launcher also extracted all 38 files into an empty cache and started the bundled executable, which reported `1.0.0`. The original cache was restored after the check. Both packages reported `NotSigned`. [Checksums](https://github.com/blueokanna/RustViewer/releases/download/v1.0.0%2B68/SHA256SUMS)

发行版公开后，在 Windows 本机从公开网址下载全部四项资产，对照 GitHub 元数据核验 SHA-256，并验证了 `SHA256SUMS` 中的三项记录。两个包各自的 38 个文件均与构建报告一致。下载的 MSI 解包后再次运行了 `--version`。下载的便携启动器也在空缓存中解包了全部 38 个文件，启动后输出 `1.0.0`，核验结束后恢复了原缓存。两个包的签名状态均为 `NotSigned`。[校验值](https://github.com/blueokanna/RustViewer/releases/download/v1.0.0%2B68/SHA256SUMS)

The receipt hashes the Windows checkout of both lockfiles. The published `Cargo.lock` hash `093d3960…ef53` matches the CRLF form of the tagged source file. Its LF form hashes to `360c1478…756b`. [Package receipt](https://github.com/blueokanna/RustViewer/releases/download/v1.0.0%2B68/package-verification.json) · [Tagged Cargo.lock](https://github.com/blueokanna/RustViewer/blob/c108382391df37f7e43283190d73b2b81a9dcd2a/Cargo.lock)

验证报告记录 Windows 检出的两份锁文件的哈希。发行版 `Cargo.lock` 的哈希 `093d3960…ef53` 与标签源码的 CRLF 形式一致，LF 形式的哈希为 `360c1478…756b`。[打包验证报告](https://github.com/blueokanna/RustViewer/releases/download/v1.0.0%2B68/package-verification.json) · [标签指向的 Cargo.lock](https://github.com/blueokanna/RustViewer/blob/c108382391df37f7e43283190d73b2b81a9dcd2a/Cargo.lock)

### Current source · 当前源码

The local Windows x64 Release build passed 125 Flutter tests with its native core loaded. The keyboard layout chooser regression checks selected semantics, the pressed shape, keyboard activation and preservation of the selected layout when a change is rejected. Targeted analysis reported zero findings. [Keyboard layout test](../flutter/test/viewer_motion_test.dart)

本机 Windows x64 Release 构建加载同次编译的原生核心，通过 125 项 Flutter 测试。键盘布局选择器的回归覆盖选中语义、按压形状、键盘激活，以及切换被拒绝时保留原选项。定向静态分析结果为 0 条发现。[键盘布局测试](../flutter/test/viewer_motion_test.dart)

At lock `360c1478…756b`, the Windows x64 production-entry test obtained the QUIC share address through local IPC, exercised proxy and forced-relay policy, rejected an incorrect host identity and password, verified canonical address persistence, and checked listener release when UDP was disabled. It decoded a 1920 × 1080 VP8 desktop frame after authentication. The controller and host ran on one machine and connected over the host’s LAN address. A local TCP DNS fixture answered A and AAAA queries before the client reached the TCP login challenge. The local log is `rv-direct-native-session-crypto.log`. [Production-entry test](../src/peer_direct.rs)

使用锁 `360c1478…756b` 的 Windows x64 生产入口测试通过本机 IPC 获取 QUIC 分享地址，验证了代理和强制中继策略、错误主机身份和密码拒绝、规范地址持久化，以及禁用 UDP 后释放监听端口。认证成功后解码了 1920 × 1080 的 VP8 桌面画面。控制端和被控端运行在同一台机器上，经主机的 LAN 地址连接。客户端通过本地 TCP DNS 夹具完成 A 和 AAAA 查询，再抵达 TCP 登录入口。本机日志为 `rv-direct-native-session-crypto.log`。[生产入口测试](../src/peer_direct.rs)

The Windows x64 Debug bundle built with `flutter,hwcodec,vram` passed 116 Flutter tests and an independent native HTTP concurrency test. Flutter analysis reported zero errors, 19 warnings and 260 informational findings. The core SHA-256 is `ca94852e75e1e3c6e6da3ab8284589bce20d8e01075b2f15efcb48e40cb764d7`, and the virtual display library SHA-256 is `76f8045852d8865f85e174fdc4260a52cb17c679d38157e8c91ce1c069a03393`. The native link reported mixed C runtime warnings. The local bundle and working-tree hash manifests are under `rv-direct-windows-evidence-c46969e2`.

使用 `flutter,hwcodec,vram` 构建的 Windows x64 Debug 包通过 116 项 Flutter 测试和独立的原生 HTTP 并发测试。Flutter 静态分析报告 0 条错误、19 条警告和 260 条提示。核心的 SHA-256 为 `ca94852e75e1e3c6e6da3ab8284589bce20d8e01075b2f15efcb48e40cb764d7`，虚拟显示库的 SHA-256 为 `76f8045852d8865f85e174fdc4260a52cb17c679d38157e8c91ce1c069a03393`。原生链接报告了混用 C 运行库的警告。本机工件和工作树哈希清单位于 `rv-direct-windows-evidence-c46969e2`。

The Windows x64 serial regression at lock `360c1478…756b` passed 511 Rust tests with five ignored. It combined `rustviewer/flutter, rustviewer/hwcodec, rustviewer/vram, hbb_common/webrtc`. Rustls now initializes a default provider before WebRTC and shared TLS configuration so DTLS can start with both the `ring` and `aws-lc-rs` features present. The suite includes an authenticated local TURN fixture. Both WebRTC peers used relay-only ICE and exchanged data. The STUN URL was checked through the application’s configured server list. The logs are `rv-direct-rust-regression-turn.log` and `rv-direct-native-session-crypto.log`. [TLS initialization](../libs/hbb_common/src/verifier.rs) · [TURN test](../libs/hbb_common/src/webrtc.rs)

锁 `360c1478…756b` 的 Windows x64 串行回归通过 511 项 Rust 测试，5 项忽略，组合启用了 `rustviewer/flutter, rustviewer/hwcodec, rustviewer/vram, hbb_common/webrtc`。Rustls 在初始化 WebRTC 和共享 TLS 配置之前设置默认加密提供程序，使 DTLS 在同时启用 `ring` 与 `aws-lc-rs` 的构建中可以启动。套件中的本地 TURN 夹具验证了认证，两端以仅中继的 ICE 策略交换数据，并通过应用的配置读取核验 STUN 地址。日志为 `rv-direct-rust-regression-turn.log` 和 `rv-direct-native-session-crypto.log`。[TLS 初始化](../libs/hbb_common/src/verifier.rs) · [TURN 测试](../libs/hbb_common/src/webrtc.rs)

The Windows x64 `1.0.0+68-direct-quic-controls-360c1478` archive was built with `flutter` through `flutter build windows --release --no-pub`. Before and after the build, the recorded 2,188 source inputs and 380 native inputs produced manifest SHA-256 `5b3bd3385c9de9ebc1c17bedcbbee1d97f588940467679d227720c9ca0a63ca4f`. All 117 Flutter tests passed with the Release core available. The administratively extracted MSI and the portable executable's embedded payload each matched all 38 staged Release files. Both packages are unsigned. WiX reported ICE60, ICE61 and ICE84 warnings.

Windows x64 的 `1.0.0+68-direct-quic-controls-360c1478` 归档启用 `flutter`，通过 `flutter build windows --release --no-pub` 构建。构建前后均记录 2,188 项源码输入和 380 项原生输入，清单的 SHA-256 同为 `5b3bd3385c9de9ebc1c17bedcbbee1d97f588940467679d227720c9ca0a63ca4f`。测试以 Release 核心运行，117 项 Flutter 测试均通过。MSI 管理解包和便携 EXE 内嵌载荷各与 Release 暂存目录的 38 个文件逐项匹配。两份包均未签名。WiX 报告 ICE60、ICE61 和 ICE84 警告。

| Windows x64 artifact · Windows x64 产物 | SHA-256 |
| --- | --- |
| [MSI](../flutter/build/windows/x64/1.0.0+68-direct-quic-controls-360c1478/rustviewer-1.0.0-x64.msi) | `9d177ff5c494d362e31d27141199a728c63514b5ff8a3a28a584b3c9eca7cf99` |
| [Portable EXE · 便携 EXE](../flutter/build/windows/x64/1.0.0+68-direct-quic-controls-360c1478/rustviewer-1.0.0-portable.exe) | `c4da2563ad03003c1260ddf04d1a23971bb12db7cfc6157b280e83e1cb66876c` |
| [Payload verification · 载荷核验](../flutter/build/windows/x64/1.0.0+68-direct-quic-controls-360c1478/package-verification.json) | `7fb91dd8cee27e7369ba7fc8e98a679d7628802de9756eedc9b3114d76bbddb1` |

The subsequent Windows x64 archive `1.0.0+68-direct-quic-material-controls-360c1478` includes the mobile Material 3 segmented controls, narrow contact menu and connection-field keyboard changes. The lockfile drops `pull_down_button` and `toggle_switch`. The Flutter compatibility font maps `Icons.check` (`E156`) to the Rounded check outline (`E668`). The Release font subset retains all four variation axes. The five edited Dart files passed targeted analysis with zero errors, four warnings and six informational findings. The Release core was available for all 117 passing Flutter tests.

后续 Windows x64 归档 `1.0.0+68-direct-quic-material-controls-360c1478` 包含移动端 Material 3 分段控件、窄屏联系人菜单及连接输入框键盘修正。Flutter 锁文件移除了 `pull_down_button` 和 `toggle_switch`。Flutter 兼容字体将 `Icons.check`（`E156`）映射到 Rounded 勾选轮廓（`E668`），Release 裁剪后保留全部四个可变轴。五个改动的 Dart 文件通过定向静态分析，报告 0 条错误、4 条警告和 6 条提示。使用 Release 核心的 117 项 Flutter 测试均通过。

The archive contains the output of `flutter build windows --release --no-pub` recorded with `RUSTVIEWER_CARGO_FEATURES=flutter` and locked offline Cargo resolution. The before and after manifests cover 2,188 source inputs and 380 native inputs. Both unsigned packages matched all 38 staged Release files. The WiX build reported ICE60, ICE61 and ICE84. `package-verification.json` lists the SHA-256 of each payload file.

归档记录了 `flutter build windows --release --no-pub` 的产物。构建设定 `RUSTVIEWER_CARGO_FEATURES=flutter`，Cargo 使用锁定离线解析。构建前后清单覆盖 2,188 项源码输入和 380 项原生输入。两份未签名封包与 Release 暂存目录的 38 个文件逐项匹配。WiX 报告 ICE60、ICE61 和 ICE84。`package-verification.json` 列出每个载荷文件的 SHA-256。

| Archive file · 归档文件 | SHA-256 |
| --- | --- |
| `rustviewer-1.0.0-x64.msi` | `a4c9981b98a65bb686ecbd2f51db96f0a087f5a0d33e42d3e1f0ea5e205b41de` |
| `rustviewer-1.0.0-portable.exe` | `5ae053ce6d4255768475a4eb97cbeb35a1e242e3e17b7ef3bf8835e452b202a3` |
| `package-verification.json` | `5c53e0d3bf2aea8adc517743aeccd21bf49a0248b67cdda10caa693b250366e8` |
| `release-inputs-before.json` and `release-inputs-after.json` | `2b3dffcd1a4ea8f7774c00b92404b4b877b4728bfad68ebbffe96bc79ccec722` |
| `package-inputs.json` | `4be30a7db2bd41ecb5ed7859f9532f0207b8a5a7e2e06526c487818bdb996258` |
| `librustviewer.dll` | `60b42590f08e5dc8d5b92a8e7f7af541a9e1d38cc62bd3a79501f438ae1207fa` |
| `data/app.so` | `4df65d957ed16ec8c6d6bc97be26aa0fd1438010def570bc37ef6ae5a7238d98` |

To repeat payload verification, stage the Release bundle as `dist`, extract the MSI with `msiexec /a` into `msi-extracted`, and run the archived `verify.py` in the staging directory with Python 3.10 and Brotli 1.2.1. The verifier reads the portable packer's `data.bin` and checks that the EXE embeds it exactly once. It compares all decompressed files and all MSI application files to `dist`. The archived packaging script stages the MSI and produces `data.bin` from the same bundle. WiX and the portable packer write build metadata, so the manifest comparison uses the staged payload and the SHA-256 of the distributed artifacts.

复验载荷时，将 Release 文件暂存为 `dist`，用 `msiexec /a` 将 MSI 管理解包到 `msi-extracted`，再用 Python 3.10 和 Brotli 1.2.1 运行暂存目录中的归档脚本 `verify.py`。脚本读取便携打包器生成的 `data.bin`，检查 EXE 恰好内嵌一份，并将所有解压文件和 MSI 应用文件逐项与 `dist` 对照。归档的打包脚本使用同一批 Release 文件打包 MSI 和生成 `data.bin`。WiX 和便携打包器会写入构建元数据，因此复验使用暂存载荷清单及实际分发文件的 SHA-256。

The Windows x64 archive `1.0.0+68-direct-quic-expressive-menus-360c1478` updates the share and connection action menus to the Expressive vertical menu shapes. The widget test exercises pointer hover, directional focus traversal and pointer press. All 118 Flutter tests passed. Targeted analysis found no issues in the four edited Dart files. The native HTTP same-URL concurrency test passed separately using the extracted MSI core.

Windows x64 归档 `1.0.0+68-direct-quic-expressive-menus-360c1478` 将分享菜单和连接操作菜单改成 Expressive 纵向菜单形状。控件测试覆盖鼠标悬停、方向键焦点移动和鼠标按下。118 项 Flutter 测试全部通过，四个改动的 Dart 文件定向分析通过。原生 HTTP 同 URL 并发测试使用从 MSI 解包的核心单独通过。

Build inputs matched before and after the Release build. The unsigned MSI and portable executable each matched all 38 payload files. WiX reported ICE60, ICE61 and ICE84.

Release 构建前后的输入清单一致。未签名 MSI 和便携 EXE 均与全部 38 个载荷文件匹配。WiX 报告 ICE60、ICE61 和 ICE84。

| Archive file · 归档文件 | SHA-256 |
| --- | --- |
| `rustviewer-1.0.0-x64.msi` | `78f97acf5d5c47e1e795861db78c9cd9d7efcfcaec8720e489b68163f3b83e53` |
| `rustviewer-1.0.0-portable.exe` | `0b4d3d6afbe67a0837bb844cdb1d6006bf34e5ff302e7417ccd1d1e3fadac73c` |
| `package-verification.json` | `a05a9b90514a4b2eaac5f6cf6a202b3dccafa40c58dd8f2f5c45a78a23ea6899` |
| `release-inputs-before.json` and `release-inputs-after.json` | `bd55eee40a5790adcd257a3834c96a9e7080298f1751c8ed2edfefd0c0b79639` |
| `package-inputs.json` | `b32121fbe2f2791f71988b108b02c49dd9d42aa25911377e79ca656b692163cc` |
| `librustviewer.dll` | `60b42590f08e5dc8d5b92a8e7f7af541a9e1d38cc62bd3a79501f438ae1207fa` |
| `data/app.so` | `30b071129fcec310a03aed80b9bcfeaf7bad0cc36158a5b57dae073f592bcf12` |

The extracted MSI copied the `RV1:` invitation and an address matching the live QUIC listener. Both the connection button and Enter opened the address, accepted the password through the dialog and started the native VP8 handler. An incorrect password showed the retry dialog. The QUIC session rendered all four host marker colors, with 27,997, 26,327, 28,000 and 28,000 matching pixels in the window sample. The loopback fixture observed one relay pairing and peer key exchange for each of two runs. The forced route used relay immediately. The fallback run attempted the non-listening TCP candidate before requesting a relay. Both started the native VP8 handler. The archive includes the PowerShell GUI probes, cropped screenshots and both Python route receipts in `msi-loopback-relay-verified`.

解包 MSI 复制了 `RV1:` 邀请及与活动 QUIC 监听器匹配的地址。连接按钮和回车均打开该地址，通过弹窗完成密码认证并启动原生 VP8 处理器。错密时显示重试弹窗。QUIC 会话窗口采样检测到宿主的四种色标，匹配像素分别为 27,997、26,327、28,000 和 28,000。本地回环夹具在两轮复测中各记录一次中继配对和对端密钥交换。强制路径直接使用中继，自动回退先尝试无监听的 TCP 候选，再请求中继。两轮均启动了原生 VP8 处理器。归档包含 PowerShell 界面探针、裁剪截图及 `msi-loopback-relay-verified` 内的两份 Python 路由记录。

The Windows x64 archive `1.0.0+68-direct-quic-menu-focus-360c1478` also gives the share and connection action menus keyboard focus on their first enabled item and returns focus to the trigger on Escape. The widget test starts at the trigger and checks Enter, direction keys, Escape, pointer hover and pointer press. The extracted MSI share menu returned to its trigger on Escape, reopened on Enter and selected QUIC with Down and Enter. The copied address matched the active listener. All 118 Flutter tests passed, targeted analysis found no issues in the four checked Dart files, and the extracted MSI core passed the same-URL HTTP concurrency test.

Windows x64 归档 `1.0.0+68-direct-quic-menu-focus-360c1478` 还为分享菜单和连接操作菜单增加了键盘焦点。打开后焦点落在首个可用项，按 Escape 返回触发按钮。控件测试从触发按钮开始，覆盖 Enter、方向键、Escape、悬停及按下。解包 MSI 的分享菜单经 Escape 返回按钮，再经 Enter 打开，并用向下方向键和 Enter 选中 QUIC。复制的地址与活动监听器匹配。118 项 Flutter 测试全部通过，四个 Dart 文件定向分析无问题。解包 MSI 的核心单独通过同 URL HTTP 并发测试。

The same extracted MSI passed the share menu hover check and authenticated direct QUIC sessions opened with both Enter and the connection button. An incorrect password opened the retry dialog. The authenticated session window contained all four host marker colors, with 28,000, 26,326, 28,000 and 28,001 matching pixels. The forced-relay fixture recorded seven events. The automatic fallback fixture recorded nine, including the attempt to connect to the non-listening TCP candidate before relay pairing. Both runs recorded peer key exchange and initialization of the VP8 handler. The archive includes the GUI probes, screenshots, HTTP test log, fixture scripts and route logs.

同一解包 MSI 通过了分享菜单悬停检查，并分别用回车和连接按钮建立通过认证的 QUIC 直连会话。错密时打开重试弹窗。认证后的会话窗口显示四种宿主色标，匹配像素分别为 28,000、26,326、28,000 和 28,001。强制中继夹具记录七个事件，自动回退夹具记录九个事件，其中包括中继配对前尝试拨号无监听的 TCP 候选。两轮日志均记录了对端密钥交换和 VP8 处理器初始化。归档包含界面探针、截图、HTTP 测试日志、夹具脚本及路由日志。

This build used the same native core as the preceding archive. The build input manifests matched before and after Release compilation. The MSI and portable executable are unsigned, and each matched all 38 staged application files. The first MSI attempt stopped at the missing WiX NuGet restore. Running MSBuild with `/t:Restore /p:Configuration=Release /p:Platform=x64` on `res/msi/Package/Package.wixproj` restored it and the resumed packaging passed. The archive includes both packaging logs and the restore log. WiX reported ICE60, ICE61 and ICE84.

此版使用与上一归档相同的原生核心。Release 编译前后的输入清单一致。MSI 和便携 EXE 均未签名，分别与暂存的 38 个应用文件逐项一致。首次 MSI 打包因缺少 WiX NuGet 还原而停止。对 `res/msi/Package/Package.wixproj` 运行 MSBuild 的 `/t:Restore /p:Configuration=Release /p:Platform=x64` 后续跑成功。归档包括两次打包日志及还原日志。WiX 报告 ICE60、ICE61 和 ICE84。

| Archive file · 归档文件 | SHA-256 |
| --- | --- |
| `rustviewer-1.0.0-x64.msi` | `b8e7fcc7bc33b97fc4fcd2a9a4053dd450a803c4d1295a88f2e85c5218b27f4b` |
| `rustviewer-1.0.0-portable.exe` | `23777620f17f4609c3bc9e6141d9ff3a3b21109b874d01bcacc19a0620cbd3af` |
| `package-verification.json` | `b0ce613ff7313bf94b453024fd7c7078b6036a5f112ce699d28503265007f654` |
| `release-inputs-before.json` and `release-inputs-after.json` | `e9019bb53439815c9f107a3f66607c146c5b977c1574111184c66a135d30a92e` |
| `package-inputs.json` | `f89ed4065804cd14a8cc448e1e40e33a38c31f8c99225c7d3cfebbc14cf88dfd` |
| `librustviewer.dll` | `60b42590f08e5dc8d5b92a8e7f7af541a9e1d38cc62bd3a79501f438ae1207fa` |
| `data/app.so` | `03c9faec19f9c3abe327f526de54be9f30c342c5791b17c84a6af006e2c5583e` |
| `msi-menu-keyboard/share-menu-keyboard-second.png` | `9e69267917dfb3217c77ad3ad0c2c4e3027c96c1dc2ae158b68f24821a30f78b` |
| `msi-visible-marker/share-remote-marker.png` | `0cc1d67c118f93ce335af421987156158b05f92298d59ecea1a591bcfb36d590` |
| `msi-loopback-relay-verified/forced-relay.json` | `21b8543c699163d7b3f098186c7416e14af541c83ec360b65bf93ddeb34bd02e` |
| `msi-loopback-relay-verified/automatic-fallback.json` | `1b6d076cf5dde48e8304dd746d80fd77b724c2995a2b6f388f9d5f80cabc268d` |

### Shared menus and remote display toolbar · 共享菜单与远程显示工具栏

The Windows x64 archive `1.0.0+68-direct-quic-shared-menus-360c1478` applies a 16 dp container with 4 dp padding to route menus, popup buttons and pointer overlays. The first and last rows have 12 dp outside corners and 4 dp inside corners. Widget tests exercise the clipping and accessibility menu role. The extracted MSI passed all 119 Flutter tests, share-menu keyboard selection and same-host LAN QUIC video. The sampled window contained 28,000, 26,324, 28,000 and 28,000 pixels matching the four marker colors. Local forced relay and automatic fallback recorded seven and nine route events, including the authenticated key exchange and VP8 handler setup on both routes.

Windows x64 归档 `1.0.0+68-direct-quic-shared-menus-360c1478` 为路由菜单、弹出菜单按钮和指针弹层统一使用 16 dp 容器圆角和 4 dp 内边距，首尾项采用 12 dp 外侧圆角和 4 dp 内侧圆角。控件测试覆盖圆角裁剪和菜单的无障碍语义。使用解包 MSI 的核心通过了全部 119 项 Flutter 测试。实际窗口通过了分享菜单键盘选择及同机 LAN 地址 QUIC 画面检查，四种色标分别匹配 28,000、26,324、28,000 和 28,000 个像素。本地强制中继和自动回退分别记录七个和九个路由事件，两条路径均完成认证密钥交换并启动 VP8 处理器。

The same archive replaces the Windows input library's copied virtual-key table with Win32 bindings. All 79 named key variants retained their virtual-key values, and all five `enigo` library tests passed. WiX reported ICE60, ICE61 and ICE84. The unsigned MSI and portable executable each matched all 38 staging files.

同一归档使用 Win32 绑定替换了 Windows 输入库中复制的虚拟键值表。79 个具名键位的虚拟键值全部一致，`enigo` 的五项库测试全部通过。WiX 报告 ICE60、ICE61 和 ICE84。未签名 MSI 和便携 EXE 各自与全部 38 个暂存文件逐项匹配。

| Archive file · 归档文件 | SHA-256 |
| --- | --- |
| `rustviewer-1.0.0-x64.msi` | `9a2262c447a7f2f9c00570d3c08dfb44a32b57ea8834785b65b0236de3cf1d1f` |
| `rustviewer-1.0.0-portable.exe` | `d0626a8fa924e92a4ac9a01f0ba6d2eaa25ab580a4b43109735ed9055107d1da` |
| `release-inputs-before.json` and `release-inputs-after.json` | `168043dcfbc51dc5ecb13dd485d55f3b1480997a1d6df990f6fae11d06b74ac2` |
| `librustviewer.dll` | `08046403fd15f2cbe60a36520a04772a2770f59d4d782f83601e284e88fd5a65` |
| `msi-visible-marker/share-remote-marker.png` | `3b696e1e6b2a63a76616dcda6380a52cd1c3494f0d6710a584ca2d6b70217d42` |
| `msi-loopback-relay-verified/forced-relay.json` | `5ef0ad33ff145356fabde2171e71156848698c3ebc7d1c0ee9512baa97cd4e95` |
| `msi-loopback-relay-verified/automatic-fallback.json` | `35ac5f6a910fb81e6123a0d66044dda1696983713dc13be24b92b6e426f24f70` |

The local `1.0.0+68-direct-quic-toolbar-edges-360c1478` build assigns the outer corners of Display Settings to its first and last visible controls when window adjustment and privacy controls are conditionally shown. The extracted MSI opened Display Settings in an authenticated QUIC session. Down moved focus, Right opened the Image Quality submenu, and Down moved its focus to the second item. Escape closed the menus. The archive records the two cropped submenu captures and the pixel samples that distinguish their focus states. All 119 Flutter tests passed with the extracted core, including the submenu widget test for pointer and keyboard input. Targeted analysis of the two edited toolbar and theme files reported four informational findings.

本地 `1.0.0+68-direct-quic-toolbar-edges-360c1478` 构建将显示设置菜单的外侧圆角分配给首尾可见控件，涵盖窗口调整和隐私控件按条件出现的情况。解包 MSI 在已认证的 QUIC 会话中打开了显示设置。按下方向键移动焦点，按右方向键打开画质子菜单，再按下方向键将子菜单焦点移到第二项。Escape 关闭菜单。归档记录了两张子菜单裁剪截图及区分焦点状态的像素采样。使用解包核心的 119 项 Flutter 测试全部通过，其中包含侧向子菜单的指针与键盘控件测试。工具栏与主题两个文件的定向分析报告四条提示。

A follow-up on the same extracted MSI reopened Display Settings before hovering each row. The first row, Original Size, changed 2,729 pixels in the menu crop. The last row, Show Quality Monitor, changed 2,588. The captured state layers retain the larger upper corners on the first row and the larger lower corners on the last. This was a same-machine Windows QUIC session.

在同一解包 MSI 上逐项重新打开显示设置后，首项“原始尺寸”的悬停截图有 2,729 个菜单采样像素变化，末项“显示质量监测”有 2,588 个像素变化。高亮保留首项较大的上角和末项较大的下角。本次使用 Windows 同机 QUIC 会话。

In the same build, the extracted MSI showed the wrong-password dialog for an incorrect QUIC password. Enter in the connection field opened a loopback QUIC session, and the decoded desktop contained 28,036, 26,302, 28,010 and 28,000 pixels matching the four marker colors. The loopback forced-relay and automatic-fallback fixtures recorded seven and nine route events, respectively, and each started a VP8 handler.

同一构建的解包 MSI 对错误的 QUIC 密码显示了错密弹窗。在连接框按 Enter 打开回环 QUIC 会话后，解码桌面中四种色标分别匹配 28,036、26,302、28,010 和 28,000 个像素。回环强制中继和自动回退夹具分别记录七个和九个路由事件，两者均启动 VP8 处理器。

The build recorded identical hashes before and after for 2,187 source and 380 native inputs. The source ZIP was checked entry by entry against the source manifest. The unsigned MSI extraction and portable executable payload each matched all 38 Release staging files. WiX reported ICE60, ICE61 and ICE84. [Local archive checksums](../flutter/build/windows/x64/1.0.0+68-direct-quic-toolbar-edges-360c1478/SHA256SUMS)

构建前后核对的 2,187 项源码输入和 380 项原生输入哈希一致，源码 ZIP 按源码清单逐项核验。未签名 MSI 的解包文件和便携 EXE 的载荷均与全部 38 项 Release 暂存文件匹配。WiX 报告 ICE60、ICE61 和 ICE84。[本地归档校验清单](../flutter/build/windows/x64/1.0.0+68-direct-quic-toolbar-edges-360c1478/SHA256SUMS)

| Archive file · 归档文件 | SHA-256 |
| --- | --- |
| `rustviewer-1.0.0-x64.msi` | `e7ff1b6720880648c6632e1dba0c7deb971f3ea0c7dcc4c90d4a6ca90d00be8f` |
| `rustviewer-1.0.0-portable.exe` | `dc4c15f835376a49dcc9dd0d5829bba63f04a22e6ed5006adce76b92c7fd0cd2` |
| `release-source.zip` | `c90fbdcf4d9fec15bc0bc50edb1aad172fb2addcaaf15394aa80367c7211ca9b` |
| `release-inputs-before.json` and `release-inputs-after.json` | `3aba931122e01ad63b6500f7382403ae1baaf6feae2ecc5ccc77c60b7983881b` |
| `package-verification.json` | `285ca4ac1754269c24dd4a94ba75790ea92a82fdc19409c0d57772fb6eb418aa` |
| `msi-toolbar-display/toolbar-menu.png` | `c73865eb65cc778446e9a48cfb87ebf6f7ccd99128387f07db0c32e6676b2c4c` |
| `msi-toolbar-display/quality-keyboard/focus-pixels.json` | `95938c424be8b07b7373c67c64ca040bab2583f045d8f377f943ffbc04c23b58` |
| `msi-visible-marker/share-remote-marker.png` | `13b108a163d60bb548a9664219605ff64b02d9422fbbc3e3f1881db85d9119ae` |
| `msi-wrong-password/share-wrong-password.png` | `2273b4f8208bb5e6f567b19db916ff68d87b9513173bd8a489b7568fd226319d` |
| `msi-loopback-relay-verified/forced-relay.json` | `87d4804d2448e124514b79c0df44bc4811157074da40867f26eb0ea7e2b79c57` |
| `msi-loopback-relay-verified/automatic-fallback.json` | `b040267bf1c5fc34f3b74792fb35deede937f3a4800597f90401c1e0ab845384` |

The subsequent mobile service warning uses the shared Expressive dialog theme and honors reduced motion. A 320 × 360 Flutter widget test verifies the rounded dialog surface, warning text scrolling, the 12-second confirmation gate and the preference write after consent. The working-tree suite passed all 120 Flutter tests with the Windows archive's native core available. The dialog test uses a mock service and FFI. Android runtime verification is pending. [Widget test](../flutter/test/scam_warning_dialog_test.dart)

后续移动端服务警告弹窗使用共享的 Expressive 对话框主题，并遵循减少动态效果设置。320 × 360 的 Flutter 控件测试核对了弹窗圆角、警告文案滚动、12 秒确认门槛，以及同意后写入偏好设置。工作树使用该 Windows 归档的原生核心通过全部 120 项 Flutter 测试。该弹窗测试使用模拟服务和 FFI，Android 运行验证待完成。[控件测试](../flutter/test/scam_warning_dialog_test.dart)

A Git index export with the `libs/hbb_common` source migration at lock `0758b434…1297` contained all 42 Cargo manifests. It resolved the locked Windows x64, Linux x86_64, Android ARM64 and Android x86_64 trees offline using the local shared source.

使用锁 `0758b434…1297` 并纳入 `libs/hbb_common` 源码迁移的 Git 索引导出包含全部 42 份 Cargo 清单。Windows x64、Linux x86_64、Android ARM64 和 Android x86_64 均使用该本地目录通过锁定离线解析。

An export of the Git index with the current working-tree changes applied contained the same 42 manifests and 31 ordinary `hbb_common` files. The four target graphs resolved again at lock `021ca8df…d986` without a submodule checkout. The local export path is recorded in `rv-expressive-index-current.txt`.

将当前工作树的改动应用到 Git 索引导出后，源码仍包含 42 份 Cargo 清单及 31 份 `hbb_common` 普通文件。四个目标的依赖图均使用锁 `021ca8df…d986` 再次完成离线解析，无需检出子模块。本机导出路径记录在 `rv-expressive-index-current.txt`。

Commit `17c83d8` tracks the 31 shared files as regular Git entries. Each matches the verified export after line-ending normalization. The migration patch applied cleanly to separate indexes loaded from `a68e3f3` and `b48404f` before application to the workspace index. The local patch is `rv-hbb-common-migration-eubms9gi/hbb-common-source-migration.patch`, SHA-256 `6006741bfea656dab00d6707a18f3eee55ad506c980fdcb1c41d29e25892d732`.

提交 `17c83d8` 将 31 份共享文件作为普通 Git 条目跟踪。统一换行符后，每份文件均与已验证的导出一致。迁移补丁在分别从 `a68e3f3` 和 `b48404f` 初始化的独立索引中通过应用验证，随后应用到工作区索引。本机补丁为 `rv-hbb-common-migration-eubms9gi/hbb-common-source-migration.patch`，SHA-256 为 `6006741bfea656dab00d6707a18f3eee55ad506c980fdcb1c41d29e25892d732`。

At lock `0758b434…1297`, the normal Windows x64 CMake entry point rebuilt the Rust core and virtual display library. The rebuilt Flutter Debug bundle opened a responsive window, loaded the core with SHA-256 `9d953e9b2e3037daf4578fbb1f89d644b02626dc0a8f5f1863843bfd7e171d48`, and opened an authenticated TCP session with the four-color VP8 fixture. The packaged dependency notices matched the source asset. The local launch and session receipts are `rv-expressive-windows-0758b434/verified-launch.json` and `rv-expressive-windows-0758b434/verified-session/verification.json`.

锁 `0758b434…1297` 通过常规 Windows x64 CMake 入口重新构建了 Rust 核心和虚拟显示库。重新构建的 Flutter Debug 应用打开可响应的窗口，加载 SHA-256 为 `9d953e9b2e3037daf4578fbb1f89d644b02626dc0a8f5f1863843bfd7e171d48` 的核心，并通过 TCP 完成认证，显示四色 VP8 测试画面。包内依赖声明与源码一致。本机启动和会话记录为 `rv-expressive-windows-0758b434/verified-launch.json` 及 `rv-expressive-windows-0758b434/verified-session/verification.json`。

The same Windows core passed all 115 Flutter tests and the separate native-backed HTTP concurrency test. The Rust suites passed 336 core tests, 135 shared-library tests, four address tests and ten portable packer tests, with five ignored. Flutter analysis found zero errors, 19 warnings and 273 informational findings. The logs in `rv-expressive-windows-0758b434` are `flutter-tests.log`, `http-ffi.log`, `tests.log`, `packer.log` and `flutter-analyze.log`.

使用同一 Windows 核心，通过全部 115 项 Flutter 测试及独立的原生 HTTP 并发测试。Rust 套件通过 336 项核心测试、135 项共享库测试、4 项地址测试和 10 项便携打包器测试，另有 5 项忽略。Flutter 静态分析报告 0 条错误、19 条警告和 273 条提示。`rv-expressive-windows-0758b434` 下的日志为 `flutter-tests.log`、`http-ffi.log`、`tests.log`、`packer.log` 和 `flutter-analyze.log`。

The Windows x64 Debug core and virtual display library at lock `39c0e686…a3fa` built through the normal CMake entry point. The Debug runner launched with the rebuilt libraries and verified the loaded core SHA-256 `13045b79f87beed255a1f452118dab9c9eb80ae1783bb6e89cf2aa05eabc2918`. It authenticated over loopback TCP and displayed all four colors of the VP8 fixture. The local launch and session receipts are `rv-expressive-libp2p-windows/launch.json` and `rv-expressive-libp2p-windows/session/verification.json`.

锁 `39c0e686…a3fa` 的 Windows x64 Debug 核心和虚拟显示库通过常规 CMake 入口构建。Debug 应用使用重新构建的库启动，并校验加载的核心 SHA-256 为 `13045b79f87beed255a1f452118dab9c9eb80ae1783bb6e89cf2aa05eabc2918`。应用通过本机 TCP 完成认证，并呈现 VP8 测试画面的四种参考颜色。本机启动和会话记录为 `rv-expressive-libp2p-windows/launch.json` 及 `rv-expressive-libp2p-windows/session/verification.json`。

With the rebuilt Windows core, the Flutter suite passed 115 tests and the separate native-backed HTTP concurrency test passed. The logs are `rv-expressive-libp2p-windows/flutter-tests.log` and `rv-expressive-libp2p-windows/http-ffi.log`.

使用重新构建的 Windows 核心，Flutter 测试套件通过 115 项，独立的原生 HTTP 并发测试也通过。日志为 `rv-expressive-libp2p-windows/flutter-tests.log` 和 `rv-expressive-libp2p-windows/http-ffi.log`。

The Windows x64 Debug bundle built at lock `4b2a6937…9ba9` used Rust 1.99.1 and Flutter 3.47.9. The normal CMake core build and a locked Flutter build in an isolated source copy produced a bundle that opened a responsive RustViewer window with `--no-server`. The loaded `librustviewer.dll` matched the built core, SHA-256 `c1d32adb42061409778f97bc2316df5bab762880066b65e9aa810ea86d1373a6`. The packaged dependency notices, including the WebSocket MIT notices, matched the source file. The local launch receipt is `rv-expressive-final-launch.json`.

锁 `4b2a6937…9ba9` 的 Windows x64 Debug 使用 Rust 1.99.1 与 Flutter 3.47.9 构建。通过常规 CMake 入口构建核心，并在独立源码副本中使用锁定的 Flutter 依赖构建应用。应用以 `--no-server` 启动并显示可响应的 RustViewer 窗口。进程加载的 `librustviewer.dll` 与本轮编译输出一致，SHA-256 为 `c1d32adb42061409778f97bc2316df5bab762880066b65e9aa810ea86d1373a6`。包内的依赖许可声明包含 WebSocket MIT 声明，并与源码文件一致。本机启动验收记录为 `rv-expressive-final-launch.json`。

The same bundle authenticated to a loopback peer over direct TCP. The session screenshot showed the desktop toolbar and all four reference colors from the peer's VP8 test video. The local evidence is in `rv-expressive-final-session/verification.json` and `direct-session.png`.

同一构建通过 TCP 直连完成本机对端认证。会话截图显示桌面工具栏，并呈现对端 VP8 测试画面的四种参考颜色。本机验收证据位于 `rv-expressive-final-session/verification.json` 和同目录的 `direct-session.png`。

Flutter Rust Bridge 2.13.0 regenerated the Rust bridge and five Dart bridge files in an isolated copy. The SHA-256 of each regenerated file matched the working tree. Android resources compiled with AAPT2, both Android build scripts passed `bash -n`, and all 18 iOS asset catalog images decoded and matched the dimensions declared in the catalog where provided.

Flutter Rust Bridge 2.13.0 在独立源码副本中重新生成了 Rust 桥接文件和五份 Dart 桥接文件。重新生成的各文件 SHA-256 均与工作树一致。Android 资源通过 AAPT2 编译，两份 Android 构建脚本均通过 `bash -n`。iOS 资源目录中的 18 张图片均可解码，其中声明了尺寸的图片也通过尺寸校验。

The bundled Material Symbols Rounded font contains all 166 distinct codepoints declared in `viewer_symbols.dart`. Its variation table includes fill, weight, optical size and grade. All three Android Release APKs at lock `021ca8df…d986` retain the four axes after icon tree shaking. [Icon declarations](../flutter/lib/common/viewer_symbols.dart) · [Bundled font](../flutter/assets/symbols/MaterialSymbolsRounded.ttf)

包内 Material Symbols Rounded 字体覆盖 `viewer_symbols.dart` 声明的全部 166 个不同码位。其可变字体表包含填充、字重、光学尺寸和笔画粗细四个轴。锁 `021ca8df…d986` 的三个 Android Release APK 在裁剪未使用图标后均保留四个轴。[图标声明](../flutter/lib/common/viewer_symbols.dart) · [包内字体](../flutter/assets/symbols/MaterialSymbolsRounded.ttf)

The Windows x64 working tree at lock `39c0e686…a3fa` passed `cargo check --lib --locked --offline -p rustviewer --features flutter,hwcodec,vram` with 165 RustViewer library warnings. With WebRTC enabled and unit-test file I/O directed to a temporary configuration directory, `hbb_common` passed 135 tests serially and with eight test threads. Both runs ignored one DNS64 test. The logs under `rv-api21-recovery` are `windows-restored-libp2p-production.log`, `windows-isolated-config-common-webrtc-tests.log` and `windows-isolated-config-common-webrtc-parallel.log`.

Windows x64 工作树使用锁 `39c0e686…a3fa` 通过 `cargo check --lib --locked --offline -p rustviewer --features flutter,hwcodec,vram`，并报告 165 条 RustViewer 库警告。启用 WebRTC、将单元测试文件读写指向临时配置目录后，`hbb_common` 串行和八线程运行均通过 135 项测试，各忽略 1 项 DNS64 测试。日志位于 `rv-api21-recovery` 下的 `windows-restored-libp2p-production.log`、`windows-isolated-config-common-webrtc-tests.log` 和 `windows-isolated-config-common-webrtc-parallel.log`。

The Windows x64 production check with `flutter,hwcodec,vram` also passed at lock `0758b434…1297`, with 165 RustViewer library warnings. The eight-thread WebRTC-enabled `hbb_common` run passed 135 tests, ignored one DNS64 test and left the user configuration hash unchanged. The lock uses `dirs 7.0.0`, `tao 0.38.0` and `tray-icon 0.27.0`. The Tao and tray-icon license files match the earlier versions byte for byte. Logs under `rv-api21-recovery` are `windows-production-0758b434.log` and `windows-a68e3f3-common-webrtc-tests.log`.

锁 `0758b434…1297` 同样通过 Windows x64 的 `flutter,hwcodec,vram` 生产特性检查，并报告 165 条 RustViewer 库警告。启用 WebRTC 的 `hbb_common` 八线程测试通过 135 项，忽略 1 项 DNS64 测试，用户配置哈希一致。该锁使用 `dirs 7.0.0`、`tao 0.38.0` 和 `tray-icon 0.27.0`，Tao 与 tray-icon 的许可文件和早期版本逐字节一致。日志位于 `rv-api21-recovery` 下的 `windows-production-0758b434.log` 和 `windows-a68e3f3-common-webrtc-tests.log`。

The working tree at lock `021ca8df…d986` explicitly enables the AppIndicator backend for Linux, which `tray-icon 0.27.0` requires when its default features are disabled. Its two AppIndicator packages appear only in the Linux graph. GTK 0.19 uses GLib 0.22 and GStreamer 0.21 uses GLib 0.18. On macOS, the whiteboard borrows the AppKit graphics context using the type required by Piet, which uses Core Graphics 0.24 alongside the application's 0.25 dependency. The context conversion passed an offline ARM64 macOS compile probe. A full cross-check requires the Apple SDK headers. [Manifest](../Cargo.toml) · [Whiteboard drawing code](../src/whiteboard/macos.rs)

锁 `021ca8df…d986` 的工作树为 Linux 显式启用 AppIndicator 后端。`tray-icon 0.27.0` 关闭默认特性时需要这项配置，两项 AppIndicator 依赖仅出现在 Linux 图中。GTK 0.19 使用 GLib 0.22，GStreamer 0.21 使用 GLib 0.18。macOS 白板按 Piet 接口的类型借用 AppKit 绘图上下文。Piet 使用 Core Graphics 0.24，应用直接依赖 0.25。上下文转换通过 ARM64 macOS 离线编译探针，全量交叉检查需要 Apple SDK 头文件。[清单](../Cargo.toml) · [白板绘制代码](../src/whiteboard/macos.rs)

The unchanged copy of `gtk_sudo.rs` from this working tree passed a standalone locked offline Linux check with GTK 0.19.0. The source hash and result are in `rv-expressive-gtk-complete.log`. The Noble rerun archived its inputs and build log in `rv-api21-recovery/noble-gtk-019-021ca8df.tar.gz`, SHA-256 `6b1c12c518bd8db797cf544c4c1018f7be4ac8a9be07579643a351bdbc133c1d`. [GTK dialog source](../src/platform/gtk_sudo.rs)

从该工作树逐字节复制的 `gtk_sudo.rs` 使用 GTK 0.19.0，通过了独立的 Linux 锁定离线编译检查。源码哈希及结果见 `rv-expressive-gtk-complete.log`。Noble 复跑的输入及编译日志归档为 `rv-api21-recovery/noble-gtk-019-021ca8df.tar.gz`，SHA-256 为 `6b1c12c518bd8db797cf544c4c1018f7be4ac8a9be07579643a351bdbc133c1d`。[GTK 对话框源码](../src/platform/gtk_sudo.rs)

The Ubuntu guest loaded `libayatana-appindicator3.so.1` and resolved the tray creation, menu, status and icon symbols. A standalone Xvfb and D-Bus probe created an Ayatana indicator with a GTK menu, verified its active state and deactivated it. The probe logs are `rv-expressive-linux-tray-runtime-library.log` and `rv-expressive-linux-tray-xvfb.log`.

Ubuntu 来宾机加载了 `libayatana-appindicator3.so.1`，并解析了托盘创建、菜单、状态和图标所需的符号。独立的 Xvfb 与 D-Bus 探针创建了含 GTK 菜单的 Ayatana 指示器，核验其活动状态后将其停用。探针日志为 `rv-expressive-linux-tray-runtime-library.log` 和 `rv-expressive-linux-tray-xvfb.log`。

Windows x64 passed the same `flutter,hwcodec,vram` production check at lock `021ca8df…d986` with 165 RustViewer library warnings. Nine `dirs` queries, including the user configuration and local data directories, returned identical paths with versions 6.0.0 and 7.0.0. The build log is `rv-api21-recovery/windows-production-021ca8df.log`.

锁 `021ca8df…d986` 同样通过 Windows x64 的 `flutter,hwcodec,vram` 生产特性检查，并报告 165 条 RustViewer 库警告。`dirs` 6.0.0 和 7.0.0 的九项路径查询结果一致，包括用户配置及本地数据目录。构建日志为 `rv-api21-recovery/windows-production-021ca8df.log`。

The Windows x64 Release bundle at lock `021ca8df…d986` was built from one source snapshot with `flutter,hwcodec,vram`. All 38 files matched the bundle manifest. The native core SHA-256 is `9320223ab92601d73b9f759cead5d130a7e5aee7963f7cdf4978c4825cea8d10`, and the Flutter AOT SHA-256 is `45680d36a2cdfeb6fba656f4efee31cd3681d4a4a7fa55e15998fe9accd7c1c4`. The bundle includes Material Symbols Rounded, Google Sans and all three HarmonyOS Sans weights. The native build reported 169 library warnings. Its logs and manifest are in `rv-api21-recovery/windows-release-021ca8df`.

锁 `021ca8df…d986` 的 Windows x64 Release 工件由同一源码快照构建，启用 `flutter,hwcodec,vram`。38 个文件均与清单匹配。原生核心 SHA-256 为 `9320223ab92601d73b9f759cead5d130a7e5aee7963f7cdf4978c4825cea8d10`，Flutter AOT SHA-256 为 `45680d36a2cdfeb6fba656f4efee31cd3681d4a4a7fa55e15998fe9accd7c1c4`。包内包含 Material Symbols Rounded、Google Sans 和三种字重的 HarmonyOS Sans。原生构建报告 169 条库警告。日志和清单位于 `rv-api21-recovery/windows-release-021ca8df`。

The Release source manifest lists 2,182 inputs from `rv-api21-recovery/snapshot-yzkc48x5`. The post-build comparison found six WiX inputs rendered by the MSI preprocessor. The Rust, Flutter and asset inputs matched the working tree at that time after line-ending normalization. A later comparison of 1,811 tracked Rust, Flutter and asset paths found the Linux-only `libxdo` change and two IPC comment edits in the working tree.

Release 源码清单记录了 `rv-api21-recovery/snapshot-yzkc48x5` 中的 2,182 个输入。构建后对比发现，六个 WiX 输入经 MSI 预处理器生成，Rust、Flutter 及资源输入在归一化换行后均与当时的工作树匹配。随后复核了 1,811 个受 Git 跟踪的 Rust、Flutter 及资源路径，发现工作树中新增了仅影响 Linux 的 `libxdo` 修复和两处 IPC 注释改动。

The MSI reports `ProductVersion=1.0.0.68`. Its administrative extraction and the portable executable's embedded payload each matched all 38 bundle files. The case difference in the runner filename leaves its bytes identical. The MSI license dialog contains the root AGPLv3 `LICENCE` rendered as RTF. Package hashes are recorded in `package-verification.json` under the Release directory.

MSI 的 `ProductVersion` 为 `1.0.0.68`。MSI 管理解包和便携程序内嵌载荷均与工件清单的 38 个文件匹配。解包和工件目录中的应用文件名大小写有别，内容逐字节一致。MSI 许可证对话框包含从根目录 AGPLv3 `LICENCE` 生成的 RTF 文本。产物哈希记录在 Release 目录下的 `package-verification.json`。

| Unsigned Windows x64 Release artifact · Windows x64 未签名 Release 产物 | SHA-256 |
| --- | --- |
| [rustviewer-1.0.0-x64.msi](../flutter/build/windows/x64/1.0.0+68-material-expressive-021ca8df/rustviewer-1.0.0-x64.msi) | `f16ba60542c075eea244e891541e6527308a0224cf08a0fea876fa52c3165c3a` |
| [rustviewer-1.0.0-portable.exe](../flutter/build/windows/x64/1.0.0+68-material-expressive-021ca8df/rustviewer-1.0.0-portable.exe) | `adf9578dffe72c3c298623d7197f567b11601ae40d4c706ccb1bf51f2dfeaeb7` |

[Package verification · 打包校验](../flutter/build/windows/x64/1.0.0+68-material-expressive-021ca8df/package-verification.json) · [Connection verification · 连接校验](../flutter/build/windows/x64/1.0.0+68-material-expressive-021ca8df/msi-routes-verified/routes.json)

The administratively extracted Windows runner passed four loopback cases. Direct IP, forced relay and fallback after a refused direct connection authenticated and each displayed 19,200 pixels of each VP8 marker color. The two relay sessions completed an encrypted peer handshake. The wrong-password case displayed the rejection dialog with zero marker pixels. The relay-pairing counts were `0, 1, 1, 0`. Each process loaded the core beside the extracted executable and exited with code 0. The user configuration hashes matched before and after the verified run. Earlier fixture attempts changed local window and recent-peer settings. The verified report is `msi-routes-verified/routes.json` alongside the screenshots in the Release directory.

Windows MSI 管理解包后的客户端通过四项回环验收。IP 直连、强制中继和直连被拒后的自动中继均通过认证，每种 VP8 色标各有 19,200 个像素。两条中继会话均完成对端加密握手。错密用例显示密码错误对话框，色标像素数均为 0。中继配对次数依次为 `0、1、1、0`。四次进程都加载了解包目录的核心并以状态 0 退出。正式验收前后的用户配置哈希一致。较早的夹具调试曾写入本地窗口位置和最近连接记录。验收报告为 Release 目录下的 `msi-routes-verified/routes.json`，截图位于同一目录。

The current MSI and the archived slim MSI supplied the cores for a loopback HTTP comparison. Each core ran twice in the order `slim, current, current, slim`. After four warmup requests, each run verified 64 identical 16 KiB responses through the production FFI. Total times were 254–407 ms for the current core and 350–418 ms for slim. Sampled peak RSS of the headless Dart fixture process was 260.7–261.8 MB and 257.2–268.5 MB, respectively. The archive includes the driver, both MSI and core hashes, and all 256 request timings and RSS samples. Its SHA-256 is `6b2921ac6654bf98e3922eb6cb2dd060fe33e8a8abb8752d29bc1a00de5c8334`. The device-list and file-transfer comparisons used the archived protocol build `1.0.0+68-material-expressive-protocol` against slim. [HTTP evidence archive](../flutter/build/windows/x64/1.0.0+68-material-expressive-021ca8df/msi-http-comparison-021ca8df.zip) · [Raw measurements](windows-measurements.json)

本轮回环 HTTP 对照使用当前 MSI 和历史 slim MSI 解出的核心，按 `slim、当前、当前、slim` 顺序各运行两轮。每轮预热四次后，经生产 FFI 核验 64 份相同的 16 KiB 响应。当前核心总耗时 254–407 毫秒，slim 为 350–418 毫秒。无窗口 Dart 夹具进程的采样峰值 RSS 分别为 260.7–261.8 MB 和 257.2–268.5 MB。归档包含驱动、两份 MSI 与核心的哈希，以及全部 256 次请求的耗时和 RSS 样本。SHA-256 为 `6b2921ac6654bf98e3922eb6cb2dd060fe33e8a8abb8752d29bc1a00de5c8334`。设备列表和文件传输对照使用历史协议包 `1.0.0+68-material-expressive-protocol` 和 slim。[HTTP 证据归档](../flutter/build/windows/x64/1.0.0+68-material-expressive-021ca8df/msi-http-comparison-021ca8df.zip) · [原始测量](windows-measurements.json)

The first eight-thread shared-library run at this lock failed two encrypted-ID tests after a credential fallback test started a background write to the temporary configuration. Keeping the generated test key in memory allowed all 135 shared-library and four address tests to pass, with one DNS64 test ignored. A second eight-thread run passed all 135 shared-library tests again. The user configuration hash matched before and after all three runs. The logs under `rv-api21-recovery` are `windows-021ca8df-common-address-tests.log`, `windows-021ca8df-isolated-credentials.log` and `windows-021ca8df-isolated-credentials-repeat.log`.

该锁的首次八线程共享库测试中，凭据回退测试启动了对临时配置的后台写入，随后两项加密 ID 测试失败。让测试生成的密钥留在内存后，135 项共享库测试和 4 项地址测试全部通过，忽略 1 项 DNS64 测试。第二次八线程复跑再次通过 135 项共享库测试。三轮前后的用户配置哈希均一致。日志位于 `rv-api21-recovery`，分别为 `windows-021ca8df-common-address-tests.log`、`windows-021ca8df-isolated-credentials.log` 和 `windows-021ca8df-isolated-credentials-repeat.log`。

An isolated copy of the current working tree at lock `021ca8df…d986` built the Windows x64 Debug runner, Rust core and virtual display DLL through `flutter build windows --debug --no-pub`. The runner loaded the core with SHA-256 `e9da901fec613b24fc539e3002ee08227108241f103b114357f18dbf2a263834` and displayed all four VP8 color markers after TCP authentication. Both DLLs, seven bundled fonts and dependency notices matched the build inputs. The fresh core passed all 115 Flutter tests and the separate HTTP FFI concurrency test. The original incremental bundle opened a responsive main window, then reported a missing `window_manager` plugin when opening the session window. Evidence in `rv-expressive-windows-021ca8df` includes `fresh-flutter-build.log`, `fresh-launch.json`, `fresh-session/verification.json`, `fresh-flutter-tests.log`, `fresh-http-ffi.log` and `working-tree-stderr.log`.

锁 `021ca8df…d986` 的当前工作树独立副本使用 `flutter build windows --debug --no-pub` 构建 Windows x64 Debug 应用、Rust 核心和虚拟显示 DLL。应用加载 SHA-256 为 `e9da901fec613b24fc539e3002ee08227108241f103b114357f18dbf2a263834` 的核心，通过 TCP 认证后显示全部四种 VP8 色标。两份 DLL、七个包内字体及依赖声明均与构建输入一致。新核心通过全部 115 项 Flutter 测试及独立 HTTP FFI 并发测试。原有增量包打开了可响应的主窗口，但在打开会话窗口时报告 `window_manager` 插件缺失。证据位于 `rv-expressive-windows-021ca8df` 下的 `fresh-flutter-build.log`、`fresh-launch.json`、`fresh-session/verification.json`、`fresh-flutter-tests.log`、`fresh-http-ffi.log` 和 `working-tree-stderr.log`。

Regenerating the workspace's Windows x64 CMake output resolved the session failure. The rebuilt runner loaded the same core SHA-256 as the original incremental bundle, `79f2d9dd2af24fc5f2b34fb16ab941016583a6bd4eb0ad4d2e61f2b070c2b9f9`, authenticated over local TCP and displayed all four VP8 markers. The original generated directory was moved to `flutter/build/windows/x64-incremental-021ca8df`. The build log and session receipt in `rv-expressive-windows-021ca8df` are `workspace-rebuilt-build.log` and `workspace-rebuilt-session/verification.json`.

重新生成工作区的 Windows x64 CMake 输出后，会话验证通过。重建应用加载的核心与原有增量包的 SHA-256 一致，为 `79f2d9dd2af24fc5f2b34fb16ab941016583a6bd4eb0ad4d2e61f2b070c2b9f9`。应用通过本机 TCP 认证并显示全部四色 VP8 标记。原生成目录已移至 `flutter/build/windows/x64-incremental-021ca8df`。构建日志及会话回执位于 `rv-expressive-windows-021ca8df` 下的 `workspace-rebuilt-build.log` 和 `workspace-rebuilt-session/verification.json`。

A subsequent incremental build through the same Flutter command loaded the same core hash and repeated the authenticated four-color VP8 session. Its logs are `workspace-incremental-build.log` and `workspace-incremental-session/verification.json` in the same directory. The Debug link reported mixed CRT default-library and import-symbol warnings.

随后使用同一条 Flutter 命令进行增量构建，应用加载了相同哈希的核心，再次通过认证并显示四色 VP8 画面。日志位于同一目录下的 `workspace-incremental-build.log` 和 `workspace-incremental-session/verification.json`。Debug 链接阶段报告了 CRT 默认库混用及导入符号警告。

Flutter analysis of `lib` and `test` in the same isolated current source copy reported zero errors, 19 warnings and 273 informational findings. The log is `fresh-flutter-analyze.log` in the same directory.

同一份当前源码副本的 `lib` 和 `test` 目录通过 Flutter 静态分析，报告 0 条错误、19 条警告和 273 条提示。日志为同一目录下的 `fresh-flutter-analyze.log`。

A separate Debug session used the current-lock core `a75a61229278db81824e7461b81f8e5ac8c149989fffd3fbf293c2a819a736a8` and the Flutter build from `rv-expressive-final-de722hev`, whose Rust lock is `4b2a6937…9ba9`. Its 350 Flutter source and asset files matched the working tree after line-ending normalization. The session authenticated over TCP and displayed all four VP8 markers. The records are `verified-launch.json` and `verified-session/verification.json` in `rv-expressive-windows-021ca8df`.

另一次 Debug 会话使用当前锁核心 `a75a61229278db81824e7461b81f8e5ac8c149989fffd3fbf293c2a819a736a8` 和来自 `rv-expressive-final-de722hev` 的 Flutter 工件，该快照的 Rust 锁为 `4b2a6937…9ba9`。其中 350 个 Flutter 源码与资源文件在归一化换行后均与工作树匹配。该会话通过 TCP 认证并显示四种 VP8 色标。记录位于 `rv-expressive-windows-021ca8df` 下的 `verified-launch.json` 和 `verified-session/verification.json`。

At Rust lock `021ca8df…d986`, the Rust suites passed 336 core tests, 135 shared-library tests, four address tests, ten portable packer tests, 19 base tests and two clipboard tests. Six tests were ignored. The base suite verified resuming a legacy partial download and committing the exact bytes. The local logs are `tests.log`, `packer-current.log` and `transfer-clipboard-tests.log` under `rv-expressive-windows-021ca8df`.

Rust 套件在锁 `021ca8df…d986` 上通过 336 项核心测试、135 项共享库测试、4 项地址测试、10 项便携打包器测试、19 项 base 测试和 2 项剪贴板测试，另有 6 项忽略。base 套件验证了旧版部分下载文件可以续传并逐字节正确写入。本机日志位于 `rv-expressive-windows-021ca8df` 下的 `tests.log`、`packer-current.log` 和 `transfer-clipboard-tests.log`。

The unsigned Android x86_64 Release APK at lock `021ca8df…d986` has SHA-256 `75a9e6ff6242497fee06d08748de47a76bea0c0821aece1335f36e24cf7dd49f`. It passed the application ID, SDK 24/36, and 16 KiB ZIP and ELF alignment checks. The native core's 257 strong imports resolve at API 21. The dependency notices match the current source asset. The local report is `rv-expressive-android-021ca8df/x86_64-apk-verification.json`.

锁 `021ca8df…d986` 的 Android x86_64 Release 未签名 APK 的 SHA-256 为 `75a9e6ff6242497fee06d08748de47a76bea0c0821aece1335f36e24cf7dd49f`。该包通过应用 ID、最低 SDK 24、目标 SDK 36 以及 16 KiB ZIP 和 ELF 对齐校验。原生核心的 257 个强导入符号均可在 API 21 环境下解析，包内依赖声明与当前源码资源一致。本机报告为 `rv-expressive-android-021ca8df/x86_64-apk-verification.json`。

At the same lock, the unsigned ARM64 Release APK has SHA-256 `2b68a3cab6394864b4320ceb6e81f712b17c6406770387f3d9f4e6e41dac6c14`. It passed the same package checks, including 16 KiB ZIP and ELF alignment. The native core's 326 strong imports resolve at API 21. The packaged notices match the current source asset. The local report is `rv-expressive-android-021ca8df/arm64-v8a-apk-verification.json`.

同一份锁构建的 ARM64 Release 未签名 APK 的 SHA-256 为 `2b68a3cab6394864b4320ceb6e81f712b17c6406770387f3d9f4e6e41dac6c14`。该包通过相同的打包检查，包括 16 KiB ZIP 和 ELF 对齐。原生核心的 326 个强导入符号均可在 API 21 环境下解析，包内依赖声明与当前源码资源一致。本机报告为 `rv-expressive-android-021ca8df/arm64-v8a-apk-verification.json`。

At the same lock, the unsigned ARMv7 Release APK has SHA-256 `8f5270b5b2897e4281174e5d3a3901b4f82759c3c82b250afca7163ad75cd61a`. It passed the application ID, SDK 24/36 and 16 KiB ZIP alignment checks. The native libraries have ELF load alignment of at least 4 KiB. All 329 strong imports from the core resolve at API 21. The packaged notices match the current source asset. The local report is `rv-expressive-android-021ca8df/armeabi-v7a-apk-verification.json`.

同一份锁构建的 ARMv7 Release 未签名 APK 的 SHA-256 为 `8f5270b5b2897e4281174e5d3a3901b4f82759c3c82b250afca7163ad75cd61a`。该包通过应用 ID、最低 SDK 24、目标 SDK 36 和 16 KiB ZIP 对齐校验。原生库的 ELF 加载段至少按 4 KiB 对齐。核心的 329 个强导入符号均可在 API 21 环境下解析，包内依赖声明与当前源码资源一致。本机报告为 `rv-expressive-android-021ca8df/armeabi-v7a-apk-verification.json`。

| Android Release APK · Android Release 归档 | SHA-256 | Verification · 校验报告 |
| --- | --- | --- |
| [ARM64](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `2b68a3cab6394864b4320ceb6e81f712b17c6406770387f3d9f4e6e41dac6c14` | [arm64-v8a](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/arm64-v8a-apk-verification.json) |
| [ARMv7](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/rustviewer-1.0.0-armeabi-v7a-unsigned.apk) | `8f5270b5b2897e4281174e5d3a3901b4f82759c3c82b250afca7163ad75cd61a` | [armeabi-v7a](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/armeabi-v7a-apk-verification.json) |
| [x86_64](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/rustviewer-1.0.0-x86_64-unsigned.apk) | `75a9e6ff6242497fee06d08748de47a76bea0c0821aece1335f36e24cf7dd49f` | [x86_64](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/x86_64-apk-verification.json) |

On the API 24 ARMv7 emulator, the test-signed copy of the ARMv7 APK retained every original ZIP entry. The installed SHA-256 `158bbe437bc642690087d5858e84cff48bd6fc4f4fd04872c51485d5a2b14b07` was checked at launch and again before decoding. Flutter completed FFI initialization. RustViewer owned the MediaProjection session with `MainActivity` in the foreground as PID 2156 before the marker activity opened. The current Windows MSI core `9320223a…8d10` received four `540×960` VP8 frames over a direct connection and decoded both marker layouts. The evidence archive has SHA-256 `18043a786e37a1efb469a670de0b45ab127f70a134b7b5cf0bb749b3f2ffa21a`. [Projection evidence](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/api24-projection-current-021ca8df.tar.gz)

在 API 24 ARMv7 模拟器上，ARMv7 APK 的测试签名副本保留了全部原始 ZIP 条目。启动时和解码前均核对了已安装包的 SHA-256 `158bbe437bc642690087d5858e84cff48bd6fc4f4fd04872c51485d5a2b14b07`。Flutter 完成了 FFI 初始化。标记活动打开前，RustViewer 持有 MediaProjection 会话，`MainActivity` 以 PID 2156 位于前台。当前 Windows MSI 核心 `9320223a…8d10` 通过直连接收四张 `540×960` VP8 帧，并解出两种标记布局。证据归档的 SHA-256 为 `18043a786e37a1efb469a670de0b45ab127f70a134b7b5cf0bb749b3f2ffa21a`。[投屏证据](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/api24-projection-current-021ca8df.tar.gz)

The first synchronous launch command timed out despite Android reporting a resumed `MainActivity` and Flutter logging `_globalFFI init end`. The first screenshot showed an Android system ANR dialog. The launch receipt, retrieved APK, activity report and logs are in `rv-expressive-android-021ca8df/api24-projection-current-msi-r2`.

首次同步启动命令超时，但 Android 报告 `MainActivity` 已恢复，Flutter 日志记录了 `_globalFFI init end`。首次截图中出现 Android 系统无响应对话框。启动回执、读回 APK、活动报告和日志位于 `rv-expressive-android-021ca8df/api24-projection-current-msi-r2`。

A separate API 24 ARMv7 emulator run read back the same installed APK and verified native initialization and the resumed activity. After dismissing a system dialog, the fixture opened Settings from Connection, verified the `ID/Relay server` accessibility label, and returned to Connection using Android Back. The archive contains the receipt, accessibility trees, screenshots and launch logs. Its SHA-256 is `e6cdc0ed5ca1e0f0f0223d73fb12606493f9cf7fc16c2a33d4665102b6dfe5cd`. [Navigation evidence](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/api24-navigation-021ca8df.zip)

另一轮 API 24 ARMv7 模拟器测试读回了相同的已安装 APK，并核验了原生核心初始化和前台活动。夹具关闭系统对话框后从「连接」进入「设置」，核验 `ID/Relay server` 无障碍标签，再用 Android 返回键回到「连接」。归档包含回执、无障碍树、截图和启动日志，SHA-256 为 `e6cdc0ed5ca1e0f0f0223d73fb12606493f9cf7fc16c2a33d4665102b6dfe5cd`。[导航证据](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/api24-navigation-021ca8df.zip)

The local test-signed x86_64 APK at that lock has SHA-256 `693fa983ca1d92878bbbac50f4033a859beebcb7bd265d3b27cf667e5ece6f27`. Signing preserved every original ZIP entry, and both APK hashes were verified on the Linux emulator host. The API 34 emulator reached first-stage Android init and remained offline in ADB until the readiness check expired before installation. The local evidence is `rv-expressive-android-021ca8df/api34-runtime/runtime.log` and `emulator.log` in the same directory.

同一份锁的 x86_64 本地测试签名 APK 的 SHA-256 为 `693fa983ca1d92878bbbac50f4033a859beebcb7bd265d3b27cf667e5ece6f27`。签名保留了全部原始 ZIP 条目，两份 APK 的哈希也在 Linux 模拟器宿主机上通过校验。API 34 模拟器进入 Android 第一阶段初始化，但 ADB 持续显示设备离线，安装前的就绪检查超时。本机证据位于 `rv-expressive-android-021ca8df/api34-runtime` 下的 `runtime.log` 和 `emulator.log`。

The Windows x86_64 API 34 emulator also remained offline through its ten-minute readiness check. The emulator and ADB logs are `emulator-gpu-off.log` and `readiness.txt` under `rv-expressive-android-021ca8df/api34-windows-runtime`.

Windows 上的 x86_64 API 34 模拟器在十分钟的就绪检查期间也持续离线。模拟器及 ADB 日志位于 `rv-expressive-android-021ca8df/api34-windows-runtime` 下的 `emulator-gpu-off.log` 和 `readiness.txt`。

The Linux x86_64 Release `cargo check` with `linux-pkg-config,flutter` verified lock `021ca8df…d986` and timed out in the dependency compilation phase after 27 minutes inside the Ubuntu guest. A reuse attempt timed out waiting for the shared target directory lock. The isolated retry compiled dependencies in its own target directory, then stopped so the follow-up could reuse its cache with the `libxdo` fix. Before that update, the guest matched 1,657 of 1,658 checked Rust and native files after line-ending normalization. The difference was the shared configuration change that disables a background key write in unit tests. The logs and input receipt are `rv-expressive-linux-021ca8df-retry.log`, `rv-expressive-linux-021ca8df-incremental.log`, `rv-expressive-linux-021ca8df-isolated.log` and `rv-expressive-guest-source-verification.json`.

Linux x86_64 以 `linux-pkg-config,flutter` 执行 Release `cargo check`，通过锁 `021ca8df…d986` 的哈希校验，并在 Ubuntu 来宾机编译依赖时达到 27 分钟时限。复用构建目录的尝试在等待目录锁时超时。独立重试在自己的构建目录中编译依赖，之后停止，让含 `libxdo` 修复的复测复用缓存。更新之前，统一换行符后，来宾快照与工作树核对的 1,658 份 Rust 及原生文件中有 1,657 份匹配。差异来自共享配置中的单元测试隔离改动，用于停用后台密钥写入。日志与输入回执为 `rv-expressive-linux-021ca8df-retry.log`、`rv-expressive-linux-021ca8df-incremental.log`、`rv-expressive-linux-021ca8df-isolated.log` 和 `rv-expressive-guest-source-verification.json`。

The Windows-hosted Linux x86_64 cross-check at lock `021ca8df…d986` found that `libloading 0.9.1` requires a library filename as `&str` where the X11 `libxdo` loader was passing `&&str`. Iterating the names by value preserved their lookup order. With that change and the verified FRB Rust bridge, `cargo check --release --locked --offline --target x86_64-unknown-linux-gnu --lib -p rustviewer --features linux-pkg-config,flutter` finished in 28 seconds on the warm target directory and reported 151 RustViewer library warnings. Clang, pkgconf and the Ubuntu 24.04 development headers and libraries supplied the target build inputs, including system OpenSSL. The receipt compared 1,659 Rust and native inputs against the working tree after line-ending normalization. The logs and receipt are `rv-linux-cross-021ca8df/check-system-4.log`, `check-system-6.log` and `cross-check-receipt.json` in the same directory. [X11 library loader](../libs/libxdo-sys-stub/src/lib.rs)

Windows 宿主使用锁 `021ca8df…d986` 交叉检查 Linux x86_64 时，发现 X11 的 `libxdo` 加载器向 `libloading 0.9.1` 传入了 `&&str`，库名参数需要 `&str`。直接迭代库名保留了原有查找顺序。修复后使用已核验的 FRB Rust 桥接，运行 `cargo check --release --locked --offline --target x86_64-unknown-linux-gnu --lib -p rustviewer --features linux-pkg-config,flutter`，复用构建缓存后耗时 28 秒，报告 151 条 RustViewer 库警告。目标侧使用 Clang、pkgconf 和 Ubuntu 24.04 开发头文件及库，包括系统 OpenSSL。回执记录了统一换行符后与工作树一致的 1,659 份 Rust 及原生输入。日志和回执位于 `rv-linux-cross-021ca8df`，文件名为 `check-system-4.log`、`check-system-6.log` 和 `cross-check-receipt.json`。[X11 库加载器](../libs/libxdo-sys-stub/src/lib.rs)

A standalone Ubuntu probe built the updated loader source with `libloading 0.9.1`, opened the 640 × 480 Xvfb display through `libxdo` and read the pointer at `(320, 240)`. The probe verified the loader source by hash before building. The log is `rv-linux-cross-021ca8df/libxdo-runtime.log`.

独立的 Ubuntu 探针使用 `libloading 0.9.1` 编译更新后的加载器源码，通过 `libxdo` 打开 640 × 480 的 Xvfb 显示，并读到指针坐标 `(320, 240)`。探针在构建前校验了加载器源码哈希。日志为 `rv-linux-cross-021ca8df/libxdo-runtime.log`。

The current-lock Noble tray and isolated build copies now use the verified `libxdo` source. A second comparison checked 2,184 tracked paths in the cross-check input and found only documentation edits in the working tree. The successful log, lock, loader source and verification record are in `rv-api21-recovery/linux-x64-cross-check-021ca8df.tar.gz`, SHA-256 `ab04050510e4ae2fdb177b0161218d425be8f4e8ff5a1e1dbf0e6b3e3487e96d`.

Noble 的当前锁托盘和隔离构建副本均已同步通过校验的 `libxdo` 源码。另对交叉检查输入的 2,184 个跟踪路径复核，与工作树的差异均为文档更新。通过的日志、锁、加载器源码及校验记录归档于 `rv-api21-recovery/linux-x64-cross-check-021ca8df.tar.gz`，SHA-256 为 `ab04050510e4ae2fdb177b0161218d425be8f4e8ff5a1e1dbf0e6b3e3487e96d`。

The same source passed the locked, offline Linux x86_64 Release `cargo build` with `linux-pkg-config,flutter`. Windows hosted the build, and Zig 0.15.2 linked against Ubuntu 24.04 inputs. The build used system OpenSSL and libsodium archives and reported 152 RustViewer library warnings, including one duplicate. `llvm-readelf` identified the result as an ELF64 x86-64 shared object. The `liblibrustviewer.so` SHA-256 is `4846c2d7ab2a8ca6afb6adf7739d6cf2fe605575e53159ad76a124a43fa05baa`. The build log and hashes of the 33 shared linker inputs are in `rv-linux-cross-021ca8df/build-system-1.log` and `noble-cross-link-libs.json` in the same directory.

同一份源码通过使用 `linux-pkg-config,flutter` 的 Linux x86_64 Release 锁定离线 `cargo build`。构建在 Windows 宿主进行，由 Zig 0.15.2 使用 Ubuntu 24.04 的链接输入完成链接。构建使用系统 OpenSSL 和 libsodium 静态库，报告 152 条 RustViewer 库警告，其中一条重复。`llvm-readelf` 确认产物为 ELF64 x86-64 共享库。`liblibrustviewer.so` 的 SHA-256 为 `4846c2d7ab2a8ca6afb6adf7739d6cf2fe605575e53159ad76a124a43fa05baa`。构建日志及 33 个共享库链接输入的哈希位于 `rv-linux-cross-021ca8df` 下的 `build-system-1.log` 和 `noble-cross-link-libs.json`。

The Ubuntu 24.04 guest verified the linked library by hash, resolved its shared dependencies with `ldd`, and loaded it with `dlopen(RTLD_NOW)`. A minimal launcher invoked the same `rustviewer_core_main` export used by the Flutter Linux runner. In Xvfb, the `--version` path printed `1.0.0` and exited with status 0. The runtime log and receipt are `rv-linux-cross-021ca8df/linux-core-run.log` and `linux-core-run.json` in the same directory. [Linux runner](../flutter/linux/main.cc)

Ubuntu 24.04 来宾核验了链接产物的哈希，使用 `ldd` 解析全部共享依赖，并通过 `dlopen(RTLD_NOW)` 加载核心。最小启动器调用了 Flutter Linux runner 使用的同一 `rustviewer_core_main` 导出入口。在 Xvfb 中，`--version` 路径输出 `1.0.0`，进程以状态 0 退出。运行日志及回执位于 `rv-linux-cross-021ca8df` 下的 `linux-core-run.log` 和 `linux-core-run.json`。[Linux runner](../flutter/linux/main.cc)

Using the same core and a minimal launcher, `--tray` registered an active Ayatana StatusNotifierItem on both Xvfb X11 and Weston Wayland. The D-Bus probe matched the registered process to the loaded core and `libayatana-appindicator3.so.1`, read the native `Open` and `Stop service` entries, and matched the 1024 × 1024 exported PNG pixel for pixel with `flutter/assets/icon.png`. The log is `rv-linux-cross-021ca8df/linux-core-tray.log`. [Tray implementation](../src/tray.rs)

使用同一份核心和最小启动器运行 `--tray`，在 Xvfb X11 和 Weston Wayland 上均注册了活动的 Ayatana StatusNotifierItem。D-Bus 探针核对了注册进程及其加载的核心和 `libayatana-appindicator3.so.1`，读到了原生菜单项 `Open` 和 `Stop service`，并确认导出的 1024 × 1024 PNG 与 `flutter/assets/icon.png` 逐像素一致。日志为 `rv-linux-cross-021ca8df/linux-core-tray.log`。[托盘实现](../src/tray.rs)

The Linux core evidence archive contains the linker and ELF records, both runtime logs, the lockfile and the `libxdo` loader used for the build. It also preserves the interrupted native check log, which ended while checking `gio 0.22.11` when the SSH connection reset. The archive SHA-256 is `2ea50eaacf7794bd0f100d20beea10dcf7bb5e836daad1a306ffa7df3570a7b9`. [Linux core evidence](../flutter/build/linux/x64/1.0.0+68-material-expressive-021ca8df/linux-x64-core-verification-021ca8df.zip)

Linux 核心证据归档包含链接与 ELF 记录、两项运行日志，以及构建使用的 Cargo 锁文件和 `libxdo` 加载器。归档也保留了中断的本机检查日志，SSH 连接在检查 `gio 0.22.11` 时重置。归档 SHA-256 为 `2ea50eaacf7794bd0f100d20beea10dcf7bb5e836daad1a306ffa7df3570a7b9`。[Linux 核心证据](../flutter/build/linux/x64/1.0.0+68-material-expressive-021ca8df/linux-x64-core-verification-021ca8df.zip)

After the guest restarted, the isolated native `cargo check` verified the lockfile and five source files, then reached the 105-minute timeout during dependency compilation with exit status 124. The last line is `Checking tree_magic_mini v3.1.5`. The log SHA-256 is `9b57d48cc0c96db2442007be88a932eb8f09e09be7f627169ee8f351bccb201c`. [Native check log](../flutter/build/linux/x64/1.0.0+68-material-expressive-021ca8df/linux-native-check-timeout.log)

来宾重启后，独立的本机 `cargo check` 通过锁文件和五份源码的校验，在编译依赖期间达到 105 分钟时限，以状态码 124 退出。日志最后一行为 `Checking tree_magic_mini v3.1.5`，SHA-256 为 `9b57d48cc0c96db2442007be88a932eb8f09e09be7f627169ee8f351bccb201c`。[本机检查日志](../flutter/build/linux/x64/1.0.0+68-material-expressive-021ca8df/linux-native-check-timeout.log)

At lock `39c0e686…a3fa`, the Rust tests passed 336 tests in the core, 135 in `hbb_common`, four in the address parser and ten in the portable packer. Five tests were ignored. Coverage includes HTTP CONNECT framing, bounded WebSocket receive buffers, WebRTC session lifecycle, concurrent data-channel sends, and recording upload and replacement. The log is `rv-expressive-libp2p-windows.log`. Runtime validation of GPU codecs, the elevated portable service and signed-driver replacement remains pending.

在锁 `39c0e686…a3fa` 上，Rust 测试通过 336 项核心测试、135 项 `hbb_common` 测试、4 项地址解析测试和 10 项便携打包器测试，另有 5 项忽略。覆盖范围包括 HTTP CONNECT 报文、WebSocket 接收限额、WebRTC 会话生命周期、数据通道并发发送，以及录制上传和文件替换。日志为 `rv-expressive-libp2p-windows.log`。GPU 编解码、提权后的便携服务与签名驱动替换仍待运行验证。

At lock `4b2a6937…9ba9`, the Flutter suite passed 115 tests. A separate FFI test loaded the built DLL and confirmed that two concurrent HTTP requests to the same URL each received the corresponding status and response body. Flutter analysis of `lib` and `test` reported 19 warnings and 273 informational findings, with zero errors. The motion tests exercise unequal-width tab indicators in both text directions, icon fill and weight, page repaint isolation and interrupted menu and dialog transitions.

在锁 `4b2a6937…9ba9` 上，Flutter 测试套件通过 115 项。独立 FFI 测试加载此次构建的 DLL，确认发往同一 URL 的两条并发 HTTP 请求各自收到对应的状态码及响应体。Flutter 对 `lib` 和 `test` 的静态分析报告 19 条警告、273 条提示和 0 条错误。动效测试覆盖双向文字布局中的不等宽标签指示器、图标填充和字重、页面重绘隔离，以及菜单与对话框过渡中断。

At lock `0758b434…1297`, the unsigned Android ARM64 Release APK has SHA-256 `a99988242b75659690f1d7e27da66ad0425d4dbc480f6faf6212d09ad4fbc076`. It passed the application ID, min SDK 24, target SDK 36 and 16 KiB ZIP and ELF alignment checks. All 326 strong imports from the native core resolve against NDK API 21 stubs and the packaged C++ runtime. The bundled dependency notices match the build snapshot. The API 27 emulator's `pm path android` query timed out before installation of the locally test-signed copy. The local package report is `rv-expressive-android-0758b434/arm64-v8a-apk-verification.json`.

锁 `0758b434…1297` 的 Android ARM64 Release 未签名 APK 的 SHA-256 为 `a99988242b75659690f1d7e27da66ad0425d4dbc480f6faf6212d09ad4fbc076`。该包通过应用 ID、最低 SDK 24、目标 SDK 36 和 16 KiB ZIP 与 ELF 对齐校验。原生核心的全部 326 个强导入符号均可在 NDK API 21 存根及包内 C++ 运行库中解析。包内依赖声明与构建快照一致。安装本地测试签名副本前，API 27 模拟器的 `pm path android` 查询超时。本机打包报告为 `rv-expressive-android-0758b434/arm64-v8a-apk-verification.json`。

The unsigned x86_64 Release APK at lock `0758b434…1297` has SHA-256 `42a848f9d1366a1bde47eea4de753c916c6a859ba1a9d05455dee9f1f3825d2f`. It passed the same package checks, resolved 257 strong imports at API 21 and contains the dependency notices from the build snapshot. The local report is `rv-expressive-android-0758b434/x86_64-apk-verification.json`.

锁 `0758b434…1297` 的 x86_64 Release 未签名 APK 的 SHA-256 为 `42a848f9d1366a1bde47eea4de753c916c6a859ba1a9d05455dee9f1f3825d2f`。该包通过相同的打包校验，在 API 21 环境下解析了 257 个强导入符号，并包含构建快照中的依赖声明。本机报告为 `rv-expressive-android-0758b434/x86_64-apk-verification.json`。

The unsigned ARMv7 Release APK at lock `0758b434…1297` has SHA-256 `69e7b31ef523b2e01b0fadc247cf5bd32c2bf8ef6ccd84d3286b28d6c7cfdb07`. It passed the SDK 24/36 and 16 KiB ZIP alignment checks. Its native libraries have ELF load alignment of at least 4 KiB. All 329 strong imports resolve at API 21 and the packaged notices match the build snapshot. The local report is `rv-expressive-android-0758b434/armeabi-v7a-apk-verification.json`.

锁 `0758b434…1297` 的 ARMv7 Release 未签名 APK 的 SHA-256 为 `69e7b31ef523b2e01b0fadc247cf5bd32c2bf8ef6ccd84d3286b28d6c7cfdb07`。该包通过最低 SDK 24、目标 SDK 36 和 16 KiB ZIP 对齐校验，原生库的 ELF 加载段至少按 4 KiB 对齐。全部 329 个强导入符号均可在 API 21 环境下解析，包内依赖声明与构建快照一致。本机报告为 `rv-expressive-android-0758b434/armeabi-v7a-apk-verification.json`。

The Android ARM64 Release APK built with lock `4b2a6937…9ba9` has SHA-256 `e97b2977944c03dabd2946e19b3799123a7cf7ab29e5a8f1731fb4f0296e6fd9`. The unsigned package passed the application ID, min SDK 24, target SDK 36, 16 KiB ZIP and ELF alignment checks. The core’s 326 strong imports resolved against NDK API 21 stubs and the packaged C++ runtime. Its bundled notices matched the source asset. The API 27 package service did not respond before installation. The local package report is `rv-expressive-android/arm64-v8a-apk-verification.json`.

使用锁 `4b2a6937…9ba9` 构建的 Android ARM64 Release APK 的 SHA-256 为 `e97b2977944c03dabd2946e19b3799123a7cf7ab29e5a8f1731fb4f0296e6fd9`。未签名 APK 通过应用 ID、最低 SDK 24、目标 SDK 36 及 16 KiB ZIP 和 ELF 对齐校验。核心的 326 个强导入符号均可在 NDK API 21 存根及包内 C++ 运行库中解析。包内依赖声明与源码一致。API 27 软件包服务在安装前无响应。本机打包报告为 `rv-expressive-android/arm64-v8a-apk-verification.json`。

The x86_64 Release APK at the same lock has SHA-256 `5aaa2303441b2146ae7c919449d753a660f0cc100a63ae8946a8406e101c6a86`. It passed the same package checks and resolved all 257 strong imports at API 21. The API 34 emulator remained offline before installation. The local x86_64 package report is `rv-expressive-android-x64/x86_64-apk-verification.json`.

同一份锁下的 x86_64 Release APK 的 SHA-256 为 `5aaa2303441b2146ae7c919449d753a660f0cc100a63ae8946a8406e101c6a86`。APK 通过相同的打包检查，在 API 21 环境下解析了全部 257 个强导入符号。API 34 模拟器在安装前一直处于离线状态。本机 x86_64 打包报告为 `rv-expressive-android-x64/x86_64-apk-verification.json`。

The Linux F-Droid x86_64 `prebuild` at lock `4b2a6937…9ba9` timed out while compiling `cargo-expand 1.0.127` at the 15-, 28- and 50-minute limits. The 50-minute run verified the lock and exited 124 before the `build` stage. Its log is `rv-expressive-fdroid/incremental.log`, SHA-256 `490eba3da917e19ae85d32fe28a0b699a363fc6c47d87f6b66f1912cfa6e096f`. The earlier reboot retry is `rv-expressive-fdroid/reboot-retry.log`.

Linux 上使用锁 `4b2a6937…9ba9` 的 F-Droid x86_64 `prebuild` 三次在编译 `cargo-expand 1.0.127` 时超时，时限分别为 15、28 和 50 分钟。50 分钟的复跑通过锁文件校验，并在进入 `build` 阶段前以状态码 124 退出。日志位于 `rv-expressive-fdroid/incremental.log`，SHA-256 为 `490eba3da917e19ae85d32fe28a0b699a363fc6c47d87f6b66f1912cfa6e096f`。此前重启后的复跑日志为 `rv-expressive-fdroid/reboot-retry.log`。

A follow-up seeded an isolated Cargo install root with `cargo-expand 1.0.127` and `flutter_rust_bridge_codegen 2.13.0`. Both were cross-compiled from their locked crate sources with Rust 1.99.1 and Zig 0.15.2 and verified on Ubuntu by hash and version. The `prebuild` log reached step 151 of 225 in the vcpkg-tool build before the SSH connection reset. The guest restarted, finished the vcpkg-tool build and began compiling `aom 3.14.1` for Android x86_64. The interrupted logs are `rv-expressive-fdroid/seeded-build.log` and `rv-linux-cross-021ca8df/fdroid-prebuild-interrupted.log`. The full build and APK verification are pending.

后续复测在独立的 Cargo 安装目录中预置了 `cargo-expand 1.0.127` 和 `flutter_rust_bridge_codegen 2.13.0`。两者均使用 Rust 1.99.1 和 Zig 0.15.2 从锁定的 crate 源码交叉编译，并在 Ubuntu 中核验了哈希和版本。SSH 连接重置前，`prebuild` 日志记录了 vcpkg-tool 编译的第 151 项，共 225 项。来宾重启后完成了 vcpkg-tool 编译，并开始为 Android x86_64 编译 `aom 3.14.1`。中断日志为 `rv-expressive-fdroid/seeded-build.log` 和 `rv-linux-cross-021ca8df/fdroid-prebuild-interrupted.log`。完整构建和 APK 验证仍待完成。

The restarted `prebuild` reached its 115-minute limit and exited 124 after staging the AOM debug archive and reaching step 145 of 362 in the AOM Release Ninja log. The continuation verifies the AOM package ABI hash and CMake source path before temporarily configuring the cached vcpkg CMake helper to reuse the AOM build directories. It restores the helper at prebuild exit. Both stages invoke `flutter/build_fdroid.sh`. The prebuild and Ninja log SHA-256 values are `58c8c21d73e25e18dfe58d0a93d4221f3a7177ac775731f8792d8afdf1bee14d` and `ca716278023f019c24721fc971eb0eba77ad21e1fc538a39e8618d2a03ce3c62`. [F-Droid timeout log](../flutter/build/app/outputs/flutter-apk/1.0.0+68-fdroid-4b2a6937/fdroid-x86_64-prebuild-timeout.log) · [AOM Release log](../flutter/build/app/outputs/flutter-apk/1.0.0+68-fdroid-4b2a6937/aom-release-timeout.log)

重启后的 `prebuild` 达到 115 分钟时限，以状态码 124 退出。此时 AOM Debug 静态库已安装至 vcpkg 暂存目录，AOM Release 的 Ninja 日志到达第 145 项，共 362 项。续跑先核对 AOM 包的 ABI 哈希和 CMake 源码路径，再临时调整缓存中的 vcpkg CMake 辅助模块，复用 AOM 构建目录。预构建退出时还原该模块。两个阶段均调用 `flutter/build_fdroid.sh`。预构建和 Ninja 日志的 SHA-256 分别为 `58c8c21d73e25e18dfe58d0a93d4221f3a7177ac775731f8792d8afdf1bee14d` 和 `ca716278023f019c24721fc971eb0eba77ad21e1fc538a39e8618d2a03ce3c62`。[F-Droid 超时日志](../flutter/build/app/outputs/flutter-apk/1.0.0+68-fdroid-4b2a6937/fdroid-x86_64-prebuild-timeout.log) · [AOM Release 日志](../flutter/build/app/outputs/flutter-apk/1.0.0+68-fdroid-4b2a6937/aom-release-timeout.log)

### Archived checks · 历史验证

An earlier Windows x64 Debug run used Rust 1.99.1 and Flutter 3.47.9. An isolated source copy resolved the locked Flutter packages and regenerated matching Rust and Dart bridge files. The application opened a responsive window with `--no-server` and loaded the core with SHA-256 `6b0049bd96992e354c0284323b2eadf1fb71757dbd03059e5da743a7a580da4f`. A local bridge test verified that concurrent HTTP requests to one URL each received the corresponding response.

此前的 Windows x64 Debug 验证使用 Rust 1.99.1 和 Flutter 3.47.9。独立源码副本成功解析锁定的 Flutter 依赖，并重新生成内容一致的 Rust 和 Dart 桥接文件。应用以 `--no-server` 打开可响应的窗口，加载的核心 SHA-256 为 `6b0049bd96992e354c0284323b2eadf1fb71757dbd03059e5da743a7a580da4f`。本机桥接测试确认，发往同一 URL 的并发 HTTP 请求各自收到对应响应。

That Debug run passed 113 Flutter tests. A later run with the archived Windows protocol MSI core passed 115 Flutter tests. Earlier Flutter analysis recorded 292 warnings or informational findings.

该 Debug 构建通过 113 项 Flutter 测试。之后使用 Windows 协议版 MSI 归档核心运行时，通过了 115 项 Flutter 测试。此前的 Flutter 静态分析记录了 292 条警告或提示。

The earlier serial Rust suites passed 336 core tests, 135 `hbb_common` tests, four address tests and ten portable packer tests, with five ignored. Windows linked the optional core with `flutter,hwcodec,vram` using vcpkg's cached native packages. Android resources compiled with AAPT2, both Android shell scripts passed Bash syntax checks, and 22 iOS icon and launch images matched the asset catalog.

此前的 Rust 串行测试通过 336 项核心测试、135 项 `hbb_common` 测试、4 项地址测试和 10 项便携打包器测试，另有 5 项忽略。Windows 使用 vcpkg 缓存的原生库链接了启用 `flutter,hwcodec,vram` 的核心。Android 资源通过 AAPT2 编译，两份 Android 脚本通过 Bash 语法检查，iOS 资源目录中的 22 张图标及启动图片通过校验。

The `hwcodec` commit `778df1f9` has no repository-level license file or Cargo license field. Its SDK copies retain separate terms. AMD AMF includes its MIT license and standards notice. Intel Media SDK includes its MIT license and carries BSD-style notices in its sample sources. The five `nv-codec-headers` headers and nine NVIDIA Video Codec SDK sample files each carry a permissive license notice. The redistribution terms for `hwcodec`'s own code remain unverified. [Pinned source](https://github.com/rustdesk-org/hwcodec/tree/778df1f99597722473b29443bac22ae6c23946fe) · [AMD AMF notice](../third_party/hwcodec/externals/AMF_v1.4.35/LICENSE.txt) · [Intel Media SDK notice](../third_party/hwcodec/externals/MediaSDK_22.5.4/LICENSE)

`hwcodec` 提交 `778df1f9` 的仓库根目录没有许可证文件，Cargo 清单也没有许可证字段。随附 SDK 源码保留各自的许可条款。AMD AMF 包含 MIT 许可证及标准相关声明。Intel Media SDK 包含 MIT 许可证，示例源码还带有 BSD 类许可声明。五个 `nv-codec-headers` 头文件与九个 NVIDIA Video Codec SDK 示例文件均带有宽松许可声明。`hwcodec` 自有代码的再分发条款仍未核实。[固定源码](https://github.com/rustdesk-org/hwcodec/tree/778df1f99597722473b29443bac22ae6c23946fe) · [AMD AMF 声明](../third_party/hwcodec/externals/AMF_v1.4.35/LICENSE.txt) · [Intel Media SDK 声明](../third_party/hwcodec/externals/MediaSDK_22.5.4/LICENSE)

### Android API 21 link rebuild · Android API 21 链接重建

The API 21 link rebuild used the archived Cargo lockfile `89fd6860…8e0e` and source archive SHA-256 `bc98638431dbdeee8e63ee561bc4bb55f221cf87e9a751f11fc71a9267bfc178`. The package hashes and runtime results below identify builds from that source archive.

API 21 链接重建使用归档锁文件 `89fd6860…8e0e`，源码包 SHA-256 为 `bc98638431dbdeee8e63ee561bc4bb55f221cf87e9a751f11fc71a9267bfc178`。下列安装包哈希和运行结果均对应这份源码归档。

The ARM64 Release APK from this snapshot has SHA-256 `9b0495c516ce9ef834db4b9ec127bd14668d50bc67897608a551998fcb667cd4`. It contains the original brush launcher resources, the Flutter AOT snapshot and four native libraries for `arm64-v8a`. The unsigned APK passed the `com.blue.rustviewer`, `1.0.0+68`, min SDK 24, target SDK 36 and 16 KiB ZIP alignment checks. The native core's 326 strong imports resolved against the NDK API 21 stubs and the packaged C++ runtime. The locally test-signed copy installed on API 27 and the pulled copy matched SHA-256 `455cd54852a9915ecc3c0a0d9b3641cff82e82e9aa876d72531a2f7e45a4704a`. Reports are in `rv-api21-recovery/api21-current-artifacts` and `rv-api21-recovery/api21-current-api27-runtime`.

此快照构建的 ARM64 Release APK 的 SHA-256 为 `9b0495c516ce9ef834db4b9ec127bd14668d50bc67897608a551998fcb667cd4`。包内含原创画笔启动器资源、Flutter AOT 快照及四个 `arm64-v8a` 原生库。未签名 APK 通过 `com.blue.rustviewer`、`1.0.0+68`、最低 SDK 24、目标 SDK 36 和 16 KiB ZIP 对齐检查。核心的 326 个强导入符号均可在 NDK API 21 存根及包内 C++ 运行库中解析。本地测试签名副本已安装到 API 27，拉回文件的 SHA-256 为 `455cd54852a9915ecc3c0a0d9b3641cff82e82e9aa876d72531a2f7e45a4704a`，与签名输入一致。报告位于 `rv-api21-recovery/api21-current-artifacts` 和 `rv-api21-recovery/api21-current-api27-runtime`。

The same API 27 installation opened a direct session via a warm URI and displayed the local VP8 fixture. Android exposed the incoming chat reply and the sent message through its accessibility hierarchy. The keyboard opened for input and dismissed on Back. The local peer received the exact retained draft. Evidence is in `rv-api21-recovery/api21-current-api27-runtime` and `rv-api21-recovery/api21-chat-peer-r5.log`.

同一 API 27 安装副本在应用运行时通过 URI 建立直连会话，并显示本地 VP8 测试源。Android 无障碍树读到了收到的回复和发出的消息。输入时键盘弹出，按返回键后收起，本地对端收到保留的完整草稿。证据位于 `rv-api21-recovery/api21-current-api27-runtime` 和 `rv-api21-recovery/api21-chat-peer-r5.log`。

The API 27 screen-sharing probe reached the consent screen with no active MediaProjection. After a single-core cold boot, the package manager listed the installed APK while user 0 remained in `BOOTING`. Activity resolution and the UI hierarchy were unavailable. The Cortex-A57 retry logged `sys.boot_completed=1` and then exited before the host probe could resolve `MainActivity`. The restart evidence is in `rv-api21-recovery/api27-arm64-projection-restart-evidence.tar.gz`, SHA-256 `737dafcba7232a55f577ced93666d401ed8e34d5a71f6aa9d39439fe9b634345`.

API 27 投屏探针到达授权界面，MediaProjection 当时尚未启动。单核冷启动后，包管理器列出已安装的 APK，但用户 0 仍处于 `BOOTING`，无法解析 Activity 或读取界面层级。Cortex-A57 复测记录了 `sys.boot_completed=1`，随后模拟器退出，宿主探针未能解析 `MainActivity`。重启证据位于 `rv-api21-recovery/api27-arm64-projection-restart-evidence.tar.gz`，SHA-256 为 `737dafcba7232a55f577ced93666d401ed8e34d5a71f6aa9d39439fe9b634345`。

The host-GPU retry with QEMU's `virt` machine and host audio disabled reported `sys.boot_completed=1`. The package readiness check expired before APK installation, and Android logged signal 11 in the `omx@1.0-service` media codec process. The three host-GPU attempts are archived in `rv-api21-recovery/api27-arm64-host-gpu-projection-evidence.tar.gz`, SHA-256 `bd542a7e649618f75dabcedbfe4c5eaaeac08948d2f38a2ad530541023fe8067`.

改用宿主 GPU、QEMU `virt` 机型并关闭宿主音频后，API 27 复测记录了 `sys.boot_completed=1`。软件包就绪检查在安装 APK 前超时，Android 日志记录了媒体编解码进程 `omx@1.0-service` 的信号 11。三轮宿主 GPU 测试归档为 `rv-api21-recovery/api27-arm64-host-gpu-projection-evidence.tar.gz`，SHA-256 为 `bd542a7e649618f75dabcedbfe4c5eaaeac08948d2f38a2ad530541023fe8067`。

The longer API 27 host-GPU retry verified all 410 original ZIP entries in the installed test-signed ARM64 APK. `MainActivity` resumed and Flutter completed FFI initialization as PID 3059. The probe enabled Direct IP Access and reached the screen-capture confirmation after approving the overlay permission. The emulator reported unresponsive vCPU threads and ADB disconnected at the confirmation tap. MediaProjection still showed `null` in the last capture. The evidence archive is `rv-api21-recovery/api27-arm64-host-gpu-r8-evidence.tar.gz`, SHA-256 `1a43d194940287fb1c23de0aaad5ed8109a26b8170b28495f71d5503ba4ca527`.

延长 API 27 宿主 GPU 复测窗口后，安装的 ARM64 测试签名 APK 与原包的 410 个 ZIP 条目全部匹配。`MainActivity` 恢复到前台，Flutter 在 PID 3059 完成 FFI 初始化。探针开启直连，并在同意悬浮窗权限后到达投屏确认界面。模拟器报告 vCPU 线程无响应，ADB 在点击确认时断开。最后一次采样中的 MediaProjection 仍为 `null`。证据归档为 `rv-api21-recovery/api27-arm64-host-gpu-r8-evidence.tar.gz`，SHA-256 为 `1a43d194940287fb1c23de0aaad5ed8109a26b8170b28495f71d5503ba4ca527`。

The multithreaded TCG retry with a writable AVD matched the same installed APK hash and resumed `MainActivity` as PID 2677. It hit the same emulator vCPU hang at the screen-capture confirmation. ADB exited with status 255 and the last MediaProjection sample was `null`. The evidence archive is `rv-api21-recovery/api27-arm64-host-gpu-r9-evidence.tar.gz`, SHA-256 `babc1cb702dd6970d29d985ed7b608b37a4d72e745824a66bebab7b6654cf1f4`.

改用多线程 TCG 及可写 AVD 后，复核了同一安装包哈希，`MainActivity` 以 PID 2677 恢复到前台。投屏确认时再次出现模拟器 vCPU 无响应，ADB 以状态 255 退出，最后一次采样的 MediaProjection 为 `null`。证据归档为 `rv-api21-recovery/api27-arm64-host-gpu-r9-evidence.tar.gz`，SHA-256 为 `babc1cb702dd6970d29d985ed7b608b37a4d72e745824a66bebab7b6654cf1f4`。

With `swiftshader_indirect`, the API 27 retry verified the same APK hash and recorded `MainActivity` in the foreground and Flutter FFI initialization as PID 2621. The capture setup reached RustViewer's `OK` confirmation. The emulator then reported unresponsive vCPU threads and ADB went offline during the next UI hierarchy query. The last MediaProjection sample was `null`. The evidence archive has SHA-256 `8a73923b1ba7d24a342c0082a40af572642fbcbde345a85767f0e69b957bd043`. [API 27 software rendering evidence](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-api21-link/api27-arm64-software-gpu-r10-evidence.tar.gz)

使用 `swiftshader_indirect` 的 API 27 复测核对了同一 APK 哈希，并记录 `MainActivity` 在前台、Flutter 在 PID 2621 完成 FFI 初始化。投屏流程到达 RustViewer 的 `OK` 确认界面。随后模拟器报告 vCPU 线程无响应，下一次读取界面层级时 ADB 离线。最后一次采样的 MediaProjection 为 `null`。证据归档的 SHA-256 为 `8a73923b1ba7d24a342c0082a40af572642fbcbde345a85767f0e69b957bd043`。[API 27 软件渲染证据](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-api21-link/api27-arm64-software-gpu-r10-evidence.tar.gz)

The second Cortex-A57 retry resolved `MainActivity` while user 0 was `RUNNING_UNLOCKING`. The display still showed “Android is starting…” and the activity service became unavailable before the app could resume. The kernel and Android logs record audio service crashes and system ANRs. The logs and screenshot are in `rv-api21-recovery/api27-arm64-projection-boot-evidence.tar.gz`, SHA-256 `dbfcb4856a0757fde43a5fd4b8722d08c8013e32d35685fa71adfb53f7d8c73f`.

第二次 Cortex-A57 复测在用户 0 处于 `RUNNING_UNLOCKING` 时解析到 `MainActivity`。界面仍显示“Android is starting…”，应用进入前台前，Activity 服务已无法访问。内核和 Android 日志记录了音频服务崩溃及系统 ANR。日志和截图位于 `rv-api21-recovery/api27-arm64-projection-boot-evidence.tar.gz`，SHA-256 为 `dbfcb4856a0757fde43a5fd4b8722d08c8013e32d35685fa71adfb53f7d8c73f`。

A retry with host audio disabled reported `sys.boot_completed=1`. Android's Watchdog killed `system_server` while ActivityManager was blocked. The package and activity services disappeared, and the guest audio HAL logged `SIGSEGV`. A later readiness probe briefly resolved `MainActivity` with user 0 `RUNNING_UNLOCKED`, then `wm size` failed before the projection flow could start. The startup and service probes are in `rv-api21-recovery/api27-arm64-projection-no-audio-evidence.tar.gz`, SHA-256 `d67ad802e1a7cb85898fcf86aa003a4d1ef48a6d468c266c12c8bd3220612bda`. The readiness transcript is in `rv-api21-recovery/api27-arm64-projection-no-audio-readiness.zip`, SHA-256 `a6b01514f5a2b62db8c624fb2bc35e7730ab262f6646fa3b32c76304537b10e8`.

关闭宿主音频后复测，模拟器报告 `sys.boot_completed=1`。ActivityManager 阻塞后，Android Watchdog 终止 `system_server`，软件包及 Activity 服务消失，来宾音频 HAL 也记录了 `SIGSEGV`。随后探针曾在用户 0 处于 `RUNNING_UNLOCKED` 时解析到 `MainActivity`，但启动投屏流程前 `wm size` 调用失败。启动与服务探针位于 `rv-api21-recovery/api27-arm64-projection-no-audio-evidence.tar.gz`，SHA-256 为 `d67ad802e1a7cb85898fcf86aa003a4d1ef48a6d468c266c12c8bd3220612bda`。就绪记录位于 `rv-api21-recovery/api27-arm64-projection-no-audio-readiness.zip`，SHA-256 为 `a6b01514f5a2b62db8c624fb2bc35e7730ab262f6646fa3b32c76304537b10e8`。

The ARMv7 Release APK has SHA-256 `2d684d6d24d5b8af201a5cf0d4ec4146588938eaddfcf4cc68722a7c1bc0b03d`. It passed the same APK checks and all 329 core strong imports resolved at API 21. Its core and C++ runtime have 4 KiB ELF load alignment. The API 24 emulator matched installed SHA-256 `bf83076944117ecd37050adb079a6ac53cfc39063f6eafc16564c9ba633624a3`. `MainActivity` resumed as PID 2353, Flutter completed FFI initialization, and Android exposed the Connection screen after dismissing a system ANR dialog. The startup log contains no `UnsatisfiedLinkError`. Evidence is in `rv-api21-recovery/api21-current-api24-runtime`.

ARMv7 Release APK 的 SHA-256 为 `2d684d6d24d5b8af201a5cf0d4ec4146588938eaddfcf4cc68722a7c1bc0b03d`。APK 通过了相同的校验，核心的 329 个强导入符号均在 API 21 环境下得到解析。其核心与 C++ 运行库的 ELF 加载段按 4 KiB 对齐。API 24 模拟器上的安装副本 SHA-256 为 `bf83076944117ecd37050adb079a6ac53cfc39063f6eafc16564c9ba633624a3`，与测试签名输入一致。`MainActivity` 以 PID 2353 恢复，Flutter 完成 FFI 初始化。关闭系统的无响应弹窗后，Android 可访问连接页，启动日志未出现 `UnsatisfiedLinkError`。证据位于 `rv-api21-recovery/api21-current-api24-runtime`。

The API 24 device streamed its installed APK back to the host, which rechecked the same SHA-256 with `MainActivity` in the foreground. Android reported RustViewer as the MediaProjection owner. After the Android first-use fullscreen prompt was dismissed, the Windows MSI core `7fd0819d…c561` decoded both marker layouts in two `540×960` VP8 frames over a direct session. The initial capture, including the prompt, and the passing frame hashes are in `rv-api21-recovery/api21-current-api24-runtime/projection/immersive-prompt` and `projection/verification.json`.

API 24 设备把已安装 APK 的字节传回宿主，在 `MainActivity` 位于前台时复核了同一 SHA-256。Android 报告 MediaProjection 归 RustViewer 所有。关闭 Android 首次全屏提示后，Windows MSI 核心 `7fd0819d…c561` 通过直连解出两张 `540×960` VP8 帧，两种标记各出现一次。带提示的首轮采样和通过后的帧哈希见 `rv-api21-recovery/api21-current-api24-runtime/projection/immersive-prompt` 及同一 `projection` 目录下的 `verification.json`。

The x86_64 Release APK has SHA-256 `742e0885477dfa85953af6360d2acbde6c8319480b0efc555a123afbb117d6ee`. It passed the same APK checks and all 257 core strong imports resolved at API 21. All x86_64 and ARM64 ELF load segments have at least 16 KiB alignment. x86_64 runtime verification is pending.

x86_64 Release APK 的 SHA-256 为 `742e0885477dfa85953af6360d2acbde6c8319480b0efc555a123afbb117d6ee`。APK 通过了相同的校验，核心的 257 个强导入符号均在 API 21 环境下得到解析。x86_64 和 ARM64 的 ELF 加载段均至少按 16 KiB 对齐。x86_64 运行验收仍待完成。

The Noble API 34 run verified the test APK SHA-256 `a055ed853d7a3056395d8954d00b21e6782f9c8230a249380bebbea1408d5ea9` on the host. Android reached `init`, and ADB remained offline. The outer Noble guest rebooted before installation or playback capture. The recovery archive `rv-api21-recovery/noble-reboot-r2-evidence.tar.gz` contains the Android, kernel and build logs and has SHA-256 `550f1b05562921e367dc5452562812294c456ad6b7933a044b95e0b90b806f39`.

Noble 的 API 34 测试在宿主核对了测试 APK 的 SHA-256 `a055ed853d7a3056395d8954d00b21e6782f9c8230a249380bebbea1408d5ea9`。Android 启动至 `init`，ADB 仍处于离线状态。外层 Noble 来宾在安装和播放采集之前重启。恢复归档 `rv-api21-recovery/noble-reboot-r2-evidence.tar.gz` 收录了 Android、内核及构建日志，SHA-256 为 `550f1b05562921e367dc5452562812294c456ad6b7933a044b95e0b90b806f39`。

The first Noble KVM retry stopped before boot because it selected an older APK and failed the input hash check. Its log archive is `rv-api21-recovery/android34-rustviewer-kvm-r7-evidence.tar.gz`, SHA-256 `8802fbad5a664a6bc9c6ab46426a793e9a0b5b13a29db91f6aedfff93ec57d64`. The next run verified the current x86_64 test-signed APK, SHA-256 `693fa983ca1d92878bbbac50f4033a859beebcb7bd265d3b27cf667e5ece6f27`, and started the API 34 kernel with KVM 12. Android reached `post-fs`, logged read-only `/cache` errors and remained offline in ADB when the 1,800-second readiness check expired before installation. The evidence archive has SHA-256 `56b8a4bc02cbdd81c1ddaa4e21e94b4969f71a1c60df4522da4665b81aac46db`. [API 34 KVM evidence](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/android34-rustviewer-kvm-r8-evidence.tar.gz)

Noble 首轮 KVM 复测选中了较早的 APK，输入哈希校验失败，模拟器未启动。日志归档为 `rv-api21-recovery/android34-rustviewer-kvm-r7-evidence.tar.gz`，SHA-256 为 `8802fbad5a664a6bc9c6ab46426a793e9a0b5b13a29db91f6aedfff93ec57d64`。下一轮核对了当前 x86_64 测试签名 APK 的 SHA-256 `693fa983ca1d92878bbbac50f4033a859beebcb7bd265d3b27cf667e5ece6f27`，并用 KVM 12 启动 API 34 内核。Android 进入 `post-fs`，日志出现 `/cache` 只读错误。1,800 秒就绪检查结束时 ADB 仍离线，尚未安装 APK。证据归档的 SHA-256 为 `56b8a4bc02cbdd81c1ddaa4e21e94b4969f71a1c60df4522da4665b81aac46db`。[API 34 KVM 证据](../flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-021ca8df/android34-rustviewer-kvm-r8-evidence.tar.gz)

On the Windows x86_64 host, the API 34 ARM64 system image matched Google's SHA-1 `d9f2011131919abe952814e041f16f317242c3fa`. The Emulator 35.1.21 launcher rejected the cross-architecture AVD. Direct TCG runs with engines 35.1.21 and 37.2.13 reached `/init`, which exited with signal 11 before package service or APK installation. The boot log archive `rv-api21-recovery/api34-arm64-windows-boot-evidence.tar.gz` has SHA-256 `72461c77fbc006e0877dad6c07364d4fd078441142e331c122864c8b820bff9d`.

Windows x86_64 宿主上的 API 34 ARM64 系统镜像与 Google 提供的 SHA-1 `d9f2011131919abe952814e041f16f317242c3fa` 一致。Emulator 35.1.21 启动器拒绝了跨架构 AVD。直接用 35.1.21 和 37.2.13 的引擎以 TCG 启动时，均运行至 `/init`，随后该进程因信号 11 退出，当时软件包服务尚未就绪，也未安装 APK。启动日志归档 `rv-api21-recovery/api34-arm64-windows-boot-evidence.tar.gz` 的 SHA-256 为 `72461c77fbc006e0877dad6c07364d4fd078441142e331c122864c8b820bff9d`。

The Windows API 30 ARM64 fallback matched Google's image SHA-1 `e96298145a5e0bfd6da4816f51b06c520d8dba72`. It reached ADB with the `max` CPU model, but `zygote` repeatedly exited with signal 11 before package service. The Cortex-A57 retry also recorded `zygote` exits with signal 11. The boot logs and Android crash buffer are in `rv-api21-recovery/api30-arm64-windows-boot-evidence.tar.gz`, SHA-256 `c0945b22b79f9bbbcda796b266c000f38bcc093698b2b7ed3a376193a7ad522b`.

Windows API 30 ARM64 后备环境的镜像与 Google 提供的 SHA-1 `e96298145a5e0bfd6da4816f51b06c520d8dba72` 一致。使用 `max` CPU 模型时 ADB 已连通，但 `zygote` 在软件包服务就绪前反复因信号 11 退出。Cortex-A57 复测也记录到 `zygote` 因信号 11 退出。启动日志和 Android 崩溃缓冲区收录在 `rv-api21-recovery/api30-arm64-windows-boot-evidence.tar.gz`，SHA-256 为 `c0945b22b79f9bbbcda796b266c000f38bcc093698b2b7ed3a376193a7ad522b`。

## Archived packages · 归档安装包

Archive paths refer to locally retained build bundles. The earlier README revision records checksums for the calendar migration, dependency cleanup, configuration and IPC builds, and the original releases. [English archive](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/README.md) · [中文归档](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/README-ZH.md)

归档路径对应本地保留的构建产物。此前版本的 README 记录了时间迁移、依赖精简、配置与 IPC 构建及原始发行版的校验值。[English archive](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/README.md) · [中文归档](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/README-ZH.md)

The Windows protocol packages are under `flutter/build/windows/x64/1.0.0+68-material-expressive-protocol`. The Android protocol packages are under `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-protocol`.

Windows 协议包位于 `flutter/build/windows/x64/1.0.0+68-material-expressive-protocol`。Android 协议包位于 `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-protocol`。

| Material 3 Expressive protocol build 1.0.0+68 · 协议构建 | SHA-256 |
| --- | --- |
| `rustviewer-1.0.0-x64.msi` | `b64ce2561f635a6676a21ce26237e80987384062a1699f758e084cd86b1b65f7` |
| `rustviewer-1.0.0-portable.exe` | `a871733364e993da2fde548a4dfd17d21afb3166e20775321d139a376a728319` |
| `rustviewer-1.0.0-arm64-v8a-unsigned.apk` | `1a823622e6561c10d5dcb829b35f53269089df63140029f09543c923d2ab93fa` |
| `rustviewer-1.0.0-armeabi-v7a-unsigned.apk` | `77a684c65476ab063ddbccba433c4945afc60b2c74ab6899d333ae26ba8332f3` |
| `rustviewer-1.0.0-x86_64-unsigned.apk` | `d49b6159c099ab438206c5d65f0784196e6e079bcb298f848b4750b6784ed2bd` |

The API 21 packages and their verification report `verification.json` are under `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-api21-link`.

API 21 安装包及其校验报告 `verification.json` 位于 `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-api21-link`。

| Android 1.0.0+68 API 21 link rebuild · API 21 链接重建 | SHA-256 |
| --- | --- |
| `rustviewer-1.0.0-arm64-v8a-unsigned.apk` | `9b0495c516ce9ef834db4b9ec127bd14668d50bc67897608a551998fcb667cd4` |
| `rustviewer-1.0.0-armeabi-v7a-unsigned.apk` | `2d684d6d24d5b8af201a5cf0d4ec4146588938eaddfcf4cc68722a7c1bc0b03d` |
| `rustviewer-1.0.0-x86_64-unsigned.apk` | `742e0885477dfa85953af6360d2acbde6c8319480b0efc555a123afbb117d6ee` |

## Interface symbols · 界面图标

RustViewer uses Google Material Symbols Rounded 2.978 for its Flutter interface, Android status notification and Android floating menu. The Flutter font retains the fill, grade, optical-size and weight axes. Framework and plugin controls that reference `MaterialIcons` or `CupertinoIcons` receive Rounded glyphs through fonts mapped to those controls' codepoints. Platform and OIDC provider names accompany the symbols. The launcher and tray retain the RustViewer paintbrush mark, and the keyboard layout picker shows the physical key arrangements. [Font source and license](../flutter/assets/licenses/material-symbols.txt) · [Android floating menu](../flutter/android/app/src/main/res/drawable/floating_window.xml)

RustViewer 的 Flutter 界面、Android 状态通知和浮动菜单使用 Google Material Symbols Rounded 2.978。Flutter 字体保留填充、级别、光学尺寸和字重四个轴。引用 `MaterialIcons` 或 `CupertinoIcons` 的框架和插件控件通过码位映射获得 Rounded 字形。平台和 OIDC 服务使用名称配合图标辨识。启动器和托盘保留 RustViewer 画笔标志，键盘布局选择器显示实际按键布置。[字体来源和许可](../flutter/assets/licenses/material-symbols.txt) · [Android 浮动菜单](../flutter/android/app/src/main/res/drawable/floating_window.xml)

### Release verification · 发行验收

The Windows x64 release was checked at 520 and 850 logical pixels. The narrow home view displayed platform names, the remote ID hint and the wrapped connection status. The dark settings view opened from Home and returned to Home after the account dialog closed. Google, GitHub and Microsoft each appeared on one line in the account dialog using a local provider-list fixture. Flutter passed 108 tests, including the provider button layout. The Windows release kernel referenced 156 primary Rounded codepoints and 14 mapped framework codepoints. An outline comparison verified all 170 against the upstream font.

Windows x64 发行版以 520 和 850 逻辑像素宽度实拍。窄版首页显示了平台名称、远程 ID 提示和换行后的连接状态。深色模式可从首页进入设置，关闭账户弹窗后返回首页。登录服务列表来自本地测试接口，Google、GitHub 和 Microsoft 均单行显示。Flutter 通过 108 项测试，其中包括登录服务按钮的布局测试。Windows 发行内核引用 156 个主 Rounded 码位和 14 个框架映射码位，170 个字形的轮廓都与上游字体一致。

Windows archives are under `flutter/build/windows/x64/1.0.0+68-material-symbols-rounded`. The portable image and administrative MSI extraction each matched all 38 staged files by SHA-256. The MSI client authenticated over the direct, forced relay and fallback paths. A wrong password was rejected. Relay pairing increments for those four trials were `0`, `1`, `1` and `0`. Inputs are recorded in `rv-material-symbols-package-003c859fd66e4e4088aec20a2c66cdc7/inputs.json` and session logs in `rv-100-routes-69bd1080a0154090a089c81fb5708199` in the local validation directory.

Windows 归档位于 `flutter/build/windows/x64/1.0.0+68-material-symbols-rounded`。便携包和 MSI 管理解包的 38 个文件均与暂存区 SHA-256 一致。MSI 客户端通过直连、强制中继和自动回退认证，拒绝错误密码，四轮的中继配对增量分别为 `0`、`1`、`1`、`0`。本机验收目录中的 `rv-material-symbols-package-003c859fd66e4e4088aec20a2c66cdc7/inputs.json` 记录输入，`rv-100-routes-69bd1080a0154090a089c81fb5708199` 保留会话日志。

The MSI client reused the native window when a duplicate connection was opened from the foreground RustViewer main window, restoring the window from its minimized state. A second peer opened as a tab. Fullscreen covered the monitor and restored the original bounds. Moving the second tab to its own window used the existing authenticated connection. A reopened window restored the `1306×764` dimensions with a 56-pixel cascade offset. A fixed four-color VP8 fixture yielded one toolbar and one tab menu. Earlier duplicate images came from a peer capturing the desktop that displayed its own session. See `rv-r12-tabs-ir90bo8t/fullscreen.png` and `rv-r12-tabs-oh__d22k/verification.json` and `split-menu.png`.

从前台 RustViewer 主窗口发起重复连接时，MSI 客户端复用会话窗口并将其从最小化状态恢复到前台。第二个对端以标签页打开。进入全屏后覆盖显示器，退出时恢复原窗口位置和尺寸。将第二个标签移到独立窗口时沿用已认证的连接。重开会话恢复了 `1306×764` 的窗口尺寸，并应用 56 像素级联偏移。使用固定四色 VP8 画面复拍时，工具栏和标签菜单均只显示一次。早期截图中的重复画面来自对端捕获了显示同一会话的桌面。证据见 `rv-r12-tabs-ir90bo8t/fullscreen.png`、`rv-r12-tabs-oh__d22k/verification.json` 和同目录的 `split-menu.png`。

Separate file-transfer and camera sessions authenticated in the same MSI client. The file-transfer view rendered a folder and a 42-byte file, including size and local modification time. The camera view decoded the four-color fixture. A desktop chat session sent a message and rendered the reply. These checks used a local peer fixture. Evidence is in `rv-r12-tabs-i1iis27p` and `rv-r12-tabs-fmkauu3h`.

同一 MSI 客户端的文件传输和摄像头会话分别通过认证。文件传输界面显示了测试文件夹、42 字节文件及其大小和本地修改时间，摄像头窗口解码并显示了四色测试画面。桌面聊天发送消息并显示了对端回复。这些检查使用本地测试对端，证据位于 `rv-r12-tabs-i1iis27p` 和 `rv-r12-tabs-fmkauu3h`。

The desktop chat capture shows the disabled send icon with an empty input and the active icon after typing. Explorer displayed the original RustViewer paintbrush and the native Open and Stop service menu items. The menu and icon captures are in `rv-material-tray-epaz318w`.

桌面聊天截图显示了空输入时禁用的发送图标，以及输入内容后启用的图标。Windows 托盘显示 RustViewer 原创画笔和“打开”“停止服务”两项原生菜单。托盘证据位于 `rv-material-tray-epaz318w`。

The Windows Release core built with registry `tray-icon 0.22.0` registered the RustViewer icon with Explorer and opened the native context menu on right click. The menu showed Open and Stop service. The previous Git dependency passed the same check. The registry probe paired the new default-feature core with the archived Expressive runner. Evidence is in `rv-material-tray-2pwmr2qq` and `rv-material-tray-t6iplgzx`.

使用注册表 `tray-icon 0.22.0` 的 Windows Release 核心向 Explorer 注册了 RustViewer 图标，右击打开原生菜单，显示“打开”和“停止服务”。此前的 Git 依赖也通过同项检查。本轮将新默认特性核心与归档的 Expressive runner 搭配验证。证据位于 `rv-material-tray-2pwmr2qq` 和 `rv-material-tray-t6iplgzx`。

The tray's `image 0.25.10` dependency enables ICO and PNG. Both feature sets decoded the bundled 1024×1024 icon, Windows and Linux 256×256 ICO fallback, and macOS 60×60 PNG fallback to byte-identical RGBA pixels. From the PTY registry baseline, the locked production graph drops from 585 to 539 packages on Windows, 748 to 703 on Linux, 619 to 578 on macOS x64 and 615 to 577 on macOS ARM64. The Android and iOS graphs match the baseline. The lockfile SHA-256 is `f32aefdae51bfcb01f8cbae76c19811b48cf9086cb37c1497378bde7abcb90c8`. Evidence is in `rv-tray-image-bauz_ylh/production-verification.json`. [Manifest](../Cargo.toml) · [Tray icon loading](../src/tray.rs)

托盘的 `image 0.25.10` 依赖启用 ICO 和 PNG。两组特性解码随包 1024×1024 图标、Windows 和 Linux 的 256×256 ICO 后备图、macOS 的 60×60 PNG 后备图，所得 RGBA 像素逐字节相同。相对 PTY 注册表版基线，锁定生产图的包数在 Windows 从 585 降至 539，Linux 从 748 降至 703，macOS x64 从 619 降至 578，macOS ARM64 从 615 降至 577。Android 和 iOS 依赖图与基线一致。锁文件 SHA-256 为 `f32aefdae51bfcb01f8cbae76c19811b48cf9086cb37c1497378bde7abcb90c8`。证据位于 `rv-tray-image-bauz_ylh/production-verification.json`。[清单](../Cargo.toml) · [托盘图标加载](../src/tray.rs)

The ICO decoder enables BMP on all four desktop targets. On both macOS targets, `arboard` independently enables TIFF for clipboard images. [Clipboard manifest entry](../Cargo.toml)

四个桌面目标的 ICO 解码器均会启用 BMP。两个 macOS 目标的 `arboard` 单独为剪贴板图像启用 TIFF。[剪贴板依赖声明](../Cargo.toml)

With that lock, the Windows x64 Release core built in 8m 19s with SHA-256 `7ae71cbb0b1aae65a8a21f37ec27d5c669721ea35b576b80207edc0067a4ca4c`. `image 0.25.10`, `tao 0.35.0` and `tray-icon 0.22.0` passed the locked, offline `cargo check` for macOS ARM64. Native macOS menu-bar testing still requires a macOS host. Build logs are `rv-tray-image-windows-release.log` and `rv-tray-image-macos-check.log`.

使用该锁构建 Windows x64 Release 核心用时 8 分 19 秒，SHA-256 为 `7ae71cbb0b1aae65a8a21f37ec27d5c669721ea35b576b80207edc0067a4ca4c`。`image 0.25.10`、`tao 0.35.0` 和 `tray-icon 0.22.0` 通过了 macOS ARM64 的锁定离线 `cargo check`。macOS 菜单栏的原生运行验收仍需 macOS 主机。构建日志位于 `rv-tray-image-windows-release.log` 和 `rv-tray-image-macos-check.log`。

The Windows tray-image Release archive is under `flutter/build/windows/x64/1.0.0+68-material-expressive-tray-image`. Both distributions matched the 38 CMake installation files by SHA-256. Across the PTY registry and tray-image MSI payloads, the only checksum change was `librustviewer.dll`. The MSI SHA-256 is `8c32354773faac5033d984f32bb4d0a790a273537bc96b279f5808ea18608190`. The portable EXE SHA-256 is `9c188c908a11f9033905e0adea6336e99854116fda46697790077d05b57e254c`. The package input manifest is `rv-tray-image-windows-package-d82c25ad2d1c4a3a9a181bee184945a4/inputs.json`.

Windows 托盘图像精简版的 Release 归档位于 `flutter/build/windows/x64/1.0.0+68-material-expressive-tray-image`。两个发行包均与 CMake 安装清单中的 38 个文件逐项通过 SHA-256 核对。对比 PTY 注册表版和托盘图像精简版的 MSI 解包文件，只有 `librustviewer.dll` 的校验值发生变化。MSI 的 SHA-256 为 `8c32354773faac5033d984f32bb4d0a790a273537bc96b279f5808ea18608190`。便携 EXE 的 SHA-256 为 `9c188c908a11f9033905e0adea6336e99854116fda46697790077d05b57e254c`。打包输入见 `rv-tray-image-windows-package-d82c25ad2d1c4a3a9a181bee184945a4/inputs.json`。

Compared with the PTY registry Release archive, the Windows core shrank by 1,753,088 bytes, the MSI by 565,248 bytes and the portable EXE by 609,792 bytes. Explorer displayed the paintbrush from the MSI and from a copy of the MSI image with the bundled PNG removed. Both showed the native `Open` and `Stop service` items. The same MSI passed legacy plaintext and encrypted configuration checks, the four connection cases with relay pairing deltas `0`, `1`, `1` and `0`, and the authenticated loopback PTY check for UTF-8, 103×35 and shell exit code 23. Evidence is in `rv-material-tray-yci5ezai`, `rv-material-tray-t_vv7vki`, `rv-expressive-legacy-config-rvew5qlu`, `rv-100-routes-521abee7f5784a0cbd46aa8757eb94d2` and `rv-windows-terminal-session-_v6keh15/verification.json`.

与 PTY 注册表版 Release 归档相比，Windows 核心缩小 1,753,088 字节、MSI 缩小 565,248 字节、便携 EXE 缩小 609,792 字节。Explorer 在 MSI 解包映像和移除随包 PNG 的测试副本上都显示了画笔，并提供原生 `Open` 和 `Stop service` 菜单。该 MSI 还通过了旧明文及加密配置检查、四条连接路径及认证回环终端测试。四条路径的中继配对增量依次为 `0`、`1`、`1`、`0`，终端验证了 UTF-8、103×35 和 shell 退出码 23。证据位于 `rv-material-tray-yci5ezai`、`rv-material-tray-t_vv7vki`、`rv-expressive-legacy-config-rvew5qlu`、`rv-100-routes-521abee7f5784a0cbd46aa8757eb94d2` 和 `rv-windows-terminal-session-_v6keh15/verification.json`。

The Linux x64 tray-image Release core has SHA-256 `8b2d57f9c9e69f18139eab8761332892d25241dc4fab3530c395832c35f11926`. X11 and Weston each registered the packaged 1024×1024 PNG and the embedded 256×256 ICO in separate runs. The D-Bus icon pixels matched the expected assets in all four runs. Each registered one tray item with `Open` and `Stop service`, and a duplicate process exited with status 0 while the first stayed active. Evidence is in `rv-linux-flutter-release/guest-anh5aca_/serial.log`.

Linux x64 托盘图像精简版 Release 核心的 SHA-256 为 `8b2d57f9c9e69f18139eab8761332892d25241dc4fab3530c395832c35f11926`。X11 和 Weston 分别运行了随包 1024×1024 PNG 和内嵌 256×256 ICO 两项测试。四次运行公布在 D-Bus 上的图标像素均与对应资源一致，每次只注册一个托盘项，提供 `Open` 和 `Stop service` 菜单。重复进程均以状态 0 退出，首个进程保持运行。证据位于 `rv-linux-flutter-release/guest-anh5aca_/serial.log`。

The Linux X11 and Weston probes both exited before D-Bus registration. Startup logging identified the duplicate-process check in `guest-h8gk8ys5/serial.log`. `sysinfo 0.40.4` includes Linux tasks in `ProcessRefreshKind::nothing()` by default. Threads belonging to the current process can have the same executable and arguments as the main thread and different task IDs. The process check now excludes tasks, and the next tray probe starts a second instance to verify duplicate suppression after the original registers. [Process check](../src/common.rs) · [Tray entry point](../src/core_main.rs)

Linux X11 和 Weston 的托盘探针都在 D-Bus 注册前退出。`guest-h8gk8ys5/serial.log` 中的启动日志定位到重复进程检查。`sysinfo 0.40.4` 的 `ProcessRefreshKind::nothing()` 默认包含 Linux 线程。当前进程的工作线程可以与主线程具有相同的可执行文件和参数，同时具有不同的任务 ID。进程检查现已排除线程，下一轮托盘探针会在首个实例注册后启动第二个实例，验证重复实例仍被拦截。[进程检查](../src/common.rs) · [托盘入口](../src/core_main.rs)

The rebuilt Linux x64 Release core passed the tray tests in X11 and Weston. Each session reported one D-Bus registration and the native `Open` and `Stop service` actions. The 1024×1024 tray image matched the bundled paintbrush pixel for pixel. A second `--tray` process exited with code 0 while the first remained active. The tested core hash is `be5841944673d26ce77f781e145858071402870fea028e763364748573a67c35`. It was compiled before the `async-trait` manifest change. Evidence is in `rv-linux-flutter-release/guest-r6q3gpf0/serial.log`.

重建的 Linux x64 Release 核心在 X11 和 Weston 均通过托盘测试。两种会话分别只注册一次 D-Bus 项，并提供原生 `Open` 和 `Stop service` 菜单。1024×1024 托盘图像与内置画笔逐像素一致。第二个 `--tray` 进程以状态 0 退出，首个进程保持运行。本轮核心 SHA-256 为 `be5841944673d26ce77f781e145858071402870fea028e763364748573a67c35`，编译早于 `async-trait` 清单变更。证据见 `rv-linux-flutter-release/guest-r6q3gpf0/serial.log`。

The tray uses two application menu items, so its manifest no longer enables keyboard simulation for predefined GTK editing actions. The Linux whiteboard requests an undecorated overlay, so winit no longer builds Adwaita window decorations. The lockfile removes seven packages, including `libxdo 0.6.0`, `sctk-adwaita 0.10.1` and the older `tiny-skia 0.11.4`. Linux remote input still uses the existing `libxdo-sys` integration. [Manifest](../Cargo.toml) · [Tray](../src/tray.rs) · [Whiteboard](../src/whiteboard/linux.rs)

托盘使用两个应用自定义菜单项，清单已关闭 GTK 预置编辑操作所用的按键模拟。Linux 白板使用无边框覆盖窗口，winit 已关闭 Adwaita 窗口装饰。锁文件移除七个包，包括 `libxdo 0.6.0`、`sctk-adwaita 0.10.1` 和旧版 `tiny-skia 0.11.4`。Linux 远程输入继续使用现有 `libxdo-sys` 接入。[清单](../Cargo.toml) · [托盘](../src/tray.rs) · [白板](../src/whiteboard/linux.rs)

The trimmed lockfile SHA-256 is `db7d1fb5d052b33bf095f04b3b546e4f0b095b2a6831d7d099f74e50cea38cb0`. The Windows x64 locked offline library suite with `flutter,hwcodec,vram` passed 337 tests and skipped four. The successful run set the vcpkg paths after loading the Visual Studio environment. Evidence is in `rv-desktop-feature-trim-windows-retry.log`.

精简后锁文件的 SHA-256 为 `db7d1fb5d052b33bf095f04b3b546e4f0b095b2a6831d7d099f74e50cea38cb0`。Windows x64 使用 `flutter,hwcodec,vram` 运行锁定离线库测试，通过 337 项、跳过 4 项。通过的续测在加载 Visual Studio 环境后设置了 vcpkg 路径。证据见 `rv-desktop-feature-trim-windows-retry.log`。

The same lockfile resolved the production dependency trees offline for Windows and Linux x64, both macOS architectures, iOS ARM64 and all three Android release ABIs. The seven removed packages are absent from each tree. The Linux graph retains `libxdo-sys 0.11.0`, `tiny-skia 0.12.0` and `winit 0.30.13`. The trees are in `rv-desktop-feature-trim-graphs`.

同一锁文件离线解析了 Windows 和 Linux x64、两种 macOS 架构、iOS ARM64 和三个 Android 发行 ABI 的生产依赖树。八棵树均已移除这七个包，Linux 仍解析 `libxdo-sys 0.11.0`、`tiny-skia 0.12.0` 和 `winit 0.30.13`。各平台依赖树位于 `rv-desktop-feature-trim-graphs`。

The locked Linux x64 Release core with `linux-pkg-config,flutter` has SHA-256 `d7c3bcfb589adceea49ba3b1dcfad781f9c95884ac698c188c4609864d06193d`. The first guest run registered the tray on both X11 and Weston and passed the X11 whiteboard probe. Its asset directory lacked the Flutter tray PNG, which stopped the tray comparison. The repeat paired the new core with the previously verified Linux AOT and its matching assets. Each display session registered one tray item, reported the `Open` and `Stop service` menu, matched the 1024×1024 paintbrush pixel for pixel and kept the first process running when the duplicate exited with status 0. The X11 whiteboard again presented a 1600×900 borderless ARGB window with an empty input region, drew the green cursor received over IPC and exited with status 0. Evidence is in `rv-linux-flutter-release/guest-yxh6j35q/serial.log` and `rv-linux-flutter-release/guest-t56eiouc/serial.log`.

使用 `linux-pkg-config,flutter` 特性的锁定 Linux x64 Release 核心 SHA-256 为 `d7c3bcfb589adceea49ba3b1dcfad781f9c95884ac698c188c4609864d06193d`。首轮在 X11 和 Weston 均完成托盘注册，并通过 X11 白板检查。该轮资源目录缺少 Flutter 托盘 PNG，图标比对随即中止。续测将新核心与此前通过验证的 Linux AOT 及配套资源组合。两个会话均只注册一个托盘项，提供 `Open` 和 `Stop service` 菜单，1024×1024 图标与画笔逐像素一致。第二实例以状态 0 退出时，首个实例继续运行。X11 白板再次显示 1600×900 无边框 ARGB 窗口，输入区域为空，经 IPC 收到并绘制绿色光标，随后以状态 0 退出。证据位于 `rv-linux-flutter-release/guest-yxh6j35q/serial.log` 和 `rv-linux-flutter-release/guest-t56eiouc/serial.log`。

The Windows `1.0.0+68-material-expressive-desktop-trim` archive contains an MSI and portable EXE. Both match all 38 CMake installation files by SHA-256. The runner and portable packer report RustViewer `1.0.0+68` and retain the upstream copyright. The MSI license dialog uses the root AGPLv3 text. The MSI test preserved legacy plaintext and encrypted IDs, nested TOML and credentials. A separate run of the MSI client passed direct connection, forced relay, automatic relay fallback and wrong-password rejection with relay pairing deltas of `0, 1, 1, 0`. The MSI SHA-256 is `0c8dafcbd7098dde19e03fd79b1a67bc8a49f0b93b4d932ab97f7003ebe9a444` and the portable EXE SHA-256 is `3182e169c17974b3a70086571b927701945c5fad78c16c1f1672b9463064cb2d`. Evidence is in `rv-desktop-trim-windows-package-87df4952cc404fe7b366a19696715fa5/inputs.json`, `rv-expressive-legacy-config-axorq_31/verification.json` and `rv-100-routes-d4af2919f9a1498f882a76ac67228eec`.

Windows `1.0.0+68-material-expressive-desktop-trim` 归档含 MSI 和便携 EXE。两个包内的 38 个文件均与 CMake 安装清单逐项通过 SHA-256 比对。Runner 和便携打包器的产品名为 RustViewer，版本为 `1.0.0+68`，保留上游版权。MSI 许可对话框使用项目根目录的 AGPLv3 正文。MSI 验收保留了旧明文和加密配置中的 ID、嵌套 TOML 和凭据。另一次 MSI 客户端测试通过直连、强制中继、自动回退及错密拒绝，中继配对增量为 `0、1、1、0`。MSI SHA-256 为 `0c8dafcbd7098dde19e03fd79b1a67bc8a49f0b93b4d932ab97f7003ebe9a444`，便携 EXE SHA-256 为 `3182e169c17974b3a70086571b927701945c5fad78c16c1f1672b9463064cb2d`。证据位于 `rv-desktop-trim-windows-package-87df4952cc404fe7b366a19696715fa5/inputs.json`、`rv-expressive-legacy-config-axorq_31/verification.json` 和 `rv-100-routes-d4af2919f9a1498f882a76ac67228eec`。

The three locally built Android release APKs are under `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-symbols-rounded`. Each is unsigned and contains only its designated ABI. The package is `com.blue.rustviewer`, version `1.0.0` with code `68`, min SDK 24 and target SDK 36. All APKs passed 16 KiB ZIP alignment checks and both 64-bit ABIs passed ELF segment alignment checks. Each Android kernel referenced 160 primary Rounded codepoints and 14 mapped framework codepoints. All 174 outlines matched upstream. `rv-material-symbols/android-abi-release-81959e67c59a404d9f12f2774d8433df/verification.json` records the packaged library and font hashes.

本机构建的三个 Android 发行 APK 位于 `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-symbols-rounded`。每个 APK 均未签名且仅含指定 ABI。包名为 `com.blue.rustviewer`，版本为 `1.0.0`，版本号为 `68`，最低 SDK 为 24，目标 SDK 为 36。三个 APK 通过 16 KiB ZIP 对齐检查，两个 64 位 ABI 也通过 ELF 段对齐检查。每个 Android 发行内核引用 160 个主 Rounded 码位和 14 个框架映射码位，174 个字形的轮廓均与上游一致。`rv-material-symbols/android-abi-release-81959e67c59a404d9f12f2774d8433df/verification.json` 保存打包后的库和字体哈希。

The floating handle now consumes touch-down, move and release events so that the `ImageView` receives the full drag. Cancelling a drag docks the handle on the nearest edge. The three rebuilt unsigned APKs are under `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-symbols-rounded-floating-touch`. The package, version, SDK, ABI, signature, ZIP and ELF checks passed with matching native core and icon font hashes across the two archives. See `rv-material-symbols/android-abi-release-a221d1faec324116b1040423fb150089/verification.json`. [Floating window service](../flutter/android/app/src/main/kotlin/com/blue/rustviewer/FloatingWindowService.kt)

悬浮窗控件现在消费按下、移动和释放事件，使 `ImageView` 收到完整拖动手势。取消拖动时，控件停靠到最近的边缘。三个重建的未签名 APK 位于 `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-symbols-rounded-floating-touch`。包名、版本、SDK、ABI、签名状态及 ZIP 和 ELF 检查均通过。两个归档的原生核心与图标字体哈希按 ABI 一致。证据见 `rv-material-symbols/android-abi-release-a221d1faec324116b1040423fb150089/verification.json`。[悬浮窗服务](../flutter/android/app/src/main/kotlin/com/blue/rustviewer/FloatingWindowService.kt)

The API 33 x86_64 emulator went offline before the package service was available, so that run did not install the APK. The API 27 ARM64 run in `rv-android-rounded-f12t0ac8` verified the installed test-signed APK by hash. The follow-up in `rv-android-rounded-29mv3vop` also verified the hash and confirmed that the activity resumed. A System UI ANR interrupted both runs before notification and docking behavior could be verified.

API 33 x86_64 模拟器在包服务就绪前离线，该轮未安装 APK。`rv-android-rounded-f12t0ac8` 中的 API 27 ARM64 测试通过哈希确认了已安装的测试签名 APK。续测 `rv-android-rounded-29mv3vop` 也核对了安装哈希并确认 Activity 恢复。两轮均遇到系统界面无响应，截图未能确认通知和悬浮窗停靠行为。

The follow-up API 27 ARM64 probe in `rv-android-rounded-56kd0won` reached the package service and pushed the test-signed floating-touch APK. `pm install -r --abi arm64-v8a` exceeded the 360-second timeout. Runtime verification of the updated floating handle is pending.

后续 API 27 ARM64 探针 `rv-android-rounded-56kd0won` 等待包服务就绪，并推送了测试签名的悬浮窗修正版 APK。`pm install -r --abi arm64-v8a` 超过 360 秒超时，修正版悬浮窗的运行验收仍待完成。

### Expressive motion · Expressive 动效

The Windows x64 `1.0.0+68-material-expressive` archive pairs the Expressive Flutter interface with the `flutter,hwcodec,vram` Rust core. Each of the 38 portable and MSI administrative extraction files matched the Release staging directory by SHA-256. The four-color VP8 fixture confirmed all four collapsed toolbar docking edges, fullscreen and restoration, session closure and peer notification. In a separate interaction run, it confirmed eight expand and collapse cycles, reversal during expansion, arrow-key navigation and Escape in the display menu, custom zoom slider adjustment, the trackpad dialog, dragging the expanded toolbar and resizing the session window. Evidence is in `rv-expressive-toolbar-yefltacg`, `rv-expressive-toolbar-zrlqglxy` and `rv-r11-package-8233b10526d84bd18ad0c54e030a9e63/inputs.json`.

Windows x64 `1.0.0+68-material-expressive` 归档搭配 Expressive Flutter 界面和启用 `flutter,hwcodec,vram` 的 Rust 核心。便携包和 MSI 管理解包中的 38 个文件均与 Release 暂存目录的 SHA-256 一致。四色 VP8 测试确认了工具栏收起后的四边停靠、全屏和恢复、会话关闭及对端通知。单独的交互测试确认了八次展开与收起、展开中反向、显示菜单方向键和 Esc、自定义缩放滑块调节、触控板弹窗、展开态拖动和窄窗调整。证据位于 `rv-expressive-toolbar-yefltacg`、`rv-expressive-toolbar-zrlqglxy` 和 `rv-r11-package-8233b10526d84bd18ad0c54e030a9e63/inputs.json`。

The MSI administrative image passed direct connection, forced relay, automatic relay fallback and wrong-password rejection. Relay pairing increments were 0, 1, 1 and 0. The old plaintext and encrypted configuration fixtures retained their IDs and nested TOML, rejected a wrong password and accepted the stored credential. The encrypted file remained byte-identical when read. The route and configuration logs are in `rv-100-routes-5bba46b7f7b34635b95a40157078ab9b` and `rv-expressive-legacy-config-dm9zb1fq`.

MSI 管理解包客户端通过直连、强制中继、自动回退和错密拒绝，中继配对增量分别为 0、1、1 和 0。旧明文及旧加密配置保留了设备 ID 和嵌套 TOML，均拒绝错密并接受保存的凭据。读取旧加密配置时文件字节一致。连接及配置日志位于 `rv-100-routes-5bba46b7f7b34635b95a40157078ab9b` 和 `rv-expressive-legacy-config-dm9zb1fq`。

The Windows x64 archive `flutter/build/windows/x64/1.0.0+68-material-expressive-current` includes the `dirs 6.0.0` migration and the peer card changes. Each of the 38 portable and MSI administrative extraction files matched Release staging by SHA-256. The extracted MSI preserved both legacy configuration formats, accepted the stored credentials and rejected incorrect credentials. The current user profile's TOML hashes also matched before and after testing. Direct, forced relay, automatic fallback and wrong-password cases produced relay pairing deltas of 0, 1, 1 and 0. The core, portable EXE and MSI SHA-256 values are `df50294461db009edaed6266e545922aa039406dae7aed076d2f22f8662df6bd`, `b58e97b9d2b6d7cbf030d66135ad5916ae0e7a8752338b25a56a3a883fc508bf` and `4fa4010d92d2ad0a38ab41d5971e7e47c142a398e635a8bf217bb30646abdca5`. Evidence is in `rv-expressive-current-package-41a1899d869c476abed349dab98ad5e3/inputs.json`, `rv-expressive-legacy-config-zku8dbjd/verification.json` and `rv-100-routes-2a7887526cce46ec9a6ca522ec50933c`.

Windows x64 归档 `flutter/build/windows/x64/1.0.0+68-material-expressive-current` 包含 `dirs 6.0.0` 迁移和设备卡修订。便携包和 MSI 管理解包中的 38 个文件均与 Release 暂存目录的 SHA-256 一致。MSI 解包客户端保留两种旧配置，接受原凭据并拒绝错密，测试前后当前用户配置的 TOML 哈希一致。直连、强制中继、自动回退和错密四组的中继配对增量为 0、1、1 和 0。核心、便携 EXE 和 MSI 的 SHA-256 依次为 `df50294461db009edaed6266e545922aa039406dae7aed076d2f22f8662df6bd`、`b58e97b9d2b6d7cbf030d66135ad5916ae0e7a8752338b25a56a3a883fc508bf` 和 `4fa4010d92d2ad0a38ab41d5971e7e47c142a398e635a8bf217bb30646abdca5`。证据位于 `rv-expressive-current-package-41a1899d869c476abed349dab98ad5e3/inputs.json`、`rv-expressive-legacy-config-zku8dbjd/verification.json` 和 `rv-100-routes-2a7887526cce46ec9a6ca522ec50933c`。

The Windows x64 archive `flutter/build/windows/x64/1.0.0+68-material-expressive-tray` uses the standard Flutter entry point and the locked Release core with `flutter,hwcodec,vram`. The portable and MSI administrative images each match all 38 Release files by SHA-256. The extracted runner preserved plaintext and encrypted legacy configurations, accepted stored credentials, rejected incorrect credentials, and left the current profile's TOML hashes unchanged during the configuration probe. The core, portable EXE and MSI SHA-256 values are `bf9afb354005c16719ec827cefd5e9e9f48e3723c85ef135492e28d4f5bc0c03`, `4121b5cef994997e04bc0abe1cb76e9fe9cb1c52e0cec636c842e3929f471632` and `92b11f049e2b8bd844ae3f81ac0de80d1251f286d77f2daadc0337219903757b`. Evidence is in `rv-expressive-tray-package-1ace9f4527a3430fa75d03eb6ca3bad7/inputs.json` and `rv-expressive-legacy-config-8mfofn2c/verification.json`.

Windows x64 归档 `flutter/build/windows/x64/1.0.0+68-material-expressive-tray` 使用标准 Flutter 入口和启用 `flutter,hwcodec,vram` 的锁定 Release 核心。便携包和 MSI 管理解包各有 38 个文件与 Release 暂存的 SHA-256 一致。解包客户端保留了旧明文及加密配置，接受保存的凭据并拒绝错密，配置探针前后当前配置的 TOML 哈希一致。核心、便携 EXE 和 MSI 的 SHA-256 分别为 `bf9afb354005c16719ec827cefd5e9e9f48e3723c85ef135492e28d4f5bc0c03`、`4121b5cef994997e04bc0abe1cb76e9fe9cb1c52e0cec636c842e3929f471632` 和 `92b11f049e2b8bd844ae3f81ac0de80d1251f286d77f2daadc0337219903757b`。证据位于 `rv-expressive-tray-package-1ace9f4527a3430fa75d03eb6ca3bad7/inputs.json` 和 `rv-expressive-legacy-config-8mfofn2c/verification.json`。

The new MSI administrative image passed direct connection, forced relay, automatic relay fallback and wrong-password rejection with relay pairing deltas of 0, 1, 1 and 0. The authorized sessions authenticated and the wrong-password case ended without an authorized session. Evidence is in `rv-100-routes-a222a7cb8afe4112a271b4935302eccb`.

新 MSI 解包客户端通过直连、强制中继、自动回退和错密拒绝，中继配对增量依次为 0、1、1 和 0。前三组完成认证，错密组未建立授权会话。证据位于 `rv-100-routes-a222a7cb8afe4112a271b4935302eccb`。

The full-feature Release package also registered the paintbrush icon with Explorer. Its native context menu displayed Open and Stop service on right click. Screenshots and the menu reading are in `rv-material-tray-63ld1zbb`.

完整特性 Release 包也成功向 Explorer 注册了画笔图标。右击后，原生菜单显示“打开”和“停止服务”。截图及菜单读数位于 `rv-material-tray-63ld1zbb`。

The archived Windows core and the slim baseline ran the same grid, HTTP and transfer inputs twice each in the `old1`, `new1`, `new2`, `old2` order. The grid used a shared baseline Flutter snapshot to measure the core change. The 64 HTTP requests took 121–584 ms on Expressive and 452–468 ms on slim. All eight transfers matched the 128 relative paths, sizes, SHA-256 values and modification times. The per-run durations and RSS measurements are in [Windows measurements](windows-measurements.json).

Windows 归档核心与 slim 基线按 `old1`、`new1`、`new2`、`old2` 顺序各跑两轮相同的设备列表、HTTP 和传输输入。设备列表共享基线 Flutter 快照以测量核心变化。64 次 HTTP 请求在 Expressive 上耗时 121–584 ms，在 slim 上耗时 452–468 ms。八轮传输的 128 个相对路径、文件大小、SHA-256 和修改时间均匹配。逐轮耗时和 RSS 见 [Windows 测量记录](windows-measurements.json)。

With each build running its own Profile UI on the same engine, the 1,000-device grid build P95 was 28.98–34.03 ms on Expressive and 25.71–27.87 ms on slim. After moving hover updates to the painter, the same eight-scroll fixture measured 31.42–33.53 ms and 27.07–28.64 ms respectively. The regression remained across both comparisons. The viewport width was 408 logical pixels, and other guest workloads were active on the host. Both comparisons include the per-run RSS, timings and snapshot hashes. [Windows measurements](windows-measurements.json)

两套构建在同一引擎上各自运行 Profile 界面时，1,000 台设备列表的构建帧 P95 在 Expressive 上为 28.98–34.03 ms，在 slim 上为 25.71–27.87 ms。将悬停更新移入绘制后，同样八次滚动的测量值分别为 31.42–33.53 ms 和 27.07–28.64 ms，两次比较均观察到回归。逻辑视口宽 408 像素，宿主机同期有其他来宾负载。两次比较均保留逐轮 RSS、耗时及快照哈希。[Windows 测量记录](windows-measurements.json)

After removing duplicate platform tooltips and empty tag layers from grid cards, build P95 in the paired repeat was 23.94–28.60 ms on Expressive and 23.62–27.81 ms on slim. The ranges overlapped. RSS with the grid loaded was 226–229 MB and 215–222 MB respectively. The test kept the platform name visible and retained tag tooltips for cards with tags. [Windows measurements](windows-measurements.json)

设备卡去掉重复的平台提示和空标签层后，配对复测的构建帧 P95 在 Expressive 上为 23.94–28.60 ms，在 slim 上为 23.62–27.81 ms，两组区间重叠。列表加载后的 RSS 分别为 226–229 MB 和 215–222 MB。平台名称继续显示，有标签的卡片仍提供标签提示。[Windows 测量记录](windows-measurements.json)

Flutter's Windows Profile probe recorded build, raster and total frame times with reduced motion off. Total P95 was 6.26 ms across 543 frames during repeated toolbar toggles, 10.02 ms across 39 frames during reversal, and 6.88 ms across 146 frames during display menu interaction. One frame exceeded 16.67 ms. The four-edge run logged zero `ui::AXTree` errors. The interaction run logged 98 accessibility tree update errors. `rv-expressive-toolbar-zrlqglxy/frames.csv` and `timing.json` contain the samples and aggregate measurements.

Windows Flutter Profile 探针在系统动画开启时记录了构建、栅格化和总帧耗时。工具栏反复切换的 543 帧总耗时 P95 为 6.26 ms，反向操作的 39 帧为 10.02 ms，显示菜单操作的 146 帧为 6.88 ms。一帧超过 16.67 ms。四边停靠测试无 `ui::AXTree` 错误，连续交互测试记录了 98 条无障碍树更新错误。原始样本和汇总位于 `rv-expressive-toolbar-zrlqglxy/frames.csv` 和 `timing.json`。

With Windows client area animation disabled, two Profile runs verified toolbar collapse, reopening, display menu navigation and Escape. All 89 and 91 sampled frames respectively reported reduced motion. Build, raster and total P95 were 2.020, 2.705 and 5.930 ms on the first run, and 4.814, 4.188 and 10.801 ms on the repeat. Zero and two frames respectively exceeded 16.67 ms. The repeat verified authentication, `Peer close`, process exit and restoration of the Windows animation setting. The runs logged four and six `ui::AXTree` errors respectively. Screenshots, frame timings and logs are in `rv-expressive-toolbar-m0yk4ldf` and `rv-expressive-toolbar-ektbkbro`.

关闭 Windows 客户区动画后，两轮 Profile 测试均验证了工具栏收起、重新展开、显示菜单导航和 Esc。两轮采样的 89 帧和 91 帧均报告减动效。首轮的构建、栅格化和总帧 P95 分别为 2.020、2.705 和 5.930 ms，复测分别为 4.814、4.188 和 10.801 ms。超过 16.67 ms 的帧数分别为零和二。复测确认了认证、对端收到 `Peer close`、进程退出及恢复 Windows 动画设置。两轮分别记录四条和六条 `ui::AXTree` 错误。截图、帧时和日志位于 `rv-expressive-toolbar-m0yk4ldf` 和 `rv-expressive-toolbar-ektbkbro`。

The slim and Expressive Release packages used the same Flutter engine for a paired accessibility log check. Each ran 12 cycles of opening the display menu, pressing Down and dismissing it with Escape. Slim logged 61 additional `ui::AXTree` errors during the interaction and Expressive logged 62. Both authenticated and delivered `Peer close`. The logs and menu screenshots are in `rv-expressive-toolbar-88dvab79` and `rv-expressive-toolbar-uugy6cs9`. Screen reader behavior was outside this run.

slim 和 Expressive 发行包使用同一 Flutter 引擎进行了无障碍日志对照。两版各执行 12 轮打开显示菜单、按向下键及按 Esc 关闭。交互期间 slim 新增 61 条 `ui::AXTree` 错误，Expressive 新增 62 条。两版均认证成功并送达 `Peer close`。日志和菜单截图位于 `rv-expressive-toolbar-88dvab79` 和 `rv-expressive-toolbar-uugy6cs9`。读屏行为仍待单独实测。

Windows Active Accessibility (MSAA) exposed the toolbar's Display settings button for both the latest Expressive MSI and slim. In both packages the visible display menu's options were absent from the MSAA snapshots after opening the menu and pressing Down. The keyboard and Escape still operated the menu. Each package logged 61 additional AXTree errors over 12 cycles and delivered `Peer close`. The UI Automation query exposed `FLUTTERVIEW` only. The Flutter engine reports the first Expressive error from the accessibility bridge's second tree update, where Chromium's AXTree rejects a node with no parent in the resulting tree. The event that creates that update remains unconfirmed. Evidence is in `rv-expressive-toolbar-ueqygqst` and `rv-expressive-toolbar-nrgk34bo`.

Windows MSAA 在最新 Expressive MSI 和 slim 中都读到了工具栏的显示设置按钮。打开菜单和按下方向键后，屏幕上的菜单选项均未出现在两版的 MSAA 快照中。方向键和 Esc 仍可操作菜单。两版各在 12 轮中新增 61 条 AXTree 错误，均送达 `Peer close`。UI Automation 查询仅显示 `FLUTTERVIEW`。Expressive 首条错误出现在 Flutter 无障碍桥接的第二次树更新，Chromium AXTree 拒绝了更新后无父节点的节点。产生该更新的具体事件仍待定位。证据位于 `rv-expressive-toolbar-ueqygqst` 和 `rv-expressive-toolbar-nrgk34bo`。

The isolated Flutter app exposed both options in a stock `SubmenuButton` and a stock `PopupMenuButton` through MSAA with zero AXTree errors, using the same Release engine. A RustViewer build that moved the submenu trigger's tooltip label into an explicit semantics container still omitted the display options in MSAA and logged 51 errors. The label change was reverted. Evidence is in `rv-msaa-menubar-db1d88b558894bfe93d9567cb7b9d06b` and `rv-expressive-toolbar-6y2s1kbn`.

独立 Flutter 应用使用同一 Release 引擎，其原生 `SubmenuButton` 和 `PopupMenuButton` 均向 MSAA 暴露了两个选项，AXTree 错误为零。RustViewer 将子菜单触发按钮的 Tooltip 标签移入显式语义容器后，MSAA 仍缺少显示设置选项，并记录 51 条错误。该标签改动已撤回。证据位于 `rv-msaa-menubar-db1d88b558894bfe93d9567cb7b9d06b` 和 `rv-expressive-toolbar-6y2s1kbn`。

The same-engine sample also exposed both options from a `SubmenuButton` inside a horizontal scroll view with zero AXTree errors. Clicking the release toolbar immediately without the tooltip dwell produced 62 errors and still omitted the menu items from MSAA. A separate Release probe recorded Flutter's semantics tree with labels such as `Adjust window`, `Scale original`, and `Image quality` present during the open menu. The first rejected AXTree node was an unnamed node under the overlay's semantics parent, before the menu labels appeared. The app authenticated, delivered `Peer close` and exited. Evidence is in `rv-expressive-toolbar-pgnhhuue` and `rv-expressive-toolbar-svvs0yml`.

同引擎样例把 `SubmenuButton` 放进水平滚动区域后也能通过 MSAA 读到两个选项，AXTree 错误为零。直接点击发行版工具栏且跳过 Tooltip 悬停等待，仍记录 62 条错误，MSAA 快照依旧缺少菜单选项。另一次 Release 探针确认，菜单打开时 Flutter 语义树含 `Adjust window`、`Scale original` 和 `Image quality` 等标签。AXTree 首先拒绝了 Overlay 语义父节点下一个无标签的节点，早于菜单标签出现。应用完成认证、送达 `Peer close` 并退出。证据位于 `rv-expressive-toolbar-pgnhhuue` 和 `rv-expressive-toolbar-svvs0yml`。

Adding an explicit semantics boundary around the toolbar menu bar still left the menu options absent from MSAA and yielded 61 AXTree errors. The build delivered `Peer close` and exited. The boundary change was reverted. Evidence is in `rv-expressive-toolbar-7e7ao_2i`.

为工具栏菜单栏加上显式语义边界后，MSAA 仍缺少菜单选项并记录 61 条 AXTree 错误。该构建送达 `Peer close` 并退出。语义边界改动已撤回。证据位于 `rv-expressive-toolbar-7e7ao_2i`。

With the RustViewer runner and a secondary Flutter engine created by `desktop_multi_window`, all three standard menu controls exposed both options to MSAA and the engine logged zero AXTree errors. The probe moved the child window above its parent and confirmed each input hit its native window. Evidence is in `rv-msaa-subwindow-ae44c2bc0fff494b836a5ccfc07d53dc/build/input-rerun`.

使用 RustViewer runner 和 `desktop_multi_window` 创建的 Flutter 子引擎时，三种标准菜单控件均通过 MSAA 暴露两项选项，AXTree 错误为零。探针把子窗口置顶，并确认每次输入均命中子窗口。证据位于 `rv-msaa-subwindow-ae44c2bc0fff494b836a5ccfc07d53dc/build/input-rerun`。

Removing the session toolbar's nested Flutter overlay left the display options absent from MSAA. The first open and close cycle logged 10 AXTree errors, starting with the same rejected node 109, and the menu stayed visible after Escape. The nested overlay was restored. Evidence is in `rv-expressive-toolbar-w_o8t_df`.

移除会话工具栏的内层 Flutter Overlay 后，MSAA 依旧缺少显示菜单选项。首轮开关共记录 10 条 AXTree 错误，首条仍拒绝节点 109，按 Esc 后菜单依旧可见。已恢复内层 Overlay。证据位于 `rv-expressive-toolbar-w_o8t_df`。

The Release probe recorded the `SemanticsUpdateBuilder` input for an authenticated session. The first menu-opening update contains nodes 109 and 110, with 110 listed under 109 and neither reachable from the traversal root. The next update attaches the display options below that branch. The engine logged 53 errors during the menu probe. The session delivered `Peer close` and exited with code 0. The recorded update stream and MSAA snapshots are in `rv-expressive-toolbar-u7y0wf0n`.

Release 探针记录了已认证会话传给 `SemanticsUpdateBuilder` 的更新。打开菜单时，首帧提交的节点 109 和 110 无法从遍历树根节点到达，其中 110 是 109 的子节点。下一帧将显示菜单各项挂到该分支下。菜单探针期间，引擎记录 53 条错误。会话送达 `Peer close` 并以状态码 0 退出。更新流和 MSAA 快照位于 `rv-expressive-toolbar-u7y0wf0n`。

The expanded Release probe reproduced the first rejection at node 109 and logged 62 AXTree errors during 12 open, Down and Escape cycles. The first rejected update reports `traversalParent: -1` for both 109 and 110. At that point neither its physical parent 13 nor its menu anchor branch links to 109 in hit-test or traversal order. The tooltip in the preceding update is linked from its traversal parent. Three widget controls with nested overlays, scrolling and tooltip hover reached the menu entries from the traversal root after settling. Evidence is in `rv-expressive-toolbar-xcf2ritt` and `rv-toolbar-semantics-layout-test.log`.

扩展 Release 探针再次在节点 109 遇到首条拒绝。12 轮打开、按方向键向下和按 Esc 共记录 62 条 AXTree 错误。首条被拒更新中，节点 109、110 的 `traversalParent` 均为 `-1`，物理父节点 13 及菜单锚点分支在命中与遍历顺序中均未链接到 109。上一条更新中的 Tooltip 则成功链接到其遍历父节点。三个覆盖嵌套 Overlay、滚动和 Tooltip 悬停的 widget 对照，在稳定后均可从遍历根到达菜单选项。证据位于 `rv-expressive-toolbar-xcf2ritt` 和 `rv-toolbar-semantics-layout-test.log`。

The root Overlay experiment preserved Down, Escape and normal session exit. MSAA still exposed only the Display settings button, and the run logged 61 AXTree errors. The first rejected branch had a window-sized node and a 12 × 24 child. The experiment was reverted. Evidence is in `rv-expressive-toolbar-kamwhd33`.

根 Overlay 对照保留了方向键、Esc 和正常会话退出。MSAA 仍只暴露显示设置按钮，并记录 61 条 AXTree 错误。首个被拒分支包含一个与窗口同大的节点及其 12 × 24 的子节点。已撤回该实验改动。证据位于 `rv-expressive-toolbar-kamwhd33`。

The next Release capture recorded the portal identifiers on the physical semantics tree. The tooltip portal's child was linked to the Display settings anchor. The first menu portal child had a different identifier with no corresponding parent identifier among the published nodes. MSAA still omitted the display options and the engine logged 61 AXTree errors. Evidence is in `rv-expressive-toolbar-m1tyivsh`.

后续 Release 探针记录了物理语义树中的 Portal 标识。Tooltip 的子节点挂到了显示设置按钮下。首个菜单 Portal 子节点使用另一个标识，在已发布的节点中没有对应的父标识。MSAA 仍缺少显示菜单选项，引擎记录了 61 条 AXTree 错误。证据位于 `rv-expressive-toolbar-m1tyivsh`。

Separate semantics anchors for the toolbar tooltip and submenu exposed the display options to MSAA. Portal tracing identified the remaining disconnected branch as the edge-scroll slider's value indicator, created while the slider was offstage. With the slider mounted only in edge-scroll mode, all nodes in 82 recorded updates were reachable from the traversal root. Twelve open, Down and Escape cycles produced zero AXTree errors. MSAA exposed the scale and image quality controls, and the authenticated session delivered `Peer close` and exited with code 0. The probe is in `rv-expressive-toolbar-te672ofv`. [Toolbar implementation](../flutter/lib/desktop/widgets/remote_toolbar.dart)

工具栏 Tooltip 与子菜单使用独立的语义锚点后，MSAA 能读取显示菜单选项。Portal 跟踪定位到剩余孤立分支来自边缘滚动滑块隐藏时创建的数值提示。滑块改为只在边缘滚动模式下构建后，82 次记录更新中的节点均可从遍历树根到达，12 轮打开、按向下键和按 Esc 的 AXTree 错误为零。MSAA 能读取缩放和画质控件，已认证会话送达 `Peer close` 并以状态码 0 退出。探针位于 `rv-expressive-toolbar-te672ofv`。[工具栏实现](../flutter/lib/desktop/widgets/remote_toolbar.dart)

The first nested-menu probes injected an ambiguous Windows scan code, which Flutter received as Numpad 2. With the extended arrow scan codes, five Down presses reached Image quality, Right moved focus into its options, and Enter changed the selected option from Balanced to Good image quality. MSAA confirmed the new checked state when the submenu reopened. Escape dismissed the menu, the engine reported zero AXTree errors, and the authenticated peer received `Peer close`. Focus and accessibility evidence is in `rv-expressive-toolbar-628b2a0h`.

前两轮嵌套菜单探针注入的 Windows 扫描码被 Flutter 识别为数字键盘的 `2`。使用扩展方向键扫描码后，按五次向下键到达画质菜单，按向右键将焦点移入选项，按 Enter 将选中项从“均衡”改为“画质优先”。重新打开子菜单时，MSAA 确认了新的选中状态。Esc 关闭菜单，引擎记录的 AXTree 错误为零，已认证的对端收到 `Peer close`。焦点和辅助功能证据位于 `rv-expressive-toolbar-628b2a0h`。

On a window narrower than the remote image, selecting ScrollEdge mounted one MSAA slider and exposed its current value. Adjusting the slider changed the value from `100px` to `113px`. Selecting ScrollAuto removed the slider from MSAA, and Escape closed the display menu. The engine recorded zero AXTree errors and the authenticated peer received `Peer close`. Screenshots and MSAA values are in `rv-expressive-toolbar-d0_964gf`.

在窗口宽度小于远端画面时，选择边缘滚动后，MSAA 显示一个滑块及其当前值。调整滑块后，读数从 `100px` 变为 `113px`。切回自动滚动后，滑块从 MSAA 树中消失，Esc 关闭显示菜单。引擎记录的 AXTree 错误为零，已认证的对端收到 `Peer close`。截图和 MSAA 读数位于 `rv-expressive-toolbar-d0_964gf`。

The `1.0.0+68-material-expressive-a11y` Windows x64 archive packages the standard Release AOT with the toolbar changes and a locked offline `flutter,hwcodec,vram` core. The portable payload and MSI administrative image each matched all 38 CMake installation files by SHA-256. The core hash is `fcacac15bdca74a0eeac80db5c5846d3f64feaad414c9eccccba1fe2d79b1f61` and the AOT hash is `2a70930939b02de6021182c89ba99935dbee05c81adbc9f68826912bc3ae7a36`. The portable EXE and MSI hashes are `3d1d87e3fcfe4a357f0d3f5a0823f04d460ff8435e4636208460db283e784b85` and `59a22d5eb8055f340bcd58b15a56367d0ce1f9ff2586791d3170f90a365a03b5`. Packaging inputs are in `rv-expressive-a11y-package-fa15d3671a97417aa67194ef3d64ce9f/inputs.json`.

Windows x64 的 `1.0.0+68-material-expressive-a11y` 归档采用含工具栏修订的标准 Release AOT，配合锁定离线构建的 `flutter,hwcodec,vram` 核心。便携包和 MSI 管理解包中的 38 个文件均逐项匹配 CMake 安装清单的 SHA-256。核心和 AOT 的哈希分别为 `fcacac15bdca74a0eeac80db5c5846d3f64feaad414c9eccccba1fe2d79b1f61` 和 `2a70930939b02de6021182c89ba99935dbee05c81adbc9f68826912bc3ae7a36`。便携 EXE 和 MSI 的哈希分别为 `3d1d87e3fcfe4a357f0d3f5a0823f04d460ff8435e4636208460db283e784b85` 和 `59a22d5eb8055f340bcd58b15a56367d0ce1f9ff2586791d3170f90a365a03b5`。打包输入见 `rv-expressive-a11y-package-fa15d3671a97417aa67194ef3d64ce9f/inputs.json`。

The extracted MSI preserved both plaintext and encrypted legacy configuration, including the ID and nested TOML options. It accepted the stored credentials and rejected incorrect credentials. The direct, forced relay, automatic fallback and wrong-password tests recorded relay pairing deltas of `0, 1, 1, 0`. Evidence is in `rv-expressive-legacy-config-j9xsk_7z/verification.json` and `rv-100-routes-e40ac0b0539547f6982f1cf33d1b688d`.

MSI 解包客户端保留了旧版明文和加密配置，包括 ID 和嵌套 TOML 选项，并接受原凭据、拒绝错误凭据。直连、强制中继、自动回退和错密四组的中继配对增量依次为 `0、1、1、0`。证据见 `rv-expressive-legacy-config-j9xsk_7z/verification.json` 和 `rv-100-routes-e40ac0b0539547f6982f1cf33d1b688d`。

The same MSI image passed the edge-scroll slider check in an authenticated session. MSAA reported the value change from `100px` to `113px` and the slider disappeared after choosing automatic scrolling. Esc closed the menu, the engine logged zero AXTree errors, and the peer received `Peer close`. Evidence is in `rv-expressive-toolbar-54b6rxs7`.

同一 MSI 解包客户端在已认证的会话中通过边缘滚动滑块检查。MSAA 读数由 `100px` 变为 `113px`，切回自动滚动后滑块消失。Esc 关闭了菜单，引擎记录的 AXTree 错误为零，对端收到 `Peer close`。证据见 `rv-expressive-toolbar-54b6rxs7`。

The MSI keyboard probe reached Image quality after five Down presses, used Right to enter the submenu, and changed the selection from `Balanced` to `Good image quality` with Enter. MSAA confirmed the selection and the engine logged zero AXTree errors. The earlier run that queried MSAA after every key lost focus to the canvas after the fourth item. The successful run sent the first four keys consecutively before resuming MSAA inspection. Evidence is in `rv-expressive-toolbar-4fndj3ae` and `rv-expressive-toolbar-nsmv35kr`.

MSI 键盘探针按五次 Down 到达画质菜单，按 Right 进入子菜单，再用 Enter 将选择从 `Balanced` 改为 `Good image quality`。MSAA 确认了勾选状态，引擎记录的 AXTree 错误为零。此前逐键查询 MSAA 的一轮在第四项后焦点回到画布。通过的一轮连续发送前四个按键，随后恢复 MSAA 检查。证据见 `rv-expressive-toolbar-4fndj3ae` 和 `rv-expressive-toolbar-nsmv35kr`。

On Windows 10 build 19045, the Narrator shortcut did not start the screen reader in the test desktop. Starting `Narrator.exe` directly returned `WinError 740`, which requires elevation. Narrator interaction and speech output remain unverified. Evidence is in `rv-expressive-toolbar-5brocs7w` and `rv-expressive-toolbar-u2ettlmn`.

在 Windows 10 build 19045 上，Narrator 快捷键未在测试桌面启动屏幕阅读器。直接启动 `Narrator.exe` 返回要求提升权限的 `WinError 740`。Narrator 交互和语音输出均未验证。证据见 `rv-expressive-toolbar-5brocs7w` 和 `rv-expressive-toolbar-u2ettlmn`。

The three Android `1.0.0+68-material-expressive` APKs include the updated Flutter interface and floating-touch fix. All three passed package, version, SDK, ABI, unsigned and 16 KiB ZIP checks. The 64-bit ELF load segments were aligned to at least 16 KiB. The verification report is `rv-material-symbols/android-abi-release-7155aab5361d44bc8cc06cb44ab4b258/verification.json`. The previous ARM64 API 27 retry in `rv-android-rounded-l16kgrot` lost its settings service after the package service reported ready.

三个 Android `1.0.0+68-material-expressive` APK 包含更新后的 Flutter 界面和悬浮窗触摸修复。三个包均通过包名、版本、SDK、ABI、未签名状态及 16 KiB ZIP 对齐检查。两个 64 位 ABI 的 ELF 加载段至少按 16 KiB 对齐。校验报告位于 `rv-material-symbols/android-abi-release-7155aab5361d44bc8cc06cb44ab4b258/verification.json`。此前的 ARM64 API 27 重试 `rv-android-rounded-l16kgrot` 在包管理服务就绪后失去了设置服务。

The API 27 ARM64 emulator installed and launched the test-signed Expressive APK. The installed SHA-256 matched the signed input. The probe captured Connection and Settings and reached the empty Chat tab. The first run stopped because its Chat check expected the tab name in the app bar, which displays RustViewer. Evidence is in `rv-android-rounded-dcglq3g1`.

API 27 ARM64 模拟器已安装并启动测试签名的 Expressive APK，安装后的 SHA-256 与签名输入匹配。探针截图确认了连接和设置页面，并到达空会话列表的聊天页。首轮探针因使用应用栏标题判断聊天页而停止，该应用栏显示 RustViewer。证据位于 `rv-android-rounded-dcglq3g1`。

The second API 27 ARM64 run matched the installed APK SHA-256 and captured Connection, Settings, the selected Chat tab and the screen sharing permission entry. The OCR probe read the local warning dialog's `OK` action as `0K`, leaving the test at the warning with no active projection. Screenshots are in `rv-android-rounded-35z87f_s`.

第二轮 API 27 ARM64 测试核对了安装后的 APK SHA-256，并截图确认连接页、设置页、已选中的聊天页及屏幕共享权限入口。OCR 探针把应用警告对话框的 `OK` 识别成了 `0K`，测试停在警告处，尚未启动屏幕投影。截图位于 `rv-android-rounded-35z87f_s`。

The API 27 ARM64 repeat recognized both OCR spellings and confirmed an active media projection. The installed test APK matched SHA-256 `3296eb896481549d0e07b754e10695e2e6af5152f9e199b3eb503a759af3a3a1`. Android registered the RustViewer foreground notification with `ic_status_rustviewer`. ADB timed out while injecting Home before the launcher dock check. Screenshots and the notification dump are in `rv-android-rounded-okjrw0b0`.

API 27 ARM64 复测接受两种 OCR 识别结果，并确认媒体投影已启动。已安装测试 APK 的 SHA-256 为 `3296eb896481549d0e07b754e10695e2e6af5152f9e199b3eb503a759af3a3a1`，与测试包一致。Android 注册了使用 `ic_status_rustviewer` 的 RustViewer 前台通知。ADB 注入 Home 键时超时，本轮停在桌面浮窗检查之前。截图和通知记录位于 `rv-android-rounded-okjrw0b0`。

On the next API 27 ARM64 run, starting the Home activity allowed the launcher check to proceed. The same installed APK hash matched. The probe captured the left and right dock states and the final screenshot showed the handle docked left again after the return swipe. The screenshot sampled after the swipe missed the wider handle shown during dragging. The notification dump includes `ic_status_rustviewer`. Evidence is in `rv-android-rounded-7xv9z03d`.

下一轮 API 27 ARM64 测试启动 Home Activity 后完成了桌面检查，并核对了同一安装包哈希。探针拍到浮窗左、右停靠，向左滑回后的最后一张截图也显示浮窗回到左侧。返回手势的采样错过了拖动中较宽的控件。通知记录包括 `ic_status_rustviewer`。证据位于 `rv-android-rounded-7xv9z03d`。

The updated Android Release cores and Expressive UI are archived under `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-current`. The three single-ABI APKs passed package ID `com.blue.rustviewer`, version `1.0.0+68`, minimum API 24, target API 36, unsigned status and 16 KiB ZIP alignment. The 64-bit core and C++ runtime load segments are 16 KiB aligned. The ARMv7 core and C++ runtime load segments are 4 KiB aligned. Their native libraries match the staged stripped inputs. The build and content checks are in `rv-material-symbols/android-abi-release-3a319d6a5f3d46f5b369d26fcade28f2/verification.json`.

更新后的 Android Release 核心和 Expressive 界面归档于 `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-current`。三个单 ABI 包均通过应用 ID `com.blue.rustviewer`、版本 `1.0.0+68`、最低 API 24、目标 API 36、未签名状态和 16 KiB ZIP 对齐检查。64 位核心和 C++ 运行库的 ELF 加载段按 16 KiB 对齐，ARMv7 的这两个库按 4 KiB 对齐。包内原生库与暂存的剥离版本逐项匹配。构建及内容记录位于 `rv-material-symbols/android-abi-release-3a319d6a5f3d46f5b369d26fcade28f2/verification.json`。

The protocol build archives three unsigned, non-debuggable APKs under `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-protocol`. The Cargo lockfile used for the builds has SHA-256 `ef6d52f0f3e09df41fa0454a62a5c273e4ce3acfaa737e42aedfe39bb22a3509`. Both ARM cores use `flutter,hwcodec`, and x86_64 uses `flutter`. Each APK contains one ABI and passed checks for `com.blue.rustviewer`, `1.0.0+68`, min SDK 24, target SDK 36, 16 KiB ZIP alignment and native library hashes. All packaged 64-bit ELF load segments are at least 16 KiB aligned. The ARMv7 core and C++ runtime use 4 KiB ELF alignment. The report is `rv-material-symbols/android-abi-release-6c801bcbd1bc41dfbce26e23f849fba4/verification.json`. [Packages and SHA-256 hashes](#archived-packages--归档安装包)

协议构建的三个单 ABI APK 归档于 `flutter/build/app/outputs/flutter-apk/1.0.0+68-material-expressive-protocol`，均未签名且未启用调试。构建使用的 Cargo 锁文件 SHA-256 为 `ef6d52f0f3e09df41fa0454a62a5c273e4ce3acfaa737e42aedfe39bb22a3509`。两个 ARM 核心启用 `flutter,hwcodec`，x86_64 使用 `flutter`。三个包均通过 `com.blue.rustviewer`、`1.0.0+68`、最低 SDK 24、目标 SDK 36、16 KiB ZIP 对齐和原生库哈希检查。包内所有 64 位 ELF 加载段至少按 16 KiB 对齐，ARMv7 核心和 C++ 运行库按 4 KiB 对齐。报告位于 `rv-material-symbols/android-abi-release-6c801bcbd1bc41dfbce26e23f849fba4/verification.json`。[安装包及 SHA-256](#archived-packages--归档安装包)

The dedicated Android API 27 ARM64 guest installed a test-signed copy of the protocol APK and returned SHA-256 `06008a56ccc74e8ebbb52ad082dd3effc1176cbe8439f66193a663a5c5b7226a` for the installed package. Its 378 non-signature entries matched the unsigned archive. Android reported `com.blue.rustviewer/.MainActivity` as the resumed activity. The test opened Settings, then a warm URI authenticated to the local VP8 fixture and displayed its four-color frame. The chat automation timed out while looking for the Release toolbar's chat button. The installation and activity records are in `rv-protocol-android-api27-mfnr0k2c`. The peer and screenshot evidence is in `rv-android-r5-chat-ocr-v32wevwq`.

Android API 27 ARM64 专用来宾安装了协议版 APK 的测试签名副本，设备上安装包的 SHA-256 为 `06008a56ccc74e8ebbb52ad082dd3effc1176cbe8439f66193a663a5c5b7226a`。副本的 378 个非签名条目与未签名归档一致。Android 报告前台恢复的活动为 `com.blue.rustviewer/.MainActivity`。验收打开设置，随后通过热链接与本地 VP8 对端完成认证并显示四色画面。聊天自动化在寻找发行版工具栏上的聊天按钮时超时。安装及活动记录位于 `rv-protocol-android-api27-mfnr0k2c`，对端和截图证据位于 `rv-android-r5-chat-ocr-v32wevwq`。

A fresh API 27 guest verified the same installed APK hash, resumed `MainActivity`, and authenticated the warm URI to the VP8 fixture. Its chat screenshot shows `RustViewer local session reply` across two lines. The OCR probe stopped there because it required the whole reply on a single line. The corrected matcher recognizes both lines in the saved screenshot. In this run the projection probe also stopped while looking for the Direct IP Access switch in Settings. The installed APK and resumed activity are recorded in `rv-protocol-android-api27-ab4s1ib4`. The screenshot and peer log are in `rv-android-r5-chat-ocr-urbuzf0o`.

全新 API 27 来宾核对了同一安装包哈希，恢复 `MainActivity`，并通过热 URI 与 VP8 对端完成认证。聊天截图中完整回复 `RustViewer local session reply` 分两行显示。OCR 探针要求整句位于同一行，因此在此处停止。修正后的匹配器能在保存的截图中识别两行。此轮投屏探针在设置中寻找 Direct IP Access 开关时停止。安装包和恢复的 Activity 记录见 `rv-protocol-android-api27-ab4s1ib4`，截图及对端日志见 `rv-android-r5-chat-ocr-urbuzf0o`。

The next API 27 guest, `rv-protocol-android-api27-1eitgp25`, verified the same installed APK SHA-256 and resumed `MainActivity` as PID 2767. The marker fixture was ready and the probe opened Settings. The emulator disconnected during a settings screenshot. The subsequent chat probe could not reach its console on port 5584. This run ended before the IME, retained draft, outgoing chat, or projection checks.

下一轮 API 27 来宾 `rv-protocol-android-api27-1eitgp25` 复核了同一安装包 SHA-256，`MainActivity` 在 PID 2767 恢复到前台。视频标记夹具已就绪，探针进入了设置页。模拟器在获取设置截图时断开，后续聊天探针也无法连接端口 5584。本轮在输入法、草稿保留、发件和投屏检查前结束。

A fresh API 27 ARM64 guest using Android Emulator 35.1.21 installed a locally signed copy of the ARM64 protocol release. The installed APK SHA-256 was `b47e344ddbcba0408982bb5ac9d44a8d33b13c8e64e8de5c2c41912126d5042e`. `MainActivity` reached the foreground as PID 2696. A warm URI authenticated with a loopback VP8 fixture. The screenshot showed the four-color frame behind Android's Launcher3 ANR dialog, and the local peer recorded sending the chat reply. A System UI ANR followed. The recordings are in `rv-api21-recovery/api27-runtime` and `rv-api21-recovery/chat-peer.log`.

新建的 API 27 ARM64 来宾使用 Android Emulator 35.1.21，安装了 ARM64 协议发行包的本地测试签名副本。安装 APK 的 SHA-256 为 `b47e344ddbcba0408982bb5ac9d44a8d33b13c8e64e8de5c2c41912126d5042e`。`MainActivity` 在 PID 2696 到达前台，热 URI 与回环 VP8 夹具完成认证。截图显示 Android Launcher3 无响应弹窗后方已出现四色画面，对端日志记录了发出聊天回复。随后 System UI 也报无响应。证据见 `rv-api21-recovery/api27-runtime` 和 `rv-api21-recovery/chat-peer.log`。

The dedicated Android API 24 ARMv7 guest installed the archived protocol APK. The pulled test-signed copy had SHA-256 `391d221445b7ce6dc3cf6c84f5179f00ffabcbcee87b317196e0701c45be79a7`, and all 378 non-signature entries matched the unsigned archive. Android initially reported `MainActivity` as resumed, then logged a fatal `UnsatisfiedLinkError` while loading `librustviewer.so`. API 24 lacks the `getrandom` libc export. The ARMv7 and x86_64 protocol builds used libsodium archives built against API 28, and both cores have a strong undefined reference to `getrandom`. The ARM64 protocol archive used libsodium built against API 21. Android core linking now uses `--no-undefined`. An NDK API 21 probe confirmed that a strong `getrandom` import fails linking. Installation and crash evidence is in `rv-protocol-android-api24-eco9vdo9`, with the linker test in `rv-android-api21-link-guard`. [Build script](../build.rs)

Android API 24 ARMv7 专用来宾安装了归档的协议版 APK。设备回拉的测试签名副本 SHA-256 为 `391d221445b7ce6dc3cf6c84f5179f00ffabcbcee87b317196e0701c45be79a7`，378 个非签名条目与未签名归档一致。Android 起初报告 `MainActivity` 已恢复，随后加载 `librustviewer.so` 时因 API 24 的 libc 缺少 `getrandom` 导出而报 `UnsatisfiedLinkError`。协议版 ARMv7 和 x86_64 使用了针对 API 28 构建的 libsodium 静态库，两个核心均含 `getrandom` 的强未定义引用。协议版 ARM64 使用针对 API 21 构建的 libsodium。Android 核心链接现启用 `--no-undefined`，NDK API 21 探针已确认链接器会拒绝 `getrandom` 的强引用。安装和崩溃证据位于 `rv-protocol-android-api24-eco9vdo9`，链接探针位于 `rv-android-api21-link-guard`。[构建脚本](../build.rs)

The current ARM64 Release APK, signed for the API 27 emulator, matched the installed SHA-256 `b894c55da5f5f39f94785078c81de1604fdffd957947525c50206625dc54e0ff`. The probe confirmed the resumed activity, active media projection, Connection, Settings and the selected Chat tab. It captured the dock on both sides, the expanded handle at `(197, 553)–(315, 642)` during the return drag, and the handle docked left again. The notification dump resolves the foreground icon to `drawable/ic_status_rustviewer`. Screenshots and bounds samples are in `rv-android-rounded-3ooggsd0`.

当前 ARM64 Release APK 经测试签名后在 API 27 模拟器上安装，安装文件的 SHA-256 与 `b894c55da5f5f39f94785078c81de1604fdffd957947525c50206625dc54e0ff` 一致。探针确认了 Activity 恢复、媒体投影、连接页、设置页及聊天标签选中，并拍到左右停靠、回拖时位于 `(197, 553)–(315, 642)` 的展开手柄和回到左侧的状态。通知记录将前台图标解析为 `drawable/ic_status_rustviewer`。截图和坐标样本位于 `rv-android-rounded-3ooggsd0`。

The two-pattern projection and chat follow-up installed the same APK and verified its SHA-256 and resumed activity. ADB screen capture timed out before projection setup completed, and the chat probe timed out querying the package path before opening a session. The install and activity records are in `rv-android-r5-api27-e0qzwu89`.

双标记投屏及收发聊天的续测安装了同一 APK，并验证了文件哈希和 Activity 恢复。投屏设置期间，ADB 截屏超时。聊天探针在建立会话前查询安装路径时也超时。安装与 Activity 记录位于 `rv-android-r5-api27-e0qzwu89`。

The next API 27 run again verified the installed APK SHA-256 and recorded the resumed Release activity with PID 2757. The host-side probe stopped before projection because its command for waiting on previous desktop jobs returned exit code 1. The install and activity evidence is in `rv-android-r5-api27-u209sbsx`. The retry uses a clone of that emulator disk and waits for the current Windows release checks before starting the interactive steps.

下一轮 API 27 测试再次核对了安装后的 APK SHA-256，并记录 Release Activity 已恢复，进程 ID 为 2757。主机探针在投屏前因等待旧桌面任务的命令返回状态 1 而中止。安装和 Activity 证据位于 `rv-android-r5-api27-u209sbsx`。重试克隆该轮模拟器磁盘，等本轮 Windows 发行验收结束后再执行交互步骤。

The subsequent API 27 run verified the installed APK, resumed the Release activity and authenticated a warm `rustviewer://connect` link against the local Windows peer. The projection probe selected the identically named Share screen heading in Settings and stayed on that page. The last chat sample showed the Android full-screen prompt covering the controls. The two probes now select Share screen in the bottom navigation and dismiss the system prompt before opening text chat. Evidence is in `rv-android-r5-api27-7e86xy57` and `rv-android-r5-chat-ocr-nnb82iuy`.

后续 API 27 测试核对了安装包，确认 Release Activity 恢复，并通过热启动 `rustviewer://connect` 链接与本地 Windows 对端完成认证。投屏探针点到设置页内同名的 Share screen 标题，仍停在设置页。聊天最后一张截图显示 Android 全屏提示盖住了控件。两项探针已分别改为选择底部导航中的 Share screen，以及先关闭系统提示再打开文字聊天。证据位于 `rv-android-r5-api27-7e86xy57` 和 `rv-android-r5-chat-ocr-nnb82iuy`。

The projection follow-up reads decoded frames through the Windows Release core from the MSI administrative image, so it can run on a locked Windows desktop. A local VP8 fixture first checked the decoder probe. It identified both `540×960` marker layouts in three decoded frames and independently reported VP8. This fixture validates the probe. Android capture is checked in the emulator run. The fixture result is in `rv-decoded-marker-selfcheck-u4gziomv/decoded.log`.

投屏续测通过 MSI 管理解包中的 Windows Release 核心读取解码帧，可在 Windows 桌面锁屏时运行。先用本地 VP8 测试对端校验探针，探针在三帧中识别出两种 `540×960` 标记布局，并独立报告 VP8。Android 实际采集由模拟器测试验证。探针自检结果位于 `rv-decoded-marker-selfcheck-u4gziomv/decoded.log`。

The chat-only run again verified the installed release APK and warm URI authentication against the Windows service. Its final screenshot showed the chat panel behind the API 27 system ANR dialog. The run ended before confirming the incoming text or sending a message. The follow-up handles the system dialog in both chat waits and uses a local VP8 fixture to exercise the composer without desktop capture. Evidence is in `rv-android-r5-api27-0c0qsz63` and `rv-android-r5-chat-ocr-351x5ma6`.

仅聊天续测再次核对了安装的发行 APK，并与 Windows 服务完成热 URI 认证。最后截图显示 API 27 系统无响应弹窗挡住聊天面板。本轮结束前未确认来信正文，也未发出消息。续测在两处聊天等待逻辑中处理系统弹窗，并用本地 VP8 测试对端验证输入框和消息收发，避免引入桌面采集。证据位于 `rv-android-r5-api27-0c0qsz63` 和 `rv-android-r5-chat-ocr-351x5ma6`。

The local VP8 chat run in `rv-android-r5-api27-ia0yap05` verified the installed APK and the resumed Release activity. The chat subprocess then timed out while repeating the package-path query, before starting its peer. The next probe reads the current run's verified install and activity records and continues in the same emulator session. The failed chat probe is in `rv-android-r5-chat-ocr-y68mhbiw`.

本地 VP8 聊天续测 `rv-android-r5-api27-ia0yap05` 核对了安装的 APK，并确认 Release Activity 已恢复。聊天子进程随后重复查询包路径时超时，测试对端尚未启动。下一轮探针读取同轮的安装及 Activity 验证记录，继续使用同一模拟器会话。失败证据位于 `rv-android-r5-chat-ocr-y68mhbiw`。

The projection follow-up verified the installed APK and resumed the ARM64 Release Activity. It reached the app's capture warning, where OCR identified the foreground confirmation as `0K` while also reading `I Agree` from the covered dialog. The probe now selects the foreground confirmation paired with `Cancel` before handling the underlying consent. The stopped run has no MediaProjection grant or decoded frames. Evidence is in `rv-android-r5-api27-w4osychc`, including `stacked-capture-warning.png`.

投屏续测核对了已安装 APK，并确认 ARM64 发行版 Activity 恢复。测试进入应用的采集警告弹窗后，OCR 将前台的 `OK` 读为 `0K`，同时读到了底层弹窗的 `I Agree`。探针现优先选择与 `Cancel` 同行的前台确认按钮，再处理底层授权。本轮停止时未取得 MediaProjection 授权，也未解码画面。证据位于 `rv-android-r5-api27-w4osychc`，其中包括 `stacked-capture-warning.png`。

The next API 27 capture run verified the same installed APK and resumed the Release Activity as PID 2990. The foreground warning cleared and exposed the `I Agree` and `Decline` buttons. The emulator's ADB shell timed out while submitting the `I Agree` tap, before MediaProjection or marker decoding could be verified. The follow-up sends taps through the dedicated emulator console. Evidence is in `rv-android-r5-api27-luagiouo`.

下一轮 API 27 投屏复核了同一安装包，Release Activity 恢复时的 PID 为 2990。前台警告关闭后显示了 `I Agree` 和 `Decline`。ADB shell 在提交 `I Agree` 点击时超时，尚未核验 MediaProjection 或标记帧解码。续测改用专用模拟器控制台发送触点。证据位于 `rv-android-r5-api27-luagiouo`。

The API 27 chat retry verified the same installed APK and the resumed Activity at PID 2830. The chat harness stopped before connecting because the fixture launcher lacked a `sys` import. The corrected launcher successfully bound a local VP8 endpoint in a separate smoke test. Evidence is in `rv-android-r5-api27-xxa1wr21`, `rv-android-r5-chat-ocr-u6tw1j16` and `rv-android-r5-chat-ocr-2o3lhpw5`.

API 27 聊天续测复核了同一安装包和 PID 为 2830 的前台 Activity。聊天测试脚本缺少 `sys` 导入，连接尚未发起。修正后的启动器通过了独立冒烟测试，成功绑定本地 VP8 对端。证据位于 `rv-android-r5-api27-xxa1wr21`、`rv-android-r5-chat-ocr-u6tw1j16` 和 `rv-android-r5-chat-ocr-2o3lhpw5`。

The next API 27 ARM64 run verified the installed APK hash again and observed `MainActivity` resumed at PID 2901. The video marker fixture was ready. The emulator console accepted the taps on the app's consent controls and the system's `Start now` button. The next ADB screenshot timed out before the harness could verify the projection owner, decode the markers or verify chat. The follow-up checks the projection owner before requesting another screenshot and tries the emulator console for screenshots. Evidence is in `rv-android-r5-api27-_8j5wh8z`.

下一轮 API 27 ARM64 复核了安装包哈希，确认 `MainActivity` 已在 PID 2901 恢复至前台，视频标记夹具就绪。模拟器控制台接受了应用同意按钮和系统 `START NOW` 的触点。下一次 ADB 截图超时，尚未核对投屏所有者、标记解码或聊天。续测在再次截图前先查询投屏所有者，并尝试用模拟器控制台截图。证据位于 `rv-android-r5-api27-_8j5wh8z`。

The follow-up staged the signed APK on the API 27 clone. `pm install` timed out after 900 seconds, before the installed hash or Activity could be verified. The emulator log includes an ANR trace. A separate chat run reached the package service, but the installation check failed. An offline disk comparison found the expected APK and package registration on the original disk and no RustViewer APK on the booted clone. The next run uses a flattened copy of the original disk and requires the installed APK to match by SHA-256. Evidence is in `rv-android-r5-api27-h_pw8fto/emulator.log`, `rv-android-r5-api27-4w36b4pg` and `rv-api27-disk-audit-06e079ea6d604c778b7a34ac778fa15b`.

续测将签名 APK 复制到了 API 27 模拟器。`pm install` 在 900 秒后超时，尚未复核已安装的 APK 或 Activity，模拟器日志记录了 ANR。独立聊天续测进入了包管理服务，但未通过安装校验。离线检查在原盘找到了哈希匹配的 APK 及对应注册记录，启动过的克隆盘中未找到 RustViewer APK。下一轮使用将原盘和增量盘合并得到的副本，运行时仍要求已安装 APK 的 SHA-256 一致。证据位于 `rv-android-r5-api27-h_pw8fto/emulator.log`、`rv-android-r5-api27-4w36b4pg` 和 `rv-api27-disk-audit-06e079ea6d604c778b7a34ac778fa15b`。

The flattened chat clone reached Android's boot checks, then ADB timed out querying the package and activity services. The guest recorded ANR traces and Binder transaction failures. An ext4 check on a copy of the booted disk recovered the expected APK and verified its SHA-256 offline. Runtime hash verification and `MainActivity` were still pending. Offline extraction from a separate, earlier capture disk verified the RustViewer and marker fixture APK hashes against the two test inputs. Evidence is in `rv-android-r5-api27-4fpl4ncv/emulator.log`, `rv-api27-fs-recovery-bmv87uzw/serial.log` and `rv-api27-projection-disk-5fc4f0aeccff4a70af960de4ff05a551/packages.txt`.

使用展平磁盘的聊天克隆进入 Android 启动检查后，ADB 查询包和 Activity 服务超时，来宾记录了 ANR 追踪及 Binder 事务失败。在启动过的磁盘副本上执行 ext4 检查后，离线提取的 APK 与预期 SHA-256 一致。运行时安装哈希和 `MainActivity` 恢复仍待确认。另一份先前投屏测试磁盘经离线提取，确认其中 RustViewer 和标记夹具 APK 的哈希分别与两项测试输入一致。证据见 `rv-android-r5-api27-4fpl4ncv/emulator.log`、`rv-api27-fs-recovery-bmv87uzw/serial.log` 和 `rv-api27-projection-disk-5fc4f0aeccff4a70af960de4ff05a551/packages.txt`。

The projection-only retry also stalled at Android's package and activity service checks. The guest logged Binder transaction failures before the probe could verify the running package, start MediaProjection or decode the two video markers. Evidence is in `rv-android-r5-api27-92nfk6qw/emulator.log`.

仅投屏续测也停在 Android 的包管理和 Activity 服务检查。来宾在探针复核运行时 APK、启动 MediaProjection 或解码两个画面标记前记录了 Binder 事务失败。证据见 `rv-android-r5-api27-92nfk6qw/emulator.log`。

The API 34 x86_64 chat retry signed the historical `1.0.0+68-material-expressive-current` APK for testing and verified every ZIP entry outside `META-INF` against the unsigned archive. The signed APK SHA-256 is `3786724fbe816a4208fca61feadcb70cb40a90977c40d084d509ec49c8b38f94`. The dedicated emulator remained offline through its boot deadline. The probe did not reach installation, `MainActivity` or the chat steps. Evidence is in `rv-android-api34-release-chat-6ebyrxrp/inputs.json` and `emulator.log` in the same directory.

API 34 x86_64 聊天复测对历史 `1.0.0+68-material-expressive-current` APK 做了测试签名，并逐项核对了 `META-INF` 之外的 ZIP 内容与未签名归档一致。测试签名 APK 的 SHA-256 为 `3786724fbe816a4208fca61feadcb70cb40a90977c40d084d509ec49c8b38f94`。专用模拟器到启动时限仍处于离线状态，探针未进入安装、`MainActivity` 或聊天步骤。证据见 `rv-android-api34-release-chat-6ebyrxrp/inputs.json` 及同目录的 `emulator.log`。

| Artifact · 产物 | SHA-256 |
| --- | --- |
| Windows x64 portable | `3a8979308f184cb7c1d292367b8e50fca88f669c7ed41167dd3c20224f3751d1` |
| Windows x64 MSI | `1626064b8cf6bb4f36e8e1ff8612dc01ed271f286944c3ea1094c110e8677f87` |
| Android ARM64 · Rounded | `8e10cc19d64451db3977b23a423bf4a97e4382b03bcbeb5e38b66becb524307b` |
| Android ARMv7 · Rounded | `de05a7b7c7a24d55ab8aa0b26aad02773209e286510ac560a4a9f683cd0e1aa3` |
| Android x64 · Rounded | `32aa82bbc2a5f2d5a5db96b83b9cee60ee124eeb58f2dbee00a6d8e8269f4b3a` |
| Android ARM64 · floating touch | `c12e02aba8c0689423b9d42db8c220a9192f87fba1198842e6eef285db070f90` |
| Android ARMv7 · floating touch | `bb843743df5a750741154cb7d5da528f219011d3a05f5e36346e5661ea05460f` |
| Android x64 · floating touch | `98264200d7522b633ca23d8a596acca181fdfe25a1bcb6163e714b4b46001751` |
| Windows x64 portable · Expressive | `44cb19d522d39282d74380198a4997e4ec224a981b35aa732522b5457ef9ca93` |
| Windows x64 MSI · Expressive | `911aa2d474fc50ffbb08dd17b6db8f6e676bbd0f35b41bf0f9c3a520fd237` |
| Android ARM64 · Expressive | `250d4d3f3e4edfda96b9db720cdf25d5b261dbacef290a63161c714d695505e5` |
| Android ARMv7 · Expressive | `5c65e6e01c53afac894aaa63ef6a216d9f3306c7f42c81e6379b755e0b77a511` |
| Android x64 · Expressive | `a9f851eb2b967e55d26af641768ddee515a631a129563ad1103521e176a0d8b5` |
| Android ARM64 · current Expressive | `1671d8c25294a807e6511fcccdea28da6c3430c62709d56ad3b7768c93004e5b` |
| Android ARMv7 · current Expressive | `e742544988ad3f03745999e8599d65ce1c0569b3fdb1bad27f762913fe651828` |
| Android x64 · current Expressive | `b465b65ab164ba6f5cfe9c4e5d632e9eb6c94429888ac83b5ae4d34a890d7466` |

## Calendar and dependency migration · 时间和依赖迁移

The two Windows resource build scripts use `winresource 0.1.34` with its TOML feature disabled. The portable Release packer preserved the written `1.0.0+68` version, numeric `1.0.0.68` version, product strings and upstream AGPLv3 credit. Its manifest and icon group matched the previous packer byte for byte. All 38 embedded files matched the archived Release MSI by SHA-256. `toml 0.5.11` remains in the Linux dependency graph through GLib. [Portable build script](../libs/portable/build.rs) · [Cargo.lock](../Cargo.lock)

两份 Windows 资源构建脚本使用关闭 TOML 特性的 `winresource 0.1.34`。便携 Release 打包器保留了版本字符串 `1.0.0+68`、数值版本 `1.0.0.68`、产品信息和上游 AGPLv3 署名。清单和图标组与上一版逐字节一致，内嵌的 38 个文件的 SHA-256 均与归档 Release MSI 一致。Linux 的 GLib 依赖图仍含 `toml 0.5.11`。[便携构建脚本](../libs/portable/build.rs) · [Cargo.lock](../Cargo.lock)

Proxy, clipboard, audio and Windows virtual-display errors now use standard-library `Display`, `Error` and `From` implementations. The Windows locked offline run passed 337 RustViewer tests, 133 `hbb_common` tests and two clipboard tests, with five tests ignored. The virtual-display library compiled with zero unit tests. The Linux x64 locked offline check passed with `linux-pkg-config,flutter`. Evidence is in `rv-derive-cleanup-windows.log` and `rv-ubuntu-cross-noble/workspace-flutter-check.log`. [Cargo.lock](../Cargo.lock)

代理、剪贴板、音频和 Windows 虚拟显示的错误类型改用标准库 `Display`、`Error` 和 `From`。Windows 锁定离线测试通过了 RustViewer 337 项、`hbb_common` 133 项和剪贴板 2 项，共跳过 5 项。虚拟显示库编译通过，共有 0 项单测。Linux x64 使用 `linux-pkg-config,flutter` 通过锁定离线检查。证据位于 `rv-derive-cleanup-windows.log` 和 `rv-ubuntu-cross-noble/workspace-flutter-check.log`。[Cargo.lock](../Cargo.lock)

`hbb_common` removed its direct `async-recursion` dependency and boxes the recursive proxy and WebSocket retry calls where they occur. The Windows locked offline rerun passed 337 RustViewer tests, 133 `hbb_common` tests and two clipboard tests, with five ignored. The Linux x64 locked offline `linux-pkg-config,flutter` check finished in 1 minute 52 seconds. Linux still resolves `async-recursion` through zbus. Logs are `rv-recursion-cleanup-windows.log` and `rv-ubuntu-cross-noble/workspace-flutter-check.log`. [Proxy](../libs/hbb_common/src/proxy.rs) · [WebSocket](../libs/hbb_common/src/websocket.rs)

`hbb_common` 移除了直接的 `async-recursion` 依赖，在代理和 WebSocket 重试的递归调用处装箱。Windows 锁定离线复跑通过 RustViewer 337 项、`hbb_common` 133 项及剪贴板 2 项，共跳过 5 项。Linux x64 的 `linux-pkg-config,flutter` 锁定离线检查耗时 1 分 52 秒。Linux 仍通过 zbus 解析 `async-recursion`。日志位于 `rv-recursion-cleanup-windows.log` 和 `rv-ubuntu-cross-noble/workspace-flutter-check.log`。[代理](../libs/hbb_common/src/proxy.rs) · [WebSocket](../libs/hbb_common/src/websocket.rs)

Linux now uses its existing `dbus 0.9.12` dependency for logind inhibit descriptors and desktop restart requests. The Linux production graph shrank from 630 to 587 packages, dropping `zbus 5.19.0`, `async-recursion`, `keepawake` and `system_shutdown`. The other seven target graphs matched their previous package sets and the workspace lockfile hash stayed the same. The full `linux-pkg-config,flutter` locked offline check passed. An Ubuntu guest verified real logind idle and sleep locks and their release. A private bus verified that a refused sleep lock releases the previously acquired idle descriptor, and exercised all nine restart alternatives, canceled dialog handling, and a stub for `shutdown -r now`. The graph, compile log and guest serial log are in `rv-linux-power-candidate`. [Linux power](../src/platform/linux/power.rs) · [Bundled notices](../flutter/assets/licenses/native-dependency-notices.txt)

Linux 复用现有的 `dbus 0.9.12` 获取 logind 抑制锁文件描述符并处理桌面重启请求。Linux 生产依赖图从 630 项缩减至 587 项，移除了 `zbus 5.19.0`、`async-recursion`、`keepawake` 和 `system_shutdown`。其余七个目标的包集合与之前相同，工作区锁文件哈希一致。完整的 `linux-pkg-config,flutter` 锁定离线检查通过。Ubuntu 来宾验证了真实 logind 的空闲锁、睡眠锁及其释放。私有总线验证了睡眠锁被拒绝时会释放已取得的空闲锁，并覆盖九级重启后备顺序、取消对话框及 `shutdown -r now` 的替身命令。依赖图、编译及来宾串口日志见 `rv-linux-power-candidate`。[Linux 电源管理](../src/platform/linux/power.rs) · [发行许可声明](../flutter/assets/licenses/native-dependency-notices.txt)

The Wayland capture stack uses `gstreamer 0.21.3` and `gstreamer-app` and `gstreamer-video` 0.21.2. All eight locked offline production graphs resolved. The lockfile shrank from 1,011 to 1,001 entries and has SHA-256 `e29bd3331153a1c616157af6629ee335af3840bb085cc2fa51f5301f652e1c11`. The GStreamer bindings share GLib 0.18 with GTK 3, removing GLib 0.10, `toml 0.5.11` and `system-deps 1.3.2`. The Linux graph lost five packages under the same normal-edge count. The seven other target graphs had identical package sets, and the Windows and Android protocol archive records refer to their original lockfile. [Wayland capture](../libs/scrap/src/wayland/pipewire.rs) · [Cargo lockfile](../Cargo.lock)

Wayland 捕获现使用 `gstreamer 0.21.3`，以及 `gstreamer-app` 和 `gstreamer-video` 0.21.2。八个生产目标均通过锁定离线解析。锁文件从 1,011 项减至 1,001 项，SHA-256 为 `e29bd3331153a1c616157af6629ee335af3840bb085cc2fa51f5301f652e1c11`。GStreamer 绑定与 GTK 3 共用 GLib 0.18，移除了 GLib 0.10、`toml 0.5.11` 和 `system-deps 1.3.2`。按相同普通依赖口径，Linux 图减少五项，其余七个目标的包集合一致。Windows 和 Android 协议版归档记录仍对应各自构建时使用的锁文件。[Wayland 捕获](../libs/scrap/src/wayland/pipewire.rs) · [Cargo 锁文件](../Cargo.lock)

The complete `linux-pkg-config,flutter` application passed a locked offline compile check. GStreamer 1.14.0 on the Ubuntu 18.04 libraries passed BGRx, cropped RGBx, duplicate-frame and single-buffer AppSink checks. With GStreamer 1.24.2 and PipeWire 1.0.5 on Ubuntu 24.04, the host plugin properties passed validation and RustViewer's recorder received a live 64×48 color frame from a PipeWire test source. Evidence is in `rv-gstreamer-021-candidate-c765e929874140b0b9aea9283f5e1f80`, including `root-check.log`, `trees.json`, `guest-eqttqzsk/serial.log` and `guest-0zjyib8l/serial.log`.

完整的 `linux-pkg-config,flutter` 应用通过锁定离线编译检查。Ubuntu 18.04 的 GStreamer 1.14.0 运行库通过 BGRx、裁剪 RGBx、重复帧及 AppSink 单帧队列检查。Ubuntu 24.04 的 GStreamer 1.24.2 和 PipeWire 1.0.5 通过宿主插件属性校验，RustViewer 录制器从 PipeWire 测试源收到实时 `64×48` 彩色帧。证据位于 `rv-gstreamer-021-candidate-c765e929874140b0b9aea9283f5e1f80`，包括 `root-check.log`、`trees.json`、`guest-eqttqzsk/serial.log` 和 `guest-0zjyib8l/serial.log`。

With Jammy's `xdg-desktop-portal-wlr 0.5.0-3` on the same Ubuntu 24.04 stack, a scripted chooser selected Sway's `HEADLESS-1`. The recorder received an actual 640×480 desktop frame through the ScreenCast portal, with center RGB `[36, 183, 89]`. The passing guest used a 60 Hz headless mode and a repaint command. In the preceding run, the mode negotiated 0 Hz and the recorder timed out. This run covers the portal and PipeWire capture path with a scripted selection. Evidence is in `guest-portal-6to2xh6f/serial.log` under the same directory.

同一 Ubuntu 24.04 环境使用 Jammy 的 `xdg-desktop-portal-wlr 0.5.0-3`，由脚本选择 Sway 的 `HEADLESS-1`。录制器通过 ScreenCast 门户收到实际的 `640×480` 桌面帧，中心像素 RGB 为 `[36, 183, 89]`。通过的来宾启用了 60 Hz 无头模式和重绘命令。前一轮协商到 0 Hz，录制器等待帧超时。本轮覆盖脚本选屏、门户和 PipeWire 采集链路。证据见同目录下的 `guest-portal-6to2xh6f/serial.log`。

Noble's stock `xdg-desktop-portal-wlr 0.7.1` selected `HEADLESS-1` in the same 60 Hz Pixman guest and then reported `unable to receive a valid format from wlr_screencopy`. The portal stopped before delivering a frame to RustViewer. A QEMU virtio-GPU retry stopped during Sway renderer initialization because the guest EGL stack lacked `EGL_EXT_platform_base`. Evidence is in `guest-portal-addlwrj5/serial.log` and `guest-portal-qkd10x1t/serial.log`.

Noble 自带的 `xdg-desktop-portal-wlr 0.7.1` 在同一 60 Hz Pixman 来宾中选中了 `HEADLESS-1`，随后报 `unable to receive a valid format from wlr_screencopy`，门户在向 RustViewer 交付帧前停止。QEMU virtio-GPU 复测中，来宾 EGL 缺少 `EGL_EXT_platform_base`，Sway 初始化渲染器时退出。证据见 `guest-portal-addlwrj5/serial.log` 和 `guest-portal-qkd10x1t/serial.log`。

After pointing EGL to the guest's Mesa vendor and DRI files, Noble's virtio-GPU guest started Sway and selected `HEADLESS-1`. The portal negotiated an `RGBx` stream at `640×480` with a 60 Hz limit. The recorder received a frame of that size, but the center was black `[0, 0, 0]` instead of the fixture's green `[36, 183, 89]`. QEMU also reported two virtio-GPU control errors. This run confirmed frame delivery and left the desktop color check open. Evidence is in `guest-portal-y2z6ktd5/serial.log`.

将 EGL 指向来宾的 Mesa vendor 配置及 DRI 文件后，Noble virtio-GPU 来宾启动了 Sway，并选中 `HEADLESS-1`。门户协商出 `640×480`、最高 60 Hz 的 `RGBx` 流。录制器收到了对应尺寸的帧，但中心像素为黑色 `[0, 0, 0]`，夹具设定值为绿色 `[36, 183, 89]`。QEMU 也报告了两次 virtio-GPU 控制请求错误。此轮确认了帧交付，桌面颜色仍待复核。证据见 `guest-portal-y2z6ktd5/serial.log`。

In the recovery guest, Sway 1.9 with Pixman exposed a `640×480` headless output. A direct `grim` screenshot matched the expected center RGB `[36, 183, 89]`. This confirms the recovery guest's compositor renders the fixture. Evidence is in `rv-api21-recovery/noble-portal.EqbZQ2D0`.

恢复来宾中的 Sway 1.9 使用 Pixman 提供 `640×480` 无头输出。`grim` 直接截图的中心像素匹配预期 RGB `[36, 183, 89]`，确认该来宾的合成器正常绘制了测试桌面。证据位于 `rv-api21-recovery/noble-portal.EqbZQ2D0`。

An independent ScreenCast probe in the recovery guest completed `CreateSession` and `SelectSources` with the stock Noble portal. `Start` returned status 2. The portal selected `HEADLESS-1` and reported `unable to receive a valid format from wlr_screencopy`. The v0.7.1 source requires a valid DMA-BUF format when the compositor advertises screencopy v3. The headless Pixman guest has no DRM device. Logs are in `rv-api21-recovery/noble-portal.qi1LLLsG`. [xdg-desktop-portal-wlr v0.7.1](https://github.com/emersion/xdg-desktop-portal-wlr/tree/v0.7.1)

在恢复来宾中，独立的 ScreenCast 探针通过 Noble 自带门户完成了 `CreateSession` 和 `SelectSources`，`Start` 返回状态 2。门户选中 `HEADLESS-1` 后报告 `unable to receive a valid format from wlr_screencopy`。v0.7.1 源码要求支持 screencopy v3 的合成器提供有效的 DMA-BUF 格式，这台无头 Pixman 来宾没有 DRM 设备。日志位于 `rv-api21-recovery/noble-portal.qi1LLLsG`。[xdg-desktop-portal-wlr v0.7.1](https://github.com/emersion/xdg-desktop-portal-wlr/tree/v0.7.1)

In the same Pixman guest, wlr 0.8.5 built after adding the missing `<unistd.h>` include for `close()`. The binary SHA-256 was `9166f9ca36d9ee12ad5947e5fc1e405da64d42ffe5e23fecc8cc569acf1b9e08`. It registered screencopy v3 and stopped during initialization because the session offered neither DMA-BUF nor `ext_image_copy_capture`. The host evidence archive `rv-api21-recovery/noble-portal-wlr-085-evidence.tar.gz` has SHA-256 `c0ec79c2cd253cd5c305a1c81282f8e64482652cf3e1bed04c493a8877c88a6e`. [xdg-desktop-portal-wlr v0.8.5](https://github.com/emersion/xdg-desktop-portal-wlr/tree/v0.8.5)

在同一 Pixman 来宾中，wlr 0.8.5 补上 `close()` 所需的 `<unistd.h>` 后编译成功，二进制 SHA-256 为 `9166f9ca36d9ee12ad5947e5fc1e405da64d42ffe5e23fecc8cc569acf1b9e08`。它注册了 screencopy v3，但会话未提供 DMA-BUF 或 `ext_image_copy_capture`，门户在初始化时退出。宿主机证据包 `rv-api21-recovery/noble-portal-wlr-085-evidence.tar.gz` 的 SHA-256 为 `c0ec79c2cd253cd5c305a1c81282f8e64482652cf3e1bed04c493a8877c88a6e`。[xdg-desktop-portal-wlr v0.8.5](https://github.com/emersion/xdg-desktop-portal-wlr/tree/v0.8.5)

The standalone ScreenCast probe captured a `640×480` PipeWire frame on Noble Sway 1.9 with the Jammy wlr 0.5.0-3 binary. `CreateSession`, `SelectSources` and `Start` returned 0. The RGB frame had center pixel `[36, 183, 89]` and SHA-256 `2e7325687f122376404e2a508b270c4a86edff1f54ab8c28a85f2e271a41a652`. The frame and portal log are in `rv-api21-recovery/noble-portal.qJk05KLh`. This run used the standalone GStreamer probe.

独立 ScreenCast 探针在 Noble Sway 1.9 上借助 Jammy wlr 0.5.0-3 二进制捕获了 `640×480` PipeWire 帧。`CreateSession`、`SelectSources` 和 `Start` 均返回 0。RGB 帧中心像素为 `[36, 183, 89]`，SHA-256 为 `2e7325687f122376404e2a508b270c4a86edff1f54ab8c28a85f2e271a41a652`。帧及门户日志位于 `rv-api21-recovery/noble-portal.qJk05KLh`。本轮使用独立 GStreamer 探针。

With two Sway outputs, a virtual pointer clicked the second display in the actual `slurp` chooser. Both the chooser output and the portal log identify `HEADLESS-2`. The standalone GStreamer probe captured eight `640×480` frames. Five had the expected green center `[36, 183, 89]` and three had a gray center `[63, 63, 63]` during the forced wallpaper redraw. The last frame matched the single-output RGB hash. The portal reported position `(0, 0)` for the selected stream even though Sway reported the second display at `(640, 0)`. The host evidence archive `rv-api21-recovery/noble-wayland-interactive-evidence.tar.gz` has SHA-256 `ce9d7b0346e327faf33d8d1f7c1d9bc9cb961371262767c2fe781681249da0d6`.

Sway 启用两个输出后，虚拟指针在实际的 `slurp` 选择器中点击了第二块屏幕。选择器输出和门户日志均确认 `HEADLESS-2`。独立 GStreamer 探针捕获了八张 `640×480` 帧，其中五张中心为预期绿色 `[36, 183, 89]`，强制重绘壁纸时三张中心为灰色 `[63, 63, 63]`。最后一帧与单输出 RGB 帧哈希一致。门户上报所选流的位置为 `(0, 0)`，Sway 上报第二块屏幕位于 `(640, 0)`。宿主机证据包 `rv-api21-recovery/noble-wayland-interactive-evidence.tar.gz` 的 SHA-256 为 `ce9d7b0346e327faf33d8d1f7c1d9bc9cb961371262767c2fe781681249da0d6`。

The RustViewer client interface now uses native futures with explicit `Send` bounds for authentication and session delay handling. The root manifest no longer needs `async-trait`, which is still resolved through dependencies. Windows passed 58 port-forwarding tests and the full RustViewer library suite passed 337 tests with four ignored. The locked offline Linux x64 `linux-pkg-config,flutter` check passed with lockfile SHA-256 `9b3fb9c0313e4331fadf3d1dfb3a42ce0f4dd322f0ad99bd88e367b82d9c8668`. Logs are in `rv-native-futures-windows.log`, `rv-native-futures-windows-all.log`, and `rv-ubuntu-cross-noble/workspace-flutter-check.log`. [Client interface](../src/client.rs) · [Cargo lockfile](../Cargo.lock)

RustViewer 客户端接口的认证和会话延迟处理现在使用显式要求 `Send` 的原生 `Future`。根清单已移除直接的 `async-trait`，传递依赖仍会解析该库。Windows 的 58 项端口转发测试通过，RustViewer 库完整测试通过 337 项、跳过 4 项。Linux x64 的 `linux-pkg-config,flutter` 锁定离线检查通过，锁文件 SHA-256 为 `9b3fb9c0313e4331fadf3d1dfb3a42ce0f4dd322f0ad99bd88e367b82d9c8668`。日志见 `rv-native-futures-windows.log`、`rv-native-futures-windows-all.log` 和 `rv-ubuntu-cross-noble/workspace-flutter-check.log`。[客户端接口](../src/client.rs) · [Cargo 锁文件](../Cargo.lock)

The updated Windows x64 Release core built offline with `flutter,hwcodec,vram` and the same lockfile hash. Its SHA-256 is `d887acd0e4ca5070682517b8a8c2bc2b8ba88451a202d53d2c54b5dbf3fb66ed`. The build log is in `rv-native-futures-windows-release.log`.

更新后的 Windows x64 核心以 `flutter,hwcodec,vram` 离线完成 Release 构建，锁文件哈希一致。核心 SHA-256 为 `d887acd0e4ca5070682517b8a8c2bc2b8ba88451a202d53d2c54b5dbf3fb66ed`。构建日志见 `rv-native-futures-windows-release.log`。

The `1.0.0+68-material-expressive-native-futures` archive pairs this core with standard Release AOT SHA-256 `2a70930939b02de6021182c89ba99935dbee05c81adbc9f68826912bc3ae7a36`. Both the portable payload and the MSI administrative image matched all 38 CMake installation files by SHA-256. The portable EXE hash is `808e6285547938a046122ac89450c176bc5310bdb03e4652036ad569747d8ac5` and the MSI hash is `ba37383e46b87fa49a1c0cb84ae3346636f76312b40bbcf86c7fba9faaf74f75`. The MSI image passed plaintext and encrypted legacy configuration migration, preserving IDs and nested TOML options, accepting stored credentials and rejecting incorrect passwords. Evidence is in `rv-native-futures-windows-package-2c10d1cb8aed4b00b935cf11fdd3fd46/inputs.json` and `rv-expressive-legacy-config-6t4bn9ou/verification.json`.

`1.0.0+68-material-expressive-native-futures` 归档将该核心与标准 Release AOT 打包，AOT SHA-256 为 `2a70930939b02de6021182c89ba99935dbee05c81adbc9f68826912bc3ae7a36`。便携包和 MSI 管理解包中的 38 个文件均逐项匹配 CMake 安装清单的 SHA-256。便携 EXE 的哈希为 `808e6285547938a046122ac89450c176bc5310bdb03e4652036ad569747d8ac5`，MSI 的哈希为 `ba37383e46b87fa49a1c0cb84ae3346636f76312b40bbcf86c7fba9faaf74f75`。MSI 解包客户端通过旧版明文和加密配置迁移，保留 ID 和嵌套 TOML 选项，接受原凭据并拒绝错误密码。证据见 `rv-native-futures-windows-package-2c10d1cb8aed4b00b935cf11fdd3fd46/inputs.json` 和 `rv-expressive-legacy-config-6t4bn9ou/verification.json`。

The same MSI image passed direct, forced relay, automatic fallback and wrong-password checks. Relay pairing counts increased by `0, 1, 1, 0`, respectively. Evidence is in `rv-100-routes-26f5000b22cd46fc851a641c484596f7`.

同一 MSI 解包客户端通过直连、强制中继、自动回退和错密拒绝检查。中继配对数依次增加 `0、1、1、0`。证据见 `rv-100-routes-26f5000b22cd46fc851a641c484596f7`。

The MSI image also passed both authenticated toolbar probes. Five Down presses and Right reached the quality options, Enter selected `Good image quality`, and MSAA confirmed the new selection. The edge-scroll value changed from `100px` to `113px` and the slider left the MSAA tree after switching to automatic scrolling. Both probes recorded zero AXTree update errors and received `Peer close`. Evidence is in `rv-expressive-toolbar-3e9fd4qg` and `rv-expressive-toolbar-2ynkx9__`.

同一 MSI 解包客户端还通过两项已认证会话的工具栏测试。按五次 Down 和一次 Right 进入画质选项，按 Enter 选择 `Good image quality`，MSAA 确认了新选项。边缘滚动值从 `100px` 调到 `113px`，切回自动滚动后滑块从 MSAA 树移除。两轮 AXTree 更新错误均为零，对端均收到 `Peer close`。证据见 `rv-expressive-toolbar-3e9fd4qg` 和 `rv-expressive-toolbar-2ynkx9__`。

Both slow-key follow-ups authenticated while the Windows desktop was locked. The foreground sampler recorded the lock screen's `Windows.UI.Core.CoreWindow`, and the window visibility guard stopped both attempts before any menu keys were sent. These runs provide no result for the earlier focus loss. Evidence is in `rv-expressive-toolbar-9trpmod0` and `rv-expressive-toolbar-py8pt848`.

两轮慢速键盘续测都在 Windows 桌面锁屏期间完成了认证。前台采样记录了锁屏窗口 `Windows.UI.Core.CoreWindow`，窗口可见性检查在发送任何菜单键之前终止了两轮测试。此前的焦点丢失仍待复现。证据见 `rv-expressive-toolbar-9trpmod0` 和 `rv-expressive-toolbar-py8pt848`。

The unlocked desktop follow-up in `rv-expressive-toolbar-pe9cw4b7` passed with the same MSI image and the MSAA collector launched without a console. The remote window stayed in the foreground throughout the probe. Five spaced Down presses focused `Adjust window`, `Scale original`, `Scale adaptive`, `Scale custom` and `Image quality`. Right focused `Good image quality` and Enter selected it in place of `Balanced`. The client logged zero AXTree update errors and the peer received `Peer close`.

解锁后续测使用同一 MSI 解包客户端，并以无控制台方式启动 MSAA 采集器。远程窗口在测试全程保持前台。间隔按五次 Down，焦点依次经过 `Adjust window`、`Scale original`、`Scale adaptive`、`Scale custom` 和 `Image quality`。Right 将焦点移到 `Good image quality`，Enter 将其选中，原先的选项为 `Balanced`。客户端记录的 AXTree 更新错误为零，对端收到 `Peer close`。证据见 `rv-expressive-toolbar-pe9cw4b7`。

The Narrator follow-up opened the authenticated remote window on the unlocked desktop. The Windows+Ctrl+Enter shortcut did not start Narrator, so screen-reader navigation remains pending. Evidence is in `rv-expressive-toolbar-6k8iwh0d`.

讲述人续测在解锁的桌面打开了已认证的远程窗口。Windows+Ctrl+Enter 快捷键未启动讲述人，屏幕阅读器导航仍待验收。证据位于 `rv-expressive-toolbar-6k8iwh0d`。

The locked offline Android ARM64 check passed with `flutter,hwcodec` after restoring 12 AOM 3.14.1 public headers from the SHA-512-verified source archive into the isolated Windows cross-build staging directory. All 12 headers also matched the cached vcpkg host package byte for byte. The log is in `rv-native-futures-android-arm64-check.log`.

Android ARM64 的 `flutter,hwcodec` 锁定离线编译检查通过。续跑从经 SHA-512 核验的 AOM 3.14.1 源码归档中，将 12 个公开头文件恢复到隔离的 Windows 交叉编译暂存目录。全部头文件也与缓存的 vcpkg 主机包逐字节一致。日志见 `rv-native-futures-android-arm64-check.log`。

The IPC, codec benchmark and screen recording examples now use the existing locked Clap 4.5.53, removing `docopt` and its `strsim 0.10.0` from the workspace lockfile. The Windows offline build left `Cargo.lock` byte-for-byte unchanged. The CLI probe verified help, invalid arguments and mutual exclusion of IPC modes, then sent messages using both postfix spellings. The screen recorder now finds the Windows primary display through the shared DXGI/GDI enumeration. `ffprobe` decoded the example's default VP9 and explicit VP8 recordings, and the benchmark ran at default quality and at `0.8` with I444. Evidence is in `rv-example-cli-ry8q0cvk` and `rv-example-cli-runtime-7vyk8w9l`. [IPC](../examples/ipc.rs) · [Benchmark](../libs/scrap/examples/benchmark.rs) · [Recorder](../libs/scrap/examples/record-screen.rs)

IPC、编解码基准和屏幕录制示例改用工作区锁定的 Clap 4.5.53，锁文件去掉了 `docopt` 及其 `strsim 0.10.0`。Windows 离线构建前后 `Cargo.lock` 逐字节一致。命令行探针核对了帮助、错误输入和 IPC 模式互斥，并用两种后缀参数写法完成通信。录屏示例通过共用的 DXGI／GDI 枚举定位 Windows 主显示器。`ffprobe` 解码了默认 VP9 和显式 VP8 录制，基准示例通过默认质量和 `0.8` 加 I444 的运行检查。证据位于 `rv-example-cli-ry8q0cvk` 和 `rv-example-cli-runtime-7vyk8w9l`。[IPC](../examples/ipc.rs) · [基准](../libs/scrap/examples/benchmark.rs) · [录屏](../libs/scrap/examples/record-screen.rs)

The linked `inline,hwcodec,vram` Windows Release EXE reports file and product version `1.0.0` with fixed numeric version `1.0.0.0`, product name RustViewer, and upstream AGPLv3 credit. The linked manifest matches `res/manifest.xml` after XML normalization, and the group and all nine icon images match the compiled resource bytes. The EXE SHA-256 is `c19d3d544e55540f49760fccd2c06691ff1fa755f044c9a8b915575c934faab6`. Resource hashes are in `rv-winresource-51b55d6101da4b9b95654f63edb1e181/inline-verification.json`.

启用 `inline,hwcodec,vram` 的 Windows Release EXE 已完成链接。文件和产品版本字符串为 `1.0.0`，固定数值版本为 `1.0.0.0`，保留 RustViewer 产品名和上游 AGPLv3 署名。链接后的清单经 XML 规范化后与 `res/manifest.xml` 一致，图标组及九张图标与编译资源逐字节一致。EXE 的 SHA-256 为 `c19d3d544e55540f49760fccd2c06691ff1fa755f044c9a8b915575c934faab6`。资源哈希位于 `rv-winresource-51b55d6101da4b9b95654f63edb1e181/inline-verification.json`。

The Linux wallpaper implementation retains the desktop paths and commands from reujab's `wallpaper.rs 3.2.0` (Unlicense). The Ubuntu guest verified clearing and exact restoration of light and dark GNOME settings with apostrophes, quotation marks and non-ASCII characters using `gsettings` and an isolated keyfile backend. A simulated `xfconf-query` verified clearing two independent XFCE settings, restoring both values and rolling back when the second clear failed. The guest log is `rv-linux-flutter-release/guest-uqz041i7/serial.log`. [Local implementation](../src/platform/linux/wallpaper.rs) · [Upstream command reference](https://crates.io/crates/wallpaper/3.2.0)

Linux 壁纸实现沿用 reujab 的 `wallpaper.rs 3.2.0`（Unlicense）所记录的桌面配置路径和命令。Ubuntu 来宾机使用真实 `gsettings` 和隔离的 keyfile 后端，验证了 GNOME 明暗壁纸设置的清除和精确恢复，覆盖单引号、双引号和非 ASCII 字符。模拟的 `xfconf-query` 验证了 XFCE 两份独立设置的清除与恢复，以及第二项清除失败时的回滚。日志位于 `rv-linux-flutter-release/guest-uqz041i7/serial.log`。[本地实现](../src/platform/linux/wallpaper.rs) · [上游命令来源](https://crates.io/crates/wallpaper/3.2.0)

The Windows `inline` Release check compiled the root Cargo resource. Its binary resource contains the Cargo package version `1.0.0.0`, the RustViewer product strings, the copyright symbol and upstream AGPLv3 credit, the root manifest byte for byte, and the icon group. The distributed Flutter runner and portable packer carry `1.0.0+68`. [Root resource script](../build.rs) · [Flutter runner resource](../flutter/windows/runner/Runner.rc)

Windows `inline` Release 检查编译了根 Cargo 资源。二进制资源包含 Cargo 包版本 `1.0.0.0`、RustViewer 产品字段、版权符号及上游 AGPLv3 署名，内置清单与根清单逐字节一致，并包含图标组。发行用 Flutter runner 和便携打包器使用 `1.0.0+68`。[根资源构建脚本](../build.rs) · [Flutter runner 资源](../flutter/windows/runner/Runner.rc)

The HTTP CONNECT tunnel now parses the response with Courierust and keeps bytes read after the proxy headers for the tunneled connection. The two locked `hbb_common` proxy tests cover buffered tunnel data, HTTP 407 and the response line limit. `httparse` remains in the workspace lockfile as a transitive dependency. [Proxy implementation and tests](../libs/hbb_common/src/proxy.rs)

HTTP CONNECT 隧道已使用 Courierust 解析响应，保留与代理响应头一起读到的隧道数据。`hbb_common` 的两项锁定依赖代理测试通过，覆盖缓冲区中的隧道数据、HTTP 407 和响应行限额。工作区仍有传递依赖引入 `httparse`。[代理实现与测试](../libs/hbb_common/src/proxy.rs)

`1.0.0+68-tzcraft` used 37 Cargo packages from 17 `rustdesk-org` repositories. Windows r4 uses upstream Tao. The switch reduced the r4 lockfile from 1,098 to 1,076 packages and the RustDesk Git subset from 36 packages in 16 repositories to 34 in 15. Windows r4 used six Flutter Git packages from the same organization. The `app_links` migration reduced that count to five, and the native cursor replacement reduced it to four. These builds still used the `hbb_common` submodule. [Historical submodule configuration](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/.gitmodules)

`1.0.0+68-tzcraft` 使用来自 17 个 `rustdesk-org` 仓库的 37 个 Cargo 包。Windows r4 已使用上游 Tao。r4 锁文件从 1,098 个包减至 1,076 个，其中 RustDesk Git 依赖从 16 个仓库的 36 个包减至 15 个仓库的 34 个包。Windows r4 使用了 6 个同组织 Flutter Git 包，迁移到 `app_links` 后降至 5 个，替换原生光标插件后降至 4 个。`hbb_common` 子模块及其他本地派生源码仍在使用。

After Windows r7, the Linux uinput migration reduced the workspace to 33 packages from 14 RustDesk Git repositories. `input-linux` configures the virtual keyboard, including Num Lock, Caps Lock and Scroll Lock LEDs and `MSC_SCAN`, and reads key and LED state from that device's event node. Upstream `evdev` supplies the Linux key constants and relative mouse interface. [Keyboard adapter](../src/server/uinput/keyboard.rs) · [Cargo.lock](../Cargo.lock)

Windows r7 归档后，Linux uinput 迁移将工作区的 RustDesk Git 依赖降至 14 个仓库的 33 个包。`input-linux` 配置虚拟键盘、数字锁定灯、大写锁定灯、滚动锁定灯和 `MSC_SCAN`，并从该设备的事件节点读取按键与 LED 状态。上游 `evdev` 提供 Linux 按键常量和相对鼠标接口。[键盘适配器](../src/server/uinput/keyboard.rs) · [Cargo.lock](../Cargo.lock)

The Linux virtual mouse now also uses `input-linux` for device setup and event writes. A Release probe on Ubuntu 24.04 x64 verified 11 event frames through the kernel input node, including absolute and relative motion, all three buttons and both vertical wheel directions. It also checked axis limits and device recreation with new limits. [Mouse adapter](../src/server/uinput/mouse.rs)

Linux 虚拟鼠标也改用 `input-linux` 创建设备和写入事件。Ubuntu 24.04 x64 上的 Release 探针通过内核输入节点验证了 11 帧事件，覆盖绝对和相对移动、三个按键和两个垂直滚轮方向，并检查了坐标范围及按新范围重建设备。[鼠标适配器](../src/server/uinput/mouse.rs)

An isolated Release probe ran the production keyboard adapter on Ubuntu 24.04 x64 with kernel 6.8.0-147. The kernel exposed the same 545 key capabilities as the removed fork, all three lock LEDs and `MSC_SCAN`. The probe verified press and release state for Left Shift and Right Control and on/off state for each LED. The probe exercised `/dev/uinput` and `/dev/input/event*`. Full desktop sessions remain pending.

独立 Release 探针在 Ubuntu 24.04 x64、内核 6.8.0-147 上运行了生产键盘适配器。内核报告的 545 个键码与原分支一致，并提供三个锁定灯和 `MSC_SCAN`。探针通过 `/dev/uinput` 和 `/dev/input/event*` 核验了左 Shift、右 Ctrl 的按下和释放状态，以及三个锁定灯的亮灭状态。桌面完整会话仍待验证。

The post-uinput lockfile has SHA-256 `8c5ab493b49646acbd27bd2dda31120bf04f5aff9bba90010aef8ad88bbf8c22`. The Windows MSVC check passed for the RustViewer and virtual-display libraries with that lockfile. The X11 keyboard still uses the TFC fork. Upstream TFC 0.7.0 remaps one spare keycode and restores it when the context drops. The fork rotates through available keycodes and supports explicit restoration while the context stays open. [X11 adapter](../libs/enigo/src/linux/nix_impl.rs)

Linux uinput 迁移后的锁文件 SHA-256 为 `8c5ab493b49646acbd27bd2dda31120bf04f5aff9bba90010aef8ad88bbf8c22`。Windows MSVC 锁定检查覆盖了 RustViewer 和虚拟显示两个库。X11 键盘仍使用 TFC 分支。上游 TFC 0.7.0 只重映射一个备用键码，并在上下文销毁时恢复。分支会轮换可用键码，也支持在上下文仍打开时主动恢复映射。[X11 适配器](../libs/enigo/src/linux/nix_impl.rs)

On the same lockfile, RustViewer passed an offline `cargo check` for `x86_64-unknown-linux-gnu` in 30.98 seconds with `linux-pkg-config`. A repeat explicitly naming `linux-pkg-config,flutter` passed in 1.43 seconds. The default features already enable `flutter`. The Windows host used an Ubuntu 24.04 target sysroot, target `pkgconf`, Zig C and C++ compilers, and LLVM `ar`. After the virtual-mouse change, the current lockfile passed the explicit check in 1 minute 25 seconds and linked the Release core in 11 minutes 32 seconds. The resulting `liblibrustviewer.so` has SHA-256 `1826f4ad50f0492393525e0c9ea511c5e8762c30bba090454838ae7edc92cffb`. [Cargo.lock](../Cargo.lock)

同一锁文件通过了 `x86_64-unknown-linux-gnu` 的离线 `cargo check`。首次指定 `linux-pkg-config` 耗时 30.98 秒，复跑显式指定 `linux-pkg-config,flutter` 耗时 1.43 秒。默认特性已启用 `flutter`。检查在 Windows 宿主进行，使用 Ubuntu 24.04 目标 sysroot、目标 `pkgconf`、Zig C/C++ 编译器和 LLVM `ar`。虚拟鼠标修改后，当前锁文件通过了同一显式特性检查，耗时 1 分 25 秒。Release 核心链接耗时 11 分 32 秒。产物 `liblibrustviewer.so` 的 SHA-256 为 `1826f4ad50f0492393525e0c9ea511c5e8762c30bba090454838ae7edc92cffb`。[Cargo.lock](../Cargo.lock)

The legacy configuration reader and writer now use `toml_edit 0.19.15` with its default features and continue to convert typed values through `nextjson`. This dropped `toml 0.7.8` from the lockfile. The Windows `hbb_common` run passed 99 tests, including legacy configuration, credentials and TOML table and mixed-array round trips. The DNS64 test was skipped. [Configuration codec](../libs/hbb_common/src/config/file.rs)

旧配置读写使用默认特性的 `toml_edit 0.19.15`，配置类型继续通过 `nextjson` 转换。锁文件移除了 `toml 0.7.8`。Windows `hbb_common` 通过 99 项测试，覆盖旧配置、凭据、TOML 表和混合数组的往返转换。DNS64 测试跳过。[配置编解码](../libs/hbb_common/src/config/file.rs)

| Component / 组件 | Implementation / 实现 |
| --- | --- |
| Calendar, build stamps, log timestamps and recording names / 日历、构建时间、日志时间戳和录制文件名 | [`tzcraft 0.1.2`](https://crates.io/crates/tzcraft/0.1.2) · [Clock](../libs/hbb_common/src/clock.rs) |
| Transfer mtime and log rotation / 传输 mtime 和日志轮转 | [Transfer finalization](../libs/base/src/fs.rs) · [File logger](../libs/hbb_common/src/file_log.rs) |
| SOCKS5 | [`tokio-socks 0.5.3`](https://crates.io/crates/tokio-socks/0.5.3) · [`fast-socks5 1.0.0`](https://crates.io/crates/fast-socks5/1.0.0) |
| Linux and macOS wake locks / Linux 和 macOS 唤醒锁 | [`dbus 0.9.12` on Linux](../src/platform/linux/power.rs) · [`keepawake 0.6.1` on macOS](../src/platform/macos.rs) |
| Desktop wallpapers / 桌面壁纸 | [Linux desktop settings](../src/platform/linux/wallpaper.rs) · [Windows system API](../src/platform/windows.rs) · [Upstream Linux command reference](https://crates.io/crates/wallpaper/3.2.0) |
| Opus codec / Opus 编解码 | [Rust bindings and wrapper](../libs/scrap/src/opus.rs) · [Xiph libopus](https://github.com/xiph/opus/tree/v1.5.2) |
| System and process information / 系统和进程信息 | [`sysinfo 0.40.4`](https://crates.io/crates/sysinfo/0.40.4) |
| Flutter chat / Flutter 聊天 | [`dash_chat_2 0.0.18`](https://pub.dev/packages/dash_chat_2/versions/0.0.18) · [Chat page](../flutter/lib/common/widgets/chat_page.dart) |
| Address book tags / 通讯录标签 | [Flutter `TextPainter` and `ListView.builder`](../flutter/lib/common/widgets/address_book.dart) |
| Tray and drawing overlay event loop / 托盘和画笔窗口事件循环 | [`tao 0.38.0`](https://crates.io/crates/tao/0.38.0) · [macOS URL and reopen events](../src/platform/macos.rs) |
| Deep links after r4 / r4 之后的深链接 | [`app_links 7.2.2`](https://pub.dev/packages/app_links/versions/7.2.2) · [Flutter link handling](../flutter/lib/common.dart) · [Windows runner](../flutter/windows/runner/main.cpp) |
| Remote desktop cursors / 远程桌面光标 | [Flutter Windows cursor channel](../flutter/lib/native/custom_cursor.dart) · [GTK 3](../flutter/linux/remote_cursor.cc) · [AppKit](../flutter/macos/Runner/MainFlutterWindow.swift) |
| Linux virtual keyboard / Linux 虚拟键盘 | [`input-linux 0.7.1`](https://crates.io/crates/input-linux/0.7.1) · [`evdev 0.12.2`](https://crates.io/crates/evdev/0.12.2) |
| Desktop screen bounds, work area and scale / 桌面屏幕边界、工作区和缩放 | [Dart API](../flutter/lib/native/desktop_screen.dart) · [Win32](../flutter/packages/window_size/windows/screen_plugin.cpp) · [GTK 3](../flutter/linux/my_application.cc) · [AppKit](../flutter/macos/Runner/MainFlutterWindow.swift) |
| Main window management / 主窗口管理 | [`window_manager 0.5.2`](https://pub.dev/packages/window_manager/versions/0.5.2) · [Saved window geometry](../flutter/lib/native/desktop_window.dart) |
| Desktop window and engine creation / 桌面窗口及引擎创建 | [`desktop_multi_window 0.3.1`](https://pub.dev/packages/desktop_multi_window/versions/0.3.1) · [Session window routing](../flutter/lib/utils/multi_window_manager.dart) |
| Local IPC transport / 本地 IPC 传输 | [Tokio Unix sockets and Windows named pipes](../src/ipc/transport.rs) · [Peer authorization](../src/ipc/auth.rs) |
| Desktop CPU video textures / 桌面 CPU 视频纹理 | [RustViewer Flutter plugin](../flutter/packages/texture_rgba_renderer) · [Rust callback](../src/flutter.rs) |
| Windows D3D11 video textures / Windows D3D11 视频纹理 | [D3D11 texture plugin](../flutter/packages/texture_rgba_renderer/windows/d3d11_texture.cpp) · [Rust callback](../src/flutter.rs) |

The screen channel replaces the `window_size` Git dependency. The local Windows plugin keeps the `window_size_plugin` CMake target and registration symbol called by the existing multi-window plugin for secondary engines. A Release probe using the rebuilt Windows runner checked the enumerated monitor and the main and child windows. They reported the same 1920 × 1080 bounds, 1920 × 1040 work area and scale of 1.0. The test session exposed one active monitor. The x64 Linux runner and eight native plugins cross-linked against the Flutter Release engine. The macOS runner passed Swift parsing. Mixed-DPI and native macOS screen checks are pending.

屏幕通道替换了 `window_size` Git 依赖。Windows 本地插件保留 `window_size_plugin` CMake 目标和现有多窗口插件为子窗口引擎调用的注册符号。使用重建的 Windows runner 运行 Release 探针，枚举的显示器、主窗口和子窗口均返回 1920 × 1080 边界、1920 × 1040 工作区和 1.0 缩放。测试会话只有一块活动显示器。Linux x64 runner 和八个原生插件已与 Flutter Release 引擎交叉链接。macOS runner 通过 Swift 语法检查。混合 DPI 和 macOS 原生屏幕实测待完成。

On Ubuntu 24.04 x64, the Release application mapped its AOT library and presented a first frame on both Xvfb X11 and Weston 13 Wayland. The Wayland trace includes a surface buffer attachment and commit. The application AOT archive is 14,009,224 bytes with host SHA-256 `121dad785e172c0e5b77a37fccc3377836eaa5e9606b31f3082081f14241404c`. The application smoke log is `rv-linux-flutter-release/guest-cirx9krj/serial.log`.

在 Ubuntu 24.04 x64 上，Release 应用在 Xvfb X11 和 Weston 13 Wayland 上均映射 AOT 库并显示首帧。Wayland 跟踪记录了 surface buffer 的附加和提交。应用 AOT 归档为 14,009,224 字节，宿主 SHA-256 为 `121dad785e172c0e5b77a37fccc3377836eaa5e9606b31f3082081f14241404c`。应用冒烟日志位于 `rv-linux-flutter-release/guest-cirx9krj/serial.log`。

The Release screen and cursor probe reported the same geometry and work area for the main and secondary windows on each backend. X11 returned 1600 × 900 and Wayland returned 1024 × 640, both with scale 1.0. Both windows passed RGBA cursor creation, selection, deletion and invalid-hotspot rejection. Weston returned from `child.close()` and exited with status 0. X11 exited with status 1 before the close-return marker. Both backends logged an implicit-view removal warning. The 2,229,128-byte probe AOT has matching guest and host SHA-256 `11bf71b1af43f0f91d9bb367720c156747b211ec1210c24d7033598edee50b17`. Logs are in `rv-linux-flutter-release/guest-9bib30py/serial.log` and `aot-guest-312h5rcp/aot-serial.log`. Multiple monitors remain pending.

Release 屏幕和光标探针在每个后端的主、子窗口均取得相同的屏幕边界和工作区。X11 为 1600 × 900，Wayland 为 1024 × 640，缩放均为 1.0。主、子窗口均通过 RGBA 光标的创建、启用、删除和非法热点拒绝。Weston 从 `child.close()` 返回，进程以状态 0 退出。X11 在关闭返回标记前以状态 1 退出。两个后端均记录了隐式视图移除警告。探针 AOT 为 2,229,128 字节，来宾与宿主的 SHA-256 均为 `11bf71b1af43f0f91d9bb367720c156747b211ec1210c24d7033598edee50b17`。日志位于 `rv-linux-flutter-release/guest-9bib30py/serial.log` 和 `aot-guest-312h5rcp/aot-serial.log`。多屏实测待完成。

A temporary diagnostic build deferred GTK child destruction and removed both mouse emission hooks. X11 still exited from a GDK `BadAccess` error on GLX request 150, minor request 26. Weston again reported that child close returned and exited with status 0. The diagnostic build is isolated from the shipping source. Its log is `rv-linux-flutter-release/guest-00oz5ld7/serial.log`.

临时诊断构建将 GTK 子窗口销毁推迟到关闭回调返回后，并移除了两个鼠标信号钩子。X11 仍因 GDK 收到 GLX 请求 150、子请求 26 的 `BadAccess` 错误退出。Weston 再次记录了子窗口关闭返回，进程以状态 0 退出。诊断构建与发行源码隔离。日志位于 `rv-linux-flutter-release/guest-00oz5ld7/serial.log`。

The X11 software-renderer run with Impeller enabled aborted while drawing text, before reaching child-window closure. Its log is `rv-linux-flutter-release/guest-o819mn49/serial.log`.

X11 在启用 Impeller 的软件渲染模式下，绘制文本时中止，未运行到关闭子窗口。日志位于 `rv-linux-flutter-release/guest-o819mn49/serial.log`。

With Impeller disabled and software rendering selected for X11, the isolated build returned from `child.close()` and exited with status 0 on X11. The default Weston path also returned and exited with status 0 in this run. The default X11 renderer still needs its closure fix verified. The log is `rv-linux-flutter-release/guest-gl9d5feu/serial.log`.

隔离构建在 X11 上禁用 Impeller 并使用软件渲染后，`child.close()` 正常返回，进程以状态 0 退出。同轮测试中，Weston 默认渲染路径也正常返回并以状态 0 退出。X11 默认渲染路径的关闭修复仍待验证。日志位于 `rv-linux-flutter-release/guest-gl9d5feu/serial.log`。

With OpenGL selected and Impeller disabled, X11 still exited with status 1 on child closure. A separate synchronous X11 trace captured `libGLX` under `gdk_gl_context_make_current` and `gdk_window_begin_draw_frame`. Weston exited with status 0 in both runs. Evidence is in `rv-linux-flutter-release/guest-a7jp3s34/serial.log` and `rv-linux-flutter-release/guest-v5_f012h/serial.log`.

使用 OpenGL 并禁用 Impeller 时，X11 仍在关闭子窗口时以状态 1 退出。另一次 X11 同步跟踪在 `gdk_gl_context_make_current` 和 `gdk_window_begin_draw_frame` 的调用栈中捕获了 `libGLX` 错误。两轮中的 Weston 进程均以状态 0 退出。证据位于 `rv-linux-flutter-release/guest-a7jp3s34/serial.log` 和 `rv-linux-flutter-release/guest-v5_f012h/serial.log`。

The X11 Release client connected to the Xvfb host over loopback and initialized a VP8 video handler for display 0. The Weston client opened its window, but the run timed out before the same video marker appeared. The probe used the pre-replacement texture plugin and checked decoder initialization. The session log is `rv-linux-flutter-release/guest-34wpe58d/serial.log`.

X11 Release 客户端通过回环直连 Xvfb 主机，为显示器 0 初始化了 VP8 视频处理器。Weston 客户端打开了窗口，但在出现同一视频标记前超时。探针使用替换前的纹理插件，检查项为解码器初始化。会话日志位于 `rv-linux-flutter-release/guest-34wpe58d/serial.log`。

The next run used the local CPU texture plugin and rebuilt application AOT. Each viewer profile included an explicit test ID and the probe allowed 180 seconds for the video marker. Both the X11 and Weston clients initialized a VP8 handler for display 0 over loopback to the Xvfb host. The 13,992,840-byte application AOT SHA-256 is `0d9e7a3ed9749b14877a4305c733d56bf5d15e7253a74be4f5b6a1446199f4a7`. Evidence is in `rv-linux-flutter-release/guest-z5jiptmb/serial.log` and `aot-guest-nrcwdf3l/aot-serial.log`.

新一轮测试使用本地 CPU 纹理插件和重建的应用 AOT。每个查看端配置写入独立测试 ID，视频标记等待上限为 180 秒。X11 与 Weston 客户端均通过回环直连 Xvfb 主机，为显示器 0 初始化 VP8 视频处理器。应用 AOT 为 13,992,840 字节，SHA-256 为 `0d9e7a3ed9749b14877a4305c733d56bf5d15e7253a74be4f5b6a1446199f4a7`。证据位于 `rv-linux-flutter-release/guest-z5jiptmb/serial.log` 和 `aot-guest-nrcwdf3l/aot-serial.log`。

The follow-up run logged the first decoded frame returned by the pixel-buffer plugin to Flutter's raster thread. Both the X11 and Weston viewers initialized VP8 and handed off a 1600 × 900 remote frame. This run used the same application AOT and an isolated plugin with logging at the pixel-copy callback. Evidence is in `rv-linux-flutter-release/guest-9puvb2lw/serial.log`.

后续测试在像素缓冲插件的复制回调中记录了首次交给 Flutter 光栅线程的解码帧。X11 和 Weston 查看端均初始化 VP8 并交付 1600 × 900 的远程帧。测试沿用同一应用 AOT，并使用仅在像素复制回调增加日志的隔离插件。证据位于 `rv-linux-flutter-release/guest-9puvb2lw/serial.log`。

The local CPU texture plugin replaces the Flutter `texture_rgba_renderer` Git fork. It uses Flutter pixel-buffer textures on Windows and Linux, and a Core Video pixel-buffer pool on macOS. The native bridge retains frames while Flutter consumes them and uses opaque handles to reject submissions after closure. The Rust callback symbol and per-engine plugin registration remain compatible. The Linux Release runner cross-linked with the new plugin. The macOS Objective-C implementation passed syntax checks for ARM64 and for x64 at the macOS 10.14 deployment target. [Plugin source](../flutter/packages/texture_rgba_renderer)

本地 CPU 纹理插件替换了 Flutter `texture_rgba_renderer` Git 分支。Windows 和 Linux 使用 Flutter 像素缓冲纹理，macOS 使用 Core Video 像素缓冲池。原生桥在 Flutter 读取期间保留帧，并用不透明句柄拒绝关闭后的提交。Rust 回调符号和各引擎的插件注册方式保持兼容。Linux Release runner 与新插件完成交叉链接。macOS Objective-C 实现通过了 ARM64 和部署目标为 macOS 10.14 的 x64 语法检查。[插件源码](../flutter/packages/texture_rgba_renderer)

The Windows x64, Ubuntu X11 and Ubuntu Wayland Release probes each completed three texture registration and closure cycles, read back exact red, green, blue and white pixels from a padded input frame, and checked rejection of a truncated frame and closed handles. All three exited with status 0. The Windows probe used the r8 runner with the rebuilt plugin DLL and a probe AOT snapshot. The Linux probe AOT SHA-256 is `6a095ae7b75b4a36324ef888eb483e8e7a9a09cd6a2ed9e8ad418a6a915c316c`. Evidence is in `rv-pixel-buffer-win-probe-da636517713d4206995f583f915f3972/pixel-buffer-verification.json` and `rv-linux-flutter-release/guest-x0kune1h/serial.log`. The full Windows x64 Release application also rebuilt with the local plugin, and 107 Flutter tests passed using the r8 core.

Windows x64、Ubuntu X11 和 Ubuntu Wayland 的 Release 探针均完成三轮纹理注册与关闭。从带行填充的输入帧读回的红、绿、蓝、白像素与预期逐字节一致，并验证了截短帧和已关闭句柄的拒绝。三个进程均以状态 0 退出。Windows 探针使用 r8 runner、重建的插件 DLL 和探针 AOT。Linux 探针 AOT 的 SHA-256 为 `6a095ae7b75b4a36324ef888eb483e8e7a9a09cd6a2ed9e8ad418a6a915c316c`。证据位于 `rv-pixel-buffer-win-probe-da636517713d4206995f583f915f3972/pixel-buffer-verification.json` 和 `rv-linux-flutter-release/guest-x0kune1h/serial.log`。Windows x64 完整 Release 应用也使用本地插件重建，并以 r8 核心通过 107 项 Flutter 测试。

A second Release probe used the rebuilt Windows runner and the Ubuntu X11 and Wayland runners. Each completed three cycles, read back the expected pixels while resizing from 2 × 2 to 1 × 1 and back, and closed the texture while a worker isolate kept submitting frames. All three exited with status 0. Evidence is in `rv-pixel-buffer-win-resize-d9f0c1ba90344effb3784a5138d6d39b/pixel-buffer-verification.json` and `rv-linux-flutter-release/guest-opr43ufy/serial.log`. The Linux probe AOT SHA-256 is `02884fe3bbb32699297187ad6d5f07b5e58b7297848881660c652e607e045bff`.

第二轮 Release 探针使用重建的 Windows runner 和 Ubuntu 的 X11、Wayland runner。三组各完成三轮，核对从 2 × 2 切换至 1 × 1 再切回时的像素，并在独立 isolate 持续提交帧时关闭纹理。三个进程均以状态 0 退出。证据位于 `rv-pixel-buffer-win-resize-d9f0c1ba90344effb3784a5138d6d39b/pixel-buffer-verification.json` 和 `rv-linux-flutter-release/guest-opr43ufy/serial.log`。Linux 探针 AOT 的 SHA-256 为 `02884fe3bbb32699297187ad6d5f07b5e58b7297848881660c652e607e045bff`。

The same local plugin replaces the Windows `flutter_gpu_texture_renderer` Git dependency. A D3D11 shared texture feeds Flutter, and the Rust hardware decoder obtains the Flutter graphics adapter LUID. The plugin holds each texture until Flutter completes unregistration on the raster thread. The Windows Release probe used D3D11 fixtures on Flutter's adapter in the main window and two successive child windows. Each engine completed three cycles and read back exact colors after updating a shared texture in place and switching from 2 × 2 to 1 × 1 and back. Both child windows closed with a registered texture still present. The probe DLL SHA-256 is `d82b59af083374e3e390943e19e6aef6a6053735915efd2189c4a4e3160d06a7`. The core passed locked check and Release build with `flutter,vram`, and the Flutter suite passed 107 tests using the r8 core. The probe report is `rv-d3d11-win-probe-retry-ec994355d34144f19c1b884c891ecabc/d3d11-verification.json`.

同一本地插件替换了 Windows `flutter_gpu_texture_renderer` Git 依赖。Flutter 使用 D3D11 共享纹理，Rust 硬件解码器取得 Flutter 图形适配器的 LUID。插件持有纹理，直至 Flutter 在光栅线程完成注销。Windows Release 探针在主窗口和依次打开的两个子窗口中，使用 Flutter 图形适配器创建的 D3D11 测试帧。每个引擎完成三轮，逐像素核对了同尺寸内容更新，以及从 2 × 2 切换至 1 × 1 再切回的输出。两个子窗口关闭时都还登记有一个纹理。探针 DLL 的 SHA-256 为 `d82b59af083374e3e390943e19e6aef6a6053735915efd2189c4a4e3160d06a7`。核心通过 `flutter,vram` 锁定检查及 Release 构建，Flutter 以 r8 核心通过 107 项测试。探针报告位于 `rv-d3d11-win-probe-retry-ec994355d34144f19c1b884c891ecabc/d3d11-verification.json`。

The rebuilt Windows Release client with `flutter,vram` authenticated direct, forced-relay and automatic fallback sessions and rejected the incorrect password. The local relay pairing counts increased by 0, 1, 1 and 0. Its core SHA-256 is `68fc465292601effb9f401670a1fe20cd7d764f0859b3c18141334ce62ef99aa`. Evidence is in `rv-100-routes-154978afd7b44fb2a8d48fdd2f727a52`.

以 `flutter,vram` 重建的 Windows Release 客户端通过直连、强制中继和自动回退认证，并拒绝错误密码。四项的本地中继配对计数分别增加 0、1、1、0。核心 SHA-256 为 `68fc465292601effb9f401670a1fe20cd7d764f0859b3c18141334ce62ef99aa`。证据位于 `rv-100-routes-154978afd7b44fb2a8d48fdd2f727a52`。

A Windows x64 Release core built with `flutter,hwcodec,vram` negotiated H.264, H.265 and VP8 in successive loopback desktop sessions. H.264 and H.265 selected the NVIDIA VRAM decoder on the Flutter adapter LUID 88380. VP8 used the CPU texture path. The viewer showed all four colors of the desktop marker for every codec. The harness terminated each viewer process after the close timeout, so this run verifies video rendering only. The core SHA-256 is `07fef415ae8a82b644f73be74808ce4409f84e654d2f9812c10de9aeaa9c5372`. The report and cropped marker images are in `rv-d3d11-video-ud6ey5xq`.

用 `flutter,hwcodec,vram` 构建的 Windows x64 Release 核心在三次回环桌面会话中分别协商了 H.264、H.265 和 VP8。H.264 和 H.265 在 Flutter 适配器 LUID 88380 上选用 NVIDIA VRAM 解码，VP8 走 CPU 纹理路径。三种编解码器的查看端窗口均呈现了桌面标记的四种颜色。关闭超时后测试驱动终止了各查看端进程，本轮验收范围为视频渲染。核心 SHA-256 为 `07fef415ae8a82b644f73be74808ce4409f84e654d2f9812c10de9aeaa9c5372`。报告及标记裁图位于 `rv-d3d11-video-ud6ey5xq`。

The Windows Release build with upstream `window_manager 0.5.2` passed the four local connection routes and ran 104 Flutter tests with 3 skips. In separate H.264, H.265 and VP8 sessions it displayed the four-color marker, hid the remote window on close, sent `Peer close` to the host and stopped the decode loop. The H.264 and H.265 test processes were ended by cleanup after the session had closed. The connection logs are in `rv-100-routes-13e8d44da7d64b01b5797008a4db4db5`, and the video and session-close logs are in `rv-d3d11-video-1wpkhq13`. That build used the multi-window fork.

使用上游 `window_manager 0.5.2` 的 Windows Release 构建通过四项本地连接路由，Flutter 测试 104 项通过、3 项跳过。H.264、H.265 和 VP8 会话均显示四色标记，关闭时远程窗口隐藏、对端收到 `Peer close`，本端解码循环退出。H.264 和 H.265 的测试进程在会话关闭后由测试驱动结束。连接日志位于 `rv-100-routes-13e8d44da7d64b01b5797008a4db4db5`，视频及会话关闭日志位于 `rv-d3d11-video-1wpkhq13`。该构建使用多窗口分支。

The Windows CMake installation image with Tokio IPC and the wakelock fix passed the four connection routes, with relay pairing deltas of 0, 1, 1 and 0. In three warm `--connect` sessions, H.264 and H.265 used NVIDIA VRAM decoding and VP8 used CPU decoding. Each displayed the four-color marker, hid the remote window, reported `Peer close` on the host and stopped the decode loop. Closing the main window then exited with status 0 in each run. The core SHA-256 is `8c7b21e5b2ef86cb3d6d469331e287be8b6e3a5f909357d53e157983bc40d759`. The route and video evidence is in `rv-100-routes-662dffc5812b4da7a44c68b4d7c87e96` and `rv-d3d11-video-q9xeifji`. This image predates the change to `desktop_multi_window 0.3.1`.

包含 Tokio IPC 和唤醒锁修复的 Windows CMake 安装映像通过四项连接路由，中继配对分别增加 0、1、1、0。三次运行中 `--connect` 会话均显示四色标记。H.264 和 H.265 使用 NVIDIA VRAM 解码，VP8 使用 CPU 解码。关闭后，远程窗口均隐藏，对端记录 `Peer close`，本端解码循环退出，随后关闭主窗口均以状态 0 退出。核心 SHA-256 为 `8c7b21e5b2ef86cb3d6d469331e287be8b6e3a5f909357d53e157983bc40d759`。路由和视频证据分别位于 `rv-100-routes-662dffc5812b4da7a44c68b4d7c87e96` 和 `rv-d3d11-video-q9xeifji`。该映像早于切换到 `desktop_multi_window 0.3.1`。

A subsequent VP8 run forwarded `--connect` to an already open Windows client. It displayed all four colors, sent `Peer close` and stopped the decoder. The remote window stayed visible for the 12-second observation period. Closing the main window then exited with status 0. The report is in `rv-d3d11-video-ep9z3iyk/verification.json`.

随后将 `--connect` 转发给已启动的 Windows 客户端。VP8 会话显示四色、对端收到 `Peer close`，本端解码循环退出。远程窗口在 12 秒观察期内仍然可见。随后关闭主窗口，进程以状态 0 退出。报告位于 `rv-d3d11-video-ep9z3iyk/verification.json`。

The next Windows Release build calls `show()` before the close confirmation only for hidden or minimized remote windows. Three independent runs forwarded `--connect` to an open main window. H.264 and H.265 used NVIDIA VRAM decoding on adapter LUID 88380, and VP8 used software decoding. All three displayed the four-color marker. After closing the remote window, the host received `Peer close`, the decoder exited and the remote window hid. Closing the still-visible main window then exited with status 0 in each run. The core SHA-256 is `af6f1daa1e2a243f1a3c2498a6ac2537f5486c9fb9298147415ab9b3b06fd454`. Reports and close logs are in `rv-d3d11-video-6bf33mha`, `rv-d3d11-video-c2lu5n5w` and `rv-d3d11-video-u1epddl5`.

下一版 Windows Release 仅在远程窗口隐藏或最小化时，于关闭确认前调用 `show()`。三轮独立测试分别向已打开的主窗口转发 `--connect`。H.264 和 H.265 使用适配器 LUID 88380 上的 NVIDIA VRAM 解码，VP8 使用软件解码。三轮均显示四色标记。关闭远程窗口后，对端收到 `Peer close`，本端解码退出，远程窗口隐藏。随后关闭仍可见的主窗口，三轮的进程退出码均为 0。核心 SHA-256 为 `af6f1daa1e2a243f1a3c2498a6ac2537f5486c9fb9298147415ab9b3b06fd454`。报告及关闭日志位于 `rv-d3d11-video-6bf33mha`、`rv-d3d11-video-c2lu5n5w` 和 `rv-d3d11-video-u1epddl5`。

The same Release build passed direct, forced relay, automatic fallback and incorrect-password rejection. The local relay pairing deltas were 0, 1, 1 and 0. The logs are in `rv-100-routes-e9d9021a1c0b4c08bfa5367f22113dec`.

同一 Release 构建通过直连、强制中继、自动回退和错误密码拒绝。本地中继配对计数分别增加 0、1、1 和 0。日志位于 `rv-100-routes-e9d9021a1c0b4c08bfa5367f22113dec`。

The Linux Release runner with upstream `window_manager 0.5.2` cross-linked with all eight plugins and the Wayland shortcuts inhibitor. On Xvfb and Weston it presented a first frame and passed main and child screen geometry and cursor checks. The child window closed and the process exited with status 0 on Weston. X11 still exited with status 1 after GDK reported GLX `BadAccess` on request 150, minor request 26. Evidence is in `rv-linux-flutter-release/guest-ch2e9_eu/serial.log`.

使用上游 `window_manager 0.5.2` 的 Linux Release runner 与八个插件及 Wayland 快捷键抑制模块完成交叉链接。Xvfb 和 Weston 均显示首帧，并通过主、子窗口屏幕几何和光标检查。Weston 的子窗口正常关闭，进程以状态 0 退出。X11 仍在 GDK 报告 GLX 请求 150、子请求 26 的 `BadAccess` 后以状态 1 退出。证据位于 `rv-linux-flutter-release/guest-ch2e9_eu/serial.log`。

The subsequent application snapshot was generated with Linux `gen_snapshot`. It is 14,009,224 bytes with SHA-256 `da552b2b3db218aae214e1cee41e29927793d5141e7ef01daee976daa04b9a22`. Xvfb mapped the AOT library and presented a first frame. The loopback connection reached the VP8 decoder. The first run did not record a remote raster frame or confirm Weston first-frame output. The snapshot and runtime logs are `rv-linux-flutter-release/aot-guest-msh2okoc/aot-serial.log` and `rv-linux-flutter-release/guest-k6jowqp1/serial.log`.

后续应用快照由 Linux `gen_snapshot` 生成，大小为 14,009,224 字节，SHA-256 为 `da552b2b3db218aae214e1cee41e29927793d5141e7ef01daee976daa04b9a22`。Xvfb 映射了 AOT 库并显示首帧，回环连接启动了 VP8 解码器。首次运行未记录远程光栅帧，也未确认 Weston 首帧。日志位于 `rv-linux-flutter-release/aot-guest-msh2okoc/aot-serial.log` 和 `rv-linux-flutter-release/guest-k6jowqp1/serial.log`。

With the rebuilt Windows Release application, automatic direct access, forced relay, automatic fallback and incorrect-password rejection changed the local relay pairing count by 0, 1, 1 and 0. The first three authenticated. Cold URI, forwarded URI and forwarded `--connect` each authenticated over one observed TCP connection. These runs used the current runner and AOT with the new Windows texture DLL, whose SHA-256 is `039ed86ba5b77e8194b8b11d66f5826c155f208deb4f98963d18fed0aac9255c`. Evidence is in `rv-100-routes-63b04da51b494e34a30eede6f242e9c1` and `rv-app-links-windows-2vbt899z/verification.json`.

重建后的 Windows Release 应用通过自动直连、强制中继、自动回退和错误密码拒绝，中继配对分别增加 0、1、1、0。前三项完成认证。冷启动 URI、运行中 URI 和运行中 `--connect` 均通过一条观测到的 TCP 连接完成认证。测试使用当前 runner、AOT 和新 Windows 纹理 DLL，其 SHA-256 为 `039ed86ba5b77e8194b8b11d66f5826c155f208deb4f98963d18fed0aac9255c`。证据位于 `rv-100-routes-63b04da51b494e34a30eede6f242e9c1` 和 `rv-app-links-windows-2vbt899z/verification.json`。

The certificate and WebRTC dependency graph uses `time 0.3.36`. The optional `hwcodec` build uses `humantime` through an older `bindgen` and `env_logger`. RustViewer uses `tzcraft 0.1.2` for calendar time, `std::time::Instant` for elapsed time and Tokio for asynchronous deadlines. [Cargo.lock](../Cargo.lock) · [Bundled notices](../flutter/assets/licenses/native-dependency-notices.txt)

证书和 WebRTC 依赖图使用 `time 0.3.36`。可选 `hwcodec` 构建经旧版 `bindgen` 和 `env_logger` 传递引入 `humantime`。RustViewer 用 `tzcraft 0.1.2` 处理日历时间，用 `std::time::Instant` 测量耗时，并用 Tokio 执行异步超时。

The portable packer and virtual display both use the root workspace lockfile. The all-feature, all-target Cargo audit found no `chrono`, `filetime`, `reqwest`, or Serde 0.9. `libp2p 0.57.1` uses `multiaddr 0.19.1`, which depends on Serde 1 without a feature flag. WebRTC also uses Serde 1. [Cargo.lock](../Cargo.lock)

便携打包器和虚拟显示均使用工作区根锁文件。全特性、全目标 Cargo 审计已确认依赖图中没有 `chrono`、`filetime`、`reqwest` 或 Serde 0.9。`libp2p 0.57.1` 使用 `multiaddr 0.19.1`，后者依赖 Serde 1，该依赖没有可关闭的特性开关。WebRTC 也使用 Serde 1。

## Calendar archive provenance · 时间迁移归档来源

| Archive / 归档 | Library / 库 | SHA-256 |
| --- | --- | --- |
| Windows r8 | `librustviewer.dll` | `81417203905d0027bdbb3093bcfdb8d1b131277993aa81e3814bd85985979d30` |
| Windows r8 | `dylib_virtual_display.dll` | `9c35d0d1ee4ea948eb6e5b93fe7abaa1922ccf75a896ab54771a173848a88822` |
| Windows r8 | `window_size_plugin.dll` | `dca1bd1e1459975fb4f7456bbe93f4e9b7ad40899fb995b0d0c2cdeaa22f8581` |
| Windows r8 | `data/app.so` | `0f6696c4722ed8976ba381e3080770abd25cb0c9035680cedb602414511fd783` |
| Windows r8 | `rustviewer.exe` | `b140be1242a24863c1da54e220b1c4c3a7b1a7ce52fd3d926a838ad74b5466fb` |
| Windows r7 | `librustviewer.dll` | `df5fb90c9118c847aa01c94fdfa473954617f729ac68a91dc6e6fd90309d6c16` |
| Windows r7 | `dylib_virtual_display.dll` | `fa82b739bbffacb734ce86543e48b70238e8645fa3903628013a72d981a3e062` |
| Windows r7 | `data/app.so` | `8c75dc1e69c5dabd76eebd948e7eaded9c7e8b0dbb0a780a5bc333b3a73b7e75` |
| Windows r7 | `rustviewer.exe` | `773802b547a1fac32f50fe38205667c6615f3412e6164df418499b2d9881ec06` |
| Windows r6 | `librustviewer.dll` | `39c853cdbd3efe9b8518d5093366443d164e74249c167bd7874742911cf8c245` |
| Windows r6 | `data/app.so` | `8c75dc1e69c5dabd76eebd948e7eaded9c7e8b0dbb0a780a5bc333b3a73b7e75` |
| Windows r5 | `librustviewer.dll` | `39c853cdbd3efe9b8518d5093366443d164e74249c167bd7874742911cf8c245` |
| Windows r5 | `data/app.so` | `b026b33308c9bece0e82551d21576e69ce6b0f69f248677ea03b26baaf8ed27f` |
| Windows r4 | `librustviewer.dll` | `39c853cdbd3efe9b8518d5093366443d164e74249c167bd7874742911cf8c245` |
| Windows r4 | `data/app.so` | `66b524aebc7127a131e6006b0297f71ea51f72299044373c8512812c4d00621a` |
| Windows r2 | `librustviewer.dll` | `c0edf8812d3c9da073c3ae2c57d33067975ae7f3becfadffaea554271dc0df75` |
| Windows r3 | `librustviewer.dll` | `83786b401d052b2839c4c7221adba0a51472949f5297abd3263b8fd4eee7e108` |
| Windows r3 | `data/app.so` | `66b524aebc7127a131e6006b0297f71ea51f72299044373c8512812c4d00621a` |
| Android r5 | `lib/arm64-v8a/librustviewer.so` | `b5fefe4a8944dacd7dc750879e1e19cf9ea5a46fe4b4a3f85c8d9ee27fe28437` |
| Android r5 | `lib/arm64-v8a/libapp.so` | `3dfdfa82cac923925c077a03f87774527c51df37597245e6fec43dce22dfe039` |
| Android r3 | `lib/arm64-v8a/librustviewer.so` | `368bfc3f4c2fb32f136590769b969a1cd8e0216eefbc828309cdf837be8ed437` |
| Android r3 | `lib/arm64-v8a/libapp.so` | `545dffbcb0e7aaea77c966d9421f26ffe3626dcd41ca975d65bd2b9359ba59fd` |

The lockfiles recorded during Windows r3 packaging were Cargo `50dc3b8f8680cb66d5920b1c35376409679429154317eff49aeec9cdc7313548` and Flutter `e4f4cad7dba7e2434323f926dc35f43830f797afb109e520eecdfd5c5ddcad13`. The Windows r2 Rust and Flutter builds overlapped subsequent source edits. Its package checks identify the exact binaries above. [Package checksums](../README.md)

Windows r3 打包期间记录的 Cargo 锁文件为 `50dc3b8f8680cb66d5920b1c35376409679429154317eff49aeec9cdc7313548`，Flutter 锁文件为 `e4f4cad7dba7e2434323f926dc35f43830f797afb109e520eecdfd5c5ddcad13`。Windows r2 的 Rust 和 Flutter 构建与后续源码编辑有重叠。上表以库哈希标识实测二进制。[发行包校验值](../README-ZH.md)

The Windows r4 build input record, `rv-tz-r4-workspace-inputs.json`, has SHA-256 `cea7875f6caef2273fe928e5dda7ff8725b8c5e33a0d4d5c8b86c446d0033b72`. It records the root base commit `dc3cbfa6bce185e90b93576fe6a362c2c40703ca`, 814 workspace files and 31 `hbb_common` files. The recorded Cargo lockfile hash is `7b9cb8ef64003d473dfc16cf4c0ca3f8740b2826995f014b52ea8357c63de4c7`. The Flutter lockfile hash matches r3. The capture and clipboard cross-build fixes landed after the r4 input snapshot.

Windows r4 的构建输入记录 `rv-tz-r4-workspace-inputs.json` 的 SHA-256 为 `cea7875f6caef2273fe928e5dda7ff8725b8c5e33a0d4d5c8b86c446d0033b72`。其中记录了主仓库基点 `dc3cbfa6bce185e90b93576fe6a362c2c40703ca`、814 个工作区文件和 31 个 `hbb_common` 文件。Cargo 锁文件哈希为 `7b9cb8ef64003d473dfc16cf4c0ca3f8740b2826995f014b52ea8357c63de4c7`。Flutter 锁文件哈希与 r3 一致。采集与剪贴板的交叉构建修复晚于 r4 输入记录。

After the Windows r4 snapshot, the macOS capture code was aligned with Core Graphics 0.24 and the virtual keyboard state moved to the main thread. The Rust core passed a locked macOS ARM64 `cargo check` with the macOS 15.5 SDK, and `macos.mm` passed a syntax check. The Rust core also passed a locked Android ARM64 `cargo check` with default features plus `flutter`. These checks precede the deep-link change. [macOS capture and platform code](../src/platform/macos.rs) · [Virtual keyboard state](../src/server/input_service.rs)

Windows r4 输入记录之后，macOS 采集代码已适配 Core Graphics 0.24，虚拟键盘状态已移到主线程。Rust 核心使用 macOS 15.5 SDK，通过了 macOS ARM64 锁定 `cargo check`，`macos.mm` 通过语法检查。Android ARM64 Rust 核心也通过了默认特性加 `flutter` 的锁定 `cargo check`。这些检查早于深链接迁移。

The Android r5 APK was rebuilt with the locked Release Rust core for `aarch64-linux-android` and the Flutter mobile link routing change. Its Cargo lockfile SHA-256 is `8e02f566af3870d3e70cc6205f05bb1f7915d59581539e1f21abc7ce23ff4265`. It retains `com.blue.rustviewer`, version name `1.0.0`, version code `68` and minimum API `24`. The packaged fonts and all 15 launcher PNGs match the source assets. The APK ZIP and all four ARM64 shared libraries passed 16 KiB alignment checks. The Windows r5 archive predates the last mobile-only Dart routing edit.

Android r5 APK 使用锁定的 `aarch64-linux-android` Release Rust 核心重新构建，并包含 Flutter 移动端深链接路由修改。Cargo 锁文件的 SHA-256 为 `8e02f566af3870d3e70cc6205f05bb1f7915d59581539e1f21abc7ce23ff4265`。应用 ID 为 `com.blue.rustviewer`，版本名为 `1.0.0`，版本号为 `68`，最低 API 为 `24`。内置字体和 15 个启动器 PNG 均与源素材一致。APK ZIP 和四个 ARM64 动态库通过 16 KiB 对齐检查。Windows r5 归档早于最后一处仅影响移动端的 Dart 路由修改。

The macOS service installer now uses the RustViewer profile path and copies available TOML files into the root profile with modes `0700` for the directory and `0600` for the files. The update script targets the RustViewer process. The locked macOS ARM64 Rust check passed and the config copy shell logic was exercised with a simulated installer. Native service installation and update tests require macOS. [Service scripts](../src/platform/privileges_scripts)

macOS 服务安装脚本现使用 RustViewer 配置路径，将已有 TOML 文件复制到 root 配置目录。目录权限为 `0700`，文件权限为 `0600`。更新脚本按 RustViewer 进程名处理。macOS ARM64 Rust 锁定检查通过，配置复制逻辑已通过模拟安装器验证。服务安装和更新仍需在 macOS 上实测。[服务脚本](../src/platform/privileges_scripts)

## Deep-link regression · 深链接回归

Windows r8 rebuilt the Flutter Release runner and both Rust DLLs. The Cargo lockfile SHA-256 is `c28da26caed1cf880e61cb12f93bf1aac079791e6889215fb7359fbe86f8bdc8`. The Flutter lockfile SHA-256 is `e3525142f45e9cc6e52ee4bbfe14e8ab2c7f1c92768621611bf859979cb83c64`. Both r8 packages match all 96 staging files by SHA-256. The extracted MSI passed direct, forced relay, automatic fallback and incorrect-password rejection. Relay pairing increased by 0, 1, 1 and 0, respectively. Cold URI, forwarded URI and forwarded `--connect` each authenticated over one observed TCP connection. The Rust DLL passed 107 Flutter tests, HTTPS, untrusted-certificate rejection, CONNECT proxy credentials and proxy rejection. The stalled TLS connection stopped after 12,010 ms. [Package checksums](../README.md)

Windows r8 重建了 Flutter Release runner 和两个 Rust DLL。Cargo 锁文件 SHA-256 为 `c28da26caed1cf880e61cb12f93bf1aac079791e6889215fb7359fbe86f8bdc8`，Flutter 锁文件 SHA-256 为 `e3525142f45e9cc6e52ee4bbfe14e8ab2c7f1c92768621611bf859979cb83c64`。两个 r8 发行包均与 96 个打包文件逐项匹配 SHA-256。MSI 解包客户端通过直连、强制中继、自动回退和错误密码拒绝，中继配对分别增加 0、1、1、0。冷启动 URI、运行中转发 URI 和运行中转发 `--connect` 各通过一条观测到的 TCP 连接完成认证。Rust DLL 通过 107 项 Flutter 测试，覆盖 HTTPS、不受信任证书拒绝、CONNECT 代理凭据和代理拒绝。TLS 停滞连接在 12,010 毫秒后结束。[发行包校验值](../README-ZH.md)

Windows r9 is archived under `flutter/build/windows/x64/1.0.0+68-tzcraft-r9`. The archived runner and portable EXE report product and company `RustViewer`, version `1.0.0+68`, and the upstream copyright and AGPLv3 notice. The MSI license was generated from the repository's `LICENCE`. Each distribution matched all 95 files in the CMake install manifest by SHA-256. The extracted MSI passed direct access, forced relay, automatic fallback and incorrect-password rejection, with relay pairing deltas of 0, 1, 1 and 0. The portable EXE SHA-256 is `d19926e89942dfe3ffbc82fc7c3a9b114d9c19dadbde1b29475b51ca06ed5ec8` and the MSI SHA-256 is `9fbc257790d8511ca4ed1b471378ccfa21554e7f373f93d3635590f95d96a247`. The archived Flutter lockfile predates the `window_manager` migration. The input hashes are in `rv-r9-package-17633ca247ac42489fc09ba11bff4a60/inputs.json`, and the route logs are in `rv-100-routes-c19b0db4760d4302b573bcb6182a1a7a`.

Windows r9 归档于 `flutter/build/windows/x64/1.0.0+68-tzcraft-r9`。归档中的 runner 和便携 EXE 的产品及公司名均为 `RustViewer`，版本为 `1.0.0+68`，并附上游版权和 AGPLv3 声明。MSI 许可文本从仓库根目录的 `LICENCE` 生成。便携 EXE 和 MSI 各自与 CMake 安装清单中的 95 个文件逐项匹配 SHA-256。MSI 解包客户端通过直连、强制中继、自动回退和错误密码拒绝，中继配对分别增加 0、1、1、0。便携 EXE 的 SHA-256 为 `d19926e89942dfe3ffbc82fc7c3a9b114d9c19dadbde1b29475b51ca06ed5ec8`，MSI 的 SHA-256 为 `9fbc257790d8511ca4ed1b471378ccfa21554e7f373f93d3635590f95d96a247`。归档使用迁移 `window_manager` 前的 Flutter 锁文件。输入哈希位于 `rv-r9-package-17633ca247ac42489fc09ba11bff4a60/inputs.json`，路由日志位于 `rv-100-routes-c19b0db4760d4302b573bcb6182a1a7a`。

Closing the visible main window of the extracted r9 MSI in a standalone run exited with status 0. An initial warm `--connect` run displayed the H.264 four-color marker, followed by two retries that timed out looking for the marker. A later probe verified the source marker on screen and placed each remote window at fixed bounds. In three separate warm `--connect` runs, H.264 and H.265 displayed the four-color marker using NVIDIA VRAM decoding and VP8 displayed it using CPU decoding. In each case the host logged `Peer close`, the viewer's decoder loop exited, the remote window remained visible for the 12-second observation window, and closing the visible main window exited with status 0. The standalone exit is in `rv-d3d11-video-0irxhygc/verification.json`. The three codec records are in `rv-d3d11-video-i0yl19jp`, `rv-d3d11-video-t42m137c` and `rv-d3d11-video-9az1ngs8`.

r9 MSI 解包版在独立运行中关闭可见主窗口后，进程以状态 0 退出。首次运行中转发 `--connect` 的测试显示了 H.264 四色标记，之后两次复测等待标记超时。改进后的探针先确认源标记可见，再把远程窗口放到固定位置和尺寸。三次独立的运行中 `--connect` 测试均显示了四色标记，H.264 和 H.265 使用 NVIDIA VRAM 解码，VP8 使用 CPU 解码。三次关闭会话时，对端均记录 `Peer close`，本端解码循环均退出，远程窗口在 12 秒观察期内仍然可见。随后关闭可见主窗口，进程均以状态 0 退出。独立退出记录位于 `rv-d3d11-video-0irxhygc/verification.json`，三组编解码器记录位于 `rv-d3d11-video-i0yl19jp`、`rv-d3d11-video-t42m137c` 和 `rv-d3d11-video-9az1ngs8`。

The r8 and slim archived cores each completed two same-input runs for the device list, HTTP and each transfer direction. All eight authenticated transfers used the same peer build and verified paths, sizes, SHA-256 and second-resolution modification times for all 128 files. The shared Flutter Profile build kept the device-list UI constant. [Per-run measurements and binary hashes](windows-measurements.json)

r8 和 slim 归档核心分别为设备列表、HTTP 和两个传输方向各完成两轮同输入测试。八轮传输均通过认证，使用同一个对端构建，并逐项校验 128 个文件的路径、大小、SHA-256 和秒级修改时间。设备列表使用同一 Flutter Profile 构建。[逐轮数据及二进制哈希](windows-measurements.json)

The r13 and slim archived cores repeated the same four workloads using a shared Flutter Profile device-list build and an isolated test profile. Build P95 was 36.35–39.96 ms on r13 and 36.94–39.46 ms on slim. The 64 GETs took 636.78–1928.71 ms on r13 and 250.16–339.98 ms on slim. Downloads took 7.91–8.13 s on r13 and 7.09–7.48 s on slim. Uploads took 9.13–26.38 s on r13 and 9.68–14.85 s on slim. All eight transfers matched the source inventory. QEMU and Android emulators were active during the measurements, and the upload timings varied substantially between runs. [Per-run timings, RSS and hashes](windows-measurements.json)

r13 和 slim 归档核心在隔离测试配置中重跑了同样四项负载，设备列表共用 Flutter Profile 构建。r13 和 slim 的帧构建 P95 分别为 36.35–39.96 ms 和 36.94–39.46 ms，64 次 GET 分别为 636.78–1928.71 ms 和 250.16–339.98 ms，下载分别为 7.91–8.13 s 和 7.09–7.48 s，上传分别为 9.13–26.38 s 和 9.68–14.85 s。八轮传输均与源文件清单一致。测量期间 QEMU 和 Android 模拟器仍在运行，两轮上传的耗时波动较大。[逐轮耗时、RSS 和哈希](windows-measurements.json)

| RSS sample · 内存采样 | slim (MiB) | r13 (MiB) |
| --- | ---: | ---: |
| 1,000 devices after scrolling · 1,000 台设备滚动后 | 206.7–207.4 | 208.0–224.1 |
| 64 GETs, peak sampled · 64 次 GET 采样峰值 | 242.9–246.7 | 236.6–241.8 |
| 128 MiB download, peak sampled · 下载采样峰值 | 247.6–250.2 | 245.4–247.5 |
| 128 MiB upload, peak sampled · 上传采样峰值 | 243.1–249.2 | 245.5–256.9 |

The extracted Windows r8 MSI ran with separate Windows profile directories for a hand-written legacy TOML fixture and for encrypted `00` credentials written by the slim archive. Both retained the configured ID and nested TOML values. The direct server listened on the port from each legacy configuration. A loopback file-transfer session rejected the wrong password and authenticated with the correct password for both fixtures. The plaintext fixture's saved TOML contains `00`-encoded ID and password fields. The encrypted fixture remained byte-for-byte identical after the r8 ID check, and the current user's TOML files matched their starting hashes.

Windows r8 MSI 解包客户端使用独立的 Windows 配置目录，分别读取手写的旧 TOML 配置和 slim 归档生成的 `00` 加密凭据。两项均保留设备 ID 和嵌套表的值，直连服务按旧配置中的端口监听。回环文件传输会话在两组配置下均拒绝错误密码、接受正确密码。明文夹具写回的 TOML 中，ID 和密码字段均采用 `00` 编码。r8 查询 ID 后，加密夹具逐字节保持一致，当前用户的 TOML 文件哈希也与测试前一致。

Windows r7 rebuilt the two Rust DLLs with `cargo build --offline --locked --release --lib -p rustviewer -p dylib_virtual_display -j 7`. Cargo.lock had SHA-256 `8e02f566af3870d3e70cc6205f05bb1f7915d59581539e1f21abc7ce23ff4265`. The installer reuses the r6 Flutter runner, plugins and AOT snapshot. Both packages match all 96 staging files by SHA-256. The extracted MSI passed direct, forced relay, automatic fallback and incorrect-password rejection, with local relay pairing changes of 0, 1, 1 and 0. Each cold URI, forwarded URI and forwarded `--connect` authenticated over one TCP connection. The packaged core passed 107 Flutter tests and the HTTPS, proxy and timeout checks. [Package checksums](../README.md)

Windows r7 通过 `cargo build --offline --locked --release --lib -p rustviewer -p dylib_virtual_display -j 7` 重建两个 Rust DLL。Cargo.lock 的 SHA-256 为 `8e02f566af3870d3e70cc6205f05bb1f7915d59581539e1f21abc7ce23ff4265`。安装包沿用 r6 的 Flutter runner、插件和 AOT 快照。两个包都逐项匹配 96 个打包文件的 SHA-256。MSI 解包客户端通过直连、强制中继、自动回退和错误密码拒绝，中继配对分别增加 0、1、1、0。冷启动 URI、转发 URI 和转发 `--connect` 各通过一条 TCP 连接认证。发行核心通过 107 项 Flutter 测试以及 HTTPS、代理和超时检查。[发行包校验值](../README-ZH.md)

The r7 acceptance workspace inventory, `rv-r6-current-workspace-inputs.json`, has SHA-256 `ed8abbe53077240ecc4d7e218c9319c35266c1b4c043957f619dfb1c99741ac8`. The Flutter runner and AOT snapshot came from the r6 build with Flutter lockfile SHA-256 `28500840c2a3a307ac1e639c5a07c166377915199739eb78da2534be255811db`. The TLS timeout case stopped after 12,005 ms.

r7 验收工作区清单 `rv-r6-current-workspace-inputs.json` 的 SHA-256 为 `ed8abbe53077240ecc4d7e218c9319c35266c1b4c043957f619dfb1c99741ac8`。Flutter runner 和 AOT 快照来自 r6 构建，Flutter 锁文件的 SHA-256 为 `28500840c2a3a307ac1e639c5a07c166377915199739eb78da2534be255811db`。TLS 停滞用例在 12,005 ms 后结束。

The r7 and slim archived cores each completed two authenticated loopback downloads through the same Dart FFI driver and a common sender. All four runs verified paths, sizes, SHA-256 and second-resolution modification times for 128 files totaling 128 MiB. [Raw download timings and RSS samples](windows-measurements.json)

r7 和 slim 归档核心均通过同一个 Dart FFI 驱动和发送端完成了两轮已认证的回环下载。四轮均通过了 128 个文件的相对路径、大小、SHA-256 和秒级修改时间校验，每轮共 128 MiB。[下载耗时和 RSS 原始数据](windows-measurements.json)

The same archived cores each completed two uploads with the same Dart FFI driver and a common receiver using the desktop connection manager. Each run verified the same 128 files and attributes. Earlier attempts timed out when the test receiver filled its stdout pipe. Continuously reading the receiver's output resolved the stall. [Raw upload timings and RSS samples](windows-measurements.json)

两版归档核心各用同一 Dart FFI 驱动完成两轮上传，对端通过桌面连接管理器接收。每轮都校验了同一批 128 个文件及其属性。早期试验因接收端写满标准输出管道而超时，驱动改为持续读取输出后，四轮均成功完成。[上传耗时和 RSS 原始数据](windows-measurements.json)

Windows r6 rebuilt the Flutter runner and AOT snapshot using Flutter lockfile SHA-256 `28500840c2a3a307ac1e639c5a07c166377915199739eb78da2534be255811db` and reused the r4 Rust DLL. The MSI administrative image and the portable executable each match all 96 staged files by SHA-256. The Flutter suite passed 107 tests with the packaged Rust DLL, including HTTP concurrency and the custom cursor lifecycle. [Package checksums](../README.md)

Windows r6 使用 SHA-256 为 `28500840c2a3a307ac1e639c5a07c166377915199739eb78da2534be255811db` 的 Flutter 锁文件重建 runner 和 AOT 快照，并复用 r4 Rust DLL。MSI 解包目录与便携 EXE 分别和 96 个打包文件逐项匹配 SHA-256。使用打包版 Rust DLL 跑完了 107 项 Flutter 测试，覆盖并发 HTTP 和自定义光标的创建、启用及删除。[发行包校验值](../README-ZH.md)

On Windows r6, direct, forced relay, automatic fallback and incorrect password changed the local relay pairing count by 0, 1, 1 and 0. The direct, relay and fallback cases authenticated. The cold URI, forwarded URI and forwarded `--connect` cases each authenticated over a single TCP connection. The Linux cursor backend and runner integration cross-compiled for x64 against Ubuntu 24.04 GTK 3 and the Flutter headers. The AppKit cursor backend passed Swift syntax checking.

Windows r6 的本机直连、强制中继、自动回退和错误密码用例的中继配对增量分别为 0、1、1、0。直连、中继和自动回退均完成认证。冷启动 URI、转发 URI 和转发 `--connect` 各通过一条 TCP 连接完成认证。Linux 光标后端和 runner 接入使用 Ubuntu 24.04 GTK 3 与 Flutter 头文件通过 x64 交叉编译，AppKit 光标后端通过 Swift 语法检查。

The post-r4 Flutter lockfile has SHA-256 `f99dab671f2f9b806fd5560f2046c1c40263b6d73e932551b6963a523afed7c7`. With `app_links 7.2.2` and `wakelock_plus 1.2.8`, all 106 Flutter tests passed. The Windows r5 MSI and portable EXE contain the same 97 staged files and reuse the r4 Rust DLL. On the extracted MSI, a cold-start URI, a URI forwarded to the running client, and a forwarded native `--connect` all authenticated against a local peer through the same client process. Each invocation opened one TCP connection during the check. The iOS and macOS podspec versions, checksums and deployment targets were verified with CocoaPods Core 1.16.2. Apple runtime testing is pending.

r4 之后的 Flutter 锁文件 SHA-256 为 `f99dab671f2f9b806fd5560f2046c1c40263b6d73e932551b6963a523afed7c7`。使用 `app_links 7.2.2` 和 `wakelock_plus 1.2.8` 时，106 项 Flutter 测试全部通过。Windows r5 的 MSI 和便携 EXE 含有相同的 97 个打包文件，并复用 r4 原生 DLL。MSI 解包客户端的冷启动 URI、运行中转发 URI 和原生 `--connect` 转发均通过同一客户端进程向本机受控端完成认证，每次调用均观察到一条 TCP 连接。iOS 和 macOS 的 podspec 版本、校验值和部署目标已通过 CocoaPods Core 1.16.2 核对，Apple 原生运行回归待完成。

The locally signed Android r5 test copy matches all 484 entries of the unsigned archive. The installed APK on the dedicated ARM64 API 27 emulator matched the signed copy by SHA-256 `dc9549de25c29aa36b05fd62de90821cb56b74afcee2a6dcb8994724f87815bf`. A cold-start URI and URIs sent while the app was open, including from Settings, authenticated with the local test peer. The running-app chat test recorded the reply from the Windows peer and the visible Android keyboard.

Android r5 本地签名测试副本与未签名归档的 484 个条目逐项一致。专用 ARM64 API 27 模拟器上已安装 APK 的 SHA-256 为 `dc9549de25c29aa36b05fd62de90821cb56b74afcee2a6dcb8994724f87815bf`，与签名副本一致。冷启动 URI 和运行中 URI 均向本机受控端完成认证，运行中也覆盖了设置页打开的情况。聊天测试记录了 Windows 对端回复和 Android 软键盘显示。

On a later Android r5 run, the receiver again authenticated the warm-link session. The emulator's UI automation timed out during the draft and send checks. The separate API 30 x86_64 AVD timed out waiting for the package service. On the API 27 ARM64 AVD, one retry reached a responsive package service but APK installation exceeded 190 seconds. The next retry reported boot completion and a registered package service, but the package command timed out before the staged installation. MediaProjection, the two remote screen markers and end-to-end audio remain pending for this archive.

Android r5 的追加复测再次通过了运行中链接的会话认证。草稿和发送测试期间，模拟器的 UI 自动化超时。独立的 API 30 x86_64 AVD 等待包管理服务时超时。API 27 ARM64 AVD 一次重试进入可响应的包管理服务，但 APK 安装超过 190 秒。再次重试时，系统报告启动完成且包管理服务已注册，但包管理命令在分阶段安装开始前超时。该归档的 MediaProjection 授权、两种远端画面标记和端到端音频仍待验证。

The next API 27 run completed staged installation and checked the installed SHA-256. The app again authenticated a warm URI. The chat probe timed out waiting for the reply on screen, and the projection probe could not open Settings. Evidence is in `rv-android-r5-api27-readiness.log`, `rv-android-r5-api27-584zrul6` and `rv-android-r5-chat-ocr-rs_9o1ia`.

下一轮 API 27 测试完成了分阶段安装并核对了已安装 APK 的 SHA-256。应用再次通过运行中 URI 认证。聊天探针等待界面显示回复时超时，投屏探针未能打开设置。证据位于 `rv-android-r5-api27-readiness.log`、`rv-android-r5-api27-584zrul6` 和 `rv-android-r5-chat-ocr-rs_9o1ia`。

The Android `arm-neon-android` and `x64-android` media installations completed at vcpkg baseline `9e593bb18ea69cc5095e012465dcd675a822ed0d`. Both include AOM, `cpu-features`, FFmpeg, libjpeg-turbo, libvpx, libyuv and Opus. The Android core and APK builds are tracked separately. Logs are `rv-fdroid-arm-neon-android-assembler.log` and `rv-fdroid-x64-android-isolated-media.log`.

Android 的 `arm-neon-android` 和 `x64-android` 媒体依赖已在 vcpkg 基线 `9e593bb18ea69cc5095e012465dcd675a822ed0d` 上安装完成，均包含 AOM、`cpu-features`、FFmpeg、libjpeg-turbo、libvpx、libyuv 和 Opus。日志位于 `rv-fdroid-arm-neon-android-assembler.log` 与 `rv-fdroid-x64-android-isolated-media.log`。Android 核心及 APK 构建待验。

The Android manifest conditions were checked with vcpkg dry runs against the pinned baseline. The `arm64-android`, `arm-neon-android`, `x64-android` and `x86-android` plans retained the same seven target libraries and versions and dropped the separate host media installations. The fifth Ubuntu F-Droid attempt used the earlier manifest. The before and after plans are in `rv-android-vcpkg-plan-29e4e72fc1f54030af19a1174e20514d`.

在锁定基线上对 Android 清单条件运行了 vcpkg dry-run。`arm64-android`、`arm-neon-android`、`x64-android` 和 `x86-android` 都保留了相同的七个目标库及版本，省去了单独安装宿主媒体库的步骤。第五轮 Ubuntu F-Droid 构建使用变更前的清单。对照计划位于 `rv-android-vcpkg-plan-29e4e72fc1f54030af19a1174e20514d`。

The locked Android x86_64 Release core built with `flutter` and has 16 KiB ELF load-segment alignment. The unsigned x86_64 APK is archived under `flutter/build/app/outputs/flutter-apk/1.0.0+68-tzcraft-x64`. Android build tools verified `com.blue.rustviewer`, version `1.0.0+68`, minimum API 24, x86_64 native code and 16 KiB ZIP alignment. Its SHA-256 is `20c009b90c31893e68941401c4bad3d21dd6faa42e911e76d3a393162e6edbb0`. This archive was built on Windows with the locked dependencies. The three-ABI F-Droid build remains pending.

Android x86_64 核心以 `flutter` 特性完成锁定 Release 构建，ELF 加载段按 16 KiB 对齐。未签名 x86_64 APK 归档于 `flutter/build/app/outputs/flutter-apk/1.0.0+68-tzcraft-x64`。Android 构建工具核对了应用 ID `com.blue.rustviewer`、版本 `1.0.0+68`、最低 API 24、x86_64 原生代码和 16 KiB ZIP 对齐。APK 的 SHA-256 为 `20c009b90c31893e68941401c4bad3d21dd6faa42e911e76d3a393162e6edbb0`。该归档在 Windows 上使用锁定依赖构建，三 ABI F-Droid 构建仍待完成。

The Android ARM64 and ARMv7 Release cores built with `flutter,hwcodec` and the locked `hwcodec` revision after its build script was patched to select C++ sources by the Cargo target OS. That F-Droid build staged the patch over the pinned upstream archive for the ARM builds. The ARM64 core has 16 KiB ELF load-segment alignment. Both ARM cores link `libmediandk.so`. The ARM64 unsigned APK passed Android build tools checks for `com.blue.rustviewer`, `1.0.0+68`, API 24 minimum, API 36 target, single-ABI packaging and 16 KiB ZIP alignment. Its SHA-256 is `6249210244d8e9de6ed6222c4dcb28ddbc84b4c870671012efb1e2a54952b22c`. Build evidence is in `rv-android-arm64-hwcodec-target-release.log`, `rv-android-armv7-hwcodec-target-retry.log` and `rv-android-arm64-v8a-apk-453d55bb6ae34ffbaeee553d69f1f3c7`. [Historical target OS patch](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/res/fdroid/patches/hwcodec-android-target.patch) · [Current build script](../third_party/hwcodec/build.rs)

Android ARM64 和 ARMv7 核心使用 `flutter,hwcodec` 特性和锁定的 `hwcodec` 版本完成 Release 构建。补丁使构建脚本按 Cargo 目标系统选择 C++ 源文件。该轮 F-Droid ARM 构建从锁定的上游归档生成临时补丁副本。ARM64 核心的 ELF 加载段按 16 KiB 对齐，两种 ARM 核心均链接 `libmediandk.so`。ARM64 未签名 APK 通过应用 ID `com.blue.rustviewer`、版本 `1.0.0+68`、最低 API 24、目标 API 36、单 ABI 和 16 KiB ZIP 对齐核对。APK 的 SHA-256 为 `6249210244d8e9de6ed6222c4dcb28ddbc84b4c870671012efb1e2a54952b22c`。构建证据位于 `rv-android-arm64-hwcodec-target-release.log`、`rv-android-armv7-hwcodec-target-retry.log` 和 `rv-android-arm64-v8a-apk-453d55bb6ae34ffbaeee553d69f1f3c7`。[历史目标系统补丁](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/res/fdroid/patches/hwcodec-android-target.patch) · [当前构建脚本](../third_party/hwcodec/build.rs)

The first Ubuntu F-Droid run could not reach the Rustup bootstrap URL. The second installed the SDK, Rust and the pinned Cargo tools, then lost the GitHub connection during the vcpkg clone in `arm64-v8a:prebuild`. The retry uses the same guest work disk and supplies a Git bundle of the pinned vcpkg checkout. The first two runs produced no APKs. Logs are in `rv-fdroid-build-tnj1zy_s` and `rv-fdroid-build-cs0uli0w`.

首次 Ubuntu F-Droid 构建无法访问 Rustup 启动脚本。第二轮安装了 SDK、Rust 和锁定的 Cargo 工具，随后在 `arm64-v8a:prebuild` 克隆 vcpkg 时与 GitHub 断开。重试复用来宾工作盘，并通过 Git bundle 提供同一锁定版本的 vcpkg。前两轮均未生成 APK，日志位于 `rv-fdroid-build-tnj1zy_s` 和 `rv-fdroid-build-cs0uli0w`。

The third run built vcpkg, downloaded the Flutter engine and resolved the locked Cargo dependencies. In ARM64 prebuild, vcpkg downloaded CMake 4.4.0 and failed to fetch Ninja 1.13.2 with curl error 56. That run produced no APKs. The next run seeds the per-ABI vcpkg download caches with the Ninja archive verified against the pinned SHA-512. The third run log is `rv-fdroid-build-dtk4r62u/serial.log`.

第三轮完成 vcpkg 编译、Flutter 引擎下载及 Cargo 锁定依赖解析。ARM64 预构建期间，vcpkg 下载了 CMake 4.4.0，随后下载 Ninja 1.13.2 时遇到 curl 错误 56，本轮未产出 APK。后续重试把按锁定 SHA-512 校验的 Ninja 归档放入各 ABI 的 vcpkg 下载缓存。第三轮日志位于 `rv-fdroid-build-dtk4r62u/serial.log`。

The fourth run passed Ninja setup and reached installation of the host AOM library. The fetch of the pinned AOM commit from `aomedia.googlesource.com` exited 128 during `arm64-v8a:prebuild`. The run produced no APKs. The log is `rv-fdroid-build-dm7wv921/serial.log`. The retry supplies the existing vcpkg source archives for the pinned AOM and libyuv commits and checks their SHA-512 hashes before booting the guest.

第四轮通过 Ninja 准备阶段，进入宿主 AOM 库安装。`arm64-v8a:prebuild` 从 `aomedia.googlesource.com` 拉取锁定的 AOM 提交时，Git 以状态码 128 退出。本轮未产出 APK，日志位于 `rv-fdroid-build-dm7wv921/serial.log`。重试沿用锁定提交对应的 AOM 和 libyuv vcpkg 源码归档，并在启动来宾机前校验 SHA-512。

The fifth run completed host and ARM64 AOM and ARM64 `cpu-features`. ARM64 prebuild stopped when the Meson 1.9.0 download returned curl error 56. The run produced no APKs. The next run reuses the guest disk, uses the updated Android host conditions and supplies the Meson archive and the other locked media source archives after SHA-512 verification. [Android dependency manifest](../vcpkg.json) The fifth log is `rv-fdroid-build-rasabcgr/serial.log`.

第五轮完成了宿主与 ARM64 的 AOM 以及 ARM64 的 `cpu-features`。ARM64 预构建因 Meson 1.9.0 下载返回 curl 错误 56 而停止，本轮未产出 APK。后续构建复用来宾磁盘，使用更新后的 Android 宿主条件，并预置经 SHA-512 校验的 Meson 和其他锁定媒体源码归档。第五轮日志位于 `rv-fdroid-build-rasabcgr/serial.log`。[Android 依赖清单](../vcpkg.json)

The sixth run used the updated host conditions and reached Meson setup on ARM64. Curl error 56 while fetching `patchelf 0.19.0` stopped prebuild before any APK was produced. The later AOM connection error came from an earlier log retained on the reused disk. The snapshot SHA-256 is `1ccf6f1622e207babf9e9b3253003cfa934f429d3fe8caee377e9bfa242ba64b`. The log is `rv-fdroid-build-i3j7url0/serial.log`. The retry supplies the `patchelf` archive after verifying the SHA-512 pinned by vcpkg and prints only build-tree errors written during the failed phase.

第六轮使用更新后的宿主条件，ARM64 预构建进入 Meson 设置阶段。下载 `patchelf 0.19.0` 时返回 curl 错误 56，构建在产出 APK 前停止。随后打印的 AOM 连接错误来自复用磁盘上的旧日志。源码快照的 SHA-256 为 `1ccf6f1622e207babf9e9b3253003cfa934f429d3fe8caee377e9bfa242ba64b`，日志位于 `rv-fdroid-build-i3j7url0/serial.log`。重试使用按 vcpkg 固定 SHA-512 校验过的 `patchelf` 归档，失败时只打印该阶段写入的构建日志。

The seventh run passed `patchelf` setup and stopped at a shell syntax error in the patched FFmpeg `configure` script. The Windows source snapshot contained CRLF line endings in its vcpkg patches and shell templates. No APK was exported. The snapshot SHA-256 is `24a5b5e9e1ebe4260b54b628ceac7c7a701bb9484e942b57152f0768f138ef8b`, and the log is `rv-fdroid-build-9us64nn9/serial.log`. The eighth snapshot applies the Git LF attributes during export. All 23 FFmpeg patches applied to a fresh archive, and the resulting `configure` passed `bash -n`. [Line-ending rules](../.gitattributes)

第七轮完成 `patchelf` 设置，随后在应用补丁后的 FFmpeg `configure` 遇到 shell 语法错误。Windows 源码快照中的 vcpkg 补丁和 shell 模板使用了 CRLF 换行，本轮未导出 APK。源码快照的 SHA-256 为 `24a5b5e9e1ebe4260b54b628ceac7c7a701bb9484e942b57152f0768f138ef8b`，日志位于 `rv-fdroid-build-9us64nn9/serial.log`。第八轮导出时按 Git 属性转换 LF。在新解压的 FFmpeg 源码上应用了全部 23 个补丁，生成的 `configure` 通过 `bash -n` 检查。[换行规则](../.gitattributes)

The eighth snapshot has SHA-256 `e0c1c8933204834986abbadf3d1f9d20e7d659257aedd0743f0b846b68069db8`. Compared with run seven, 48 files differ only in line endings and 15 have content changes. Comparing the archive with the current tree using the same LF rules found changes in 13 files. They cover the Rust manifest and lockfile, native futures and their callers, process enumeration, the desktop toolbar, Windows primary-display selection, the three Rust examples and this record. The ARM64 build passed the previous FFmpeg configure failure and reached FFmpeg Release compilation. The archive and build log are in `rv-fdroid-build-dh2rfv9y`.

第八轮源码快照的 SHA-256 为 `e0c1c8933204834986abbadf3d1f9d20e7d659257aedd0743f0b846b68069db8`。与第七轮相比，48 个文件仅有换行差异，15 个有内容差异。沿用相同 LF 规则与当前源码树对比，共有 13 个文件变更，涉及 Rust 清单和锁文件、原生 `Future` 及其调用、进程枚举、桌面工具栏、Windows 主显示器选择、三个 Rust 示例和本记录。ARM64 构建已越过此前的 FFmpeg 配置失败点，进入 FFmpeg Release 编译。归档和构建日志位于 `rv-fdroid-build-dh2rfv9y`。

Run eight installed all seven ARM64 vcpkg dependencies. Bridge generation then stopped in `arm64-v8a:prebuild` because `cargo expand` selected the Linux host and could not find `glib-2.0.pc`. The guest exported zero APKs and did not reach the other ABIs. F-Droid prebuild now expands the bridge with the selected Android target and NDK environment. The retry adds Clang and libclang for bindgen and reuses the verified media downloads. [Build script](../flutter/build_fdroid.sh) · [Builder prerequisites](../flutter/README.md)

第八轮已安装全部七个 ARM64 vcpkg 依赖。`arm64-v8a:prebuild` 在生成桥接代码时停止，原因是 `cargo expand` 选择了 Linux 宿主目标，找不到 `glib-2.0.pc`。来宾未导出 APK，也未进入其他 ABI。F-Droid 预构建现已改用所选 Android 目标及 NDK 环境展开桥接代码。重试为 bindgen 增加 Clang 和 libclang，并复用已校验的媒体下载缓存。[构建脚本](../flutter/build_fdroid.sh) · [构建环境要求](../flutter/README.md)

The ninth snapshot includes the Android-target bridge change and has SHA-256 `a693737089fde544c1ae7e31728da1ac97a881d105226871d7a4b5fae991b1cf`. The guest and host verify each exported APK by SHA-256 before the package checks run. The snapshot and logs are in `rv-fdroid-build-hy_zgf56`.

第九轮快照包含 Android 目标桥接修订，SHA-256 为 `a693737089fde544c1ae7e31728da1ac97a881d105226871d7a4b5fae991b1cf`。每个导出的 APK 先核对来宾与宿主 SHA-256，再检查包内容。快照和日志位于 `rv-fdroid-build-hy_zgf56`。

Compared with run eight, the ninth archive changes 15 existing files and adds two Dart VM diagnostic files under `flutter_ffi/`. Of the existing files, only this audit differed from the working tree when the ninth snapshot was compared. The two generated diagnostic patterns are now ignored so future archives exclude them. The file comparison is in `rv-fdroid-build-hy_zgf56/source-comparison.json`.

第九轮归档较第八轮修改了 15 个既有文件，并在 `flutter_ffi/` 下新增了两个 Dart VM 诊断文件。对比第九轮归档与当时的工作树，既有文件中只有本审计记录存在差异。后续归档会按新增的忽略规则排除这两类生成文件。文件比较位于 `rv-fdroid-build-hy_zgf56/source-comparison.json`。

A later comparison with the working tree found changes in `.gitignore`, the root Cargo manifest and lockfile, the Windows certificate cleanup sources and this audit. The current tree also excludes both generated Dart VM files. The running ninth build uses the original ninth snapshot. Evidence is in `rv-fdroid-build-hy_zgf56/source-comparison-desktop-trim.json`.

再次与工作树比较时，`.gitignore`、根 Cargo 清单和锁文件、Windows 证书清理源码及本审计记录已有变更，工作树也已排除两个生成的 Dart VM 文件。正在运行的第九轮构建仍使用原始第九轮快照。证据位于 `rv-fdroid-build-hy_zgf56/source-comparison-desktop-trim.json`。

Read-only inspection of the ninth guest's work disk confirmed that bridge expansion selected `aarch64-linux-android` and wrote Android-target artifacts for `tokio-tungstenite`, `hbb_common` and `base`. The guest journal was still at the generator startup message when these files appeared because the generator captures Cargo output until expansion returns. The ninth snapshot predates the PTY registry migration.

第九轮来宾工作盘的只读检查确认，桥接展开使用 `aarch64-linux-android` 目标，并写出了 `tokio-tungstenite`、`hbb_common` 和 `base` 的 Android 目标编译文件。生成器在展开结束前暂存 Cargo 输出，这些文件写入时串口仍显示生成器启动消息。第九轮快照早于 PTY 注册表迁移。

The ninth guest produced an ARM64 Rust bridge with all 316 wire identifiers from the local bridge. Its generated Dart `frb_generated.dart` matched the local file after normalizing line endings, and both sides reported bridge content hash `-1741836494`. On the clean guest, `cargo expand` reported that `src/bridge_generated.rs` was initially absent, then FRB used the expansion output to generate it. The guest lacked `rustfmt`, so the F-Droid prebuild now installs that component with the pinned toolchain. The ninth source archive has SHA-256 `a693737089fde544c1ae7e31728da1ac97a881d105226871d7a4b5fae991b1cf` and its lockfile SHA-256 is `9b3fb9c0313e4331fadf3d1dfb3a42ce0f4dd322f0ad99bd88e367b82d9c8668`. Evidence is in `rv-fdroid-build-hy_zgf56/serial.log`. [Build script](../flutter/build_fdroid.sh)

第九轮来宾生成了 ARM64 Rust 桥接，包含本地桥接的全部 316 个 wire 标识符。统一换行符后，生成的 Dart `frb_generated.dart` 与本地文件一致，两端桥接内容哈希均为 `-1741836494`。全新来宾源码中的 `src/bridge_generated.rs` 最初不存在，`cargo expand` 报告后，FRB 仍使用展开结果生成了该文件。来宾缺少 `rustfmt`，F-Droid 预构建现随锁定工具链安装该组件。第九轮源码归档 SHA-256 为 `a693737089fde544c1ae7e31728da1ac97a881d105226871d7a4b5fae991b1cf`，锁文件 SHA-256 为 `9b3fb9c0313e4331fadf3d1dfb3a42ce0f4dd322f0ad99bd88e367b82d9c8668`。证据位于 `rv-fdroid-build-hy_zgf56/serial.log`。[构建脚本](../flutter/build_fdroid.sh)

The protocol guest input is staged in `rv-fdroid-protocol-build-3sam28ml`. Its source SHA-256 is `889f784b879393e7e80776ccff252914161255ed059e6e511626074d59ddc011`, and its lockfile SHA-256 is `ef6d52f0f3e09df41fa0454a62a5c273e4ce3acfaa737e42aedfe39bb22a3509`. Eight archived build inputs matched the protocol workspace under their Git line-ending attributes, including `Cargo.lock`, both protocol library manifests, the TCP and UDP sources, the F-Droid build script and the `hwcodec` patch. This snapshot precedes the Linux GStreamer update. The three Android targets resolve the same production package sets under both locks. The archived script installs the pinned toolchain's `rustfmt` component. The launch wrapper overwrote its kernel path variable with a Windows library handle, causing QEMU to exit before the guest booted.

协议版来宾输入已暂存于 `rv-fdroid-protocol-build-3sam28ml`，源码归档 SHA-256 为 `889f784b879393e7e80776ccff252914161255ed059e6e511626074d59ddc011`，锁文件 SHA-256 为 `ef6d52f0f3e09df41fa0454a62a5c273e4ce3acfaa737e42aedfe39bb22a3509`。按 Git 换行属性核对，归档中八个构建输入与协议版工作区一致，包含 `Cargo.lock`、两个协议库清单、TCP 和 UDP 源码、F-Droid 构建脚本及 `hwcodec` 补丁。该快照早于 Linux GStreamer 更新，三个 Android 目标在两份锁文件下解析出的生产依赖包集合相同。归档中的脚本会安装锁定工具链的 `rustfmt` 组件。启动脚本误用 Windows 库句柄覆盖了内核路径变量，QEMU 在来宾引导前退出。

The ninth guest's Dart generator completed all 25 actions and wrote 13 outputs. The guest passed ARM64 prebuild and entered ARM64 Release build, during which host QEMU exited with status 1. The export disk had an empty header. The current-source retry uses the unmodified launch driver and includes the Android link check. Its source SHA-256 is `f7166a1ac85b698ffcd4f6a689761a8a8dab9537c7fb9c561f45dec2d8016953` and its lockfile SHA-256 is `e29bd3331153a1c616157af6629ee335af3840bb085cc2fa51f5301f652e1c11`. Evidence is in `rv-fdroid-build-hy_zgf56` and `rv-fdroid-build-7vsb54b2`.

第九轮 Dart 生成器完成全部 25 个操作并写出 13 个文件，来宾通过 ARM64 预构建后进入 ARM64 Release 构建，期间宿主 QEMU 以状态 1 退出，导出盘的记录头为空。当前源码复测直接使用原启动脚本，包含 Android 链接检查。源码归档 SHA-256 为 `f7166a1ac85b698ffcd4f6a689761a8a8dab9537c7fb9c561f45dec2d8016953`，锁文件 SHA-256 为 `e29bd3331153a1c616157af6629ee335af3840bb085cc2fa51f5301f652e1c11`。证据位于 `rv-fdroid-build-hy_zgf56` 和 `rv-fdroid-build-7vsb54b2`。

The current-source F-Droid guest completed the ARM64 vcpkg step and started Flutter Rust Bridge. Read-only inspection of its work disk found updated Android-target Cargo artifacts during bridge expansion. Host QEMU exited with status 1 during that prebuild. No current Release compilation or APK export was observed. The subsequent server restart removed the temporary guest disk, so a later retry requires a new guest. The last recorded run was `rv-fdroid-build-7vsb54b2`.

当前源码的 F-Droid 来宾完成 ARM64 vcpkg 步骤并启动 Flutter Rust Bridge。对工作盘的只读检查发现桥接展开期间持续生成 Android 目标的 Cargo 工件。宿主 QEMU 在该预构建阶段以状态 1 退出，未观察到本轮 Release 编译或 APK 导出。随后服务器重启清除了临时来宾磁盘，续测需要新建来宾。最后一轮记录为 `rv-fdroid-build-7vsb54b2`。

On the dedicated API 24 `armeabi-v7a` emulator, the installed `base.apk` pulled through root ADB matched SHA-256 `6f39f1699968c4e522740541a83d938004a680afda46f7042e44e68048b4ea70`. The API 27 ARM64 emulator verified the installed APK as `d44e658fe9e79dc9ff9fd9de3b74877b7068e3c39e9f1c0eb0d0eaad0476ca85` and resumed `.MainActivity`. Evidence is in `rv-android-armv7-api24-uk684p53/installation.json` and `rv-android-r5-api27-3fxd174p`.

在专用 API 24 `armeabi-v7a` 模拟器上，用 root ADB 拉回的已安装 `base.apk` 的 SHA-256 为 `6f39f1699968c4e522740541a83d938004a680afda46f7042e44e68048b4ea70`，与测试包一致。API 27 ARM64 模拟器核对了已安装 APK 的 SHA-256 `d44e658fe9e79dc9ff9fd9de3b74877b7068e3c39e9f1c0eb0d0eaad0476ca85`，并确认 `.MainActivity` 恢复到前台。证据位于 `rv-android-armv7-api24-uk684p53/installation.json` 和 `rv-android-r5-api27-3fxd174p`。

The ARMv7 unsigned APK passed the same package, version, API and ZIP checks for `armeabi-v7a`. Its SHA-256 is `0146b78d90655ed6cf8d8227af94c2f77e88514b9753bd2623658553134416cd`. The ARMv7 core has 4 KiB ELF load-segment alignment and imports both `AMediaCodec_createEncoderByType` and `AMediaCodec_createDecoderByType`. All 480 entries in each unsigned ARM APK match the corresponding locally signed test copy. The API 27 emulator advertises only `arm64-v8a`. The ARMv7 build evidence is in `rv-android-armeabi-v7a-apk-5f46525710ef42fb99a05280e50727b6`.

`armeabi-v7a` 未签名 APK 通过了相同的包名、版本、API 和 ZIP 对齐核对。其 SHA-256 为 `0146b78d90655ed6cf8d8227af94c2f77e88514b9753bd2623658553134416cd`。ARMv7 核心的 ELF 加载段按 4 KiB 对齐，引用 `AMediaCodec_createEncoderByType` 和 `AMediaCodec_createDecoderByType`。两个 ARM 未签名 APK 各有 480 个条目，与相应的本地签名测试副本逐项一致。API 27 模拟器只报告 `arm64-v8a`。ARMv7 构建证据位于 `rv-android-armeabi-v7a-apk-5f46525710ef42fb99a05280e50727b6`。

The dedicated API 27 ARM64 emulator completed a staged install of the signed `flutter,hwcodec` APK. The installed file matched SHA-256 `d44e658fe9e79dc9ff9fd9de3b74877b7068e3c39e9f1c0eb0d0eaad0476ca85`. The ADB key event timed out before the activity launch in that run. The installation record is `rv-android-r5-api27-4p7v9pyg/installation.json`.

专用 API 27 ARM64 模拟器完成了 `flutter,hwcodec` 签名 APK 的分阶段安装。已安装文件的 SHA-256 与 `d44e658fe9e79dc9ff9fd9de3b74877b7068e3c39e9f1c0eb0d0eaad0476ca85` 一致。该轮在启动 Activity 前遇到 ADB 按键注入超时。安装记录位于 `rv-android-r5-api27-4p7v9pyg/installation.json`。

On a dedicated API 27 ARM64 emulator clone, the same signed APK again passed the installed SHA-256 check. `am start -W` returned `Status: timeout`, then `dumpsys activity activities` showed `com.blue.rustviewer/.MainActivity` resumed with a live application process. The launch and resumed state are recorded in `rv-android-r5-api27-3fxd174p`. MediaCodec playback and capture still require runtime verification.

在专用 API 27 ARM64 模拟器副本上，同一签名 APK 再次通过安装后 SHA-256 校验。`am start -W` 返回 `Status: timeout`，随后 `dumpsys activity activities` 确认 `com.blue.rustviewer/.MainActivity` 已恢复至前台，应用进程仍在运行。启动和前台状态记录位于 `rv-android-r5-api27-3fxd174p`。MediaCodec 播放和采集仍待运行验证。

## Historical source inventory · 历史来源清单

`1.0.0+68-slim` locked 41 packages from the 21 `rustdesk-org` Git repositories below. The manifest column identifies where each dependency or workspace patch was declared.

slim 构建还使用了本地修改过的 `libs/hbb_common` 子模块，检出基点为 `d9895ff9cb4c77137fb05ce3161bcf7210177aef`。它独立于下表的 21 个 Git 来源。`libs/base` 等本地源码也保留了上游署名。[base 清单](../libs/base/Cargo.toml) · [项目许可证](../LICENCE)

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

The slim Flutter lockfile recorded eight Git packages from `rustdesk-org` for chat, desktop windows, layouts, cursors, texture rendering and deep links. slim 的 Flutter 锁文件另有八个 `rustdesk-org` Git 包，覆盖聊天、桌面窗口、布局、光标、纹理渲染和深链接。

An intermediate lockfile contained 29 packages from 11 `rustdesk-org` Git repositories. The IPC transport moved to Tokio directly. Its Windows listener rotation and retry retain the attribution and MIT notice for Nikolay Volf's `parity-tokio-ipc`. [Bundled notices](../flutter/assets/licenses/native-dependency-notices.txt)

迁移过程中的一份锁文件包含 11 个 `rustdesk-org` Git 仓库的 29 个包。IPC 传输层改为直接使用 Tokio。Windows 监听器轮换和重试逻辑保留 Nikolay Volf 的 `parity-tokio-ipc` 署名和 MIT 声明。[发行许可声明](../flutter/assets/licenses/native-dependency-notices.txt)

The rendezvous and session schemas use the same workspace-pinned `protobuf` and `protobuf-codegen` 3.7.2. The `protobuf 4.36.2-release` manifest entry failed to resolve `with-bytes`, which the existing generator uses for binary payload fields. The socket code uses the existing `socket2 0.6.5` with its `all` feature for Unix port reuse and borrows the TCP listener socket to set its IPv6 mode. Reusing the workspace's `sha2 0.11.2` and `zstd 0.14.5` also removes the obsolete `zstd` and `zstd-safe` versions from the lock. The locked offline graph resolved for all eight desktop and mobile targets. [Workspace manifest](../Cargo.toml) · [Lockfile](../Cargo.lock) · [Rendezvous build](../libs/hbb_common/build.rs) · [Session build](../libs/base/build.rs)

会合和会话协议共用工作区固定的 `protobuf` 和 `protobuf-codegen` 3.7.2。`protobuf 4.36.2-release` 无法解析生成器用于二进制负载字段的 `with-bytes`。套接字代码沿用已有的 `socket2 0.6.5`，以 `all` 特性提供 Unix 端口复用，并通过借用 TCP 监听套接字设置 IPv6 模式。复用工作区中的 `sha2 0.11.2` 和 `zstd 0.14.5` 后，锁文件也移除了旧版 `zstd` 和 `zstd-safe`。八个桌面和移动目标均通过锁定离线依赖解析。[工作区清单](../Cargo.toml) · [锁文件](../Cargo.lock) · [会合协议生成](../libs/hbb_common/build.rs) · [会话协议生成](../libs/base/build.rs)

With the same per-target release features as the tray-image benchmark, all eight production graphs shed `socket2 0.3.19`, `zstd 0.13.1` and `zstd-safe 7.1.0`. Android ARMv7 gains `cpufeatures 0.3.1` through the newer SHA-256 wrapper. The macOS graphs include `screencapturekit` and keep both `cidre` packages. Evidence is in `rv-protocol-production-graphs-4rgmuyt4/comparison.json`.

按托盘图像精简版对照使用的各目标发行特性，八棵生产依赖图均移除 `socket2 0.3.19`、`zstd 0.13.1` 和 `zstd-safe 7.1.0`。Android ARMv7 通过新版 SHA-256 包装引入 `cpufeatures 0.3.1`。macOS 依赖图包含 `screencapturekit`，保留两个 `cidre` 包。证据见 `rv-protocol-production-graphs-4rgmuyt4/comparison.json`。

With lockfile SHA-256 `ef6d52f0f3e09df41fa0454a62a5c273e4ce3acfaa737e42aedfe39bb22a3509`, Windows x64 passed 19 `base`, 135 `hbb_common` and 337 `rustviewer` library tests with `flutter,hwcodec,vram`. Six tests were ignored. The tests covered a single TCP port accepting both IPv4 and IPv6, reusable IPv4 UDP and legacy TOML, credentials and transfer resumption. The generated `message.rs` and `rendezvous.rs` files matched earlier Windows build outputs byte for byte. Flutter passed 106 tests and skipped four. Evidence is in `rv-hbb-common-manifest-repair-windows-tests-retry.log` and `rv-protocol-flutter-tests.log`.

使用 SHA-256 为 `ef6d52f0f3e09df41fa0454a62a5c273e4ce3acfaa737e42aedfe39bb22a3509` 的锁文件，Windows x64 以 `flutter,hwcodec,vram` 通过 19 项 `base`、135 项 `hbb_common` 和 337 项 `rustviewer` 库测试，另有 6 项跳过。测试覆盖同一 TCP 端口接受 IPv4 和 IPv6、启用端口复用的 IPv4 UDP、旧 TOML、凭据及文件续传。生成的 `message.rs` 和 `rendezvous.rs` 与此前 Windows 构建输出逐字节一致。Flutter 通过 106 项、跳过 4 项。证据见 `rv-hbb-common-manifest-repair-windows-tests-retry.log` 和 `rv-protocol-flutter-tests.log`。

The same lock passed offline compilation for Linux x64 with `linux-pkg-config,flutter` in 5m 49s and Android ARM64 with `flutter,hwcodec` in 7m 16s. The isolated Zstandard probe linked the two wrapper versions to the native `zstd-sys 2.2.0+zstd.1.6.0` version used by both locks. Level 3 compression produced byte-identical frames for empty, short, 72 KiB structured and 2 MiB pseudorandom inputs. Both wrappers decoded all frames. Evidence is in `rv-ubuntu-cross-noble/protocol-workspace-flutter-check.log`, `rv-protocol-android-arm64-check.log` and `rv-zstd-protocol-interop-7f178862adad483382377cc92f89ad08/result.log`.

同一锁文件通过 Linux x64 的 `linux-pkg-config,flutter` 和 Android ARM64 的 `flutter,hwcodec` 离线编译检查，分别用时 5 分 49 秒和 7 分 16 秒。独立 Zstandard 探针将两个 Rust 包装版本链接到两份锁都使用的原生 `zstd-sys 2.2.0+zstd.1.6.0`。空数据、短文本、72 KiB 结构化数据和 2 MiB 伪随机数据的 3 级压缩结果逐字节一致，两个版本均可解码全部样本。证据见 `rv-ubuntu-cross-noble/protocol-workspace-flutter-check.log`、`rv-protocol-android-arm64-check.log` 和 `rv-zstd-protocol-interop-7f178862adad483382377cc92f89ad08/result.log`。

The default-feature macOS ARM64 offline cross-check passed in 6m 05s. Objective-C++ platform code passed its syntax check with two warnings for deprecated macOS APIs. Native validation and the optional ScreenCaptureKit build require a macOS host with Xcode. Evidence is in `rv-protocol-mac-arm64-check.log`.

macOS ARM64 默认特性的锁定离线交叉编译检查用时 6 分 05 秒。平台 Objective-C++ 代码通过语法检查，报告两条 macOS API 弃用警告。原生验收及可选的 ScreenCaptureKit 构建需要带 Xcode 的 macOS 主机。证据见 `rv-protocol-mac-arm64-check.log`。

The Windows x64 `1.0.0+68-material-expressive-protocol` archive includes the rebuilt core and Flutter runner. The MSI and portable EXE each match the 38 CMake installation files by SHA-256. The MSI preserves legacy plaintext and encrypted IDs, nested TOML and credentials. It rejects an incorrect password and accepts the original credentials. The core SHA-256 is `7fd0819dc53ec9d6ceda91bbfa95eb28c0e831b301abb37eb32e0ba2b777c561`, the MSI SHA-256 is `b64ce2561f635a6676a21ce26237e80987384062a1699f758e084cd86b1b65f7`, and the portable EXE SHA-256 is `a871733364e993da2fde548a4dfd17d21afb3166e20775321d139a376a728319`. Evidence is in `rv-protocol-windows-package-6b0184b5a45a44f88967c4e036fb484f/inputs.json` and `rv-expressive-legacy-config-a58khsmr/verification.json`.

Windows x64 的 `1.0.0+68-material-expressive-protocol` 归档包含重建的核心和 Flutter runner。MSI 和便携 EXE 分别与 CMake 安装清单中的 38 个文件通过 SHA-256 核对。MSI 保留旧版明文及加密配置的 ID、嵌套 TOML 和凭据，拒绝错误密码并接受原凭据。核心 SHA-256 为 `7fd0819dc53ec9d6ceda91bbfa95eb28c0e831b301abb37eb32e0ba2b777c561`，MSI 为 `b64ce2561f635a6676a21ce26237e80987384062a1699f758e084cd86b1b65f7`，便携 EXE 为 `a871733364e993da2fde548a4dfd17d21afb3166e20775321d139a376a728319`。证据见 `rv-protocol-windows-package-6b0184b5a45a44f88967c4e036fb484f/inputs.json` 及 `rv-expressive-legacy-config-a58khsmr/verification.json`。

The rebuilt MSI client passed direct connection, forced relay, automatic fallback and wrong-password rejection. The relay pairing deltas were `0`, `1`, `1` and `0`, respectively. An authenticated loopback terminal through the Flutter bridge returned the exact UTF-8 input, acknowledged a resize to 103×35 and reported shell exit code 23. Evidence is in `rv-100-routes-b198357b01314e24bc32bf4eeac9c541` and `rv-windows-terminal-session-w8f2pn47/verification.json`.

重建的 MSI 客户端通过直连、强制中继、自动回退和错密拒绝，对应的中继配对增量为 `0`、`1`、`1` 和 `0`。经 Flutter 桥接认证的本地回环终端准确返回 UTF-8 输入，确认调整到 103×35，并报告 shell 退出码 23。证据见 `rv-100-routes-b198357b01314e24bc32bf4eeac9c541` 和 `rv-windows-terminal-session-w8f2pn47/verification.json`。

The same MSI ran four-color VP8 sessions for the toolbar checks. In the narrow window, selecting edge scrolling added one slider to the Windows MSAA tree. Adjusting it moved the value from `100px` to `113px`. Switching back to automatic scrolling removed the slider. The keyboard run used the arrow keys and Enter to switch from `Balanced` to `Good image quality`. Escape closed the menu, both runs recorded zero AXTree errors, and the peer received `Peer close`. Evidence is in `rv-expressive-toolbar-uii6rvzv` and `rv-expressive-toolbar-gc_7xxxr`.

同一 MSI 通过四色 VP8 会话复测工具栏。窄窗中选择边缘滚动后，Windows MSAA 树出现一个滑块，调整后数值从 `100px` 变为 `113px`。切回自动滚动后滑块移出语义树。键盘测试用方向键及 Enter 将画质从 `Balanced` 切换至 `Good image quality`。Escape 关闭菜单，两轮 AXTree 错误均为零，对端收到 `Peer close`。证据见 `rv-expressive-toolbar-uii6rvzv` 和 `rv-expressive-toolbar-gc_7xxxr`。

The MSI client also completed four collapse and expand cycles. The collapsed toolbar removed Display settings, Keyboard settings and Chat from the MSAA tree, and expanding it restored all three controls. In the same session, the collapsed toolbar docked in order at the left, bottom, right and top. Leaving fullscreen restored the exact window bounds, and the peer received `Peer close`. Evidence is in `rv-expressive-toolbar-wgdu9n1f`.

该 MSI 客户端还完成四轮收起及展开。工具栏收起后，显示设置、键盘设置和聊天移出 MSAA 树，展开后均恢复。同一会话中，收起的工具栏依次停靠左、下、右、上四边。退出全屏后窗口回到原位置和尺寸，对端收到 `Peer close`。证据见 `rv-expressive-toolbar-wgdu9n1f`。

With Windows client-area animations enabled, a second run clicked the moving handle 133.67 ms after opening it. The sampled handle position reversed before reaching its fully expanded position and returned to its original collapsed position. MSAA exposed Show toolbar again, and the authenticated peer received `Peer close`. Evidence is in `rv-expressive-toolbar-x6zgtfah/reversal.json` and its accompanying screenshots.

Windows 客户端区域动效开启时，第二轮在开始展开后 133.67 ms 点击了移动中的工具栏手柄。采样显示手柄在完全展开前反向，随后回到原先的收起位置。MSAA 再次列出显示工具栏按钮，已认证的对端收到 `Peer close`。证据见 `rv-expressive-toolbar-x6zgtfah/reversal.json` 及配套截图。

With Windows client-area animations disabled, the same extracted MSI showed the collapsed and expanded toolbar states, opened the Display Settings menu and dismissed it with Escape. The authenticated peer received `Peer close`. The probe restored the original Windows animation preference. Evidence is in `rv-expressive-toolbar-dheh4b0y`, including screenshots and the peer log.

关闭 Windows 客户端区域动效后，同一 MSI 的解包客户端通过工具栏收起、展开、打开显示设置菜单及用 Escape 关闭菜单的检查。已认证的对端收到 `Peer close`。探针恢复了 Windows 原有动效设置。截图和对端日志见 `rv-expressive-toolbar-dheh4b0y`。

The rebuilt MSI core and slim core repeated the same inputs in `old1`, `new1`, `new2`, `old2` order with concurrent emulator and cross-build workloads. On the shared Flutter Profile snapshot, the 1,000-device grid's build P95 was 42.10–42.49 ms for the rebuilt core and 44.76–50.01 ms for slim. Raster P95 was 12.60–15.64 ms and 5.81–10.99 ms, respectively. Across both scroll runs, end-of-scroll RSS was 230–255 MB and 231–249 MB. The 64 loopback HTTP requests took 416–456 ms and 299–3,343 ms, with sampled peak RSS of 248 MB and 256–284 MB. The two slim HTTP runs varied substantially under the shared host load. The `material_expressive_protocol_build` section contains the per-run data. [Windows measurements](windows-measurements.json)

重建的 MSI 核心和 slim 核心在模拟器及交叉构建并行运行时，按 `old1`、`new1`、`new2`、`old2` 顺序复测了相同输入。共享 Flutter Profile 快照下，千台设备列表的构建 P95 分别为 42.10–42.49 ms 和 44.76–50.01 ms，光栅化 P95 分别为 12.60–15.64 ms 和 5.81–10.99 ms。两轮滚动结束时的 RSS 分别为 230–255 MB 和 231–249 MB。64 次本地回环 HTTP 请求分别耗时 416–456 ms 和 299–3,343 ms，采样峰值 RSS 分别约为 248 MB 和 256–284 MB。宿主并行负载下，slim 的两轮 HTTP 耗时差异较大。逐轮数据见 `material_expressive_protocol_build`。[Windows 测量记录](windows-measurements.json)

The same authenticated loopback transfer ran twice per direction and per core. All eight runs matched the 128 relative paths, sizes, SHA-256 digests and modification times at second precision. Downloads of 128 MiB took 6.99–7.48 s for the rebuilt core and 7.68–7.81 s for slim. Uploads took 10.26–10.66 s and 11.09–11.18 s. Sampled peak RSS across the eight runs ranged from 253 to 268 MB. [Per-run measurements](windows-measurements.json)

同一认证回环文件传输对每个核心和每个方向各运行两轮。八轮均核对了 128 个相对路径、文件大小、SHA-256 和秒级修改时间。128 MiB 下载在重建核心与 slim 上分别耗时 6.99–7.48 秒和 7.68–7.81 秒，上传分别耗时 10.26–10.66 秒和 11.09–11.18 秒。八轮采样峰值 RSS 为 253–268 MB。[逐轮测量](windows-measurements.json)

The root manifest at this stage of the migration named seven `rustdesk-org` repositories. The source audit recorded the behavior each replacement needed to preserve.

迁移到这一阶段时，根清单引用了七个 `rustdesk-org` 仓库。来源核对记录了每项替换需保留的行为。

| Source / 来源 | Required behavior / 需保留的行为 |
| --- | --- |
| `rdev` | Extended scan codes, cross-platform key mapping, and start and stop of keyboard grabs. 扩展扫描码、跨平台键位映射，以及键盘抓取的启动和停止。 |
| `kcp-sys` | Per-connection window configuration, peer liveness, and FIN/RST handling. 逐连接窗口配置、对端活跃状态和 FIN/RST 处理。 |
| `cpal` | ScreenCaptureKit capture on macOS and WASAPI stream cleanup on Windows. macOS ScreenCaptureKit 采集和 Windows WASAPI 流清理。 |
| `arboard` | Multi-format clipboard reads and writes on Windows, X11, and Wayland. Windows、X11 和 Wayland 多格式剪贴板读写。 |
| `impersonate-system` | The existing Windows service startup path under SYSTEM. Windows 服务以 SYSTEM 身份启动的现有路径。 |
| `tungstenite-rs` | Independent frame and message limits that change after authentication, with buffers growing as bytes arrive. 认证后可分别调整帧和消息上限，缓冲区随实际收到的字节增长。 |
| `webrtc` | The locked ICE, SCTP, and Windows adapter behavior and congestion-control switch. 锁定的 ICE、SCTP、Windows 网卡适配行为及拥塞控制开关。 |

Desktop terminal sessions use `xpty 0.3.6` on Windows and `portable-pty 0.9.0` on Linux and macOS. Windows keeps the same ConPTY creation flags and checks the required exports before opening a terminal. The existing Windows service launches the helper with the logged-in user's token. The helper creates the ConPTY and shell in that user's process. The Unix selection avoids adding a libc `close_range` symbol to the Linux core. Wez Furlong's attribution and MIT notice ship in the Flutter assets. [Terminal service](../src/server/terminal_service.rs) · [Windows helper](../src/server/terminal_helper.rs) · [Bundled notices](../flutter/assets/licenses/native-dependency-notices.txt)

桌面终端会话在 Windows 使用 `xpty 0.3.6`，在 Linux 和 macOS 使用 `portable-pty 0.9.0`。Windows 保留原有 ConPTY 创建标志，并在打开终端前检查所需的系统导出。现有 Windows 服务使用登录用户的令牌启动辅助进程，辅助进程在该用户进程内创建 ConPTY 与 shell。Unix 版本的选择避免在 Linux 核心中引入 libc `close_range` 符号。Flutter 发行资源保留 Wez Furlong 的署名和 MIT 声明。[终端服务](../src/server/terminal_service.rs) · [Windows 辅助进程](../src/server/terminal_helper.rs) · [发行许可声明](../flutter/assets/licenses/native-dependency-notices.txt)

The isolated Windows probes exercised both the old fork and xpty. Each shell observed a resize to 103×35, echoed the UTF-8 input and returned exit code 23. The portable-pty probe also passed these checks with a controlling terminal on Ubuntu. The same probe passed a macOS ARM64 compile check. The lockfile SHA-256 is `daeba6a6a3128cf73536badfe9dc066163df5b70c418cf62e99a5ea6461a4d92`. All eight production dependency graphs resolved offline. Each desktop graph has four fewer packages and the mobile package counts are unchanged. Evidence is in `rv-pty-registry-probe`, `rv-linux-pty-dgyre_u1/serial.log` and `rv-pty-registry-graphs`.

独立 Windows 探针分别验证了旧派生版和 xpty。两个 shell 均确认尺寸调整至 103×35、往返传输 UTF-8 输入并返回退出码 23。portable-pty 探针在 Ubuntu 验证了控制终端及同样的输入、尺寸和退出行为，macOS ARM64 编译检查也通过。锁文件 SHA-256 为 `daeba6a6a3128cf73536badfe9dc066163df5b70c418cf62e99a5ea6461a4d92`。八个目标的生产依赖图均通过离线解析，四个桌面目标各少四个包，移动端包数保持一致。证据位于 `rv-pty-registry-probe`、`rv-linux-pty-dgyre_u1/serial.log` 和 `rv-pty-registry-graphs`。

Enigo now declares the `winapi` `impl-default` feature used by its mouse input union. The old PTY fork previously supplied it through Cargo feature unification. With the explicit feature, the locked Windows x64 Release-feature library suite passed 337 tests with four ignored. The Linux x64 offline check with `linux-pkg-config,flutter` passed on the same lock. The pre-switch MSI served an authenticated loopback terminal and returned its shell's UTF-8 output, 103×35 dimensions and exit code 23 over the session protocol. A separate pre-switch helper test verified those shell results over the named pipes. Test cleanup terminated the helper after its shell exited. Evidence is in `rv-pty-registry-windows-library-retry.log`, `rv-ubuntu-cross-noble/workspace-flutter-check.log`, and `rv-windows-terminal-session-apbdykhv/verification.json`. [Enigo manifest](../libs/enigo/Cargo.toml)

Enigo 现显式声明鼠标输入联合体所需的 `winapi` `impl-default` 特性。原 PTY 派生库此前通过 Cargo 特性合并提供了该特性。补齐声明后，Windows x64 使用发行特性的锁定库测试通过 337 项、跳过 4 项。同一锁的 Linux x64 `linux-pkg-config,flutter` 离线检查通过。换源前的 MSI 在本地回环完成终端会话认证，经会话协议返回 UTF-8 输出、103×35 尺寸和 shell 退出码 23。独立的换源前辅助进程探针经命名管道验证了同样的 shell 行为，shell 退出后由测试清理关闭辅助进程。证据位于 `rv-pty-registry-windows-library-retry.log`、`rv-ubuntu-cross-noble/workspace-flutter-check.log` 和 `rv-windows-terminal-session-apbdykhv/verification.json`。[Enigo 清单](../libs/enigo/Cargo.toml)

The locked Linux x64 Release build with `linux-pkg-config,flutter` completed in 15m 29s. The core SHA-256 is `211c7d955b5514a291cfc81ad924acf4136d318d4cfc9a773a9188af87f8338b`. The ELF dynamic symbol table was checked for `close_range` and contains no such symbol. Build evidence is in `rv-ubuntu-cross-noble/wallpaper-workspace-release.log`.

Linux x64 使用 `linux-pkg-config,flutter` 的锁定 Release 构建用时 15 分 29 秒。核心 SHA-256 为 `211c7d955b5514a291cfc81ad924acf4136d318d4cfc9a773a9188af87f8338b`。ELF 动态符号表检查确认无 `close_range`。构建证据位于 `rv-ubuntu-cross-noble/wallpaper-workspace-release.log`。

The Ubuntu X11 probe launched the Release runner as a server and used the generated Flutter bridge in a headless Dart client on loopback. The authenticated session opened a controlling terminal, resized it to 103×35, returned the exact UTF-8 text and reported exit code 23. The SHA-256 measured inside the guest matched the Release core above. Evidence is in `rv-linux-flutter-release/guest-k4bvxik7/serial.log`.

Ubuntu X11 探针以 Release runner 启动服务端，由无窗口 Dart 客户端通过生成的 Flutter 桥接发起本地回环连接。会话认证后打开控制终端，调整到 103×35，逐字匹配 UTF-8 输出并报告退出码 23。来宾内测得的 SHA-256 与上述 Release 核心一致。证据位于 `rv-linux-flutter-release/guest-k4bvxik7/serial.log`。

The Ubuntu X11 Flutter Release runner also opened its terminal window through `--terminal`. The test waited for the visible window to receive focus, typed a command and verified the shell reported a controlling TTY with 101 columns and 44 rows. The same guest repeated the separate bridge test for the 103×35 resize, UTF-8 round trip and shell exit code 23. Evidence is in `rv-linux-flutter-release/guest-v5vrgqyv/serial.log`.

Ubuntu X11 的 Flutter Release runner 也通过 `--terminal` 打开了终端窗口。测试在可见窗口取得焦点后输入命令，shell 返回控制终端的尺寸为 101 列、44 行。同一来宾内的独立桥接测试再次验证了 103×35 调整、UTF-8 往返和 shell 退出码 23。证据位于 `rv-linux-flutter-release/guest-v5vrgqyv/serial.log`。

The Windows PTY registry Release archive contains an MSI and portable EXE matched against all 38 CMake installation files. The MSI SHA-256 is `6c4351cde8511ca21e90ec7b12b52555004679ef78af00e6e5add1772a77003c`, the portable EXE SHA-256 is `0d3453428fc534712c0cfca430b8fd8f3bfcb12645d11bf97b57b33e7ebfc837`, and the Release core SHA-256 is `97cfcd4380f10fcaccf21c1b8a7f7f97410bd81967b0d580ff180aa98f9726d0`. The archive is under `flutter/build/windows/x64/1.0.0+68-material-expressive-pty-registry`. Evidence is in `rv-pty-registry-windows-package-51e246178e02478c822257f79718989b/inputs.json`.

Windows PTY 注册表版 Release 归档包含 MSI 和便携 EXE，均核对了 CMake 安装清单中的 38 个文件。MSI 的 SHA-256 为 `6c4351cde8511ca21e90ec7b12b52555004679ef78af00e6e5add1772a77003c`，便携 EXE 为 `0d3453428fc534712c0cfca430b8fd8f3bfcb12645d11bf97b57b33e7ebfc837`，Release 核心为 `97cfcd4380f10fcaccf21c1b8a7f7f97410bd81967b0d580ff180aa98f9726d0`。归档位于 `flutter/build/windows/x64/1.0.0+68-material-expressive-pty-registry`。证据位于 `rv-pty-registry-windows-package-51e246178e02478c822257f79718989b/inputs.json`。

The MSI client preserved the legacy plaintext and encrypted configurations, including IDs, nested TOML and credentials. It passed direct connection, forced relay, automatic fallback and wrong-password rejection with relay pairing deltas of `0`, `1`, `1` and `0`. The MSI core also served an authenticated loopback terminal over the Flutter bridge with exact UTF-8 output, a 103×35 resize and shell exit code 23. The standalone named-pipe helper test returned the same shell results and terminated the remaining helper during cleanup, as in the pre-switch baseline. Evidence is in `rv-expressive-legacy-config-pvrpq5qm/verification.json`, `rv-100-routes-0f2f4794ed3043f0a43e815d143ad26d` and `rv-windows-terminal-session-kp_dj377/verification.json`.

MSI 客户端保留了旧版明文与加密配置中的 ID、嵌套 TOML 和凭据，通过直连、强制中继、自动回退及错密拒绝，四轮中继配对增量分别为 `0`、`1`、`1` 和 `0`。MSI 核心还通过 Flutter 桥接验证了认证回环终端、UTF-8 精确往返、103×35 调整和 shell 退出码 23。独立命名管道探针得到相同的 shell 结果，测试清理阶段结束辅助进程，与换源前基线一致。证据位于 `rv-expressive-legacy-config-pvrpq5qm/verification.json`、`rv-100-routes-0f2f4794ed3043f0a43e815d143ad26d` 和 `rv-windows-terminal-session-kp_dj377/verification.json`。

The registry `openloaf-rdev 0.5.1` exposes the existing grab entry points. Its key tables lack the pinned fork's `Convert` and `NonConvert` variants and their Japanese Windows, X11, USB HID and macOS mappings. Its macOS event synthesis also lacks the fix that clears an inherited NumericPad flag from text keys while preserving other flags. Those differences affect the existing Map input mode. [OpenLoaf source](https://docs.rs/crate/openloaf-rdev/0.5.1/source/src/) · [Pinned input source](https://github.com/rustdesk-org/rdev/tree/a361d86a8b/src)

注册表的 `openloaf-rdev 0.5.1` 提供现有键盘抓取入口。它的键表缺少锁定分支中的 `Convert`、`NonConvert` 及对应的 Windows、X11、USB HID 与 macOS 日文键位映射。它的 macOS 事件合成也缺少从文本键清除继承的 NumericPad 标记并保留其他标记的修复。这些差异影响现有的 Map 输入模式。[OpenLoaf 源码](https://docs.rs/crate/openloaf-rdev/0.5.1/source/src/) · [锁定的输入源码](https://github.com/rustdesk-org/rdev/tree/a361d86a8b/src)

`clipboard-rs 0.3.5` accepts a list of formats, including custom data. Its Windows batch image write clears earlier entries, and its Wayland writer targets the regular selection. RustViewer publishes the loop-prevention marker with the data and uses both the regular and PRIMARY selections for Linux text. `zgx-arboard 3.6.3` publishes caller-defined formats on X11, while its Wayland batch writes only text and HTML. [RustViewer clipboard](../src/clipboard.rs) · [clipboard-rs Windows](https://docs.rs/crate/clipboard-rs/0.3.5/source/src/platform/win.rs) · [clipboard-rs Wayland](https://docs.rs/crate/clipboard-rs/0.3.5/source/src/platform/wayland.rs) · [zgx-arboard Linux](https://docs.rs/crate/zgx-arboard/3.6.3/source/src/platform/linux/mod.rs)

`clipboard-rs 0.3.5` 支持批量读写多种格式及自定义数据。其 Windows 批量写入图像时会清除先前写入的条目，Wayland 写入使用常规选区。RustViewer 随数据发布防回传标记，并把 Linux 文本写入常规选区和 PRIMARY。`zgx-arboard 3.6.3` 在 X11 上可发布调用者指定的格式，其 Wayland 批量写入只保留文本及 HTML。[RustViewer 剪贴板](../src/clipboard.rs) · [clipboard-rs Windows](https://docs.rs/crate/clipboard-rs/0.3.5/source/src/platform/win.rs) · [clipboard-rs Wayland](https://docs.rs/crate/clipboard-rs/0.3.5/source/src/platform/wayland.rs) · [zgx-arboard Linux](https://docs.rs/crate/zgx-arboard/3.6.3/source/src/platform/linux/mod.rs)

The WebSocket transport changes both its frame and message limits after connection setup. The registry release `tokio-tungstenite 0.30.0` provides `get_config`, with no matching `WebSocketStream::set_config`. The KCP transport uses the fork's per-connection configuration factory and peer liveness API. Those behaviors, along with KCP close handling, still need equivalent implementations for a dependency switch. [WebSocket transport](../libs/hbb_common/src/websocket.rs) · [KCP transport](../src/kcp_stream.rs)

`kcp-io 0.0.7` exposes asynchronous streams, while its session close sets a local flag and its public stream API lacks the peer liveness timer. The CPAL ScreenCaptureKit loopback change remains open upstream. CPAL's Core Audio tap requires macOS 14.2 and its own system audio permission, so the existing macOS 13 capture path still needs coverage. [KCP session](https://docs.rs/kcp-io/0.0.7/src/kcp_io/tokio_rt/session.rs.html#239-242) · [KCP stream](https://docs.rs/kcp-io/0.0.7/kcp_io/tokio_rt/struct.KcpStream.html) · [CPAL ScreenCaptureKit](https://github.com/RustAudio/cpal/pull/894)

`kcp-io 0.0.7` 提供异步流，其会话关闭会设置本地标志，公开流接口缺少对端活跃计时。CPAL 的 ScreenCaptureKit 回环改动仍待上游合并。CPAL 的 Core Audio tap 要求 macOS 14.2 及单独的系统音频权限，现有 macOS 13 采集路径仍须覆盖。[KCP 会话](https://docs.rs/kcp-io/0.0.7/src/kcp_io/tokio_rt/session.rs.html#239-242) · [KCP 流](https://docs.rs/kcp-io/0.0.7/kcp_io/tokio_rt/struct.KcpStream.html) · [CPAL ScreenCaptureKit](https://github.com/RustAudio/cpal/pull/894)

`kcp-tokio 0.7.1` performs a `tokio_kcp` handshake by passing the initial segment into its KCP engine and assigning a conversation ID. The locked endpoint wraps KCP segments in a separate datagram header containing source and destination session IDs and SYN, FIN, RST and heartbeat flags. `rust_tokio_kcp 0.2.5` supports raw KCP segments and optional kcp-go encryption and FEC headers. Both candidates would require an adapter for the existing session header and state transitions. [Locked packet header](https://github.com/rustdesk-org/kcp-sys/blob/938eda3e5e/src/packet_def.rs) · [kcp-tokio handshake](https://docs.rs/kcp-tokio/0.7.1/src/kcp_tokio/stream.rs.html#169-195) · [rust_tokio_kcp UDP output](https://docs.rs/rust_tokio_kcp/0.2.5/src/rust_tokio_kcp/skcp.rs.html#74-96)

`kcp-tokio 0.7.1` 将初始分段交给 KCP 引擎并分配会话 ID，完成 `tokio_kcp` 握手。锁定的端点在 KCP 分段外封装独立数据报头，携带源和目标会话 ID 及 SYN、FIN、RST 和心跳标志。`rust_tokio_kcp 0.2.5` 支持原始 KCP 分段及可选的 kcp-go 加密和 FEC 头。两个候选均需适配现有会话头和状态转换。[锁定的数据报头](https://github.com/rustdesk-org/kcp-sys/blob/938eda3e5e/src/packet_def.rs) · [kcp-tokio 握手](https://docs.rs/kcp-tokio/0.7.1/src/kcp_tokio/stream.rs.html#169-195) · [rust_tokio_kcp UDP 输出](https://docs.rs/rust_tokio_kcp/0.2.5/src/rust_tokio_kcp/skcp.rs.html#74-96)

`capture-system-or-process-audio-macos 1.3.1` declares a macOS 13 floor for ScreenCaptureKit audio and documents Apple Silicon as its target. `qruhear 0.1.1` exposes an audio callback but does not deliver stream interruption to the caller. RustViewer uses that notification to restart capture and send the replacement format. [ScreenCaptureKit version floor](https://docs.rs/crate/capture-system-or-process-audio-macos/1.3.1/source/src/capabilities.rs) · [Target support](https://docs.rs/crate/capture-system-or-process-audio-macos/1.3.1/source/README.md) · [qruhear capture](https://docs.rs/crate/qruhear/0.1.1/source/src/screencapturekit.rs) · [Capture recovery](../src/server/audio_service.rs)

`capture-system-or-process-audio-macos 1.3.1` 的 ScreenCaptureKit 音频要求 macOS 13，文档列出的目标为 Apple Silicon。`qruhear 0.1.1` 提供音频回调，流中断不传给调用者。RustViewer 依靠该通知重启采集并发送替换后的音频格式。[ScreenCaptureKit 版本下限](https://docs.rs/crate/capture-system-or-process-audio-macos/1.3.1/source/src/capabilities.rs) · [目标支持](https://docs.rs/crate/capture-system-or-process-audio-macos/1.3.1/source/README.md) · [qruhear 采集](https://docs.rs/crate/qruhear/0.1.1/source/src/screencapturekit.rs) · [采集恢复](../src/server/audio_service.rs)

WebSocket 传输层在连接建立后调整帧和消息大小上限。注册表版本 `tokio-tungstenite 0.30.0` 提供 `get_config`，缺少对应的 `WebSocketStream::set_config`。KCP 传输层依赖派生版本提供的逐连接配置工厂和对端活跃状态接口。替换依赖前还须保留这些行为及 KCP 的关连接语义。[WebSocket 传输](../libs/hbb_common/src/websocket.rs) · [KCP 传输](../src/kcp_stream.rs)

The `tokio-websockets 0.13.3` stream exposes a mutable payload limit shared by frames and reassembled messages, and its decoder reserves the remaining payload length when a frame is incomplete. Courierust 1.1.3 accepts separate frame and message limits when connecting, with no public client API to change them during the session. [tokio-websockets limits](https://docs.rs/tokio-websockets/0.13.3/tokio_websockets/struct.Limits.html) · [Courierust client options](https://docs.rs/courierust/1.1.3/courierust/courierust_client/ws/struct.WsClientOptions.html)

`tokio-websockets 0.13.3` 的流提供一个可修改的负载上限，帧与重组后的消息共用该上限。收到不完整的帧时，解码器会按剩余负载长度预留内存。Courierust 1.1.3 建连时可分别设置帧和消息上限，目前的公开客户端接口缺少会话中调整上限的入口。[tokio-websockets 限制](https://docs.rs/tokio-websockets/0.13.3/tokio_websockets/struct.Limits.html) · [Courierust 客户端选项](https://docs.rs/courierust/1.1.3/courierust/courierust_client/ws/struct.WsClientOptions.html)

`soketto 0.8.1` exposes separate frame and message limits on its connection builder. The finished receiver keeps those limits for the life of the connection and extends its message buffer by the declared remainder before reading the payload. [Soketto receiver source](https://docs.rs/crate/soketto/0.8.1/source/src/connection.rs)

`soketto 0.8.1` 在连接构建器上分别设置帧和消息上限。构建后的接收器在会话期间使用固定上限，并在读取负载前按声明的剩余长度扩容消息缓冲区。[Soketto 接收器源码](https://docs.rs/crate/soketto/0.8.1/source/src/connection.rs)

Courierust's low-level `Session` exposes an immutable configuration and reserves message space from the declared payload length when processing the frame header. `fastwebsockets 0.10.0` exposes a mutable limit that it applies per frame, then reserves space from the declared length. `websocket-codec 0.5.2` also reserves from that length while waiting for an incomplete frame. The existing transport grows the receive buffer as data arrives and independently limits reassembly. [Courierust session](https://docs.rs/courierust/1.1.3/src/courierust/courierust_ws/session.rs.html#538-558) · [fastwebsockets receive buffer](https://docs.rs/fastwebsockets/0.10.0/src/fastwebsockets/lib.rs.html#735-742) · [websocket-codec decoder](https://docs.rs/websocket-codec/0.5.2/src/websocket_codec/message.rs.html#165-200)

Courierust 的底层 `Session` 提供只读配置，在处理帧头时按声明的负载长度为消息预留空间。`fastwebsockets 0.10.0` 提供可调整的逐帧上限，随后也按声明长度预留空间。`websocket-codec 0.5.2` 等待不完整帧时同样按该长度预留。现有传输缓冲区随实际收到的数据增长，并对消息重组单独限额。[Courierust 会话](https://docs.rs/courierust/1.1.3/src/courierust/courierust_ws/session.rs.html#538-558) · [fastwebsockets 接收缓冲区](https://docs.rs/fastwebsockets/0.10.0/src/fastwebsockets/lib.rs.html#735-742) · [websocket-codec 解码器](https://docs.rs/websocket-codec/0.5.2/src/websocket_codec/message.rs.html#165-200)

Courierust handles direct HTTP API requests and parses HTTP CONNECT responses. The remaining ureq calls use the platform certificate verifier, including its Android initialization, and cover configured proxies, streaming update downloads and recording uploads. The recorder already sends separate requests of up to 1 MiB each, so Courierust's HTTP/1 restriction on streaming request bodies does not apply to that call. Courierust 1.1.3 loads system trust anchors and supports `http://`, `socks5://` and `socks5h://` proxies. Full replacement still requires equivalent platform certificate verification and support for TLS to an `https://` CONNECT proxy. Update downloads also need to preserve bounded memory use, redirects, cancellation and timeouts. [API HTTP client](../src/hbbs_http/http_client.rs) · [Recording upload](../src/hbbs_http/record_upload.rs) · [Update downloader](../src/hbbs_http/downloader.rs) · [Courierust client](https://docs.rs/crate/courierust/1.1.3/source/src/courierust_client/mod.rs)

Courierust 处理直连 HTTP API 请求和 HTTP CONNECT 响应解析。其余 ureq 调用使用平台证书验证器，包含 Android 初始化，并覆盖已配置的代理、流式更新下载及录制上传。录制上传已按最多 1 MiB 拆成独立请求，可以使用定长 HTTP/1 请求体。Courierust 1.1.3 可加载系统信任锚，支持 `http://`、`socks5://` 和 `socks5h://` 代理。完全替换仍须保留平台证书验证，以及到 `https://` CONNECT 代理本身的 TLS 连接。更新下载也须保留内存上限、重定向、取消及超时行为。[API HTTP 客户端](../src/hbbs_http/http_client.rs) · [录制上传](../src/hbbs_http/record_upload.rs) · [更新下载](../src/hbbs_http/downloader.rs) · [Courierust 客户端](https://docs.rs/crate/courierust/1.1.3/source/src/courierust_client/mod.rs)

Windows privacy mode uses `RuntimeBroker_rustdesk.exe` as the generated helper name in the portable packer, runtime and MSI cleanup. Its `WindowInjection.dll` integration locates the privacy windows by class and title, and the magnification capture path excludes that title. The clipboard reads `dyn.com.rustdesk.owner` to suppress recirculation of clipboard data. Remote display negotiation accepts `rustdesk_idd` and `amyuni_idd`, and Windows queries the legacy IDD using its installed device string. `RustDesk v4 Printer Driver` and the corresponding INF path identify the installed driver used by the RustViewer print queue. [Privacy helper](../src/privacy_mode/win_topmost_window.rs) · [Clipboard](../src/clipboard.rs) · [Virtual display negotiation](../src/virtual_display_manager.rs) · [Printer driver](../libs/remote_printer/src/lib.rs)

Windows 隐私模式在便携打包器、运行时及 MSI 清理中使用 `RuntimeBroker_rustdesk.exe` 作为生成的辅助程序名。`WindowInjection.dll` 集成按窗口类和标题查找隐私遮罩，放大镜采集按同一标题排除遮罩。剪贴板读取 `dyn.com.rustdesk.owner` 以抑制数据回传循环。远程显示协商接受 `rustdesk_idd` 和 `amyuni_idd`，Windows 使用已安装的设备字符串查找旧 IDD。`RustDesk v4 Printer Driver` 和对应的 INF 路径标识 RustViewer 打印队列使用的驱动。[隐私辅助程序](../src/privacy_mode/win_topmost_window.rs) · [剪贴板](../src/clipboard.rs) · [虚拟显示协商](../src/virtual_display_manager.rs) · [打印驱动](../libs/remote_printer/src/lib.rs)

The Windows installer calls the internal `DeleteLegacyDriverTestCertsW` function to clean up the legacy driver certificate stores. The cleanup still uses the historic registry prefixes and certificate identifiers. The renamed Rust and C++ symbols linked in the locked Windows x64 Release core with `flutter,hwcodec,vram`. The core SHA-256 is `1ab79fb72b2518c56e40870109034519da24d57a3fa033d1b0043d489a86ae16`. [Rust caller](../src/platform/windows.rs) · [Certificate cleanup](../src/platform/windows_delete_test_cert.cc)

Windows 安装器调用内部函数 `DeleteLegacyDriverTestCertsW` 清理旧驱动证书存储。清理仍使用历史注册表前缀和证书标识。重命名后的 Rust 与 C++ 符号已在启用 `flutter,hwcodec,vram` 的锁定 Windows x64 Release 核心中完成链接。核心 SHA-256 为 `1ab79fb72b2518c56e40870109034519da24d57a3fa033d1b0043d489a86ae16`。[Rust 调用点](../src/platform/windows.rs) · [证书清理](../src/platform/windows_delete_test_cert.cc)

The Flutter lockfile has no remaining Git dependencies after switching window creation and cross-engine messaging to `desktop_multi_window 0.3.1`. The application uses the generated window UUID for routing and keeps a local creation ordinal for the existing window placement offset. [Flutter lockfile](../flutter/pubspec.lock) · [Session window routing](../flutter/lib/utils/multi_window_manager.dart)

切换到 `desktop_multi_window 0.3.1` 创建窗口并在引擎间传递消息后，Flutter 锁文件已无 Git 依赖。应用使用窗口 UUID 路由消息，保留进程内的创建序号用于原有的窗口位置偏移。[Flutter 锁文件](../flutter/pubspec.lock) · [会话窗口路由](../flutter/lib/utils/multi_window_manager.dart)

Windows and macOS register `screen_retriever` in the child engine so `window_manager` can center a session window. The Windows Release image with this registration authenticated cold URI, forwarded URI and forwarded `--connect` over one observed TCP connection each. The macOS runner passed Swift parsing at the 10.14 deployment target. The Windows authentication report is `rv-app-links-windows-wuvsx2pc/verification.json`. [Windows registration](../flutter/windows/runner/flutter_window.cpp) · [macOS registration](../flutter/macos/Runner/MainFlutterWindow.swift)

Windows 和 macOS 的子引擎注册了 `screen_retriever`，供 `window_manager` 居中显示会话窗口。加入该注册的 Windows Release 映像在冷启动 URI、运行中 URI 和运行中 `--connect` 三项中各通过一条观测到的 TCP 连接完成认证。macOS runner 通过部署目标为 10.14 的 Swift 语法检查。Windows 认证报告位于 `rv-app-links-windows-wuvsx2pc/verification.json`。[Windows 注册](../flutter/windows/runner/flutter_window.cpp) · [macOS 注册](../flutter/macos/Runner/MainFlutterWindow.swift)

Windows r10 is archived under `flutter/build/windows/x64/1.0.0+68-tzcraft-r10`. Its portable EXE and MSI each contained 91 files matching the CMake install manifest by SHA-256. The extracted MSI passed direct access, forced relay, automatic fallback and incorrect-password rejection with relay pairing deltas of 0, 1, 1 and 0. Cold URI, forwarded URI and forwarded `--connect` each authenticated over one observed TCP connection. Evidence is in `rv-r10-package-ab73497bf5b648229778d362e6506cf7/inputs.json`, `rv-100-routes-28deab2a053e4f38bee5d41d9469453f` and `rv-app-links-windows-nqccloa8/verification.json`.

Windows r10 归档于 `flutter/build/windows/x64/1.0.0+68-tzcraft-r10`。便携 EXE 和 MSI 各包含 91 个文件，逐项通过 CMake 安装清单的 SHA-256 校验。MSI 解包客户端通过直连、强制中继、自动回退和错误密码拒绝，中继配对依次增加 0、1、1 和 0。冷启动 URI、运行中 URI 和运行中 `--connect` 各通过一条观测到的 TCP 连接完成认证。证据位于 `rv-r10-package-ab73497bf5b648229778d362e6506cf7/inputs.json`、`rv-100-routes-28deab2a053e4f38bee5d41d9469453f` 和 `rv-app-links-windows-nqccloa8/verification.json`。

Windows r11 includes the window geometry flush before child window destruction. Its portable EXE and MSI each matched 91 CMake install files by SHA-256. The extracted MSI passed direct access, forced relay, automatic fallback and incorrect-password rejection with relay pairing deltas of 0, 1, 1 and 0. The cold URI, forwarded URI and forwarded `--connect` each authenticated on one observed TCP connection with the main window hidden. The portable EXE SHA-256 is `32048e484baa34fc4eaa6d625eb402e2f41fd7204a1008f152eaea6776f47238` and the MSI SHA-256 is `fce7a3c6df58877a39dfd01cd7ef8457f03c7b7099d7d1ac35db7acaea9921be`. Evidence is in `rv-r11-package-48cb37aade524710b87800fbb02e12f3/inputs.json`, `rv-100-routes-bac5cfdceec04d579ad1afc04d9129a8` and `rv-app-links-windows-_6kz67fx/verification.json`.

Windows r11 在销毁子窗口前刷新几何配置。便携 EXE 和 MSI 各包含与 CMake 安装清单逐项匹配的 91 个文件。MSI 解包客户端通过直连、强制中继、自动回退和错误密码拒绝，中继配对依次增加 0、1、1 和 0。冷启动 URI、运行中 URI 和运行中 `--connect` 各通过一条观测到的 TCP 连接完成认证，主窗口保持隐藏。便携 EXE 的 SHA-256 为 `32048e484baa34fc4eaa6d625eb402e2f41fd7204a1008f152eaea6776f47238`，MSI 为 `fce7a3c6df58877a39dfd01cd7ef8457f03c7b7099d7d1ac35db7acaea9921be`。证据位于 `rv-r11-package-48cb37aade524710b87800fbb02e12f3/inputs.json`、`rv-100-routes-bac5cfdceec04d579ad1afc04d9129a8` 和 `rv-app-links-windows-_6kz67fx/verification.json`。

The Windows r11 staging image accepted three concurrent local connections on the connection manager endpoint. Launching Quick Support created the actual portable-service endpoint with a protected DACL granting full access to SYSTEM and the current user. A probe running as the current user opened the pipe to read its DACL and was rejected by the service's SYSTEM-only peer check. A separate loopback video run initialized the NVIDIA H.265 decoder while requesting H.264 and logged recurring connection manager bootstrap failures. Video and close acceptance for all three codecs is still pending. Evidence is in `rv-release-endpoint-yzuj77q_` and `rv-d3d11-video-rierjari`.

Windows r11 暂存映像的连接管理器端点接受了三路本地并发连接。Quick Support 启动的实际便携服务端点使用受保护的 DACL，仅授予 SYSTEM 和当前用户完全访问权限。以当前用户运行的探针成功读取了管道 DACL，随后被服务的 SYSTEM 对端校验拒绝。另一次视频回环请求 H.264 时初始化了 NVIDIA H.265 解码器，并反复记录连接管理器启动失败。三种编解码器的画面及关闭验收仍待完成。证据位于 `rv-release-endpoint-yzuj77q_` 和 `rv-d3d11-video-rierjari`。

The follow-up Windows Release build acknowledges the child-window close request before shutting down its Flutter engine. Its AOT SHA-256 is `a9d798853704094d1048f135fb4cf9c99cbe72eaddbaa08a71915d302174da3a` and its Rust DLL SHA-256 is `18b657a0372f8f7997de7c07c69296d03a5a73d0882ce1ec50dc6ba31817da03`. Three warm `--connect` runs on separate local profiles displayed the four-color marker. H.264 and H.265 used NVIDIA VRAM decoding and VP8 used software decoding. Each remote window hid, the peer logged `Peer close`, the video decoder loop exited, and closing the main window exited with status 0. The combined run also recorded a missing `_cm` pipe (`os error 2`) during an H.265 reconnect. Video evidence is in `rv-d3d11-video-gbvvt0gj`, `rv-d3d11-video-48irxi0u` and `rv-d3d11-video-pv12ws_6`. [Window close handler](../flutter/lib/utils/multi_window_manager.dart) · [Connection manager diagnostics](../src/server/connection.rs)

后续 Windows Release 构建在关闭子窗口 Flutter 引擎之前先应答关闭请求。AOT 的 SHA-256 为 `a9d798853704094d1048f135fb4cf9c99cbe72eaddbaa08a71915d302174da3a`，Rust DLL 的 SHA-256 为 `18b657a0372f8f7997de7c07c69296d03a5a73d0882ce1ec50dc6ba31817da03`。三个独立本地配置下的运行中 `--connect` 均显示了四色标记，H.264 和 H.265 使用 NVIDIA VRAM 解码，VP8 使用软件解码。三次远程窗口均隐藏，对端记录 `Peer close`，视频解码循环退出，随后关闭主窗口时进程以状态 0 退出。连续测试期间另有一次 H.265 重连因 `_cm` 管道不存在而失败，底层为 `os error 2`。视频证据位于 `rv-d3d11-video-gbvvt0gj`、`rv-d3d11-video-48irxi0u` 和 `rv-d3d11-video-pv12ws_6`。[窗口关闭处理](../flutter/lib/utils/multi_window_manager.dart) · [连接管理器诊断](../src/server/connection.rs)

Windows r12 packages that Release image. Both distributions matched all 91 CMake installation files by SHA-256. The extracted MSI passed direct, forced relay, automatic fallback and wrong-password rejection. The relay paired connections in counts of 0, 1, 1 and 0. A cold URI, forwarded URI and forwarded `--connect` each authenticated over one observed TCP connection with the main window hidden. Package, routing and entry-point evidence is in `rv-r12-package-d83532525f284ae9adda644337fb5429/inputs.json`, `rv-100-routes-74e93a36a6f7496f953c8a28c6635f85` and `rv-app-links-windows-3upqu2ns/verification.json`. [Archive and checksums](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/README.md#calendar-migration-builds-10068)

Windows r12 收录了该 Release 映像。两个发行包均与 CMake 安装清单的 91 个文件逐项通过 SHA-256 校验。MSI 解包客户端通过直连、强制中继、自动回退和错误密码拒绝，中继配对依次增加 0、1、1、0。冷启动 URI、运行中 URI 和运行中 `--connect` 各通过一条观测到的 TCP 连接完成认证，主窗口保持隐藏。打包、路由和入口证据位于 `rv-r12-package-d83532525f284ae9adda644337fb5429/inputs.json`、`rv-100-routes-74e93a36a6f7496f953c8a28c6635f85` 和 `rv-app-links-windows-3upqu2ns/verification.json`。[归档及校验值](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/README-ZH.md#时间迁移构建-10068)

The extracted r12 MSI also focused the original native window on a duplicate connection and opened a second authenticated peer as a tab in that window. Closing the session window hid it, and closing the main window exited with status 0. The local and both peer `wm_RemoteDesktop` options recorded a `1306×764` window at `(202, 147)`, matching the native bounds. Evidence is in `rv-r12-tabs-wldn4vd8`. [Window geometry storage](../flutter/lib/common.dart)

r12 MSI 解包客户端收到重复连接时聚焦原生窗口，第二个对端认证后在同一窗口打开标签。关闭会话窗口后窗口隐藏，关闭主窗口后进程以状态 0 退出。全局及两个对端的 `wm_RemoteDesktop` 均保存了位于 `(202, 147)`、大小为 `1306×764` 的窗口，与原生窗口坐标一致。证据位于 `rv-r12-tabs-wldn4vd8`。[窗口几何保存](../flutter/lib/common.dart)

A consecutive H.264, H.265 and VP8 run using a copy of the extracted r12 MSI kept the same host and local profile. Each warm connection displayed the four-color marker, hid the remote window on close, recorded `Peer close` and decoder exit, and exited the main process with status 0. The host logged missing `_cm` warnings after the peer closed each of these short sessions. Evidence is in `rv-d3d11-video-bnp7j781/verification.json` and the associated host log.

使用 r12 MSI 解包映像副本连续运行 H.264、H.265 和 VP8，三轮共用同一受控端及本地配置。每次运行中连接均显示四色标记，关闭后远程窗口隐藏，对端记录 `Peer close`，解码循环退出，主进程以状态 0 退出。受控端在每次短会话关闭后记录了 `_cm` 缺失告警。证据位于 `rv-d3d11-video-bnp7j781/verification.json` 和同目录的受控端日志。

The r12 H.265 session also disconnected while open after the host failed to connect to `_cm`. The Windows runner retained the terminating NUL from `WideCharToMultiByte`, so the new process could miss the exact `--cm` comparison when a main window already existed. The rebuilt r13 runner removes that terminator. In a repeat run the automatically launched connection manager opened `query_cm`, the H.265 session kept decoding through the 12-second hold, and closing it recorded `Peer close` and a main-process exit status of 0. Evidence is in `rv-d3d11-video-04p_18j_` and `rv-d3d11-video-4flgw96h`. [Windows argument conversion](../flutter/windows/runner/utils.cpp)

r12 的 H.265 长会话在受控端无法连接 `_cm` 后断开。Windows runner 将 `WideCharToMultiByte` 写入的末尾 NUL 保留在参数中，已有主窗口时，新进程可能无法精确匹配 `--cm`。r13 runner 去除该终止字符。复测中，自动启动的连接管理器开放了 `query_cm`，H.265 在 12 秒观察期内持续解码，关闭后记录 `Peer close`，主进程以状态 0 退出。证据位于 `rv-d3d11-video-04p_18j_` 和 `rv-d3d11-video-4flgw96h`。[Windows 参数转换](../flutter/windows/runner/utils.cpp)

The r13 portable EXE and MSI each matched the 91 staged files by SHA-256. The only changed file in the extracted r12 and r13 MSI inventories was `rustviewer.exe`, with r13 SHA-256 `559d5c00f0b08202562a6914d4f261892fb9108bd4a3cd7298cd731d5d408236`. The package inputs are recorded in `rv-r13-package-a80de14a773149d1aba4806b8f1ebbbb/inputs.json`. [Windows archives](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/README.md#calendar-migration-builds-10068)

r13 便携 EXE 和 MSI 均与暂存的 91 个文件逐项匹配 SHA-256。r12 与 r13 MSI 解包清单中，唯一变化的文件是 `rustviewer.exe`，r13 的 SHA-256 为 `559d5c00f0b08202562a6914d4f261892fb9108bd4a3cd7298cd731d5d408236`。打包输入位于 `rv-r13-package-a80de14a773149d1aba4806b8f1ebbbb/inputs.json`。[Windows 归档](https://github.com/blueokanna/RustViewer/blob/6a85a4fb1ecdd7464763920c5767effce995dd01/README-ZH.md#时间迁移构建-10068)

The extracted r13 MSI passed direct connection, forced relay, automatic fallback and wrong-password rejection, with relay pairing deltas of 0, 1, 1 and 0. A cold URI, a URI forwarded to the running client and a forwarded `--connect` each authenticated over one observed TCP connection with the main window hidden. Evidence is in `rv-100-routes-283dafc348394243862b1396000fbb1e` and `rv-app-links-windows-9edv1oft/verification.json`.

r13 MSI 解包客户端通过直连、强制中继、自动回退和错密拒绝，中继配对增量依次为 0、1、1、0。冷启动 URI、转发到运行中客户端的 URI 和 `--connect` 各通过一条观测到的 TCP 连接完成认证，主窗口保持隐藏。证据位于 `rv-100-routes-283dafc348394243862b1396000fbb1e` 和 `rv-app-links-windows-9edv1oft/verification.json`。

With two authenticated peers in one r13 window, fullscreen covered the `1920×1080` monitor and restored the original `1306×764` window at `(202, 147)` on exit. A subsequent session restored the saved size and opened at `(258, 203)` with the new-window cascade offset. A separate run moved the second tab into its own native window over the existing connection and saved that window's geometry. Both runs exited with status 0. Evidence is in `rv-r12-tabs-ccu_vqj5/verification.json` and `rv-r12-tabs-zsmofmdz/verification.json`.

r13 同窗双标签认证后，全屏覆盖 `1920×1080` 显示器，退出全屏恢复到 `(202, 147)` 和 `1306×764`。随后在同一进程打开的会话恢复了保存的尺寸，并按级联偏移落在 `(258, 203)`。另一轮将第二个标签移到独立原生窗口，沿用原连接并保存了独立窗口的几何信息。两轮主进程均以状态 0 退出。证据位于 `rv-r12-tabs-ccu_vqj5/verification.json` 和 `rv-r12-tabs-zsmofmdz/verification.json`。

The extracted r13 MSI ran H.264, H.265 and VP8 consecutively against the same local host and profile. The connection manager opened `query_cm` automatically every time. All three displayed the four-color marker, stayed open with the decoder running during the 12-second hold, and then hid the remote window, recorded `Peer close`, stopped decoding and exited the main process with status 0. H.264 and H.265 used NVIDIA VRAM decoding. A second VP8 run restarted the viewer and reopened the same peer at the stored `(320, 120)` bounds with size `1300×740`. Evidence is in `rv-d3d11-video-vujypvww/verification.json`, its three active-session logs and `rv-d3d11-video-39qh58u4/verification.json`.

r13 MSI 解包版在同一受控端和配置下依次运行 H.264、H.265 和 VP8。三轮连接管理器均自动开放 `query_cm`。三轮均显示四色标记，12 秒观察期内窗口维持显示且解码未退出，随后正常隐藏远程窗口，对端记录 `Peer close`，解码退出，主进程以状态 0 退出。H.264 和 H.265 使用 NVIDIA VRAM 解码。另一轮 VP8 在查看端进程重启后连接同一对端，恢复了保存的 `(320, 120)` 坐标和 `1300×740` 尺寸。证据位于 `rv-d3d11-video-vujypvww/verification.json`、同目录的三份会话日志和 `rv-d3d11-video-39qh58u4/verification.json`。

The Windows IPC suite passed all seven cases, including legacy message round trips and accepting a second client under the portable-service DACL while the first stayed connected. The Windows core suite passed 337 tests with four ignored and the DNS64 probe filtered out. The Linux locked check passed with `flutter,linux-pkg-config,drm`. Windows logs are `rv-tokio-ipc-windows-test-sid.log` and `rv-tokio-ipc-windows-core-suite.log`. [IPC transport](../src/ipc/transport.rs)

Windows IPC 七项测试全部通过，包括旧消息往返，以及在便携服务 DACL 下保持首个连接并接收第二个客户端。Windows 核心通过 337 项测试，4 项忽略，另排除了 DNS64 探针。Linux 在 `flutter,linux-pkg-config,drm` 特性下通过锁定检查。Windows 日志位于 `rv-tokio-ipc-windows-test-sid.log` 与 `rv-tokio-ipc-windows-core-suite.log`。[IPC 传输层](../src/ipc/transport.rs)

The Windows Release server exposed `\\.\pipe\RustViewer\query` with DACL `D:(A;;0x12019f;;;WD)`. The probe obtained the descriptor from the live pipe handle and matched the pipe's server PID to the Release process. The probe output is in `rv-ipc-production-acl-hs7rvk9o/verified.txt`. [IPC listener](../src/ipc.rs)

Windows Release 服务的 `\\.\pipe\RustViewer\query` 端点使用 DACL `D:(A;;0x12019f;;;WD)`。探针从活动管道句柄读取安全描述符，并确认管道的服务端 PID 与发行进程一致。探针输出位于 `rv-ipc-production-acl-hs7rvk9o/verified.txt`。[IPC 监听器](../src/ipc.rs)

On Ubuntu, the Release core exposed `/tmp/RustViewer-0/ipc` with directory mode `700` and socket mode `600`. The service exposed `/tmp/RustViewer-service/ipc_service` with directory mode `711` and socket mode `666`. Both endpoints and their parent directories were owned by UID 0 in the guest. The same run initialized the X11 VP8 decoder and presented a Weston startup frame. The remote raster probe remained incomplete, and GTK aborted during Weston session startup while loading a PNG icon. The guest log is `rv-linux-flutter-release/guest-9ekihqqk/serial.log`.

在 Ubuntu 来宾中，Release 核心创建了 `/tmp/RustViewer-0/ipc`，目录权限为 `700`，套接字权限为 `600`。服务创建了 `/tmp/RustViewer-service/ipc_service`，目录权限为 `711`，套接字权限为 `666`。两套端点及父目录均归来宾 UID 0 所有。同轮测试初始化了 X11 的 VP8 解码器，Weston 显示了启动首帧。远程光栅验证仍未完成，Weston 会话启动期间 GTK 加载 PNG 图标时中止。来宾日志位于 `rv-linux-flutter-release/guest-9ekihqqk/serial.log`。

A rerun with the guest's gdk-pixbuf loader cache and fontconfig setup confirmed the startup frame and AOT mapping on X11 and Weston. The X11 session initialized VP8, created a pixel-buffer texture and received `EventToUI_Texture`. Remote raster output and session-window shutdown are still pending on both backends. The guest log is `rv-linux-flutter-release/guest-l6ouvhx8/serial.log`.

来宾补齐 gdk-pixbuf 加载器缓存和 fontconfig 配置后，X11 与 Weston 均确认了启动首帧和 AOT 映射。X11 会话初始化了 VP8，创建了像素缓冲纹理并收到 `EventToUI_Texture`。两种后端的远程光栅输出和会话窗口关闭仍待验证。来宾日志位于 `rv-linux-flutter-release/guest-l6ouvhx8/serial.log`。

After generating the guest MIME cache, both backends again presented startup frames. The X11 session received a VP8 texture event and continued after the wake lock request reported a missing `org.freedesktop.ScreenSaver` service. The probe still timed out waiting for a 1600×900 raster callback. The Weston run recorded a startup frame, then timed out waiting for a remote frame. The guest log is `rv-linux-flutter-release/guest-95cune0c/serial.log`.

生成来宾 MIME 缓存后，两种后端再次显示了启动首帧。X11 会话收到 VP8 纹理事件，并在唤醒锁请求报告缺少 `org.freedesktop.ScreenSaver` 服务后继续运行。探针等待 1600×900 光栅回调时仍然超时。Weston 记录了启动首帧，随后在等待远程画面时超时。来宾日志位于 `rv-linux-flutter-release/guest-95cune0c/serial.log`。

The UUID-window diagnostic runner later delivered `1600×900` VP8 pixel-buffer frames to the raster callback on X11 and Weston. That run used a preload probe to request Skia for the client engines, an adaptive view preference, and a populated XDG documents directory. The preceding run with Impeller confirmed texture registration, frame submission and a successful frame-available notification on X11, then timed out waiting for the raster callback. The logs are `rv-linux-flutter-release/guest-29rrfz8g/serial.log` and `rv-linux-flutter-release/guest-row01_d2/serial.log`.

后续 UUID 窗口诊断 runner 在 X11 和 Weston 上均向光栅回调交付了 `1600×900` VP8 像素缓冲帧。该轮使用预加载探针为客户端引擎指定 Skia，设置了自适应视图，并配置了 XDG 文档目录。此前的 Impeller 轮次在 X11 确认了纹理注册、帧提交和帧可用通知，随后等待光栅回调超时。日志位于 `rv-linux-flutter-release/guest-29rrfz8g/serial.log` 和 `rv-linux-flutter-release/guest-row01_d2/serial.log`。

With Impeller and the same adaptive preference, the X11 and Weston child views both mapped and received a `1600×900` VP8 submission. X11 also reported the child's first Flutter frame. Neither backend called the pixel-buffer raster callback within the probe timeout. The guest lacked the `xdg-user-dir` executable, so Flutter still reported a missing documents directory. Evidence is in `rv-linux-flutter-release/guest-4ev3ou8w/serial.log`.

使用 Impeller 和相同的自适应设置复测时，X11 和 Weston 的子窗口均已映射，并提交了 `1600×900` VP8 帧。X11 还记录了子窗口 Flutter 首帧。两个后端均在等待像素缓冲光栅回调时超时。来宾缺少 `xdg-user-dir` 可执行文件，Flutter 仍报告找不到文档目录。证据位于 `rv-linux-flutter-release/guest-4ev3ou8w/serial.log`。

With `xdg-user-dir` installed and `DOCUMENTS` verified, the Skia run delivered `1600×900` VP8 frames on both X11 and Weston. The GTK close request reached the session window, and both client processes exited with status 0. The host log did not produce the `Peer close` marker within the probe's 35-second wait. Both backends logged an implicit-view removal warning. Evidence is in `rv-linux-flutter-release/guest-jpewrna3/serial.log`.

安装 `xdg-user-dir` 并核对 `DOCUMENTS` 后，Skia 在 X11 和 Weston 都交付了 `1600×900` 的 VP8 帧。GTK 关闭请求到达会话窗口，两种后端的客户端进程均以状态 0 退出。主机日志在探针的 35 秒等待内未出现 `Peer close`。两个后端均记录了隐式视图移除警告。证据位于 `rv-linux-flutter-release/guest-jpewrna3/serial.log`。

The default Impeller run with the same Documents setup timed out waiting for remote frames on both backends. On X11 the client created the remote window, produced a first Flutter frame and marked the submitted `1600×900` VP8 texture available. The raster callback did not fire. On Weston the main view mapped and the host logged a connection reset. Evidence is in `rv-linux-flutter-release/guest-jvnspu3g/serial.log`.

使用相同文档目录设置复测默认 Impeller 时，X11 和 Weston 均在等待远程帧时超时。X11 客户端建立了远程窗口，生成 Flutter 首帧，并将提交的 `1600×900` VP8 纹理标记为可用，光栅回调未触发。Weston 主窗口已映射，受控端记录了连接重置。证据位于 `rv-linux-flutter-release/guest-jvnspu3g/serial.log`。

The native Linux Release runner selects Skia for the main and session engines. The initial run used the earlier AOT and delivered `1600×900` VP8 frames on X11 and Weston. Both clients exited with status 0, and the controlled host logged `Reset by the peer` on each backend. Evidence is in `rv-linux-flutter-release/guest-aow1cp2d/serial.log`.

Linux 原生 Release runner 为主窗口和会话引擎选用 Skia。首次使用旧 AOT 复测时，X11 和 Weston 均交付了 `1600×900` VP8 帧，客户端均以状态 0 退出，受控端均记录 `Reset by the peer`。证据位于 `rv-linux-flutter-release/guest-aow1cp2d/serial.log`。

With the session tab tree given a frame to dispose before native window destruction, two fresh runs each on X11 and Weston delivered `1600×900` VP8 frames and released the session texture on close. All four sessions logged `Connection closed: Peer close` on the controlled host and exited with status 0. GTK still logged the implicit-view removal warning. The guest and host AOT SHA-256 was `0e8a4f4c12ba13ec2025475e812a5d4b9d0ee90ed6ca031cd6fefba6708fd152`. Evidence is in `rv-linux-flutter-release/guest-vjusoaxo/serial.log` and `rv-linux-flutter-release/aot-guest-pqngwkdl/aot-serial.log`.

在原生窗口销毁前留出一帧供会话标签树释放后，X11 和 Weston 各重复两次，均交付 `1600×900` VP8 帧，并在关窗时释放会话纹理。四轮受控端均记录 `Connection closed: Peer close`，客户端均以状态 0 退出。GTK 仍记录隐式视图移除警告。来宾与宿主核对的 AOT SHA-256 为 `0e8a4f4c12ba13ec2025475e812a5d4b9d0ee90ed6ca031cd6fefba6708fd152`。证据位于 `rv-linux-flutter-release/guest-vjusoaxo/serial.log` 和 `rv-linux-flutter-release/aot-guest-pqngwkdl/aot-serial.log`。

The intermediate Rounded snapshot `b2a4707d65b193f5a713b216d4352a32454483b04a872eca63b13f240377f0c3` reached first render and texture submission. Its close probe used a mismatched trace library. The Linux-target Rounded and OIDC snapshot `fba5930d73b32d600298bddad90e0599535b64ab0ce15187c5af8a1bf0dbebd4` rasterized `1600×900` VP8 frames. Two visible closes each on X11 and Weston released the texture, notified the peer and exited with status 0. The hidden-window probe passed on Weston and timed out on X11 after GTK unmapped the window. GTK still reported the implicit-view removal warning on completed closes. The logs are `rv-linux-flutter-release/guest-2nvehj4m/serial.log`, `guest-frg8ojcf/serial.log` and `guest-_v23dwsi/serial.log`.

早期 Rounded 快照 `b2a4707d65b193f5a713b216d4352a32454483b04a872eca63b13f240377f0c3` 已完成首帧绘制和纹理提交，关窗探针使用的跟踪库版本不匹配。使用 Linux 目标编译的 Rounded 和 OIDC 快照 `fba5930d73b32d600298bddad90e0599535b64ab0ce15187c5af8a1bf0dbebd4` 绘制了 `1600×900` VP8 画面。X11 和 Weston 各两次从可见状态关窗，均释放纹理、通知对端并以状态 0 退出。隐藏窗口探针在 Weston 通过，X11 则在 GTK 取消窗口映射后超时。完成关窗的运行仍有 GTK 隐式视图移除警告。日志位于 `rv-linux-flutter-release/guest-2nvehj4m/serial.log`、`guest-frg8ojcf/serial.log` 和 `guest-_v23dwsi/serial.log`。

With the warm-up frame scheduled during child window closure, Linux AOT snapshot `5a88dab6fe44ca2d2cfa60d49cf90a2ddcc4948d19cd770238bcb6eaae5faea8` passed one hidden close and two visible closes on each of X11 and Weston. All six sessions rendered `1600×900` VP8, released the pixel-buffer texture, delivered `Peer close` and exited with status 0. The implicit-view removal warning still occurred. Weston also logged GDK seat and ATK warnings. The hidden and visible runs are in `rv-linux-flutter-release/guest-jgi47b7j/serial.log` and `guest-2c1rmyd5/serial.log`. [Window close handler](../flutter/lib/desktop/widgets/tabbar_widget.dart)

子窗口关闭时调度预热帧后，Linux AOT 快照 `5a88dab6fe44ca2d2cfa60d49cf90a2ddcc4948d19cd770238bcb6eaae5faea8` 在 X11 和 Weston 上各通过一次隐藏关窗、两次可见关窗。六轮均绘制了 `1600×900` VP8，释放像素缓冲纹理，送达 `Peer close`，并以状态 0 退出。仍有隐式视图移除警告，Weston 另有 GDK 输入席位和 ATK 警告。隐藏和可见关窗日志分别位于 `rv-linux-flutter-release/guest-jgi47b7j/serial.log` 和 `guest-2c1rmyd5/serial.log`。[窗口关闭处理](../flutter/lib/desktop/widgets/tabbar_widget.dart)

The Expressive Linux AOT snapshot `236c7ceb45872e28b5940905678fdedd40bdb280e33d9d675c8ed54f270b9d78` ran two direct VP8 sessions each on X11 and Weston. All four rasterized `1600×900` frames, released their textures and delivered `Peer close`. The viewer exited with status 0 in each run. The implicit-view removal warning and GTK accessibility warnings remained. This snapshot predates the change that paints the peer card hover outline directly. The log is `rv-linux-flutter-release/guest-o4xj168m/serial.log`.

Expressive Linux AOT 快照 `236c7ceb45872e28b5940905678fdedd40bdb280e33d9d675c8ed54f270b9d78` 在 X11 和 Weston 上各运行两次直连 VP8 会话。四轮均绘制 `1600×900` 画面、释放纹理并送达 `Peer close`，客户端均以状态 0 退出。隐式视图移除及 GTK 无障碍警告仍然存在。该快照早于设备卡悬停边框改为直接绘制的修订。日志位于 `rv-linux-flutter-release/guest-o4xj168m/serial.log`。

The Linux AOT snapshot with the final peer card changes has SHA-256 `55879001095c1783b1dd8d644f448cefa98e26fa13e1ead2ac9913492bb37905`. With the earlier native core `4243ac7d2c080b9dc3a02613bec787bedb8a10553253fd15d55d6d7016810052`, it passed two direct VP8 sessions each on X11 and Weston. All four produced a visible first frame and a `1600×900` raster texture, released the texture, delivered `Peer close` and exited with status 0. The Flutter engine still logged the implicit view removal warning. Evidence is in `rv-linux-flutter-release/guest-iivf87oa/serial.log`.

包含最终设备卡修订的 Linux AOT 快照 SHA-256 为 `55879001095c1783b1dd8d644f448cefa98e26fa13e1ead2ac9913492bb37905`。搭配较早的原生核心 `4243ac7d2c080b9dc3a02613bec787bedb8a10553253fd15d55d6d7016810052`，在 X11 和 Weston 上各通过两次直连 VP8 会话。四轮均绘制可见首帧和 `1600×900` 光栅纹理，关窗时释放纹理、送达 `Peer close`，进程以状态 0 退出。Flutter 引擎仍记录隐式视图移除警告。证据位于 `rv-linux-flutter-release/guest-iivf87oa/serial.log`。

The locked Linux Release core with `flutter,linux-pkg-config` has SHA-256 `24a907f9d29b5331510e89aea3dc0590b6f1c4678bb0294f0b9f96d029628ccc`. Paired with the matching `55879001` AOT snapshot, both runs on X11 and both runs on Weston rendered visible first frames, drew and released the `1600×900` texture and delivered `Peer close`. One X11 run and both Weston runs exited with status 0. The second X11 run reached the 35-second process exit timeout after two shutdown callbacks and GTK warnings for an invalid window. The harness flagged that run. Evidence is in `rv-linux-flutter-release/guest-jesc5_cv/serial.log`.

使用 `flutter,linux-pkg-config` 的锁定 Linux Release 核心 SHA-256 为 `24a907f9d29b5331510e89aea3dc0590b6f1c4678bb0294f0b9f96d029628ccc`。搭配同源 `55879001` AOT 快照，X11 和 Weston 各两轮均绘制了可见首帧及 `1600×900` 纹理，并释放纹理、送达 `Peer close`。X11 首轮和 Weston 两轮以状态 0 退出。第 2 轮 X11 触发两次关闭回调并产生 GTK 窗口无效警告，35 秒后进程仍未退出，探针判定该轮失败。证据位于 `rv-linux-flutter-release/guest-jesc5_cv/serial.log`。

After guarding the last-window shutdown against re-entry, the same Linux Release core paired with AOT snapshot `c3b0b34dd486a2a24ae43776d1b2aa403936a3e88083db272815356953faefc9` passed two direct VP8 sessions each on X11 and Weston. All four displayed a first frame, drew and released the `1600×900` texture, delivered `Peer close` and exited with status 0. The engine still logged the implicit-view removal warning. Evidence is in `rv-linux-flutter-release/aot-guest-pur7s8j_/aot-serial.log` and `rv-linux-flutter-release/guest-zbai4jx3/serial.log`. [Window shutdown](../flutter/lib/common.dart)

阻止最后一个窗口的关闭流程重入后，同一 Linux Release 核心搭配 AOT 快照 `c3b0b34dd486a2a24ae43776d1b2aa403936a3e88083db272815356953faefc9`，在 X11 和 Weston 上各通过两次直连 VP8 会话。四轮均显示可见首帧、绘制并释放 `1600×900` 纹理、送达 `Peer close`，进程均以状态 0 退出。引擎仍记录隐式视图移除警告。证据位于 `rv-linux-flutter-release/aot-guest-pur7s8j_/aot-serial.log` 和 `rv-linux-flutter-release/guest-zbai4jx3/serial.log`。[窗口关闭流程](../flutter/lib/common.dart)

The protocol build's locked Linux x64 Release core SHA-256 is `705d58710c135e9a3db71f0df70ef27c0b55937c125edceff64bab9e2bfbb415`. Its shared-library dependencies match those of the archived tray-image core. In the first guest run, the archived `c3b0b34d` AOT reached Dart startup, where the selected Linux window plugin returned `MissingPluginException` for `getWindowDefinition` on X11 and Weston. The test was restarted with the runner and window plugin from the successful `guest-zbai4jx3` run. Build and input evidence is in `rv-protocol-linux-release-e53a36af0cab43b4bf5442db1d14e783`. The initial guest log is `rv-linux-flutter-release/guest-882pvv78/serial.log`.

协议构建使用锁定依赖生成的 Linux x64 Release 核心 SHA-256 为 `705d58710c135e9a3db71f0df70ef27c0b55937c125edceff64bab9e2bfbb415`，其动态库依赖与归档的 tray-image 核心一致。首轮来宾在 X11 和 Weston 上均启动了归档的 `c3b0b34d` AOT，但所选窗口插件处理 `getWindowDefinition` 时返回 `MissingPluginException`。复测改用已通过的 `guest-zbai4jx3` 轮次中的 runner 和窗口插件。构建与输入记录位于 `rv-protocol-linux-release-e53a36af0cab43b4bf5442db1d14e783`，首轮来宾日志位于 `rv-linux-flutter-release/guest-882pvv78/serial.log`。

With the matched runner, window plugin, archived AOT and close tracing library, the protocol core rendered the first Flutter frame and a 1600×900 VP8 texture in two X11 sessions and two Weston sessions. All four sessions destroyed the pixel buffer texture, delivered `Peer close` and exited with status 0. The standalone Weston launch attached a Wayland buffer, then the launcher check rejected its appindicator load warning and exited with a missing AOT marker. Session runs also logged the existing GTK accessibility and implicit-view removal warnings. Evidence is in `rv-linux-flutter-release/guest-g9f5659l/serial.log` and `rv-protocol-linux-release-e53a36af0cab43b4bf5442db1d14e783/runtime-session-verification.json`.

协议核心搭配匹配的 runner、窗口插件、归档 AOT 和关闭跟踪库，在 X11 和 Weston 上各完成两次 Flutter 首帧呈现和 `1600×900` VP8 纹理绘制。四轮均释放像素缓冲纹理、送达 `Peer close` 并以状态 0 退出。独立启动的 Weston 窗口提交了 Wayland 缓冲区，启动检查因 appindicator 库加载警告未记下 AOT 标记。会话仍记录 GTK 无障碍和隐式视图移除警告。证据见 `rv-linux-flutter-release/guest-g9f5659l/serial.log` 和 `rv-protocol-linux-release-e53a36af0cab43b4bf5442db1d14e783/runtime-session-verification.json`。

After the GStreamer 0.21 change, the locked Linux x64 Release core built in 18m 15s with `linux-pkg-config,flutter`. Its SHA-256 is `64220ee1f98c170849427bb5f443dab82e51d0828a400a9678d758a44f9faa97`, and its ELF `NEEDED` entries match the protocol core's. The current Flutter source also produced a 13,992,840-byte Linux x64 Release AOT with SHA-256 `38c11228d9fcc37e37b300d241bcb25864904c38176b93c6be77476df90c23a3`. The guest and host SHA-256 values matched. Build evidence is in `rv-gstreamer-021-linux-release-3747ce5e030140b59fa4907237a24599` and `rv-linux-flutter-release/aot-guest-gp6xhlrp/aot-serial.log`.

更新至 GStreamer 0.21 后，锁定的 Linux x64 Release 核心以 `linux-pkg-config,flutter` 特性完成编译，用时 18 分 15 秒。核心 SHA-256 为 `64220ee1f98c170849427bb5f443dab82e51d0828a400a9678d758a44f9faa97`，ELF `NEEDED` 项与协议版核心一致。当前 Flutter 源码也生成了 13,992,840 字节的 Linux x64 Release AOT，SHA-256 为 `38c11228d9fcc37e37b300d241bcb25864904c38176b93c6be77476df90c23a3`。来宾与宿主的 SHA-256 一致。构建证据位于 `rv-gstreamer-021-linux-release-3747ce5e030140b59fa4907237a24599` 和 `rv-linux-flutter-release/aot-guest-gp6xhlrp/aot-serial.log`。

The first run with the new Linux core and AOT passed two X11 sessions before host QEMU exited with status 1 during the Weston run. Using the same core and AOT hashes, the repeat with the matching diagnostic runner and plugin passed two X11 sessions and two Weston sessions. All four rendered the first Flutter frame and the direct 1600×900 VP8 stream, destroyed the session texture, received `Peer close`, and exited with status 0. The guest reached `RUSTVIEWER_LINUX_SMOKE_FINISHED`. The logs still include the GTK accessibility warning and the Flutter engine's implicit-view removal warning. Serial evidence is in `rv-linux-flutter-release/guest-sddax74n/serial.log` and `rv-linux-flutter-release/guest-vxi9w7h6/serial.log`. The per-session report is `rv-gstreamer-021-linux-release-3747ce5e030140b59fa4907237a24599/runtime-session-verification.json`.

使用新 Linux 核心和 AOT 的首轮通过两次 X11 会话，宿主 QEMU 在 Weston 验收期间以状态 1 退出。复测核对同一组核心及 AOT 哈希，并使用匹配的诊断 runner 及插件，通过两次 X11 和两次 Weston 会话。四次均绘制 Flutter 首帧和 `1600×900` 直连 VP8 画面，释放会话纹理、收到 `Peer close` 并以状态 0 退出。来宾写出 `RUSTVIEWER_LINUX_SMOKE_FINISHED`。日志仍有 GTK 无障碍及 Flutter 引擎隐式视图移除警告。串口证据位于 `rv-linux-flutter-release/guest-sddax74n/serial.log` 和 `rv-linux-flutter-release/guest-vxi9w7h6/serial.log`。逐轮报告位于 `rv-gstreamer-021-linux-release-3747ce5e030140b59fa4907237a24599/runtime-session-verification.json`。

The Noble rebuild at lock `89fd6860…8e0e` was interrupted when the host QEMU exited with status 1. The Linux Release core and the F-Droid `cargo-expand` prebuild were compiling. The recording example was waiting for the core build lock. The interrupted logs were recovered from the persistent disk and checked against SHA-256 `829847c8cf0f919c99566d01c25458ee8b1232f9557df272259a85e7115bd344` in `rv-api21-recovery/noble-r3-partial.tar.gz`. The restart verified both source locks and resumed all three tasks from that disk.

锁 `89fd6860…8e0e` 的 Noble 重建因宿主 QEMU 以状态 1 退出而中断。当时 Linux Release 核心和 F-Droid 预构建的 `cargo-expand` 正在编译，录屏示例仍在等待核心构建锁。中断日志已从持久盘恢复，归档 `rv-api21-recovery/noble-r3-partial.tar.gz` 通过 SHA-256 `829847c8cf0f919c99566d01c25458ee8b1232f9557df272259a85e7115bd344` 校验。重启后核对两份源码锁，并从同一磁盘续跑三个任务。

The R4 Noble guest rebooted while the host QEMU process stayed running. Linux was compiling its Release core, F-Droid was compiling `cargo-expand`, and the recording task had produced no output. The restarts and locks are recorded in `rv-api21-recovery/noble-r4-partial.tar.gz`, SHA-256 `8f8134323c159865c17536a6dc6b886e055bdddb0c1c9a05355b0c6ec8c8761b`. The subsequent run uses the same disk with 4 GiB of temporary swap and runs the heavy tasks in sequence.

Noble R4 期间宿主 QEMU 继续运行，来宾系统发生重启。当时 Linux 正在编译 Release 核心，F-Droid 正在编译 `cargo-expand`，录屏任务尚无输出。重启记录和锁文件哈希位于 `rv-api21-recovery/noble-r4-partial.tar.gz`，SHA-256 为 `8f8134323c159865c17536a6dc6b886e055bdddb0c1c9a05355b0c6ec8c8761b`。后续使用同一持久盘，启用 4 GiB 临时交换空间，并依次运行耗资源的任务。

The host's four-hour QEMU deadline interrupted the R5 build before any stage recorded an exit status. The persisted logs show the fixed-snapshot Linux Release build and the isolated current-lock Linux check still compiling dependencies. The isolated F-Droid prebuild used its diagnostic lock `4b2a6937…9ba9` and reached step 151 of 225 in the vcpkg-tool build. The recovered logs and source locks are in `rv-api21-recovery/noble-r5-timeout-evidence.tar.gz`, SHA-256 `04d7b5158194063f613644fafd82ca6b807a8e492161b9bc36e8391dfa804c40`. The guest restarted from the same disk, verified the source locks and resumed the main sequence with 4 GiB of swap. A guest systemd service now queues the API 34 run behind the release and tray stages.

宿主 QEMU 达到四小时上限时，R5 的四个阶段均尚未写出退出状态。持久盘日志显示，固定快照 Linux Release 构建与当前锁 Linux 隔离检查仍在编译依赖。独立 F-Droid 预构建使用诊断锁 `4b2a6937…9ba9`，已到 vcpkg-tool 的第 151 步，共 225 步。恢复的日志和源码锁位于 `rv-api21-recovery/noble-r5-timeout-evidence.tar.gz`，SHA-256 为 `04d7b5158194063f613644fafd82ca6b807a8e492161b9bc36e8391dfa804c40`。来宾从同一磁盘启动，核对源码锁后启用 4 GiB 交换空间，续跑主验收。API 34 队列现由来宾内的 systemd 服务管理，等待发行与托盘阶段完成。

## Registry replacements · 独立上游发行版

| Crate | License declared by crate / 清单声明 | Source / 来源 |
| --- | --- | --- |
| machine-uid 0.6.0 | MIT | [Hanaasagi/machine-uid](https://crates.io/crates/machine-uid/0.6.0) |
| fuser 0.16.0 | MIT | [cberner/fuser](https://crates.io/crates/fuser/0.16.0) |
| pulsectl-rs 0.3.2 | GPL-3.0-or-later | [SeaDve/pulsectl-rs](https://crates.io/crates/pulsectl-rs/0.3.2) |
| webm 2.2.1 and webm-sys 2.2.1 | MPL-2.0 | [webm](https://crates.io/crates/webm/2.2.1) · [webm-sys](https://crates.io/crates/webm-sys/2.2.1) |
| clipboard-master 4.1.0 | MIT | [DoumanAsh/clipboard-master](https://crates.io/crates/clipboard-master/4.1.0) |
| wl-clipboard-rs 0.9.5 | MIT OR Apache-2.0 | [YaLTeR/wl-clipboard-rs](https://crates.io/crates/wl-clipboard-rs/0.9.5) |
| x11rb 0.13.1 | MIT OR Apache-2.0 | [psychon/x11rb](https://crates.io/crates/x11rb/0.13.1) |
| tray-icon 0.27.0 | MIT OR Apache-2.0 | [tauri-apps/tray-icon](https://crates.io/crates/tray-icon/0.27.0) |
| winresource 0.1.34 | MIT | [BenjaminRi/winresource](https://crates.io/crates/winresource/0.1.34) |

The bundled libwebm C++ code carries Google's BSD notice and a separate patent grant. The app includes both texts alongside the notices for the replacement crates. [Bundled notices](../flutter/assets/licenses/native-dependency-notices.txt)

The clipboard listener uses `clipboard-master 4.1.0` on Windows and macOS. Linux observes the regular Wayland selection through `wl-clipboard-rs` and falls back to an XFixes selection listener when the Wayland connection cannot initialize. The locked Windows and Linux checks passed. On Xvfb, both direct X11 selection and the fallback after a missing Wayland socket delivered six set or clear events across three listener restarts. In Ubuntu, the Wayland data-control test compositor started with an empty selection, delivered two further selection changes and allowed the worker to stop on cancellation. The logs are `rv-linux-flutter-release/guest-6dsqv7u5/serial.log` for X11 and `rv-linux-flutter-release/guest-groxgdwz/serial.log` for Wayland. [Linux listener](../src/clipboard/listener_linux.rs)

Windows 和 macOS 的剪贴板监听使用 `clipboard-master 4.1.0`。Linux 通过 `wl-clipboard-rs` 监听 Wayland 常规剪贴板，Wayland 连接初始化失败时回退到 XFixes。Windows 和 Linux 的锁定编译检查均通过。Xvfb 上的直接 X11 监听和 Wayland 套接字缺失后的回退监听，均在三次监听启停中收到六个设置或清空剪贴板事件。Ubuntu 上的 Wayland data-control 测试合成器从空剪贴板开始，随后送达两次剪贴板变化，监听线程收到取消信号后正常退出。X11 日志位于 `rv-linux-flutter-release/guest-6dsqv7u5/serial.log`，Wayland 日志位于 `rv-linux-flutter-release/guest-groxgdwz/serial.log`。[Linux 监听实现](../src/clipboard/listener_linux.rs)

On Windows, posting `WM_CLIPBOARDUPDATE` to the real message-only listener window exercised two subscriptions and three listener restarts. Windows denied creation of a separate window station for the test that writes clipboard data. Notification delivery from a system clipboard write and macOS runtime delivery remain pending. [Clipboard listener](../src/clipboard.rs)

Windows 探针向实际监听消息窗口投递 `WM_CLIPBOARDUPDATE`，验证了两个订阅者和三次监听重启。Windows 拒绝创建用于写入剪贴板数据的独立窗口站。系统写入触发的通知和 macOS 运行时通知仍待验证。[剪贴板监听实现](../src/clipboard.rs)
