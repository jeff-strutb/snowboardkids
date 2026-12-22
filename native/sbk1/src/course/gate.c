/* The gate of a course: a stand, an arm that swings up and a lamp. */
#include "sbk.h"

typedef struct Gate {
    OBJECT_HEAD(Gate);
    Xform stand;
    Vec3i arm_at;
    Vec3i lamp_at;
    s16 angle;       /* of the arm, 0 is shut, -0x400 upright */
    s16 unread; /* set and never read */
    s16 wait;        /* ticks */
    s16 lit;
    Mtx *stand_mtx;
    Mtx *arm_mtx;
    Mtx *lamp_mtx;
} Gate;
OBJECT_FITS(Gate);

typedef struct {
    Vec3i at;
    s16 turn;        /* 0xC */
} GatePlace; /* 0x10 */

extern s16 course;       /* the course */
extern u8 race_paused;        /* the race is paused */
extern s32 scene_signal;       /* what the race waits for, one bit each */
extern u8 first_view_of_frame;        /* the first drawing of this frame */
extern GatePlace gate_places[];

/*
 * @routine 8006C1B4 GateDraw
 * WHAT IT DOES: Draws the stand, the arm and the lamp, dark or lit.
 * HOW: Each has its own matrix, made by the first view that sees the gate in
 *   a frame. What there is no room for a matrix for is not drawn.
 * Entry: the object. Exit: nothing.
 */
void GateDraw(Gate *o) {
    Xform m;

    if (first_view_of_frame != 0) {
        o->stand_mtx = NULL;
        o->arm_mtx = NULL;
        o->lamp_mtx = NULL;
    }
    if (ViewDrawsPoint(&gate_places[course].at)) {
        if (o->stand_mtx == NULL) {
            o->stand_mtx = MatrixMake(&o->stand);
        }
        if (o->stand_mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->stand_mtx, G_MTX_LOAD);
            gSPDisplayList(gfx_next++, gate_stand_dl);
        }
        if (o->arm_mtx == NULL) {
            TurnZY(&m, gate_places[course].turn, o->angle);
            m.x = o->arm_at.x;
            m.y = o->arm_at.y;
            m.z = o->arm_at.z;
            o->arm_mtx = MatrixMake(&m);
        }
        if (o->arm_mtx != NULL) {
            gSPMatrix(gfx_next++, o->arm_mtx, G_MTX_LOAD);
            gSPDisplayList(gfx_next++, gate_arm_dl);
        }
        if (o->lamp_mtx == NULL) {
            m = o->stand;
            m.x = o->lamp_at.x;
            m.y = o->lamp_at.y;
            m.z = o->lamp_at.z;
            o->lamp_mtx = MatrixMake(&m);
        }
        if (o->lamp_mtx != NULL) {
            gSPMatrix(gfx_next++, o->lamp_mtx, G_MTX_LOAD);
            if (o->lit == 0) {
                gSPDisplayList(gfx_next++, gate_lamp_red_dl);
            } else {
                gSPDisplayList(gfx_next++, gate_lamp_green_dl);
            }
        }
    }
}

/*
 * @routine 8006C4AC GateShut
 * WHAT IT DOES: Shuts the gate.
 * HOW: The arm comes down in a quarter of a second, then the lamp goes out.
 * Entry: the object. Exit: nothing.
 */
void GateShut(Gate *o) {
    if (race_paused == 0) {
        if (o->angle != 0) {
            o->angle += TickStep(0x80);
        } else {
            o->lit = 0;
            ObjectSetUpdate(o, GateWait);
        }
    }
    DrawQueueAdd(&scene_draw_list_1, GateDraw, o);
}

/*
 * @routine 8006C51C GateOpen
 * WHAT IT DOES: Opens the gate and holds it open.
 * HOW: The arm goes up in half a second; when a second and a half are over it
 *   is shut with sound 0x1C.
 * Entry: the object. Exit: nothing.
 */
void GateOpen(Gate *o) {
    if (race_paused == 0) {
        if (o->angle != -0x400) {
            o->angle -= TickStep(0x40);
        }
        o->wait--;
        if (o->wait == 0) {
            SoundRequestOnce(0x1C, &gate_places[course].at, 0x7F, 0x32);
            ObjectSetUpdate(o, GateShut);
        }
    }
    DrawQueueAdd(&scene_draw_list_1, GateDraw, o);
}

/*
 * @routine 8006C5C0 GateWait
 * WHAT IT DOES: Keeps the gate shut until it is called for.
 * HOW: Bit 2 of the race's flags opens it, with the lamp and two sounds.
 * Entry: the object. Exit: nothing.
 */
void GateWait(Gate *o) {
    if (race_paused == 0) {
        if ((scene_signal & 4) != 0) {
            o->wait = TICKS(45);
            scene_signal &= ~4;
            ObjectSetUpdate(o, GateOpen);
            o->lit = 1;
            SoundRequestOnce(0x16, &gate_places[course].at, 0x7F, 0x32);
            SoundRequestOnce(0x1B, &gate_places[course].at, 0x7F, 0x32);
        }
    }
    DrawQueueAdd(&scene_draw_list_1, GateDraw, o);
}

/*
 * @routine 8006C698 GateInit
 * WHAT IT DOES: Sets up the gate of the course.
 * HOW: Puts the stand in its place and turns the arm's and the lamp's
 *   offsets with it.
 * Entry: the object. Exit: nothing.
 */
void GateInit(Gate *o) {
    Vec3i offset;

    TurnY(&o->stand, gate_places[course].turn);
    o->stand.x = gate_places[course].at.x;
    o->stand.y = gate_places[course].at.y;
    o->stand.z = gate_places[course].at.z;
    offset.x = 0x18000;
    offset.y = 0x120000;
    offset.z = -0x80000;
    TurnPoint(&o->stand, &offset, &o->arm_at);
    o->arm_at.x += o->stand.x;
    o->arm_at.y += o->stand.y;
    o->arm_at.z += o->stand.z;
    offset.x = 0;
    offset.y = 0x120000;
    offset.z = 0x50000;
    TurnPoint(&o->stand, &offset, &o->lamp_at);
    o->lamp_at.x += o->stand.x;
    o->lamp_at.y += o->stand.y;
    o->lamp_at.z += o->stand.z;
    o->unread = 0;
    ObjectSetUpdate(o, GateWait);
}
