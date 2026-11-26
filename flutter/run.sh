#!/usr/bin/env bash

set -e
cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked
flutter pub get
python3 generate_bridge.py
# call `flutter clean` if cargo build fails
# export LLVM_HOME=/Library/Developer/CommandLineTools/usr/
cargo build --locked --features flutter
flutter run $@
