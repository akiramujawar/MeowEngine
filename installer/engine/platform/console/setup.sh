#!/bin/bash

# Include the shared script from parent
# shellcheck source=../shared-scripts.sh
. "$(dirname "${BASH_SOURCE[0]}")/../shared-scripts.sh"

# Ask homebrew to install dependencies
fetch_brew_dependency "wget"
fetch_brew_dependency "cmake"
fetch_brew_dependency "ninja"
fetch_brew_dependency "doxygen"
fetch_brew_dependency "graphviz"

# Download SDL lib
fetch_third_party_lib_sdl
fetch_third_party_lib_sdl_image

fetch_third_party_yaml_cpp
fetch_third_party_lib_native_file_dialog
fetch_third_party_lib_magic_enum
fetch_third_party_concurrent_queue_library
fetch_third_party_lib_glm
fetch_third_party_lib_tiny_obj_loader
fetch_third_party_lib_imgui
fetch_third_party_lib_tracy
fetch_third_party_lib_entt
fetch_third_party_lib_physx

fetch_framework_sdl2
fetch_framework_sdl2_image
