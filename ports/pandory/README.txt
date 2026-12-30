SDLPoP - Prince of Persia for the Pandory DX
============================================
SDLPoP is an open-source port of the DOS game Prince of Persia (by NagyD and contributors):
https://github.com/NagyD/SDLPoP    This package is a Pandory DX build of it (branch "pandorydx" of Poligraf/SDLPoP).
The game's own data files are part of the SDLPoP project and are included. Nothing else needs to be added.

Install: copy the contents of the zip's sdlpop folder to the ROOT of the card (it merges with pandory/ and roms_pandory/).
Start it from the front end: "sdlpop".

CONTROLS (cabinet; player 1 buttons A-F, Start 1, Select I. Player 2's Start 2 and Select 9 work like player 1's)
  Arrows ......... walk, jump (up), crouch (down), climb
  A .............. action (the Shift key): hold with a direction to step carefully, grab a ledge,
                   pick up the sword, drink a potion, strike with the sword. In the pause menu: choose.
  B .............. jump left (the Home key)
  C .............. jump right (the Page Up key)
  D .............. quicksave (F6)
  E .............. quickload (F9)
  F .............. not used
  Start (1) ...... opens the pause menu (resume, quicksave, quickload, restart level, settings, restart game, quit); Start again closes it
  Select (I) ..... pause
  In the pause menu: arrows move, A chooses, Start closes it.
  To leave the game: Start, QUIT GAME, A (then A again to confirm "Quit SDLPoP?").
  Select is never needed to play.

PICTURE
  The game draws 320x200 and the screen scales it, whole-number sizes by default (640x480: 2x = 640x400 with black bars;
  1280x720: 3x). Switch (set in the launcher): PANDORYPOP_SCALE=integer | fit | stretch.
  "stretch" is the original 4:3 shape. The log's "display:" line says what was chosen.
  Checked with a host (PC) build for 640x480 and 1280x720, and also 384x224, 336x240 and 1024x600. Not yet seen on the device.

FILES
  sdlpop.log ..... log of the last start (an empty file named "nolog" in this folder turns it off)
  SDLPoP.cfg, quicksave.sav ... settings and saves made in the game; delete to reset
  SDLPoP.ini ..... the game's settings. In this package start_fullscreen and use_integer_scaling are on.
  mods/ .......... SDLPoP's mod folder (see mods.txt)
  libs/ .......... SDL2_image for the Pandora Box DX 1.1, which does not have it. Every other box uses its own.

Sound: the launcher first does what the stock menu does (play on the internal card, path HP), plays on the "internal" card, and the game retries opening the
sound device, then tries the default one. sdlpop.log has the "audio:" lines (who holds the card, every failed try).
Music: the game plays its built-in music; the optional OGG music files are not included (the log says "Failed to load sound" for them: normal).
Volume: the game's own volume is at its normal level; the launcher logs the mixer's level at start.
Licence: GPL-3 (LICENSE.txt). Built with Linaro GCC 6.3.1 against SDL 2.0.7 and the device's SDL2_image.
