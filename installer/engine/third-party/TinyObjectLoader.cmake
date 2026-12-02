#include_directories(${third_party_dir}/tiny-obj-loader)

add_library(TinyObjectLoader INTERFACE)

target_include_directories(TinyObjectLoader INTERFACE ${third_party_dir}/tiny-obj-loader)

target_link_libraries(MeowEngine PRIVATE TinyObjectLoader)
