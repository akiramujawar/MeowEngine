cmake_minimum_required(VERSION 4.1)
project(MeowClient LANGUAGES OBJCXX)

set(CMAKE_OBJCXX_STANDARD 17)
set(CMAKE_OBJCXX_STANDARD_REQUIRED ON)

if(NOT APPLE)
    message(FATAL_ERROR "MeowClient currently uses macOS AppKit")
endif()

find_library(COCOA_FRAMEWORK Cocoa REQUIRED)
find_library(FOUNDATION_FRAMEWORK Foundation REQUIRED)

add_library(MeowClientProjects STATIC source/ProjectLauncher.mm)
target_compile_options(MeowClientProjects PUBLIC -fobjc-arc)
target_include_directories(MeowClientProjects PUBLIC source)
target_link_libraries(MeowClientProjects PUBLIC "${FOUNDATION_FRAMEWORK}")

add_executable(MeowClient MACOSX_BUNDLE source/Main.mm)
target_link_libraries(MeowClient PRIVATE MeowClientProjects "${COCOA_FRAMEWORK}")
set_target_properties(
    MeowClient
    PROPERTIES MACOSX_BUNDLE_BUNDLE_NAME "MeowClient"
               MACOSX_BUNDLE_GUI_IDENTIFIER "com.meowengine.client"
               MACOSX_BUNDLE_SHORT_VERSION_STRING "1.0"
               MACOSX_BUNDLE_BUNDLE_VERSION "1"
)
install(TARGETS MeowClient BUNDLE DESTINATION .)

include(CTest)
if(BUILD_TESTING)
    add_executable(MeowClientTests tests/ProjectLauncherTests.mm)
    target_link_libraries(MeowClientTests PRIVATE MeowClientProjects)
    add_test(NAME MeowClient.ProjectLauncher COMMAND MeowClientTests)
endif()
