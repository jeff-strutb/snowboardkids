/* The shot that does something else each time: it looks for riders as it flies,
 * and one it meets gets what one of five other shots would have done, drawn by
 * lot. Course 11's own code throws it. */
#include "sbk2.h"

#define DEEDS 5
#define TURN_LIMIT 12        /* how far it learns to turn in a step */
#define TURN_LIMIT_SHARP 32  /* and when the story is played again */

enum { SOUND_THROWN = 0x23, SOUND_ENDED = 0x11 };

extern Vec3i course_shot_aim_points[3]; /* from where on its thrower it leaves, and from where it is aimed */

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
    ShotSetPicture(shot, 105);
    shot->thrower = shot->owner;
    TaskRunStep(RandomShotLaunch);
}

/*
 * @routine 80054D70 RandomShotTryHit
 * WHAT IT DOES: Looks whether the random shot has met a rider and does one of five things to him.
 * HOW: Its side says which; the lot is drawn once a step. The first also takes up to three times 100 coins from him and lets them fall. The thrower shouts.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void RandomShotTryHit(Shot *shot) {
    Player *hit;

    hit = TouchFindHit(&shot->picture.at, shot->owner, 0x80000);
    if (hit == NULL) {
        return;
    }
    switch (shot->side) {
    case 0:
        HitAskByScatterShot(hit);
        ShotScatterCoins(hit);
        break;
    case 1:
        HitAskByShotSecond(hit);
        break;
    case 2:
        HitAskByCommonShot(hit);
        break;
    case 3:
        HitAskByShotFifth(hit);
        break;
    case 4:
        HitAskByShotFourth(hit);
        break;
    }
    ShotHasHit(shot);
}

/*
 * @routine 80054F44 RandomShotLaunch
 * WHAT IT DOES: Lets the random shot go.
 * HOW: Two points that turn with its thrower give its place and its way. It lives 240 steps, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void RandomShotLaunch(Shot *shot) {
    Race *race;

    race = SceneMemory();
    ShotSetOff(shot, &course_shot_aim_points[0], &course_shot_aim_points[2], &race->riders[shot->owner].parts[5].at);
    TaskSetStep(RandomShotFly);
    shot->side = RandomNext() % DEEDS;
    RandomShotTryHit(shot);
    SoundAt(&shot->picture.at, SOUND_THROWN);
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
}

/*
 * @routine 800550B4 RandomShotFly
 * WHAT IT DOES: Flies the random shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void RandomShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 106);
            shot->side = RandomNext() % DEEDS;
        }
        ShotSlide(shot, 0x1C0000);
        ShotAge(shot);
        RandomShotTryHit(shot);
        ShotSeek(shot, 0x3C00000, 0x1B0000);
        if (race->again != 0) {
            ShotLearnToTurn(shot, TURN_LIMIT_SHARP, 4);
        } else {
            ShotLearnToTurn(shot, TURN_LIMIT, 1);
        }
    }
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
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
