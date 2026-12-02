#!/bin/bash
set -e
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
engine_path="$(cd "$script_dir/../.." && pwd -P)"
output_path="$engine_path/builds/docs"
mkdir -p "$output_path"
python3 "$script_dir/compile-directory.py" "$engine_path/engine/source" "$output_path/directory-tree.dot"
dot -Tpng "$output_path/directory-tree.dot" -o "$output_path/directory-diagram.png"
