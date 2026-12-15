# Pandory DX build of SDLPoP. Included from src/CMakeLists.txt when -DPANDORY=ON.
# SDL 2.0.7 + SDL2_image 2.0.1 headers (see ports/pandory/build.sh) and the device's own libraries.
set(PANDORY_SDK "/opt/pandorydx" CACHE PATH "pandorydx-toolchain checkout")
set(PANDORY_SDL2_INCLUDE "" CACHE PATH "folder with SDL2/SDL.h and SDL2/SDL_image.h (2.0.7 / 2.0.1)")
set(PANDORY_LIBS "${PANDORY_SDK}/libraries_from_pandoradx")
if(NOT EXISTS "${PANDORY_SDL2_INCLUDE}/SDL2/SDL.h")
    message(FATAL_ERROR "PANDORY_SDL2_INCLUDE must hold SDL2/SDL.h (SDL 2.0.7 headers); run ports/pandory/build.sh")
endif()
if(NOT EXISTS "${PANDORY_LIBS}/libSDL2-2.0.so.0")
    message(FATAL_ERROR "${PANDORY_LIBS}/libSDL2-2.0.so.0 not found: check PANDORY_SDK")
endif()

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
list(REMOVE_ITEM SOURCE_FILES icon.rc)
add_definitions(-D_GNU_SOURCE=1 -DPANDORY)
include_directories("${PANDORY_SDL2_INCLUDE}" "${PANDORY_SDL2_INCLUDE}/SDL2")
add_executable(prince ${SOURCE_FILES})
target_link_libraries(prince
    "${PANDORY_LIBS}/libSDL2-2.0.so.0"
    "${PANDORY_LIBS}/libSDL2_image-2.0.so.0"
    m pthread dl)
target_link_libraries(prince -Wl,-rpath-link,${PANDORY_LIBS} -Wl,--allow-shlib-undefined -s)
set_target_properties(prince PROPERTIES SKIP_BUILD_RPATH ON)
