/* The running sign on a gate over the course: one picture while there are laps
 * to go, another on the last lap. */
#include "sbk.h"

typedef struct GateSign {
    OBJECT_HEAD(GateSign); /* arg is 0 the first gate, 1 the second */
    Vec3i pos;
    Vtx *corners;
    s16 scroll;      /* how far the picture has run, in dots */
    const SbkImage *image[2];  /* before and on the last lap */
    const SbkPalette *palette[2];
    u8 redo;
} GateSign;
OBJECT_FITS(GateSign);

#define SIGN_IMAGES 29 /* in the list of loaded files */

extern s16 frame_counter;                    /* counts ticks */
extern s16 course;                    /* the course being raced */
extern s16 lap_count;                    /* laps in the race */
extern u8 view_number;                     /* the view being drawn */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx cutout_setup_dl[];                  /* render mode of a flat cut-out picture */
extern Vtx gate_sign_corners[];                  /* the sign's corners, four for each gate */

/*
 * @routine 800634C8 GateSignDraw
 * WHAT IT DOES: Draws the sign, when near the view.
 * HOW: Copies the corners into the frame's memory and moves their texture along
 *   by scroll. Picks the picture by whether the view's rider is on his last lap.
 *   Its triangles face both ways.
 * Entry: the sign. Exit: nothing.
 */
void GateSignDraw(GateSign *o) {
    s32 last;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->redo != 0) {
            o->redo = 0;
            o->corners = MatrixHeapAlloc(4 * sizeof(Vtx));
            if (o->corners != NULL) {
                o->corners[0] = gate_sign_corners[o->arg * 4 + 0];
                o->corners[0].v.tc[0] += o->scroll << 5;
                o->corners[1] = gate_sign_corners[o->arg * 4 + 1];
                o->corners[1].v.tc[0] += o->scroll << 5;
                o->corners[2] = gate_sign_corners[o->arg * 4 + 2];
                o->corners[2].v.tc[0] += o->scroll << 5;
                o->corners[3] = gate_sign_corners[o->arg * 4 + 3];
                o->corners[3].v.tc[0] += o->scroll << 5;
            }
        }
        if (o->corners != NULL) {
            last = 0;
            if (riders[view_number].lap + 1 >= lap_count) {
                last = 1;
            }
            gSPDisplayList(gfx_next++, cutout_setup_dl);
            gSPMatrix(gfx_next++, &mtx_identity, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->palette[last]);
            gDPLoadTextureBlock_4b(gfx_next++, o->image[last], G_IM_FMT_CI, 64, 16, 0, G_TX_WRAP, G_TX_CLAMP, 6, 0, 0, 0);
            gSPVertex(gfx_next++, o->corners, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
            gSP2Triangles(gfx_next++, 1, 2, 3, 1, 3, 0);
        }
    }
}

/*
 * @routine 8006392C GateSignUpdate
 * WHAT IT DOES: Runs the sign's picture along, in a pause too.
 * HOW: Four dots every eighth of the console's frames, round 64.
 * Entry: the sign. Exit: nothing.
 */
void GateSignUpdate(GateSign *o) {
    if (TICK_WHOLE && (FRAMES(frame_counter) & 7) == 0) {
        o->scroll = (o->scroll + 4) & 0x3F;
    }
    DrawQueueAdd(&scene_draw_list_4, GateSignDraw, o);
}

/*
 * @routine 80063980 GateSignInit
 * WHAT IT DOES: Sets a gate's sign up.
 * HOW: Asks the ground for the gate's place. The first gate shows the same
 *   picture always, the second another one on the last lap.
 * Entry: the sign. Exit: nothing.
 */
void GateSignInit(GateSign *o) {
    s16 facing;

    switch (o->arg) {
    case 0:
        SegmentCornerGet(0, &o->pos.x, &o->pos.y, &o->pos.z, &facing);
        SpriteFind(MemoryAddress(loaded_blocks[SIGN_IMAGES]), 0, &o->image[0], &o->palette[0]);
        o->image[1] = o->image[0];
        o->palette[1] = o->palette[0];
        break;
    case 1:
        SegmentCornerGet(course_info[course].end_segment, &o->pos.x, &o->pos.y, &o->pos.z, &facing);
        SpriteFind(MemoryAddress(loaded_blocks[SIGN_IMAGES]), 1, &o->image[0], &o->palette[0]);
        SpriteFind(MemoryAddress(loaded_blocks[SIGN_IMAGES]), 2, &o->image[1], &o->palette[1]);
        break;
    }
    ObjectSetUpdate(o, GateSignUpdate);
}
