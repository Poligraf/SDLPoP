#!/bin/sh
# Stage and zip the device package into dist/ (playbook 13). Usage: sh ports/pandory/package.sh   (after build.sh)
set -e
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/../.." && pwd)
SDK=${PANDORY_SDK:-/opt/pandorydx}; STRIP=$SDK/existing_toolchain_gcc_6.3.1_linaro/bin/arm-linux-gnueabihf-strip
OUT=${1:-$ROOT/../dist}; mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
ST=$(mktemp -d); S=$ST/sdlpop; G=$S/pandory/sdlpop
mkdir -p "$G" "$S/roms_pandory/scripts"
cp "$ROOT/build/pandory/bin/prince" "$G/prince"; "$STRIP" "$G/prince"
cp -r "$ROOT/data" "$ROOT/mods" "$G/"; mkdir -p "$G/replays"; cp "$ROOT/replays/replays.txt" "$G/replays/"
sed -e 's/^start_fullscreen = false/start_fullscreen = true/' -e 's/^use_integer_scaling = false/use_integer_scaling = true/' "$ROOT/SDLPoP.ini" > "$G/SDLPoP.ini"
cp "$HERE/README.txt" "$G/README.txt"; cp "$ROOT/COPYING" "$G/LICENSE.txt"
cp "$HERE/sdlpop.sh" "$S/roms_pandory/scripts/sdlpop.sh"
chmod 755 "$G/prince" "$S/roms_pandory/scripts/sdlpop.sh"
find "$S" -type f ! -name prince ! -name sdlpop.sh -exec chmod 644 {} +; find "$S" -type d -exec chmod 755 {} +
rm -f "$OUT/sdlpop.zip"; (cd "$ST" && zip -r -X -q "$OUT/sdlpop.zip" sdlpop)
rm -rf "$ST"; echo "zip: $OUT/sdlpop.zip"
