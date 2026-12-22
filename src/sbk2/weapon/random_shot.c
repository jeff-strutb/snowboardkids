/* The shot that does something else each time: it looks for riders as it flies,
 * and one it meets gets what one of five other shots would have done, drawn by
 * lot. Course 11's own code throws it. */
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
    /* 0x77 */ u8 pad77[0xF];
    /* 0x86 */ u8 sharp_turns; /* shots that follow a rider turn faster */
} Race;

/* A shot on its way. */
typedef struct Shot {
    /* 0x00 */ void *model;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ u8 picture[0x10];
    /* 0x20 */ void *sheet;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ Vec3i pull;
    /* 0x3C */ s32 pad3C;
    /* 0x40 */ u16 cell;      /* the ground cell it is over */
    /* 0x42 */ s16 owner;     /* the rider it does not hit, -1 for none */
    /* 0x44 */ s16 way;
    /* 0x46 */ s16 turn_limit;
    /* 0x48 */ s16 life;
    /* 0x4A */ s16 side;
    /* 0x4C */ s16 thrower;   /* who shouts when it hits */
    /* 0x4E */ s8 ended;
} Shot; /* 0x50 */

#define PRICE 100       /* coins that fall out of a rider, up to three times */
#define TURN_LIMIT 12   /* how far it learns to turn in a frame */
#define TURN_LIMIT_SHARP 32
#define RIDER_XFORM(rider, offset) ((Xform *)((u8 *)(rider) + (offset)))

extern Vec3i course_shot_aim_points[3]; /* from where on its thrower it leaves, and from where it is aimed */

u8 RandomNext(void);
void DroppedCoinMake(Vec3i *at, u16 cell, Vec3i *speed);
void HitAskByScatterShot(Player *p);
void HitAskByShotSecond(Player *p);
void HitAskByCommonShot(Player *p);
void HitAskByShotFourth(Player *p);
void HitAskByShotFifth(Player *p);
void PurseAddCoins(Player *p, s32 coins);
void VoiceShotHit(Player *p);
void RandomShotSetUp(Shot *shot);
void RandomShotLaunch(Shot *shot);
void RandomShotFly(Shot *shot);
void RandomShotEnd(Shot *shot);
void *BlockFree(void *block);

Shot *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskRunStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void TaskEnd(void);
void *EffectPicturesLoad(void);
void WorldPictureSetFrame(Shot *shot, void *sheet, u16 picture);
void WorldPictureShow();
void ShotTrailMake(Vec3i *at, Vec3i *speed, s32 picture);
void ShotEndPuffMake(Vec3i *at);
void ShotSpeedSetLength(Vec3i *speed, s32 length);
void SoundAt(Vec3i *at, s32 sound);
u16 GroundCellFind(void *ground, u16 cell, Vec3i *at);
s32 GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
Player *TouchFindHit(Vec3i *at, s32 rider, s32 radius);
s16 TouchAimAtNearest(Vec3i *at, s16 way, s32 rider, s32 reach, s32 near);
s16 DirectionOfLine(s32 x, s32 z);
void PointTurnY(Vec3i *from, s16 angle, Vec3i *to);
void PointThroughXform(Vec3i *point, Xform *turn, Vec3i *to);

/*
 * @routine 80054CCC RandomShotBegin
 * WHAT IT DOES: Begins the random shot.
 * HOW: Has its pictures loaded and goes on at once.
 * Entry: the shot. Exit: nothing.
 */
void RandomShotBegin(Shot *shot) {
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(RandomShotEnd);
    TaskRunStep(RandomShotSetUp);
}

/*
 * @routine 80054D0C RandomShotSetUp
 * WHAT IT DOES: Sets the random shot up once its pictures are there.
 * HOW: Takes picture 105 and clears its counts.
 * Entry: the shot. Exit: nothing.
 */
void RandomShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 105);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    shot->thrower = shot->owner;
    TaskRunStep(RandomShotLaunch);
}

/*
 * @routine 80054D70 RandomShotTryHit
 * WHAT IT DOES: Looks whether the random shot has met a rider and does one of five things to him.
 * HOW: Draws a number from 0 to 4. The first also takes up to three times 100 coins from him and lets them fall. The thrower shouts.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void RandomShotTryHit(Shot *shot) {
    Race *race;
    Player *hit;
    s32 i;

    race = SceneMemory();
    switch (RandomNext() % 5) {
    case 0:
        hit = TouchFindHit(&shot->at, shot->owner, 0x80000);
        if (hit != NULL) {
            HitAskByScatterShot(hit);
            for (i = 0; i < 3; i++) {
                if (hit->coins >= PRICE) {
                    DroppedCoinMake((Vec3i *)&hit->place_x, hit->ground_cell, (Vec3i *)&hit->speed_x);
                    PurseAddCoins(hit, -PRICE);
                }
            }
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        }
        break;
    case 1:
        hit = TouchFindHit(&shot->at, shot->owner, 0x80000);
        if (hit != NULL) {
            HitAskByShotSecond(hit);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        }
        break;
    case 2:
        hit = TouchFindHit(&shot->at, shot->owner, 0x80000);
        if (hit != NULL) {
            HitAskByCommonShot(hit);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        }
        break;
    case 3:
        hit = TouchFindHit(&shot->at, shot->owner, 0x80000);
        if (hit != NULL) {
            HitAskByShotFifth(hit);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        }
        break;
    case 4:
        hit = TouchFindHit(&shot->at, shot->owner, 0x80000);
        if (hit != NULL) {
            HitAskByShotFourth(hit);
            shot->ended++;
            if (shot->thrower >= 0) {
                VoiceShotHit(&race->riders[shot->thrower]);
            }
        }
        break;
    }
}

/*
 * @routine 80054F44 RandomShotLaunch
 * WHAT IT DOES: Lets the random shot go.
 * HOW: Two points that turn with its thrower give its place and its way. It lives 240 frames, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void RandomShotLaunch(Shot *shot) {
    Race *race;
    s32 i;

    race = SceneMemory();
    PointThroughXform(&course_shot_aim_points[0], RIDER_XFORM(&race->riders[shot->owner], 0x164), &shot->at);
    PointThroughXform(&course_shot_aim_points[2], RIDER_XFORM(&race->riders[shot->owner], 0x164), &shot->speed);
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    shot->life = 240;
    TaskSetStep(RandomShotFly);
    RandomShotTryHit(shot);
    SoundAt(&shot->at, 0x23);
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
 * @routine 800550B4 RandomShotFly
 * WHAT IT DOES: Flies the random shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void RandomShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i heading;
    Xform unused_turn;
    Race *race;
    s32 floor;
    s16 turn;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 0x6A);
        shot->speed.y -= 0x40000;
        ShotSpeedSetLength(&shot->speed, 0x1C0000);
        before = shot->at;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, 0x80000, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            shot->ended++;
        }
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, 0x100000) + 0x100000;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.x = shot->at.x - before.x;
        shot->speed.y = shot->at.y - before.y;
        shot->speed.z = shot->at.z - before.z;
        RandomShotTryHit(shot);
        turn = TouchAimAtNearest(&shot->at, DirectionOfLine(shot->speed.x, shot->speed.z), shot->owner, 0x3C00000, 0x1B0000);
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
            heading = shot->speed;
            PointTurnY(&heading, turn, &shot->speed);
        }
        if (race->sharp_turns != 0) {
            if (shot->turn_limit < TURN_LIMIT_SHARP) {
                shot->turn_limit += 4;
            }
        } else {
            if (shot->turn_limit < TURN_LIMIT) {
                shot->turn_limit++;
            }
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
 * @routine 800553A8 RandomShotEnd
 * WHAT IT DOES: Gives the random shot's pictures back when it has ended.
 * HOW: Frees the block.
 * Entry: the shot. Exit: nothing.
 */
void RandomShotEnd(Shot *shot) {
    shot->sheet = BlockFree(shot->sheet);
}

/*
 * @routine 800553D4 RandomShotThrow
 * WHAT IT DOES: Throws the random shot.
 * HOW: Makes its task from the thrower's own budget and notes him.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *RandomShotThrow(s32 owner) {
    Shot *shot;

    shot = TaskStart(RandomShotBegin, owner + 4, 0, 0x6E);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}
