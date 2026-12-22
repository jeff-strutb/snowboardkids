/* Text on the screen: the two sizes of the coloured alphabet, written in the
 * game's own 16 bit characters, and the small one, written in ASCII. */
#include "sbk.h"
#include "frame.h"

#define ONE_TO_ONE (1 << 10)   /* a texture step of one texel a pixel */

#define TEXT_END 0xFFFF
#define TEXT_SPACE 0xFFFE
#define TEXT_NEWLINE 0xFFFD
#define TEXT_COLOUR 0xFFFC     /* the palette follows */

#define LINE_HEIGHT 16
#define BIG 16                 /* how wide a character is */
#define SMALL 8
#define ASCII 8                /* a letter of the small ASCII alphabet, both ways */

#define SLOT_ASCII 6           /* the small letters, all on one picture */
#define SLOT_ALPHABET 0x22     /* the big alphabet; the small one is next */

/*
 * WHAT IT DOES: Draws one letter of an alphabet, or a part of the picture all letters
 *   lie on.
 * HOW: Cut to the view. The palette is lit first (PaletteLit).
 * Entry: the rectangle and the texel it starts with; the letter's sprite; the palette;
 *   the brightness, 256 for full. Exit: nothing.
 */
static void LetterDraw(ScreenCut *cut, const Sprite *letter, const SbkPalette *palette, u16 bright) {
    if (!ScreenCutToView(cut, 1)) {
        return;
    }
    gDPLoadTLUT_pal16(gfx_next++, 0, PaletteLit(palette, bright));
    gDPLoadTextureTile_4b(gfx_next++, letter->image, G_IM_FMT_CI, letter->width, letter->height, 0, 0, letter->width, letter->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gSPTextureRectangle(gfx_next++, cut->left << 2, cut->top << 2, cut->right << 2, cut->bottom << 2, 0, cut->s << 5, cut->t << 5, ONE_TO_ONE, ONE_TO_ONE);
}

/*
 * WHAT IT DOES: Finds the alphabet a letter is from and where the letter goes.
 * Entry: x and y from the middle of the view; 1 for a small one; the big alphabet's
 *   slot; the rectangle to set. Exit: the alphabet's sheet.
 */
static const SpriteSheet *LetterPlace(s16 x, s16 y, u8 small, u16 alphabet, ScreenCut *cut) {
    cut->left = x + view_middle_x;
    cut->top = y + view_middle_y;
    cut->right = cut->left + (small == 0 ? BIG : SMALL);
    cut->bottom = cut->top + LINE_HEIGHT;
    cut->s = 0;
    cut->t = 0;
    return MemoryAddress(loaded_blocks[small == 0 ? alphabet : alphabet + 1]);
}

/*
 * @routine 800128C8 TextDrawAlphabet
 * WHAT IT DOES: Writes a text in the letters' own colours, from any alphabet.
 *   Nothing is known to reach it.
 * HOW: Character by character to the end mark; a new line goes back to x and
 *   16 down, a space only moves on.
 * Entry: x and y from the middle of the view, the text, 1 for the small
 *   letters, how bright it is, 256 for full, the alphabet's slot. Exit: nothing.
 */
void TextDrawAlphabet(s16 x, s16 y, const u16 *text, u8 small, u16 bright, u16 alphabet) {
    s32 letter_x;
    s32 letter_y;
    s32 step;
    s32 i;
    u16 width;
    s32 letter;

    letter_x = x;
    letter_y = y;
    if (small == 0) {
        width = BIG;
    } else {
        width = SMALL;
    }
    i = 0;
    while (text[i] != TEXT_END) {
        if (text[i] == TEXT_NEWLINE) {
            letter_x = x;
            letter_y += LINE_HEIGHT;
        } else {
            letter = text[i];
            step = width;
            if (text[i] != TEXT_SPACE) {
                TextLetterDraw(letter_x, letter_y, letter, small, bright, alphabet);
            }
            letter_x += step;
        }
        i++;
    }
}

/*
 * @routine 800129DC TextDraw
 * WHAT IT DOES: Writes a text in the letters' own colours.
 * HOW: As TextDrawAlphabet, always from the game's alphabet.
 * Entry: x and y from the middle of the view, the text, 1 for the small
 *   letters, how bright it is, 256 for full. Exit: nothing.
 */
void TextDraw(s16 x, s16 y, const u16 *text, u8 small, u16 bright) {
    s32 letter_x;
    s32 letter_y;
    s32 step;
    s32 i;
    u16 width;
    s32 letter;

    letter_x = x;
    letter_y = y;
    if (small == 0) {
        width = BIG;
    } else {
        width = SMALL;
    }
    i = 0;
    while (text[i] != TEXT_END) {
        if (text[i] == TEXT_NEWLINE) {
            letter_x = x;
            letter_y += LINE_HEIGHT;
        } else {
            letter = text[i];
            step = width;
            if (text[i] != TEXT_SPACE) {
                TextLetterDraw(letter_x, letter_y, letter, small, bright, SLOT_ALPHABET);
            }
            letter_x += step;
        }
        i++;
    }
}

/*
 * @routine 80012AE4 TextLetterDraw
 * WHAT IT DOES: Draws one letter in its own colours.
 * HOW: As LetterDraw, with the palette of its sprite. A letter the alphabet has not
 *   is left out.
 * Entry: x and y from the middle of the view, the letter, 1 for a small one,
 *   the brightness, 256 for full, the big alphabet's slot. Exit: nothing.
 */
void TextLetterDraw(s16 x, s16 y, u16 letter, u8 small, u16 bright, u16 alphabet) {
    const SpriteSheet *sheet;
    const Sprite *sprite;
    ScreenCut cut;

    sheet = LetterPlace(x, y, small, alphabet, &cut);
    if (letter >= sheet->count) {
        return;
    }
    sprite = &sheet->sprites[letter];
    LetterDraw(&cut, sprite, &sheet->palettes[sprite->palette], bright);
}

/*
 * @routine 8001303C TextDrawAlphabetColour
 * WHAT IT DOES: Writes a text in one colour, from any alphabet.
 * HOW: As TextDrawAlphabet, with one of the alphabet's palettes for all letters.
 * Entry: x and y from the middle of the view, the text, 1 for the small
 *   letters, how bright it is, 256 for full, the palette, the alphabet's slot.
 *   Exit: nothing.
 */
void TextDrawAlphabetColour(s16 x, s16 y, const u16 *text, u8 small, u16 bright, u16 palette, u16 alphabet) {
    s32 letter_x;
    s32 letter_y;
    s32 step;
    s32 i;
    u16 width;
    s32 letter;

    letter_x = x;
    letter_y = y;
    if (small == 0) {
        width = BIG;
    } else {
        width = SMALL;
    }
    i = 0;
    while (text[i] != TEXT_END) {
        if (text[i] == TEXT_NEWLINE) {
            letter_x = x;
            letter_y += LINE_HEIGHT;
        } else {
            letter = text[i];
            step = width;
            if (text[i] != TEXT_SPACE) {
                TextLetterDrawColour(letter_x, letter_y, letter, small, bright, palette, alphabet);
            }
            letter_x += step;
        }
        i++;
    }
}

/*
 * @routine 80013154 TextDrawColour
 * WHAT IT DOES: Writes a text in one colour at a time.
 * HOW: As TextDrawAlphabetColour, always from the game's alphabet; a colour mark
 *   changes the palette to the one after it.
 * Entry: x and y from the middle of the view, the text, 1 for the small
 *   letters, how bright it is, 256 for full, the palette it starts with.
 *   Exit: nothing.
 */
void TextDrawColour(s16 x, s16 y, const u16 *text, u8 small, u16 bright, u16 palette) {
    s32 letter_x;
    s32 letter_y;
    s32 step;
    s32 i;
    u16 width;
    s32 letter;

    letter_x = x;
    letter_y = y;
    if (small == 0) {
        width = BIG;
    } else {
        width = SMALL;
    }
    i = 0;
    while (text[i] != TEXT_END) {
        if (text[i] == TEXT_NEWLINE) {
            letter_x = x;
            letter_y += LINE_HEIGHT;
        } else if (text[i] == TEXT_SPACE) {
            letter_x += width;
        } else if (text[i] == TEXT_COLOUR) {
            i++;
            palette = text[i];
        } else {
            letter = text[i];
            step = width;
            TextLetterDrawColour(letter_x, letter_y, letter, small, bright, palette, SLOT_ALPHABET);
            letter_x += step;
        }
        i++;
    }
}

/*
 * @routine 80013284 TextLetterDrawColour
 * WHAT IT DOES: Draws one letter in a colour of the caller's.
 * HOW: As TextLetterDraw, with the palette given instead of the letter's own.
 * Entry: x and y from the middle of the view, the letter, 1 for a small one,
 *   the brightness, 256 for full, the palette, the big alphabet's slot.
 *   Exit: nothing.
 */
void TextLetterDrawColour(s16 x, s16 y, u16 letter, u8 small, u16 bright, u16 palette, u16 alphabet) {
    const SpriteSheet *sheet;
    ScreenCut cut;

    sheet = LetterPlace(x, y, small, alphabet, &cut);
    if (letter >= sheet->count) {
        return;
    }
    LetterDraw(&cut, &sheet->sprites[letter], &sheet->palettes[palette], bright);
}

/*
 * @routine 800137C8 AsciiLetterDraw
 * WHAT IT DOES: Draws one 8 by 8 letter of the small ASCII alphabet.
 * HOW: As TextLetterDrawColour, but all letters lie on one picture, and it is told
 *   where on it. The colour is that palette's, whatever the picture's own is.
 * Entry: x and y from the middle of the view, the letter's place on the
 *   picture, the palette, the brightness, 256 for full. Exit: nothing.
 */
void AsciiLetterDraw(s16 x, s16 y, u16 texel_x, u16 texel_y, u16 palette, u16 bright) {
    const SpriteSheet *sheet;
    ScreenCut cut;

    sheet = MemoryAddress(loaded_blocks[SLOT_ASCII]);
    cut.left = x + view_middle_x;
    cut.top = y + view_middle_y;
    cut.right = cut.left + ASCII;
    cut.bottom = cut.top + ASCII;
    cut.s = texel_x;
    cut.t = texel_y;
    LetterDraw(&cut, &sheet->sprites[0], &sheet->palettes[palette], bright);
}

/*
 * @routine 80013D0C AsciiTextDraw
 * WHAT IT DOES: Writes an ASCII text in the small letters.
 * HOW: The letters from the space to the underscore lie in rows of eight on
 *   one picture; others leave a gap. A new line goes back to x and 8 down.
 * Entry: x and y from the middle of the view, the text, the palette, how
 *   bright it is, 256 for full. Exit: nothing.
 */
void AsciiTextDraw(s16 x, s16 y, const u8 *text, u16 palette, u16 bright) {
    s32 letter_x;
    s32 letter_y;
    s32 letter;
    u32 place;
    const u8 *next;

    letter_x = x;
    letter_y = y;
    next = text;
    while (*next != 0) {
        letter = *next;
        if (*next == '\n') {
            letter_x = x;
            letter_y += 8;
        } else {
            place = letter - ' ';
            if (place < 64) {
                AsciiLetterDraw(letter_x, letter_y, (s16)((place & 7) * 8), (s16)(place & 0x38), palette, bright);
            }
            letter_x += 8;
        }
        next++;
    }
}
