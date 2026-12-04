# RustViewer

<img src="res/rustviewer-mark.svg" width="88" height="88" alt="RustViewer 画笔标志">

[English](README.md) · [项目 Wiki](https://github.com/blueokanna/RustViewer/wiki/Home-ZH) · [发行版本](https://github.com/blueokanna/RustViewer/releases) · [Windows Actions](https://github.com/blueokanna/RustViewer/actions/workflows/windows.yml)

RustViewer 是一款采用 Rust 会话核心和 Flutter Material 3 Expressive 界面的远程桌面应用。默认原生构建优先使用绑定主机身份的 QUIC，局域网内也可回退到绑定同一身份的 TLS/TCP。直连无需会合、信令或中继服务器。会话工具包括键鼠控制、剪贴板共享、文件传输和聊天。终端、摄像头、屏幕采集和输入功能取决于平台与对端权限。

## 连接两台设备

1. 在受控端启用 **直连**。桌面端入口位于 **安全** 设置，Android 入口位于 **共享屏幕** 设置。启动受控服务或 Android 屏幕共享，放行入站 UDP 端口，默认为 `21118`。需要局域网 TCP 回退时，放行同号 TCP 端口。
2. 在 **分享** 菜单中，局域网连接选择 **分享局域网直连码**，公网连接选择 **分享公网直连码**。如需全程使用 IPv6，选择 **分享纯 IPv6 直连码**。两端都须具备 IPv6 连通性，受控端的路由器和防火墙须放行对应的 IPv6 入站 UDP 端口。[直连设置](wiki/Home-ZH.md)
3. 通过可信渠道发送 `RV2_…` 直连码。在控制端粘贴到 **远端直连码**，按受控端的密码和本机批准设置完成认证。直连码绑定受控端的 Ed25519 身份。局域网 TCP 回退及多地址直连码需要更新两端应用。

Windows、macOS、Linux 和 Android 支持两种会话角色。iOS 支持控制端，连接局域网时需要「本地网络」权限。直连须使用原生应用。公网直连需要一条可达受控端的 UDP 路径。分享公网直连码时可通过 PCP、NAT-PMP 或 UPnP IGD 申请短期 IPv4 UDP 映射。已有转发规则时，可选择「分享 UDP 转发地址」。[NAT 与 IPv6 排查](wiki/Home-ZH.md#排查-nat-与-ipv6)

已在 Android 17 ARM64 真机上通过 Wi-Fi 直连 Linux，完成密码认证并通过 QUIC 显示远端动态桌面。[真机测试和截图](wiki/native-sources.md#public-quic-invitations--公网-quic-直连码)

## 界面

浅色与深色主题采用 Material 3 色彩角色和 Expressive 控件形态。分享、上下文和会话工具栏菜单使用带内边距的状态层，首尾项使用外侧圆角。移动端导航、桌面主标签与设备筛选器的 Material Symbols Rounded 图标随选中进度插值改变填充、字重与颜色。会话工具栏控件对形状与图标状态应用动画。启动器使用 RustViewer 画笔标志，Android 同时提供自适应图标和主题图标。[Material 3 Expressive](https://m3.material.io/blog/building-with-m3-expressive) · [图标定义](flutter/lib/common/viewer_symbols.dart) · [Android 启动器资源](flutter/android/app/src/main/res)

桌面标题栏提供主页和设置导航。桌面设置使用 Material 导航抽屉，移动设置使用填充卡片和 Material 开关。聊天、文件路径导航、传输进度和通知也使用 Flutter Material 控件。设备管理提供最近会话和收藏，受控设备显示连接请求、权限和批准操作。

终端使用 `xterm`。摄像头扫码由 `qr_code_scanner` 提供，验证器二维码由 `qr` 编码并由 Flutter 绘制。矢量资源使用 `flutter_svg` 渲染，视口辅助库负责可见性检测和按索引滚动。

![Windows 深色主页，显示测试设备 ID 与连接输入框](res/screenshots/windows-home-zh-cn.png)

![Windows 深色设置与关于页，显示作者署名和许可证](res/screenshots/windows-about-zh-cn.png)

截图来自本机 Windows x64 Release 构建，使用未配置 ID 服务器的隔离测试配置。[桌面验证](wiki/native-sources.md#desktop-navigation-and-device-id--桌面导航与设备-id)

![Ubuntu Xvfb 环境中的 Linux 浅色主页](res/screenshots/linux-home-en.png)

Linux 截图来自 Ubuntu 24.04 WSL 1 的 Xvfb 显示环境，运行 x64 Release 应用。[QUIC 验证](wiki/native-sources.md#public-quic-invitations--公网-quic-直连码)

Aurora 在每个 Flutter isolate 内使用一个 ticker 调度活动弹簧，目标变化时延续当前位置和速度。导航指示器与图标选中状态共享进度，指示器根据标签的实测边界拉伸。移动页面保留状态并设有独立的重绘边界，由 Flutter 渲染层合成位移、缩放与透明度。对话框和菜单在渲染对象层更新透明度及变换。Aurora 遵循系统的减少动态效果设置，并在从右向左的界面中镜像有方向的过渡。[动效实现](flutter/lib/common/viewer_motion.dart) · [主题](flutter/lib/common/viewer_theme.dart)

归档的 Windows Profile 基准在宽 408 逻辑像素的视口中滚动包含 1,000 台设备的网格八次。Expressive 的帧构建耗时 P95 为 23.94–28.60 毫秒，slim 基线为 23.62–27.81 毫秒。加载网格后的进程常驻内存分别为 226–229 MB 和 215–222 MB。[原始测量与构建哈希](wiki/windows-measurements.json)

## 构建归档

Windows x64 QUIC 验证工件包含未签名 MSI、便携 EXE、`SHA256SUMS` 和 38 项文件核验报告。Linux x64 Release 包已在 Xvfb 中验证启动。Android 验证构建提供 ARM64、ARMv7 和 x86_64 的未签名 APK。[Windows 安装包](https://github.com/blueokanna/RustViewer/actions/runs/46674882833/artifacts/15504989816) · [Linux 应用包](https://github.com/blueokanna/RustViewer/actions/runs/46666726315/artifacts/15500427184) · [Android APK](https://github.com/blueokanna/RustViewer/actions/runs/46666726315#artifacts) · [构建验证](wiki/native-sources.md#public-quic-invitations--公网-quic-直连码)

macOS 12 及以上的验证应用采用临时签名。两种架构均在 macOS runner 上通过原生 QUIC 地址和会话认证测试，并加载包内 Rust 核心，执行 `--version` 后输出 `1.0.0`。[Apple Silicon 应用](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15510320236) · [Intel 应用](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15512392345)

iOS 15 ARM64 工件包含未签名的控制端应用。安装到 iPhone 或 iPad 需要 Apple 签名及描述文件。[iOS 应用工件](https://github.com/blueokanna/RustViewer/actions/runs/46673904300/artifacts/15506315618) · [iOS 构建说明](flutter/README.md)

`f2bdf1f` 的托管原生构建矩阵通过了 Linux、Android 和 Apple 平台的全部七项任务。[完整原生构建](https://github.com/blueokanna/RustViewer/actions/runs/46873550906)

GitHub 发行版 `v1.0.0+70` 包含未签名的 Windows x64 MSI、便携 EXE、`SHA256SUMS` 和验证报告。两种包均使用软件编解码，包含 `f2bdf1f` 的同一套 Release 文件。自动发现公网地址、多地址直连码和局域网 TCP 回退需要更新的构建。[发行资产](https://github.com/blueokanna/RustViewer/releases/tag/v1.0.0%2B70) · [托管构建](https://github.com/blueokanna/RustViewer/actions/runs/46873550958)

Windows x64 工具栏版的本地归档为 `1.0.0+68-direct-quic-toolbar-edges-360c1478`，包含未签名 MSI、便携版、源码快照和验证日志。早期 Windows 包及 Android ARM64、ARMv7、x86_64 APK 有各自的记录。[Windows 工具栏版](wiki/native-sources.md#shared-menus-and-remote-display-toolbar--共享菜单与远程显示工具栏) · [历史归档](wiki/native-sources.md#archived-packages--归档安装包)

## 原生依赖

RustViewer 使用 `tzcraft 0.1.2` 处理日历时间，用 `Instant` 测量耗时，并用 Tokio 执行异步超时。[时钟实现](libs/hbb_common/src/clock.rs)

`libp2p 0.57.1` 承载绑定对端身份的 QUIC v1 和局域网 TLS/TCP 会话。配置自建 DNS 服务器后，`recurse-x 0.2.6` 解析 TCP 直连域名。Courierust 处理直连 HTTP API 请求和会话代理的 HTTP CONNECT 报文。`ureq` 负责使用平台证书验证的 HTTPS、经代理发送的 API 请求，以及有界的录制文件上传。UPnP IGD 使用 `igd-next`，其依赖将 `hyper`、`hyper-util` 和 `h2` 加入锁文件。共享 WebSocket 栈使用 Tungstenite，支持在连接期间调整接收限额。[直连传输](libs/peer-address/src/direct.rs) · [DNS 解析](libs/peer-address/src/dns.rs) · [HTTP 客户端](src/hbbs_http/http_client.rs) · [会话代理](libs/hbb_common/src/proxy.rs) · [网关映射](src/peer_direct/gateway.rs) · [WebSocket 传输](libs/hbb_common/src/websocket.rs)

归档的 Windows 回环 HTTP 对照通过生产 FFI 对两份 MSI 核心各运行两轮，每轮执行 64 次请求，每次返回 16 KiB。请求延迟 P95 在 `021ca8df…d986` 构建上为 18.12–22.81 毫秒，在 slim 构建上为 16.03–23.32 毫秒。[原始测量与构建哈希](wiki/windows-measurements.json)

工作区使用本地源码快照实现平台和协议集成，包括 WebRTC 会话使用的 ICE 与 SCTP 扩展。Cargo 锁文件保留 `cidre` 和 `x11` 的独立 Git 修订。可选的 `hwcodec` 和 `vram` 构建使用本地编解码组件快照，其再分发许可尚待确认。[依赖来源](wiki/native-sources.md#current-source-layout) · [Cargo 锁文件](Cargo.lock)

## 构建 Windows x64 客户端

GitHub Actions 构建 Windows x64 Release，运行 Rust 和 Flutter 测试，并逐文件核对 MSI 与便携版载荷。`main` 上同一提交的 Linux、Android 和 Apple 构建矩阵通过后，运行 **Windows x64** 并启用 **Publish the verified main build to GitHub Releases**。填写 **Successful Windows x64 run ID for this commit** 即可复用已验证的安装包。工作流按 `flutter/pubspec.yaml` 的版本生成标签，发布未签名的 Windows 安装包、验证报告和 `SHA256SUMS`。[构建记录](https://github.com/blueokanna/RustViewer/actions) · [工作流](.github/workflows/windows.yml) · [发行版](https://github.com/blueokanna/RustViewer/releases)

需要 Flutter 3.47.9、Rust MSVC 工具链（工作区声明的版本为 Rust 1.95）、含 C++ 桌面开发工作负载及 Windows SDK 的 Visual Studio、Python 3、Git、Ninja 和 LLVM。将 `VCPKG_ROOT` 指向已初始化的 vcpkg 目录，将 `LIBCLANG_PATH` 指向包含 `libclang.dll` 的目录。在 x64 Visual Studio 开发者 PowerShell 中，从项目根目录执行以下命令，构建使用软件编解码的客户端。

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

运行 `flutter/build/windows/x64/runner/Debug/rustviewer.exe` 时，需保留同目录下的 DLL 和 `data` 目录。使用 `--release` 可构建 `runner/Release` 发行包。Windows Flutter 构建会编译 Rust 核心与虚拟显示库。Android 使用单独的原生编译与打包步骤。[Android 构建说明](flutter/README.md#f-droid-android-builds)

多平台工作流配置了 Linux x64 应用包、支持 macOS 12 及以上的 Intel 和 Apple 芯片应用、支持 iOS 15 及以上的未签名 ARM64 应用，以及未签名的 Android ARM64、ARMv7 和 x86_64 APK。iOS 应用需要 Apple 签名及描述文件才能安装到真机。[多平台构建工作流](.github/workflows/native-platforms.yml) · [Flutter 构建说明](flutter/README.md)

## 验证

在项目根目录运行锁定依赖的 Rust 库测试。生成桥接代码并解析 Flutter 依赖后，在 `flutter/` 目录中执行静态分析和测试。

```text
cargo test --locked -p rustviewer -p hbb_common -p rustviewer-address --lib -- --test-threads=1
cargo test --locked -p rustviewer-portable-packer
cargo test --locked -p base -p clipboard --lib -- --test-threads=1
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test
flutter test --no-pub
flutter test --no-pub test/native_http_concurrency_test.dart
```

配置测试共享文件，因此 Rust 库测试采用串行执行。将 `RUSTVIEWER_TEST_CORE` 设为本次构建的原生库绝对路径，即可执行依赖 Rust 核心的 Flutter 测试。动效测试覆盖两种文字方向下的指示器几何、图标插值、页面重绘隔离、菜单与对话框过渡中断、减少动态效果以及 ticker 清理。

使用 Cargo 锁 `360c1478…756b` 的 Windows x64 测试拒绝了错误的主机身份和密码，并在同一台机器上经主机的 LAN 地址完成 QUIC 认证，解码 1920 × 1080 的 VP8 画面。客户端通过本地 TCP DNS 夹具完成 A 和 AAAA 查询，再抵达 TCP 登录入口。另一项回环测试以仅中继的 ICE 策略，通过已认证的本地 TURN 夹具传输了 WebRTC 数据。Windows x64 Rust 套件通过 511 项测试，另有 5 项忽略。后续共享菜单和工具栏版分别使用从各自 MSI 解出的核心通过 119 项 Flutter 测试。[构建验证](wiki/native-sources.md#build-verification--构建验证)

使用 Cargo 锁 `021ca8df…d986`，Windows x64 Rust 套件通过 506 项测试，另有 6 项忽略。Flutter 套件通过 115 项测试。独立 FFI 测试验证了 HTTP 并发响应。Flutter 静态分析报告 0 条错误、19 条警告和 273 条提示。从 Windows Release MSI 解出的应用通过本机 TCP 直连、强制中继、自动回退到中继及错误密码拒绝四项验证，三条通过认证的路径均显示了 VP8 画面。

归档的 Android ARM64、ARMv7 和 x86_64 未签名 Release APK 均通过打包对齐和原生导入检查。ARMv7 的本地测试签名副本在 API 24 上完成安装及原生核心初始化，并通过「连接 → 设置 → 连接」导航验证。同一锁文件构建的 Windows MSI 原生核心通过 TCP 直连解出了投屏的两种 VP8 标记。[构建验证](wiki/native-sources.md#build-verification--构建验证)

Linux x86_64 Release 核心使用 `linux-pkg-config,flutter` 和 Ubuntu 24.04 系统库通过锁定离线交叉构建。Ubuntu 来宾通过原生入口验证了 `--version`。同一份核心在 Xvfb 和 Weston 上均注册了 Ayatana 托盘，菜单和图标像素符合预期。独立探针通过更新后的 `libxdo` 加载器读取了 Xvfb 的指针坐标。[Linux 验证](wiki/native-sources.md#build-verification--构建验证)

## 许可证

RustViewer 采用 GNU Affero 通用公共许可证第 3 版。项目包含源自 RustDesk 的代码，并保留上游版权和第三方声明。[项目许可证](LICENCE) · [依赖许可声明](flutter/assets/licenses/native-dependency-notices.txt)
