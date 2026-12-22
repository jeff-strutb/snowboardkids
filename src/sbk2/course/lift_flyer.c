/* The flying lift of the second course: a body with two beating wings that
 * takes a rider up at the end of a lap and sets him down at the start. */
#include "sbk2.h"

/* a list of drawings for a model: solid, cut out, see-through */
typedef struct ModelParts {
    s32 pad00;
    Gfx *solid;
    Gfx *cut_out;
    Gfx *clear;
} ModelParts; /* 0x10 */

/* one piece of a model, as the drawing routines take it */
typedef struct Model {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ u8 pad34[8];
} Model; /* 0x3C */

/* a course's fixed places */
typedef struct CoursePlace {
    /* 0x00 */ s32 lift_x;
    /* 0x04 */ s32 lift_z;
    /* 0x08 */ u16 lift_turn;
    /* 0x0C */ Vec3i top;    /* where the lift arrives */
} CoursePlace;

typedef struct Race {
    /* 0x00 */ u8 pad00[0x5C];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x19];
    /* 0x76 */ u8 paused;
} Race;

typedef struct LiftFlyer {
    /* 0x00 */ Model piece[3];  /* the body and the wings */
    /* 0xB4 */ Player *rider;
    /* 0xB8 */ Vec3i speed;     /* before the turn is applied */
    /* 0xC4 */ s16 wait;
    /* 0xC6 */ s16 pitch;
    /* 0xC8 */ u16 turn;
    /* 0xCA */ s16 beat;
} LiftFlyer;

extern Vec3i lift_flyer_speed; /* how far it flies in a frame */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskEnd(void);
CoursePlace *CourseFactsFind(s32 course);
void TurnXY(void *m, u16 pitch, u16 turn);
void PointTurn(void *v, void *m, void *to);
void FlappingWingsDraw(LiftFlyer *o);
void FlappingWingsInit(LiftFlyer *o);
void LiftFlyerClimb(LiftFlyer *o);
void LiftFlyerToTop(LiftFlyer *o);
void LiftFlyerArrive(LiftFlyer *o);
void LiftFlyerHover(LiftFlyer *o);
void LiftFlyerDrop(LiftFlyer *o);

/*
 * @routine 800447D4 LiftFlyerCarryLevel
 * WHAT IT DOES: The flying lift comes in level and carries its rider along.
 * HOW: Moves it forward by its turn, hands its place and pitch to the rider; after the wait it climbs for 180 frames.
 * Entry: the task. Exit: nothing.
 */
void LiftFlyerCarryLevel(LiftFlyer *o) {
    Vec3i step;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        PointTurn(&lift_flyer_speed, &o->piece[0].at, &step);
        o->piece[0].at.t.x += step.x;
        o->piece[0].at.t.z += step.z;
        memcpy(&o->rider->carrier_x, &o->piece[0].at.t, sizeof(Vec3i));
        o->rider->carrier_pitch = o->pitch;
        if (o->wait != 0) {
            o->wait--;
        } else {
            o->wait = 180;
            TaskSetStep(LiftFlyerClimb);
        }
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044888 LiftFlyerClimb
 * WHAT IT DOES: The flying lift climbs away.
 * HOW: Pitches up by 0x10 a frame as far as 0x400; 18 frames before the end it sets bit 8 of the rider's lift flags.
 * Entry: the task. Exit: the rider's place, pitch and flags.
 */
void LiftFlyerClimb(LiftFlyer *o) {
    Vec3i step;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->pitch != -0x400) {
            o->pitch -= 0x10;
        }
        TurnXY(&o->piece[0].at, o->pitch, o->turn);
        PointTurn(&lift_flyer_speed, &o->piece[0].at, &step);
        o->piece[0].at.t.x += step.x;
        o->piece[0].at.t.y += step.y;
        o->piece[0].at.t.z += step.z;
        memcpy(&o->rider->carrier_x, &o->piece[0].at.t, sizeof(Vec3i));
        o->rider->carrier_pitch = o->pitch;
        if (o->wait != 0) {
            o->wait--;
            if (o->wait == 18) {
                o->rider->shell_touched |= 8;
            }
        } else {
            TaskSetStep(LiftFlyerToTop);
        }
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044990 LiftFlyerToTop
 * WHAT IT DOES: Moves the flying lift to the top of the course, ready to come in there.
 * HOW: Adds up the way it will fly while its speed falls to 0, and starts that far back, so that it stops at the right place.
 * Entry: the task. Exit: bit 2 of the rider's lift flags.
 */
void LiftFlyerToTop(LiftFlyer *o) {
    Vec3i step;
    Vec3i way;
    Race *race;
    CoursePlace *place;
    s32 i;

    race = SceneMemory();
    place = CourseFactsFind(race->course);
    o->rider->shell_touched |= 2;
    o->pitch = -0x300;
    o->wait = 90;
    o->turn = 0x1000;
    TurnXY(&o->piece[0].at, o->pitch, o->turn);
    o->piece[0].at.t.x = place->top.x - 0x300000;
    o->piece[0].at.t.y = place->top.y;
    o->piece[0].at.t.z = place->top.z + 0x200000;
    o->speed.x = o->speed.y = o->speed.z = 0;
    way.x = 0;
    way.y = 0;
    way.z = 0;
    for (i = 0; i < 90; i++) {
        o->speed.z += 0x2000;
        way.z += o->speed.z;
    }
    PointTurn(&way, &o->piece[0].at, &step);
    o->piece[0].at.t.x -= step.x;
    o->piece[0].at.t.y -= step.y;
    o->piece[0].at.t.z -= step.z;
    TaskRunStep(LiftFlyerArrive);
}

/*
 * @routine 80044AB8 LiftFlyerArrive
 * WHAT IT DOES: The flying lift comes in at the top of the course.
 * HOW: Its speed falls by 0x2000 a frame; when it is slow it levels out. At rest it sets bit 4 of the rider's lift flags.
 * Entry: the task. Exit: the rider's place, pitch and flags.
 */
void LiftFlyerArrive(LiftFlyer *o) {
    Vec3i step;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->speed.z <= 0x20000) {
            if (o->pitch != 0) {
                o->pitch += 0x40;
            }
            TurnXY(&o->piece[0].at, o->pitch, o->turn);
        }
        PointTurn(&o->speed, &o->piece[0].at, &step);
        o->piece[0].at.t.x += step.x;
        o->piece[0].at.t.y += step.y;
        o->piece[0].at.t.z += step.z;
        memcpy(&o->rider->carrier_x, &o->piece[0].at.t, sizeof(Vec3i));
        o->rider->carrier_pitch = o->pitch;
        if (o->speed.z != 0) {
            o->speed.z -= 0x2000;
        } else {
            o->wait = 4;
            o->rider->shell_touched |= 4;
            TaskSetStep(LiftFlyerHover);
        }
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044BBC LiftFlyerHover
 * WHAT IT DOES: The flying lift hangs still for a moment while the rider lets go.
 * HOW: Goes on giving him its place until the wait is over.
 * Entry: the task. Exit: nothing.
 */
void LiftFlyerHover(LiftFlyer *o) {
    Vec3i unused;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        o->wait--;
        if (o->wait == 0) {
            TaskSetStep(LiftFlyerDrop);
        }
        memcpy(&o->rider->carrier_x, &o->piece[0].at.t, sizeof(Vec3i));
        o->rider->carrier_pitch = o->pitch;
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044C38 LiftFlyerDrop
 * WHAT IT DOES: The flying lift, empty now, drops out of sight.
 * HOW: Falls faster and faster and ends when its speed is past -0x100000.
 * Entry: the task. Exit: nothing.
 */
void LiftFlyerDrop(LiftFlyer *o) {
    Vec3i unused;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        o->speed.y -= 0x8000;
        if (o->speed.y < -0x100000) {
            TaskEnd();
        }
        o->piece[0].at.t.y += o->speed.y;
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044CA4 LiftFlyerFree
 * WHAT IT DOES: Gives back what the flying lift had loaded.
 * HOW: Frees the two files its pieces share.
 * Entry: the task. Exit: nothing.
 */
void LiftFlyerFree(LiftFlyer *o) {
    o->piece[0].shapes = BlockFree(o->piece[0].shapes);
    o->piece[0].pictures = BlockFree(o->piece[0].pictures);
}

/*
 * @routine 80044CDC LiftFlyerMake
 * WHAT IT DOES: Sends the flying lift for a rider.
 * HOW: Makes its task.
 * Entry: the rider. Exit: the task's work, or NULL when there is no room.
 */
LiftFlyer *LiftFlyerMake(Player *rider) {
    LiftFlyer *o;

    o = TaskStart(FlappingWingsInit, 0, 0, 0x32);
    if (o != NULL) {
        o->rider = rider;
    }
    return o;
}
