/* Six things on course 2 that hop to and fro between two places and
 * push riders away. */
#include "course_things.h"

typedef struct Hopper {
    /* 0x00 */ Model model;
    /* 0x3C */ Vec3i at;        /* on the ground */
    /* 0x48 */ s32 height;      /* over the ground */
    /* 0x4C */ s32 rise;
    /* 0x50 */ s16 which;
    /* 0x52 */ s16 end;         /* the one it makes for, 0 or 1 */
    /* 0x54 */ s16 heading;
    /* 0x56 */ u16 cell;        /* the piece of ground it is on */
    /* 0x58 */ s16 wait;
    /* 0x5A */ s16 hops;        /* before it rests again */
    s16 turning;                /* how much it turns in this step, */
    Vec3i step;                 /* and its way in it */
} Hopper;
TASK_FITS(Hopper);

typedef struct HopperRoute {
    s32 cell;
    FloorSpot ends[2];
} HopperRoute; /* 0x14 */

enum { HOP_HIGH = 0x30000, HOP_LOW = 0x20000 };

extern HopperRoute hopper_routes[];
extern Vec3i hopper_step_high;        /* a step's way in high hops */
extern Vec3i hopper_step_low;        /* and in low ones */

/*
 * @routine 900BB2B0 HopperDraw
 * WHAT IT DOES: Draws a hopper.
 * HOW: Puts the model over its place on the ground by the height of its hop.
 * Entry: the hopper. Exit: nothing.
 */
void HopperDraw(Hopper *o) {
    TurnY(&o->model.at, o->heading);
    o->model.at.t = o->at;
    o->model.at.t.y += o->height;
    SeenModelShowAll(&o->model);
}

/*
 * @routine 900BB320 HopperPushRiders
 * WHAT IT DOES: Pushes riders away from a hopper.
 * HOW: A rider who touches it within 0xC0000 is thrown from the point halfway between them. The original's mistake:
 *   x of the hopper is taken off in all three directions, so height and z of that point are far off.
 * Entry: the hopper. Exit: nothing.
 */
void HopperPushRiders(Hopper *o) {
    Vec3i middle;
    Vec3i from;
    Race *race;
    Player *rider;
    s32 i;

    race = SceneMemory();
    middle = o->at;
    middle.y += o->height + 0xC0000;
    for (i = 0; i < race->rider_count; i++) {
        rider = &race->riders[i];
        if (TouchPushByBall(&middle, 0xC0000, rider) != 0) {
            from.x = (rider->place.x + rider->body_middle.x - middle.x) / 2 + middle.x;
            from.y = (rider->place.y + rider->body_middle.y - middle.x) / 2 + middle.y;
            from.z = (rider->place.z + rider->body_middle.z - middle.x) / 2 + middle.z;
            HitAskHardPush(rider, &from);
        }
    }
}

/*
 * @routine 900BB454 HopperStart
 * WHAT IT DOES: Starts a hopper at the first end of its route.
 * HOW: The routes are in a table; it faces the second end and rests for a time of chance.
 * Entry: the task, its number filled in. Exit: nothing.
 */
void HopperStart(Hopper *o) {
    Race *race;
    const HopperRoute *route;

    race = SceneMemory();
    route = &hopper_routes[o->which];
    o->model.lists = CourseThirdRecord(race->course) + 9;
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.paint = NULL;
    o->end = 1;
    o->cell = route->cell;
    o->at.x = route->ends[0].x;
    o->at.z = route->ends[0].z;
    o->at.y = GroundFloorHeight(&race->ground, o->cell, &o->at);
    o->heading = DirectionBetween(route->ends[1].x, route->ends[1].z, o->at.x, o->at.z);
    o->height = 0;
    o->rise = 0;
    o->wait = (RandomNext() >> 1) + 10;
    TaskSetEnd(HopperEnd);
    TaskRunStep(HopperRest);
}

/*
 * @routine 900BB598 HopperRest
 * WHAT IT DOES: A hopper rests, then chooses how it goes on.
 * HOW: By chance three high hops or six low ones.
 * Entry: the task. Exit: nothing.
 */
void HopperRest(Hopper *o) {
    Race *race;

    race = SceneMemory();
    if (TickLast()) {
        if (o->wait == 0) {
            o->height = 0;
            if (RandomNext() & 1) {
                o->rise = HOP_HIGH;
                o->hops = 3;
                TaskSetStep(HopperHopHigh);
            } else {
                o->rise = HOP_LOW;
                o->hops = 6;
                TaskSetStep(HopperHopLow);
            }
        }
        if (race->paused == 0) {
            o->wait--;
        }
    }
    if (race->paused == 0) {
        HopperPushRiders(o);
    }
    HopperDraw(o);
}

/* What both kinds of hops do: turn and step towards the end it makes for, hop, rest, turn about. The turn and the way
 * of a step are reckoned at its start and gone by parts. */
static void HopperHop(Hopper *o, const Vec3i *forward, s32 rise) {
    Race *race;
    const FloorSpot *end;
    s32 away;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        end = &hopper_routes[o->which].ends[o->end];
        if (TickWhole()) {
            turn = DirectionBetween(end->x, end->z, o->at.x, o->at.z);
            turn = (turn - o->heading) & 0x1FFF;
            if (turn > 0x1000) {
                turn |= 0xE000;
            }
            if (turn > 0x80) {
                turn = 0x80;
            }
            if (turn < -0x80) {
                turn = -0x80;
            }
            o->turning = turn;
            PointTurnY(forward, o->heading + turn, &o->step);
        }
        o->heading += TickPart(o->turning);
        o->at.x += TickPart(o->step.x);
        o->at.z += TickPart(o->step.z);
        o->cell = GroundCellFind(&race->ground, o->cell, &o->at);
        o->at.y = GroundFloorHeight(&race->ground, o->cell, &o->at);
        o->height += TickPart(o->rise);
        if (TickLast()) {
            o->rise -= 0x8000;
            if (o->height == 0) {
                o->hops--;
                if (o->hops == 0) {
                    o->wait = (RandomNext() >> 1) + 10;
                    TaskSetStep(HopperRest);
                } else {
                    o->rise = rise;
                }
            }
            away = end->x - o->at.x;
            if (away > -0x100000 && away < 0x100000 && o->step.z > -0x100000 && o->step.z < 0x100000) {
                o->end = (o->end + 1) & 1;
            }
        }
        HopperPushRiders(o);
    }
    HopperDraw(o);
}

/*
 * @routine 900BB63C HopperHopHigh
 * WHAT IT DOES: A hopper goes high hops of its three towards the end it makes for.
 * HOW: Turns by at most 0x80 a step. A hop starts at 0x30000 upward and loses 0x8000 a step; after the last it
 *   rests for a time of chance. Near the end it makes for the other one. The original's mistake: along z it tries
 *   the step's own way in place of the way left, so only x counts.
 * Entry: the task. Exit: nothing.
 */
void HopperHopHigh(Hopper *o) {
    HopperHop(o, &hopper_step_high, HOP_HIGH);
}

/*
 * @routine 900BB89C HopperHopLow
 * WHAT IT DOES: A hopper goes low hops of its six towards the end it makes for.
 * HOW: As HopperHopHigh, but a hop starts at 0x20000 upward.
 * Entry: the task. Exit: nothing.
 */
void HopperHopLow(Hopper *o) {
    HopperHop(o, &hopper_step_low, HOP_LOW);
}

/*
 * @routine 900BBAFC HopperEnd
 * WHAT IT DOES: Gives back the memory of a hopper.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void HopperEnd(Hopper *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}

/*
 * @routine 900BBB34 HoppersMake
 * WHAT IT DOES: Makes the six hoppers.
 * HOW: Each is told its number.
 * Entry: nothing. Exit: nothing.
 */
void HoppersMake(void) {
    Hopper *hopper;
    s32 i;

    for (i = 0; i < 6; i++) {
        hopper = TaskStart(HopperStart, 0, 0, 0x32);
        if (hopper != NULL) {
            hopper->which = i;
        }
    }
}
