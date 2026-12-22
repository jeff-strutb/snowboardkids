/* The small letters: 8 by 8 pixels, all on one picture that stays loaded, with
 * the capitals and figures first and the small letters in a second half. */
#include "sbk.h"

#define CI 2                    /* a texture of palette indexes */
#define CLAMP 2
#define PALETTE_BYTES 32
#define ONE_TO_ONE (1 << 10)    /* a texture step of one texel a pixel */
#define LETTER 8                /* pixels wide and high */
#define SLOT_LETTERS 6
#define NOT_LOADED -1

typedef struct Sprite {
    s32 texels;                 /* from the start of the sheet */
    u16 palette;
    u8 width;
    u8 height;
} Sprite;

typedef struct SpriteSheet {
    s32 pad0;
    s32 count;
    Sprite sprites[1];          /* count of them, then the palettes */
} SpriteSheet;

extern s16 loaded_blocks[64];      /* the numbers of the loaded data blocks */
extern s16 small_letters_palette;          /* the palette loaded now */
extern s16 small_letters_missing;          /* 0 once the letters' picture is loaded */
extern s32 small_letters_palettes;          /* the letters' palettes */
extern Gfx *gfx_next;         /* the end of the display list being built */
extern s16 view_width;          /* the view's width, height and middle */
extern s16 view_height;
extern s16 view_middle_x;
extern s16 view_middle_y;

SpriteSheet *MemoryAddress(s32 block);

/*
 * @routine 80047B84 SmallLetterCell
 * WHAT IT DOES: Draws one letter from the picture that is loaded.
 * HOW: Cut to the view like a sprite. The palette is only loaded when it is not
 *   the one the last letter used.
 * Entry: the place from the view's middle, the letter's place in the picture,
 *   the palette. Exit: small_letters_palette, the palette loaded.
 */
void SmallLetterCell(s16 x, s16 y, u16 column, u16 row, u16 palette) {
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;

    left = x + view_middle_x;
    top = y + view_middle_y;
    right = left + LETTER;
    bottom = top + LETTER;
    s = 0;
    t = 0;
    if (left < view_middle_x + view_width / 2 && top < view_middle_y + view_height / 2 && right >= view_middle_x - view_width / 2 && bottom >= view_middle_y - view_height / 2) {
        if (left < view_middle_x - view_width / 2) {
            s = (view_middle_x - view_width / 2) - left;
            left = view_middle_x - view_width / 2;
        }
        if (top < view_middle_y - view_height / 2) {
            t = (view_middle_y - view_height / 2) - top;
            top = view_middle_y - view_height / 2;
        }
        if (right >= view_middle_x + view_width / 2) {
            right = view_middle_x + view_width / 2 - 1;
        }
        if (bottom >= view_middle_y + view_height / 2) {
            bottom = view_middle_y + view_height / 2 - 1;
        }
        s += column;
        t += row;
        if (small_letters_palette != palette) {
            small_letters_palette = palette;
            gDPLoadTLUT_pal16(gfx_next++, 0, palette * PALETTE_BYTES + small_letters_palettes);
        }
        gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
    }
}

/*
 * @routine 80047E38 SmallLettersBegin
 * WHAT IT DOES: Gets the small letters ready for a new frame.
 * HOW: Finds their palettes and marks the picture and the palette as not loaded.
 * Entry: nothing. Exit: small_letters_palettes, small_letters_missing, small_letters_palette.
 */
void SmallLettersBegin(void) {
    SpriteSheet *sheet;

    sheet = MemoryAddress(loaded_blocks[SLOT_LETTERS]);
    small_letters_palettes = sheet->count * 8 + (s32)sheet + 8;
    small_letters_missing = NOT_LOADED;
    small_letters_palette = NOT_LOADED;
}

/*
 * @routine 80047E88 SmallLetterDraw
 * WHAT IT DOES: Draws one character of the small letters.
 * HOW: Loads the picture first if this frame has not yet. The small letters
 *   follow the 64 characters from the space on, 0x40 below their code; the
 *   rest is 0x20 below, and what lies outside the first 64 is not drawn.
 * Entry: the place from the view's middle, the character, the palette.
 * Exit: small_letters_missing, small_letters_palette.
 */
void SmallLetterDraw(s16 x, s16 y, u8 ch, u16 palette) {
    SpriteSheet *sheet;
    u32 cell;
    s32 unused[3];

    if (ch >= 'a' && ch <= 'z') {
        if (small_letters_missing != 0) {
            sheet = MemoryAddress(loaded_blocks[SLOT_LETTERS]);
            gDPLoadTextureTile_4b(gfx_next++, sheet->sprites->texels + (s32)sheet, CI, sheet->sprites->width, sheet->sprites->height, 0, 0, sheet->sprites->width, sheet->sprites->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
            small_letters_missing = 0;
            small_letters_palette = NOT_LOADED;
        }
        cell = ch - 0x40;
        SmallLetterCell(x, y, (s16)((cell & 7) * LETTER), (s16)(cell & 0x38), palette);
    } else {
        if (small_letters_missing != 0) {
            sheet = MemoryAddress(loaded_blocks[SLOT_LETTERS]);
            gDPLoadTextureTile_4b(gfx_next++, sheet->sprites->texels + (s32)sheet, CI, sheet->sprites->width, sheet->sprites->height, 0, 0, sheet->sprites->width, sheet->sprites->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
            small_letters_missing = 0;
            small_letters_palette = NOT_LOADED;
        }
        cell = ch - 0x20;
        if (cell < 0x40) {
            SmallLetterCell(x, y, (s16)((cell & 7) * LETTER), (s16)(cell & 0x38), palette);
        }
    }
}

/*
 * @routine 80048278 SmallLettersWrite
 * WHAT IT DOES: Writes a text in the small letters.
 * HOW: Eight pixels a character; a newline goes back to the start and down.
 * Entry: the place from the view's middle, the text, the palette. Exit: nothing.
 */
void SmallLettersWrite(s16 x, s16 y, u8 *letters, u16 palette) {
    s32 column;
    s32 row;
    u8 *text;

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
