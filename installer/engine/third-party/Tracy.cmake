#include_directories(${third_party_dir}/tracy/public/tracy)

add_library(
    TracyClient STATIC ${third_party_dir}/tracy/public/TracyClient.cpp
                       ${third_party_dir}/tracy/public/tracy/TracyOpenCL.hpp
)

target_include_directories(TracyClient PUBLIC ${third_party_dir}/tracy/public/tracy)

target_compile_definitions(TracyClient PUBLIC TRACY_ENABLE=1)

target_link_libraries(MeowEngine PUBLIC OpenCL::OpenCL TracyClient ${CMAKE_DL_LIBS})
