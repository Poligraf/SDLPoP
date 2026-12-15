// cc -std=c99 -I.. keys_test.c -o keys_test && ./keys_test     (prints "keys ok")
#include <stdio.h>
#define PANDORY_KEYS_STANDALONE
#include "pandory_keys.h"
static int fails = 0;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); fails++; } } while (0)
int main(void) {
	// in the game
	CHECK(pandory_key_event(SDL_SCANCODE_A, 1, 0, 0) == SDL_SCANCODE_LSHIFT);
	CHECK(pandory_key_event(SDL_SCANCODE_A, 0, 0, 0) == SDL_SCANCODE_LSHIFT);
	CHECK(pandory_key_event(SDL_SCANCODE_B, 1, 0, 0) == SDL_SCANCODE_RETURN);
	CHECK(pandory_key_event(SDL_SCANCODE_B, 0, 0, 0) == SDL_SCANCODE_RETURN);
	CHECK(pandory_key_event(SDL_SCANCODE_1, 1, 0, 0) == SDL_SCANCODE_BACKSPACE);
	CHECK(pandory_key_event(SDL_SCANCODE_1, 0, 0, 0) == SDL_SCANCODE_BACKSPACE);
	CHECK(pandory_key_event(SDL_SCANCODE_I, 1, 0, 0) == SDL_SCANCODE_ESCAPE);
	CHECK(pandory_key_event(SDL_SCANCODE_I, 0, 0, 0) == SDL_SCANCODE_ESCAPE);
	// in the menu
	CHECK(pandory_key_event(SDL_SCANCODE_A, 1, 0, 1) == SDL_SCANCODE_RETURN);
	CHECK(pandory_key_event(SDL_SCANCODE_A, 0, 0, 1) == SDL_SCANCODE_RETURN);
	CHECK(pandory_key_event(SDL_SCANCODE_B, 1, 0, 1) == SDL_SCANCODE_BACKSPACE);
	CHECK(pandory_key_event(SDL_SCANCODE_B, 0, 0, 1) == SDL_SCANCODE_BACKSPACE);
	// A held down in the game (Shift), the menu opens (Start), A is let go in the menu: the Shift must be released, not an Enter
	CHECK(pandory_key_event(SDL_SCANCODE_A, 1, 0, 0) == SDL_SCANCODE_LSHIFT);
	CHECK(pandory_key_event(SDL_SCANCODE_A, 1, 1, 1) == SDL_SCANCODE_LSHIFT);   // auto-repeat while the menu is up
	CHECK(pandory_key_event(SDL_SCANCODE_A, 0, 0, 1) == SDL_SCANCODE_LSHIFT);
	// ... and the other way round: A pressed in the menu, menu closes, A let go in the game: release the Enter
	CHECK(pandory_key_event(SDL_SCANCODE_A, 1, 0, 1) == SDL_SCANCODE_RETURN);
	CHECK(pandory_key_event(SDL_SCANCODE_A, 0, 0, 0) == SDL_SCANCODE_RETURN);
	// after the release the next press is mapped fresh
	CHECK(pandory_key_event(SDL_SCANCODE_A, 1, 0, 0) == SDL_SCANCODE_LSHIFT);
	CHECK(pandory_key_event(SDL_SCANCODE_A, 0, 0, 0) == SDL_SCANCODE_LSHIFT);
	// arrows and other keys pass through; out of range does not crash
	CHECK(pandory_key_event(79, 1, 0, 0) == 79 && pandory_key_event(79, 0, 0, 0) == 79);
	CHECK(pandory_key_event(-1, 1, 0, 0) == -1 && pandory_key_event(9999, 1, 0, 0) == 9999);
	if (!fails) puts("keys ok");
	return fails != 0;
}
