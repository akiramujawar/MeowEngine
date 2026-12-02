#!/bin/bash
set -eo pipefail
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

client_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
build_dir="$client_dir/.cache/native"

if [[ "$#" -gt 1 || ("$#" -eq 1 && "$1" != "--build-only") ]]; then
    echo "Usage: $0 [--build-only]" >&2
    exit 2
fi

cmake -S "$client_dir" -B "$build_dir" -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build "$build_dir" --target MeowClient --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-6}"

if [[ "${1:-}" != "--build-only" ]]; then
    exec "$build_dir/MeowClient.app/Contents/MacOS/MeowClient"
fi
