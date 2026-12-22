/* Tinting a picture of 256 colours: a second palette is made from its own,
 * which stays as it was. */
#include "sbk2.h"

#define COLORS 256
#define SECOND (TINTED - 1)     /* where the second palette stands among the sheet's */

/*
 * WHAT IT DOES: Gives a palette the mark that tells it from what lay there before.
 * HOW: A sum over its colours.
 */
static void PaletteMark(SbkPalette *palette) {
    u32 mark;
    s32 i;

    mark = 0x811C9DC5;
    for (i = 0; i < palette->n; i++) {
        mark = (mark ^ palette->c[i]) * 0x01000193;
    }
    palette->gen = mark;
}

/*
 * @routine 8000BC70 PaletteTintOpen
 * WHAT IT DOES: Makes the two palettes of a sheet's first picture.
 * HOW: The second one stands behind the sheet's, as number TINTED counted from 1; the sheet is a copy,
 *   for the file is not written in.
 * Entry: where to put them, the sheet. Exit: nothing.
 */
void PaletteTintOpen(PaletteTint *tint, const SpriteSheet *sheet) {
    s32 i;

    tint->sheet = *sheet;
    tint->own = &sheet->wide[sheet->pictures[0].palette];
    for (i = 0; i < TINTED; i++) {
        tint->palettes[i] = i < sheet->palette_count ? sheet->wide[i] : *tint->own;
    }
    tint->palettes[SECOND].n = COLORS;
    tint->palettes[SECOND].c = tint->tinted;
    tint->sheet.wide = tint->palettes;
    tint->sheet.palette_count = TINTED;
    PaletteTintReset(tint);
}

/*
 * @routine 8000BCC4 PaletteTintReset
 * WHAT IT DOES: Copies a sheet's own palette over its second one. Nothing is known to reach it.
 * HOW: Copies 256 colours.
 * Entry: the palettes. Exit: nothing.
 */
void PaletteTintReset(PaletteTint *tint) {
    memcpy(tint->tinted, tint->own->c, sizeof(tint->tinted));
    PaletteMark(&tint->palettes[SECOND]);
}

/*
 * @routine 8000BCEC PaletteTintApply
 * WHAT IT DOES: Tints a palette.
 * HOW: A colour's grey is given the tint's proportions, so that its light stays; the result is mixed with the colour itself
 *   and held between 0 and 255. A black tint leaves the colours as they are. The last step keeps bits 0xF1 of each
 *   part, not 0xF8.
 * Entry: the palettes, the tint's red, green and blue in 16.16, how much of it in percent. Exit: nothing.
 */
void PaletteTintApply(PaletteTint *tint, s32 red, s32 green, s32 blue, s32 percent) {
    s32 i;
    s32 light;
    s32 grey;
    u32 color;
    u16 mixed;
    s32 r;
    s32 g;
    s32 b;
    s32 new_r;
    s32 new_g;
    s32 new_b;

    for (i = 0; i < COLORS; i++) {
        light = (red + green + blue) / 3 >> 16;
        color = tint->own->c[i];
        r = sbk_c8to5(sbk_rgba_r(color)) << 3;
        g = sbk_c8to5(sbk_rgba_g(color)) << 3;
        b = sbk_c8to5(sbk_rgba_b(color)) << 3;
        grey = (r + g + b) / 3;
        if (light != 0) {
            new_r = (red >> 16) * grey / light;
            new_g = (green >> 16) * grey / light;
            new_b = (blue >> 16) * grey / light;
            new_r = r + (new_r - r) * percent / (100 << 16);
            new_g = g + (new_g - g) * percent / (100 << 16);
            new_b = b + (new_b - b) * percent / (100 << 16);
            if (new_r > 0xFF) {
                new_r = 0xFF;
            }
            if (new_g > 0xFF) {
                new_g = 0xFF;
            }
            if (new_b > 0xFF) {
                new_b = 0xFF;
            }
            if (new_r < 0) {
                new_r = 0;
            }
            if (new_g < 0) {
                new_g = 0;
            }
            if (new_b < 0) {
                new_b = 0;
            }
        } else {
            new_r = r;
            new_g = g;
            new_b = b;
        }
        mixed = ((new_r & 0xF1) << 8) | ((new_g & 0xF1) << 3) | ((new_b & 0xF1) >> 2) | (sbk_rgba_a(color) != 0);
        tint->tinted[i] = sbk_rgba5551(mixed);
    }
    PaletteMark(&tint->palettes[SECOND]);
}
