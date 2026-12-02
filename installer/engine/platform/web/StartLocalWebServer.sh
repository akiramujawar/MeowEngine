#!/bin/bash
set -e

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [[ -f "$script_dir/web/index.html" ]]; then
    web_path="$script_dir/web"
else
    web_path="$script_dir/../../../../engine/examples/builds/web"
fi

if [[ ! -f "$web_path/index.html" ]]; then
    echo "Build the web editor before starting the preview server." >&2
    exit 1
fi
exec python3 -m http.server "${1:-8002}" --bind 127.0.0.1 --directory "$web_path"
