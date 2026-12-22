/* The seat of the lift, which hangs in the air at two places of a course: it
 * comes to the lower one for a rider and takes him up, and from the upper one,
 * where he is set down, it leaves in a curve. On course 8 it is a basket on a
 * rope. */
#include "sbk.h"

extern u8 lift_seat_dl[];
extern u8 lift_basket_dl[];

typedef struct LiftSeat {
    OBJECT_HEAD(LiftSeat);
    Vec3i speed;     /* 0x18: before the turn */
    Vec3i at;        /* 0x24 */
    Xform way;       /* 0x30: which way it flies */
    s16 wait;        /* 0x50 */
    s16 turn;        /* 0x52 */
    Mtx *mtx;        /* 0x54 */
} LiftSeat;

typedef struct {
    u8 pad00[8];
    Vec3i leave_at;  /* 0x08 */
    s16 leave_turn;  /* 0x14 */
    s16 come_turn;   /* 0x16 */
    u8 pad18[8];
    Vec3i come_at;   /* 0x20 */
    Vec3i eye;       /* 0x2C */
    u8 pad38[0x10];
} CoursePlaces; /* 0x48 */

extern CoursePlaces course_info[];
extern s16 loaded_blocks[];     /* handles of the loaded files */
extern s16 course;       /* the course */
extern u8 race_paused;        /* the race is paused */
extern Gfx *gfx_next;      /* where the display list goes on */
extern void *scene_draw_list_1;
extern u8 first_view_of_frame;        /* the first drawing of this frame */

void *MemoryAddress(s32 handle);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *at);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void TurnY(Xform *m, s16 turn);
void TurnXY(Xform *m, s16 pitch, s16 turn);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);

/*
 * @routine 8006B7E0 LiftSeatDrawComing
 * WHAT IT DOES: Draws the seat that comes for a rider.
 * HOW: Its matrix is made once a frame, seen or not, with the turn of the
 *   place and a quarter turn more; it does not follow the way it flies.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatDrawComing(LiftSeat *o) {
    s32 unused;
    Xform m;
    s32 unused2[2];

    if (first_view_of_frame != 0) {
        TurnY(&m, course_info[course].come_turn + 0x400);
        m.x = o->at.x;
        m.y = o->at.y;
        m.z = o->at.z;
        o->mtx = MatrixMake(&m);
    }
    if (o->mtx != NULL) {
        if (ViewDrawsPoint(&o->at)) {
            gDPPipeSync(gfx_next++);
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[10]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[11]));
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            if (course != 8) {
                gSPDisplayList(gfx_next++, lift_seat_dl);
            } else {
                gSPDisplayList(gfx_next++, lift_basket_dl);
            }
        }
    }
}

/*
 * @routine 8006B988 LiftSeatComingDepart
 * WHAT IT DOES: Flies the seat away again, faster and faster.
 * HOW: 100 frames, up to a speed of 10 units a frame, then it is removed.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatComingDepart(LiftSeat *o) {
    Vec3i step;

    if (o->wait != 0) {
        if (race_paused == 0) {
            o->wait--;
            if (o->speed.z > -0xA0000) {
                o->speed.z -= 0x2000;
            }
            TurnPoint(&o->way, &o->speed, &step);
            o->at.x += step.x;
            o->at.y += step.y;
            o->at.z += step.z;
        }
        DrawQueueAdd(&scene_draw_list_1, LiftSeatDrawComing, o);
    } else {
        ObjectFree(o);
    }
}

/*
 * @routine 8006BA50 LiftSeatComingApproach
 * WHAT IT DOES: Brings the seat in to its place.
 * HOW: Slow at first, twice as fast in the last 18 frames; then its way is
 *   tilted up and it flies off.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatComingApproach(LiftSeat *o) {
    Vec3i step;
    s32 unused;

    if (race_paused == 0) {
        o->wait--;
        if (o->wait < 19) {
            o->speed.z = -0x40000;
        }
        TurnPoint(&o->way, &o->speed, &step);
        o->at.x += step.x;
        o->at.y += step.y;
        o->at.z += step.z;
        if (o->wait == 0) {
            ObjectSetUpdate(o, LiftSeatComingDepart);
            TurnXY(&o->way, 0x100, course_info[course].come_turn + 0x400);
            o->wait = 100;
        }
    }
    DrawQueueAdd(&scene_draw_list_1, LiftSeatDrawComing, o);
}

/*
 * @routine 8006BB50 LiftSeatComingInit
 * WHAT IT DOES: Sets up the seat that comes for a rider.
 * HOW: It starts 0x680000 before the place, on the line it will fly.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatComingInit(LiftSeat *o) {
    s32 unused;
    o->wait = 70;
    o->speed.z = 0x680000;
    TurnY(&o->way, course_info[course].come_turn + 0x400);
    TurnPoint(&o->way, &o->speed, &o->at);
    o->speed.z = -0x20000;
    o->at.x += course_info[course].come_at.x;
    o->at.y += course_info[course].come_at.y;
    o->at.z += course_info[course].come_at.z;
    ObjectSetUpdate(o, LiftSeatComingApproach);
}

/*
 * @routine 8006BC68 LiftSeatDrawLeaving
 * WHAT IT DOES: Draws the seat that leaves.
 * HOW: Its matrix is made once a frame, seen or not, with its own turn.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatDrawLeaving(LiftSeat *o) {
    s32 unused;
    Xform m;
    s32 unused2[2];

    if (first_view_of_frame != 0) {
        TurnY(&m, o->turn);
        m.x = o->at.x;
        m.y = o->at.y;
        m.z = o->at.z;
        o->mtx = MatrixMake(&m);
    }
    if (ViewDrawsPoint(&o->at)) {
        if (o->mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[10]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[11]));
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            if (course != 8) {
                gSPDisplayList(gfx_next++, lift_seat_dl);
            } else {
                gSPDisplayList(gfx_next++, lift_basket_dl);
            }
        }
    }
}

/*
 * @routine 8006BDE4 LiftSeatLeavingDepart
 * WHAT IT DOES: Flies the leaving seat straight on until its time is up.
 * HOW: One step a frame; then it is removed.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatLeavingDepart(LiftSeat *o) {
    Vec3i step;
    s32 unused;

    if (o->wait != 0) {
        if (race_paused == 0) {
            o->wait--;
            TurnPoint(&o->way, &o->speed, &step);
            o->at.x += step.x;
            o->at.y += step.y;
            o->at.z += step.z;
        }
        DrawQueueAdd(&scene_draw_list_1, LiftSeatDrawLeaving, o);
    } else {
        ObjectFree(o);
    }
}

/*
 * @routine 8006BE90 LiftSeatLeavingCurve
 * WHAT IT DOES: Flies the leaving seat through its curve.
 * HOW: Two steps a frame, each turning it by 0x2A, for 24 frames.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatLeavingCurve(LiftSeat *o) {
    Vec3i step;
    s32 unused;

    if (race_paused == 0) {
        o->wait--;
        o->turn -= 0x2A;
        TurnY(&o->way, o->turn);
        TurnPoint(&o->way, &o->speed, &step);
        o->at.x += step.x;
        o->at.y += step.y;
        o->at.z += step.z;
        o->turn -= 0x2A;
        TurnY(&o->way, o->turn);
        TurnPoint(&o->way, &o->speed, &step);
        o->at.x += step.x;
        o->at.y += step.y;
        o->at.z += step.z;
        if (o->wait == 0) {
            ObjectSetUpdate(o, LiftSeatLeavingDepart);
            o->wait = 56;
        }
    }
    DrawQueueAdd(&scene_draw_list_1, LiftSeatDrawLeaving, o);
}

/*
 * @routine 8006BFC0 LiftSeatLeavingPass
 * WHAT IT DOES: Flies the leaving seat straight past its place.
 * HOW: Double steps for 40 frames, then the curve.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatLeavingPass(LiftSeat *o) {
    Vec3i step;

    if (race_paused == 0) {
        o->wait--;
        TurnPoint(&o->way, &o->speed, &step);
        o->at.x += step.x * 2;
        o->at.y += step.y * 2;
        o->at.z += step.z * 2;
        if (o->wait == 0) {
            ObjectSetUpdate(o, LiftSeatLeavingCurve);
            o->wait = 24;
        }
    }
    DrawQueueAdd(&scene_draw_list_1, LiftSeatDrawLeaving, o);
}

/*
 * @routine 8006C088 LiftSeatLeavingInit
 * WHAT IT DOES: Sets up the seat that leaves.
 * HOW: It starts beside and behind the place, 0x40000 over it, and makes its
 *   first step at once.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatLeavingInit(LiftSeat *o) {
    s32 unused;
    o->wait = 40;
    o->turn = course_info[course].leave_turn;
    o->speed.x = -0x200000;
    o->speed.z = 0x400000;
    TurnY(&o->way, o->turn);
    TurnPoint(&o->way, &o->speed, &o->at);
    o->speed.x = 0;
    o->speed.z = -0x20000;
    o->at.x += course_info[course].leave_at.x;
    o->at.y += course_info[course].leave_at.y + 0x40000;
    o->at.z += course_info[course].leave_at.z;
    ObjectSetUpdate(o, LiftSeatLeavingPass);
    LiftSeatLeavingPass(o);
}
