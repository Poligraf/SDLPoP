#!/bin/sh
# Host-native playability test (CLAUDE.md 5.3, playbook 8.5): every cabinet button is pushed through the game's own input
# path (real SDL key events, then the Pandory key map) in a PC build, and the game's state is checked: the controls it
# computes, where the kid goes, the save file, the menu, the quit. Usage: sh ports/pandory/tests/buttons_test.sh
# Needs gcc, SDL2, SDL2_image (dev files) and python3. About 1-2 minutes (the game runs in real time). Output: build/buttons_test/.
set -e
ROOT=$(cd "$(dirname "$0")/../../.." && pwd); HERE=$(cd "$(dirname "$0")" && pwd); OUT=$ROOT/build/buttons_test; mkdir -p "$OUT"
cc -std=c99 -O1 -D_GNU_SOURCE -DPANDORY -DPANDORYPOP_SCALING_TEST $(pkg-config --cflags sdl2 SDL2_image) \
   $(ls "$ROOT"/src/*.c) -o "$OUT/prince_host" $(pkg-config --libs sdl2 SDL2_image) -lm 2>"$OUT/cc.log" || { tail -20 "$OUT/cc.log"; exit 1; }
FAIL=0
# scancodes: A4 B5 C6 D7 E8 F9 I12 1=30 2=31 9=38 Right79 Left80 Down81 Up82
run() { # name, keys, exit frame, [args]
  N=$1; K=$2; X=$3; D=$OUT/$N; rm -rf "$D"; mkdir -p "$D"
  ( cd "$ROOT" && SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy SDL_RENDER_DRIVER=software SDLPOP_SAVE_PATH="$D" \
      PANDORYPOP_TEST_PROBE=1 PANDORYPOP_TEST_KEYS="$K" PANDORYPOP_TEST_EXIT="$X" PANDORYPOP_TEST_SIZE=640x480 \
      timeout 150 "$OUT/prince_host" megahit 1 > "$D/log" 2>&1 ); RC=$?
  echo "rc=$RC" > "$D/rc"
  python3 -I "$HERE/check_buttons.py" "$N" "$D" || FAIL=1
}
# game: A action, B jump left, C jump right, D quicksave, E quickload, F nothing, then the four arrows
run game "100:4:d;106:4:u;120:5:d;126:5:u;170:6:d;176:6:u;220:7:d;224:7:u;250:6:d;256:6:u;300:8:d;304:8:u;330:9:d;334:9:u;350:79:d;352:79:u;370:80:d;372:80:u;390:82:d;392:82:u;410:81:d;412:81:u" 430
# menu: Start opens/closes, Select pauses, Start (2) and Select (9) of player 2 too, A chooses RESUME, then QUIT GAME with A and A
run menu "100:30:d;103:30:u;120:30:d;123:30:u;140:12:d;143:12:u;160:30:d;163:30:u;170:31:d;173:31:u;190:31:d;193:31:u;200:38:d;203:38:u;220:38:d;223:38:u;230:30:d;233:30:u;240:4:d;243:4:u;260:30:d;263:30:u;275:81:d;276:81:u;280:81:d;281:81:u;285:81:d;286:81:u;290:81:d;291:81:u;295:81:d;296:81:u;300:81:d;301:81:u;310:4:d;313:4:u;330:4:d;333:4:u" 400
[ $FAIL = 0 ] && echo "buttons test OK" || { echo "buttons test FAILED"; exit 1; }
