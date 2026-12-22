/* The three stars that go round a dazed rider's head. */
#include "sbk.h"

typedef struct Star {
    OBJECT_HEAD(Star);
    Vec3i pos;       /* 0x18 */
    Mtx *mtx;        /* 0x24 */
    s16 angle;       /* 0x28 */
    s16 pad2A;
    void *palette;   /* 0x2C */
    void *image;     /* 0x30 */
    u8 redo;         /* 0x34 */
    u8 rider;        /* 0x35 */
} Star;

#define EFFECT_IMAGES 28 /* in the list of loaded files */
#define STAR_IMAGE 53

extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern Mtx *billboard_mtx;                   /* turns a flat picture towards the eye */
extern Xform xform_identity;                  /* no turn, no place */
extern Gfx cutout_setup_dl[];                  /* render mode of a flat cut-out picture */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_7;                  /* draw list, see-through things */
extern Vtx dizzy_star_corners[4];                 /* a square, 6 units wide */
extern Vec3i dizzy_star_center;                  /* the middle of the head, seen from the body */

void *MemoryAddress(s16 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void *ObjectMakeRaw(void (*update)(), u16 pool, s32 priority);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnPoint(Xform *by, Vec3i *from, Vec3i *to);

/*
 * @routine 800625D8 DizzyStarDraw
 * WHAT IT DOES: Draws a star.
 * HOW: A 16 by 16 picture of 16 colours on a square that is turned to the eye.
 * Entry: the star. Exit: nothing.
 */
void DizzyStarDraw(Star *o) {
    s32 unused;
    Xform turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        turn = xform_identity;
        turn.x = o->pos.x;
        turn.y = o->pos.y;
        turn.z = o->pos.z;
        o->mtx = MatrixMake(&turn);
    }
    if (o->mtx != NULL) {
        gSPDisplayList(gfx_next++, cutout_setup_dl);
        gDPLoadTextureBlock_4b(gfx_next++, o->image, G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(gfx_next++, dizzy_star_corners, 4, 0);
        gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
    }
}

/*
 * @routine 800628DC DizzyStarUpdate
 * WHAT IT DOES: Takes a star round the head of its rider while he is dazed.
 * HOW: Bit 0x10000 of flags says he is. The head goes by the eighth part of his
 *   model; the star is 8 units above it and 8 from its middle.
 * Entry: the star. Exit: nothing.
 */
void DizzyStarUpdate(Star *o) {
    if (!(riders[o->rider].flags & 0x10000)) {
        ObjectFree(o);
        return;
    }
    TurnPoint(&riders[o->rider].part_places[7], &dizzy_star_center, &o->pos);
    o->pos.x += riders[o->rider].part_places[7].x;
    o->pos.y += riders[o->rider].part_places[7].y + 0x80000;
    o->pos.z += riders[o->rider].part_places[7].z;
    o->angle += 0xC0;
    o->pos.x -= Sine(o->angle) << 7;
    o->pos.z += Cosine(o->angle) << 7;
    DrawQueueAdd(&scene_draw_list_7, DizzyStarDraw, o);
}

/*
 * @routine 80062A10 DizzyStarInit
 * WHAT IT DOES: Gets a star its picture.
 * HOW: From the effects' file.
 * Entry: the star. Exit: nothing.
 */
void DizzyStarInit(Star *o) {
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), STAR_IMAGE, &o->image, &o->palette);
    ObjectSetUpdate(o, DizzyStarUpdate);
}

/*
 * @routine 80062A64 DizzyStarsMake
 * WHAT IT DOES: Puts three stars round a rider's head.
 * HOW: A third of a turn apart.
 * Entry: the rider's number. Exit: nothing.
 */
void DizzyStarsMake(s16 rider) {
    Star *o;

    o = ObjectMakeRaw(DizzyStarInit, 0, 4);
    if (o != NULL) {
        o->rider = rider;
        o->angle = 0;
    }
    o = ObjectMakeRaw(DizzyStarInit, 0, 4);
    if (o != NULL) {
        o->rider = rider;
        o->angle = 0x555;
    }
    o = ObjectMakeRaw(DizzyStarInit, 0, 4);
    if (o != NULL) {
        o->rider = rider;
        o->angle = 0xAAA;
    }
}
