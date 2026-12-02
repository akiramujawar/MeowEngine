#include_directories(${third_party_dir}/entt/single_include/entt)

add_library(Entt INTERFACE)

target_include_directories(Entt INTERFACE ${third_party_dir}/entt/single_include/entt)

target_link_libraries(MeowEngine PUBLIC Entt)
