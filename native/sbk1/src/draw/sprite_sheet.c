/* Sprite sheets: finding a sprite's image and its colours, and a palette under
 * another light. */
#include "sbk.h"

#define FULL_BRIGHT 256
#define HASH_START 2166136261u
#define HASH_STEP 16777619u

/*
 * WHAT IT DOES: Finds a sprite's image and its own palette of 16 colours.
 * Entry: the sheet; which sprite; where to put the two. Exit: nothing.
 */
void SpriteFind(const SpriteSheet *sheet, u16 index, const SbkImage **image, const SbkPalette **palette) {
    *image = sheet->sprites[index].image;
    *palette = &sheet->palettes[sheet->sprites[index].palette];
}

/*
 * WHAT IT DOES: Finds a sprite's image and another palette of the sheet.
 */
void SpriteFindRecoloured(const SpriteSheet *sheet, u16 index, u16 colours, const SbkImage **image, const SbkPalette **palette) {
    *image = sheet->sprites[index].image;
    *palette = &sheet->palettes[colours];
}

/*
 * WHAT IT DOES: SpriteFind, with the sprite's size.
 */
void SpriteFindSized(const SpriteSheet *sheet, u16 index, const SbkImage **image, const SbkPalette **palette, s16 *width, s16 *height) {
    SpriteFind(sheet, index, image, palette);
    *width = sheet->sprites[index].width;
    *height = sheet->sprites[index].height;
}

/*
 * WHAT IT DOES: Makes a palette for this frame of the colours of another under a light.
 * HOW: The console's arithmetic: a colour is 16 bits, 5 for each channel; each channel
 *   times the light, over 256, put together again in 16 bits. A light above full
 *   carries a channel over into the next as it did there. Colours that are not seen
 *   stay as they are. The palette and its colours lie in the frame's heap; gen is a
 *   hash of the colours, by which the drawer tells it from others that lay there.
 * Entry: the palette; the light, 256 for full. Exit: the lit one; the palette itself
 *   in full light, or without room.
 */
const SbkPalette *PaletteLit(const SbkPalette *from, u16 bright) {
    SbkPalette *lit;
    u32 hash;
    u32 colour;
    u16 red;
    u16 green;
    u16 blue;
    s32 i;

    if (bright == FULL_BRIGHT) {
        return from;
    }
    lit = MatrixHeapAlloc(sizeof(SbkPalette) + from->n * sizeof(lit->c[0]));
    if (lit == NULL) {
        return from;
    }
    memset(lit, 0, sizeof(*lit));
    lit->n = from->n;
    lit->c = (u32 *)(lit + 1);
    hash = HASH_START;
    for (i = 0; i < from->n; i++) {
        colour = from->c[i];
        if (sbk_rgba_a(colour) != 0) {
            red = sbk_c8to5(sbk_rgba_r(colour));
            green = sbk_c8to5(sbk_rgba_g(colour));
            blue = sbk_c8to5(sbk_rgba_b(colour));
            red = red * bright / FULL_BRIGHT;
            green = green * bright / FULL_BRIGHT;
            blue = blue * bright / FULL_BRIGHT;
            colour = sbk_rgba5551((u16)((red << 11) | (green << 6) | (blue << 1) | 1));
        }
        lit->c[i] = colour;
        hash = (hash ^ colour) * HASH_STEP;
    }
    lit->gen = hash;
    return lit;
}
