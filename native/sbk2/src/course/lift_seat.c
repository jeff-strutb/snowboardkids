/* The seat that takes a rider up at the end of a lap: it leaves the goal,
 * comes in at the top, swings round there and goes away. */
#include "course_things.h"

typedef struct LiftSeat {
    /* 0x00 */ Model seat;
    /* 0x3C */ s32 wait;
    /* 0x40 */ s32 turn;     /* how far it has swung round at the top */
    Vec3i step;              /* its way in this step of the swing */
} LiftSeat;
TASK_FITS(LiftSeat);

extern Vec3i lift_seat_offset; /* from the goal to where the seat starts */
extern Vec3i lift_seat_level_speed; /* its way in a step: level */
extern Vec3i lift_seat_rise_speed; /* rising */
extern Vec3i lift_seat_swing_speed; /* swinging round */
extern Vec3i lift_seat_sink_speed; /* sinking */
extern Vec3i lift_seat_top_offset; /* from the top to where the seat comes in */

/* Moves the seat the way it faces, at one of the speeds above. */
static void LiftSeatMove(LiftSeat *o, const Vec3i *speed) {
    Vec3i step;

    PointTurn(speed, &o->seat.at, &step);
    PlaceMove(&o->seat.at.t, &step);
}

/* Counts the wait down at the end of a step. Exit: whether it was over already. */
static s32 LiftSeatWaited(LiftSeat *o) {
    if (!TickLast()) {
        return 0;
    }
    if (o->wait == 0) {
        return 1;
    }
    o->wait--;
    return 0;
}

/*
 * @routine 80047024 LiftSeatLoad
 * WHAT IT DOES: Sets up the lift's seat at the goal.
 * HOW: Faces it as the lift stands and moves it by a fixed step from there.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatLoad(LiftSeat *o) {
    Vec3i at;
    Race *race;
    const CourseFacts *facts;
    s32 turn;

    race = SceneMemory();
    turn = GroundChainEnd(&race->ground, &at) + 0x800;
    facts = CourseFactsFind(race->course);
    o->seat.lists = CourseThirdRecord(race->course) + 1;
    o->seat.shapes = CourseLoadPlainFile(race->course);
    o->seat.pictures = CourseLoadThirdFile(race->course);
    o->seat.paint = NULL;
    turn += facts->end_turn;
    TurnY(&o->seat.at, turn);
    o->seat.at.t.y = at.y;
    PointTurn(&lift_seat_offset, &o->seat.at, &at);
    o->seat.at.t.x = facts->end_x + at.x;
    o->seat.at.t.z = facts->end_z + at.z;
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

    race = SceneMemory();
    if (race->paused == 0) {
        PointTurn(&lift_seat_level_speed, &o->seat.at, &step);
        o->seat.at.t.x += TickPart(step.x);
        o->seat.at.t.z += TickPart(step.z);
        if (LiftSeatWaited(o)) {
            o->wait = 180;
            TaskSetStep(LiftSeatRise);
        }
    }
    SeenModelShowAll(&o->seat);
}

/*
 * @routine 800471D0 LiftSeatRise
 * WHAT IT DOES: The seat rises with its rider.
 * HOW: Moves it for 180 steps, then has it put to the top.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatRise(LiftSeat *o) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        LiftSeatMove(o, &lift_seat_rise_speed);
        if (LiftSeatWaited(o)) {
            TaskSetStep(LiftSeatToTop);
        }
    }
    SeenModelShowAll(&o->seat);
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
    const CourseFacts *facts;

    race = SceneMemory();
    TurnY(&o->seat.at, 0x1000);
    facts = CourseFactsFind(race->course);
    PointTurn(&lift_seat_top_offset, &o->seat.at, &step);
    o->seat.at.t.x = facts->top.x + step.x;
    o->seat.at.t.y = facts->top.y + step.y;
    o->seat.at.t.z = facts->top.z + step.z;
    DrawCut(&o->seat);
    o->wait = 50;
    TaskRunStep(LiftSeatComeUp);
}

/*
 * @routine 80047330 LiftSeatComeUp
 * WHAT IT DOES: The seat comes up to the top.
 * HOW: Moves it for 50 steps.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatComeUp(LiftSeat *o) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        LiftSeatMove(o, &lift_seat_rise_speed);
        if (LiftSeatWaited(o)) {
            o->wait = 44;
            TaskSetStep(LiftSeatPassTop);
        }
    }
    SeenModelShowAll(&o->seat);
}

/*
 * @routine 800473F4 LiftSeatPassTop
 * WHAT IT DOES: The seat goes level past the place where the rider gets off.
 * HOW: Moves it for 44 steps.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatPassTop(LiftSeat *o) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        LiftSeatMove(o, &lift_seat_level_speed);
        if (LiftSeatWaited(o)) {
            o->turn = 0;
            TaskSetStep(LiftSeatSwing);
        }
    }
    SeenModelShowAll(&o->seat);
}

/*
 * @routine 800474B4 LiftSeatSwing
 * WHAT IT DOES: The seat swings round at the top.
 * HOW: Turns it by 0x80 a step until it has gone half way round and one step more. A step's way is that of its end.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatSwing(LiftSeat *o) {
    Xform ahead;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            TurnY(&ahead, o->turn + 0x80 + 0x1000);
            PointTurn(&lift_seat_swing_speed, &ahead, &o->step);
        }
        o->turn += TickPart(0x80);
        TurnY(&o->seat.at, o->turn + 0x1000);
        PlaceMove(&o->seat.at.t, &o->step);
        if (o->turn == 0x1080) {
            o->wait = 44;
            TaskSetStep(LiftSeatGoBack);
        }
    }
    SeenModelShowAll(&o->seat);
}

/*
 * @routine 80047590 LiftSeatGoBack
 * WHAT IT DOES: The empty seat goes back level.
 * HOW: Faces it to 0 and moves it for 44 steps.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatGoBack(LiftSeat *o) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        TurnY(&o->seat.at, 0);
        LiftSeatMove(o, &lift_seat_level_speed);
        if (LiftSeatWaited(o)) {
            o->wait = 50;
            TaskSetStep(LiftSeatSink);
        }
    }
    SeenModelShowAll(&o->seat);
}

/*
 * @routine 80047660 LiftSeatSink
 * WHAT IT DOES: The empty seat sinks out of sight.
 * HOW: Moves it for 50 steps and ends.
 * Entry: the task. Exit: nothing.
 */
void LiftSeatSink(LiftSeat *o) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        LiftSeatMove(o, &lift_seat_sink_speed);
        if (LiftSeatWaited(o)) {
            TaskEnd();
        }
    }
    SeenModelShowAll(&o->seat);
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
