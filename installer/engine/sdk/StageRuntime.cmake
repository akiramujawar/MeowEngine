# Configure an executable that runs from a staged native runtime directory.
function(meow_stage_native_runtime target)
    cmake_parse_arguments(PARSE_ARGV 1 stage "EDITOR" "" "")
    if(NOT APPLE OR EMSCRIPTEN)
        message(FATAL_ERROR "Native runtime staging currently supports macOS")
    endif()

    get_target_property(meow_runtime_data MeowEngine::Engine MEOW_RUNTIME_DATA)
    get_target_property(meow_runtime_shaders MeowEngine::Engine MEOW_RUNTIME_SHADERS)
    get_target_property(meow_runtime_frameworks MeowEngine::Engine MEOW_RUNTIME_FRAMEWORKS)
    set_target_properties(
        "${target}" PROPERTIES BUILD_RPATH "@loader_path/engine/dependencies/Frameworks"
                               INSTALL_RPATH "@loader_path/engine/dependencies/Frameworks"
    )
    add_custom_command(
        TARGET "${target}"
        POST_BUILD
        COMMENT "Stage runtime files for ${target}"
        COMMAND ${CMAKE_COMMAND} -E copy_directory "${meow_runtime_data}/assets"
                "$<TARGET_FILE_DIR:${target}>/engine/assets"
        COMMAND ${CMAKE_COMMAND} -E copy_directory "${meow_runtime_shaders}"
                "$<TARGET_FILE_DIR:${target}>/engine/shaders"
        COMMAND ${CMAKE_COMMAND} -E make_directory "$<TARGET_FILE_DIR:${target}>/engine/dependencies/Frameworks"
        COMMAND /usr/bin/ditto "${meow_runtime_frameworks}/SDL2.framework"
                "$<TARGET_FILE_DIR:${target}>/engine/dependencies/Frameworks/SDL2.framework"
        COMMAND /usr/bin/ditto "${meow_runtime_frameworks}/SDL2_image.framework"
                "$<TARGET_FILE_DIR:${target}>/engine/dependencies/Frameworks/SDL2_image.framework"
        VERBATIM
    )
    if(stage_EDITOR)
        get_target_property(editor_config MeowEngine::Engine MEOW_EDITOR_CONFIG)
        add_custom_command(
            TARGET "${target}"
            POST_BUILD
        COMMENT "Stage runtime files for ${target}"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different "${editor_config}"
                    "$<TARGET_FILE_DIR:${target}>/engine/Editor.yml"
            VERBATIM
        )
        return()
    endif()

    install(TARGETS "${target}" RUNTIME DESTINATION . COMPONENT MeowGame)
    install(
        DIRECTORY "${meow_runtime_frameworks}/SDL2.framework" "${meow_runtime_frameworks}/SDL2_image.framework"
        DESTINATION engine/dependencies/Frameworks
        COMPONENT MeowGame
        USE_SOURCE_PERMISSIONS
    )
    install(
        DIRECTORY "${meow_runtime_data}/assets/"
        DESTINATION engine/assets
        COMPONENT MeowGame
        PATTERN ".DS_Store" EXCLUDE
    )
    install(
        DIRECTORY "${meow_runtime_shaders}/"
        DESTINATION engine/shaders
        COMPONENT MeowGame
    )
endfunction()
