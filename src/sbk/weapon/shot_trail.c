/* The puffs a shot leaves behind it: they grow and fade. */
#include "sbk.h"

#define FILE_SHOTS 30

typedef struct Puff {
    OBJECT_HEAD(Puff);
    Vec3i pos;
    Mtx *mtx;
    void *palette;
    void *image;
    s16 alpha;
    s16 size;    /* 16 is full size */
    u8 index;    /* its image in the file */
    u8 moved;    /* its matrix must be made again */
} Puff;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx puff_setup_dl[];                /* sets up: a sprite in one colour, see-through */
extern Vtx shot_square[];                /* the square it is drawn on */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern u8 race_paused;                   /* the race is paused */
extern void *scene_draw_list_7;

void *MemoryAddress(s32 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
Mtx *MatrixMake(Xform *place);
void *ObjectMakeRaw(void (*update)(), u16 pool, s32 priority);

/*
 * @routine 8004E604 ShotTrailDraw
 * WHAT IT DOES: Draws a puff into the current view.
 * HOW: The matrix, with its size, is made on the frame's first view and kept
 *   for the others.
 * Entry: the puff. Exit: nothing.
 */
void ShotTrailDraw(Puff *o) {
    s32 unused;
    Xform place;

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
    if (o->moved != 0) {
        o->moved = 0;
        place = xform_identity;
        place.m[0][0] = o->size << 8;
        place.m[1][1] = o->size << 8;
        place.m[2][2] = o->size << 8;
        place.x = o->pos.x;
        place.y = o->pos.y;
        place.z = o->pos.z;
        o->mtx = MatrixMake(&place);
    }
    if (o->mtx != NULL) {
        gSPDisplayList(gfx_next++, puff_setup_dl);
        gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, 255, o->alpha);
        gDPLoadTextureBlock_4b(gfx_next++, o->image, G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(gfx_next++, shot_square, 4, 0);
        gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
    }
}

/*
 * @routine 8004E960 ShotTrailUpdate
 * WHAT IT DOES: Runs a puff until it has faded.
 * HOW: Each frame 0x30 less alpha and 3/16 more size.
 * Entry: the puff. Exit: nothing.
 */
void ShotTrailUpdate(Puff *o) {
    if (race_paused == 0) {
        o->alpha -= 0x30;
        o->size += 3;
        if (o->alpha <= 0x20) {
            ObjectFree(o);
            return;
        }
    }
    DrawQueueAdd(&scene_draw_list_7, ShotTrailDraw, o);
}

/*
 * @routine 8004E9D0 ShotTrailInit
 * WHAT IT DOES: Starts a puff.
 * HOW: Looks its image up. It is first drawn on the next frame.
 * Entry: the puff. Exit: nothing.
 */
void ShotTrailInit(Puff *o) {
    o->alpha = 0xF0;
    o->size = 0x10;
    SpriteFind(MemoryAddress(loaded_blocks[FILE_SHOTS]), o->index, &o->image, &o->palette);
    ObjectSetUpdate(o, ShotTrailUpdate);
}

/*
 * @routine 8004EA34 ShotTrailMake
 * WHAT IT DOES: Makes a puff at a place.
 * HOW: The object keeps what its last owner left, so every field is set here
 *   or by the first frame, but not the matrix, which the drawing makes.
 * Entry: the place, the image's number in the file. Exit: nothing.
 */
void ShotTrailMake(s32 x, s32 y, s32 z, s16 index) {
    Puff *o;

    o = ObjectMakeRaw(ShotTrailInit, 0, 2);
    if (o != NULL) {
        o->index = index;
        o->pos.x = x;
        o->pos.y = y;
        o->pos.z = z;
    }
}
