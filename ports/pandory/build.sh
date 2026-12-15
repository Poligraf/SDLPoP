#!/bin/sh
# Build SDLPoP for the Pandory DX. Usage: sh ports/pandory/build.sh [--sdk /opt/pandorydx]
# Needs: cmake, ninja (or make), git. Fetches SDL 2.0.7 + SDL_image 2.0.1 HEADERS once into ports/.cache-like folder.
set -e
SDK=/opt/pandorydx
[ "$1" = "--sdk" ] && SDK=$2
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/../.." && pwd)
CACHE=${PANDORY_CACHE:-$ROOT/build/downloads}
mkdir -p "$CACHE"
if [ ! -f "$CACHE/inc/SDL2/SDL.h" ]; then
    rm -rf "$CACHE/sdl207" "$CACHE/sdlimg"
    git clone -q --depth 1 --branch release-2.0.7 https://github.com/libsdl-org/SDL "$CACHE/sdl207"
    git clone -q --depth 1 --branch release-2.0.1 https://github.com/libsdl-org/SDL_image "$CACHE/sdlimg"
    mkdir -p "$CACHE/inc/SDL2"
    cp "$CACHE"/sdl207/include/*.h "$CACHE/inc/SDL2/"
    cp "$CACHE/sdlimg/SDL_image.h" "$CACHE/inc/SDL2/"
fi
G=; command -v ninja >/dev/null 2>&1 && G="-G Ninja"
L=; command -v ccache >/dev/null 2>&1 && L="-DCMAKE_C_COMPILER_LAUNCHER=ccache"
cmake -S "$ROOT/src" -B "$ROOT/build/pandory" $G $L \
    -DCMAKE_TOOLCHAIN_FILE="$HERE/linaro_armhf.cmake" -DPANDORY=ON -DPANDORY_SDK="$SDK" \
    -DPANDORY_SDL2_INCLUDE="$CACHE/inc" -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build "$ROOT/build/pandory" --target prince
echo "Done: $ROOT/build/pandory/bin/prince"
