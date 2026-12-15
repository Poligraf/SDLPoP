#!/bin/sh
# SDLPoP (Prince of Persia) launcher for Pandory DX. Lives in <card>/roms_pandory/scripts/; the game is in <card>/pandory/sdlpop/.
BIN_NAME="prince"
GAME_DIR=""
for DIR in \
    "/media/usb0/pandory/sdlpop" \
    "/media/sdcard/pandory/sdlpop" \
    "/mnt/sdcard/pandory/sdlpop" \
    "/media/mmcblk1p1/pandory/sdlpop"
do
    if [ -x "${DIR}/${BIN_NAME}" ]; then GAME_DIR="$DIR"; break; fi
done
if [ -z "$GAME_DIR" ]; then echo "ERROR: Could not find ${BIN_NAME}" >&2; exit 1; fi
cd "$GAME_DIR" || exit 1
for GOV in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    echo performance > "$GOV" 2>/dev/null
done
# Test build: the game logs to sdlpop.log in the game folder. An empty file named "nolog" there turns the log off.
LOG="${GAME_DIR}/sdlpop.log"
[ -e "${GAME_DIR}/nolog" ] && LOG=/dev/null
echo "governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)" > "$LOG"
echo "stack limit: $(ulimit -s), $(grep -E 'MemAvailable|MemFree' /proc/meminfo 2>/dev/null | head -1)" >> "$LOG"
# The mixer's level (the knob cannot be followed from here; the game's own volume stays at its normal level).
echo "volume: mixer at $(amixer cget name='Master Playback Volume' 2>/dev/null | sed -n 's/.*: values=//p')" >> "$LOG"
# Picture: the default is the largest whole-number size (640x480 screen: 2x). Remove the # to change it:
#   fit = fills the screen keeping the shape, stretch = the original 4:3 shape (taller pixels)
# export PANDORYPOP_SCALE=fit
HOME="$GAME_DIR" \
    ./"$BIN_NAME" "$@" >> "$LOG" 2>&1
EXIT_CODE=$?
echo "${BIN_NAME} exit code: $EXIT_CODE (128 + n: killed by signal n)" >> "$LOG"
unset BIN_NAME GAME_DIR DIR GOV LOG
exit "$EXIT_CODE"
