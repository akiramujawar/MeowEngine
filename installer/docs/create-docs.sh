#!/bin/bash
set -e
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$script_dir"
mkdir -p ../../builds/docs
doxygen Doxyfile
