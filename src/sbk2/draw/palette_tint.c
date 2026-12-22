/* Tinting a picture of 256 colours: a second palette is made from its own,
 * which stays as it was. */
#include "sbk2.h"

#define COLORS 256
#define PALETTE_BYTES (COLORS * 2)

typedef struct Picture {
    u8 *image;
    u8 *palette;
    u16 width;
    u16 height;
} Picture;

typedef struct Tint {
    void *sheet;
    s16 *tinted;                /* the sheet's second palette */
    s16 *own;                   /* the picture's own */
} Tint;

void SheetFindPicture(void *sheet, u16 number, Picture *picture);

/*
 * @routine 8000BC70 PaletteTintOpen
 * WHAT IT DOES: Finds the two palettes of a sheet's first picture.
 * HOW: The second one lies right behind the picture's own.
 * Entry: where to put them, the sheet. Exit: nothing.
 */
void PaletteTintOpen(Tint *tint, void *sheet) {
    Picture picture;

    SheetFindPicture(sheet, 0, &picture);
    tint->sheet = sheet;
    tint->tinted = (s16 *)(picture.palette + PALETTE_BYTES);
    tint->own = (s16 *)picture.palette;
}

/*
 * @routine 8000BCC4 PaletteTintReset
 * WHAT IT DOES: Copies a sheet's own palette over its second one. Nothing is known to reach it.
 * HOW: Copies 256 colours.
 * Entry: the palettes. Exit: nothing.
 */
void PaletteTintReset(Tint *tint) {
    memcpy(tint->tinted, tint->own, PALETTE_BYTES);
}

/*
 * @routine 8000BCEC PaletteTintApply
 * WHAT IT DOES: Tints a palette.
 * HOW: A colour's grey is given the tint's proportions, so that its light stays; the result is mixed with the colour itself
 *   and held between 0 and 255. A black tint leaves the colours as they are. The last step keeps bits 0xF1 of each
 *   part, not 0xF8.
 * Entry: the palettes, the tint's red, green and blue in 16.16, how much of it in percent. Exit: nothing.
 */
void PaletteTintApply(Tint *tint, s32 red, s32 green, s32 blue, s32 percent) {
    s32 i;
    s32 light;
    s32 grey;
    s16 color;
    s16 mixed;
    s32 r;
    s32 g;
    s32 b;
    s32 new_r;
    s32 new_g;
    s32 new_b;

    for (i = 0; i < COLORS; i++) {
        light = (red + green + blue) / 3 >> 16;
        color = tint->own[i];
        r = (color & 0xF800) >> 8;
        g = (color & 0x7C0) >> 3;
        b = (color & 0x3E) << 2;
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
        mixed = ((new_r & 0xF1) << 8) | ((new_g & 0xF1) << 3) | ((new_b & 0xF1) >> 2) | (color & 1);
        tint->tinted[i] = mixed;
    }
}
