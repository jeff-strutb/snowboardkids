/* A strip of a course whose texture runs: its display list is drawn with the
 * second tile moved on a little every frame. Some make a noise. */
#include "sbk.h"

#ifndef G_MW_SEGMENT
#endif

typedef struct Strip {
    OBJECT_HEAD(Strip);    /* arg: which strip */
    void *texels;          /* 0x18 */
    void *palette;         /* 0x1C */
    s16 scroll;            /* 0x20 */
    u8 pad22[2];
    Gfx *list;             /* 0x24 */
    s32 late;              /* 0x28: drawn with the see-through things */
    s32 noise;             /* 0x2C: the place it is heard at, 0 none */
} Strip;

typedef struct {
    Gfx *list;
    u16 image;
    u8 late;
    u8 noise;
} StripKind; /* 8 */

extern s16 loaded_blocks[];         /* handles of the loaded files */
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *scene_draw_list_1;
extern void *scene_draw_list_7;
extern StripKind scrolling_strips[];
extern Vec3i scrolling_strip_noise_places[];       /* where the noises come from */
extern Mtx mtx_identity;           /* the identity */

void *MemoryAddress(s32 handle);
void SpriteFind(void *sheet, u16 image, void **texels, void **palette);
void DrawQueueAdd();
void ObjectSetUpdate();
void SoundRequestWithPitch(s16 sound, Vec3i *pos, s16 a2, s16 a3, f32 a4, s16 a5);

/*
 * @routine 800572A0 ScrollingStripDraw
 * WHAT IT DOES: Draws the strip.
 * HOW: Points segments 2 and 3 at the course's files, loads the 32 by 64
 *   picture and its palette, moves the tile down by the scroll and calls the
 *   strip's own list.
 * Entry: the object. Exit: nothing.
 */
void ScrollingStripDraw(Strip *o) {
    s32 unused1;
    s32 unused2;
    s32 unused3;

    gDPPipeSync(gfx_next++);
    gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[8]));
    gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[9]));
    gSPMatrix(gfx_next++, &mtx_identity, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
    gDPLoadTextureBlock_4b(gfx_next++, o->texels, G_IM_FMT_CI, 32, 64, 0, 0, 0, 5, 6, 0, 0);
    gDPSetTileSize(gfx_next++, G_TX_RENDERTILE, 0, o->scroll << 2, 0, (o->scroll + 0x40) << 2);
    gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
    gSPDisplayList(gfx_next++, o->list);
}

/*
 * @routine 80057548 ScrollingStripUpdate
 * WHAT IT DOES: Runs the strip's texture on and has it drawn, every frame.
 * HOW: The scroll goes round in 64 lines, two a frame. A strip with a noise asks
 *   for it again each frame from its place.
 * Entry: the object. Exit: nothing.
 */
void ScrollingStripUpdate(Strip *o) {
    o->scroll += 2;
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
