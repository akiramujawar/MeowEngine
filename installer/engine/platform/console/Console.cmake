if(APPLE)
    set_target_properties(
        MeowStandalone PROPERTIES BUILD_RPATH "@loader_path/engine/dependencies/Frameworks"
                                  INSTALL_RPATH "@loader_path/engine/dependencies/Frameworks"
    )
endif()

add_custom_target(
    MeowConsoleStage
    COMMENT "Stage the native editor runtime"
    WORKING_DIRECTORY "${PROJECT_PATH}"
    COMMAND ${CMAKE_COMMAND} -E env "ENGINE_PATH=${PROJECT_SOURCE_DIR}" "${installer_dir}/cmake-post-build.sh"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${PROJECT_SOURCE_DIR}/engine/examples/Editor.yml"
            "${PROJECT_PATH}/builds/console/engine/Editor.yml"
    VERBATIM
)
add_dependencies(MeowStandalone MeowConsoleStage)
