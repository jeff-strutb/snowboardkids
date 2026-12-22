/* The seat that takes a rider up at the end of a lap: it leaves the goal,
 * comes in at the top, swings round there and goes away. */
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
    /* 0x2C */ s32 more_pictures;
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
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ u8 ground[0x14];    /* what the ground routines work on */
    /* 0x44 */ u8 pad44[0x18];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x19];
    /* 0x76 */ u8 paused;
} Race;

typedef struct LiftSeat {
    /* 0x00 */ Model seat;
    /* 0x3C */ s32 wait;
    /* 0x40 */ s32 turn;     /* how far it has swung round at the top */
} LiftSeat;

extern Vec3i lift_seat_offset; /* from the goal to where the seat starts */
extern Vec3i lift_seat_level_speed; /* its way in a frame: level */
extern Vec3i lift_seat_rise_speed; /* rising */
extern Vec3i lift_seat_swing_speed; /* swinging round */
extern Vec3i lift_seat_sink_speed; /* sinking */
extern Vec3i lift_seat_top_offset; /* from the top to where the seat comes in */

void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
CoursePlace *CourseFactsFind(s32 course);
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
ModelParts *CourseThirdRecord(s32 course);
s32 GroundChainEnd(void *ground, Vec3i *at);
void SeenModelShow();
void TurnY(void *m, u16 turn);
void PointTurn(void *v, void *m, void *to);
void LiftSeatLeave(LiftSeat *o);
void LiftSeatRise(LiftSeat *o);
void LiftSeatToTop(LiftSeat *o);
void LiftSeatComeUp(LiftSeat *o);
void LiftSeatPassTop(LiftSeat *o);
void LiftSeatSwing(LiftSeat *o);
void LiftSeatGoBack(LiftSeat *o);
void LiftSeatSink(LiftSeat *o);
void LiftSeatFree(LiftSeat *o);

/*
 * @routine 80047024 LiftSeatLoad
 * WHAT IT DOES: Sets up the lift's seat at the goal.
 * HOW: Faces it as the lift stands and moves it by a fixed step from there.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatLoad(LiftSeat *o) {
    Vec3i at;
    Race *race;
    CoursePlace *place;
    s32 turn;

    race = SceneMemory();
    turn = GroundChainEnd(race->ground, &at) + 0x800;
    place = CourseFactsFind(race->course);
    o->seat.parts = &CourseThirdRecord(race->course)[1];
    o->seat.shapes = CourseLoadPlainFile(race->course);
    o->seat.pictures = CourseLoadThirdFile(race->course);
    o->seat.more_pictures = 0;
    turn += place->lift_turn;
    TurnY(&o->seat.at, turn);
    o->seat.at.t.y = at.y;
    PointTurn(&lift_seat_offset, &o->seat.at, &at);
    o->seat.at.t.x = place->lift_x + at.x;
    o->seat.at.t.z = place->lift_z + at.z;
    o->wait = 48;
    TaskSetEnd(LiftSeatFree);
    TaskRunStep(LiftSeatLeave);
}

/*
 * @routine 8004711C LiftSeatLeave
 * WHAT IT DOES: The seat leaves the goal along the ground.
 * HOW: Moves it forward by its turn for as long as it waits.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatLeave(LiftSeat *o) {
    Vec3i step;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        PointTurn(&lift_seat_level_speed, &o->seat.at, &step);
        o->seat.at.t.x += step.x;
        o->seat.at.t.z += step.z;
        if (o->wait != 0) {
            o->wait--;
        } else {
            o->wait = 180;
            TaskSetStep(LiftSeatRise);
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->seat);
    }
}

/*
 * @routine 800471D0 LiftSeatRise
 * WHAT IT DOES: The seat rises with its rider.
 * HOW: Moves it for 180 frames, then has it put to the top.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatRise(LiftSeat *o) {
    Vec3i step;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        PointTurn(&lift_seat_rise_speed, &o->seat.at, &step);
        o->seat.at.t.x += step.x;
        o->seat.at.t.y += step.y;
        o->seat.at.t.z += step.z;
        if (o->wait != 0) {
            o->wait--;
        } else {
            TaskSetStep(LiftSeatToTop);
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->seat);
    }
}

/*
 * @routine 8004728C LiftSeatToTop
 * WHAT IT DOES: Puts the seat to the top of the course, still a way off.
 * HOW: Faces it to 0x1000 and moves it back from the lift's end by a fixed step.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatToTop(LiftSeat *o) {
    Vec3i step;
    Race *race;
    CoursePlace *place;

    race = SceneMemory();
    TurnY(&o->seat.at, 0x1000);
    place = CourseFactsFind(race->course);
    PointTurn(&lift_seat_top_offset, &o->seat.at, &step);
    o->seat.at.t.x = place->top.x + step.x;
    o->seat.at.t.y = place->top.y + step.y;
    o->seat.at.t.z = place->top.z + step.z;
    o->wait = 50;
    TaskRunStep(LiftSeatComeUp);
}

/*
 * @routine 80047330 LiftSeatComeUp
 * WHAT IT DOES: The seat comes up to the top.
 * HOW: Moves it for 50 frames.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatComeUp(LiftSeat *o) {
    Vec3i step;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        PointTurn(&lift_seat_rise_speed, &o->seat.at, &step);
        o->seat.at.t.x += step.x;
        o->seat.at.t.y += step.y;
        o->seat.at.t.z += step.z;
        if (o->wait != 0) {
            o->wait--;
        } else {
            o->wait = 44;
            TaskSetStep(LiftSeatPassTop);
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->seat);
    }
}

/*
 * @routine 800473F4 LiftSeatPassTop
 * WHAT IT DOES: The seat goes level past the place where the rider gets off.
 * HOW: Moves it for 44 frames.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatPassTop(LiftSeat *o) {
    Vec3i step;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        PointTurn(&lift_seat_level_speed, &o->seat.at, &step);
        o->seat.at.t.x += step.x;
        o->seat.at.t.y += step.y;
        o->seat.at.t.z += step.z;
        if (o->wait != 0) {
            o->wait--;
        } else {
            o->turn = 0;
            TaskSetStep(LiftSeatSwing);
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->seat);
    }
}

/*
 * @routine 800474B4 LiftSeatSwing
 * WHAT IT DOES: The seat swings round at the top.
 * HOW: Turns it by 0x80 a frame until it has gone half way round and one step more.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatSwing(LiftSeat *o) {
    Vec3i step;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->turn += 0x80;
        TurnY(&o->seat.at, o->turn + 0x1000);
        PointTurn(&lift_seat_swing_speed, &o->seat.at, &step);
        o->seat.at.t.x += step.x;
        o->seat.at.t.y += step.y;
        o->seat.at.t.z += step.z;
        if (o->turn == 0x1080) {
            o->wait = 44;
            TaskSetStep(LiftSeatGoBack);
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->seat);
    }
}

/*
 * @routine 80047590 LiftSeatGoBack
 * WHAT IT DOES: The empty seat goes back level.
 * HOW: Faces it to 0 and moves it for 44 frames.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatGoBack(LiftSeat *o) {
    Vec3i step;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        TurnY(&o->seat.at, 0);
        PointTurn(&lift_seat_level_speed, &o->seat.at, &step);
        o->seat.at.t.x += step.x;
        o->seat.at.t.y += step.y;
        o->seat.at.t.z += step.z;
        if (o->wait != 0) {
            o->wait--;
        } else {
            o->wait = 50;
            TaskSetStep(LiftSeatSink);
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->seat);
    }
}

/*
 * @routine 80047660 LiftSeatSink
 * WHAT IT DOES: The empty seat sinks out of sight.
 * HOW: Moves it for 50 frames and ends.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatSink(LiftSeat *o) {
    Vec3i step;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        PointTurn(&lift_seat_sink_speed, &o->seat.at, &step);
        o->seat.at.t.x += step.x;
        o->seat.at.t.y += step.y;
        o->seat.at.t.z += step.z;
        if (o->wait != 0) {
            o->wait--;
        } else {
            TaskEnd();
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->seat);
    }
}

/*
 * @routine 80047718 LiftSeatFree
 * WHAT IT DOES: Gives back the seat's model.
 * HOW: Frees its two files.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatFree(LiftSeat *o) {
    o->seat.shapes = BlockFree(o->seat.shapes);
    o->seat.pictures = BlockFree(o->seat.pictures);
}
