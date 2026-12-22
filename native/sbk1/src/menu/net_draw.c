/* What the two network screens (net_menu.c, net_lobby.c) draw with: text given in plain
 * capitals, and windows of any size laid from the game's own tiles. */
#include "menu.h"

#define TEXT_END 0xFFFF
#define TEXT_SPACE 0xFFFE
#define FIRST_CAPITAL 10        /* the figures come first */
#define LONGEST 48

#define FULL 0x20
#define TILE 16
#define EDGE 4                  /* how far a window's edges stand out */
#define TILE_TOP_LEFT 2
#define TILE_TOP 3
#define TILE_TOP_RIGHT 4
#define TILE_LEFT 5
#define TILE_RIGHT 6
#define TILE_BOTTOM_LEFT 7
#define TILE_BOTTOM 8
#define TILE_BOTTOM_RIGHT 9
#define TILE_INSIDE 11

/*
 * WHAT IT DOES: Writes capitals and figures in the game's alphabet.
 * Entry: x and y from the middle of the screen; the text; 1 for the narrow letters; the
 *   brightness, 256 for full; the palette. Exit: nothing.
 */
void NetTextDraw(s32 x, s32 y, const char *text, s32 narrow, s32 bright, s32 palette) {
    u16 codes[LONGEST + 1];
    s32 i;

    for (i = 0; i < LONGEST && text[i] != 0; i++) {
        if (text[i] >= '0' && text[i] <= '9') {
            codes[i] = text[i] - '0';
        } else if (text[i] >= 'A' && text[i] <= 'Z') {
            codes[i] = FIRST_CAPITAL + text[i] - 'A';
        } else {
            codes[i] = TEXT_SPACE;
        }
    }
    codes[i] = TEXT_END;
    TextDrawColour(x, y, codes, narrow, bright, palette);
}

/*
 * WHAT IT DOES: The same around a place.
 */
void NetTextMiddle(s32 x, s32 y, const char *text, s32 narrow, s32 bright, s32 palette) {
    NetTextDraw(x - (s32)strlen(text) * (narrow ? 4 : 8), y, text, narrow, bright, palette);
}

/*
 * WHAT IT DOES: Writes a line of the small letters around a place.
 */
void NetLineMiddle(s32 x, s32 y, const char *text, s32 palette, s32 bright) {
    AsciiTextDraw(x - (s32)strlen(text) * 4, y, (const u8 *)text, palette, bright);
}

/*
 * WHAT IT DOES: Draws a window.
 * HOW: Its inside in tiles of 16, its edges EDGE outside of it.
 * Entry: the upper left of its inside, the size of that in whole tiles, the sheet of the
 *   message window, its brightness. Exit: nothing.
 */
void NetWindowDraw(s32 x, s32 y, s32 width, s32 height, s32 slot, s32 bright) {
    const SpriteSheet *sheet = MemoryAddress(loaded_blocks[slot]);
    s32 right = x + width + EDGE - TILE;
    s32 bottom = y + height + EDGE - TILE;
    s32 i;
    s32 j;

#define PIECE(at_x, at_y, tile) SheetSpriteDrawLit(at_x, at_y, sheet, tile, FULL, FULL, 0, bright, 0)
    for (i = 0; i < width; i += TILE) {
        PIECE(x + i, y - EDGE, TILE_TOP);
        PIECE(x + i, bottom, TILE_BOTTOM);
    }
    for (j = 0; j < height; j += TILE) {
        PIECE(x - EDGE, y + j, TILE_LEFT);
        PIECE(right, y + j, TILE_RIGHT);
        for (i = 0; i < width; i += TILE) {
            PIECE(x + i, y + j, TILE_INSIDE);
        }
    }
    PIECE(x - EDGE, y - EDGE, TILE_TOP_LEFT);
    PIECE(right, y - EDGE, TILE_TOP_RIGHT);
    PIECE(x - EDGE, bottom, TILE_BOTTOM_LEFT);
    PIECE(right, bottom, TILE_BOTTOM_RIGHT);
#undef PIECE
}
