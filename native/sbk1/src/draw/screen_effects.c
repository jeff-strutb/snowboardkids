/* A plain rectangle, the darkness of the picture, and one picture turning
 * into another. */
#include "sbk.h"
#include "frame.h"

#define ONE_TO_ONE (1 << 10)   /* a texture step of one texel a pixel */
#define TL_TILE 0              /* no mip-maps */

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define BLACK 255

/* first cycle: the first picture, and as much of its difference to the second
 * as the primitive's alpha says; second cycle: that as it is */
#define CROSSFADE_HI 0x2527FF
#define CROSSFADE_LO 0x1FFC9238

extern s16 screen_dark;       /* how dark the picture is, 0 to 255 */
extern Gfx flat_dl[];     /* goes back to the usual way of drawing sprites */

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
 * Entry: the darkness now, the step for one of the console's frames (what is
 *   due in this tick is worked out here), 1 to darken and 0 to clear.
 *   Exit: the new darkness, also in screen_dark.
 */
s32 ScreenDarkStep(s32 level, s16 step, u8 darker) {
    if (!darker) {
        step *= -1;
    }
    level += TickStep(step);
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
 * HOW: Both are bound, each to a slot of its own, and mixed by the combiner in two cycles.
 *   The rectangle has the first one's size, the palette is the second one's,
 *   256 colours.
 * Entry: x and y from the middle of the view, the sheet, the two pictures, how
 *   far, 0 for the first and 255 for the second. Exit: nothing.
 */
void PictureCrossfadeDraw(s16 x, s16 y, const SpriteSheet *sheet, u16 first, u16 second, u8 amount) {
    const Sprite *from;
    const Sprite *to;
    ScreenCut cut;

    from = &sheet->sprites[first];
    to = &sheet->sprites[second];
    cut.left = x + view_middle_x;
    cut.top = y + view_middle_y;
    cut.right = cut.left + from->width;
    cut.bottom = cut.top + from->height;
    cut.s = 0;
    cut.t = 0;
    if (!ScreenCutToView(&cut, 1)) {
        return;
    }
    gDPSetCycleType(gfx_next++, G_CYC_2CYCLE);
    gDPSetTextureLOD(gfx_next++, TL_TILE);
    gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, amount);
    gDPSetCombine(gfx_next++, CROSSFADE_HI, CROSSFADE_LO);
    gDPLoadMultiTile_8b(gfx_next++, from->image, 0, 0, G_IM_FMT_CI, from->width, from->height, 0, 0, from->width, from->height);
    gDPLoadMultiTile_8b(gfx_next++, to->image, 0, 1, G_IM_FMT_CI, to->width, to->height, 0, 0, to->width, to->height);
    gDPLoadTLUT_pal256(gfx_next++, &sheet->wide[to->palette]);
    gSPTextureRectangle(gfx_next++, cut.left << 2, cut.top << 2, cut.right << 2, cut.bottom << 2, 0, cut.s << 5, cut.t << 5, ONE_TO_ONE, ONE_TO_ONE);
    gSPDisplayList(gfx_next++, flat_dl);
}
