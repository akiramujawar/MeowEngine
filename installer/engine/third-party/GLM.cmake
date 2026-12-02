#include_directories(${third_party_dir}/glm)

add_library(GLM INTERFACE)

target_include_directories(GLM INTERFACE ${third_party_dir}/glm)

target_link_libraries(MeowEngine PUBLIC GLM)
