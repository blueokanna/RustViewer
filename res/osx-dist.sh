#!/usr/bin/env bash

echo $MACOS_CODESIGN_IDENTITY
set -e
cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked
cd flutter; flutter pub get; cd -
python3 flutter/generate_bridge.py
./build.py --flutter
rm -f "rustviewer-$VERSION.dmg"
# security find-identity -v
codesign --force --options runtime -s $MACOS_CODESIGN_IDENTITY --deep --strict ./flutter/build/macos/Build/Products/Release/RustViewer.app -vvv
create-dmg --icon "RustViewer.app" 200 190 --hide-extension "RustViewer.app" --window-size 800 400 --app-drop-link 600 185 "rustviewer-$VERSION.dmg" ./flutter/build/macos/Build/Products/Release/RustViewer.app
codesign --force --options runtime -s "$MACOS_CODESIGN_IDENTITY" --deep --strict "rustviewer-$VERSION.dmg" -vvv
rcodesign notary-submit --api-key-path ~/.p12/api-key.json --staple "rustviewer-$VERSION.dmg"
