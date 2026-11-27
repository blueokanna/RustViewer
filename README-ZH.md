# RustViewer

<img src="res/rustviewer-mark.svg" width="88" height="88" alt="RustViewer 画笔标志">

[English](README.md) · [RustViewer 使用指南](wiki/Home-ZH.md)

RustViewer 是远程桌面客户端。Rust 核心负责设备发现、认证、画面采集、远程输入和文件传输。Flutter 桌面工作区将本机凭据、连接输入框和设备库放在同一页。明暗主题共用 Material 3 形状，界面使用 `flutter/assets/fonts` 中的 Google Sans 和 HarmonyOS Sans SC。页面和指示器跟随 Flutter 帧调度，并支持系统的减少动效设置。

本次 HTTP 与 JSON 迁移沿用 **1.0.0+68**。下文保留迁移前 **1.0.0+68** 和 **1.5.0+68** 的下载与实测数据。

## 时间迁移构建 1.0.0+68

| 安装包 | SHA-256 |
| --- | --- |
| [Windows x64 r13 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r13/rustviewer-1.0.0-portable.exe) | `cfd0fc2419228a05673b9b0366b885597acf4f4ebdf37c4b5550e9025bca1762` |
| [Windows x64 r13 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r13/rustviewer-1.0.0-x64.msi) | `378e912b1aa6f2e40d8a2307d9a35905fb93452c7f5d2f4e341751f434afb38b` |
| [Windows x64 r12 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r12/rustviewer-1.0.0-portable.exe) | `267c351e56e2890cee55f299ffb2070a388289a149499be7cf7a61cda6f292e5` |
| [Windows x64 r12 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r12/rustviewer-1.0.0-x64.msi) | `0f6a024e1eb950f13995726151e5ab4e66efd8b699697050ecc343db73c59a17` |
| [Windows x64 r8 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r8/rustviewer-1.0.0-portable.exe) | `930a8dce4741bdc35cbda4014d5b89a8d9eef82b34c00d172b6db4269125eeb7` |
| [Windows x64 r8 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r8/rustviewer-1.0.0-x64.msi) | `5d9c3d964ad6e44a6d604d740c504388bb9cc960cc4ca4664e71953f86be56fe` |
| [Windows x64 r7 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r7/rustviewer-1.0.0-portable.exe) | `52d9af2d1c6cb2e9e05b28e538555f80b1abcce7a43e7e7a5768db6b5d678bf6` |
| [Windows x64 r7 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r7/rustviewer-1.0.0-x64.msi) | `658a149e07cf9386ff0190b5d5430787cfe119dce044ccace48ec5d18771fbcc` |
| [Windows x64 r6 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r6/rustviewer-1.0.0-portable.exe) | `c5936ed13bd6c9a70e2a1ab5997ce06a4ef94b2b5c836d147c67971cb462c7cd` |
| [Windows x64 r6 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r6/rustviewer-1.0.0-x64.msi) | `9030acf168d2258e5c71f2554f3361bd5f7f66916bf232029030ad0f314863ec` |
| [Windows x64 r5 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r5/rustviewer-1.0.0-portable.exe) | `a318a27e591936334aede2757539a5374aea6acddec2d65e9a9c204ff894d1d6` |
| [Windows x64 r5 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r5/rustviewer-1.0.0-x64.msi) | `d43f3e765dfa8d110d86576009e41f1ca763c5762014d364a375dcc58e9eb0d2` |
| [Android ARM64 r5 未签名 Release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-tzcraft-r5/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `e9a4ab5473ba50ce96b271a38c38a31d888abe6b5a2c97ae2c06d3519b9d4939` |
| [Windows x64 r4 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r4/rustviewer-1.0.0-portable.exe) | `6be525e163b7ed74ea0624e966c2a44535f4b7e23bba5dd8542095b5d193b48e` |
| [Windows x64 r4 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r4/rustviewer-1.0.0-x64.msi) | `42966786bae85100dc49810b7ad008693086918b9aabf69cd881e5d84b769589` |
| [Windows x64 r3 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r3/rustviewer-1.0.0-portable.exe) | `40c9aa9d8bf24023afc37435a83bedf2f7bf1124767210a5ef0a223dd775bf33` |
| [Windows x64 r3 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r3/rustviewer-1.0.0-x64.msi) | `622f58a17946153f974c98225c6a0b5b47758ec0e308e4fc8663ab41841736d7` |
| [Windows x64 r2 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft-r2/rustviewer-1.0.0-portable.exe) | `f360ae76661198d0010a51d3b455f1d1a2524b7252f25062b63df2dcc85e2fd6` |
| [Windows x64 r2 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft-r2/rustviewer-1.0.0-x64.msi) | `731d651cec146bd1317a320a39c9a960467fff84e02a3b6634fdd0518a2faac9` |
| [Android ARM64 r3 未签名 Release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-tzcraft-r3/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `4813954ebce7aa4badfaa48e6bcc8b238ac991d2812c19a2690e02b3f70dde63` |

Windows r2 至 r5 的两个发行包分别与各自 Release 打包目录的 97 个文件逐项匹配。各版 MSI 解包客户端连接同机独立受控端，均通过直连、强制中继、自动回退和错误密码拒绝，中继配对分别增加 0、1、1、0。四版均通过 106 项 Flutter 测试，以及 HTTPS、代理和超时检查。r4 和 r5 的 9 个画笔图标图像和 4 份内置字体也逐项匹配。r5 复用 r4 原生 DLL，并接入 `app_links 7.2.2`。[构建来源](wiki/native-sources.md)

r6 便携 EXE 和 MSI 分别与 96 个 Release 打包文件逐项匹配。MSI 解包客户端通过同样四项同机路由回归。冷启动 URI、运行中 URI 和运行中 `--connect` 均通过认证，每次调用建立一条 TCP 连接。9 个画笔图标图像和 4 份内置字体均与源素材匹配。发行包中的 Rust DLL 跑完了 107 项 Flutter 测试，并通过 HTTPS、代理和超时检查。[构建来源](wiki/native-sources.md)

Android r3 和 r5 通过包元数据、字体、启动图标及 16 KiB ZIP 和 ELF 对齐检查。r3 的本地签名副本在专用 API 27 ARM64 模拟器显示连接、聊天、共享屏幕和设置四个页签。r5 冷启动和运行中深链接均完成认证，并显示 Windows 对端的聊天回复及 Android 软键盘。独立探针运行了同一 Opus 封装，覆盖 16 和 48 kHz、单声道和双声道，以及丢包补偿。Android 实际音频采集和播放待验收。[构建来源](wiki/native-sources.md)

| Windows 同输入实测 | `1.0.0+68-slim` | `1.0.0+68-tzcraft-r3` |
| --- | ---: | ---: |
| 1,000 台设备，帧构建 P95 / 滚动后 RSS 增量 | 19.95–24.64 ms / 28.40–29.18 MiB | 22.17–22.88 ms / 25.75–29.41 MiB |
| 本地传输 128 MiB，耗时 / 峰值工作集 | 577–597 ms / 5.21–5.95 MiB | 622–638 ms / 5.30 MiB |
| 64 次回环 GET，总耗时 / 采样最大 RSS | 268–446 ms / 246.51–247.01 MiB | 415–554 ms / 247.23–247.95 MiB |

每项每版两轮。设备列表和 HTTP 测试加载归档原生库，设备列表使用同一 Flutter Profile 快照和引擎。本地传输探针调用生产 `TransferJob`，每轮验证了 128 个目标文件的哈希。[逐轮数据及二进制哈希](wiki/windows-measurements.json)

Windows r7 沿用 r6 的 Flutter 构建产物，打包重新编译的 Rust DLL 和虚拟显示 DLL。两个包都通过了 96 个文件的逐项 SHA-256 校验。MSI 解包客户端通过四种本机路由用例和三种深链接调用。r7 Rust DLL 通过了 107 项 Flutter 测试，以及 HTTPS、代理和超时检查。[构建来源](wiki/native-sources.md)

Windows r8 重建了接入原生屏幕查询的 Flutter runner，并打包新的 Rust 配置编解码实现。两个发行包均与 96 个打包文件逐项匹配 SHA-256。MSI 解包客户端通过四种本机路由用例和三种深链接调用。Release 探针在一块活动显示器上验证了主窗口和子窗口的屏幕查询。[构建来源](wiki/native-sources.md)

| Windows 同输入实测 | `1.0.0+68-slim` | `1.0.0+68-tzcraft-r8` |
| --- | --- | --- |
| 千设备列表，帧构建 P95 和滚动后 RSS | 20.60–33.66 ms，230.86–232.87 MiB | 17.90–34.60 ms，233.59–236.38 MiB |
| 64 次回环 GET，总耗时和 RSS 采样峰值 | 71.38–72.47 ms，239.21–239.92 MiB | 66.67–67.36 ms，240.09–240.34 MiB |
| 128 MiB 下载，总耗时和客户端 RSS 采样峰值 | 10.49–11.00 s，246.95–248.97 MiB | 11.14–11.26 s，245.79–246.80 MiB |
| 128 MiB 上传，总耗时和客户端 RSS 采样峰值 | 13.74–15.57 s，246.05–246.90 MiB | 10.96–13.05 s，249.42–252.34 MiB |

r8 对比中，每个归档 Release 核心、每项负载各跑两轮。设备列表共用同一 Flutter Profile 构建，网络和传输探针通过 Dart FFI 加载各版核心。测试期间同一宿主正在交叉编译 Linux，模拟器也在运行。[逐轮数据及二进制哈希](wiki/windows-measurements.json)

| Windows 同输入实测 | `1.0.0+68-slim` | `1.0.0+68-tzcraft-r7` |
| --- | ---: | ---: |
| 1,000 台设备，帧构建 P95 / 滚动后 RSS 增量 | 21.60–31.76 ms / 24.33–36.57 MiB | 28.67–35.15 ms / 17.04–27.62 MiB |
| 本地传输 128 MiB，耗时 / 峰值工作集 | 0.77–13.57 s / 5.26–5.88 MiB | 0.78–3.49 s / 5.30–6.75 MiB |
| 回环会话下载 128 MiB，耗时 / 客户端采样最大 RSS | 10.76–10.84 s / 249.08–250.55 MiB | 10.61–10.75 s / 251.26–252.97 MiB |
| 回环会话上传 128 MiB，耗时 / 客户端采样最大 RSS | 15.84–15.95 s / 247.91–252.54 MiB | 15.42–17.08 s / 250.77–251.32 MiB |
| 64 次回环 GET，总耗时 / 采样最大 RSS | 125–386 ms / 246.57–248.89 MiB | 160–184 ms / 246.65–248.34 MiB |

r7 设备列表对比使用同一 Flutter Profile 构建。传输复测沿用 r3 的生产代码探针，两版探针的首轮传输都明显慢于第二轮。测量期间同机运行了 MSI 打包和 Android 模拟器。[逐轮数据及二进制哈希](wiki/windows-measurements.json)

回环会话使用同一 Dart FFI 驱动加载两版归档 DLL。每种传输方向各自使用同一个本地对端。四轮上传和四轮下载均通过 128 个文件的相对路径、大小、SHA-256 和秒级修改时间校验。[逐轮传输结果](wiki/windows-measurements.json)

### 首版时间迁移归档

| 安装包 | SHA-256 |
| --- | --- |
| [Windows x64 便携 EXE](flutter/build/windows/x64/1.0.0+68-tzcraft/rustviewer-1.0.0-portable.exe) | `07ee490dd8653f00a92881f98a9b77a170d26a23642a4bd9f614a19d702a1a7f` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-tzcraft/rustviewer-1.0.0-x64.msi) | `e7b92b13a83999f0becd9138db3d07f3d56029a673bd70749f789846b1f743f8` |
| [Android ARM64 未签名 Release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-tzcraft/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `d284099d52315b3a909ab25aef561aad9ccf6e15716a5acf03b9d9dfd78b6e6d` |

`tzcraft 0.1.2` 用于本地时间戳、构建时间、日志和录制文件名的日历转换与格式化。Windows MSI 实测通过直连、强制中继和自动回退，并拒绝错误密码。两个 Windows 包均包含实测原生库。Android 安装包沿用 `com.blue.rustviewer`、版本号 68 和版本名称 1.0.0。[依赖来源](wiki/native-sources.md) · [性能测量记录](wiki/windows-measurements.json)

## 依赖精简构建 1.0.0+68

| 安装包 | SHA-256 |
| --- | --- |
| [Windows x64 便携 EXE](flutter/build/windows/x64/1.0.0+68-slim/rustviewer-1.0.0-portable.exe) | `fb50dc8ee6c474b76f4636d74ff5e09ef29eb515c17efc3f0088134fd3a46534` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-slim/rustviewer-1.0.0-x64.msi) | `1005fb9c5f4792c7326c38427825940e68e1a095b925ea2b0f8adeb7337b3b7f` |
| [Android ARM64 未签名 Release APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-slim/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `a2e86412c7e40be12fe77bbf224921d94f8fd3093b5b39c1d115557c3863edaa` |

跨平台 Cargo 锁文件从 1,168 个包减至 1,146 个。其中来自 RustDesk Git 仓库的依赖从 27 个仓库的 48 个包减至 21 个仓库的 41 个包。Windows x64 默认普通依赖树从 568 个包减至 565 个，均含根包。项目仍使用 `libs/hbb_common` 等源自 RustDesk 的本地代码，并按 AGPLv3 分发。Flutter 锁文件另列有 8 个 `rustdesk-org` Git 包。[依赖来源清单](wiki/native-sources.md) · [随包许可文本](flutter/assets/licenses/native-dependency-notices.txt) · [项目许可证](LICENCE)

四项依赖改用独立上游发行版。`machine-uid 0.6.0`、`fuser 0.16.0` 使用 MIT，`pulsectl-rs 0.3.2` 使用 GPL-3.0-or-later，`webm 2.2.1` 和 `webm-sys 2.2.1` 使用 MPL-2.0。Windows 测试机上，新旧实现读取的机器 ID 逐字节相同。FFmpeg 解码了 VP8、VP9、AV1 三段录像，每段三帧的时间戳和像素校验值均匹配输入。Linux PulseAudio 适配代码已通过目标平台类型检查，PulseAudio 和 FUSE 的 Linux 原生运行待验证。

客户端优先采用已就绪的直连，首条中继可用时开始计算直连宽限期。局域网发现每轮读取一次网卡列表，使用 Tokio UDP 收取响应，沿用 IPv4 `ping`/`pong` 协议。Windows Release 核心通过 104 项 Flutter 测试。两个 Windows 包各解出 97 个文件，与已验证的 Release 打包目录逐项匹配。MSI 客户端连接同机独立受控端时，自动直连、强制中继、自动回退分别新增 0、1、1 条中继配对，错误密码被拒绝。独立 NAT 环境的穿透表现待测。

Android APK 的 Flutter 和 Rust 核心均为 Release，版本码为 68，包名为 `com.blue.rustviewer`，四个 ARM64 原生库均满足 16 KiB ZIP 和 ELF 对齐。本地签名副本在 API 27 ARM64 模拟器上显示了 Flutter 导航界面。另一个测试应用链接了生产 `SessionWakeLock` 实现。Android 电源服务在获取后报告了部分唤醒锁，同一进程释放后该锁消失。真机电耗及休眠周期待测。

| Windows 同输入实测 | 上一版 native 归档 | 本次依赖精简构建 |
| --- | --- | --- |
| 1,000 台设备，帧构建 / 光栅 P95 | 17.73–25.05 / 3.58–4.42 ms | 17.80–21.34 / 3.76–4.03 ms |
| 设备列表从空列表到滚动后的 RSS 增量 | 27.55–27.83 MiB | 25.75–39.23 MiB |
| 本地传输 128 MiB，耗时 / 峰值工作集 | 700–731 ms / 5.21–5.71 MiB | 622–648 ms / 5.35–6.26 MiB |
| 64 次回环 GET，总耗时 / 采样最大 RSS | 335–537 ms / 237.20–243.61 MiB | 229–404 ms / 243.16–244.77 MiB |

每项均按旧、新、新、旧运行，每版两轮。两版使用相同的 Flutter 测试快照和 HTTP 绑定。文件传输每轮均校验了 128 个目标文件。Release DLL 缩小 1,024 字节。计入随包许可文本后，便携 EXE 增加 20,992 字节，MSI 增加 20,654 字节。[逐轮数据及哈希](wiki/windows-measurements.json)

## HTTP 与 JSON 迁移

原生 API 使用 `courierust 1.1.3` 处理无代理明文 HTTP，使用 `ureq 3.5.2` 处理 HTTPS、代理和流式请求。HTTPS 使用操作系统的证书验证器。账户、心跳、更新及下载状态使用 `nextjson 0.1.5`。设备邀请使用 `rustbinary 0.1.10`，DNS 名称由 `recurse-x 0.2.6` 校验，TCP Multiaddr 由 `libp2p 0.57.1` 解析。Windows x64 原生归档的默认普通依赖树去重后为 568 个包，含 `rustviewer` 根包。文件传输归档为 570 个，迁移前为 606 个。

文件下载通过 32 KiB 缓冲写入目标目录中的临时文件，接收完整响应后替换目标。录像每块最多上传 1 MiB。文件传输 IPC 沿用 JSON 消息头与独立二进制数据帧。回归测试读取了旧格式文件传输消息，以及含已保存选项的 TOML 配置。

分发者可在编译核心前，将 `RUSTVIEWER_RELEASE_REPOSITORY` 设为 GitHub 的 `所有者/仓库名`。未配置的构建会跳过线上更新发现。发行标签支持 `v` 前缀和构建元数据。例如标签 `v1.0.1+69` 对应的 Windows x64 文件名为 `rustviewer-1.0.1-portable.exe` 和 `rustviewer-1.0.1-x64.msi`。

Windows 迁移构建通过 47 项核心专项测试、4 项地址测试及 10 项便携包测试，覆盖旧登录令牌和账户字段、TOTP、重定向、下载替换、上传偏移、IPC 及会话选路。将 `RUSTVIEWER_TEST_CORE` 指向 Release DLL 后，104 项 Flutter 测试全部通过。经 `HttpService` 对同一 URL 发出两个并发请求，让第二个先返回，两个调用方都收到了各自的状态码和 UTF-8 正文。Dart 对 `lib` 和 `test` 的分析报告了 0 个错误、15 个警告。Release 核心成功访问受信 HTTPS 资源，拒绝了本机自签证书，发送了配置的 CONNECT 凭据，将代理认证失败返回调用方，并在 12,026 毫秒后结束了无响应的请求。

工作区 11 个包均已移除 `reqwest`、`serde`、`serde_json` 和 `serde_derive` 的直接依赖，包括构建和开发依赖。`Cargo.lock` 中已无 `reqwest`。`multiaddr`、WebRTC 等上游库仍传递引入 Serde。IPC 沿用 `t` 和 `c` 字段。共享配置通过 `nextjson` 类型适配和 TOML 解析器读写，保存成功后原子替换原文件。匹配的旧 `.digest` 和 `.download` 文件可以续传。

### Windows x64 原生归档 1.0.0+68

| 安装包 | SHA-256 |
| --- | --- |
| [便携 EXE](flutter/build/windows/x64/1.0.0+68-native/rustviewer-1.0.0-portable.exe) | `42893f92ff41ea2e3ca76d2e43b62670a865ed5a32004a7f8208662bb384b821` |
| [MSI](flutter/build/windows/x64/1.0.0+68-native/rustviewer-1.0.0-x64.msi) | `842635572a2bdf0e66f4f0e3456e6c57a1aa07df66bb5051880183ff46af0c5b` |

此版更新了原生日志文件名和虚拟显示驱动报错。两个包各解出相同的 96 个文件，115 个 MSI 组件标识与上一包一致。MSI 客户端在同机独立受控端通过自动直连、强制中继和自动回退认证，三次分别新增 0、1、1 条中继配对，错误密码被拒绝。Release 核心 `0751db17bec5509009e3e94f311dbfc9aae956373557a1f7da141036e52020bb` 通过 104 项 Flutter 测试，并通过受信 HTTPS、自签证书拒绝、CONNECT 凭据和代理拒绝检查，无响应请求在 12,066 ms 后结束。

| Windows 同输入实测 | 迁移前 1.0.0+68 | 原生归档 |
| --- | --- | --- |
| 1,000 台设备，构建 / 光栅 P95 | 30.64–47.51 / 4.27–8.11 ms | 25.45–31.11 / 3.87–4.09 ms |
| 设备列表从空列表到滚动后的 RSS 增量 | 10.91–21.50 MiB | 29.28–29.80 MiB |
| 本地传输 128 MiB，耗时 / 峰值工作集 | 555–565 ms / 5.15 MiB | 587–598 ms / 5.27 MiB |
| 64 次回环 GET，总耗时 / 采样最大 RSS | 6.901–6.929 s / 244.05–247.34 MiB | 0.230–0.418 s / 243.45–243.88 MiB |

每项均按旧、新、新、旧运行，每版两轮。网格对比期间，同机还有构建和模拟器作业。新版两次滚动后的内存增量均较高。独立文件传输探针调用生产 `TransferJob`，每轮都校验了全部目标文件。HTTP 旧绑定每 100 ms 查询一次完成状态。[逐轮数据与构建哈希](wiki/windows-measurements.json)

### Android ARM64 发行构建 1.0.0+68

| 安装包 | SHA-256 |
| --- | --- |
| [未签名发行 APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-release/rustviewer-1.0.0-arm64-v8a-unsigned.apk) | `69f309ffff4a82838bba35033916286de00c65f55db41ba1f64e161f86a97571` |

此包供发行方签名。清单中的包名为 `com.blue.rustviewer`，版本码为 `68`，最低 API 为 24，仅包含 ARM64。Flutter 和 Rust 均使用 Release 模式构建。去除符号后的 Rust 核心 SHA-256 为 `5e233b81d3659fc28c4f42144368075db52aec2091ec5e483ee0202461279cb3`。4 个原生库的 ZIP 条目和 ELF 加载段均满足 16 KiB 对齐，4 份字体和 15 张启动图标均与源素材匹配。

本地签名副本已在 API 27 ARM64 模拟器上启动。使用相同 Rust 核心的探针两轮均取得了预期的回环 HTTP 正文。每轮首次无代理访问 Maven Central 和首次访问本地自签端点均超时。再次访问自签端点分别在 69 和 55 ms 后返回 `UnknownIssuer`。经 CONNECT 代理，两轮均取得 HTTP 200 及预期的 Maven 正文，耗时 7,071 和 5,815 ms。第二轮清除代理后，两次直连也取得 200 和预期正文，耗时 5,355 和 5,374 ms。

此包在 Windows 上使用默认 Flutter 功能交叉编译。启用可选 `hwcodec` 时，上游构建脚本为 Android 目标选取了 Windows Direct3D 代码，未能编译。Linux F-Droid 整体构建待验证。[F-Droid 构建命令](flutter/README.md#f-droid-android-builds)

### Windows 品牌归档 1.0.0+68

| 安装包 | SHA-256 |
| --- | --- |
| [便携 EXE](flutter/build/windows/x64/1.0.0+68-brand/rustviewer-1.0.0-portable.exe) | `a7bdda90a350f51f94ba632e1e45dfb1a999e86f4cf3c15b0dd3ebe4150df578` |
| [MSI](flutter/build/windows/x64/1.0.0+68-brand/rustviewer-1.0.0-x64.msi) | `4616b2c71533dcc1ae31d2824ad101cebfcff30b0922d577e482cd6eefc2787b` |

两个包均包含同一组 96 个客户端文件。MSI 客户端连接同机独立受控端时，自动直连、强制中继、回退中继分别新增 0、1、1 条中继配对，错误密码未获授权。Release 核心 `ea538bb65b919ae824b50f3eddce8b8f4d27c335ea242a47c3027b933eee9aa7` 通过 104 项 Flutter 测试，并通过受信 HTTPS、自签证书拒绝、CONNECT 凭据、代理拒绝和无响应请求超时（12,010 ms）检查。Android 测试包见下方配置与 IPC 构建。

| Windows 同输入实测 | 迁移前 1.0.0+68 | 品牌归档 |
| --- | --- | --- |
| 1,000 台设备，构建 / 光栅 P95 | 17.71–22.17 / 3.15–3.40 ms | 22.55–24.06 / 3.29–4.00 ms |
| 设备列表从空列表到滚动后的 RSS 增量 | 25.41–25.82 MiB | 18.91–28.04 MiB |
| 本地传输 128 MiB，耗时 / 峰值工作集 | 592–699 ms / 5.15 MiB | 684–775 ms / 5.27 MiB |
| 64 次回环 GET，总耗时 / 采样最大 RSS | 6.901–6.902 s / 245.91–246.79 MiB | 0.065–0.235 s / 243.87–245.03 MiB |

每项均按旧、新、新、旧运行。此轮新版网格构建 P95 较高，两版滚动内存增量有重叠。本地 `TransferJob` 每轮均校验了全部 128 个目标文件，耗时区间重叠。HTTP 旧绑定每 100 ms 查询完成状态，这段等待计入耗时。[逐轮数据与构建哈希](wiki/windows-measurements.json)

### 1.0.0+68 配置与 IPC 构建

| 安装包 | SHA-256 |
| --- | --- |
| [Windows x64 便携 EXE](flutter/build/windows/x64/1.0.0+68-config/rustviewer-1.0.0-portable.exe) | `af7c37c59279c0dffac6aeec9f125ff8fcf9c29b7fe0357d745189f02de27f5e` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-config/rustviewer-1.0.0-x64.msi) | `02d3cfaff4d9b46dee19133af1a7dce8dcb56332c18078f3afeb45a458f45443` |
| [Android ARM64 Debug APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-config/app-debug.apk) | `9a87b371d84414605009dad4dbd2534e32e585a611cef2c04294020a2ea77eed` |
| [Android ARM64 Profile APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-config/app-profile.apk) | `5b5fabebb917c0a5d24befaa22c3854e92027ae2421cfb1340ca67a297e185f4` |

两个 APK 的包名均为 `com.blue.rustviewer`，版本为 `1.0.0`（68），使用 Android 调试签名。解包后四份字体均匹配清单，ARM64 核心与经 NDK 剥离符号的 Rust dev 库一致，SHA-256 为 `97d956205186e099e159dab630cd7b82f65dd98195971bc017d1ffa207ae4e75`。

两个 Windows 包各解出 96 个文件，SHA-256 逐项匹配 Release 目录。MSI 客户端通过自动直连、强制中继和自动回退连接同机独立受控端，三次均通过认证，新增中继配对分别为 0、1、1。受控端拒绝了错误密码。104 项 Flutter 测试使用 Release 核心 `c31c432ce03db240adaa35edb6e00a3254bf6ceefc5ddb1470dedd23f565ad71` 全部通过。该核心成功访问受信 HTTPS，拒绝自签证书，通过 CONNECT 发送配置的凭据，向调用方报告代理拒绝，并在 12,018 ms 后终止无响应请求。

Windows 回归测试读取了旧 IPC 消息、`SyncConfig`、加密通讯录和设备组、可信设备硬件 ID，以及含 64 位签名的硬件编解码缓存。序列化失败和目标文件被锁定时，原配置均保持完整。写入任务从历史临时文件续传，提交后的内容逐字节匹配，两个临时文件均已清理。Linux DRM 光标消息声明和解码器在 Windows 上通过了协议样例，覆盖旧消息缺失字段时的默认值和显式传入的 `false`。

| Windows 同输入实测 | 迁移前 1.0.0+68 | 配置与 IPC 构建 |
| --- | --- | --- |
| 1,000 台设备，构建 / 光栅 P95 | 18.32–19.81 / 3.39–3.47 ms | 18.98–19.36 / 3.34–3.49 ms |
| 网格从空列表到滚动后的 RSS 增量 | 22.25–28.36 MiB | 15.14–33.06 MiB |
| 本地传输 128 MiB，耗时 / 峰值工作集 | 1.517–5.875 s / 5.66–6.35 MiB | 1.242–3.550 s / 5.29–6.04 MiB |
| 64 次回环 GET，总耗时 / 采样最大 RSS | 6.943–7.066 s / 249.01–249.12 MiB | 0.115–0.138 s / 244.94–246.49 MiB |

运行顺序为旧、新、新、旧。Profile 网格使用相同视口和滚动序列，两版均关闭在线查询。文件测试在本地运行 `TransferJob`，每轮 128 个输出文件的哈希全部匹配。网格和文件传输的两版测量区间重叠。GET 耗时包含旧绑定每 100 ms 轮询完成状态的等待。[逐轮数据与二进制哈希](wiki/windows-measurements.json)

### 1.0.0+68 文件传输与 WebRTC 构建

| 文件 | SHA-256 |
| --- | --- |
| [Windows x64 便携 EXE](flutter/build/windows/x64/1.0.0+68-file-transfer/rustviewer-1.0.0-portable.exe) | `0fbe58e057c4313394900b8b91466a0d1f21b45b046562c20a7dc4d03c6c7d12` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-file-transfer/rustviewer-1.0.0-x64.msi) | `17374f5743cc2dcec4dce5eeb6e98a487acefd1d8dec4293c3e375fe87ce062b` |
| [Android ARM64 Debug APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-file-transfer/app-debug.apk) | `de6664507158a00dd0518c6d24d3da4ff791aa74795a2379d7b59a9edb822689` |
| [Android ARM64 Profile APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-file-transfer/app-profile.apk) | `8f464c344f886f4a7e455128e5e6f69e3f2537c2a7b1aeb925fde024e24cd49d` |

两个 Windows 包各自解出的 96 个文件均与 Release 目录逐文件匹配 SHA-256。从 MSI 解出的客户端实际加载了核心 `ef8c16a92b23f363f5e872bfe4ef77914e3e2174b2212b13bbf408177cf4c144`。同机独立受控端在自动直连、强制中继和自动回退时均完成认证，新增中继配对分别为 0、1、1。错误密码在 10 秒观察期内未获授权。加载该 DLL 后，104 项 Flutter 测试全部通过。两个 APK 均使用调试签名，包内 ARM64 Rust dev 核心均与独立去符号结果 `e5273777691a3be384ae830caa7f273331b288b130d9f742ad46955c053f2432` 一致。

Windows 通过 32 项 WebRTC 测试，覆盖 SDP 和 ICE 字段兼容。文件传输测试验证了历史任务缺省值、`type`、`dataSource`、取消状态和 `u64::MAX` 文件大小。首次 HTTPS 下载因目标目录创建失败而终止，随后重试同一 URL，写入的 27,018 字节与预期完全相同。另一项本地 API 测试通过 HTTP 503 触发 TCP 回退，签名密钥交换完成后成功传输正文并返回 201。未完成交换的对端未收到正文，调用方收到原始 503。

下表各项均在 Windows 按「旧、新、新、旧」顺序运行，每格为同一版本两轮的范围。[逐轮数据与构建标识](wiki/windows-measurements.json)

| 同输入测试 | 迁移前 | 迁移后 |
| --- | --- | --- |
| 1,000 台设备 Profile 网格，构建 / 光栅 P95 | 20.39–35.32 / 3.42–5.11 ms | 22.37–26.43 / 3.61–3.91 ms |
| 网格从空列表到滚动结束的 RSS 增量 | 18.77–30.16 MiB | 17.66–28.51 MiB |
| 128 MiB 文件传输核心，耗时 / 峰值工作集 | 720–724 ms / 5.28–6.18 MiB | 666–777 ms / 5.52–6.37 MiB |
| 原生 HTTP，串行 64 次 16 KiB GET，总耗时 / 单次 P95 | 6.880–6.888 s / 108.87–109.38 ms | 0.206–0.275 s / 15.76–15.94 ms |
| HTTP 进程每次响应后采样的最高 RSS | 244.25–244.76 MiB | 247.52–248.20 MiB |

网格使用 HTTP/JSON 迁移阶段的 Profile 构建，两版在滚动起止时均挂载 15 张卡片。该阶段的 Profile 客户端在三条路由上均解码了加密的 1920 × 1080 AV1，单点读数依次为 7、9、9 fps。文件测试分别将迁移前后的 `base` 库链接到同一份驱动代码，本地读写端传递文件块，128 个目标文件的哈希全部匹配。两版文件耗时和内存范围都有重叠。HTTP 测试通过两版 Release DLL 及各自的 Dart 绑定访问同一回环端点，旧版每 100 ms 查询一次完成状态，耗时变化包含取消这段等待的收益。

### 1.0.0+68 HTTP 与 JSON 迁移构建

| 文件 | SHA-256 |
| --- | --- |
| [Windows x64 便携 EXE](flutter/build/windows/x64/1.0.0+68-rustviewer/rustviewer-1.0.0-portable.exe) | `247220d57dc70e8967ccde3b2aad64b351bf935e591ec73f65048b32057bb79d` |
| [Windows x64 MSI](flutter/build/windows/x64/1.0.0+68-rustviewer/rustviewer-1.0.0-x64.msi) | `bfef1a896e5c6b53831374fe8a3c25205bda9c62abc98f6404f4f7604e127239` |
| [Android ARM64 Debug APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-rustviewer/app-debug.apk) | `e2c5efcbe4df4d536c6ab5cb2dfa225adcd7e40e80087120eb132a2f341e1d0a` |
| [Android ARM64 Profile APK](flutter/build/app/outputs/flutter-apk/1.0.0+68-rustviewer/app-profile.apk) | `63d57e2192fb2c8cdfaa14000517a72e68c0fabab9da6df9fc164bc3c9c995de` |

两份 Windows 包各自解出的 96 个文件均与 Release 目录逐文件匹配 SHA-256。运行中的客户端加载了 SHA-256 为 `399170f112bbe8556276cd0be5249a77115e10841a8527be42153f233d4f9a93` 的 `librustviewer.dll`。同机独立受控端分别通过自动直连、强制中继和自动回退中继完成认证，三次新增中继配对为 0、1、1。使用错误临时密码时，10 秒内未出现获授权会话。

两个 APK 均使用 Android 调试签名，包含同一份已去符号的 ARM64 Rust dev 核心，SHA-256 为 `c81f3c11f26d40ea53df9f544b22ec3e057c87c9072c8753e25d6b2ffed358e8`。解包后已核验应用标识、版本、SDK 级别及四份字体。

## 连接设备

1. 在受控端复制设备 ID，或使用 ID 旁的分享按钮复制 `RV1:` 邀请码。邀请码只含设备 ID，每次连接仍须通过受控端认证。
2. 在控制端输入设备 ID 或邀请码，选择「连接」。通过 ID 连接时，两端须使用兼容的会合配置。
3. 如需连接可达的地址，在受控端打开「直接 IP 访问」，使用配置的 TCP 端口。原生客户端支持 `/ip4/<地址>/tcp/<端口>`、`/ip6/<地址>/tcp/<端口>` 和 `/dns/<主机名>/tcp/<端口>`。`libp2p` 负责解析 Multiaddr，桌面流量使用原生 TCP 会话协议。

自建服务时，在同一密钥目录启动 `hbbs -k _ -r relay.example.org:21117` 和 `hbbr -k _`，将示例主机名替换为中继地址。在两端的「ID/中继服务器」中填入会合地址与 `id_ed25519.pub` 内的公钥。标准原生连接需要服务端开放 TCP 21115–21117 和 UDP 21116。自动模式尝试直连，失败时可回退到中继。通过设备 ID 连接时，也可在连接菜单选择「通过中继连接」。携带登录令牌或切换码的会合请求须完成签名密钥交换。

## Windows x64 构建与分发

使用 Flutter **3.47.9**、Rust **1.95** 或更新版本的 MSVC 工具链、含 C++ 桌面开发工作负载与 Windows SDK 的 Visual Studio、Git、LLVM 和 vcpkg。进入 x64 Visual Studio 开发者命令行后，将 `VCPKG_ROOT` 指向已引导的 vcpkg 目录，`LIBCLANG_PATH` 指向 `libclang.dll` 所在目录，并将 Ninja 和 NASM 加入 `PATH`。在源码根目录运行以下 PowerShell 命令。原生依赖基线由清单锁定，端口覆盖文件位于 `res/`。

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

随附的 `libs/hbb_common` 基于提交 `d9895ff9cb4c77137fb05ce3161bcf7210177aef`，含 RustViewer 默认产品名和 Android 证书验证器改动。构建此版本时请使用随附源码。Windows Flutter 构建同时编译 Rust 核心和虚拟显示库。直接运行 `flutter/build/windows/x64/runner/Release/rustviewer.exe` 时，要保留同目录的 DLL 和 `data`。Windows 启动器加载 `librustviewer.dll`。

在源码根目录运行 `python build.py --portable` 生成便携版。制作 MSI 时，在临时源码副本运行 `python res/msi/preprocess.py` 生成 WiX 输入文件，再用 Visual Studio 2022 以 `Release|x64` 构建 `res/msi/msi.sln`。MSI 版本号的第四段取自 Flutter 构建号。

### 迁移前 1.0.0+68 Windows x64 归档包

便携版显示版本 `1.0.0+68`，MSI 版本为 `1.0.0.68`，均未签名。两个发行包各自解出的 96 个文件均与 Release 目录逐文件匹配 SHA-256。运行中的 Release 窗口加载了随包的 `librustviewer.dll`，其 SHA-256 为 `28951bbe423770a42bf89dae8688230861567c1fbe2f18258609fc520e865f41`。桌面启动器及便携版均含源 ICO 的全部 9 个图像，包内 4 份字体的哈希均与源清单一致。

| 发行包 | SHA-256 |
| --- | --- |
| [便携 EXE](flutter/build/windows/x64/1.0.0+68/rustviewer-1.0.0-portable.exe) | `e55ab5ed1dd92543050a8a9ba7d3054b229d440ed8499fcab29fb11c01033b25` |
| [MSI](flutter/build/windows/x64/1.0.0+68/rustviewer-1.0.0-x64.msi) | `425d50ab41f0a295d42b249b4a35c6cb146e85bb824209e2ed74e204b92812bc` |

### 1.5.0+68 Windows x64 历史发行包

两个历史发行包均未签名，各自解出的 96 个文件均与历史版 Release 目录中的文件逐一匹配。

| 发行包 | SHA-256 |
| --- | --- |
| [便携 EXE](flutter/build/windows/x64/1.5.0+68/rustviewer-1.5.0-portable.exe) | `3b3b48bf2333786895deda92da5f149c30fd058e7c8e938e5edb51e396d826c8` |
| [MSI](flutter/build/windows/x64/rustviewer-1.5.0-x64.msi) | `ec6b1d25993c4988ff9ad3b4c772eebbfacf1700b8ebb459cd24d92f7183c98c` |

## 验证

```powershell
cargo test --locked -p rustviewer-address
Push-Location flutter
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
Pop-Location
```

### 迁移前 1.0.0+68 源码验证

Flutter 的 102 项测试全部通过，其中的像素测试覆盖了不等宽标签之间的指示器动画，以及从左至右和从右至左的两种布局。对 `lib` 和 `test` 的 Dart 分析报告了 0 个错误、16 个警告。Windows 上的 26 项 Rust 专项测试全部通过，涵盖 4 项地址导入与校验、3 项会合握手、17 项传输竞争、CLI 链接编码，以及 RFC 6238 的 SHA-1 测试向量和时钟容差。

独立 Dart 进程加载了 Windows x64 Release 的 `librustviewer.dll`，读回版本 `1.0.0`，同步取得中文译文，并收到 Rust 发出的最近设备事件。通过生成接口传入一个未使用的会话 UUID，读到的 RGBA 长度为零，原生图像指针为空。在 API 27 ARM64 Android 模拟器上，Java 进程加载了 `librustviewer.so`，通过 JNI 取得了预期的中英文译文。

### 迁移前 1.0.0+68 Windows 会话

Windows Profile 客户端通过设备 ID 连接同机的独立受控端进程，受控端使用 `1.0.0` Rust 核心。测试使用本机的 `hbbs` 和 `hbbr` 1.1.16，每次生成新受控端 ID 和临时密码。三次会话均通过认证，客户端均报告已加密，并解码出 1920 × 1080 AV1 画面。帧率为客户端的单点读数。

| 请求路径 | 实际路径 | 新增中继配对 | 单次帧率采样 |
| --- | --- | --- | --- |
| 自动 | 直连 | 0 | 2 fps |
| 强制中继 | 中继 | 1 | 6 fps |
| 自动，受控端关闭直连监听 | 回退中继 | 1 | 4 fps |

从 MSI 解出的 Release 客户端也在三条路径上通过了认证。强制中继首次请求超时，重试后通过认证，并新增一条中继配对。使用错误的临时密码连接后，受控端在 10 秒内未记录到获授权会话。

另一次直连持续授权 300 秒，期间新增中继配对为零。约每 10 秒对 Release 客户端进程采样一次，30 次采样的工作集为 400.3–414.9 MiB，专用字节为 509.1–525.1 MiB。

### 1.0.0+68 Windows 界面性能

在同一台电脑上，每次运行 Profile 客户端都在主页与设置之间切换 12 次。两版使用相同的 Flutter 3.47.9 引擎文件、Skia 后端和计时脚本，按 `1.5`、`1.0`、`1.0`、`1.5` 的顺序运行。下表给出每版两次运行的范围。`1.0.0+68` 的构建和光栅化 P95 均升高。

| 主页与设置切换 | 1.5.0+68 | 1.0.0+68 |
| --- | --- | --- |
| 每次采集到的帧数 | 258–264 | 236–237 |
| 构建 P95 | 3.99–4.48 ms | 4.71–5.02 ms |
| 光栅化 P95 | 2.51–4.64 ms | 6.20–6.22 ms |

另以 `--no-server` 启动 Release 主窗口，每版两次，沿用相同的交替顺序。窗口可响应后，每隔两秒采集一次内存，每轮共三次。

| Release 主窗口 | 1.5.0+68 | 1.0.0+68 |
| --- | --- | --- |
| 主窗口可响应时间 | 2.45–3.50 秒 | 1.95–3.82 秒 |
| 空闲工作集 | 175.7–180.3 MiB | 187.9–188.6 MiB |
| 空闲专用字节 | 320.2–338.4 MiB | 329.7–347.6 MiB |

设备库测试在两版 Profile 客户端上运行同一脚本，载入 1,000 台模拟最近设备，关闭在线查询，视口高度均为 408 逻辑像素，每次分八步滚到底部再返回。顺序为历史固定行高、新版自动换行、新版固定行高两次、新版自动换行、历史固定行高。新版两种布局共用同一个二进制。固定行高布局首次挂载 15 张卡片，自动换行布局挂载 11 张。

| 网格布局和版本 | 构建 P95 | 光栅化 P95 | 滚动后相对空列表的工作集增量 |
| --- | --- | --- | --- |
| 1.5.0+68 固定行高 | 18.9–37.6 ms | 2.9–49.6 ms | 24.5–27.1 MiB |
| 1.0.0+68 自动换行对照 | 36.7–342.4 ms | 3.7–4.8 ms | 67.3–70.5 MiB |
| 1.0.0+68 发行版固定行高布局 | 28.0–41.7 ms | 4.8–13.6 ms | 16.5–44.3 MiB |

新版两次固定行高测试的内存增量都低于两次自动换行对照。帧耗时波动较大，六次网格测试的构建 P95 均超过 16.67 ms。结合空闲内存和标签切换数据，目前只能确认设备网格这一场景的内存收益。

### 1.0.0+68 Android ARM64 测试包

两个 APK 的应用标识均为 `com.blue.rustviewer`，版本为 `1.0.0`，构建号为 `68`，最低 API 24，目标 API 36，均使用 Android 调试证书签名。包内四份字体与源清单的哈希逐一匹配。两者使用同一个已去除调试符号的 ARM64 Rust dev 核心，其 SHA-256 为 `ee0faedb9549d5153ab3f629d699ebe0f6973da76494961709f3af904ac6bd78`。

API 27 ARM64 模拟器上已安装的 Profile APK 与归档包的 SHA-256 完全一致。从 Flutter 界面启动共享服务并在系统弹窗中同意录屏后，Android 报告当前 MediaProjection 归属 `com.blue.rustviewer`。

Windows `1.0.0+68` Profile 客户端经本机 ADB TCP 转发，两次使用模拟器的一次性密码通过认证，均解码出 540 × 960 VP8 画面，报告 `direct=true`、`secure=false`，两次单点采样均为 1 fps。首次确认了解码。第二次在 Windows 会话窗口中识别出 Android 测试应用交替显示的两种四色布局，证实了动态画面传递。真机持续帧率和端到端延迟仍待测量。

两个 APK 内的 15 张启动图标 PNG 均与对应源图逐像素匹配。测试包使用 NDK 28.2.13676358 和 Rust dev 核心。安装 `aarch64-linux-android` 目标，并为该目标配置 NDK 链接器、ARM64 vcpkg 库、静态 OpenSSL 和 libsodium 后，在源码根目录运行 `cargo build --locked --target aarch64-linux-android --lib -p rustviewer --features flutter`。复制产物 `target/aarch64-linux-android/debug/liblibrustviewer.so`，用 NDK 的 `llvm-strip --strip-debug` 去除副本中的调试符号。

将副本改名为 `librustviewer.so`，与 NDK 的 `sysroot/usr/lib/aarch64-linux-android/libc++_shared.so` 一同放入 `flutter/android/app/src/main/jniLibs/arm64-v8a/`。在 `flutter/` 内运行 `flutter pub get --enforce-lockfile` 和 `flutter build apk --debug --target-platform android-arm64`。构建 Profile 版时将 `--debug` 换为 `--profile`。

| 测试包 | SHA-256 |
| --- | --- |
| [Debug APK](flutter/build/app/outputs/flutter-apk/1.0.0+68/app-debug.apk) | `80616d38b2c64601a6187d3785f870ad944bc69aa3726a5331433c6023b0c0ac` |
| [Profile APK](flutter/build/app/outputs/flutter-apk/1.0.0+68/app-profile.apk) | `09dbfdad2fa9ec02792e119cef7175082c0d102516de901f6581afea893c2176` |

### 1.5.0+68 连接与解码

历史版通过了 101 项 Flutter 用例和 25 项 Rust 用例，涵盖地址导入、会合握手、传输竞争和 CLI 链接编码。四个随包字体的哈希与源清单一致。字形表检查覆盖了 Google Sans 的拉丁界面文字和三种字重 HarmonyOS Sans SC 的中文界面文字。

同一台 Windows 主机分别运行 Flutter Profile 客户端、独立 Rust 受控端以及自建 `hbbs`／`hbbr` 1.1.16。每次使用新的受控端 ID 和临时密码，中继公布局域网地址。下列三次设备 ID 连接均获受控端授权，客户端报告加密并解码出 1920 × 1080 AV1 画面。

| 连接请求 | 实际路径 | 单次视频采样 |
| --- | --- | --- |
| 自动 | 直连 | 9 fps |
| 强制中继 | `hbbr` 记录到配对 | 9 fps |
| 自动，受控端关闭直连监听 | 回退中继，`hbbr` 记录到配对 | 8 fps |

打包的 Release 客户端也通过三条路径完成认证，强制中继首次超时，重试成功。错误密码在 10 秒观察期内未获授权。另一次自动直连持续授权 300 秒，期间 30 次采样的工作集为 367.7–396.0 MiB，专用字节为 430.3–503.1 MiB。更早的 Flutter 3.24.5 客户端也曾通过回环 TCP Multiaddr 认证并解码 1080p AV1。两个独立 NAT 网络间的穿透成功率和远程输入到显示延迟仍待实测。

### 1.5.0+68 界面性能

| 同机测量 | 改版前（Flutter 3.24.5） | 当前版本（Flutter 3.47.9） |
| --- | --- | --- |
| 主页与设置互切 12 次 | 241 帧 | 264 帧 |
| 构建中位数 / P95 | 0.37 / 1.25 ms | 0.69 / 2.07 ms |
| 光栅化中位数 / P95 | 1.64 / 2.35 ms | 2.19 / 2.94 ms |
| 构建 / 光栅化超过 16.67 ms 的帧数 | 2 / 0 | 0 / 0 |
| Release 主窗口可响应时间（`--no-server`） | 1.02 s | 2.22 s |
| 空闲工作集（间隔两秒采三次） | 144.9–145.4 MiB | 181.2–181.5 MiB |
| 空闲专用字节 | 195.9–199.7 MiB | 283.8–287.6 MiB |

SDK 和界面同时发生变化。新版两项帧耗时 P95 均上升，空闲工作集增加约 36 MiB。使用同一 Flutter 3.47.9 Profile 客户端单独切换后端，各测两次，Skia 光栅化 P95 为 2.48–3.54 ms，Impeller 为 4.83–5.86 ms。Windows 主窗口使用 Skia。桌面主标签下划线跟随页面位移，设备标签选中指示器和列表使用同一动画进度。明暗主题均已通过主页布局与键盘焦点检查。

设备库对照载入 1,000 台模拟的最近设备，关闭在线查询，分八步滚到底部再返回。每种布局各测两次。固定行高网格的构建 P95 为 32.5–32.7 ms，滚动后驻留内存比空列表增加 25.4–28.2 MiB。原自动换行网格的对应值为 121.5–152.4 ms 和 57.4–59.2 MiB。两组使用相同卡片与视口，每行卡片数不同。快速滚动时，两种布局均超出 16.67 ms 的构建预算。

另对固定行高网格做了两次 CPU 采样。在帧处理期间采集的 271 和 427 个调用栈中，分别有 116 和 148 个涉及 Flutter 无障碍语义树更新，101 和 198 个涉及布局。导出 CPU 采样数据会分配内存，内存对照取自单独运行的测试。

在隔离构建中，按「默认、零、零、默认」的顺序运行四次，比较设备网格的屏外缓存。关闭屏外缓存后，构建 P95 从 16.75–19.98 ms 降至 11.28–14.95 ms，但滚动后的驻留内存增量从 18.9–20.2 MiB 升至 31.5–34.9 MiB。发行版使用默认缓存。

### 1.5.0+68 Android ARM64 验证

`rustviewer-address` 的四项测试均在 ARM64 Android 模拟器通过，包含通过导入地址连接本地 TCP 监听端口。API 27 的 Java 进程成功加载完整 Rust 调试核心，并通过 JNI 得到预期的中英文翻译。调试 APK 安装后显示 Flutter 主页。在 Profile APK 内开启「直接 IP 访问」并进入屏幕共享页后，通过了 Android 系统录屏授权。系统报告当前 MediaProjection 属于 `com.blue.rustviewer`。

独立的 Windows Profile 客户端经本机 ADB TCP 端口转发，使用 Android 页面显示的一次性密码通过认证。两次会话均解码出 540 × 960 的 VP8 画面，并报告 `direct=true`、`secure=false`。两次会话的单次帧率采样分别为 0 fps 和 1 fps。Android 真机的持续帧率仍待实测。

工程最低支持 API 24，目标为 API 36，使用 NDK 28.2.13676358、Gradle 8.14、AGP 8.11.1 和 Kotlin 2.2.20。下表中的 `1.5.0+68` 归档包内含相同的 Rust 调试核心，均采用 Android 调试证书签名。

| 测试包 | SHA-256 |
| --- | --- |
| [Debug APK](flutter/build/app/outputs/flutter-apk/1.5.0+68/app-debug.apk) | `130634ab303c64a1278decd56cbdaaf1a57bf752ba66fbe028844a2b46430293` |
| [Profile APK](flutter/build/app/outputs/flutter-apk/1.5.0+68/app-profile.apk) | `18af99c41c0bbf09cfbb82d76e5b7c7b26fbe1215425873bbe6534373d6a807c` |

## 源码与许可

应用标识为 `com.blue.rustviewer`。Rust 构建会核对 `Cargo.toml` 和 `flutter/pubspec.yaml` 的发行版本。会话和协议位于 `src/`、`libs/base/` 及 `libs/hbb_common/`，邀请码与 Multiaddr 解析位于 `libs/peer-address/`。Flutter 界面位于 `flutter/lib/`，采集、授权和打包仍使用各平台的原生代码。原创画笔标志的源文件为 `res/rustviewer-mark.svg`。

地址库使用 `nextjson 0.1.5` 定义邀请码字段，`rustbinary 0.1.10` 编解码有长度限制的载荷，`courierust 1.1.3` 处理 Base64。`libp2p 0.57.1` 解析显式 TCP Multiaddr，`recurse-x 0.2.6` 在导入时校验 DNS 名称。

桌面页面位移与主标签下划线共用 `PageController`，设备库内容与选中指示器共用 `AuroraSelection`。每个标签栏用一个画笔在相邻标签的实际边界间绘制指示器。当前验证覆盖这两处交互。全应用动效集中调度与统一渲染、参考截图还原度、整机负载下降以及纯 Rust／Flutter 迁移仍待验收。Linux 和 Apple 桌面会话、Android 真机性能、独立 NAT 网络穿透及输入到显示延迟也需分别实测。

RustViewer 使用 RustDesk 项目代码，遵循 GNU Affero General Public License v3。[上游项目](https://github.com/rustdesk/rustdesk) · [许可证](LICENCE)
