/* The seat of the lift, which hangs in the air at two places of a course: it
 * comes to the lower one for a rider and takes him up, and from the upper one,
 * where he is set down, it leaves in a curve. On course 8 it is a basket on a
 * rope. */
#include "sbk.h"

typedef struct LiftSeat {
    OBJECT_HEAD(LiftSeat);
    Vec3i speed;     /* before the turn, a console's frame */
    Vec3i at;
    Xform way;       /* which way it flies */
    s16 wait;        /* ticks */
    s16 turn;
    Mtx *mtx;
} LiftSeat;
OBJECT_FITS(LiftSeat);

extern s16 course;       /* the course */
extern u8 race_paused;        /* the race is paused */
extern u8 first_view_of_frame;        /* the first drawing of this frame */

/*
 * @routine 8006B7E0 LiftSeatDrawComing
 * WHAT IT DOES: Draws the seat that comes for a rider.
 * HOW: Its matrix is made once a frame, seen or not, with the turn of the
 *   place and a quarter turn more; it does not follow the way it flies.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatDrawComing(LiftSeat *o) {
    Xform m;

    if (first_view_of_frame != 0) {
        TurnY(&m, course_info[course].lift_heading + 0x400);
        m.x = o->at.x;
        m.y = o->at.y;
        m.z = o->at.z;
        o->mtx = MatrixMake(&m);
    }
    if (o->mtx != NULL) {
        if (ViewDrawsPoint(&o->at)) {
            gDPPipeSync(gfx_next++);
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
 * HOW: A little over three seconds, up to a speed of 10 units in one of the
 *   console's frames, then it is removed. LiftCarryUp moves the rider in it the
 *   same way.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatComingDepart(LiftSeat *o) {
    Vec3i ahead;
    Vec3i step;

    if (o->wait != 0) {
        if (race_paused == 0) {
            o->wait--;
            ahead.x = TickStep(o->speed.x);
            ahead.y = TickStep(o->speed.y);
            ahead.z = 0;
            if (o->speed.z > -0xA0000) {
                o->speed.z -= TickStep(0x2000);
                ahead.z = -TickRest(0x2000);
            }
            ahead.z += TickStep(o->speed.z);
            TurnPoint(&o->way, &ahead, &step);
            o->at.x += step.x;
            o->at.y += step.y;
            o->at.z += step.z;
        }
        DrawQueueAdd(&scene_draw_list_1, LiftSeatDrawComing, o);
    } else {
        ObjectFree((Object *)o);
    }
}

/*
 * @routine 8006BA50 LiftSeatComingApproach
 * WHAT IT DOES: Brings the seat in to its place.
 * HOW: Slow at first, twice as fast in the last 18 of the console's frames;
 *   then its way is tilted up and it flies off.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatComingApproach(LiftSeat *o) {
    Vec3i step;

    if (race_paused == 0) {
        o->wait--;
        if (o->wait < TICKS(19)) {
            o->speed.z = -0x40000;
        }
        TurnPoint(&o->way, &o->speed, &step);
        o->at.x += TickStep(step.x);
        o->at.y += TickStep(step.y);
        o->at.z += TickStep(step.z);
        if (o->wait == 0) {
            ObjectSetUpdate(o, LiftSeatComingDepart);
            TurnXY(&o->way, 0x100, course_info[course].lift_heading + 0x400);
            o->wait = TICKS(100);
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
    o->wait = TICKS(70);
    o->speed.z = 0x680000;
    TurnY(&o->way, course_info[course].lift_heading + 0x400);
    TurnPoint(&o->way, &o->speed, &o->at);
    o->speed.z = -0x20000;
    o->at.x += course_info[course].seat.x;
    o->at.y += course_info[course].seat.y;
    o->at.z += course_info[course].seat.z;
    ObjectSetUpdate(o, LiftSeatComingApproach);
}

/*
 * @routine 8006BC68 LiftSeatDrawLeaving
 * WHAT IT DOES: Draws the seat that leaves.
 * HOW: Its matrix is made once a frame, seen or not, with its own turn.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatDrawLeaving(LiftSeat *o) {
    Xform m;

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
 * HOW: One step in each of the console's frames; then it is removed.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatLeavingDepart(LiftSeat *o) {
    Vec3i step;

    if (o->wait != 0) {
        if (race_paused == 0) {
            o->wait--;
            TurnPoint(&o->way, &o->speed, &step);
            o->at.x += TickStep(step.x);
            o->at.y += TickStep(step.y);
            o->at.z += TickStep(step.z);
        }
        DrawQueueAdd(&scene_draw_list_1, LiftSeatDrawLeaving, o);
    } else {
        ObjectFree((Object *)o);
    }
}

/*
 * @routine 8006BE90 LiftSeatLeavingCurve
 * WHAT IT DOES: Flies the leaving seat through its curve.
 * HOW: Two steps in each of the console's frames, one a tick at 60, each turning
 *   it by 0x2A, for 24 of those frames.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatLeavingCurve(LiftSeat *o) {
    Vec3i step;
    s32 i;

    if (race_paused == 0) {
        o->wait--;
        for (i = 0; i < 60 / tick_hz; i++) {
            o->turn -= 0x2A;
            TurnY(&o->way, o->turn);
            TurnPoint(&o->way, &o->speed, &step);
            o->at.x += step.x;
            o->at.y += step.y;
            o->at.z += step.z;
        }
        if (o->wait == 0) {
            ObjectSetUpdate(o, LiftSeatLeavingDepart);
            o->wait = TICKS(56);
        }
    }
    DrawQueueAdd(&scene_draw_list_1, LiftSeatDrawLeaving, o);
}

/*
 * @routine 8006BFC0 LiftSeatLeavingPass
 * WHAT IT DOES: Flies the leaving seat straight past its place.
 * HOW: Double steps for 40 of the console's frames, then the curve.
 * Entry: the object. Exit: nothing.
 */
void LiftSeatLeavingPass(LiftSeat *o) {
    Vec3i step;

    if (race_paused == 0) {
        o->wait--;
        TurnPoint(&o->way, &o->speed, &step);
        o->at.x += TickStep(step.x * 2);
        o->at.y += TickStep(step.y * 2);
        o->at.z += TickStep(step.z * 2);
        if (o->wait == 0) {
            ObjectSetUpdate(o, LiftSeatLeavingCurve);
            o->wait = TICKS(24);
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
    o->wait = TICKS(40);
    o->turn = course_info[course].start_heading;
    o->speed.x = -0x200000;
    o->speed.z = 0x400000;
    TurnY(&o->way, o->turn);
    TurnPoint(&o->way, &o->speed, &o->at);
    o->speed.x = 0;
    o->speed.z = -0x20000;
    o->at.x += course_info[course].start.x;
    o->at.y += course_info[course].start.y + 0x40000;
    o->at.z += course_info[course].start.z;
    ObjectSetUpdate(o, LiftSeatLeavingPass);
    LiftSeatLeavingPass(o);
}
