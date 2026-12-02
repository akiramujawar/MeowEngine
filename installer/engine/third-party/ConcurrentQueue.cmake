#include_directories(${third_party_dir}/concurrentqueue)

#target_include_directories(
#    MeowEngine
#    PUBLIC
#    ${third_party_dir}/concurrentqueue
#)

add_library(ConcurrentQueue INTERFACE)

target_include_directories(ConcurrentQueue INTERFACE ${third_party_dir}/concurrentqueue)

#target_include_directories(
#    MeowEngine
#    PUBLIC
#    ${third_party_dir}/concurrentqueue
#)

target_link_libraries(MeowEngine PUBLIC ConcurrentQueue)
