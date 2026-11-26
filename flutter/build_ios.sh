#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash ./ios_arm64.sh
flutter build ipa --release
