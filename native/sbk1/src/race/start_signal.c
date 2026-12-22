/* The start signal: it comes down in front of the riders, counts them off, and
 * goes up again. */
#include "sbk.h"

typedef struct StartSignal {
    OBJECT_HEAD(StartSignal);
    Vec3i pos;
    s32 speed;       /* a console's frame */
    s16 wait;        /* ticks left of what it is doing */
    s16 step;        /* of its lower picture, in ticks */
    Mtx *mtx;
    const SbkPalette *top_palette;
    const SbkImage *top_image;
    const SbkPalette *palette;
    const SbkImage *image;
    u8 redo;
} StartSignal;
OBJECT_FITS(StartSignal);

#define DISPLAY_IMAGES 31 /* in the list of loaded files */
#define TOP_IMAGE 58
#define SIGNAL_IMAGE 59
#define WIDTH 48
#define HEIGHT 40
#define WAY_DOWN 64    /* the console's frames */

extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Xform xform_identity;                  /* no turn, no place */
extern Gfx cutout_setup_dl[];                  /* render mode of a flat cut-out picture */
extern Vtx start_signal_corners[8];                 /* two squares, one over the other */

/*
 * @routine 80065808 StartSignalDraw
 * WHAT IT DOES: Draws the start signal.
 * HOW: Turned to the eye; two pictures of 48 by 40, the fixed one and the one
 *   that changes.
 * Entry: the signal. Exit: nothing.
 */
void StartSignalDraw(StartSignal *o) {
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
        o->pos.y += TickStep(o->speed) - TickRest(0x2000);
        o->speed += TickStep(0x2000);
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
 * HOW: 20 of the console's frames, the sound with the first picture, a new one
 *   every other frame. After the eleventh it leaves over two seconds. It is
 *   already rising a little all the time.
 * Entry: the signal. Exit: nothing.
 */
void StartSignalCount(StartSignal *o) {
    if (o->wait == 0) {
        if (o->step == 0) {
            SoundRequestOnce(9, &o->pos, 127, 50);
        }
        SpriteFind(MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), (FRAMES(o->step) >> 1) + SIGNAL_IMAGE, &o->image, &o->palette);
        o->step++;
        if (o->step >= TICKS(11)) {
            o->wait = TICKS(60);
            ObjectSetUpdate(o, StartSignalLeave);
        }
    } else {
        o->wait--;
    }
    o->pos.y += TickStep(o->speed) - TickRest(0xC00);
    o->speed += TickStep(0xC00);
    DrawQueueAdd(&scene_draw_list_3, StartSignalDraw, o);
}

/*
 * @routine 80065E0C StartSignalDescend
 * WHAT IT DOES: Brings the signal down.
 * HOW: Slower and slower; at rest it waits two thirds of a second.
 * Entry: the signal. Exit: nothing.
 */
void StartSignalDescend(StartSignal *o) {
    if (o->wait != 0) {
        o->pos.y -= TickStep(o->speed) - TickRest(-0x2000);
        o->speed -= TickStep(0x2000);
        o->wait--;
    } else {
        o->wait = TICKS(20);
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
 *   after 64 of the console's frames.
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
    }
    o->wait = TICKS(WAY_DOWN);
    SpriteFind(MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), TOP_IMAGE, &o->top_image, &o->top_palette);
    SpriteFind(MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), SIGNAL_IMAGE, &o->image, &o->palette);
    ObjectSetUpdate(o, StartSignalDescend);
}
