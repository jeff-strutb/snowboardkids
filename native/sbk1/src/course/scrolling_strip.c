/* A strip of a course whose texture runs: its display list is drawn with the
 * picture's window moved on a little every frame. Some make a noise. */
#include "sbk.h"

typedef struct Strip {
    OBJECT_HEAD(Strip);    /* arg: which strip */
    const SbkImage *texels;
    const SbkPalette *palette;
    s16 scroll;
    Gfx *list;
    s32 late;              /* drawn with the see-through things */
    s32 noise;             /* the place it is heard at, 0 none */
} Strip;
OBJECT_FITS(Strip);

typedef struct {
    Gfx *list;
    u16 image;
    u8 late;
    u8 noise;
} StripKind; /* 8 */

extern StripKind scrolling_strips[];
extern Vec3i scrolling_strip_noise_places[];       /* where the noises come from */

/*
 * @routine 800572A0 ScrollingStripDraw
 * WHAT IT DOES: Draws the strip.
 * HOW: Binds the 32 by 64 picture and its palette, moves the picture's window
 *   down by the scroll and calls the strip's own list. The window is the whole
 *   picture, which repeats both ways, so moving it runs the picture along. (The
 *   console was given a window of no width; it only reads the width of a
 *   picture that ends at its edge.)
 * Entry: the object. Exit: nothing.
 */
void ScrollingStripDraw(Strip *o) {
    gDPPipeSync(gfx_next++);
    gSPMatrix(gfx_next++, &mtx_identity, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
    gDPLoadTextureBlock_4b(gfx_next++, o->texels, G_IM_FMT_CI, 32, 64, 0, G_TX_WRAP, G_TX_WRAP, 5, 6, 0, 0);
    gDPSetTileSize(gfx_next++, G_TX_RENDERTILE, 0, o->scroll << 2, 31 << 2, (o->scroll + 63) << 2);
    gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
    gSPDisplayList(gfx_next++, o->list);
}

/*
 * @routine 80057548 ScrollingStripUpdate
 * WHAT IT DOES: Runs the strip's texture on and has it drawn, every tick.
 * HOW: The scroll goes round in 64 lines, two in one of the console's frames. A
 *   strip with a noise asks for it again each tick from its place.
 * Entry: the object. Exit: nothing.
 */
void ScrollingStripUpdate(Strip *o) {
    o->scroll += TickStep(2);
    o->scroll &= 0x3F;
    if (o->noise != 0) {
        SoundRequestWithPitch(0xE, &scrolling_strip_noise_places[o->noise], 0x7F, 0x32, 0.0f, 10);
    }
    if (o->late != 0) {
        DrawQueueAdd(&scene_draw_list_7, ScrollingStripDraw, o);
    } else {
        DrawQueueAdd(&scene_draw_list_1, ScrollingStripDraw, o);
    }
}

/*
 * @routine 80057600 ScrollingStripInit
 * WHAT IT DOES: Sets up a strip.
 * HOW: Finds its picture and takes the rest from its entry in scrolling_strips.
 * Entry: the object. Exit: nothing.
 */
void ScrollingStripInit(Strip *o) {
    o->scroll = 0;
    SpriteFind(MemoryAddress(loaded_blocks[0x1C]), scrolling_strips[o->arg].image, &o->texels, &o->palette);
    o->list = scrolling_strips[o->arg].list;
    o->late = scrolling_strips[o->arg].late;
    o->noise = scrolling_strips[o->arg].noise;
    ObjectSetUpdate(o, ScrollingStripUpdate);
}
