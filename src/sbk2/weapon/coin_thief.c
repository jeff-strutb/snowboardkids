/* The thief: it rises from the rider who sends it, comes down on the target,
 * takes some coins and brings them home. */
#include "sbk2.h"

/* a view of the frame: what part of the screen it covers and what is drawn into it */
typedef struct View {
    s32 pad000[0x76];
} View; /* 0x1D8 */

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ View *screen;       /* the whole screen */
    /* 0x04 */ View *panels;       /* one view for each person playing: the display, */
    /* 0x08 */ View *worlds;       /* the course, */
    /* 0x0C */ View *skies;        /* and what lies behind it */
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 *snapshots;      /* the demo's riders as they were at its cuts */
    /* 0x18 */ void *pad18;
    /* 0x1C */ void *pad1C;
    /* 0x20 */ void *pad20;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ u8 *pad28;
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ void *ground[5];
    /* 0x44 */ u8 *corners;
    /* 0x48 */ u8 *pad48;
    /* 0x4C */ s32 timer;
    /* 0x50 */ u32 frame;
    /* 0x54 */ s32 pad54;
    /* 0x58 */ s16 pad58;
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 demo_ends;
    /* 0x62 */ u8 pad62;
    /* 0x63 */ u8 pad63;
    /* 0x64 */ u8 order[4];
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice;
    /* 0x78 */ s8 pad78;
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 results;
    /* 0x7D */ u8 lost;
    /* 0x7E */ u8 pad7E;
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 pad80[2];
    /* 0x82 */ u8 snapshot;
    /* 0x83 */ u8 pad83;
    /* 0x84 */ u8 pad84;
    /* 0x85 */ u8 shot;
    /* 0x86 */ u8 boss;
    /* 0x87 */ u8 pad87;
} Race; /* 0x88 */

/* a picture that stands in the course: its corners, its place, and what part of which sheet it shows */
typedef struct Sprite {
    /* 0x00 */ void *quad;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ s32 pad10;
    /* 0x14 */ s32 pad14;
    /* 0x18 */ u8 pad18;
    /* 0x19 */ u8 pad19;
    /* 0x1A */ u8 alpha;
    /* 0x1B */ u8 pad1B[5];
} Sprite; /* 0x20 */

/* a picture and for how many frames it stays; a list ends with 0 frames */
typedef struct Step {
    s8 frames;
    s8 picture;
} Step;

typedef struct CoinThief {
    /* 0x00 */ void *sheet;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ Player *rider;  /* who sent it */
    /* 0x28 */ Player *target;
    /* 0x2C */ Vec3i lift;     /* its place from the rider's */
    /* 0x38 */ s32 speed;
    /* 0x3C */ s32 coins;
    /* 0x40 */ s16 step;
    /* 0x42 */ s16 left;       /* frames, before it comes and then of its picture */
    /* 0x44 */ s16 never_used;
    /* 0x46 */ s16 cleared_at_start;
    /* 0x48 */ s16 swing;
    /* 0x4C */ s32 fresh;
} CoinThief;

extern Step coin_thief_appear_steps[], coin_thief_fly_steps[], coin_thief_swoop_steps[], coin_thief_carry_steps[], coin_thief_linger_steps[], coin_thief_vanish_steps[];

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *EffectPicturesLoad();
void SoundAt();
void PurseAddCoins();
s32 PurseCountCoins();
void WorldPictureShow();
void WorldPictureSetFrame();
s32 Sine(s16 angle);
void PointThroughXform();
void CoinThiefWait(CoinThief *thief);
void CoinThiefAppear(CoinThief *thief);
void CoinThiefFlyUp(CoinThief *thief);
void CoinThiefSwoop(CoinThief *thief);
void CoinThiefLinger(CoinThief *thief);
void CoinThiefVanish(CoinThief *thief);
void CoinThiefFree(CoinThief *thief);

/*
 * @routine 80043718 CoinThiefAnimateOnce
 * WHAT IT DOES: Moves the thief's picture on, to the end of a list.
 * HOW: The last step stays.
 * Entry: its work, the list. Exit: 1 in the frame the last picture comes, else 0.
 */
s32 CoinThiefAnimateOnce(CoinThief *thief, Step *steps) {
    if (--thief->left == 0) {
        WorldPictureSetFrame(&thief->sprite, thief->sheet, steps[thief->step].picture);
        thief->left = steps[thief->step].frames;
        thief->step++;
        if (steps[thief->step].frames == 0) {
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
void CoinThiefAnimateRound(CoinThief *thief, Step *steps) {
    if (--thief->left == 0) {
        WorldPictureSetFrame(&thief->sprite, thief->sheet, steps[thief->step].picture);
        thief->left = steps[thief->step].frames;
        thief->step++;
        if (steps[thief->step].frames == 0) {
            thief->step = 0;
        }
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

    race = SceneMemory();
    if (thief->left == 0) {
        thief->left = 1;
        thief->cleared_at_start = 0;
        thief->sprite.quad = race->corners + 0xF40;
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
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        if (CoinThiefAnimateOnce(thief, coin_thief_appear_steps) != 0) {
            thief->speed = 0;
            thief->step = 0;
            thief->left = 1;
            TaskSetStep(CoinThiefFlyUp);
        }
    }
    PointThroughXform(&thief->lift, (u8 *)thief->rider + 0x9F0, &thief->sprite.at);
    if (thief->fresh != 0) {
        thief->fresh = 0;
        SoundAt(&thief->sprite.at, 0x12);
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &thief->sprite);
    }
}

/*
 * @routine 800439F4 CoinThiefFlyUp
 * WHAT IT DOES: Lets the thief fly up.
 * HOW: Faster and faster, to 0x60 units over its sender.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefFlyUp(CoinThief *thief) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        CoinThiefAnimateRound(thief, coin_thief_fly_steps);
        thief->speed += 0x8000;
        thief->lift.y += thief->speed;
        if (thief->lift.y > 0x600000) {
            thief->swing = 0;
            thief->step = 0;
            thief->left = 1;
            TaskSetStep(CoinThiefSwoop);
        }
    }
    PointThroughXform(&thief->lift, (u8 *)thief->rider + 0x9F0, &thief->sprite.at);
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &thief->sprite);
    }
}

/*
 * @routine 80043AB4 CoinThiefSwoop
 * WHAT IT DOES: Lets the thief swoop down on the target and up again.
 * HOW: Its height is 0x70 units less a sine; in the middle it takes the coins, and gives them to its sender when it is up again.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefSwoop(CoinThief *thief) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        thief->swing += 0x80;
        thief->lift.y = 0x700000 - Sine(thief->swing) * 0x300;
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
    PointThroughXform(&thief->lift, (u8 *)thief->target + 0x9F0, &thief->sprite.at);
    if (thief->swing == 0x80) {
        SoundAt(&thief->sprite.at, 0x1C);
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &thief->sprite);
    }
}

/*
 * @routine 80043C00 CoinThiefLinger
 * WHAT IT DOES: Lets the thief stay a moment over the target.
 * HOW: Shows a list once, then its sound again.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefLinger(CoinThief *thief) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        if (CoinThiefAnimateOnce(thief, coin_thief_linger_steps) != 0) {
            thief->step = 0;
            thief->left = 1;
            SoundAt(&thief->sprite.at, 0x12);
            TaskSetStep(CoinThiefVanish);
        }
    }
    PointThroughXform(&thief->lift, (u8 *)thief->target + 0x9F0, &thief->sprite.at);
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &thief->sprite);
    }
}

/*
 * @routine 80043CA4 CoinThiefVanish
 * WHAT IT DOES: Lets the thief vanish.
 * HOW: Shows its last list once and ends.
 * Entry: its work. Exit: nothing.
 */
void CoinThiefVanish(CoinThief *thief) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        if (CoinThiefAnimateOnce(thief, coin_thief_vanish_steps) != 0) {
            TaskEnd();
        }
    }
    PointThroughXform(&thief->lift, (u8 *)thief->target + 0x9F0, &thief->sprite.at);
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &thief->sprite);
    }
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
 * Entry: who sends it, the target, how many frames it waits. Exit: nothing.
 */
void CoinThiefSend(Player *rider, Player *target, s16 delay) {
    CoinThief *thief;

    thief = TaskStart(CoinThiefInit, 0, 0, 0xDC);
    if (thief != NULL) {
        thief->rider = rider;
        thief->target = target;
        thief->left = delay;
    }
}
