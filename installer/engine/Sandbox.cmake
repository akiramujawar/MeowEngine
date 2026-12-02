# ----- Set Paths
set(sandbox_directory ${PROJECT_PATH}/source)

# ----- Recursive include directories
set(all_include_dirs)

file(GLOB_RECURSE sandbox_sources CONFIGURE_DEPENDS ${sandbox_directory}/*.cpp)

foreach(root_dir ${sandbox_directory})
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

# ----- Create library and link to MeowEngine
# NOTE: check on this. ideally we need to link it to MeowStandalone
if(sandbox_sources)
    add_library(Sandbox STATIC ${sandbox_sources})

    # link meowengine to sandbox
    target_link_libraries(Sandbox PUBLIC MeowEngine)
else()
    add_library(Sandbox INTERFACE)

    # link meowengine to sandbox
    target_link_libraries(Sandbox INTERFACE MeowEngine)
endif()
