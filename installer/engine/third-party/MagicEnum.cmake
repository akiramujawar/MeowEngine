#include_directories(${third_party_dir}/magic-enum/include/magic_enum)

add_library(MagicEnum INTERFACE)

target_include_directories(MagicEnum INTERFACE ${third_party_dir}/magic-enum/include/magic_enum)

target_link_libraries(MeowEngine PUBLIC MagicEnum)
