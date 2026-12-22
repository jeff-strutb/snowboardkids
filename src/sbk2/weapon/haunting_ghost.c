/* The ghost that leaves one rider and goes to haunt another. */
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

typedef struct HauntingGhost {
    /* 0x00 */ void *sheet;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ Player *rider;  /* who sent it */
    /* 0x28 */ Player *target;
    /* 0x2C */ Vec3i lift;     /* its place from the rider's */
    /* 0x38 */ s16 step;
    /* 0x3A */ s16 left;       /* frames, before it comes and then of its picture */
    /* 0x3C */ s16 stays;
    /* 0x3E */ s16 fading;
    /* 0x40 */ s16 turn;
    /* 0x42 */ u8 fresh;
    /* 0x43 */ u8 at_once;     /* it comes to the target without its way */
} HauntingGhost;

enum { FAINT = 0x40, CLEAR = 0xE0 };
enum { BOARD_THAT_SHORTENS = 0xC };

extern Step haunting_ghost_steps[];

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *EffectPicturesLoad();
void SoundAt();
void FadedPictureShow();
void WorldPictureSetFrame();
void PointThroughXform();
void PointTurnY(Vec3i *v, s16 angle, Vec3i *turned);
void HauntingGhostAppear(HauntingGhost *ghost);
void HauntingGhostRise(HauntingGhost *ghost);
void HauntingGhostCrossOver(HauntingGhost *ghost);
void HauntingGhostCircle(HauntingGhost *ghost);
void HauntingGhostFree(HauntingGhost *ghost);

/*
 * @routine 80042A6C HauntingGhostAnimate
 * WHAT IT DOES: Moves the ghost's picture on, and makes it fainter and clearer.
 * HOW: Goes round the list of its steps. The alpha goes between 0x40 and 0xE0 by 0x10 a frame.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostAnimate(HauntingGhost *ghost) {
    if (--ghost->left == 0) {
        WorldPictureSetFrame(&ghost->sprite, ghost->sheet, haunting_ghost_steps[ghost->step].picture);
        ghost->left = haunting_ghost_steps[ghost->step].frames;
        ghost->step++;
        if (haunting_ghost_steps[ghost->step].frames == 0) {
            ghost->step = 0;
        }
    }
    if (ghost->fading != 0) {
        ghost->sprite.alpha -= 0x10;
        if (ghost->sprite.alpha == FAINT) {
            ghost->fading++;
        }
    } else {
        ghost->sprite.alpha += 0x10;
        if (ghost->sprite.alpha == CLEAR) {
            ghost->fading--;
        }
    }
}

/*
 * @routine 80042B64 HauntingGhostInit
 * WHAT IT DOES: Starts the ghost.
 * HOW: Loads its sheet.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostInit(HauntingGhost *ghost) {
    ghost->sheet = EffectPicturesLoad();
    TaskSetEnd(HauntingGhostFree);
    TaskRunStep(HauntingGhostAppear);
}

/*
 * @routine 80042BA4 HauntingGhostAppear
 * WHAT IT DOES: Waits, then lets the ghost come up.
 * HOW: Counts its delay down. It starts 0x20 units over its sender, or with at_once beside the target, which counts it in ghost_count. One board makes it stay 30 frames in place of 300.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostAppear(HauntingGhost *ghost) {
    Race *race;

    race = SceneMemory();
    if (ghost->left == 0) {
        ghost->left = 1;
        ghost->fading = 0;
        ghost->sprite.alpha = 0;
        ghost->sprite.quad = race->corners + 0xF00;
        ghost->lift.x = 0;
        ghost->lift.y = 0x200000;
        ghost->lift.z = 0;
        ghost->step = 0;
        ghost->fresh = 1;
        HauntingGhostAnimate(ghost);
        if (ghost->at_once != 0) {
            ghost->target->ghost_count++;
            if (ghost->target->board == BOARD_THAT_SHORTENS) {
                ghost->stays = 30;
            } else {
                ghost->stays = 300;
            }
            ghost->lift.x = 0x140000;
            ghost->lift.y = 0x190000;
            TaskRunStep(HauntingGhostCircle);
        } else {
            TaskRunStep(HauntingGhostRise);
        }
    } else if (race->paused == 0) {
        ghost->left--;
    }
}

/*
 * @routine 80042C98 HauntingGhostRise
 * WHAT IT DOES: Lets the ghost rise over its sender.
 * HOW: A unit a frame up to 0x30 units. Its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostRise(HauntingGhost *ghost) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        ghost->lift.y += 0x10000;
        if (ghost->lift.y >= 0x300000) {
            TaskSetStep(HauntingGhostCrossOver);
        }
        PointThroughXform(&ghost->lift, (u8 *)ghost->rider + 0x9F0, &ghost->sprite.at);
        if (ghost->fresh != 0) {
            ghost->fresh = 0;
            SoundAt(&ghost->sprite.at, 0x1A);
        }
        HauntingGhostAnimate(ghost);
    }
    for (i = 0; i < 4; i++) {
        FadedPictureShow(i, &ghost->sprite);
    }
}

/*
 * @routine 80042D54 HauntingGhostCrossOver
 * WHAT IT DOES: Waits until the ghost is faint and moves it to the target.
 * HOW: A boss has it farther out than a rider. From then on ghost_count counts it.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostCrossOver(HauntingGhost *ghost) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        HauntingGhostAnimate(ghost);
        PointThroughXform(&ghost->lift, (u8 *)ghost->rider + 0x9F0, &ghost->sprite.at);
        if (ghost->sprite.alpha == FAINT) {
            if (ghost->target->boss != 0) {
                ghost->lift.x = 0x300000;
                ghost->lift.y = 0x300000;
            } else {
                ghost->lift.x = 0x140000;
                ghost->lift.y = 0x190000;
            }
            if (ghost->target->board == BOARD_THAT_SHORTENS) {
                ghost->stays = 30;
            } else {
                ghost->stays = 300;
            }
            ghost->target->ghost_count++;
            ghost->fresh = 1;
            TaskSetStep(HauntingGhostCircle);
        }
    }
    for (i = 0; i < 4; i++) {
        FadedPictureShow(i, &ghost->sprite);
    }
}

/*
 * @routine 80042E40 HauntingGhostCircle
 * WHAT IT DOES: Lets the ghost circle round the target.
 * HOW: Turns by 0x100 a frame. When its time is over it ends as soon as it is faint.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostCircle(HauntingGhost *ghost) {
    Vec3i turned;
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        HauntingGhostAnimate(ghost);
        ghost->turn += 0x100;
        PointTurnY(&ghost->lift, ghost->turn, &turned);
        PointThroughXform(&turned, (u8 *)ghost->target + 0x9F0, &ghost->sprite.at);
        if (ghost->fresh != 0) {
            ghost->fresh = 0;
            SoundAt(&ghost->sprite.at, 0x1A);
        }
        if (ghost->stays != 0) {
            ghost->stays--;
        } else if (ghost->sprite.alpha == FAINT) {
            ghost->target->ghost_count--;
            TaskEnd();
        }
    }
    for (i = 0; i < 4; i++) {
        FadedPictureShow(i, &ghost->sprite);
    }
}

/*
 * @routine 80042F2C HauntingGhostFree
 * WHAT IT DOES: Gives the ghost's sheet back when it ends.
 * HOW: One block.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostFree(HauntingGhost *ghost) {
    ghost->sheet = BlockFree(ghost->sheet);
}

/*
 * @routine 80042F58 HauntingGhostSend
 * WHAT IT DOES: Sends a ghost from one rider to another.
 * HOW: A task of kind 0.
 * Entry: who sends it, the target, how many frames it waits. Exit: nothing.
 */
void HauntingGhostSend(Player *rider, Player *target, s16 delay) {
    HauntingGhost *ghost;

    ghost = TaskStart(HauntingGhostInit, 0, 0, 0xDC);
    if (ghost != NULL) {
        ghost->rider = rider;
        ghost->target = target;
        ghost->left = delay;
        ghost->at_once = 0;
    }
}

/*
 * @routine 80042FC0 HauntingGhostSetOn
 * WHAT IT DOES: Sets a ghost on a rider that nobody sent.
 * HOW: A task of kind 0 that is at the target at once.
 * Entry: the target. Exit: its work, or NULL.
 */
HauntingGhost *HauntingGhostSetOn(Player *target) {
    HauntingGhost *ghost;

    ghost = TaskStart(HauntingGhostInit, 0, 0, 0xDC);
    if (ghost != NULL) {
        ghost->rider = target;
        ghost->target = target;
        ghost->left = 0;
        ghost->at_once = 1;
    }
    return ghost;
}
