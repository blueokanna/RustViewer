#!/usr/bin/env bash
# Copyright (C) 2024, The RustDesk Authors and Vasyl Gello <vasek.gello@gmail.com>
# Run from the F-Droid Linux builder with the same arguments for both stages.
set -euo pipefail

if [[ $# != 4 || -z $1 || ! $2 =~ ^[0-9]+$ ]]; then
    echo 'Usage: build_fdroid.sh VERSION_NAME VERSION_CODE ABI prebuild|build' >&2
    exit 2
fi
version_name=$1
version_code=$2
abi=$3
stage=$4
case "$stage" in
    prebuild|build) ;;
    *) echo "Unknown F-Droid build stage: $stage" >&2; exit 2 ;;
esac

features=flutter,hwcodec
case "$abi" in
    arm64-v8a)   platform=android-arm64; rust_target=aarch64-linux-android; ndk_target=$rust_target ;;
    armeabi-v7a) platform=android-arm; rust_target=armv7-linux-androideabi; ndk_target=arm-linux-androideabi ;;
    x86_64)      platform=android-x64; rust_target=x86_64-linux-android; ndk_target=$rust_target; features=flutter ;;
    *) echo "Flutter 3.47.9 supports APKs for arm64-v8a, armeabi-v7a and x86_64. Requested: $abi" >&2; exit 2 ;;
esac

cd "$(dirname "$0")/.."
ndk_version=28.2.13676358
export ANDROID_NDK_HOME="${ANDROID_SDK_ROOT:?Set ANDROID_SDK_ROOT}/ndk/$ndk_version"
export ANDROID_NDK_ROOT="$ANDROID_NDK_HOME"
export RUSTUP_TOOLCHAIN=1.99.1
flutter_version=3.47.9
cache="${XDG_CACHE_HOME:-$HOME/.cache}/rustviewer-fdroid"
flutter_sdk="$cache/flutter-$flutter_version"
baseline=$(python3 -c 'import json; print(json.load(open("vcpkg.json"))["vcpkg-configuration"]["default-registry"]["baseline"])')
# vcpkg manifest installs remove packages outside the selected dependency graph.
# Keep a separate root because hwcodec resolves its includes beneath VCPKG_ROOT.
export VCPKG_ROOT="$cache/vcpkg-$baseline-$abi"
export VCPKG_INSTALLED_ROOT="$VCPKG_ROOT/installed"
export PATH="$flutter_sdk/bin:${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"

if [[ $stage == prebuild ]]; then
    mkdir -p "$cache"
    if [[ ! -d $ANDROID_NDK_HOME ]]; then
        sdkmanager --install "ndk;$ndk_version"
    fi
    if ! command -v rustup >/dev/null; then
        rustup_version=1.28.2
        curl --fail --location --retry 3 --connect-timeout 20 \
            --output "$cache/rustup-$rustup_version.tar.gz" \
            "https://codeload.github.com/rust-lang/rustup/tar.gz/refs/tags/$rustup_version"
        tar -xOzf "$cache/rustup-$rustup_version.tar.gz" "rustup-$rustup_version/rustup-init.sh" \
            > "$cache/rustup-init.sh"
        RUSTUP_VERSION="$rustup_version" sh "$cache/rustup-init.sh" -y --no-modify-path --default-toolchain none
    fi
    rustup toolchain install "$RUSTUP_TOOLCHAIN" --profile minimal --component rustfmt --target "$rust_target"
    cargo install --locked cargo-ndk --version 4.1.2
    cargo install --locked cargo-expand --version 1.0.127
    bridge_version=$(awk '$1 == "flutter_rust_bridge:" {print $2; exit}' flutter/pubspec.yaml)
    cargo install --locked flutter_rust_bridge_codegen --version "$bridge_version"

    if [[ ! -d $flutter_sdk ]]; then
        git clone --depth 1 --branch "$flutter_version" https://github.com/flutter/flutter.git "$flutter_sdk"
    fi
    if [[ ! -d $VCPKG_ROOT ]]; then
        git clone --no-checkout https://github.com/microsoft/vcpkg.git "$VCPKG_ROOT"
    fi
    git -C "$VCPKG_ROOT" checkout --detach "$baseline"
    if [[ ! -x $VCPKG_ROOT/vcpkg ]]; then
        source "$VCPKG_ROOT/scripts/vcpkg-tool-metadata.txt"
        vcpkg_tool="$cache/vcpkg-tool-$VCPKG_TOOL_RELEASE_TAG"
        if [[ ! -d $vcpkg_tool ]]; then
            git clone --depth 1 --branch "$VCPKG_TOOL_RELEASE_TAG" https://github.com/microsoft/vcpkg-tool.git "$vcpkg_tool"
        fi
        cmake -S "$vcpkg_tool" -B "$vcpkg_tool/build" -G Ninja -DCMAKE_BUILD_TYPE=Release -DVCPKG_DEVELOPMENT_WARNINGS=OFF
        cmake --build "$vcpkg_tool/build"
        install "$vcpkg_tool/build/vcpkg" "$VCPKG_ROOT/vcpkg"
        touch "$VCPKG_ROOT/vcpkg.disable-metrics"
    fi

    flutter config --no-analytics
    flutter precache --android
    (cd flutter && flutter pub get --enforce-lockfile)
    cargo fetch --locked
    bash flutter/build_android_deps.sh "$abi"
    # FRB invokes cargo expand. Use the Android target and its installed
    # media headers so expansion follows the same platform as the APK.
    CARGO_BUILD_TARGET="$rust_target" CARGO_NET_OFFLINE=true python3 - "$rust_target" <<'PY'
import json, os, subprocess, sys

ndk_env = json.loads(subprocess.check_output([
    'cargo', 'ndk-env', '--platform', '21', '--target', sys.argv[1], '--json',
]))
subprocess.run([sys.executable, 'flutter/generate_bridge.py'],
               env={**os.environ, **ndk_env}, check=True)
PY
    exit 0
fi

cargo_options=()
if [[ $features == flutter,hwcodec ]]; then
    # hwcodec 0.7.1 otherwise selects its C++ sources using the build host OS.
    hwcodec_rev=778df1f99597722473b29443bac22ae6c23946fe
    hwcodec_source=$(cargo metadata --locked --offline --format-version 1 --filter-platform "$rust_target" --features "$features" |
        python3 -c 'import json, pathlib, sys
revision = sys.argv[1]
source = "git+https://github.com/rustdesk-org/hwcodec#" + revision
package = next(p for p in json.load(sys.stdin)["packages"] if p["name"] == "hwcodec" and p["source"] == source)
print(pathlib.Path(package["manifest_path"]).parent)' "$hwcodec_rev")
    hwcodec_stage=$(mktemp -d "$cache/hwcodec-$abi.XXXXXXXX")
    trap 'rm -r -- "$hwcodec_stage"' EXIT
    mkdir "$hwcodec_stage/source"
    git -C "$hwcodec_source" archive "$hwcodec_rev" | tar -x -C "$hwcodec_stage/source"
    git -C "$hwcodec_stage/source" apply "$PWD/res/fdroid/patches/hwcodec-android-target.patch"
    python3 -c 'import json, sys; print("paths = " + json.dumps([sys.argv[1]], ensure_ascii=False))' \
        "$hwcodec_stage/source" > "$hwcodec_stage/cargo.toml"
    cargo_options+=(--config "$hwcodec_stage/cargo.toml")
fi
cargo ndk --platform 21 --target "$rust_target" build --release --locked --lib -p rustviewer --features "$features" "${cargo_options[@]}"
toolchain="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64"
jni="flutter/android/app/src/main/jniLibs/$abi"
mkdir -p "$jni"
install -m 644 "${CARGO_TARGET_DIR:-target}/$rust_target/release/liblibrustviewer.so" "$jni/librustviewer.so"
install -m 644 "$toolchain/sysroot/usr/lib/$ndk_target/libc++_shared.so" "$jni/libc++_shared.so"
"$toolchain/bin/llvm-strip" --strip-unneeded "$jni/librustviewer.so" "$jni/libc++_shared.so"
cd flutter
# F-Droid assigns the version code for each ABI in its build metadata.
GRADLE_OPTS="${GRADLE_OPTS:-} -Dorg.gradle.project.force-version-code-ignoring-abi=true" flutter build apk \
    --release --split-per-abi --no-pub --build-number="$version_code" \
    --build-name="$version_name" --target-platform "$platform"
apk_dir=build/app/outputs/flutter-apk
python3 - "$abi" "$version_code" "$version_name" <<'PY'
import json, sys
abi, code, name = sys.argv[1:]
with open('build/app/outputs/apk/release/output-metadata.json') as f:
    outputs = json.load(f)['elements']
if not any(o['versionCode'] == int(code) and o['versionName'] == name and
           {'filterType': 'ABI', 'value': abi} in o['filters'] for o in outputs):
    raise SystemExit('The APK metadata differs from the requested F-Droid build')
PY
cp "$apk_dir/app-$abi-release.apk" "$apk_dir/app-release.apk"
