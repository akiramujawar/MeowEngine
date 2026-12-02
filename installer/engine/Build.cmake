set(BUILD_PLATFORM
    "console"
    CACHE STRING "Build type"
)
option(MEOW_BUILD_LAUNCHER "Build the example/editor launcher" ON)
option(MEOW_BUILD_TESTS "Build and register Engine tests" OFF)

set(CMAKE_OSX_ARCHITECTURES "x86_64")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -std=c++17 -fexceptions")

set(third_party_dir "${PROJECT_SOURCE_DIR}/libs/third-party")
set(main_source_dir "${PROJECT_SOURCE_DIR}/engine/source")
set(installer_dir "${CMAKE_CURRENT_LIST_DIR}/platform/${BUILD_PLATFORM}")

include("${CMAKE_CURRENT_LIST_DIR}/Engine.cmake")
set(meow_public_include "${CMAKE_CURRENT_BINARY_DIR}/consumer-include")
configure_file(
    "${PROJECT_SOURCE_DIR}/engine/include/Public/Application.hpp" "${meow_public_include}/Public/Application.hpp"
    COPYONLY
)
add_library(MeowEngineAPI INTERFACE)
target_link_libraries(MeowEngineAPI INTERFACE "$<LINK_ONLY:MeowEngine>")
target_include_directories(MeowEngineAPI INTERFACE "${meow_public_include}")
target_compile_features(MeowEngineAPI INTERFACE cxx_std_17)
add_library(MeowEngine::Engine ALIAS MeowEngineAPI)

if(BUILD_PLATFORM STREQUAL "console")
    target_compile_definitions(MeowEngine PUBLIC __ENABLE_TRACY__ __SINGLE_THREAD__)
    if(APPLE)
        target_link_libraries(
            MeowEngine PRIVATE "-framework AppKit" "-framework Foundation" "-framework UniformTypeIdentifiers"
                               "-framework Cocoa"
        )
    endif()
elseif(BUILD_PLATFORM STREQUAL "web")
    target_compile_definitions(MeowEngine PUBLIC __SINGLE_THREAD__ __WEB__)
elseif(BUILD_PLATFORM STREQUAL "mac")
    include("${installer_dir}/Mac.cmake")
else()
    message(FATAL_ERROR "Unknown BUILD_PLATFORM: ${BUILD_PLATFORM}")
endif()

if(MEOW_BUILD_TESTS)
    if(EMSCRIPTEN)
        message(FATAL_ERROR "MEOW_BUILD_TESTS currently requires a native build")
    endif()
    enable_testing()
    add_subdirectory(engine/tests)
endif()

if(MEOW_BUILD_LAUNCHER)
    if(NOT PROJECT_PATH)
        set(PROJECT_PATH "${PROJECT_SOURCE_DIR}/engine/examples")
    endif()

    include("${CMAKE_CURRENT_LIST_DIR}/Sandbox.cmake")
    add_executable(MeowStandalone "${main_source_dir}/Main.mm")
    set_target_properties(MeowStandalone PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_PATH}/builds/${BUILD_PLATFORM}")
    target_link_libraries(MeowStandalone PRIVATE MeowEngine Sandbox)

    if(BUILD_PLATFORM STREQUAL "console")
        include("${installer_dir}/Console.cmake")
    elseif(BUILD_PLATFORM STREQUAL "web")
        include("${installer_dir}/Web.cmake")
    endif()
endif()

include("${CMAKE_CURRENT_LIST_DIR}/sdk/Install.cmake")
