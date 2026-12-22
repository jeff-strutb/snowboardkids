/* A 64 by 64 picture from the sheet in slot 13, drawn at any scale. */
#include "sbk.h"

#define CI 2                   /* a texture of palette indexes */
#define CLAMP 2
#define ONE_TO_ONE (1 << 10)   /* a texture step of one texel a pixel */

#define SLOT_CAPTURED 13
#define SIDE 64                /* the picture is square */
#define SCALE_BITS 5           /* a scale of 32 draws it as it is */

extern s16 loaded_blocks[];     /* what each loaded file is known by */
extern Gfx *gfx_next;      /* where the display list goes on */
extern s16 view_width;       /* the view's width */
extern s16 view_height;       /* its height */
extern s16 view_middle_x;       /* its middle on the screen */
extern s16 view_middle_y;

void *MemoryAddress(s32 file);
void SpriteFind(void *sheet, u16 picture, u16 **texels, u16 **palette);

/*
 * @routine 80011854 CapturedPictureNothing
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void CapturedPictureNothing(void) {
}

/*
 * @routine 8001185C CapturedPictureDraw
 * WHAT IT DOES: Draws one 64 by 64 picture of the sheet in slot 13, scaled,
 *   as far as it lies in the view. Nothing is known to reach it.
 * HOW: The four edges are worked out in quarters of a pixel and cut to the
 *   view. Two bugs: the texture's address is that of the local that holds it,
 *   and the scale changes the rectangle only, never the texture's step, so
 *   the texture would be garbage and unscaled.
 * Entry: x and y from the middle of the view, a word it does not use, the
 *   picture, the two scales, 1 to 512 with 32 for full size. Exit: nothing.
 */
void CapturedPictureDraw(s16 x, s16 y, u16 unused, u16 picture, u16 scale_x, u16 scale_y) {
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    s32 step_s;
    s32 step_t;
    s16 view_left;
    s16 view_top;
    s16 view_right;
    s16 view_bottom;
    u16 *texels;
    u16 *palette;

    if (scale_x <= 512 && scale_x > 0 && scale_y <= 512 && scale_y > 0) {
        left = (x + view_middle_x) << 2;
        top = (y + view_middle_y) << 2;
        right = left + (((scale_x * SIDE) << 2) >> SCALE_BITS);
        bottom = top + (((scale_y * SIDE) << 2) >> SCALE_BITS);
        view_top = (view_middle_y - view_height / 2) << 2;
        view_bottom = (view_middle_y + view_height / 2) << 2;
        view_left = (view_middle_x - view_width / 2) << 2;
        view_right = (view_middle_x + view_width / 2) << 2;
        if (left >= view_right) {
            return;
        }
        if (top >= view_bottom) {
            return;
        }
        if (right < view_left) {
            return;
        }
        if (bottom < view_top) {
            return;
        }
        if (left < view_left) {
            left = view_left;
        }
        if (top < view_top) {
            top = view_top;
        }
        if (right >= view_right) {
            right = view_right - 4;
        }
        if (bottom >= view_bottom) {
            bottom = view_bottom - 4;
        }
        SpriteFind(MemoryAddress(loaded_blocks[SLOT_CAPTURED]), picture, &texels, &palette);
        gDPLoadTextureBlock_4b(gfx_next++, &texels, CI, SIDE, SIDE, 0, CLAMP, CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, palette);
        gSPTextureRectangle(gfx_next++, left, top, right, bottom, 0, 0, 0, ONE_TO_ONE, ONE_TO_ONE);
    }
}
