/* The lift at the foot of the course: a rider who reaches it slides to its
 * gate, jumps off to its side, is carried off by the seat, and is set down at
 * the start for the next lap. */
#include "sbk.h"

#define FL_LIFT_TAKEN 0x20    /* a rider at the gate: the others have to wait */
#define FL_FINISHED 0x40
#define FL_IN_AIR 0x1
#define FL_BACKWARD 0x400
#define FL_FADED 0x80000      /* asks for the player's screen to be dark */

#define HALF_TURN 0x800
#define ANGLES 0x1000
#define GATE_REACH 0x180000   /* how near the gate a rider is caught, each way */

/* What the race knows of each course. */
typedef struct Course {
    s16 end_segment;
    s16 pad02;
    s16 first_segment; /* the stretch of track a lap starts on */
    s16 pad06;
    s32 start_x;
    s32 start_y;
    s32 start_z;
    s16 start_heading;
    s16 lift_heading;
    s32 lift_x;
    s32 lift_z;
    s32 pad20[8];
    s32 goal_x;
    s32 goal_z;
} Course; /* 0x48 */

/* A player's view of the race, as far as the lift needs it. */
typedef struct View {
    u8 pad00[0x94];
    s32 x;
    s32 y;
    s32 z;
    u8 padA0[0xC];
    s8 shown;         /* 0 for a rider without a screen */
    u8 padAD[3];
} View; /* 0xB0 */

extern Course course_info[];
extern void (*lift_steps[])(Player *);
extern View cameras[];
extern s16 course;        /* the course */
extern s16 lap_count;        /* the laps of this race */
extern s16 lift_turn_next;
extern s32 scene_signal;        /* the race's flags */

void LastLapSignInit(Object *o);
void LiftSeatComingInit(Object *o);
void LiftSeatLeavingInit(Object *o);
void CameraSetMode(u16 player, u16 look);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
Object *ObjectMakeRawWithArg(void (*update)(Object *), u16 pool, s32 priority, s32 arg);
s32 SegmentAlongGet(s32 segment, s32 x, s32 z);
void RiderMotionStart(Player *p, s32 animation);
void RiderMotionLoop(Player *p);
s32 RiderMotionOnce(Player *p);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 turn);
void RiderBoardSound(Player *p);
void TurnY(Xform *m, s16 angle);
void TurnXY(Xform *m, s16 pitch, s16 heading);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);

/*
 * @routine 80095300 LiftStateStep
 * WHAT IT DOES: State 7 of a rider: the lift.
 * HOW: Runs the step in state_step from the table lift_steps.
 * Entry: the rider. Exit: nothing.
 */
void LiftStateStep(Player *p) {
    lift_steps[p->state_step](p);
}

/*
 * @routine 80095338 LiftDrawToGate
 * WHAT IT DOES: Step 0 of the lift: the rider is drawn to the gate and turned
 *   to the lift in 20 frames.
 * HOW: Each frame a tenth of what is left in place and heading is made up;
 *   at the end the place is set exactly.
 * Entry: the rider. Exit: nothing; sets 4 in scene_signal.
 */
void LiftDrawToGate(Player *p) {
    s16 turn;

    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 20;
        p->state_value = 10;
        p->body_lean = course_info[course].lift_heading;
        if (p->flags & FL_BACKWARD) {
            p->body_lean += HALF_TURN;
        }
        scene_signal |= 4;
        RiderMotionStart(p, 1);
    }
    RiderMotionLoop(p);
    turn = (p->body_lean - p->heading) & ANGLES - 1;
    if (turn > HALF_TURN) {
        turn -= ANGLES;
    }
    RiderLeanIntoTurn(p, 0x10000, 0);
    if (p->state_value != 0) {
        turn /= p->state_value;
        p->heading += turn;
        p->pos.x += (course_info[course].lift_x - p->pos.x) / p->state_value;
        p->pos.z += (course_info[course].lift_z - p->pos.z) / p->state_value;
    }
    p->state_timer--;
    if (p->state_timer == 0) {
        p->pos.x = course_info[course].lift_x;
        p->pos.z = course_info[course].lift_z;
        p->state_step++;
        p->state_part = 0;
        p->state_timer = 0;
        RiderMotionStart(p, 5);
        CameraSetMode(p->number, 3);
    }
}

/*
 * @routine 800955C0 LiftCrouchAtGate
 * WHAT IT DOES: Step 1 of the lift: the rider crouches at the gate.
 * HOW: Waits for the animation, then sets heading and place exactly.
 * Entry: the rider. Exit: nothing.
 */
void LiftCrouchAtGate(Player *p) {
    if (RiderMotionOnce(p)) {
        p->state_step++;
        p->state_part = 0;
        p->heading = p->body_lean;
        p->pos.x = course_info[course].lift_x;
        p->pos.z = course_info[course].lift_z;
    }
}

/*
 * @routine 80095650 LiftJumpAside
 * WHAT IT DOES: Step 2 of the lift: the rider jumps sideways off the gate, which
 *   is free for the next then, and the seat that carries him is called.
 * HOW: Moves 0x20000 to his side twice a frame for 30 frames, up from a
 *   speed of 0x30000. Which side depends on the way he rides.
 * Entry: the rider. Exit: nothing.
 */
void LiftJumpAside(Player *p) {
    Vec3i offset;
    Vec3i moved;
    Xform turn;
    s32 unused;

    if (p->state_part == 0) {
        p->state_part++;
        p->speed.y = 0x30000;
        p->state_timer = 30;
        RiderMotionStart(p, 4);
        if (p->flags & FL_BACKWARD) {
            p->state_value = 0x20000;
        } else {
            p->state_value = -0x20000;
        }
    }
    TurnY(&turn, p->heading);
    offset.x = 0;
    offset.y = 0;
    offset.z = p->state_value;
    TurnPoint(&turn, &offset, &moved);
    p->pos.x += moved.x;
    p->pos.z += moved.z;
    TurnY(&turn, p->heading);
    offset.x = 0;
    offset.y = 0;
    offset.z = p->state_value;
    TurnPoint(&turn, &offset, &moved);
    p->pos.x += moved.x;
    p->pos.z += moved.z;
    p->speed.y -= 0x7000;
    p->pos.y += p->speed.y;
    if (p->speed.y < 0 && !(p->flags & FL_IN_AIR)) {
        if (p->motion != 1) {
            RiderMotionStart(p, 1);
        }
        RiderMotionLoop(p);
        RiderBoardSound(p);
    } else {
        RiderMotionOnce(p);
    }
    p->state_timer--;
    if (p->state_timer == 0) {
        p->state_step++;
        p->state_part = 0;
        p->state_timer = 32;
        ObjectMake(LiftSeatComingInit, 0, 0x64);
        p->flags &= ~FL_LIFT_TAKEN;
    }
}

/*
 * @routine 80095804 LiftGlideCurve
 * WHAT IT DOES: Step 3 of the lift: the rider glides in a slowing curve
 *   beside the gate.
 * HOW: Twice a frame he turns by 0x10, loses 0x820 of speed and moves that
 *   far, for 32 frames.
 * Entry: the rider. Exit: nothing.
 */
void LiftGlideCurve(Player *p) {
    Vec3i offset;
    Vec3i moved;
    Xform turn;
    s32 unused;

    p->heading += 0x10;
    if (p->state_value > 0) {
        p->state_value -= 0x820;
    } else {
        p->state_value += 0x820;
    }
    TurnY(&turn, p->heading);
    offset.x = 0;
    offset.y = 0;
    offset.z = p->state_value;
    TurnPoint(&turn, &offset, &moved);
    p->pos.x += moved.x;
    p->pos.z += moved.z;
    p->heading += 0x10;
    if (p->state_value > 0) {
        p->state_value -= 0x820;
    } else {
        p->state_value += 0x820;
    }
    TurnY(&turn, p->heading);
    offset.x = 0;
    offset.y = 0;
    offset.z = p->state_value;
    TurnPoint(&turn, &offset, &moved);
    p->pos.x += moved.x;
    p->pos.z += moved.z;
    RiderMotionOnce(p);
    RiderBoardSound(p);
    p->state_timer--;
    if (p->state_timer == 0) {
        p->state_step++;
        p->state_part = 0;
    }
}

/*
 * @routine 80095940 LiftGrabHold
 * WHAT IT DOES: Step 4 of the lift: the rider sits down.
 * HOW: Starts animation 0x1D and lets it run for 19 frames.
 * Entry: the rider. Exit: nothing.
 */
void LiftGrabHold(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        RiderMotionStart(p, 0x1D);
        p->state_timer = 19;
    }
    RiderMotionOnce(p);
    p->state_timer--;
    if (p->state_timer == 0) {
        p->state_step++;
        p->state_part = 0;
    }
}

/*
 * @routine 800959B4 LiftCarryLevel
 * WHAT IT DOES: Step 5 of the lift: the seat takes the rider along on the
 *   level.
 * HOW: Moves 0x40000 along his heading for 19 frames, backwards if he rides
 *   backwards.
 * Entry: the rider. Exit: nothing.
 */
void LiftCarryLevel(Player *p) {
    Vec3i offset;
    Vec3i moved;
    Xform turn;
    s32 unused;

    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 19;
        if (p->flags & FL_BACKWARD) {
            p->state_value = 0x40000;
        } else {
            p->state_value = -0x40000;
        }
    }
    TurnY(&turn, p->heading);
    offset.x = 0;
    offset.y = 0;
    offset.z = p->state_value;
    TurnPoint(&turn, &offset, &moved);
    p->pos.x += moved.x;
    p->pos.z += moved.z;
    p->state_timer--;
    if (p->state_timer == 0) {
        p->state_step++;
        p->state_part = 0;
    }
    RiderMotionOnce(p);
}

/*
 * @routine 80095A88 LiftCarryUp
 * WHAT IT DOES: Step 6 of the lift: the seat climbs, faster and faster, and
 *   the screen goes dark.
 * HOW: The speed grows by 0x2000 a frame to 0xA0000, along a line 0x100 up
 *   from the level. In the last 60 of 100 frames the dark is asked for.
 * Entry: the rider. Exit: nothing; View.shown is 2 from then on.
 */
void LiftCarryUp(Player *p) {
    Vec3i offset;
    Vec3i moved;
    Xform turn;
    s32 unused;

    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 100;
    }
    if (p->state_value > 0) {
        if (p->state_value < 0xA0000) {
            p->state_value += 0x2000;
        }
        TurnXY(&turn, -0x100, p->heading);
    } else {
        if (p->state_value > -0xA0000) {
            p->state_value -= 0x2000;
        }
        TurnXY(&turn, 0x100, p->heading);
    }
    offset.x = 0;
    offset.y = 0;
    offset.z = p->state_value;
    TurnPoint(&turn, &offset, &moved);
    p->pos.x += moved.x;
    p->pos.y += moved.y;
    p->pos.z += moved.z;
    p->state_timer--;
    if (p->state_timer == 0) {
        p->state_step++;
        p->state_part = 0;
    }
    if (p->state_timer < 60) {
        p->flags |= FL_FADED;
        if (cameras[p->number].shown != 0) {
            cameras[p->number].shown = 2;
        }
    }
}

/*
 * @routine 80095BE4 LiftSetDown
 * WHAT IT DOES: Step 7 of the lift: a new lap. The rider arrives above the
 *   start and is let go.
 * HOW: Once: a place beside and behind the start, in the start's own turn;
 *   the lap is counted, the view is put on him and the sign for the last lap is
 *   made if it is one. Then 40 frames of gliding to the start. When he is let go,
 *   the rider in place 1, 2 or 3 is put one, two or four frames of his speed
 *   further on.
 * Entry: the rider. Exit: nothing; state is 1 at the end.
 */
void LiftSetDown(Player *p) {
    Vec3i offset;
    Vec3i moved;
    Xform turn;

    if (p->state_part == 0) {
        p->state_part++;
        offset.x = -0x200000;
        offset.y = 0;
        offset.z = 0x400000;
        TurnY(&turn, course_info[course].start_heading);
        TurnPoint(&turn, &offset, &p->pos);
        p->pos.x += course_info[course].start_x;
        p->pos.y += course_info[course].start_y + 0x80000;
        p->pos.z += course_info[course].start_z;
        p->path_piece = course_info[course].first_segment;
        p->lap++;
        p->last_pos = p->pos;
        p->state_timer = 40;
        p->flags &= 0xFBFFFBFF;
        p->heading = course_info[course].start_heading;
        p->piece_along = -SegmentAlongGet(p->path_piece, p->pos.x, p->pos.z);
        CameraSetMode(p->number, 1);
        cameras[p->number].x = p->pos.x;
        cameras[p->number].y = p->pos.y;
        cameras[p->number].z = p->pos.z;
        ObjectMake(LiftSeatLeavingInit, 0, 0x64);
        if (p->lap >= lap_count - 1) {
            ObjectMakeRawWithArg(LastLapSignInit, 0, 0x64, p->number);
        }
    }
    p->flags &= ~FL_FADED;
    offset.x = 0;
    offset.y = 0;
    offset.z = -0x40000;
    TurnY(&turn, course_info[course].start_heading);
    TurnPoint(&turn, &offset, &moved);
    p->pos.x += moved.x;
    p->pos.z += moved.z;
    p->state_timer--;
    if (p->state_timer == 0) {
        p->state = 1;
        p->state_step = 0;
        p->state_part = 0;
        p->flags = 0;
        if (p->place == 1) {
            p->pos.x += p->speed.x;
            p->pos.z += p->speed.z;
        }
        if (p->place == 2) {
            p->pos.x += p->speed.x * 2;
            p->pos.z += p->speed.z * 2;
        }
        if (p->place == 3) {
            p->pos.x += p->speed.x * 4;
            p->pos.z += p->speed.z * 4;
        }
        if (cameras[p->number].shown != 0) {
            cameras[p->number].shown = 1;
        }
    }
}

/*
 * @routine 80095F90 LiftTake
 * WHAT IT DOES: Tells whether a rider has reached the lift and may take it,
 *   and if so takes it for him.
 * HOW: Not if he has finished, if another rider of the race is at the
 *   gate, or if he is more than 0x180000 from it on either axis.
 *   Taking it sets his flags and hands him the count lift_turn_next, one less for the
 *   next rider.
 * Entry: the rider's number. Exit: 1 when he takes it, 0 if not.
 */
s32 LiftTake(s16 player) {
    Player *p;
    s32 distance;
    s32 i;
    s16 number;

    p = &riders[player];
    if (p->flags & FL_FINISHED) {
        return 0;
    }
    for (i = 0; i < 4; i++) {
        if (riders[i].takes_part != 0 && player != riders[i].number && (riders[i].flags & FL_LIFT_TAKEN)) {
            return 0;
        }
    }
    distance = p->pos.x - course_info[course].lift_x;
    if (distance < 0) {
        distance = -distance;
    }
    if (distance > GATE_REACH) {
        return 0;
    }
    distance = p->pos.z - course_info[course].lift_z;
    if (distance < 0) {
        distance = -distance;
    }
    if (distance > GATE_REACH) {
        return 0;
    }
    number = lift_turn_next;
    p->flags |= 0x4001020;
    p->lift_lead = number;
    if (number != 0) {
        lift_turn_next = number - 1;
    }
    return 1;
}
