# RustViewer Flutter

RustViewer’s desktop and mobile interface uses Flutter. The native builds load the Rust core through Flutter Rust Bridge `2.13.0`.

Build instructions, release packages and measurements are in the project README. [English](../README.md) · [中文](../README-ZH.md)

## F-Droid Android builds

On a Linux x86_64 builder, set `ANDROID_SDK_ROOT` and run both stages from the project root. Use the version name and ABI-specific version code from the F-Droid metadata.

Install Clang and libclang development libraries on the builder (`clang` and `libclang-dev` on Debian or Ubuntu). The prebuild stage generates the Flutter bridge for the selected Android target and uses libclang to read its native media headers.

```sh
bash flutter/build_fdroid.sh 1.0.0 68 arm64-v8a prebuild
bash flutter/build_fdroid.sh 1.0.0 68 arm64-v8a build
```

The supported ABIs are `arm64-v8a`, `armeabi-v7a` and `x86_64`. The build checks the version and ABI before copying the split APK to `flutter/build/app/outputs/flutter-apk/app-release.apk`. With no `android/key.properties` in the Flutter directory, the APK is unsigned for F-Droid to sign. The ARM64 packaging stage was tested on Windows with dev and release Rust cores. A full Linux F-Droid build is pending. [Verified ARM64 release package](../README.md#android-arm64-release-build-10068)
