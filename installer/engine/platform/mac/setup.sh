#!/bin/bash

#Include the shared scripts
# shellcheck source=../shared-scripts.sh
. "$(dirname "${BASH_SOURCE[0]}")/../shared-scripts.sh"

#Ask homebrew to install dependencies
fetch_brew_dependency "wget"
fetch_brew_dependency "xcodegen"

# Download SDL lib
fetch_third_party_lib_sdl
fetch_third_party_lib_sdl_image
fetch_framework_sdl2
fetch_framework_sdl2_image
fetch_third_party_lib_glm
fetch_third_party_lib_tiny_obj_loader

# check to see if we have an existing symlink to our shared main c++ source folder
if [ ! -d "Source" ]; then
    echo "Linking 'Source' path to '..main/src'"
    ln -s ../../../engine/source Source
fi

# Check if we exisint symlink to our shared assets folder
if [ ! -d "assets" ]; then
    echo "Linking assets path to '../main/assets"
    ln -s ../../../engine/assets Assets
fi

# Create Xcode project
echo "Generating Xcode project"
xcodegen generate
