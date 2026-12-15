#!/bin/sh
# Host-native picture test (CLAUDE.md 5.3): builds the game with the PC's SDL2, runs it in a window of each size
# and checks the picture. Usage: sh ports/pandory/tests/scaling_test.sh [WxH ...]   (default: 640x480 1280x720)
# Needs gcc, SDL2, SDL2_image (dev files) and python3. Output in build/scaling_test/.
set -e
ROOT=$(cd "$(dirname "$0")/../../.." && pwd); OUT=$ROOT/build/scaling_test; mkdir -p "$OUT"
cc -std=c99 -O1 -D_GNU_SOURCE -DPANDORY -DPANDORYPOP_SCALING_TEST $(pkg-config --cflags sdl2 SDL2_image) \
   $(ls "$ROOT"/src/*.c) -o "$OUT/prince_host" $(pkg-config --libs sdl2 SDL2_image) -lm 2>"$OUT/cc.log" || { tail -20 "$OUT/cc.log"; exit 1; }
[ $# -gt 0 ] || set -- 640x480 1280x720
FAIL=0
for SZ in "$@"; do
  for MODE in integer fit stretch; do
    N=${SZ}_$MODE; rm -f "$OUT/$N".ppm "$OUT/$N".src
    ( cd "$ROOT" && SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy SDL_RENDER_DRIVER=software \
        PANDORYPOP_SCALE=$MODE PANDORYPOP_TEST_SIZE=$SZ PANDORYPOP_TEST_OUT="$OUT/$N" PANDORYPOP_TEST_FRAME=${FRAME:-400} \
        timeout 120 "$OUT/prince_host" > "$OUT/$N.log" 2>&1 ) || true
    grep -h '^display:' "$OUT/$N.log" | head -1
    python3 -I "$(dirname "$0")/check_picture.py" "$OUT/$N.ppm" "$OUT/$N.src" $MODE || FAIL=1
  done
done
[ $FAIL = 0 ] && echo "scaling test OK" || { echo "scaling test FAILED"; exit 1; }
