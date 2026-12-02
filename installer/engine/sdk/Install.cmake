set(MEOW_RUNTIME_DATA "${PROJECT_SOURCE_DIR}/engine")
set(MEOW_RUNTIME_FRAMEWORKS "${PROJECT_SOURCE_DIR}/libs/Frameworks")
set_target_properties(
    MeowEngineAPI
    PROPERTIES MEOW_RUNTIME_DATA "${MEOW_RUNTIME_DATA}"
               MEOW_RUNTIME_SHADERS "${MEOW_RUNTIME_DATA}/shaders/compiled"
               MEOW_RUNTIME_FRAMEWORKS "${MEOW_RUNTIME_FRAMEWORKS}"
               MEOW_EDITOR_CONFIG "${PROJECT_SOURCE_DIR}/engine/examples/Editor.yml"
)
include("${CMAKE_CURRENT_LIST_DIR}/StageRuntime.cmake")
if(NOT EMSCRIPTEN AND NOT APPLE)
    return()
endif()

set(sdk_targets MeowEngine ImGui YamlCPP)
if(EMSCRIPTEN)
    set(physx_lib "${third_party_dir}/physx/physx/bin/emscripten/release")
    set(physx_archives "${physx_lib}/libPhysX_static.a" "${physx_lib}/libPhysXCommon_static.a"
                       "${physx_lib}/libPhysXFoundation_static.a" "${physx_lib}/libPhysXExtensions_static.a"
    )
    set(MEOW_SDK_PLATFORM web)
else()
    list(APPEND sdk_targets TracyClient nfd)
    set(physx_archives "${PHYSX_LIBRARY}" "${PHYSX_COMMON_LIB}" "${PHYSX_FOUNDATION_LIB}" "${PHYSX_EXTENSIONS_LIB}")
    set(MEOW_SDK_PLATFORM macos-x86_64)
endif()

set(MEOW_SDK_ARCHIVES "")
foreach(target IN LISTS sdk_targets)
    list(APPEND MEOW_SDK_ARCHIVES "$<TARGET_FILE_NAME:${target}>")
    install(
        FILES "$<TARGET_FILE:${target}>"
        DESTINATION lib
        COMPONENT MeowEngineSDK
    )
endforeach()
foreach(archive IN LISTS physx_archives)
    get_filename_component(archive_name "${archive}" NAME)
    list(APPEND MEOW_SDK_ARCHIVES "${archive_name}")
    install(
        FILES "${archive}"
        DESTINATION lib
        COMPONENT MeowEngineSDK
    )
endforeach()

configure_file(
    "${CMAKE_CURRENT_LIST_DIR}/MeowEngineConfig.cmake.in" "${CMAKE_CURRENT_BINARY_DIR}/MeowEngineConfig.cmake.in" @ONLY
)
file(
    GENERATE
    OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/sdk/$<CONFIG>/MeowEngineConfig.cmake"
    INPUT "${CMAKE_CURRENT_BINARY_DIR}/MeowEngineConfig.cmake.in"
)
install(
    FILES "${CMAKE_CURRENT_BINARY_DIR}/sdk/$<CONFIG>/MeowEngineConfig.cmake"
          "${CMAKE_CURRENT_LIST_DIR}/StageRuntime.cmake"
    DESTINATION lib/cmake/MeowEngine
    COMPONENT MeowEngineSDK
)

install(
    FILES "${PROJECT_SOURCE_DIR}/engine/include/Public/Application.hpp"
    DESTINATION include/Public
    COMPONENT MeowEngineSDK
)
# Keep one copy of the runtime data in the SDK. The editor can use it directly.
install(
    DIRECTORY "${MEOW_RUNTIME_DATA}/assets/"
    DESTINATION bin/engine/assets
    COMPONENT MeowEngineSDK
    PATTERN ".DS_Store" EXCLUDE
)
install(
    DIRECTORY "${MEOW_RUNTIME_DATA}/shaders/compiled/"
    DESTINATION bin/engine/shaders
    COMPONENT MeowEngineSDK
)
install(
    FILES "${PROJECT_SOURCE_DIR}/engine/examples/Editor.yml"
    DESTINATION bin/engine
    COMPONENT MeowEngineSDK
)
if(NOT EMSCRIPTEN)
    install(
        DIRECTORY "${MEOW_RUNTIME_FRAMEWORKS}/SDL2.framework" "${MEOW_RUNTIME_FRAMEWORKS}/SDL2_image.framework"
        DESTINATION bin/engine/dependencies/Frameworks
        COMPONENT MeowEngineSDK
        USE_SOURCE_PERMISSIONS
    )
    install(
        PROGRAMS "${CMAKE_CURRENT_LIST_DIR}/meow-export"
        DESTINATION bin
        COMPONENT MeowEngineSDK
    )
    if(TARGET MeowStandalone)
        install(TARGETS MeowStandalone RUNTIME DESTINATION bin COMPONENT MeowEngineSDK)
    endif()
endif()
