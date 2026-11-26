#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
mode=${MODE:-release}
case "$mode" in
  release|profile|debug) ;;
  *) echo "Unsupported Flutter build mode: $mode" >&2; exit 1 ;;
esac

targets=()
for abi in arm64-v8a armeabi-v7a; do
  libdir="android/app/src/main/jniLibs/$abi"
  [[ -d "$libdir" ]] || continue
  for lib in librustviewer.so libc++_shared.so; do
    [[ -f "$libdir/$lib" ]] || { echo "Missing $libdir/$lib" >&2; exit 1; }
  done
  case "$abi" in
    arm64-v8a) targets+=(android-arm64) ;;
    armeabi-v7a) targets+=(android-arm) ;;
  esac
done
if [[ ${#targets[@]} -eq 0 ]]; then
  echo 'Place the ARM RustViewer core and libc++_shared.so in android/app/src/main/jniLibs/<ABI>/ first.' >&2
  exit 1
fi
platforms=$(IFS=,; echo "${targets[*]}")
args=("--$mode" --target-platform "$platforms")
if [[ $mode != debug ]]; then
  args+=(--obfuscate --split-debug-info ./split-debug-info)
fi
flutter build apk "${args[@]}"
flutter build apk --split-per-abi "${args[@]}"
flutter build appbundle "${args[@]}"
