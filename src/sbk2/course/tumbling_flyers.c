/* Things that fly tumbling across one course and burst where they end or where
 * they meet a rider: single ones that cross it, and pairs that come at each
 * other from two sides, turn off and burst or go on. */
#include "sbk2.h"

/* A model that stands somewhere, as the course's drawing takes it. */
typedef struct Body {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *model;
    /* 0x24 */ void *shapes;    /* the model's file */
    /* 0x28 */ void *pictures;  /* its textures' file */
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;      /* made when it is first drawn in a frame */
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Body; /* 0x3C */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x76];
    /* 0x76 */ u8 paused;
} Race;

typedef struct Flyer {
    /* 0x00 */ Body body;
    /* 0x3C */ Vec3i speed;
    /* 0x48 */ s16 time;     /* frames until its way changes or ends */
    /* 0x4A */ s16 pitch;
    /* 0x4C */ s16 turn;
    /* 0x4E */ u8 way;       /* 0 to 2 cross alone, 3 and on come in pairs */
} Flyer;

typedef struct FlyerMaker {
    /* 0x0 */ s16 wait;
} FlyerMaker;

extern Vec3i tumbling_flyer_places[9];    /* where each way comes by, 120 frames after its start */
extern u16 tumbling_flyer_turns[9];      /* the direction of each way */
extern Vec3i tumbling_flyer_speeds[9];    /* the speed of each way, before it is turned */
extern u16 tumbling_flyer_pitch_steps[9];      /* how each tumbles, pitch and turn */
extern u16 tumbling_flyer_turn_steps[9];

void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Body *body);
void TaskRunStep(void (*update)());
void TaskEnd(void);
s32 TaskRoom();
void BlastBoomMakeForAll(Vec3i *at);
s32 TouchBurst(Vec3i *at, s32 owner, s32 radius);
void TurnX(Xform *m, u16 turn);
void TurnXY(Xform *m, u16 pitch, u16 turn);
void PointTurn(Vec3i *in, Xform *m, Vec3i *out);
u8 RandomNext(void);

void TumblingFlyerCross(Flyer *flyer);
void TumblingFlyerMeet(Flyer *flyer);
void TumblingFlyerBurst(Flyer *flyer);
void TumblingFlyerEnd(Flyer *flyer);
void TumblingFlyerMakerRun(FlyerMaker *maker);

/*
 * @routine 8A0BBF28 TumblingFlyerSetUp
 * WHAT IT DOES: Sets up a flyer at the start of its way.
 * HOW: Turns the way's speed and goes back by 120 steps from the place it shall come by. One alone flies 240 frames, one of a pair 120 until it turns off.
 * Entry: the flyer, its way set. Exit: nothing.
 */
void TumblingFlyerSetUp(Flyer *flyer) {
    Xform unused;
    Xform turn;

    flyer->body.shapes = CourseLoadPlainFile(8);
    flyer->body.pictures = CourseLoadThirdFile(8);
    flyer->body.more_pictures = 0;
    flyer->body.model = CourseThirdRecord(8) + 0x90;
    flyer->body.place.t = tumbling_flyer_places[flyer->way];
    TurnX(&turn, tumbling_flyer_turns[flyer->way]);
    PointTurn(&tumbling_flyer_speeds[flyer->way], &turn, &flyer->speed);
    flyer->body.place.t.x -= flyer->speed.x * 120;
    flyer->body.place.t.y -= flyer->speed.y * 120;
    flyer->body.place.t.z -= flyer->speed.z * 120;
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
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        flyer->body.place.t.x += flyer->speed.x;
        flyer->body.place.t.y += flyer->speed.y;
        flyer->body.place.t.z += flyer->speed.z;
        flyer->time--;
        if (flyer->time == 0) {
            TaskEnd();
            return;
        }
        if (TouchBurst(&flyer->body.place.t, -1, 0x300000) != 0) {
            BlastBoomMakeForAll(&flyer->body.place.t);
            TaskEnd();
        }
        flyer->pitch += tumbling_flyer_pitch_steps[flyer->way];
        flyer->turn += tumbling_flyer_turn_steps[flyer->way];
    }
    TurnXY(&flyer->body.place, flyer->pitch, flyer->turn);
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &flyer->body);
    }
}

/*
 * @routine 8A0BC1AC TumblingFlyerMeet
 * WHAT IT DOES: Flies one of a pair to where the two meet, and decides how it goes on.
 * HOW: At the end of its time ways 3 and 5 turn off and fly on for 120 frames, ways 4 and 6 turn towards each other and burst 10 frames later, 7 and 8 burst at once. A new course begins in the same frame. It pushes riders but does not burst on them here.
 * Entry: the flyer. Exit: nothing.
 */
void TumblingFlyerMeet(Flyer *flyer) {
    Race *race;
    Xform turn;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        if (flyer->time != 0) {
            flyer->body.place.t.x += flyer->speed.x;
            flyer->body.place.t.y += flyer->speed.y;
            flyer->body.place.t.z += flyer->speed.z;
            flyer->time--;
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
                BlastBoomMakeForAll(&flyer->body.place.t);
                TaskEnd();
                break;
            }
        }
        TouchBurst(&flyer->body.place.t, -1, 0x300000);
        flyer->pitch += tumbling_flyer_pitch_steps[flyer->way];
        flyer->turn += tumbling_flyer_turn_steps[flyer->way];
    }
    TurnXY(&flyer->body.place, flyer->pitch, flyer->turn);
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &flyer->body);
    }
}

/*
 * @routine 8A0BC3D0 TumblingFlyerBurst
 * WHAT IT DOES: Flies one of a pair to where it bursts.
 * HOW: It bursts when its time is over or on a rider within 0x300000.
 * Entry: the flyer. Exit: nothing.
 */
void TumblingFlyerBurst(Flyer *flyer) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        flyer->body.place.t.x += flyer->speed.x;
        flyer->body.place.t.y += flyer->speed.y;
        flyer->body.place.t.z += flyer->speed.z;
        flyer->time--;
        if (flyer->time == 0) {
            BlastBoomMakeForAll(&flyer->body.place.t);
            TaskEnd();
        } else if (TouchBurst(&flyer->body.place.t, -1, 0x300000) != 0) {
            BlastBoomMakeForAll(&flyer->body.place.t);
            TaskEnd();
        }
        flyer->pitch += tumbling_flyer_pitch_steps[flyer->way];
        flyer->turn += tumbling_flyer_turn_steps[flyer->way];
    }
    TurnXY(&flyer->body.place, flyer->pitch, flyer->turn);
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &flyer->body);
    }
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
 * HOW: The first round is 240 frames long.
 * Entry: the task. Exit: nothing.
 */
void TumblingFlyerMakerSetUp(FlyerMaker *maker) {
    maker->wait = 240;
    TaskSetStep(TumblingFlyerMakerRun);
}

/*
 * @routine 8A0BC550 TumblingFlyerMakerRun
 * WHAT IT DOES: Sends the flyers, round after round.
 * HOW: 120 frames before the end of a round one flies alone on one of three ways; at the end a pair comes on one of three, if two more tasks can be had. A round is 240 to 271 frames long.
 * Entry: the task. Exit: nothing.
 */
void TumblingFlyerMakerRun(FlyerMaker *maker) {
    Race *race;
    Flyer *flyer;
    u8 pair;
    s32 way;

    race = SceneMemory();
    if (race->paused == 0) {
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
