#include_directories(${third_party_dir}/nativefiledialog/src/include)

#add_library(TinyObjectLoader INTERFACE)
#
#target_include_directories(
#    TinyObjectLoader
#    INTERFACE
#    ${third_party_dir}/tiny-obj-loader
#)
#
#target_link_libraries(
#    MeowEngine
#    PRIVATE
#    TinyObjectLoader
#)

add_subdirectory(${third_party_dir}/nativefiledialog ${CMAKE_BINARY_DIR}/nativefiledialog-build)

target_link_libraries(MeowEngine PRIVATE nfd)
