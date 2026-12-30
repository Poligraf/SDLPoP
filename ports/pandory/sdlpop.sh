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
# Sound: the same setup the stock menu does at its start (play on the internal card, output path HP), so a standalone
# program is not left with a busy or unconfigured card (playbook 20.10). It only runs the box's own tools; nothing is written
# to the box's system files. Then log who holds the card and the mixer's level.
[ -x /usr/bin/av_config_hp.sh ] && /usr/bin/av_config_hp.sh --set-playback internal >/dev/null 2>&1
amixer cset name='Playback Path' 'HP' >/dev/null 2>&1
# Play on the card the stock system plays on ("internal"). SDL's "default" can be busy on this box; the Hypseus launcher
# falls back to "internal" for the same reason and the user confirmed that fixes it. The game falls back to "default" if this fails.
AUDIODEV=internal; export AUDIODEV
HOLD=""; for P in $(fuser /dev/snd/pcmC*p 2>/dev/null); do case "$P" in *[!0-9]*) continue;; esac; HOLD="$HOLD $P($(cat /proc/$P/comm 2>/dev/null))"; done
echo "audio: /tmp/alsa_device.cfg = $(cat /tmp/alsa_device.cfg 2>/dev/null), AUDIODEV=$AUDIODEV, card held by:${HOLD:- nobody}" >> "$LOG"
echo "audio: $(amixer sget Master 2>/dev/null | grep -m1 'Playback [0-9]')" >> "$LOG"
# Picture: the default is the largest whole-number size (640x480 screen: 2x). Remove the # to change it:
#   fit = fills the screen keeping the shape, stretch = the original 4:3 shape (taller pixels)
# export PANDORYPOP_SCALE=fit
# libs/ holds SDL2_image for the Pandora Box DX 1.1 (board K6216), which does not have it. The box's own libraries come first, so every other box uses its own.
HOME="$GAME_DIR" \
LD_LIBRARY_PATH="${LD_LIBRARY_PATH:+$LD_LIBRARY_PATH:}/lib:/usr/lib:$GAME_DIR/libs" \
    ./"$BIN_NAME" "$@" >> "$LOG" 2>&1
EXIT_CODE=$?
echo "${BIN_NAME} exit code: $EXIT_CODE (128 + n: killed by signal n)" >> "$LOG"
unset BIN_NAME GAME_DIR DIR GOV LOG HOLD P
exit "$EXIT_CODE"
