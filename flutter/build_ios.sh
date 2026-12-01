#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash ./ios_arm64.sh
if [[ ${1:-} == --no-codesign ]]; then
    flutter build ios --release --no-pub --no-codesign
else
    flutter build ipa --release
fi
