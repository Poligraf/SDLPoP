// Pandory DX cabinet keys for SDLPoP (playbook 8). Pure functions, no SDL calls: tested in tests/keys_test.c.
// The cabinet's buttons arrive as keyboard keys: arrows = directions, A..F = buttons 1..6, 1/2 = Start, I/9 = Select.
// The user's layout for this game:
//   A = Shift (action: pick up, careful step, grab a ledge, sword strike); in the pause menu A = Enter (choose)
//   B = Home (jump left)      C = Page Up (jump right)      D = F6 (quicksave)      E = F9 (quickload)      F = not used
//   Start (1) = Backspace (opens and closes the pause menu)      Select (I) = Escape (pause)      2 and 9 do the same as 1 and I
// The mapping chosen at key-down is kept until that key is let go, so a key held while the menu opens or closes
// cannot leave another key stuck down.
#ifndef PANDORY_KEYS_H
#define PANDORY_KEYS_H

// SDL scancodes: the game build uses SDL's own; keys_test.c defines PANDORY_KEYS_STANDALONE and gets the same values (SDL ABI).
#ifdef PANDORY_KEYS_STANDALONE
enum { SDL_SCANCODE_A = 4, SDL_SCANCODE_B = 5, SDL_SCANCODE_C = 6, SDL_SCANCODE_D = 7, SDL_SCANCODE_E = 8, SDL_SCANCODE_F = 9,
       SDL_SCANCODE_I = 12, SDL_SCANCODE_1 = 30, SDL_SCANCODE_2 = 31, SDL_SCANCODE_9 = 38, SDL_SCANCODE_RETURN = 40,
       SDL_SCANCODE_ESCAPE = 41, SDL_SCANCODE_BACKSPACE = 42, SDL_SCANCODE_F6 = 63, SDL_SCANCODE_F9 = 66,
       SDL_SCANCODE_HOME = 74, SDL_SCANCODE_PAGEUP = 75, SDL_SCANCODE_LSHIFT = 225, SDL_NUM_SCANCODES = 512 };
#endif

static int pandory_map_key(int sc, int menu) {
	switch (sc) {
		case SDL_SCANCODE_A: return menu ? SDL_SCANCODE_RETURN : SDL_SCANCODE_LSHIFT;
		case SDL_SCANCODE_B: return SDL_SCANCODE_HOME;
		case SDL_SCANCODE_C: return SDL_SCANCODE_PAGEUP;
		case SDL_SCANCODE_D: return SDL_SCANCODE_F6;
		case SDL_SCANCODE_E: return SDL_SCANCODE_F9;
		case SDL_SCANCODE_1: return SDL_SCANCODE_BACKSPACE;
		case SDL_SCANCODE_2: return SDL_SCANCODE_BACKSPACE;
		case SDL_SCANCODE_I: return SDL_SCANCODE_ESCAPE;
		case SDL_SCANCODE_9: return SDL_SCANCODE_ESCAPE;
		default: return sc; // arrows, and F (not used)
	}
}

// What the game sees for this key event. Down (not a repeat): choose and remember. Repeat/up: use what was remembered.
static int pandory_key_event(int sc, int is_down, int is_repeat, int menu) {
	static int latch[SDL_NUM_SCANCODES]; // 0 = nothing remembered
	if (sc < 0 || sc >= SDL_NUM_SCANCODES) return sc;
	if (is_down && !is_repeat) latch[sc] = pandory_map_key(sc, menu);
	int out = latch[sc] ? latch[sc] : sc;
	if (!is_down) latch[sc] = 0;
	return out;
}
#endif
