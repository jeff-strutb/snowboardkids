/* A plain rectangle, the darkness of the picture, and one picture turning
 * into another. */
#include "sbk.h"

#define ONE_TO_ONE (1 << 10)   /* a texture step of one texel a pixel */
#define TL_TILE 0              /* no mip-maps */

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define BLACK 255
#define SECOND_PLACE 256       /* where the second picture lies in texture memory */

/* first cycle: the first picture, and as much of its difference to the second
 * as the primitive's alpha says; second cycle: that as it is */
#define CROSSFADE_HI 0x2527FF
#define CROSSFADE_LO 0x1FFC9238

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

/* a picture of the sheet, by number */
#define PICTURE(sheet, number) ((Picture *)((s32)(sheet) + (number) * 8 + 8))

extern s16 screen_dark;       /* how dark the picture is, 0 to 255 */
extern Gfx flat_dl[];     /* goes back to the usual way of drawing sprites */
extern Gfx *gfx_next;      /* where the display list goes on */
extern s16 view_width;       /* the view's width */
extern s16 view_height;       /* its height */
extern s16 view_middle_x;       /* its middle on the screen */
extern s16 view_middle_y;

/*
 * @routine 80013DFC ScreenFillRectangle
 * WHAT IT DOES: Fills a rectangle of the screen with one colour. Nothing is
 *   known to reach it.
 * HOW: Only when all four edges lie on the screen; it does not cut it.
 * Entry: the edges in pixels, both corners included, and red, green and blue,
 *   0 to 255. Exit: nothing.
 */
void ScreenFillRectangle(s16 left, s16 top, s16 right, s16 bottom, s16 red, s16 green, s16 blue) {
    if (left >= 0 && left <= SCREEN_WIDTH && right >= 0 && right <= SCREEN_WIDTH && top >= 0 && top <= SCREEN_HEIGHT && bottom >= 0 && bottom <= SCREEN_HEIGHT) {
        gDPPipeSync(gfx_next++);
        gDPSetCycleType(gfx_next++, G_CYC_FILL);
        gDPSetRenderMode(gfx_next++, 0, 0);
        gDPSetFillColor(gfx_next++, GPACK_RGBA5551(red, green, blue, 1) << 16 | GPACK_RGBA5551(red, green, blue, 1));
        gDPFillRectangle(gfx_next++, left, top, right, bottom);
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 80013F88 ScreenDarkStep
 * WHAT IT DOES: Takes the picture's darkness one step up or down.
 * HOW: Held between 0 and 255.
 * Entry: the darkness now, the step, 1 to darken and 0 to clear.
 *   Exit: the new darkness, also in screen_dark.
 */
s32 ScreenDarkStep(s32 level, s16 step, u8 darker) {
    if (!darker) {
        step *= -1;
    }
    level += step;
    if (darker != 0) {
        if (level >= BLACK + 1) {
            level = BLACK;
        }
    } else {
        if (level < 0) {
            level = 0;
        }
    }
    screen_dark = level;
    return level;
}

/*
 * @routine 80013FEC PictureCrossfadeDraw
 * WHAT IT DOES: Draws one picture of a sheet part of the way to another.
 *   Nothing is known to reach it.
 * HOW: Both are loaded side by side and mixed by the combiner in two cycles.
 *   The rectangle has the first one's size, the palette is the second one's,
 *   256 colours.
 * Entry: x and y from the middle of the view, the sheet, the two pictures, how
 *   far, 0 for the first and 255 for the second. Exit: nothing.
 */
void PictureCrossfadeDraw(s16 x, s16 y, Sheet *sheet, u16 first, u16 second, u8 amount) {
    s32 unused;
    Picture *picture;
    s32 palettes;
    s32 unused2[4];
    Sheet *file;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    s32 unused3[3];

    file = sheet;
    picture = PICTURE(file, first);
    palettes = file->count * 8 + (s32)file + 8;
    s = picture->width;
    left = x + view_middle_x;
    top = y + view_middle_y;
    right = left + s;
    bottom = picture->height + top;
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
    gDPPipeSync(gfx_next++);
    gDPSetCycleType(gfx_next++, G_CYC_2CYCLE);
    gDPSetTextureLOD(gfx_next++, TL_TILE);
    gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, amount);
    gDPSetCombine(gfx_next++, CROSSFADE_HI, CROSSFADE_LO);
    gDPLoadMultiTile_8b(gfx_next++, picture->offset + (s32)file, 0, 0, G_IM_FMT_RGBA, picture->width, picture->height, 0, 0, picture->width, picture->height);
    picture = PICTURE(file, second);
    gDPLoadMultiTile_8b(gfx_next++, picture->offset + (s32)file, SECOND_PLACE, 1, G_IM_FMT_RGBA, picture->width, picture->height, 0, 0, picture->width, picture->height);
    gDPLoadTLUT_pal256(gfx_next++, picture->palette * 32 + palettes);
    gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
    gSPDisplayList(gfx_next++, flat_dl);
}
