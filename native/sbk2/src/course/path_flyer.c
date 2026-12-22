/* A thing that flies along course 10 on one of three paths, over and
 * over, and knocks down the riders it meets. */
#include "course_things.h"

typedef struct PathPoint {
    /* 0x0 */ u8 last;
    /* 0x4 */ Vec3i at;
} PathPoint; /* 0x10 */

typedef struct Flyer {
    /* 0x00 */ Model model;
    /* 0x3C */ Xform flight;      /* where it goes, without its rolling */
    /* 0x5C */ const PathPoint *path;
    /* 0x64 */ s16 pitch;
    /* 0x66 */ s16 heading;
    /* 0x68 */ s16 roll;
    /* 0x6A */ s16 point;         /* the one it makes for */
    s16 dip;                   /* how much the pitch changes in this step, */
    s16 turning;               /* and the heading, */
    Vec3i step;                /* and its way in it */
} Flyer;
TASK_FITS(Flyer);

typedef struct FlyerMaker {
    s16 wait;
    s16 path;
} FlyerMaker;
TASK_FITS(FlyerMaker);

extern PathPoint flyer_path_first[];
extern PathPoint flyer_path_second[];
extern PathPoint flyer_path_third[];
extern Vec3i flyer_step;          /* its way in one step */

/*
 * @routine 8D0BB2B0 PathFlyerStart
 * WHAT IT DOES: Starts a flyer at the first point of its path.
 * HOW: Loads the model and turns it to the second point.
 * Entry: the task, its path filled in. Exit: nothing.
 */
void PathFlyerStart(Flyer *o) {
    Race *race;

    race = SceneMemory();
    o->model.lists = CourseThirdRecord(race->course) + 9;
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.paint = NULL;
    o->point = 0;
    o->flight.t = o->path[o->point].at;
    o->point++;
    o->pitch = 0;
    o->heading = DirectionBetween(o->path[o->point].at.x, o->path[o->point].at.z, o->flight.t.x, o->flight.t.z) & 0x1FFF;
    TurnY(&o->model.at, o->heading);
    TurnXY(&o->flight, o->pitch, o->heading);
    TaskSetEnd(PathFlyerEnd);
    TaskSetStep(PathFlyerFly);
}

/* A turn the short way round, at most 0x40 to either side. */
static s16 TurnAtMost(s16 turn) {
    turn &= 0x1FFF;
    if (turn >= 0x1000) {
        turn |= 0xE000;
    }
    if (turn > 0x40) {
        turn = 0x40;
    }
    if (turn < -0x40) {
        turn = -0x40;
    }
    return turn;
}

/*
 * @routine 8D0BB3A0 PathFlyerFly
 * WHAT IT DOES: Flies along the path and knocks down the riders it meets.
 * HOW: Turns by at most 0x40 a step in each direction to the next point and goes on to the one after it when it is
 *   within 0x60000. It is drawn 0x280000 above its path, rolling as it goes. It ends at the last point.
 * Entry: the task. Exit: nothing.
 */
void PathFlyerFly(Flyer *o) {
    const PathPoint *point;
    Xform ahead;
    Vec3i own;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        point = &o->path[o->point];
        if (TickWhole()) {
            PointSeenFrom(&point->at, &o->flight, &own);
            o->turning = TurnAtMost(DirectionOfLine(-own.x, -own.z));
            o->dip = TurnAtMost(DirectionOfLine(own.y, -LengthFlat(own.x, own.z)));
            TurnXY(&ahead, (o->pitch + o->dip) & 0x1FFF, (o->heading + o->turning) & 0x1FFF);
            PointTurn(&flyer_step, &ahead, &o->step);
        }
        o->heading = (o->heading + TickPart(o->turning)) & 0x1FFF;
        o->pitch = (o->pitch + TickPart(o->dip)) & 0x1FFF;
        o->roll += TickPart(0x100);
        TurnXY(&o->model.at, o->roll, o->heading);
        TurnXY(&o->flight, o->pitch, o->heading);
        PlaceMove(&o->flight.t, &o->step);
        if (TickLast() && LengthOfLine(o->flight.t.x - point->at.x, o->flight.t.y - point->at.y, o->flight.t.z - point->at.z) <= 0x60000) {
            if (point->last != 0) {
                TaskEnd();
                return;
            }
            o->point++;
        }
    }
    o->model.at.t = o->flight.t;
    o->model.at.t.y += 0x280000;
    if (race->paused == 0) {
        for (i = 0; i < race->rider_count; i++) {
            if (TouchTestRider(&race->riders[i], &o->model.at.t, 0x280000) != 0) {
                HitAskByBoss(&race->riders[i]);
            }
        }
    }
    SeenModelShowAll(&o->model);
}

/*
 * @routine 8D0BB650 PathFlyerEnd
 * WHAT IT DOES: Gives back the memory of a flyer.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void PathFlyerEnd(Flyer *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}

/*
 * @routine 8D0BB688 PathFlyerMakerStart
 * WHAT IT DOES: Starts the task that makes the flyers.
 * HOW: The first comes after 120 steps, on the first path.
 * Entry: the task. Exit: nothing.
 */
void PathFlyerMakerStart(FlyerMaker *o) {
    o->wait = 120;
    o->path = 0;
    TaskSetStep(PathFlyerMakerRun);
}

/*
 * @routine 8D0BB6B4 PathFlyerMakerRun
 * WHAT IT DOES: Makes a flyer every 120 steps.
 * HOW: The three paths take turns.
 * Entry: the task. Exit: nothing.
 */
void PathFlyerMakerRun(FlyerMaker *o) {
    Race *race;
    Flyer *flyer;

    race = SceneMemory();
    if (race->paused == 0 && TickLast()) {
        if (o->wait == 0) {
            flyer = TaskStart(PathFlyerStart, 0, 0, 0xD3);
            if (flyer != NULL) {
                switch (o->path) {
                case 0:
                    flyer->path = flyer_path_first;
                    break;
                case 1:
                    flyer->path = flyer_path_second;
                    break;
                case 2:
                    flyer->path = flyer_path_third;
                    break;
                }
                o->path++;
                if (o->path >= 3) {
                    o->path = 0;
                }
            }
            o->wait = 120;
        } else {
            o->wait--;
        }
    }
}
