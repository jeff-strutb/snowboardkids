/* The six shots a rider can hold that seek the rider ahead: they fly over the
 * snow, turn a little more with every step, and do something of their own to
 * the one they meet. A rider who is guarded sends them back. What they have in
 * common stands first; the other shots use it too. */
#include "sbk2.h"

#define PRICE 100            /* coins that fall out of a rider, up to three times */
#define SHOT_WIDTH 0x80000   /* against walls and riders */
#define SHOT_HEIGHT 0x100000 /* it never comes nearer to the ground */
#define GRAVITY 0x40000
#define SLOWEST 0x20000      /* the least it goes along the ground */
#define SHOT_LIFE 240        /* steps it flies */

enum { IS_GUARDED = 0x1000 }; /* in rider_flags: a shot turns round when it meets him */
enum { SOUND_THROWN = 0x10, SOUND_SENT_BACK = 0x20, SOUND_SCATTERED = 0x11, SOUND_ENDED = 0xD };
enum { SPOT_SHOT_BEHIND = 2 }; /* where a shot starts that is dropped behind */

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

/* Shows a shot in all views. */
void ShotShow(Shot *shot) {
    s32 i;

    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &shot->picture);
    }
}

/* Gives a shot its picture, once the sheet is there. */
void ShotSetPicture(Shot *shot, u16 frame) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(&shot->picture, shot->sheet, frame);
    shot->picture.corners = race->corners;
    shot->ended = 0;
    shot->turn_limit = 0;
}

/* Puts a shot at a point that turns with its thrower and gives it the way from a second one
 * to it. Both hang on one part of him. */
void ShotSetOff(Shot *shot, const Vec3i *spot, const Vec3i *behind, const Xform *part) {
    Race *race;

    race = SceneMemory();
    PointThroughXform(spot, part, &shot->picture.at);
    PointThroughXform(behind, part, &shot->speed);
    shot->speed.x = shot->picture.at.x - shot->speed.x;
    shot->speed.y = shot->picture.at.y - shot->speed.y;
    shot->speed.z = shot->picture.at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    shot->life = SHOT_LIFE;
}

/* Moves a shot by this tick's part of a way, finds the cell it is over and pushes it out of the
 * walls. Returns whether it met one; push is the way out of it. */
s32 ShotMove(Shot *shot, s32 x, s32 y, s32 z, Vec3i *push) {
    Race *race;

    race = SceneMemory();
    shot->picture.at.x += TickPart(x);
    shot->picture.at.y += TickPart(y);
    shot->picture.at.z += TickPart(z);
    shot->cell = GroundCellFind(&race->ground, shot->cell, &shot->picture.at);
    GroundWallsPush(&race->ground, shot->cell, &shot->picture.at, SHOT_WIDTH, push);
    if (push->x != 0 || push->z != 0) {
        shot->picture.at.x += push->x;
        shot->picture.at.z += push->z;
        return 1;
    }
    return 0;
}

/* Keeps a shot above the ground. Returns whether it had come too near. */
s32 ShotStayAbove(Shot *shot) {
    Race *race;
    s32 floor;

    race = SceneMemory();
    floor = GroundHeightGet(&race->ground, shot->cell, &shot->picture.at) + SHOT_HEIGHT;
    if (shot->picture.at.y < floor) {
        shot->picture.at.y = floor;
        return 1;
    }
    return 0;
}

/* Counts a shot's steps; after the last one it ends. */
void ShotAge(Shot *shot) {
    if (TickWhole()) {
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
    }
}

/* Flies a shot for a tick: it keeps its speed at one length, falls and slides along the ground. A
 * wall ends it. Its speed is then the way it really went. */
void ShotSlide(Shot *shot, s32 length) {
    Vec3i push;
    Vec3i before;

    shot->speed.y -= TickPart(GRAVITY);
    ShotSpeedSetLength(&shot->speed, length);
    before = shot->picture.at;
    if (ShotMove(shot, shot->speed.x, shot->speed.y, shot->speed.z, &push)) {
        shot->ended++;
    }
    ShotStayAbove(shot);
    shot->speed.x = (shot->picture.at.x - before.x) * tick_rate;
    shot->speed.y = (shot->picture.at.y - before.y) * tick_rate;
    shot->speed.z = (shot->picture.at.z - before.z) * tick_rate;
}

/* The same for a shot that bounces off the walls: its speed is seen along the wall and what goes
 * into it is turned round. From then on it can hit its owner too. */
void ShotBounce(Shot *shot, s32 length) {
    Vec3i push;
    Vec3i before;
    Vec3i seen;
    s32 way;

    shot->speed.y -= TickPart(GRAVITY);
    ShotSpeedSetLength(&shot->speed, length);
    before = shot->picture.at;
    if (ShotMove(shot, shot->speed.x, shot->speed.y, shot->speed.z, &push)) {
        way = DirectionOfLine(-push.x, -push.z);
        PointTurnY(&shot->speed, -way, &seen);
        if (seen.z < 0) {
            seen.z = -seen.z;
        }
        PointTurnY(&seen, way, &shot->speed);
        shot->owner = -1;
    } else {
        shot->speed.x = (shot->picture.at.x - before.x) * tick_rate;
        shot->speed.z = (shot->picture.at.z - before.z) * tick_rate;
    }
    ShotStayAbove(shot);
    shot->speed.y = (shot->picture.at.y - before.y) * tick_rate;
}

/* Turns a shot's way toward the nearest rider in front of it, by turn_limit a step at the most. */
void ShotSeek(Shot *shot, s32 reach, s32 near) {
    Vec3i speed;
    s16 turn;
    s16 most;

    turn = TouchAimAtNearest(&shot->picture.at, DirectionOfLine(shot->speed.x, shot->speed.z), shot->owner, reach, near);
    if (turn != 0) {
        turn &= 0x1FFF;
        if (turn > 0x1000) {
            turn -= 0x2000;
        }
        most = TickPart(shot->turn_limit);
        if (turn > most) {
            turn = most;
        }
        if (turn < -most) {
            turn = -most;
        }
        speed = shot->speed;
        PointTurnY(&speed, turn, &shot->speed);
    }
}

/* A shot learns to turn more sharply with every step, until it has reached so much. */
void ShotLearnToTurn(Shot *shot, s16 most, s16 more) {
    if (TickLast() && shot->turn_limit < most) {
        shot->turn_limit += more;
    }
}

/* A shot has hit: it ends, and the one who threw it shouts. */
void ShotHasHit(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (shot->thrower >= 0) {
        VoiceShotHit(&race->riders[shot->thrower]);
    }
    shot->ended++;
}

/* A guarded rider sends a shot back, which is his from then on. */
void ShotSendBack(Shot *shot, Player *rider) {
    shot->owner = rider->rider_number;
    shot->thrower = rider->rider_number;
    shot->speed.x = -shot->speed.x;
    shot->speed.y = -shot->speed.y;
    shot->speed.z = -shot->speed.z;
    ShotEndPuffMake(&shot->picture.at);
    SoundAt(&shot->picture.at, SOUND_SENT_BACK);
}

/* Lets 100 coins fall out of a rider, three times, while he has as many. */
void ShotScatterCoins(Player *rider) {
    s32 i;

    for (i = 0; i < 3; i++) {
        if (rider->coins >= PRICE) {
            DroppedCoinMake(&rider->place, rider->ground_cell, &rider->speed);
            PurseAddCoins(rider, -PRICE);
        }
    }
}

/* Ends a shot that has met something, with a puff and a sound. */
void ShotEndIfDone(Shot *shot, s32 sound) {
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->picture.at);
        SoundAt(&shot->picture.at, sound);
        TaskEnd();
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
 * WHAT IT DOES: Sets the sliding shot up once its sheet is there.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void SlidingShotSetUp(Shot *shot) {
    ShotSetPicture(shot, 2);
    TaskRunStep(SlidingShotLaunch);
}

/*
 * @routine 80051E90 SlidingShotTryHit
 * WHAT IT DOES: Looks whether the sliding shot has met a rider, who then slides and loses up to 300 coins.
 * HOW: Three times 100 coins fall out of him while he has as many. One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void SlidingShotTryHit(Shot *shot) {
    Player *rider;

    rider = TouchFindHit(&shot->picture.at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByScatterShot(rider);
            ShotScatterCoins(rider);
            ShotHasHit(shot);
        } else {
            ShotSendBack(shot, rider);
        }
    }
}

/*
 * @routine 80051FC4 SlidingShotLaunch
 * WHAT IT DOES: Lets the sliding shot go.
 * HOW: Two points that turn with its thrower give its place and its way. It lives 240 steps, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void SlidingShotLaunch(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = &race->riders[shot->owner];
    ShotSetOff(shot, &race->spots[SPOT_SHOT], &race->spots[SPOT_SHOT_SPEED], &rider->whole);
    SoundAt(&shot->picture.at, SOUND_THROWN);
    TaskSetStep(SlidingShotFly);
    SlidingShotTryHit(shot);
    ShotEndIfDone(shot, SOUND_SCATTERED);
    ShotShow(shot);
}

/*
 * @routine 80052128 SlidingShotFly
 * WHAT IT DOES: Flies the sliding shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void SlidingShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 2);
        }
        ShotSlide(shot, 0x1C0000);
        ShotAge(shot);
        SlidingShotTryHit(shot);
        ShotSeek(shot, 0x3C00000, 0x1C0000);
        ShotLearnToTurn(shot, 0x2C, 5);
    }
    ShotEndIfDone(shot, SOUND_SCATTERED);
    ShotShow(shot);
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
 * WHAT IT DOES: Sets the parachute shot up once its sheet is there.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void ParachuteShotSetUp(Shot *shot) {
    ShotSetPicture(shot, 3);
    TaskRunStep(ParachuteShotLaunch);
}

/*
 * @routine 80052500 ParachuteShotTryHit
 * WHAT IT DOES: Looks whether the parachute shot has met a rider, who then is stopped by a parachute.
 * HOW: One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void ParachuteShotTryHit(Shot *shot) {
    Player *rider;

    rider = TouchFindHit(&shot->picture.at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByShotSecond(rider);
            ShotHasHit(shot);
        } else {
            ShotSendBack(shot, rider);
        }
    }
}

/*
 * @routine 800525F4 ParachuteShotLaunch
 * WHAT IT DOES: Lets the parachute shot go.
 * HOW: Two points that turn with its thrower give its place and its way. It lives 240 steps, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void ParachuteShotLaunch(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = &race->riders[shot->owner];
    ShotSetOff(shot, &race->spots[SPOT_SHOT], &race->spots[SPOT_SHOT_SPEED], &rider->whole);
    SoundAt(&shot->picture.at, SOUND_THROWN);
    TaskSetStep(ParachuteShotFly);
    ParachuteShotTryHit(shot);
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
}

/*
 * @routine 80052758 ParachuteShotFly
 * WHAT IT DOES: Flies the parachute shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void ParachuteShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 3);
        }
        ShotSlide(shot, 0x1C8000);
        ShotAge(shot);
        ParachuteShotTryHit(shot);
        ShotSeek(shot, 0x3600000, 0x1C8000);
        ShotLearnToTurn(shot, 0x20, 4);
    }
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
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
 * WHAT IT DOES: Sets the holding shot up once its sheet is there.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void HoldingShotSetUp(Shot *shot) {
    ShotSetPicture(shot, 4);
    TaskRunStep(HoldingShotLaunch);
}

/*
 * @routine 80052B0C HoldingShotTryHit
 * WHAT IT DOES: Looks whether the holding shot has met a rider, who then is held where he is.
 * HOW: One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void HoldingShotTryHit(Shot *shot) {
    Player *rider;

    rider = TouchFindHit(&shot->picture.at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByCommonShot(rider);
            ShotHasHit(shot);
        } else {
            ShotSendBack(shot, rider);
        }
    }
}

/*
 * @routine 80052C00 HoldingShotLaunch
 * WHAT IT DOES: Lets the holding shot go.
 * HOW: Two points that turn with its thrower give its place and its way; one of the bosses has two of his own. It lives 240 steps, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void HoldingShotLaunch(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = &race->riders[shot->owner];
    if (rider->boss == KIND_RIDER) {
        ShotSetOff(shot, &race->spots[SPOT_SHOT], &race->spots[SPOT_SHOT_SPEED], &rider->whole);
    } else {
        ShotSetOff(shot, &race->spots[SPOT_BOSS_SHOT], &race->spots[SPOT_BOSS_SHOT_SPEED], &rider->parts[1].at);
    }
    SoundAt(&shot->picture.at, SOUND_THROWN);
    TaskSetStep(HoldingShotFly);
    HoldingShotTryHit(shot);
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
}

/*
 * @routine 80052DB4 HoldingShotFly
 * WHAT IT DOES: Flies the holding shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void HoldingShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 4);
        }
        ShotSlide(shot, 0x1D0000);
        ShotAge(shot);
        HoldingShotTryHit(shot);
        ShotSeek(shot, 0x3600000, 0x1D0000);
        ShotLearnToTurn(shot, 0x20, 4);
    }
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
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
 * WHAT IT DOES: Sets the wrapping shot up once its sheet is there.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void WrappingShotSetUp(Shot *shot) {
    ShotSetPicture(shot, 5);
    TaskRunStep(WrappingShotLaunch);
}

/*
 * @routine 80053160 WrappingShotTryHit
 * WHAT IT DOES: Looks whether the wrapping shot has met a rider, who then is wrapped up.
 * HOW: One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void WrappingShotTryHit(Shot *shot) {
    Player *rider;

    rider = TouchFindHit(&shot->picture.at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByShotFifth(rider);
            ShotHasHit(shot);
        } else {
            ShotSendBack(shot, rider);
        }
    }
}

/*
 * @routine 80053254 WrappingShotLaunch
 * WHAT IT DOES: Lets the wrapping shot go.
 * HOW: Two points that turn with its thrower give its place and its way; one of the bosses has two of his own. It lives 240 steps, his only 120, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void WrappingShotLaunch(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = &race->riders[shot->owner];
    if (rider->boss == KIND_RIDER) {
        ShotSetOff(shot, &race->spots[SPOT_SHOT], &race->spots[SPOT_SHOT_SPEED], &rider->whole);
    } else {
        ShotSetOff(shot, &race->spots[SPOT_BOSS_SHOT], &race->spots[SPOT_BOSS_SHOT_SPEED], &rider->parts[1].at);
        shot->life = SHOT_LIFE / 2;
    }
    SoundAt(&shot->picture.at, SOUND_THROWN);
    TaskSetStep(WrappingShotFly);
    WrappingShotTryHit(shot);
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
}

/*
 * @routine 80053434 WrappingShotFly
 * WHAT IT DOES: Flies the wrapping shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies. At a wall it bounces off, and from then on it can hit its owner too. A boss's shot does not learn to turn.
 * Entry: the shot. Exit: nothing.
 */
void WrappingShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 5);
        }
        ShotBounce(shot, 0x1E0000);
        ShotAge(shot);
        WrappingShotTryHit(shot);
        ShotSeek(shot, 0x1E00000, 0x1E0000);
        /* once it has no owner it learns as a rider's does */
        if (shot->owner < 0 || race->riders[shot->owner].boss == KIND_RIDER) {
            ShotLearnToTurn(shot, 0x13, 2);
        }
    }
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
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
 * WHAT IT DOES: Sets the bursting shot up once its sheet is there.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void BurstingShotSetUp(Shot *shot) {
    ShotSetPicture(shot, 6);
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
    Player *rider;

    rider = TouchFindHitAndWay(&shot->picture.at, shot->owner, 0xC0000, &push);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskThrown(rider, &push);
            ShotHasHit(shot);
        } else {
            ShotSendBack(shot, rider);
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
    Player *rider;

    race = SceneMemory();
    rider = &race->riders[shot->owner];
    if (shot->side == 0) {
        ShotSetOff(shot, &race->spots[SPOT_SHOT], &race->spots[SPOT_SHOT_SPEED], &rider->whole);
        shot->length = 0x1B8000;
    } else {
        ShotSetOff(shot, &race->spots[SPOT_SHOT_BEHIND], &race->spots[SPOT_SHOT_SPEED], &rider->whole);
        shot->length = 0x1A8000;
    }
    SoundAt(&shot->picture.at, SOUND_THROWN);
    TaskSetStep(BurstingShotFly);
    BurstingShotTryHit(shot);
    if (shot->ended != 0) {
        BlastBoomMakeForAll(&shot->picture.at);
        TaskEnd();
    }
    ShotShow(shot);
}

/*
 * @routine 80053B38 BurstingShotFly
 * WHAT IT DOES: Flies the bursting shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies.
 * Entry: the shot. Exit: nothing.
 */
void BurstingShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 6);
        }
        ShotSlide(shot, shot->length);
        ShotAge(shot);
        BurstingShotTryHit(shot);
        ShotSeek(shot, 0x1800000, 0x1B8000);
        ShotLearnToTurn(shot, 0x19, 3);
    }
    if (shot->ended != 0) {
        BlastBoomMakeForAll(&shot->picture.at);
        TaskEnd();
    }
    ShotShow(shot);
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
 * WHAT IT DOES: Sets the lifting shot up once its sheet is there.
 * HOW: Finds its picture and its corners.
 * Entry: the shot. Exit: nothing.
 */
void LiftingShotSetUp(Shot *shot) {
    ShotSetPicture(shot, 7);
    TaskRunStep(LiftingShotLaunch);
}

/*
 * @routine 80053EEC LiftingShotTryHit
 * WHAT IT DOES: Looks whether the lifting shot has met a rider, who then is carried up.
 * HOW: One who is guarded sends the shot back and is its owner from then on.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void LiftingShotTryHit(Shot *shot) {
    Player *rider;

    rider = TouchFindHit(&shot->picture.at, shot->owner, SHOT_WIDTH);
    if (rider != NULL) {
        if (!(rider->rider_flags & IS_GUARDED)) {
            HitAskByShotFourth(rider);
            ShotHasHit(shot);
        } else {
            ShotSendBack(shot, rider);
        }
    }
}

/*
 * @routine 80053FE0 LiftingShotLaunch
 * WHAT IT DOES: Lets the lifting shot go.
 * HOW: Two points that turn with its thrower give its place and its way. It lives 240 steps, and tries for a hit at once.
 * Entry: the shot. Exit: nothing.
 */
void LiftingShotLaunch(Shot *shot) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = &race->riders[shot->owner];
    ShotSetOff(shot, &race->spots[SPOT_SHOT], &race->spots[SPOT_SHOT_SPEED], &rider->whole);
    SoundAt(&shot->picture.at, SOUND_THROWN);
    TaskSetStep(LiftingShotFly);
    LiftingShotTryHit(shot);
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
}

/*
 * @routine 80054144 LiftingShotFly
 * WHAT IT DOES: Flies the lifting shot after the rider ahead of it.
 * HOW: Keeps its speed at one length and lets it fall, moves it, tries walls, ground and riders, then turns its way toward the nearest rider in front, by no more than turn_limit, which grows while it flies. At a wall it bounces off, and from then on it can hit its owner too.
 * Entry: the shot. Exit: nothing.
 */
void LiftingShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 7);
        }
        ShotBounce(shot, 0x198000);
        ShotAge(shot);
        LiftingShotTryHit(shot);
        ShotSeek(shot, 0x1200000, 0x198000);
        ShotLearnToTurn(shot, 0x19, 3);
    }
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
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
