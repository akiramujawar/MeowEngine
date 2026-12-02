#!/bin/bash
set -eo pipefail

engine_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd -P)"
platform=console
if [[ $# -eq 2 && ( $1 == -p || $1 == --platform ) ]]; then
    platform=$2
elif [[ $# -ne 0 ]]; then
    echo "Usage: $0 [--platform console|mac|web]" >&2
    exit 2
fi
case "$platform" in
    web) exec bash "$engine_dir/installer/engine/platform/web/build.sh" ;;
    mac|console) ;;
    *) echo "Unknown platform: $platform" >&2; exit 2 ;;
esac
build_dir="$engine_dir/.cache/$platform"
cmake -S "$engine_dir" -B "$build_dir" -G Ninja -DBUILD_PLATFORM="$platform" -DCMAKE_BUILD_TYPE=Debug
cmake --build "$build_dir" --target MeowStandalone
