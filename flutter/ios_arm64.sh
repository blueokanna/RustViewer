#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
unset MACOSX_DEPLOYMENT_TARGET
export SDKROOT="$(xcrun --sdk iphoneos --show-sdk-path)"
export IPHONEOS_DEPLOYMENT_TARGET=15.0
cargo rustc --locked --features flutter --release --target aarch64-apple-ios --lib --crate-type staticlib
