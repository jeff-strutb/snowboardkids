/* The six shots a rider can hold that seek the rider ahead: they fly over the
 * snow, turn a little more with every frame, and do something of their own to
 * the one they meet. A rider who is guarded sends them back. */
#include "sbk2.h"

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ s32 ground[5]; /* the course's ground */
    /* 0x44 */ void *shot_model;
    /* 0x48 */ Vec3i *spots;  /* places on riders and course things */
    /* 0x4C */ u8 pad4C[0x2A];
    /* 0x76 */ u8 paused;
} Race;

/* A shot on its way. */
typedef struct Shot {
    /* 0x00 */ void *model;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ u8 picture[0x10];
    /* 0x20 */ void *sheet;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ Vec3i pull;
    /* 0x3C */ s32 length;    /* how long its speed is kept */
    /* 0x40 */ u16 cell;      /* the ground cell it is over */
    /* 0x42 */ s16 owner;     /* the rider it does not hit, -1 for none */
    /* 0x44 */ s16 way;
    /* 0x46 */ s16 turn_limit;
    /* 0x48 */ s16 life;
    /* 0x4A */ s16 side;
    /* 0x4C */ s16 thrower;   /* who shouts when it hits */
    /* 0x4E */ s8 ended;
} Shot; /* 0x50 */

#define RIDER_XFORM(rider, offset) ((Xform *)((u8 *)(rider) + (offset)))

#define PRICE 100           /* coins that fall out of a rider, up to three times */
#define SHOT_WIDTH 0x80000  /* against walls and riders */
#define SHOT_HEIGHT 0x100000 /* it never comes nearer to the ground */
#define GRAVITY 0x40000
#define SLOWEST 0x20000     /* the least it goes along the ground */

enum { IS_GUARDED = 0x1000 }; /* in rider_flags: a shot turns round when it meets him */
enum { SOUND_THROWN = 0x10, SOUND_SENT_BACK = 0x20 };
void BlastBoomMakeForAll(Vec3i *at);
void DroppedCoinMake(Vec3i *at, u16 cell, Vec3i *speed);
void ShotEndPuffMake(Vec3i *at);
Shot *TargetShotThrow(s32 owner);
void HitAskByScatterShot(Player *rider);
void HitAskByShotSecond(Player *rider);
void HitAskByCommonShot(Player *rider);
void HitAskByShotFourth(Player *rider);
void HitAskByShotFifth(Player *rider);
void HitAskThrown(Player *rider, Vec3i *push);
void PurseAddCoins(Player *rider, s32 coins);
void VoiceShotHit(Player *rider);
Player *TouchFindHit(Vec3i *at, s32 owner, s32 radius);
s16 TouchAimAtNearest(Vec3i *at, s16 way, s32 owner, s32 reach, s32 speed);
Player *TouchFindHitAndWay(Vec3i *at, s32 owner, s32 radius, Vec3i *push);
s32 LengthFlat(s32 x, s32 z);
s32 LengthOfLine(s32 x, s32 y, s32 z);
s32 DirectionOfLine(s32 x, s32 z);
Shot *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *EffectPicturesLoad(void);
void WorldPictureSetFrame();
void WorldPictureShow();
void ShotTrailMake(Vec3i *at, Vec3i *speed, s32 picture);
void SoundAt(Vec3i *at, s32 sound);
u16 GroundCellFind(void *ground, u16 cell, Vec3i *at);
s32 GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
void PointTurnY(Vec3i *from, s16 angle, Vec3i *to);
void PointThroughXform(Vec3i *point, Xform *turn, Vec3i *to);

void SlidingShotSetUp(Shot *shot);
void SlidingShotTryHit(Shot *shot);
void SlidingShotLaunch(Shot *shot);
void SlidingShotFly(Shot *shot);
void SeekingShotEnd(Shot *shot);
void ParachuteShotSetUp(Shot *shot);
void ParachuteShotTryHit(Shot *shot);
void ParachuteShotLaunch(Shot *shot);
void ParachuteShotFly(Shot *shot);
void HoldingShotSetUp(Shot *shot);
void HoldingShotTryHit(Shot *shot);
void HoldingShotLaunch(Shot *shot);
void HoldingShotFly(Shot *shot);
void WrappingShotSetUp(Shot *shot);
void WrappingShotTryHit(Shot *shot);
void WrappingShotLaunch(Shot *shot);
void WrappingShotFly(Shot *shot);
void WrappingShotEnd(Shot *shot);
void BurstingShotSetUp(Shot *shot);
void BurstingShotTryHit(Shot *shot);
void BurstingShotLaunch(Shot *shot);
void BurstingShotFly(Shot *shot);
void LiftingShotSetUp(Shot *shot);
void LiftingShotTryHit(Shot *shot);
void LiftingShotLaunch(Shot *shot);
void LiftingShotFly(Shot *shot);

/*
 * @routine 80051C80 ShotSpeedSetLength
 * WHAT IT DOES: Gives a speed a set length.
 * HOW: A speed that hardly goes along the ground is first made to: its two level parts are stretched to 0x20000, and one that has none goes along z.
 * Entry: the speed, the length. Exit: nothing.
 */
void ShotSpeedSetLength(Vec3i *speed, s32 wanted) {
    s32 length;

    length = LengthFlat(speed->x, speed->z);
    if (length < SLOWEST) {
        if (length != 0) {
            speed->x = (s64)speed->x * SLOWEST / length;
            speed->z = (s64)speed->z * SLOWEST / length;
        } else {
            speed->z = SLOWEST;
        }
    }
    length = LengthOfLine(speed->x, speed->y, speed->z);
    if (length != 0) {
        speed->x = (s64)speed->x * wanted / length;
        speed->y = (s64)speed->y * wanted / length;
        speed->z = (s64)speed->z * wanted / length;
    }
}

/*
 * @routine 80051DEC SlidingShotInit
 * WHAT IT DOES: Starts the sliding shot.
 * HOW: Notes who threw it and loads the sheet.
 * Entry: the shot, its owner already set. Exit: nothing.
 */
void SlidingShotInit(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(SlidingShotSetUp);
}

/*
 * @routine 80051E34 SlidingShotSetUp
 * WHAT IT DOES: Sets the sliding shot up a frame after it was made.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void SlidingShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 2);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    TaskRunStep(SlidingShotLaunch);
}

/*
 * @routine 80051E90 SlidingShotTryHit
 * WHAT IT DOES: Looks whether the sliding shot has met a rider, who then slides and loses up to 300 coins.
 * HOW: Three times 100 coins fall out of him while he has as many. One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void SlidingShotTryHit(Shot *shot) {
    Race *race;
    Player *rider;
    s32 i;

    race = SceneMemory();
    rider = TouchFindHit(&shot->at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByScatterShot(rider);
            for (i = 0; i < 3; i++) {
                if (rider->coins >= PRICE) {
                    DroppedCoinMake((Vec3i *)&rider->place_x, rider->ground_cell, (Vec3i *)&rider->speed_x);
                    PurseAddCoins(rider, -PRICE);
                }
            }
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
            shot->ended++;
        } else {
            shot->owner = rider->rider_number;
            shot->thrower = rider->rider_number;
            shot->speed.x = -shot->speed.x;
            shot->speed.y = -shot->speed.y;
            shot->speed.z = -shot->speed.z;
            ShotEndPuffMake(&shot->at);
            SoundAt(&shot->at, SOUND_SENT_BACK);
        }
    }
}

/*
 * @routine 80051FC4 SlidingShotLaunch
 * WHAT IT DOES: Lets the sliding shot go.
 * HOW: Two points that turn with its thrower give its place and its way. It lives 240 frames, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void SlidingShotLaunch(Shot *shot) {
    Race *race;
    s32 i;

    race = SceneMemory();
    PointThroughXform(&race->spots[0], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->at);
    PointThroughXform(&race->spots[1], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->speed);
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    shot->life = 240;
    SoundAt(&shot->at, SOUND_THROWN);
    TaskSetStep(SlidingShotFly);
    SlidingShotTryHit(shot);
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0x11);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80052128 SlidingShotFly
 * WHAT IT DOES: Flies the sliding shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void SlidingShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i turned;
    Vec3i unused1;
    Vec3i unused2;
    Race *race;
    s32 floor;
    s32 i;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 2);
        shot->speed.y -= GRAVITY;
        ShotSpeedSetLength(&shot->speed, 0x1C0000);
        before = shot->at;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, SHOT_WIDTH, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            shot->ended++;
        }
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, SHOT_HEIGHT) + SHOT_HEIGHT;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.x = shot->at.x - before.x;
        shot->speed.y = shot->at.y - before.y;
        shot->speed.z = shot->at.z - before.z;
        SlidingShotTryHit(shot);
        turn = TouchAimAtNearest(&shot->at, DirectionOfLine(shot->speed.x, shot->speed.z), shot->owner, 0x3C00000, 0x1C0000);
        if (turn != 0) {
            turn &= 0x1FFF;
            if (turn > 0x1000) {
                turn |= 0xE000;
            }
            if (turn > shot->turn_limit) {
                turn = shot->turn_limit;
            }
            if (turn < -shot->turn_limit) {
                turn = -shot->turn_limit;
            }
            turned = shot->speed;
            PointTurnY(&turned, turn, &shot->speed);
        }
        if (shot->turn_limit < 0x2C) {
            shot->turn_limit += 5;
        }
    }
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0x11);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 800523EC SeekingShotEnd
 * WHAT IT DOES: Ends a shot.
 * HOW: Gives its sheet back. Most of the shots share it.
 * Entry: the shot. Exit: nothing.
 */
void SeekingShotEnd(Shot *shot) {
    shot->sheet = BlockFree(shot->sheet);
}

/*
 * @routine 80052418 SlidingShotThrow
 * WHAT IT DOES: Throws the sliding shot.
 * HOW: Makes its task from the thrower's own budget.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *SlidingShotThrow(s32 owner) {
    Shot *shot;

    shot = TaskStart(SlidingShotInit, owner + 4, 0, 0x6E);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}

/*
 * @routine 8005245C ParachuteShotInit
 * WHAT IT DOES: Starts the parachute shot.
 * HOW: Notes who threw it and loads the sheet.
 * Entry: the shot, its owner already set. Exit: nothing.
 */
void ParachuteShotInit(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(ParachuteShotSetUp);
}

/*
 * @routine 800524A4 ParachuteShotSetUp
 * WHAT IT DOES: Sets the parachute shot up a frame after it was made.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void ParachuteShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 3);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    TaskRunStep(ParachuteShotLaunch);
}

/*
 * @routine 80052500 ParachuteShotTryHit
 * WHAT IT DOES: Looks whether the parachute shot has met a rider, who then is stopped by a parachute.
 * HOW: One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void ParachuteShotTryHit(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = TouchFindHit(&shot->at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByShotSecond(rider);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        } else {
            shot->owner = rider->rider_number;
            shot->thrower = rider->rider_number;
            shot->speed.x = -shot->speed.x;
            shot->speed.y = -shot->speed.y;
            shot->speed.z = -shot->speed.z;
            ShotEndPuffMake(&shot->at);
            SoundAt(&shot->at, SOUND_SENT_BACK);
        }
    }
}

/*
 * @routine 800525F4 ParachuteShotLaunch
 * WHAT IT DOES: Lets the parachute shot go.
 * HOW: Two points that turn with its thrower give its place and its way. It lives 240 frames, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void ParachuteShotLaunch(Shot *shot) {
    Race *race;
    s32 i;

    race = SceneMemory();
    PointThroughXform(&race->spots[0], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->at);
    PointThroughXform(&race->spots[1], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->speed);
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    shot->life = 240;
    SoundAt(&shot->at, SOUND_THROWN);
    TaskSetStep(ParachuteShotFly);
    ParachuteShotTryHit(shot);
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80052758 ParachuteShotFly
 * WHAT IT DOES: Flies the parachute shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void ParachuteShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i turned;
    Vec3i unused1;
    Vec3i unused2;
    Race *race;
    s32 floor;
    s32 i;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 3);
        shot->speed.y -= GRAVITY;
        ShotSpeedSetLength(&shot->speed, 0x1C8000);
        before = shot->at;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, SHOT_WIDTH, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            shot->ended++;
        }
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, SHOT_HEIGHT) + SHOT_HEIGHT;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.x = shot->at.x - before.x;
        shot->speed.y = shot->at.y - before.y;
        shot->speed.z = shot->at.z - before.z;
        ParachuteShotTryHit(shot);
        turn = TouchAimAtNearest(&shot->at, DirectionOfLine(shot->speed.x, shot->speed.z), shot->owner, 0x3600000, 0x1C8000);
        if (turn != 0) {
            turn &= 0x1FFF;
            if (turn > 0x1000) {
                turn |= 0xE000;
            }
            if (turn > shot->turn_limit) {
                turn = shot->turn_limit;
            }
            if (turn < -shot->turn_limit) {
                turn = -shot->turn_limit;
            }
            turned = shot->speed;
            PointTurnY(&turned, turn, &shot->speed);
        }
        if (shot->turn_limit < 0x20) {
            shot->turn_limit += 4;
        }
    }
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80052A24 ParachuteShotThrow
 * WHAT IT DOES: Throws the parachute shot.
 * HOW: Makes its task from the thrower's own budget.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *ParachuteShotThrow(s32 owner) {
    Shot *shot;

    shot = TaskStart(ParachuteShotInit, owner + 4, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}

/*
 * @routine 80052A68 HoldingShotInit
 * WHAT IT DOES: Starts the holding shot.
 * HOW: Notes who threw it and loads the sheet.
 * Entry: the shot, its owner already set. Exit: nothing.
 */
void HoldingShotInit(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(HoldingShotSetUp);
}

/*
 * @routine 80052AB0 HoldingShotSetUp
 * WHAT IT DOES: Sets the holding shot up a frame after it was made.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void HoldingShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 4);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    TaskRunStep(HoldingShotLaunch);
}

/*
 * @routine 80052B0C HoldingShotTryHit
 * WHAT IT DOES: Looks whether the holding shot has met a rider, who then is held where he is.
 * HOW: One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void HoldingShotTryHit(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = TouchFindHit(&shot->at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByCommonShot(rider);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        } else {
            shot->owner = rider->rider_number;
            shot->thrower = rider->rider_number;
            shot->speed.x = -shot->speed.x;
            shot->speed.y = -shot->speed.y;
            shot->speed.z = -shot->speed.z;
            ShotEndPuffMake(&shot->at);
            SoundAt(&shot->at, SOUND_SENT_BACK);
        }
    }
}

/*
 * @routine 80052C00 HoldingShotLaunch
 * WHAT IT DOES: Lets the holding shot go.
 * HOW: Two points that turn with its thrower give its place and its way; one of the bosses has two of his own. It lives 240 frames, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void HoldingShotLaunch(Shot *shot) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->riders[shot->owner].boss == 0) {
        PointThroughXform(&race->spots[0], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->at);
        PointThroughXform(&race->spots[1], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->speed);
    } else {
        PointThroughXform(&race->spots[8], RIDER_XFORM(&race->riders[shot->owner], 0x74), &shot->at);
        PointThroughXform(&race->spots[9], RIDER_XFORM(&race->riders[shot->owner], 0x74), &shot->speed);
    }
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    shot->life = 240;
    SoundAt(&shot->at, SOUND_THROWN);
    TaskSetStep(HoldingShotFly);
    HoldingShotTryHit(shot);
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80052DB4 HoldingShotFly
 * WHAT IT DOES: Flies the holding shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void HoldingShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i turned;
    Vec3i unused1;
    Vec3i unused2;
    Race *race;
    s32 floor;
    s32 i;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 4);
        shot->speed.y -= GRAVITY;
        ShotSpeedSetLength(&shot->speed, 0x1D0000);
        before = shot->at;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, SHOT_WIDTH, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            shot->ended++;
        }
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, SHOT_HEIGHT) + SHOT_HEIGHT;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.x = shot->at.x - before.x;
        shot->speed.y = shot->at.y - before.y;
        shot->speed.z = shot->at.z - before.z;
        HoldingShotTryHit(shot);
        turn = TouchAimAtNearest(&shot->at, DirectionOfLine(shot->speed.x, shot->speed.z), shot->owner, 0x3600000, 0x1D0000);
        if (turn != 0) {
            turn &= 0x1FFF;
            if (turn > 0x1000) {
                turn |= 0xE000;
            }
            if (turn > shot->turn_limit) {
                turn = shot->turn_limit;
            }
            if (turn < -shot->turn_limit) {
                turn = -shot->turn_limit;
            }
            turned = shot->speed;
            PointTurnY(&turned, turn, &shot->speed);
        }
        if (shot->turn_limit < 0x20) {
            shot->turn_limit += 4;
        }
    }
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80053078 HoldingShotThrow
 * WHAT IT DOES: Throws the holding shot.
 * HOW: Makes its task from the thrower's own budget.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *HoldingShotThrow(s32 owner) {
    Shot *shot;

    shot = TaskStart(HoldingShotInit, owner + 4, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}

/*
 * @routine 800530BC WrappingShotInit
 * WHAT IT DOES: Starts the wrapping shot.
 * HOW: Notes who threw it and loads the sheet.
 * Entry: the shot, its owner already set. Exit: nothing.
 */
void WrappingShotInit(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(WrappingShotEnd);
    TaskRunStep(WrappingShotSetUp);
}

/*
 * @routine 80053104 WrappingShotSetUp
 * WHAT IT DOES: Sets the wrapping shot up a frame after it was made.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void WrappingShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 5);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    TaskRunStep(WrappingShotLaunch);
}

/*
 * @routine 80053160 WrappingShotTryHit
 * WHAT IT DOES: Looks whether the wrapping shot has met a rider, who then is wrapped up.
 * HOW: One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void WrappingShotTryHit(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = TouchFindHit(&shot->at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByShotFifth(rider);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        } else {
            shot->owner = rider->rider_number;
            shot->thrower = rider->rider_number;
            shot->speed.x = -shot->speed.x;
            shot->speed.y = -shot->speed.y;
            shot->speed.z = -shot->speed.z;
            ShotEndPuffMake(&shot->at);
            SoundAt(&shot->at, SOUND_SENT_BACK);
        }
    }
}

/*
 * @routine 80053254 WrappingShotLaunch
 * WHAT IT DOES: Lets the wrapping shot go.
 * HOW: Two points that turn with its thrower give its place and its way; one of the bosses has two of his own. It lives 240 frames, his only 120, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void WrappingShotLaunch(Shot *shot) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->riders[shot->owner].boss == 0) {
        PointThroughXform(&race->spots[0], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->at);
        PointThroughXform(&race->spots[1], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->speed);
    } else {
        PointThroughXform(&race->spots[8], RIDER_XFORM(&race->riders[shot->owner], 0x74), &shot->at);
        PointThroughXform(&race->spots[9], RIDER_XFORM(&race->riders[shot->owner], 0x74), &shot->speed);
    }
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    shot->life = 240;
    if (race->riders[shot->owner].boss != 0) {
        shot->life = 120;
    }
    SoundAt(&shot->at, SOUND_THROWN);
    TaskSetStep(WrappingShotFly);
    WrappingShotTryHit(shot);
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80053434 WrappingShotFly
 * WHAT IT DOES: Flies the wrapping shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies. At a wall it bounces off, and from then on it can hit its owner too. A boss's shot does not learn to turn. After a bounce the owner is -1, and the original then reads that of the record before the first rider.
 * Entry: the shot. Exit: nothing.
 */
void WrappingShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i turned;
    Vec3i unused1;
    Vec3i unused2;
    Race *race;
    s32 floor;
    s32 way; /* the wall's */
    s32 i;   /* the wall's way for the turn back, then a count */
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 5);
        shot->speed.y -= GRAVITY;
        ShotSpeedSetLength(&shot->speed, 0x1E0000);
        before = shot->at;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, SHOT_WIDTH, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            way = DirectionOfLine(-push.x, -push.z);
            PointTurnY(&shot->speed, -way, &turned);
            i = way;
            if (turned.z < 0) {
                turned.z = -turned.z;
            }
            PointTurnY(&turned, i, &shot->speed);
            shot->owner = -1;
        } else {
            shot->speed.x = shot->at.x - before.x;
            shot->speed.z = shot->at.z - before.z;
        }
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, SHOT_HEIGHT) + SHOT_HEIGHT;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.y = shot->at.y - before.y;
        WrappingShotTryHit(shot);
        turn = TouchAimAtNearest(&shot->at, DirectionOfLine(shot->speed.x, shot->speed.z), shot->owner, 0x1E00000, 0x1E0000);
        if (turn != 0) {
            turn &= 0x1FFF;
            if (turn > 0x1000) {
                turn |= 0xE000;
            }
            if (turn > shot->turn_limit) {
                turn = shot->turn_limit;
            }
            if (turn < -shot->turn_limit) {
                turn = -shot->turn_limit;
            }
            turned = shot->speed;
            PointTurnY(&turned, turn, &shot->speed);
        }
        if (race->riders[shot->owner].boss == 0 && shot->turn_limit < 0x13) {
            shot->turn_limit += 2;
        }
    }
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80053784 WrappingShotEnd
 * WHAT IT DOES: Ends the wrapping shot.
 * HOW: Gives its sheet back.
 * Entry: the shot. Exit: nothing.
 */
void WrappingShotEnd(Shot *shot) {
    shot->sheet = BlockFree(shot->sheet);
}

/*
 * @routine 800537B0 WrappingShotThrow
 * WHAT IT DOES: Throws the wrapping shot.
 * HOW: Makes its task from the thrower's own budget.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *WrappingShotThrow(s32 owner) {
    Shot *shot;

    shot = TaskStart(WrappingShotInit, owner + 4, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}

/*
 * @routine 800537F4 BurstingShotInit
 * WHAT IT DOES: Starts the bursting shot.
 * HOW: Notes who threw it and loads the sheet.
 * Entry: the shot, its owner already set. Exit: nothing.
 */
void BurstingShotInit(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(BurstingShotSetUp);
}

/*
 * @routine 8005383C BurstingShotSetUp
 * WHAT IT DOES: Sets the bursting shot up a frame after it was made.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void BurstingShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 6);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    TaskRunStep(BurstingShotLaunch);
}

/*
 * @routine 80053898 BurstingShotTryHit
 * WHAT IT DOES: Looks whether the bursting shot has met a rider, who is blown away from it.
 * HOW: It reaches half as far again as the others. One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void BurstingShotTryHit(Shot *shot) {
    Vec3i push;
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = TouchFindHitAndWay(&shot->at, shot->owner, 0xC0000, &push);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskThrown(rider, &push);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        } else {
            shot->owner = rider->rider_number;
            shot->thrower = rider->rider_number;
            shot->speed.x = -shot->speed.x;
            shot->speed.y = -shot->speed.y;
            shot->speed.z = -shot->speed.z;
            ShotEndPuffMake(&shot->at);
            SoundAt(&shot->at, SOUND_SENT_BACK);
        }
    }
}

/*
 * @routine 80053990 BurstingShotLaunch
 * WHAT IT DOES: Lets the bursting shot go.
 * HOW: As the others; thrown to the other side it starts from another point and is slower.
 * Entry: the shot. Exit: nothing.
 */
void BurstingShotLaunch(Shot *shot) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (shot->side == 0) {
        PointThroughXform(&race->spots[0], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->at);
        shot->length = 0x1B8000;
    } else {
        PointThroughXform(&race->spots[2], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->at);
        shot->length = 0x1A8000;
    }
    PointThroughXform(&race->spots[1], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->speed);
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    shot->life = 240;
    SoundAt(&shot->at, SOUND_THROWN);
    TaskSetStep(BurstingShotFly);
    BurstingShotTryHit(shot);
    if (shot->ended != 0) {
        BlastBoomMakeForAll(&shot->at);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80053B38 BurstingShotFly
 * WHAT IT DOES: Flies the bursting shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void BurstingShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i turned;
    Vec3i unused1;
    Vec3i unused2;
    Race *race;
    s32 floor;
    s32 i;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 6);
        shot->speed.y -= GRAVITY;
        ShotSpeedSetLength(&shot->speed, shot->length);
        before = shot->at;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, SHOT_WIDTH, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            shot->ended++;
        }
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, SHOT_HEIGHT) + SHOT_HEIGHT;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.x = shot->at.x - before.x;
        shot->speed.y = shot->at.y - before.y;
        shot->speed.z = shot->at.z - before.z;
        BurstingShotTryHit(shot);
        turn = TouchAimAtNearest(&shot->at, DirectionOfLine(shot->speed.x, shot->speed.z), shot->owner, 0x1800000, 0x1B8000);
        if (turn != 0) {
            turn &= 0x1FFF;
            if (turn > 0x1000) {
                turn |= 0xE000;
            }
            if (turn > shot->turn_limit) {
                turn = shot->turn_limit;
            }
            if (turn < -shot->turn_limit) {
                turn = -shot->turn_limit;
            }
            turned = shot->speed;
            PointTurnY(&turned, turn, &shot->speed);
        }
        if (shot->turn_limit < 0x19) {
            shot->turn_limit += 3;
        }
    }
    if (shot->ended != 0) {
        BlastBoomMakeForAll(&shot->at);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80053DF0 BurstingShotThrow
 * WHAT IT DOES: Throws the bursting shot.
 * HOW: Makes its task from the thrower's own budget.
 * Entry: the thrower, the side: 0 ahead. Exit: the shot, or NULL when there is no room.
 */
Shot *BurstingShotThrow(s32 owner, s32 side) {
    Shot *shot;

    shot = TaskStart(BurstingShotInit, owner + 4, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = owner;
        shot->side = side;
    }
    return shot;
}

/*
 * @routine 80053E48 LiftingShotInit
 * WHAT IT DOES: Starts the lifting shot.
 * HOW: Notes who threw it and loads the sheet.
 * Entry: the shot, its owner already set. Exit: nothing.
 */
void LiftingShotInit(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(LiftingShotSetUp);
}

/*
 * @routine 80053E90 LiftingShotSetUp
 * WHAT IT DOES: Sets the lifting shot up a frame after it was made.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void LiftingShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 7);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    TaskRunStep(LiftingShotLaunch);
}

/*
 * @routine 80053EEC LiftingShotTryHit
 * WHAT IT DOES: Looks whether the lifting shot has met a rider, who then is carried up.
 * HOW: One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void LiftingShotTryHit(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = TouchFindHit(&shot->at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByShotFourth(rider);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        } else {
            shot->owner = rider->rider_number;
            shot->thrower = rider->rider_number;
            shot->speed.x = -shot->speed.x;
            shot->speed.y = -shot->speed.y;
            shot->speed.z = -shot->speed.z;
            ShotEndPuffMake(&shot->at);
            SoundAt(&shot->at, SOUND_SENT_BACK);
        }
    }
}

/*
 * @routine 80053FE0 LiftingShotLaunch
 * WHAT IT DOES: Lets the lifting shot go.
 * HOW: Two points that turn with its thrower give its place and its way. It lives 240 frames, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void LiftingShotLaunch(Shot *shot) {
    Race *race;
    s32 i;

    race = SceneMemory();
    PointThroughXform(&race->spots[0], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->at);
    PointThroughXform(&race->spots[1], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->speed);
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    shot->life = 240;
    SoundAt(&shot->at, SOUND_THROWN);
    TaskSetStep(LiftingShotFly);
    LiftingShotTryHit(shot);
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80054144 LiftingShotFly
 * WHAT IT DOES: Flies the lifting shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies. At a wall it bounces off, and from then on it can hit its owner too.
 * Entry: the shot. Exit: nothing.
 */
void LiftingShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i turned;
    Vec3i unused1;
    Vec3i unused2;
    Race *race;
    s32 floor;
    s32 way; /* the wall's */
    s32 i;   /* the wall's way for the turn back, then a count */
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 7);
        shot->speed.y -= GRAVITY;
        ShotSpeedSetLength(&shot->speed, 0x198000);
        before = shot->at;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, SHOT_WIDTH, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            way = DirectionOfLine(-push.x, -push.z);
            PointTurnY(&shot->speed, -way, &turned);
            i = way;
            if (turned.z < 0) {
                turned.z = -turned.z;
            }
            PointTurnY(&turned, i, &shot->speed);
            shot->owner = -1;
        } else {
            shot->speed.x = shot->at.x - before.x;
            shot->speed.z = shot->at.z - before.z;
        }
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, SHOT_HEIGHT) + SHOT_HEIGHT;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.y = shot->at.y - before.y;
        LiftingShotTryHit(shot);
        turn = TouchAimAtNearest(&shot->at, DirectionOfLine(shot->speed.x, shot->speed.z), shot->owner, 0x1200000, 0x198000);
        if (turn != 0) {
            turn &= 0x1FFF;
            if (turn > 0x1000) {
                turn |= 0xE000;
            }
            if (turn > shot->turn_limit) {
                turn = shot->turn_limit;
            }
            if (turn < -shot->turn_limit) {
                turn = -shot->turn_limit;
            }
            turned = shot->speed;
            PointTurnY(&turned, turn, &shot->speed);
        }
        if (shot->turn_limit < 0x19) {
            shot->turn_limit += 3;
        }
    }
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80054470 LiftingShotThrow
 * WHAT IT DOES: Throws the lifting shot.
 * HOW: Makes its task from the thrower's own budget.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *LiftingShotThrow(s32 owner) {
    Shot *shot;

    shot = TaskStart(LiftingShotInit, owner + 4, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}

/*
 * @routine 800544B4 WeaponShotThrow
 * WHAT IT DOES: Throws one of the seven shots.
 * HOW: The seventh is the random shot. Only the bursting shot has a side.
 * Entry: which shot, the thrower, the side. Exit: the shot, or NULL when there is no room or no such shot.
 */
Shot *WeaponShotThrow(s32 which, s32 owner, s32 side) {
    switch (which) {
    case 0:
        return SlidingShotThrow(owner);
    case 1:
        return ParachuteShotThrow(owner);
    case 2:
        return HoldingShotThrow(owner);
    case 3:
        return WrappingShotThrow(owner);
    case 4:
        return BurstingShotThrow(owner, side);
    case 5:
        return LiftingShotThrow(owner);
    case 6:
        return TargetShotThrow(owner);
    }
    return NULL;
}
