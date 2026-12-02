if(EMSCRIPTEN)
    include_directories(${third_party_dir}/SDL/include)
    include_directories(${third_party_dir}/SDL2_image)

    # link for compiling
    target_compile_options(MeowEngine PUBLIC "-sUSE_SDL=2" "-sUSE_SDL_IMAGE=2")

    # link to final wasm target
    target_link_options(MeowEngine INTERFACE "-sUSE_SDL=2" -sUSE_SDL_IMAGE=2 -sSDL2_IMAGE_FORMATS=['png','jpg'])
elseif(APPLE)
    add_library(SDL_Framework INTERFACE)

    target_include_directories(
        SDL_Framework
        INTERFACE ${third_party_dir}/SDL/include ${third_party_dir}/SDL2_image
                  ${library_dir}/Frameworks/SDL2.framework/Headers
                  ${library_dir}/Frameworks/SDL2_image.framework/Headers
    )

    target_link_options(SDL_Framework INTERFACE "-F${library_dir}/Frameworks")

    target_link_libraries(SDL_Framework INTERFACE "-framework SDL2" "-framework SDL2_image")

    target_link_libraries(MeowEngine PRIVATE SDL_Framework)
endif()
