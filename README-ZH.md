# RustViewer

<img src="res/rustviewer-mark.svg" width="88" height="88" alt="RustViewer 画笔标志">

[English](README.md) · [项目 Wiki](wiki/Home-ZH.md) · [发行版本](https://github.com/blueokanna/RustViewer/releases)

RustViewer 是一款采用 Rust 会话核心和 Flutter 界面的远程桌面应用。它支持通过会合服务器按设备 ID 连接、直连失败后自动回退到中继，以及在网络可达时通过 TCP 地址直连。会话工具包括键鼠控制、剪贴板共享、文件传输和聊天。终端、摄像头、屏幕采集和输入功能取决于平台与对端权限。

## 连接两台设备

1. 使用设备 ID 连接时，在两台设备的 **ID/中继服务器** 设置中填写会合服务器地址及公钥。输入远端设备 ID 或导入 `RV1:` 邀请，再完成认证。可通过连接菜单中的 **通过中继连接** 主动请求中继。
2. 使用 TCP 地址直连时，先在受控设备上启用 **直接 IP 访问**，再输入其可达的主机地址和端口，或使用 `/ip4/192.0.2.10/tcp/21118` 形式的 TCP Multiaddr。请将示例地址和端口替换为受控设备的实际值。

源码构建的会合服务器默认值为空。发行方可在编译核心时设置 `RUSTVIEWER_RENDEZVOUS_SERVER` 和 `RUSTVIEWER_RENDEZVOUS_KEY`，并可通过 `RUSTVIEWER_PUBLIC_SERVICE_DOMAIN` 指定参与 API 路由判断的公共服务域名。[服务器配置](wiki/Home-ZH.md)

## 界面

浅色与深色主题采用 Material 3 色彩角色和 Expressive 控件形态。移动端导航和桌面会话工具栏的 Material Symbols Rounded 图标随选中进度改变填充和字重。启动器使用 RustViewer 画笔标志，Android 支持自适应图标和主题图标。

Aurora 在每个 Flutter isolate 内通过一个 ticker 调度活动弹簧。桌面页面与标签指示器共享进度。移动端保留已访问页面的状态，隔离页面重绘，并对进出页面应用位移和淡入淡出。对话框在入场期间可反向退场，关闭时释放焦点并停止接收输入。Aurora 遵循系统的减少动态效果设置，并在从右向左的界面中镜像有方向的过渡。这些效果在 Flutter 渲染管线中运行。[动效实现](flutter/lib/common/viewer_motion.dart) · [主题](flutter/lib/common/viewer_theme.dart)

## 构建归档

本地 Material 3 Expressive `1.0.0+68` 协议归档包含 Windows x64 MSI、便携版及 Android ARM64、ARMv7、x86_64 未签名 APK。归档记录 SHA-256、各平台验收结果及历史构建链接，其中包括 `1.5.0+68`。[归档安装包](wiki/native-sources.md#archived-packages--归档安装包) · [Windows 原始测量](wiki/windows-measurements.json)

## 原生依赖

Courierust 处理直连 HTTP API 请求，并为会话代理提供 HTTP CONNECT 报文处理。`ureq` 负责使用平台证书验证的 HTTPS 与代理 API 请求，以及流式录制文件上传和下载。Windows x64、Linux x64、两种 macOS 桌面架构、iOS ARM64 和三种 Android ABI 的锁定默认运行时依赖树均不含 `reqwest`、`hyper`、`hyper-util` 或 `h2`。地址解析使用 `libp2p` 的 Multiaddr 类型。

工作区包含带平台或协议补丁的固定版本源码快照。Cargo 锁文件仍保留 `cidre` 和 `x11` 的独立 Git 修订。可选的 `hwcodec` 和 `vram` 构建使用本地编解码组件快照，其再分发许可尚待确认。[依赖来源](wiki/native-sources.md#current-source-layout) · [Cargo 锁文件](Cargo.lock)

## 构建 Windows x64 客户端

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

## 验证

在项目根目录运行锁定依赖的 Rust 库测试。生成桥接代码并解析 Flutter 依赖后，在 `flutter/` 目录中执行静态分析和测试。

```text
cargo test --locked -p rustviewer -p hbb_common -p rustviewer-address --lib -- --test-threads=1
cargo test --locked -p rustviewer-portable-packer
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test
flutter test --no-pub
```

配置测试共享文件，因此 Rust 库测试采用串行执行。将 `RUSTVIEWER_TEST_CORE` 设为本次构建的原生库绝对路径，即可执行依赖 Rust 核心的 Flutter 测试。动效测试覆盖双向布局中的不等宽标签、移动端导航和对话框入场中途反向、同标签对话框替换、减少动态效果以及 ticker 清理。[本轮构建结果](wiki/native-sources.md#current-build-verification--本轮构建验证) · [验证历史与归档安装包](wiki/native-sources.md)

## 许可证

RustViewer 采用 GNU Affero 通用公共许可证第 3 版。项目包含源自 RustDesk 的代码，并保留上游版权和第三方声明。[项目许可证](LICENCE) · [依赖许可声明](flutter/assets/licenses/native-dependency-notices.txt)
