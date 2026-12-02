#include_directories(${third_party_dir}/imgui)
#include_directories(${third_party_dir}/imgui/backends)

add_library(
    ImGui STATIC
    ${third_party_dir}/imgui/imgui.cpp
    ${third_party_dir}/imgui/imgui_draw.cpp
    ${third_party_dir}/imgui/imgui_tables.cpp
    ${third_party_dir}/imgui/imgui_widgets.cpp
    # Optional
    ${third_party_dir}/imgui/imgui_demo.cpp
    # Backends
    ${third_party_dir}/imgui/backends/imgui_impl_sdl2.cpp
    ${third_party_dir}/imgui/backends/imgui_impl_opengl3.cpp
)

target_include_directories(ImGui PUBLIC ${third_party_dir}/imgui ${third_party_dir}/imgui/backends)

if(EMSCRIPTEN)
    target_compile_options(ImGui PRIVATE "-sUSE_SDL=2")

    target_link_options(ImGui PRIVATE "-sUSE_SDL=2")
elseif(APPLE)
    target_link_libraries(ImGui PUBLIC SDL_Framework ${OPENGL_LIBRARIES})
endif()

target_link_libraries(MeowEngine PUBLIC ImGui)
