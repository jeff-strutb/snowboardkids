/* The gate of a course: a stand, an arm that swings up and a lamp. */
#include "sbk.h"

extern u8 gate_stand_dl[];
extern u8 gate_arm_dl[];
extern u8 gate_lamp_red_dl[];
extern u8 gate_lamp_green_dl[];

typedef struct Gate {
    OBJECT_HEAD(Gate);
    Xform stand;     /* 0x18 */
    Vec3i arm_at;    /* 0x38 */
    Vec3i lamp_at;   /* 0x44 */
    s16 angle;       /* 0x50: of the arm, 0 is shut, -0x400 upright */
    s16 unread; /* 0x52: set and never read */
    s16 wait;        /* 0x54 */
    s16 lit;         /* 0x56 */
    Mtx *stand_mtx;  /* 0x58 */
    Mtx *arm_mtx;    /* 0x5C */
    Mtx *lamp_mtx;   /* 0x60 */
} Gate;

typedef struct {
    Vec3i at;
    s16 turn;        /* 0xC */
} GatePlace; /* 0x10 */

extern s16 loaded_blocks[];     /* handles of the loaded files */
extern s16 course;       /* the course */
extern u8 race_paused;        /* the race is paused */
extern s32 scene_signal;       /* what the race waits for, one bit each */
extern Gfx *gfx_next;      /* where the display list goes on */
extern void *scene_draw_list_1;
extern u8 first_view_of_frame;        /* the first drawing of this frame */
extern GatePlace gate_places[];

void *MemoryAddress(s32 handle);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *at);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, Vec3i *at, s16 volume, s16 priority);
void TurnY(Xform *m, s16 turn);
void TurnZY(Xform *m, s16 turn, s16 roll);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);
void GateWait(Gate *o);

/*
 * @routine 8006C1B4 GateDraw
 * WHAT IT DOES: Draws the stand, the arm and the lamp, dark or lit.
 * HOW: Each has its own matrix, made by the first view that sees the gate in
 *   a frame. If there was no room for the stand's matrix, the arm and the
 *   lamp are drawn without the segments being set.
 * Entry: the object. Exit: nothing.
 */
void GateDraw(Object *arg) {
    Xform m;
    Gate *o = (Gate *)arg;
    s32 unused;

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
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[10]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[11]));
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
 * HOW: The arm comes down in 8 frames, then the lamp goes out.
 * Entry: the object. Exit: nothing.
 */
void GateShut(Gate *o) {
    if (race_paused == 0) {
        if (o->angle != 0) {
            o->angle += 0x80;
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
 * HOW: The arm goes up in 16 frames; when the 45 frames are over it is shut
 *   with sound 0x1C.
 * Entry: the object. Exit: nothing.
 */
void GateOpen(Gate *o) {
    if (race_paused == 0) {
        if (o->angle != -0x400) {
            o->angle -= 0x40;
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
            o->wait = 45;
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
    s32 unused;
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
