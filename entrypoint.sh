#!/bin/sh

cd "$HOME"/rustviewer || exit 1
# shellcheck source=/dev/null
. "$HOME"/.cargo/env

previous=''
for arg in "$@"; do
  if [ "$previous" = '--target' ]; then
    rustup target add "$arg" || exit 1
  fi
  previous=$arg
done
export VCPKG_ROOT=/vcpkg
exec cargo build --locked "$@"
