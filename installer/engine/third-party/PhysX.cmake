#include_directories(${third_party_dir}/physx/physx/include)

add_library(PhysX INTERFACE)

target_include_directories(PhysX INTERFACE ${third_party_dir}/physx/physx/include)

target_link_libraries(MeowEngine PUBLIC PhysX)

if(EMSCRIPTEN)
    set(physx_lib "${third_party_dir}/physx/physx/bin/emscripten/release")

    target_link_libraries(
        MeowEngine PUBLIC "${physx_lib}/libPhysX_static.a" "${physx_lib}/libPhysXCommon_static.a"
                          "${physx_lib}/libPhysXFoundation_static.a" "${physx_lib}/libPhysXExtensions_static.a"
    )
elseif(APPLE)
    find_library(
        PHYSX_LIBRARY
        NAMES libPhysX_static_64.a
        PATHS ${third_party_dir}/physx/physx/bin/linux.x86_64/release
    )

    find_library(
        PHYSX_COMMON_LIB
        NAMES libPhysXCommon_static_64.a
        PATHS ${third_party_dir}/physx/physx/bin/linux.x86_64/release
    )

    find_library(
        PHYSX_FOUNDATION_LIB
        NAMES libPhysXFoundation_static_64.a
        PATHS ${third_party_dir}/physx/physx/bin/linux.x86_64/release
    )

    find_library(
        PHYSX_EXTENSIONS_LIB
        NAMES libPhysXExtensions_static_64.a
        PATHS ${third_party_dir}/physx/physx/bin/linux.x86_64/release
    )

    target_link_libraries(
        MeowEngine PUBLIC ${PHYSX_LIBRARY} ${PHYSX_COMMON_LIB} ${PHYSX_FOUNDATION_LIB} ${PHYSX_EXTENSIONS_LIB}
    )
endif()
