# SDLPoP for the Pandory DX: build notes

Branch `pandorydx`. Base: upstream master f7be2e9. Built with Linaro GCC 6.3.1 (Cortex-A7, NEON, hard-float) against the
device's SDL 2.0.7 and SDL2_image.

## Needs
* A checkout of https://github.com/Poligraf/pandorydx-toolchain (default path `/opt/pandorydx`).
* `cmake`, `git`, `ninja` (or make), optional `ccache`; `zip` for packaging.
* For the tests only: host `gcc`, SDL2 and SDL2_image development files, `python3`, and `qemu-user-static` for the smoke test.

## Build
```sh
cd <this repo> && sh ports/pandory/build.sh [--sdk /path/to/pandorydx-toolchain]
```
Output: `build/pandory/bin/prince` (already stripped). The first run fetches the SDL 2.0.7 and SDL_image 2.0.1
**headers** into `build/downloads/` (the libraries come from the toolchain's `libraries_from_pandoradx/`).
After changing flags or the toolchain: `rm -rf build/pandory`.

## Device package
```sh
sh ports/pandory/package.sh [output folder]     # writes sdlpop.zip (default: ../dist)
```
It stages `sdlpop/pandory/sdlpop/` (game folder) and `sdlpop/roms_pandory/scripts/sdlpop.sh` (launcher), strips the binary,
patches `SDLPoP.ini` (fullscreen and integer scaling on), sets modes 755/644. Copy the zip's `sdlpop/` contents to the
root of the card. The player's README is `ports/pandory/README.txt` (copied into the zip).

## Tests
* Picture at each screen size (host build, no device needed): `sh ports/pandory/tests/scaling_test.sh [WxH ...]`
  (default 640x480 and 1280x720; bonus 384x224 336x240 1024x600).
* Key mapping: `cd ports/pandory/tests && cc -std=c99 -I.. keys_test.c -o keys_test && ./keys_test` prints `keys ok`.
* Every button, in the real game (host build, about 1.5 minutes): `sh ports/pandory/tests/buttons_test.sh`. It pushes real SDL key
  events (the cabinet's scancodes) through the game's own input path and checks the game's state: A = Shift, B/C = jump
  left/right (the kid moves), D = QUICKSAVE.SAV written, E = the kid is put back, F = nothing, the arrows, Start/Select
  (and player 2's 2/9) open and close the pause menu, A chooses RESUME, and QUIT GAME + A + A exits cleanly. It prints
  `buttons test OK`. Run it after any change to `pandory_keys.h`.
* Start under qemu (run from the repo root so `data/` is found; the `disk` audio driver is needed because the device's
  SDL asserts with `dummy`):
  ```sh
  SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=disk SDL_DISKAUDIOFILE=/dev/null \
    qemu-arm-static -L <toolchain>/../ports/.sysroot -E LD_LIBRARY_PATH=<toolchain>/libraries_from_pandoradx build/pandory/bin/prince
  ```
  (`.sysroot/lib` is a symlink to `<toolchain>/libraries_from_pandoradx`.)

## Switches
`PANDORYPOP_SCALE=integer|fit|stretch` (launcher). Host-test only, never on the device: `-DPANDORYPOP_SCALING_TEST` (picture
readback, scripted key events `PANDORYPOP_TEST_KEYS`, state probe `PANDORYPOP_TEST_PROBE`, `PANDORYPOP_TEST_EXIT`).

## Cabinet buttons
A = Shift (menu: choose), B = jump left (Home), C = jump right (Page Up), D = quicksave (F6), E = quickload (F9), F = unused,
Start/2 = Backspace (pause menu), Select/9 = Escape (pause). Mapping: `pandory_keys.h`.

## Sound on the device
Started from the stock menu the first test build had no sound: `SDL_OpenAudio: ALSA: Couldn't open audio device: Device or
resource busy` (SDL's "default" is not the card the stock system plays on, `internal`). The launcher now runs the stock
sound setup (`av_config_hp.sh --set-playback internal`, `Playback Path HP`; playbook 20.10) and logs the card's holders,
and sets `AUDIODEV=internal`, which is also what the user's Hypseus launcher falls back to (confirmed on the device to fix
the busy error). The game retries the open 3 times, then 2 more with the other choice (`default`; PANDORY builds, `init_digi`).
Confirmed on the device: `sdl get_audio_device: internal`, opened on the first try, sound plays. The `fuser` of the box is BusyBox's
(no `-v`): the launcher lists the card's holders from `fuser` + `/proc/<pid>/comm`. The mixer is the user's knob (3% = -38 dB
in the test log). The original music files are not in the repo, so "Failed to load sound N" lines are normal.
