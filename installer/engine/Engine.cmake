cmake_minimum_required(VERSION 4.1)

# ----- Set Paths
set(library_dir ${PROJECT_SOURCE_DIR}/libs)
set(settings_dir ${PROJECT_SOURCE_DIR}/engine/settings)
set(include_dir ${PROJECT_SOURCE_DIR}/engine/include)
set(tools_dir ${PROJECT_SOURCE_DIR}/engine/tools)
set(tests_dir ${PROJECT_SOURCE_DIR}/engine/tests)

## move this to Sandbox later
#if(NOT PROJECT_PATH)
#    set(PROJECT_PATH ${PROJECT_SOURCE_DIR}/engine/examples)
#endif()

# Set output directory for builds
#set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${PROJECT_PATH}/builds/${BUILD_PLATFORM})
#set(CMAKE_BUILD_RPATH "@loader_path/dependencies/Frameworks")
#set(CMAKE_INSTALL_RPATH "@loader_path/dependencies/Frameworks")

message("directory-----------------------------------")
message(${installer_dir})

# ----- Sources
file(GLOB_RECURSE cpp_sources CONFIGURE_DEPENDS ${main_source_dir}/*.cpp)

set(m_sources)
if(APPLE AND NOT EMSCRIPTEN)
    file(GLOB_RECURSE m_sources CONFIGURE_DEPENDS ${main_source_dir}/platform/backends/mac/*.m)
endif()

file(GLOB_RECURSE settings_sources CONFIGURE_DEPENDS ${settings_dir}/*.cpp)

file(GLOB_RECURSE include_sources CONFIGURE_DEPENDS ${include_dir}/*.cpp)

file(GLOB_RECURSE tools_sources CONFIGURE_DEPENDS ${tools_dir}/*.cpp)

# ----- Recursive include directories
set(all_include_dirs)

foreach(root_dir ${main_source_dir} ${settings_dir} ${include_dir} ${tools_dir} ${tests_dir})
    list(APPEND all_include_dirs ${root_dir})

    file(GLOB_RECURSE root_entries CONFIGURE_DEPENDS "${root_dir}/*")

    foreach(entry ${root_entries})
        get_filename_component(dir "${entry}" DIRECTORY)

        if(IS_DIRECTORY "${dir}")
            list(APPEND all_include_dirs "${dir}")
        endif()
    endforeach()
endforeach()

list(REMOVE_DUPLICATES all_include_dirs)

# ----- Add our main engine executable & link it
add_library(MeowEngine STATIC ${cpp_sources} ${settings_sources} ${include_sources} ${tools_sources} ${m_sources})

target_include_directories(MeowEngine PUBLIC ${all_include_dirs})

# ----- Run third-party cmake to link all the libraries
add_subdirectory("${PROJECT_SOURCE_DIR}/installer/engine/third-party" "${CMAKE_CURRENT_BINARY_DIR}/third-party")
