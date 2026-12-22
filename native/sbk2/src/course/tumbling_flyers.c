/* Things that fly tumbling across one course and burst where they end or where
 * they meet a rider: single ones that cross it, and pairs that come at each
 * other from two sides, turn off and burst or go on. */
#include "course_things.h"

typedef struct Flyer {
    /* 0x00 */ Model body;
    /* 0x3C */ Vec3i speed;
    /* 0x48 */ s16 time;     /* steps until its way changes or ends */
    /* 0x4A */ s16 pitch;
    /* 0x4C */ s16 turn;
    /* 0x4E */ u8 way;       /* 0 to 2 cross alone, 3 and on come in pairs */
} Flyer;
TASK_FITS(Flyer);

typedef struct FlyerMaker {
    /* 0x0 */ s16 wait;
} FlyerMaker;
TASK_FITS(FlyerMaker);

extern Vec3i tumbling_flyer_places[9];    /* where each way comes by, 120 steps after its start */
extern u16 tumbling_flyer_turns[9];      /* the direction of each way */
extern Vec3i tumbling_flyer_speeds[9];    /* the speed of each way, before it is turned */
extern u16 tumbling_flyer_pitch_steps[9];      /* how each tumbles, pitch and turn */
extern u16 tumbling_flyer_turn_steps[9];

/*
 * @routine 8A0BBF28 TumblingFlyerSetUp
 * WHAT IT DOES: Sets up a flyer at the start of its way.
 * HOW: Turns the way's speed and goes back by 120 steps from the place it shall come by. One alone flies 240 steps, one of a pair 120 until it turns off.
 * Entry: the flyer, its way set. Exit: nothing.
 */
void TumblingFlyerSetUp(Flyer *flyer) {
    Xform turn;

    flyer->body.shapes = CourseLoadPlainFile(8);
    flyer->body.pictures = CourseLoadThirdFile(8);
    flyer->body.paint = NULL;
    flyer->body.lists = CourseThirdRecord(8) + 9;
    flyer->body.at.t = tumbling_flyer_places[flyer->way];
    TurnX(&turn, tumbling_flyer_turns[flyer->way]);
    PointTurn(&tumbling_flyer_speeds[flyer->way], &turn, &flyer->speed);
    flyer->body.at.t.x -= flyer->speed.x * 120;
    flyer->body.at.t.y -= flyer->speed.y * 120;
    flyer->body.at.t.z -= flyer->speed.z * 120;
    TaskSetEnd(TumblingFlyerEnd);
    if (flyer->way < 3) {
        flyer->time = 240;
        TaskSetStep(TumblingFlyerCross);
    } else {
        flyer->time = 120;
        TaskSetStep(TumblingFlyerMeet);
    }
}

/*
 * @routine 8A0BC084 TumblingFlyerCross
 * WHAT IT DOES: Flies a flyer to the end of its way.
 * HOW: It vanishes when its time is over and bursts on a rider within 0x300000.
 * Entry: the flyer. Exit: nothing.
 */
void TumblingFlyerCross(Flyer *flyer) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        PlaceMove(&flyer->body.at.t, &flyer->speed);
        if (TickLast()) {
            flyer->time--;
        }
        if (flyer->time == 0) {
            TaskEnd();
            return;
        }
        if (TouchBurst(&flyer->body.at.t, -1, 0x300000) != 0) {
            BlastBoomMakeForAll(&flyer->body.at.t);
            TaskEnd();
        }
        flyer->pitch += TickPart((s16)tumbling_flyer_pitch_steps[flyer->way]);
        flyer->turn += TickPart((s16)tumbling_flyer_turn_steps[flyer->way]);
    }
    TurnXY(&flyer->body.at, flyer->pitch, flyer->turn);
    SeenModelShowAll(&flyer->body);
}

/*
 * @routine 8A0BC1AC TumblingFlyerMeet
 * WHAT IT DOES: Flies one of a pair to where the two meet, and decides how it goes on.
 * HOW: At the end of its time ways 3 and 5 turn off and fly on for 120 steps, ways 4 and 6 turn towards each other and burst 10 steps later, 7 and 8 burst at once. A new course begins in the same step. It pushes riders but does not burst on them here.
 * Entry: the flyer. Exit: nothing.
 */
void TumblingFlyerMeet(Flyer *flyer) {
    Race *race;
    Xform turn;

    race = SceneMemory();
    if (race->paused == 0) {
        if (flyer->time != 0) {
            PlaceMove(&flyer->body.at.t, &flyer->speed);
            if (TickLast()) {
                flyer->time--;
            }
        } else {
            switch (flyer->way) {
            case 3:
                TurnX(&turn, 0xF300);
                PointTurn(&tumbling_flyer_speeds[flyer->way], &turn, &flyer->speed);
                flyer->time = 120;
                TaskRunStep(TumblingFlyerCross);
                break;
            case 4:
                TurnX(&turn, 0xE00);
                PointTurn(&tumbling_flyer_speeds[flyer->way], &turn, &flyer->speed);
                flyer->time = 10;
                TaskRunStep(TumblingFlyerBurst);
                break;
            case 5:
                TurnX(&turn, 0xFC00);
                PointTurn(&tumbling_flyer_speeds[flyer->way], &turn, &flyer->speed);
                flyer->time = 120;
                TaskRunStep(TumblingFlyerCross);
                break;
            case 6:
                TurnX(&turn, 0);
                PointTurn(&tumbling_flyer_speeds[flyer->way], &turn, &flyer->speed);
                flyer->time = 10;
                TaskRunStep(TumblingFlyerBurst);
                break;
            case 7:
            case 8:
                BlastBoomMakeForAll(&flyer->body.at.t);
                TaskEnd();
                break;
            }
        }
        TouchBurst(&flyer->body.at.t, -1, 0x300000);
        flyer->pitch += TickPart((s16)tumbling_flyer_pitch_steps[flyer->way]);
        flyer->turn += TickPart((s16)tumbling_flyer_turn_steps[flyer->way]);
    }
    TurnXY(&flyer->body.at, flyer->pitch, flyer->turn);
    SeenModelShowAll(&flyer->body);
}

/*
 * @routine 8A0BC3D0 TumblingFlyerBurst
 * WHAT IT DOES: Flies one of a pair to where it bursts.
 * HOW: It bursts when its time is over or on a rider within 0x300000.
 * Entry: the flyer. Exit: nothing.
 */
void TumblingFlyerBurst(Flyer *flyer) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        PlaceMove(&flyer->body.at.t, &flyer->speed);
        if (TickLast()) {
            flyer->time--;
        }
        if (flyer->time == 0) {
            BlastBoomMakeForAll(&flyer->body.at.t);
            TaskEnd();
        } else if (TouchBurst(&flyer->body.at.t, -1, 0x300000) != 0) {
            BlastBoomMakeForAll(&flyer->body.at.t);
            TaskEnd();
        }
        flyer->pitch += TickPart((s16)tumbling_flyer_pitch_steps[flyer->way]);
        flyer->turn += TickPart((s16)tumbling_flyer_turn_steps[flyer->way]);
    }
    TurnXY(&flyer->body.at, flyer->pitch, flyer->turn);
    SeenModelShowAll(&flyer->body);
}

/*
 * @routine 8A0BC4F0 TumblingFlyerEnd
 * WHAT IT DOES: Ends a flyer.
 * HOW: Gives the model's two files back.
 * Entry: the task. Exit: nothing.
 */
void TumblingFlyerEnd(Flyer *flyer) {
    flyer->body.shapes = BlockFree(flyer->body.shapes);
    flyer->body.pictures = BlockFree(flyer->body.pictures);
}

/*
 * @routine 8A0BC528 TumblingFlyerMakerSetUp
 * WHAT IT DOES: Sets up the task that sends the flyers.
 * HOW: The first round is 240 steps long.
 * Entry: the task. Exit: nothing.
 */
void TumblingFlyerMakerSetUp(FlyerMaker *maker) {
    maker->wait = 240;
    TaskSetStep(TumblingFlyerMakerRun);
}

/*
 * @routine 8A0BC550 TumblingFlyerMakerRun
 * WHAT IT DOES: Sends the flyers, round after round.
 * HOW: 120 steps before the end of a round one flies alone on one of three ways; at the end a pair comes on one of three, if two more tasks can be had. A round is 240 to 271 steps long.
 * Entry: the task. Exit: nothing.
 */
void TumblingFlyerMakerRun(FlyerMaker *maker) {
    Race *race;
    Flyer *flyer;
    u8 pair;
    s32 way;

    race = SceneMemory();
    if (race->paused == 0 && TickLast()) {
        maker->wait--;
        if (maker->wait == 120) {
            flyer = TaskStart(TumblingFlyerSetUp, 0, 0, 0xC8);
            if (flyer != NULL) {
                flyer->way = RandomNext() % 3;
            }
        }
        if (maker->wait == 0) {
            if (TaskRoom(0) >= 2) {
                pair = RandomNext() % 3;
                way = pair * 2 + 3;
                flyer = TaskStart(TumblingFlyerSetUp, 0, 0, 0xC8);
                if (flyer != NULL) {
                    flyer->way = way;
                }
                flyer = TaskStart(TumblingFlyerSetUp, 0, 0, 0xC8);
                if (flyer != NULL) {
                    flyer->way = pair * 2 + 4;
                }
            }
            maker->wait = (RandomNext() & 0x1F) + 240;
        }
    }
}
