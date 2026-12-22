/* The thief: it rises from the rider who sends it, comes down on the target,
 * takes some coins and brings them home. It counts in the last tick of a step,
 * so that each part of its way begins with a whole one. */
#include "sbk2.h"

enum { SOUND_COMES_OR_GOES = 0x12, SOUND_SWOOPS = 0x1C };

/* a picture and for how many steps it stays; a list ends with 0 steps */
typedef struct ThiefStep {
    s8 steps;
    s8 picture;
} ThiefStep;

typedef struct CoinThief {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ Player *rider;  /* who sent it */
    /* 0x28 */ Player *target;
    /* 0x2C */ Vec3i lift;     /* its place from the rider's */
    /* 0x38 */ s32 speed;
    /* 0x3C */ s32 coins;
    /* 0x40 */ s16 step;
    /* 0x42 */ s16 left;       /* steps, before it comes and then of its picture */
    /* 0x48 */ s16 swing;
    /* 0x4C */ s32 fresh;      /* it has just come, or crossed over to the target */
} CoinThief;

extern ThiefStep coin_thief_appear_steps[], coin_thief_fly_steps[], coin_thief_swoop_steps[], coin_thief_carry_steps[],
    coin_thief_linger_steps[], coin_thief_vanish_steps[];

/*
 * @routine 80043718 CoinThiefAnimateOnce
 * WHAT IT DOES: Moves the thief's picture on, to the end of a list.
 * HOW: The last step stays.
 * Entry: its work, the list. Exit: 1 in the step the last picture comes, else 0.
 */
s32 CoinThiefAnimateOnce(CoinThief *thief, ThiefStep *steps) {
    if (--thief->left == 0) {
        WorldPictureSetFrame(&thief->sprite, thief->sheet, steps[thief->step].picture);
        thief->left = steps[thief->step].steps;
        thief->step++;
        if (steps[thief->step].steps == 0) {
            thief->step--;
            return 1;
        }
    }
    return 0;
}

/*
 * @routine 800437C4 CoinThiefAnimateRound
 * WHAT IT DOES: Moves the thief's picture on, round and round a list.
 * HOW: Starts the list again after its last step.
 * Entry: its work, the list. Exit: nothing.
 */
void CoinThiefAnimateRound(CoinThief *thief, ThiefStep *steps) {
    if (--thief->left == 0) {
        WorldPictureSetFrame(&thief->sprite, thief->sheet, steps[thief->step].picture);
        thief->left = steps[thief->step].steps;
        thief->step++;
        if (steps[thief->step].steps == 0) {
            thief->step = 0;
        }
    }
}

/* Puts the thief at its place over a rider and shows it in all views. */
void CoinThiefShow(CoinThief *thief, Player *over) {
    s32 i;

    PointThroughXform(&thief->lift, &over->stance, &thief->sprite.at);
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &thief->sprite);
    }
}

/*
 * @routine 80043860 CoinThiefInit
 * WHAT IT DOES: Starts the thief.
 * HOW: Loads its sheet.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefInit(CoinThief *thief) {
    thief->sheet = EffectPicturesLoad();
    TaskSetEnd(CoinThiefFree);
    TaskRunStep(CoinThiefWait);
}

/*
 * @routine 800438A0 CoinThiefWait
 * WHAT IT DOES: Waits, then lets the thief come up.
 * HOW: Counts its delay down; it starts 0x30 units over its sender.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefWait(CoinThief *thief) {
    Race *race;

    if (!TickWhole()) {
        return; /* nothing is seen of it yet */
    }
    race = SceneMemory();
    if (thief->left == 0) {
        thief->left = 1;
        thief->sprite.corners = &race->corners[0xF4];
        thief->lift.x = 0;
        thief->lift.y = 0x300000;
        thief->lift.z = 0;
        thief->step = 0;
        thief->fresh = 1;
        CoinThiefAnimateOnce(thief, coin_thief_appear_steps);
        TaskRunStep(CoinThiefAppear);
    } else if (race->paused == 0) {
        thief->left--;
    }
}

/*
 * @routine 8004393C CoinThiefAppear
 * WHAT IT DOES: Lets the thief appear over its sender.
 * HOW: Shows its first list once; its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefAppear(CoinThief *thief) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0 && TickLast() && CoinThiefAnimateOnce(thief, coin_thief_appear_steps) != 0) {
        thief->speed = 0;
        thief->step = 0;
        thief->left = 1;
        TaskSetStep(CoinThiefFlyUp);
    }
    CoinThiefShow(thief, thief->rider);
    if (thief->fresh != 0) {
        thief->fresh = 0;
        SoundAt(&thief->sprite.at, SOUND_COMES_OR_GOES);
    }
}

/*
 * @routine 800439F4 CoinThiefFlyUp
 * WHAT IT DOES: Lets the thief fly up.
 * HOW: Faster and faster, to 0x60 units over its sender.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefFlyUp(CoinThief *thief) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            thief->speed += 0x8000;
        }
        thief->lift.y += TickPart(thief->speed);
        if (TickLast()) {
            CoinThiefAnimateRound(thief, coin_thief_fly_steps);
            if (thief->lift.y > 0x600000) {
                thief->swing = 0;
                thief->step = 0;
                thief->left = 1;
                thief->fresh = 1;
                TaskSetStep(CoinThiefSwoop);
            }
        }
    }
    CoinThiefShow(thief, thief->rider);
}

/*
 * @routine 80043AB4 CoinThiefSwoop
 * WHAT IT DOES: Lets the thief swoop down on the target and up again.
 * HOW: Its height is 0x70 units less a sine; in the middle it takes the coins, and gives them to its sender when it is up again.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefSwoop(CoinThief *thief) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        thief->swing += TickPart(0x80);
        thief->lift.y = 0x700000 - Sine(thief->swing) * 0x300;
        if (TickLast()) {
            if (thief->swing < 0x800) {
                CoinThiefAnimateRound(thief, coin_thief_swoop_steps);
            } else {
                if (thief->swing == 0x800) {
                    thief->step = 0;
                    thief->left = 1;
                    thief->coins = PurseCountCoins(thief->target);
                    PurseAddCoins(thief->target, -thief->coins);
                }
                CoinThiefAnimateRound(thief, coin_thief_carry_steps);
            }
            if (thief->swing == 0xC00) {
                thief->step = 0;
                thief->left = 1;
                PurseAddCoins(thief->rider, thief->coins);
                TaskSetStep(CoinThiefLinger);
            }
        }
    }
    CoinThiefShow(thief, thief->target);
    if (thief->fresh != 0) {
        thief->fresh = 0;
        DrawCut(&thief->sprite);
    }
    if (TickLast() && thief->swing == 0x80) {
        SoundAt(&thief->sprite.at, SOUND_SWOOPS);
    }
}

/*
 * @routine 80043C00 CoinThiefLinger
 * WHAT IT DOES: Lets the thief stay a moment over the target.
 * HOW: Shows a list once, then its sound again.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefLinger(CoinThief *thief) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0 && TickLast() && CoinThiefAnimateOnce(thief, coin_thief_linger_steps) != 0) {
        thief->step = 0;
        thief->left = 1;
        SoundAt(&thief->sprite.at, SOUND_COMES_OR_GOES);
        TaskSetStep(CoinThiefVanish);
    }
    CoinThiefShow(thief, thief->target);
}

/*
 * @routine 80043CA4 CoinThiefVanish
 * WHAT IT DOES: Lets the thief vanish.
 * HOW: Shows its last list once and ends.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefVanish(CoinThief *thief) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0 && TickLast() && CoinThiefAnimateOnce(thief, coin_thief_vanish_steps) != 0) {
        TaskEnd();
    }
    CoinThiefShow(thief, thief->target);
}

/*
 * @routine 80043D30 CoinThiefFree
 * WHAT IT DOES: Gives the thief's sheet back when it ends.
 * HOW: One block.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefFree(CoinThief *thief) {
    thief->sheet = BlockFree(thief->sheet);
}

/*
 * @routine 80043D5C CoinThiefSend
 * WHAT IT DOES: Sends a thief from one rider to another.
 * HOW: A task of kind 0.
 * Entry: who sends it, the target, how many steps it waits. Exit: its work, or NULL.
 */
CoinThief *CoinThiefSend(Player *rider, Player *target, s16 delay) {
    CoinThief *thief;

    thief = TaskStart(CoinThiefInit, 0, 0, 0xDC);
    if (thief != NULL) {
        thief->rider = rider;
        thief->target = target;
        thief->left = delay;
    }
    return thief;
}
