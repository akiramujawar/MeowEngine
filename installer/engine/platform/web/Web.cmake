message(STATUS "Configuring web launcher")

#  ----- Link assets
message(STATUS "Linking sandbox & engine assets to wasm")

target_link_options(
    MeowStandalone
    PRIVATE
    "--preload-file=${PROJECT_SOURCE_DIR}/engine/assets@/engine/assets"
    "--preload-file=${PROJECT_SOURCE_DIR}/engine/shaders/compiled@/engine/shaders"
    "--preload-file=${PROJECT_PATH}/assets@/assets"
    "--preload-file=${PROJECT_PATH}/shaders/compiled@/shaders"
    "--preload-file=${PROJECT_PATH}/Editor.yml@/Editor.yml"
    "--preload-file=${PROJECT_PATH}/Sandbox.yml@/Sandbox.yml"
)

target_link_options(MeowStandalone PRIVATE -sALLOW_MEMORY_GROWTH=1)

add_custom_command(
    TARGET MeowStandalone
    POST_BUILD
    COMMENT "Stage the browser launcher"
    WORKING_DIRECTORY "${PROJECT_PATH}"
    COMMAND ${CMAKE_COMMAND} -E env "ENGINE_PATH=${PROJECT_SOURCE_DIR}" "${installer_dir}/cmake-post-build.sh" -p web
    VERBATIM
)
