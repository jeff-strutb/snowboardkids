/* Text on the screen: the two sizes of the coloured alphabet, written in the
 * game's own 16 bit characters, and the small one, written in ASCII. */
#include "sbk.h"

#define CI 2                   /* a texture of palette indexes */
#define CLAMP 2
#define ONE_TO_ONE (1 << 10)   /* a texture step of one texel a pixel */

#define TEXT_END 0xFFFF
#define TEXT_SPACE 0xFFFE
#define TEXT_NEWLINE 0xFFFD
#define TEXT_COLOUR 0xFFFC     /* the palette follows */

#define LINE_HEIGHT 16
#define BIG 16                 /* how wide a character is */
#define SMALL 8

#define SLOT_ASCII 6           /* the small letters, all on one picture */
#define SLOT_ALPHABET 0x22     /* the big alphabet; the small one is next */
#define PALETTE_SIZE 16
#define PALETTE_BYTES (PALETTE_SIZE * 2)
#define FULL_BRIGHT 256

typedef struct Picture {
    s32 offset;   /* of its texels, from the sheet's start */
    u16 palette;
    u8 width;
    u8 height;
} Picture;

/* a file of pictures: their list, the palettes after it, then the texels */
typedef struct Sheet {
    s32 pad0;
    s32 count;
    Picture pictures[1];
} Sheet;

extern s16 loaded_blocks[];     /* what each loaded file is known by */
extern Gfx *gfx_next;      /* where the display list goes on */
extern s16 view_width;       /* the view's width */
extern s16 view_height;       /* its height */
extern s16 view_middle_x;       /* its middle on the screen */
extern s16 view_middle_y;

void TextLetterDraw(s16 x, s16 y, u16 letter, u8 small, u16 bright, u16 alphabet);
void TextLetterDrawColour(s16 x, s16 y, u16 letter, u8 small, u16 bright, u16 palette, u16 alphabet);
void AsciiLetterDraw(s16 x, s16 y, u16 texel_x, u16 texel_y, u16 palette, u16 bright);
Sheet *MemoryAddress(s32 file);
u16 *MatrixHeapAlloc(s32 bytes);

/*
 * @routine 800128C8 TextDrawAlphabet
 * WHAT IT DOES: Writes a text in the letters' own colours, from any alphabet.
 *   Nothing is known to reach it.
 * HOW: Character by character to the end mark; a new line goes back to x and
 *   16 down, a space only moves on.
 * Entry: x and y from the middle of the view, the text, 1 for the small
 *   letters, how bright it is, 256 for full, the alphabet's slot. Exit: nothing.
 */
void TextDrawAlphabet(s16 x, s16 y, u16 *text, u8 small, u16 bright, u16 alphabet) {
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
void TextDraw(s16 x, s16 y, u16 *text, u8 small, u16 bright) {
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
 * HOW: Cut to the view. Its palette is copied to memory that lasts the frame,
 *   each colour that is not clear scaled down to the brightness.
 * Entry: x and y from the middle of the view, the letter, 1 for a small one,
 *   the brightness, 256 for full, the big alphabet's slot. Exit: nothing.
 */
void TextLetterDraw(s16 x, s16 y, u16 letter, u8 small, u16 bright, u16 alphabet) {
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    u16 *dimmed;
    s32 i;
    s32 width;
    s32 palettes;
    Sheet *sheet;
    u16 *palette;
    u16 *lit;
    Picture *picture;
    u16 red;
    u16 green;
    u16 blue;

    if (small == 0) {
        sheet = MemoryAddress(loaded_blocks[alphabet]);
        width = BIG;
    } else {
        sheet = MemoryAddress(loaded_blocks[alphabet + 1]);
        width = SMALL;
    }
    palettes = sheet->count * 8 + (s32)sheet + 8;
    left = x + view_middle_x;
    top = y + view_middle_y;
    right = width + left;
    bottom = top + LINE_HEIGHT;
    s = 0;
    t = 0;
    if (left >= view_middle_x + view_width / 2) {
        return;
    }
    if (top >= view_middle_y + view_height / 2) {
        return;
    }
    if (right < view_middle_x - view_width / 2) {
        return;
    }
    if (bottom < view_middle_y - view_height / 2) {
        return;
    }
    if (left < view_middle_x - view_width / 2) {
        s = view_middle_x - view_width / 2 - left;
        left = view_middle_x - view_width / 2;
    }
    if (top < view_middle_y - view_height / 2) {
        t = view_middle_y - view_height / 2 - top;
        top = view_middle_y - view_height / 2;
    }
    if (right >= view_middle_x + view_width / 2) {
        right = view_middle_x + view_width / 2 - 1;
    }
    if (bottom >= view_middle_y + view_height / 2) {
        bottom = view_middle_y + view_height / 2 - 1;
    }
    picture = (Picture *)((s32)sheet + letter * 8 + 8);
    palette = (u16 *)(picture->palette * PALETTE_BYTES + palettes);
    lit = MatrixHeapAlloc(PALETTE_BYTES);
    dimmed = lit;
    for (i = 0; i < PALETTE_SIZE; i++) {
        dimmed[i] = palette[i];
        if (dimmed[i] & 1) {
            red = (dimmed[i] >> 11) & 0x1F;
            green = (dimmed[i] >> 6) & 0x1F;
            blue = (dimmed[i] >> 1) & 0x1F;
            red = red * bright / FULL_BRIGHT;
            green = green * bright / FULL_BRIGHT;
            blue = blue * bright / FULL_BRIGHT;
            dimmed[i] = (red << 11) | (green << 6) | (blue << 1) | 1;
        }
    }
    gDPLoadTLUT_pal16(gfx_next++, 0, lit);
    gDPLoadTextureTile_4b(gfx_next++, picture->offset + (s32)sheet, CI, picture->width, picture->height, 0, 0, picture->width, picture->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
    gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
}

/*
 * @routine 8001303C TextDrawAlphabetColour
 * WHAT IT DOES: Writes a text in one colour, from any alphabet.
 * HOW: As TextDrawAlphabet, with one of the alphabet's palettes for all letters.
 * Entry: x and y from the middle of the view, the text, 1 for the small
 *   letters, how bright it is, 256 for full, the palette, the alphabet's slot.
 *   Exit: nothing.
 */
void TextDrawAlphabetColour(s16 x, s16 y, u16 *text, u8 small, u16 bright, u16 palette, u16 alphabet) {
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
void TextDrawColour(s16 x, s16 y, u16 *text, u8 small, u16 bright, u16 palette) {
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
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    u16 *dimmed;
    s32 i;
    s32 width;
    s32 palettes;
    Sheet *sheet;
    Picture *picture;
    u16 red;
    u16 green;
    u16 blue;

    if (small == 0) {
        sheet = MemoryAddress(loaded_blocks[alphabet]);
        width = BIG;
    } else {
        sheet = MemoryAddress(loaded_blocks[alphabet + 1]);
        width = SMALL;
    }
    palettes = sheet->count * 8 + (s32)sheet + 8;
    left = x + view_middle_x;
    top = y + view_middle_y;
    right = width + left;
    bottom = top + LINE_HEIGHT;
    s = 0;
    t = 0;
    if (left >= view_middle_x + view_width / 2) {
        return;
    }
    if (top >= view_middle_y + view_height / 2) {
        return;
    }
    if (right < view_middle_x - view_width / 2) {
        return;
    }
    if (bottom < view_middle_y - view_height / 2) {
        return;
    }
    if (left < view_middle_x - view_width / 2) {
        s = view_middle_x - view_width / 2 - left;
        left = view_middle_x - view_width / 2;
    }
    if (top < view_middle_y - view_height / 2) {
        t = view_middle_y - view_height / 2 - top;
        top = view_middle_y - view_height / 2;
    }
    if (right >= view_middle_x + view_width / 2) {
        right = view_middle_x + view_width / 2 - 1;
    }
    if (bottom >= view_middle_y + view_height / 2) {
        bottom = view_middle_y + view_height / 2 - 1;
    }
    dimmed = MatrixHeapAlloc(PALETTE_BYTES);
    for (i = 0; i < PALETTE_SIZE; i++) {
        dimmed[i] = ((u16 *)(palette * PALETTE_BYTES + palettes))[i];
        if (dimmed[i] & 1) {
            red = (dimmed[i] >> 11) & 0x1F;
            green = (dimmed[i] >> 6) & 0x1F;
            blue = (dimmed[i] >> 1) & 0x1F;
            red = red * bright / FULL_BRIGHT;
            green = green * bright / FULL_BRIGHT;
            blue = blue * bright / FULL_BRIGHT;
            dimmed[i] = (red << 11) | (green << 6) | (blue << 1) | 1;
        }
    }
    gDPLoadTLUT_pal16(gfx_next++, 0, dimmed);
    picture = (Picture *)((s32)sheet + letter * 8 + 8);
    gDPLoadTextureTile_4b(gfx_next++, picture->offset + (s32)sheet, CI, picture->width, picture->height, 0, 0, picture->width, picture->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
    gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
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
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    u16 *dimmed;
    s32 i;
    Picture *picture;
    s32 palettes;
    Sheet *sheet;
    s32 width;
    s32 height;
    s16 used;
    u16 red;
    u16 green;
    u16 blue;

    sheet = MemoryAddress(loaded_blocks[SLOT_ASCII]);
    palettes = sheet->count * 8 + (s32)sheet + 8;
    picture = &sheet->pictures[0];
    used = sheet->pictures[0].palette;
    left = x + view_middle_x;
    top = y + view_middle_y;
    width = 8;
    height = 8;
    right = left + width;
    bottom = top + height;
    s = 0;
    t = 0;
    if (left >= view_middle_x + view_width / 2) {
        return;
    }
    if (top >= view_middle_y + view_height / 2) {
        return;
    }
    if (right < view_middle_x - view_width / 2) {
        return;
    }
    if (bottom < view_middle_y - view_height / 2) {
        return;
    }
    if (left < view_middle_x - view_width / 2) {
        s = view_middle_x - view_width / 2 - left;
        left = view_middle_x - view_width / 2;
    }
    if (top < view_middle_y - view_height / 2) {
        t = view_middle_y - view_height / 2 - top;
        top = view_middle_y - view_height / 2;
    }
    if (right >= view_middle_x + view_width / 2) {
        right = view_middle_x + view_width / 2 - 1;
    }
    if (bottom >= view_middle_y + view_height / 2) {
        bottom = view_middle_y + view_height / 2 - 1;
    }
    s += texel_x;
    t += texel_y;
    if (used != palette) {
        used = palette;
    }
    dimmed = MatrixHeapAlloc(PALETTE_BYTES);
    for (i = 0; i < PALETTE_SIZE; i++) {
        dimmed[i] = ((u16 *)(used * PALETTE_BYTES + palettes))[i];
        if (dimmed[i] & 1) {
            red = (dimmed[i] >> 11) & 0x1F;
            green = (dimmed[i] >> 6) & 0x1F;
            blue = (dimmed[i] >> 1) & 0x1F;
            red = red * bright / FULL_BRIGHT;
            green = green * bright / FULL_BRIGHT;
            blue = blue * bright / FULL_BRIGHT;
            dimmed[i] = (red << 11) | (green << 6) | (blue << 1) | 1;
        }
    }
    gDPLoadTextureTile_4b(gfx_next++, picture->offset + (s32)sheet, CI, picture->width, picture->height, 0, 0, picture->width, picture->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(gfx_next++, 0, dimmed);
    gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
}

/*
 * @routine 80013D0C AsciiTextDraw
 * WHAT IT DOES: Writes an ASCII text in the small letters.
 * HOW: The letters from the space to the underscore lie in rows of eight on
 *   one picture; others leave a gap. A new line goes back to x and 8 down.
 * Entry: x and y from the middle of the view, the text, the palette, how
 *   bright it is, 256 for full. Exit: nothing.
 */
void AsciiTextDraw(s16 x, s16 y, u8 *text, u16 palette, u16 bright) {
    s32 letter_x;
    s32 letter_y;
    s32 letter;
    u32 place;
    u8 *next;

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
