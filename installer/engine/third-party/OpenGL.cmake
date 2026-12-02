if(EMSCRIPTEN)
    target_link_options(MeowEngine INTERFACE "-sUSE_WEBGL2=1")
elseif(APPLE)
    find_package(OpenGL REQUIRED)

    add_library(OpenGL_Framework INTERFACE)

    target_link_options(OpenGL_Framework INTERFACE "-F${library_dir}/Frameworks")

    target_link_libraries(OpenGL_Framework INTERFACE "-framework OpenGL")

    target_link_libraries(MeowEngine PRIVATE ${OPENGL_LIBRARIES} OpenGL_Framework)
endif()
