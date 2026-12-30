#!/bin/sh
# Compatibility entry point for existing Unix publication scripts.
set -eu
src=$(cd "$(dirname "$0")" && pwd)
exec "${CREXX_BIN:+$CREXX_BIN/}crexx" "$src/build.crexx" --args "$@"
