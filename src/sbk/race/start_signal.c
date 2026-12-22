/* The start signal: it comes down in front of the riders, counts them off, and
 * goes up again. */
#include "sbk.h"

typedef struct StartSignal {
    OBJECT_HEAD(StartSignal);
    Vec3i pos;       /* 0x18 */
    s32 pad24;
    s32 speed;       /* 0x28 */
    s32 pad2C;
    s16 wait;        /* 0x30: frames left of what it is doing */
    s16 step;        /* 0x32: of its lower picture */
    Mtx *mtx;        /* 0x34 */
    void *top_palette; /* 0x38 */
    void *top_image; /* 0x3C */
    void *palette;   /* 0x40 */
    void *image;     /* 0x44 */
    u8 redo;         /* 0x48 */
} StartSignal;

#define DISPLAY_IMAGES 31 /* in the list of loaded files */
#define TOP_IMAGE 58
#define SIGNAL_IMAGE 59
#define WIDTH 48
#define HEIGHT 40
#define WAY_DOWN 64    /* frames */

extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern Mtx *billboard_mtx;                   /* turns a flat picture towards the eye */
extern Xform xform_identity;                  /* no turn, no place */
extern Gfx cutout_setup_dl[];                  /* render mode of a flat cut-out picture */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_3;                  /* draw list */
extern Vtx start_signal_corners[8];                 /* two squares, one over the other */

void *MemoryAddress(s16 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);
s32 GroundCellFind(s32 node, s32 x, s32 z);
s32 GroundHeight(s32 node, s32 x, s32 z);

/*
 * @routine 80065808 StartSignalDraw
 * WHAT IT DOES: Draws the start signal.
 * HOW: Turned to the eye; two pictures of 48 by 40, the fixed one and the one
 *   that changes.
 * Entry: the signal. Exit: nothing.
 */
void StartSignalDraw(StartSignal *o) {
    s32 unused[3];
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
        gDPLoadTextureTile_4b(gfx_next++, o->top_image, G_IM_FMT_CI, WIDTH, HEIGHT, 0, 0, WIDTH, HEIGHT, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->top_palette);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(gfx_next++, start_signal_corners, 8, 0);
        gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        gDPLoadTextureTile_4b(gfx_next++, o->image, G_IM_FMT_CI, WIDTH, HEIGHT, 0, 0, WIDTH, HEIGHT, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
        gSP2Triangles(gfx_next++, 7, 6, 5, 7, 5, 4);
    }
}

/*
 * @routine 80065CB8 StartSignalLeave
 * WHAT IT DOES: Takes the signal up and away, then is done.
 * HOW: Faster and faster, until wait is over.
 * Entry: the signal. Exit: nothing.
 */
void StartSignalLeave(StartSignal *o) {
    if (o->wait != 0) {
        o->pos.y += o->speed;
        o->speed += 0x2000;
        o->wait--;
    } else {
        ObjectFree(o);
        return;
    }
    DrawQueueAdd(&scene_draw_list_3, StartSignalDraw, o);
}

/*
 * @routine 80065D24 StartSignalCount
 * WHAT IT DOES: Waits, then runs through the pictures of the signal.
 * HOW: 20 frames, the sound with the first picture, a new one every other frame.
 *   After the eleventh step it leaves over 60 frames. It is already rising a
 *   little all the time.
 * Entry: the signal. Exit: nothing.
 */
void StartSignalCount(StartSignal *o) {
    if (o->wait == 0) {
        if (o->step == 0) {
            SoundRequestOnce(9, &o->pos, 127, 50);
        }
        SpriteFind(MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), (o->step >> 1) + SIGNAL_IMAGE, &o->image, &o->palette);
        o->step++;
        if (o->step >= 11) {
            o->wait = 60;
            ObjectSetUpdate(o, StartSignalLeave);
        }
    } else {
        o->wait--;
    }
    o->pos.y += o->speed;
    o->speed += 0xC00;
    DrawQueueAdd(&scene_draw_list_3, StartSignalDraw, o);
}

/*
 * @routine 80065E0C StartSignalDescend
 * WHAT IT DOES: Brings the signal down.
 * HOW: Slower and slower; at rest it waits 20 frames.
 * Entry: the signal. Exit: nothing.
 */
void StartSignalDescend(StartSignal *o) {
    if (o->wait != 0) {
        o->pos.y -= o->speed;
        o->speed -= 0x2000;
        o->wait--;
    } else {
        o->wait = 20;
        o->step = 0;
        ObjectSetUpdate(o, StartSignalCount);
    }
    DrawQueueAdd(&scene_draw_list_3, StartSignalDraw, o);
}

/*
 * @routine 80065E90 StartSignalInit
 * WHAT IT DOES: Sets the start signal up over the course.
 * HOW: 112 units before the first rider, 32 above the ground; from there it
 *   works out backwards where and how fast it has to begin to come to rest there
 *   after 64 frames.
 * Entry: the signal. Exit: nothing.
 */
void StartSignalInit(StartSignal *o) {
    s32 i;

    o->pos.x = 0;
    o->pos.z = riders[0].pos.z - 0x700000;
    o->speed = 0;
    o->pos.y = GroundHeight(GroundCellFind(0, 0, o->pos.z), o->pos.x, o->pos.z) + 0x200000;
    for (i = 0; i < WAY_DOWN; i++) {
        o->speed += 0x2000;
        o->pos.y += o->speed;
        o->wait++;
    }
    SpriteFind(MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), TOP_IMAGE, &o->top_image, &o->top_palette);
    SpriteFind(MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), SIGNAL_IMAGE, &o->image, &o->palette);
    ObjectSetUpdate(o, StartSignalDescend);
}
