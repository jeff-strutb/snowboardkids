/* Falling snow: a box of flakes that repeats itself, so that every view is in
 * the middle of it. */
#include "sbk.h"

typedef struct Snowfall {
    OBJECT_HEAD(Snowfall);
    Vec3i *flakes;
    const SbkPalette *palette;
    const SbkImage *image;
    s16 count;
} Snowfall;
OBJECT_FITS(Snowfall);

#define EFFECT_IMAGES 28 /* in the list of loaded files */
#define FLAKES_BLOCK 37
#define FLAKE_IMAGE 66
#define BOX 0x1000000    /* 256 units to a side */

extern u8 player_count;                     /* how the screen is split */
extern u8 view_number;                     /* the view being drawn */
extern Xform xform_identity;                  /* no turn, no place */
extern Gfx cutout_setup_dl[];                  /* render mode of a flat cut-out picture */
extern Vtx snowflake_corners[3];                 /* a flake's triangle */

/*
 * @routine 80063A9C SnowfallDraw
 * WHAT IT DOES: Draws the snow round one view.
 * HOW: One picture for all. Each flake is taken round the box to where it comes
 *   nearest the eye, and drawn as a triangle turned to it.
 * Entry: the snow. Exit: nothing.
 */
void SnowfallDraw(Snowfall *o) {
    s32 x;
    s32 y;
    s32 z;
    Xform turn;
    s32 i;
    Mtx *mtx;

    gDPLoadTextureBlock_4b(gfx_next++, o->image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
    gSPDisplayList(gfx_next++, cutout_setup_dl);
    turn = xform_identity;
    x = -cameras[view_number].look.x;
    y = -cameras[view_number].look.y;
    z = -cameras[view_number].look.z;
    for (i = 0; i < o->count; i++) {
        turn.x = ((o->flakes[i].x - (x & (BOX - 1))) & (BOX - 1)) + x - BOX / 2;
        turn.y = ((o->flakes[i].y - (y & (BOX - 1))) & (BOX - 1)) + y - BOX / 2;
        turn.z = ((o->flakes[i].z - (z & (BOX - 1))) & (BOX - 1)) + z - BOX / 2;
        mtx = MatrixMake(&turn);
        if (mtx != NULL) {
            gSPMatrix(gfx_next++, mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, snowflake_corners, 3, 0);
            gSP1Triangle(gfx_next++, 0, 2, 1);
        }
    }
}

/*
 * @routine 80063E70 SnowfallUpdate
 * WHAT IT DOES: Lets the snow fall and drift, in a pause too.
 * HOW: Ten units aside and three down in each of the console's frames. A flake
 *   that leaves the box at the side comes in again on the other at a random
 *   place; below, it comes round at the top.
 * Entry: the snow. Exit: nothing.
 */
void SnowfallUpdate(Snowfall *o) {
    s32 i;

    for (i = 0; i < o->count; i++) {
        o->flakes[i].x += TickStep(0xA0000);
        if (o->flakes[i].x >= BOX) {
            o->flakes[i].z = RandomDraw() << 16;
            o->flakes[i].y = RandomDraw() << 16;
            o->flakes[i].x = 0;
        }
        o->flakes[i].y -= TickStep(0x30000);
        o->flakes[i].y &= BOX - 1;
    }
    DrawQueueAdd(&scene_draw_list_5, SnowfallDraw, o);
}

/*
 * @routine 80063FC0 SnowfallInit
 * WHAT IT DOES: Makes it snow.
 * HOW: 60 flakes with one view, 15 when the screen is split; strews them over
 *   the box in memory of their own.
 * Entry: the snow. Exit: nothing.
 */
void SnowfallInit(Snowfall *o) {
    s32 i;

    if (player_count != 0) {
        o->count = 15;
    } else {
        o->count = 60;
    }
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), FLAKE_IMAGE, &o->image, &o->palette);
    loaded_blocks[FLAKES_BLOCK] = MemoryTake(o->count * sizeof(Vec3i));
    o->flakes = MemoryAddress(loaded_blocks[FLAKES_BLOCK]);
    for (i = 0; i < o->count; i++) {
        o->flakes[i].x = RandomDraw() << 16;
        o->flakes[i].y = RandomDraw() << 16;
        o->flakes[i].z = RandomDraw() << 16;
    }
    ObjectSetUpdate(o, SnowfallUpdate);
}
