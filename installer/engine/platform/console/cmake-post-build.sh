#!/bin/bash
set -e

engine_path="${ENGINE_PATH:?ENGINE_PATH must point to the MeowEngine checkout}"
sandbox_path="$(pwd -P)"
output_path="$sandbox_path/builds/console"

link_output() {
    local source_path="$1"
    local link_path="$2"
    if [[ -L "$link_path" ]]; then
        if [[ "$(readlink "$link_path")" != "$source_path" ]]; then
            ln -sfn "$source_path" "$link_path"
        fi
    elif [[ ! -e "$link_path" ]]; then
        ln -s "$source_path" "$link_path"
    fi
}

mkdir -p "$output_path/engine/dependencies"
link_output "$engine_path/libs/Frameworks" "$output_path/engine/dependencies/Frameworks"
link_output "$engine_path/libs/third-party/tracy/profiler" "$output_path/engine/dependencies/profiler"
link_output "$engine_path/engine/assets" "$output_path/engine/assets"
link_output "$engine_path/engine/shaders/compiled" "$output_path/engine/shaders"
link_output "$sandbox_path/assets" "$output_path/assets"
link_output "$sandbox_path/shaders/compiled" "$output_path/shaders"
