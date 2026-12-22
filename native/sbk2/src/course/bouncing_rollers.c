/* The things that hop across the slope of one course and push riders over. They
 * come one after another on four ways, some with high hops, some with low
 * and quick ones. */
#include "course_things.h"

/* A way across the slope. */
typedef struct Way {
    /* 0x00 */ s32 cell;           /* the ground cell it starts on */
    /* 0x04 */ FloorSpot ends[2];
} Way; /* 0x14 */

typedef struct Roller {
    /* 0x00 */ Model body;
    /* 0x3C */ Vec3i at;       /* on the ground */
    /* 0x48 */ s32 hop;        /* how high above it */
    /* 0x4C */ s32 hop_speed;
    /* 0x50 */ s16 way;
    /* 0x52 */ s16 end;        /* the end it goes to */
    /* 0x54 */ s16 turn;
    /* 0x56 */ u16 cell;
    s16 turning;               /* how much it turns in this step, */
    Vec3i step;                /* and its way in it */
} Roller;
TASK_FITS(Roller);

typedef struct RollerMaker {
    /* 0x0 */ s16 way;
    /* 0x2 */ s16 wait;
} RollerMaker;
TASK_FITS(RollerMaker);

enum { HOP_HIGH = 0x40000, HOP_LOW = 0x18000 };

extern Way roller_ways[4];
extern Vec3i roller_step_high;    /* a step straight on, for the high hops */
extern Vec3i roller_step_low;    /* the faster one, for the low hops */

/*
 * @routine 870BB2B0 RollerDraw
 * WHAT IT DOES: Draws a roller in the four views.
 * HOW: Its place is the ground's with the hop on top.
 * Entry: the roller. Exit: nothing.
 */
void RollerDraw(Roller *roller) {
    TurnY(&roller->body.at, roller->turn);
    roller->body.at.t = roller->at;
    roller->body.at.t.y += roller->hop;
    SeenModelShowAll(&roller->body);
}

/*
 * @routine 870BB320 RollerHitRiders
 * WHAT IT DOES: Lets a roller knock over the riders it touches.
 * HOW: Tries a ball of radius 0x1C0000 whose middle is as high. The place of the hit is meant to lie half way between the two, but all three parts are reckoned from the ball's x.
 * Entry: the roller. Exit: nothing.
 */
void RollerHitRiders(Roller *roller) {
    Race *race;
    Vec3i middle;
    Vec3i hit;
    Player *rider;
    s32 i;

    race = SceneMemory();
    middle = roller->at;
    middle.y += roller->hop + 0x1C0000;
    for (i = 0; i < race->rider_count; i++) {
        rider = &race->riders[i];
        if (TouchPushByBall(&middle, 0x1C0000, rider) != 0) {
            hit.x = (rider->place.x + rider->body_middle.x - middle.x) / 2 + middle.x;
            hit.y = (rider->place.y + rider->body_middle.y - middle.x) / 2 + middle.y;
            hit.z = (rider->place.z + rider->body_middle.z - middle.x) / 2 + middle.z;
            HitAskHardPush(rider, &hit);
        }
    }
}

/*
 * @routine 870BB454 RollerSetUp
 * WHAT IT DOES: Sets up a roller at the start of its way.
 * HOW: Seven of ten hop high, the others low and fast.
 * Entry: the roller, its way set. Exit: nothing.
 */
void RollerSetUp(Roller *roller) {
    Race *race;
    const Way *way;

    race = SceneMemory();
    way = &roller_ways[roller->way];
    roller->body.lists = CourseThirdRecord(race->course) + 9;
    roller->body.shapes = CourseLoadPlainFile(race->course);
    roller->body.pictures = CourseLoadThirdFile(race->course);
    roller->body.paint = NULL;
    roller->end = 1;
    roller->cell = way->cell;
    roller->at.x = way->ends[0].x;
    roller->at.z = way->ends[0].z;
    roller->at.y = GroundFloorHeight(&race->ground, roller->cell, &roller->at);
    roller->turn = DirectionBetween(way->ends[1].x, way->ends[1].z, roller->at.x, roller->at.z);
    roller->hop = 0;
    TaskSetEnd(RollerEnd);
    if (RandomNext() < 0xB3) {
        roller->hop_speed = HOP_HIGH;
        TaskSetStep(RollerRunHigh);
    } else {
        roller->hop_speed = HOP_LOW;
        TaskSetStep(RollerRunLow);
    }
}

/* What both kinds do: turn and step along the way, hop, and end where it ends. The turn and the way of a step are
 * reckoned at its start and gone by parts. */
static void RollerRun(Roller *roller, const Vec3i *forward, s32 hop_speed) {
    Race *race;
    const FloorSpot *end;
    s32 away;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        end = &roller_ways[roller->way].ends[roller->end];
        if (TickWhole()) {
            turn = DirectionBetween(end->x, end->z, roller->at.x, roller->at.z);
            turn = (turn - roller->turn) & 0x1FFF;
            if (turn > 0x1000) {
                turn |= 0xE000;
            }
            if (turn > 0x80) {
                turn = 0x80;
            }
            if (turn < -0x80) {
                turn = -0x80;
            }
            roller->turning = turn;
            PointTurnY(forward, roller->turn + turn, &roller->step);
        }
        roller->turn += TickPart(roller->turning);
        roller->at.x += TickPart(roller->step.x);
        roller->at.z += TickPart(roller->step.z);
        roller->cell = GroundCellFind(&race->ground, roller->cell, &roller->at);
        roller->at.y = GroundFloorHeight(&race->ground, roller->cell, &roller->at);
        roller->hop += TickPart(roller->hop_speed);
        if (TickLast()) {
            roller->hop_speed -= 0x8000;
            if (roller->hop == 0) {
                roller->hop_speed = hop_speed;
            }
            away = end->x - roller->at.x;
            if (away > -0x100000 && away < 0x100000 && roller->step.z > -0x100000 && roller->step.z < 0x100000) {
                TaskEnd();
            }
        }
        RollerHitRiders(roller);
    }
    RollerDraw(roller);
}

/*
 * @routine 870BB5BC RollerRunHigh
 * WHAT IT DOES: Rolls a roller with high hops across the course.
 * HOW: Turns at most 0x80 a step to the end of its way, goes along the way it looks, and follows the ground with a hop on top that starts anew when it is down. It ends within 16 units of the end on x; on z the original tries the step's own way by mistake, which is always small.
 * Entry: the task. Exit: nothing.
 */
void RollerRunHigh(Roller *roller) {
    RollerRun(roller, &roller_step_high, HOP_HIGH);
}

/*
 * @routine 870BB7D4 RollerRunLow
 * WHAT IT DOES: Rolls a roller with low hops, twice as fast, across the course.
 * HOW: As RollerRunHigh, with a longer step and a smaller hop.
 * Entry: the task. Exit: nothing.
 */
void RollerRunLow(Roller *roller) {
    RollerRun(roller, &roller_step_low, HOP_LOW);
}

/*
 * @routine 870BB9F0 RollerEnd
 * WHAT IT DOES: Ends a roller.
 * HOW: Gives the model's two files back.
 * Entry: the task. Exit: nothing.
 */
void RollerEnd(Roller *roller) {
    roller->body.shapes = BlockFree(roller->body.shapes);
    roller->body.pictures = BlockFree(roller->body.pictures);
}

/*
 * @routine 870BBA28 RollerMakerSetUp
 * WHAT IT DOES: Sets up the task that sends the rollers.
 * HOW: The first comes on the first way after 20 steps.
 * Entry: the task. Exit: nothing.
 */
void RollerMakerSetUp(RollerMaker *maker) {
    maker->way = 0;
    maker->wait = 20;
    TaskSetStep(RollerMakerRun);
}

/*
 * @routine 870BBA54 RollerMakerRun
 * WHAT IT DOES: Sends the rollers, one after another.
 * HOW: The four ways take turns, 20 to 35 steps apart. It counts in a step's last tick, so that a roller moves from
 *   the start of the next one.
 * Entry: the task. Exit: nothing.
 */
void RollerMakerRun(RollerMaker *maker) {
    Race *race;
    Roller *roller;

    race = SceneMemory();
    if (race->paused == 0 && TickLast()) {
        if (maker->wait == 0) {
            roller = TaskStart(RollerSetUp, 0, 0, 0x32);
            if (roller != NULL) {
                roller->way = maker->way;
            }
            maker->way++;
            if (maker->way == 4) {
                maker->way = 0;
            }
            maker->wait = (RandomNext() & 0xF) + 20;
        } else {
            maker->wait--;
        }
    }
}
