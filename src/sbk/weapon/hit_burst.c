/* The burst seen where a shot or an item strikes. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define G_RM_AA_ZB_XLU_SURF 0x004049D8
#define G_RM_AA_ZB_XLU_SURF2 0x001049D8

typedef struct Burst {
    OBJECT_HEAD(Burst); /* arg: which of the four bursts */
    Vec3i pos;
    s16 age;
    s32 up;      /* where it stands from the rider: up and forward */
    s32 forward;
    Mtx *mtx;
    s16 placed;  /* pos is given, no rider is asked */
    s16 turn;
    s16 rider;
} Burst;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Vtx hit_burst_square[];                /* the square it is drawn on */
extern s16 burst_images[];                /* the first image of each burst */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern u8 race_paused;                   /* the race is paused */
extern void *scene_draw_list_6;

void *MemoryAddress(s32 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
Mtx *MatrixMake(Xform *place);
s32 ViewDrawsPoint(Vec3i *pos);
void *ObjectMakeRawWithArg(void (*update)(), u16 pool, s32 priority, s32 arg);
void TurnY(Xform *place, s16 turn);
void TurnPoint(Xform *place, Vec3i *from, Vec3i *to);

/*
 * @routine 8004E02C HitBurstDraw
 * WHAT IT DOES: Draws a burst into the current view.
 * HOW: The matrix is made on the frame's first view and kept for the others.
 *   Two frames to an image, a 32 by 32 one.
 * Entry: the burst. Exit: nothing.
 */
void HitBurstDraw(Burst *o) {
    Xform place;
    void *image;
    void *palette;
    s32 unused;

    if (first_view_of_frame) {
        place = xform_identity;
        place.x = o->pos.x;
        place.y = o->pos.y;
        place.z = o->pos.z;
        o->mtx = MatrixMake(&place);
    }
    if (o->mtx != NULL) {
        if (ViewDrawsPoint(&o->pos)) {
            gSPTexture(gfx_next++, 0xFFFF, 0xFFFF, 0, G_TX_RENDERTILE, 1);
            gDPSetCombine(gfx_next++, 0x121824, 0xFF33FFFF);
            gDPSetRenderMode(gfx_next++, G_RM_AA_ZB_XLU_SURF, G_RM_AA_ZB_XLU_SURF2);
            SpriteFind(MemoryAddress(loaded_blocks[FILE_EFFECTS]), burst_images[o->arg] + (o->age >> 1), &image, &palette);
            gDPLoadTextureBlock_4b(gfx_next++, image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, hit_burst_square, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        }
    }
}

/*
 * @routine 8004E3BC HitBurstUpdate
 * WHAT IT DOES: Runs a burst for eight frames.
 * HOW: Age -1 becomes 0 even in a pause, so that the first image shows.
 * Entry: the burst. Exit: nothing.
 */
void HitBurstUpdate(Burst *o) {
    if (race_paused == 0) {
        o->age++;
        if (o->age == 8) {
            ObjectFree(o);
            return;
        }
    }
    if (o->age < 0) {
        o->age++;
    }
    DrawQueueAdd(&scene_draw_list_6, HitBurstDraw, o);
}

/*
 * @routine 8004E438 HitBurstInit
 * WHAT IT DOES: Starts a burst, at the given place or beside its rider.
 * HOW: Beside a rider, the offset up and forward is turned to the given
 *   direction and added to where the rider is.
 * Entry: the burst. Exit: nothing.
 */
void HitBurstInit(Burst *o) {
    s32 unused;
    Player *rider;
    s32 unused2[2];
    Xform turned;
    Vec3i offset;

    o->age = -1;
    if (o->placed == 0) {
        rider = &riders[o->rider];
        TurnY(&turned, o->turn);
        offset.x = 0;
        offset.y = o->up;
        offset.z = o->forward;
        TurnPoint(&turned, &offset, &o->pos);
        o->pos.x += rider->pos.x;
        o->pos.y += rider->pos.y;
        o->pos.z += rider->pos.z;
    }
    HitBurstUpdate(o);
    ObjectSetUpdate(o, HitBurstUpdate);
}

/*
 * @routine 8004E518 HitBurstMakeAtRider
 * WHAT IT DOES: Makes a burst beside a rider.
 * HOW: Leaves the place for its first frame to work out.
 * Entry: the rider's number, a direction, which burst, how far up and how far
 *   forward. Exit: nothing.
 */
void HitBurstMakeAtRider(s16 rider, s16 turn, s16 kind, s32 up, s32 forward) {
    Burst *o;

    o = ObjectMakeRawWithArg(HitBurstInit, 5, 0x32, kind);
    if (o != NULL) {
        o->placed = 0;
        o->turn = turn;
        o->rider = rider;
        o->up = up;
        o->forward = forward;
    }
}

/*
 * @routine 8004E594 HitBurstMakeAtPlace
 * WHAT IT DOES: Makes a burst at a place.
 * HOW: As HitBurstMakeAtRider, but runs later in the frame.
 * Entry: the place, which burst. Exit: nothing.
 */
void HitBurstMakeAtPlace(s32 x, s32 y, s32 z, s16 kind) {
    Burst *o;

    o = ObjectMakeRawWithArg(HitBurstInit, 5, 2, kind);
    if (o != NULL) {
        o->pos.x = x;
        o->pos.y = y;
        o->pos.z = z;
        o->placed = 1;
    }
}
