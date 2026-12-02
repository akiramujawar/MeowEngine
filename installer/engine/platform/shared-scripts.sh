#!/bin/bash

# Starts throwing error
## Alias the 'pushd' command and have it send its output to the abyss ...
#pushd() {
#    command pushd "$@" > /dev/null
#}
#
## Alias the 'popd' command and have it send its output to the abyss ...
#popd() {
#    command popd "$@" > /dev/null
#}
#------------------------------------------------------------------------------------

# Install given package name using brew
fetch_brew_dependency() {
    local formula_name=$1

    echo "Fetch brew dependency: '$formula_name'."

    if brew ls --versions "$formula_name" >/dev/null; then
        echo "Dependency '$formula_name' is already installed, continuing..."
    else
        echo "Dependency '$formula_name' is not installed, installing via homebrew..."
        brew install "$formula_name"
    fi
}

#------------------------------------------------------------------------------------

verify_libs_folder_exists() {
    if [ ! -d "libs" ]; then
        mkdir libs
    fi
}

# if third-party folder doesn't exist we create it
verify_third_party_folder_exists() {
    verify_libs_folder_exists

    if [ ! -d "libs/third-party" ]; then
        mkdir libs/third-party
    fi
}

verify_frameworks_folder_exists() {
    verify_libs_folder_exists

    pushd libs || exit
    if [ ! -d "Frameworks" ]; then
        mkdir Frameworks
    fi
    popd || exit
}

fetch_third_party_yaml_cpp() {
    verify_third_party_folder_exists
    pushd libs/third-party || return 1
    if [ ! -d "yamlcpp" ]; then
        echo "Fetching Yaml CPP"

        git clone https://github.com/jbeder/yaml-cpp.git yamlcpp
        #         cd yamlcpp
        #         mkdir build
        #         cmake -DYAML_BUILD_SHARED_LIBS=OFF ..
        #
        #         make -j8
    fi
    popd || return 1
}

fetch_third_party_lib_native_file_dialog() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "nativefiledialog" ]; then
        echo "Fetching Native File Dialog"

        wget https://github.com/btzy/nativefiledialog-extended/archive/refs/tags/v1.3.0.zip

        # Unzip the file into the current folder
        unzip -q v1.3.0.zip

        # Rename
        mv nativefiledialog-extended-1.3.0 nativefiledialog

        # Clean up by deleting the zip file that we downloaded.
        rm v1.3.0.zip

        pushd nativefiledialog || exit
        mkdir build
        pushd build || exit
        cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=x86_64 ..
        cmake --build .
        popd || exit
        popd || exit
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

fetch_third_party_lib_magic_enum() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "magic-enum" ]; then
        echo "Fetching Tiny OBJ Loader"
        git clone https://github.com/Neargye/magic_enum.git magic-enum
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

fetch_third_party_concurrent_queue_library() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "concurrentqueue" ]; then
        echo "Fetching Concurrent Queue..."

        # Download the SDL2 source zip file
        wget https://github.com/cameron314/concurrentqueue/archive/refs/tags/v1.0.4.zip

        # Unzip the file into the current folder
        unzip -q v1.0.4.zip

        # Rename the SDL2-2.0.9 folder to SDL
        mv concurrentqueue-1.0.4 concurrentqueue

        # Clean up by deleting the zip file that we downloaded.
        rm v1.0.4.zip
    else
        echo "Concurrent queue library already exists in third party folder."
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

fetch_third_party_lib_sdl() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "SDL" ]; then
        echo "Fetching SDL..."

        # Download the SDL2 source zip file
        wget https://github.com/libsdl-org/SDL/archive/refs/tags/release-2.30.11.zip

        # Unzip the file into the current folder
        unzip -q release-2.30.11.zip

        # Rename the SDL2-2.0.9 folder to SDL
        mv SDL-release-2.30.11 SDL

        # Clean up by deleting the zip file that we downloaded.
        rm release-2.30.11.zip
    else
        echo "SDL library already exists in third party folder."
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

fetch_third_party_lib_sdl_image() {
    verify_third_party_folder_exists
    echo "Fetching SDL Image..."
    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "SDL2_image" ]; then
        echo "Fetching SDL Image..."
        wget https://www.libsdl.org/projects/SDL_image/release/SDL2_image-2.0.4.zip
        unzip -q SDL2_image-2.0.4.zip
        mv SDL2_image-2.0.4 SDL2_image
        rm SDL2_image-2.0.4.zip
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

fetch_third_party_lib_glm() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "glm" ]; then
        echo "Fetching GLM"
        wget https://github.com/g-truc/glm/releases/download/0.9.9.3/glm-0.9.9.3.zip
        unzip -q glm-0.9.9.3.zip
        rm glm-0.9.9.3.zip
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

fetch_third_party_lib_tiny_obj_loader() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "tiny-obj-loader" ]; then
        echo "Fetching Tiny OBJ Loader"
        wget https://github.com/tinyobjloader/tinyobjloader/archive/refs/tags/v1.0.6.zip
        unzip -q v1.0.6.zip
        rm v1.0.6.zip
        mv tinyobjloader-1.0.6 tiny-obj-loader
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

fetch_third_party_lib_imgui() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "imgui" ]; then
        echo "Fetching imgui"
        wget https://github.com/ocornut/imgui/archive/refs/tags/v1.90.9-docking.zip
        unzip -q v1.90.9-docking.zip
        rm v1.90.9-docking.zip
        mv imgui-1.90.9-docking imgui
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

fetch_third_party_lib_tracy() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "tracy" ]; then
        echo "Fetching tracy"
        wget https://github.com/wolfpld/tracy/archive/refs/tags/v0.10.zip
        unzip -q v0.10.zip
        rm v0.10.zip
        mv tracy-0.10 tracy
    fi

    if [ -d "tracy" ]; then
        echo "Building Tracy Profiler Server ..."

        # require freetype2 and capstone and sdl2
        pushd tracy/profiler/build/unix || exit
        make
        popd || exit
    fi

    # shellcheck disable=SC2164
    popd || return 1
}

# for ECS imlementation
fetch_third_party_lib_entt() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "entt" ]; then
        echo "Fetching entt"
        wget https://github.com/skypjack/entt/archive/refs/tags/v3.13.2.zip
        unzip -q v3.13.2.zip
        rm v3.13.2.zip
        mv entt-3.13.2 entt
    fi

    if [ -d "entt" ]; then
        echo "Building Entt documentation ..."

        # require freetype2 and capstone and sdl2
        pushd entt/build || exit
        cmake .. -DENTT_BUILD_DOCS=ON
        make
        popd || exit
    fi

    # shellcheck disable=SC2164
    popd || return 1
}

fetch_emscripten() {
    local output_name="$1"
    local project_path="$2"

    # If required, download and configure the Emscripten SDK into the third-party folder.
    pushd libs/third-party || return 1
    if [ ! -d "$output_name" ]; then
        echo "------ Fetching Emscripten SDK ..."

        # Download the Emscripten SDK as a zip file from GitHub.
        wget -O "$output_name".zip "$project_path"

        # Unzip the Emscripten SDK.
        unzip -q "$output_name".zip

        # Find the newly extracted top-level directory
        extracted_dir=$(zipinfo -1 "$output_name.zip" | head -1 | cut -d/ -f1)

        # Rename it to 'emscripten'.
        mv "$extracted_dir" "$output_name"

        # Clean up the zip file we downloaded.
        rm "$output_name".zip
    fi
    popd || return 1

    # ideally we use 4.0.1
    pushd libs/third-party/"$output_name" || return 1
    #        echo "Updating Emscripten SDK ..."
    #        ./emsdk update

    echo "------ Installing latest Emscripten SDK ..."
    ./emsdk install latest

    echo "------ Activating latest Emscripten SDK ..."
    ./emsdk activate latest

    echo "------ Configuring Emscripten environment variables"
    # shellcheck source=/dev/null
    source ./emsdk_env.sh

    echo "------ Emscripten version"
    emcc --version
    popd || return 1
}

# linux ------------------------------------------------------------------------------------

fetch_third_party_lib_physx() {
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "physx" ]; then
        echo "Fetching PhysX 5.0"
        git clone https://github.com/akiramujawar/PhysX.git physx
    fi
    # shellcheck disable=SC2164
    popd || return 1

    # linux-aarch64 | linux
    pushd libs/third-party/physx/physx || exit
    ./generate_projects.sh linux-clang

    echo "Compiling linux-clang-release"
    pushd compiler/linux-clang-release || exit
    make clean
    make -j4
    popd || exit
    popd || exit
}

# web ------------------------------------------------------------------------------------

fetch_third_party_lib_physx_web() {
    fetch_emscripten "emscripten-4-0-1" "https://github.com/emscripten-core/emsdk/archive/refs/tags/4.0.1.zip"

    use_emscripten_env
    verify_third_party_folder_exists

    # shellcheck disable=SC2164
    pushd libs/third-party || return 1
    if [ ! -d "physx" ]; then
        echo "Fetching PhysX 5.0"
        git clone https://github.com/akiramujawar/PhysX.git physx
    fi
    # shellcheck disable=SC2164
    popd || return 1

    # linux-aarch64 | linux
    pushd libs/third-party/physx/physx || exit
    echo "----------------------------Version"
    emcc --version

    echo "----------------------------Generate"
    echo "Generating project"
    ./generate_projects.sh emscripten

    echo "----------------------------Emscripten"
    echo "Compiling Emscripten PhysX"
    pushd compiler/emscripten-release || exit
    make clean
    #        make -j8 # use multiple threads to build (faster)
    make -j1 VERBOSE=1 # use single thread to build
    popd || exit
    popd || exit
}

# macos ------------------------------------------------------------------------------------

# MacOS Lib's
fetch_framework_sdl2() {
    verify_frameworks_folder_exists

    # shellcheck disable=SC2164
    pushd libs/Frameworks || return 1
    if [ ! -d "SDL2.framework" ]; then
        # Download the .dmg file from the SDL2 download site.
        wget https://github.com/libsdl-org/SDL/releases/download/release-2.30.11/SDL2-2.30.11.dmg

        echo "Mounting DMG file ..."
        hdiutil attach SDL2-2.30.11.dmg

        echo "Copying SDL2.framework from DMG file into the current folder ..."
        cp -R /Volumes/SDL2/SDL2.framework .

        echo "Unmounting DMG file ..."
        hdiutil detach /Volumes/SDL2

        echo "Deleting DMG file ..."
        rm SDL2-2.30.11.dmg

        # Navigate into the SDL2.framework folder.
        # shellcheck disable=SC2164
        pushd SDL2.framework || return 1
        echo "Code signing SDL2.framework ..."
        codesign -f -s - SDL2
        # shellcheck disable=SC2164
        popd || return 1
    else
        echo "SDL 2 Frameworks already exists..."
    fi

    # shellcheck disable=SC2164
    popd || return 1
}

fetch_framework_sdl2_image() {
    verify_frameworks_folder_exists

    # shellcheck disable=SC2164
    pushd libs/Frameworks || return 1
    if [ ! -d "SDL2_image.framework" ]; then
        echo "Fetching SDL2_image framework from: https://www.libsdl.org/projects/SDL_image/release/SDL2_image-2.0.4.dmg"
        wget https://www.libsdl.org/projects/SDL_image/release/SDL2_image-2.0.4.dmg

        echo "Attaching DMG file ..."
        hdiutil attach SDL2_image-2.0.4.dmg

        echo "Copying SDL2_image.framework from DMG file ..."
        cp -R /Volumes/SDL2_image/SDL2_image.framework .

        echo "Detaching DMG file ..."
        hdiutil detach /Volumes/SDL2_image
        rm SDL2_image-2.0.4.dmg

        # We need to code sign a couple of binaries to avoid Xcode errors
        # shellcheck disable=SC2164
        pushd SDL2_image.framework/Versions/A/Frameworks/webp.framework || return 1
        echo "Code signing SDL2_image.framework / Frameworks / webp.framework ..."
        codesign -f -s - webp
        # shellcheck disable=SC2164
        popd || return 1

        # shellcheck disable=SC2164
        pushd SDL2_image.framework || return 1
        echo "Code signing SDL2_image.framework ..."
        codesign -f -s - SDL2_image
        # shellcheck disable=SC2164
        popd || return 1
    fi
    # shellcheck disable=SC2164
    popd || return 1
}

#------------------------------------------------------------------------------------

verify_build_folder_exists() {
    echo "Checking for build folder"
    local platform=$1

    if [ ! -d "builds" ]; then
        mkdir builds
    fi

    pushd builds || exit
    if [ ! -d "$platform" ]; then
        mkdir "$platform"
    fi
    popd || exit
}

clean_ninja_folder() { #clean_build_folder
    local platform=$1

    echo "Cleaning build folder"

    rm -r installer/platforms/"$platform"/build/*
}

clean_build_folder() { #clean_out_folder
    local platform=$1

    echo "Deleting files from previous build..."

    # Find and remove all files and directories except the one to keep
    if find builds/"$platform"/ -mindepth 1 ! -name imgui.ini -exec rm -rf {} +; then
        echo "Cleanup completed successfully."
    else
        echo "Cleanup failed."
    fi
    #  rm -r builds/"$platform"/*
}

#------------------------------------------------------------------------------------
