/* The smoke around a rider who is thrown into the air. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define FIRST_IMAGE 0x2F
#define BODY_PART 6

typedef struct Smoke {
    OBJECT_HEAD(Smoke); /* arg: the rider */
    Vec3i pos;
    Mtx *mtx;
    s8 moved; /* its matrix must be made again */
    s8 age;
} Smoke;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx cutout_setup_dl[];                /* sets up: see-through sprites */
extern Vtx smoke_square[];                /* the square it is drawn on */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern u8 race_paused;                   /* the race is paused */
extern void *scene_draw_list_4;

s32 RandomDraw(void);
void *MemoryAddress(s32 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
Mtx *MatrixMake(Xform *place);
s32 ViewDrawsPoint(Vec3i *pos);

/*
 * @routine 8004F68C RiderSmokeDraw
 * WHAT IT DOES: Draws a puff of smoke into the current view.
 * HOW: The matrix is made on the first view that sees it and kept for the
 *   others. Two frames to an image, a 32 by 32 one.
 * Entry: the puff. Exit: nothing.
 */
void RiderSmokeDraw(Smoke *o) {
    Xform place;
    void *image;
    void *palette;

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->moved != 0) {
            o->moved = 0;
            place = xform_identity;
            place.x = o->pos.x;
            place.y = o->pos.y;
            place.z = o->pos.z;
            o->mtx = MatrixMake(&place);
        }
        if (o->mtx != NULL) {
            SpriteFind(MemoryAddress(loaded_blocks[FILE_EFFECTS]), (o->age >> 1) + FIRST_IMAGE, &image, &palette);
            gSPDisplayList(gfx_next++, cutout_setup_dl);
            gDPLoadTextureBlock_4b(gfx_next++, image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, smoke_square, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        }
    }
}

/*
 * @routine 8004F9CC RiderSmokeUpdate
 * WHAT IT DOES: Runs a puff of smoke for twelve frames. It does not move.
 * HOW: Counts its age.
 * Entry: the puff. Exit: nothing.
 */
void RiderSmokeUpdate(Smoke *o) {
    if (race_paused == 0) {
        o->age++;
        if (o->age == 12) {
            ObjectFree(o);
            return;
        }
    }
    if (o->age < 0) {
        o->age = 0;
    }
    DrawQueueAdd(&scene_draw_list_4, RiderSmokeDraw, o);
}

/*
 * @routine 8004FA44 RiderSmokeInit
 * WHAT IT DOES: Starts a puff of smoke near a rider's seventh body part.
 * HOW: Up to 2 units away on each axis, by chance.
 * Entry: the puff. Exit: nothing.
 */
void RiderSmokeInit(Smoke *o) {
    o->age = -1;
    o->pos.x = riders[o->arg].part_places[BODY_PART].x + ((RandomDraw() - 0x80) << 10);
    o->pos.y = riders[o->arg].part_places[BODY_PART].y + ((RandomDraw() - 0x80) << 10);
    o->pos.z = riders[o->arg].part_places[BODY_PART].z + ((RandomDraw() - 0x80) << 10);
    RiderSmokeUpdate(o);
    ObjectSetUpdate(o, RiderSmokeUpdate);
}
