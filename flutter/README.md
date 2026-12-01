# RustViewer Flutter

RustViewer’s desktop and mobile interface uses Flutter. The native builds load the Rust core through Flutter Rust Bridge `2.13.0`.

The project README describes desktop builds and verification. [English](../README.md) · [中文](../README-ZH.md)

## Linux, macOS and iOS builds

The native platforms workflow installs the Rust and Flutter versions, system libraries and codec packages, then generates the bridge and packages each target on its native build host. Linux uses `python3 flutter/generate_bridge.py --rust-features linux-pkg-config` so bridge generation and the Rust core use the same system libraries. [Linux and Apple build steps](../.github/workflows/native-platforms.yml)

On macOS with Xcode, install the `arm64-ios` codecs and generate the bridge with the macOS host codecs as in the workflow. From the repository root, run `bash flutter/build_ios.sh --no-codesign` to build the unsigned iPhone and iPad app. Configure an Apple development team and provisioning profile in Xcode before building an installable IPA with `bash flutter/build_ios.sh`.

## F-Droid Android builds

On a Linux x86_64 builder, set `ANDROID_SDK_ROOT` and run both stages from the project root. Use the version name and ABI-specific version code from the F-Droid metadata.

Install Clang and libclang development libraries on the builder (`clang` and `libclang-dev` on Debian or Ubuntu). The prebuild stage generates the Flutter bridge for the selected Android target and uses libclang to read its native media headers.

```sh
bash flutter/build_fdroid.sh 1.0.0 68 arm64-v8a prebuild
bash flutter/build_fdroid.sh 1.0.0 68 arm64-v8a build
```

The supported ABIs are `arm64-v8a`, `armeabi-v7a` and `x86_64`. The ARM targets enable the optional hardware codec. The build checks the version and ABI before copying the split APK to `flutter/build/app/outputs/flutter-apk/app-release.apk`. With no `android/key.properties` in the Flutter directory, the APK is unsigned for F-Droid to sign. [Dependency provenance](../wiki/native-sources.md#current-source-layout)

The native platforms workflow sets `RUSTVIEWER_ANDROID_SOFTWARE_CODECS=1` for all ABIs and uploads the unsigned split APKs.
