#!/bin/bash
set -eo pipefail
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
engine_path="$(cd "$script_dir/../../../.." && pwd -P)"
sdk_path="${EMSDK:-$engine_path/libs/third-party/emscripten-6-0-0}"
build_path="${MEOW_WEB_BUILD_DIR:-$engine_path/.cache/clion-web}"
project_path="${MEOW_WEB_PROJECT_DIR:-$engine_path/engine/examples}"

if [[ ! -f "$sdk_path/emsdk_env.sh" ]]; then
    echo "Emscripten SDK not found at $sdk_path. Set EMSDK to the installed SDK directory." >&2
    exit 1
fi

# The SDK path is user-selectable.
# shellcheck source=/dev/null
source "$sdk_path/emsdk_env.sh"
emcmake cmake -S "$engine_path" -B "$build_path" -G Ninja \
    -DBUILD_PLATFORM=web -DCMAKE_BUILD_TYPE=Release \
    -DMEOW_BUILD_LAUNCHER=ON -DMEOW_BUILD_TESTS=OFF -DPROJECT_PATH="$project_path"
cmake --build "$build_path" --target MeowStandalone --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-6}"
