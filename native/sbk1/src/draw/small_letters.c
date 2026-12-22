/* The small letters: 8 by 8 pixels, all on one picture that stays bound, with
 * the capitals and figures first and the small letters in a second half. */
#include "sbk.h"
#include "frame.h"

#define ONE_TO_ONE (1 << 10)    /* a texture step of one texel a pixel */
#define LETTER 8                /* pixels wide and high */
#define SLOT_LETTERS 6
#define NOT_LOADED -1

extern s16 small_letters_palette;          /* the palette loaded now */
extern s16 small_letters_missing;          /* 0 once the letters' picture is bound */

static const SbkPalette *small_letters_palettes;   /* the letters' palettes */

/*
 * @routine 80047B84 SmallLetterCell
 * WHAT IT DOES: Draws one letter from the picture that is bound.
 * HOW: Cut to the view like a sprite. The palette is only loaded when it is not
 *   the one the last letter used.
 * Entry: the place from the view's middle, the letter's place in the picture,
 *   the palette. Exit: small_letters_palette, the palette loaded.
 */
void SmallLetterCell(s16 x, s16 y, u16 column, u16 row, u16 palette) {
    ScreenCut cut;

    cut.left = x + view_middle_x;
    cut.top = y + view_middle_y;
    cut.right = cut.left + LETTER;
    cut.bottom = cut.top + LETTER;
    cut.s = column;
    cut.t = row;
    if (ScreenCutToView(&cut, 1)) {
        if (small_letters_palette != palette) {
            small_letters_palette = palette;
            gDPLoadTLUT_pal16(gfx_next++, 0, &small_letters_palettes[palette]);
        }
        gSPTextureRectangle(gfx_next++, cut.left << 2, cut.top << 2, cut.right << 2, cut.bottom << 2, 0, cut.s << 5, cut.t << 5, ONE_TO_ONE, ONE_TO_ONE);
    }
}

/*
 * @routine 80047E38 SmallLettersBegin
 * WHAT IT DOES: Gets the small letters ready for a new frame.
 * HOW: Finds their palettes and marks the picture and the palette as not loaded.
 * Entry: nothing. Exit: small_letters_palettes, small_letters_missing, small_letters_palette.
 */
void SmallLettersBegin(void) {
    const SpriteSheet *sheet;

    sheet = MemoryAddress(loaded_blocks[SLOT_LETTERS]);
    small_letters_palettes = sheet != NULL ? sheet->palettes : NULL;
    small_letters_missing = NOT_LOADED;
    small_letters_palette = NOT_LOADED;
}

/*
 * @routine 80047E88 SmallLetterDraw
 * WHAT IT DOES: Draws one character of the small letters.
 * HOW: Binds the picture first if this frame has not yet. The small letters
 *   follow the 64 characters from the space on, 0x40 below their code; the
 *   rest is 0x20 below, and what lies outside the first 64 is not drawn.
 * Entry: the place from the view's middle, the character, the palette.
 * Exit: small_letters_missing, small_letters_palette.
 */
void SmallLetterDraw(s16 x, s16 y, u8 ch, u16 palette) {
    const SpriteSheet *sheet;
    const Sprite *letters;
    u32 cell;

    if (small_letters_missing != 0) {
        sheet = MemoryAddress(loaded_blocks[SLOT_LETTERS]);
        letters = &sheet->sprites[0];
        gDPLoadTextureTile_4b(gfx_next++, letters->image, G_IM_FMT_CI, letters->width, letters->height, 0, 0, letters->width, letters->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        small_letters_missing = 0;
        small_letters_palette = NOT_LOADED;
    }
    if (ch >= 'a' && ch <= 'z') {
        cell = ch - 0x40;
        SmallLetterCell(x, y, (cell & 7) * LETTER, cell & 0x38, palette);
    } else {
        cell = ch - 0x20;
        if (cell < 0x40) {
            SmallLetterCell(x, y, (cell & 7) * LETTER, cell & 0x38, palette);
        }
    }
}

/*
 * @routine 80048278 SmallLettersWrite
 * WHAT IT DOES: Writes a text in the small letters.
 * HOW: Eight pixels a character; a newline goes back to the start and down.
 * Entry: the place from the view's middle, the text, the palette. Exit: nothing.
 */
void SmallLettersWrite(s16 x, s16 y, const u8 *letters, u16 palette) {
    s32 column;
    s32 row;
    const u8 *text;

    column = x;
    row = y;
    text = letters;
    while (*text) {
        if (*text == '\n') {
            column = x;
            row += LETTER;
        } else {
            SmallLetterDraw(column, row, *text, palette);
            column += LETTER;
        }
        text++;
    }
}
