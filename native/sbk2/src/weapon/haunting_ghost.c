/* The ghost that leaves one rider and goes to haunt another. */
#include "sbk2.h"

/* a picture and for how many steps it stays; a list ends with 0 steps */
typedef struct GhostStep {
    s8 steps;
    s8 picture;
} GhostStep;

typedef struct HauntingGhost {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ Player *rider;  /* who sent it */
    /* 0x28 */ Player *target;
    /* 0x2C */ Vec3i lift;     /* its place from the rider's */
    /* 0x38 */ s16 step;
    /* 0x3A */ s16 left;       /* steps, before it comes and then of its picture */
    /* 0x3C */ s16 stays;
    /* 0x3E */ s16 fading;
    /* 0x40 */ s16 turn;
    /* 0x42 */ u8 fresh;       /* it has just come, or crossed over to the target */
    /* 0x43 */ u8 at_once;     /* it comes to the target without its way */
} HauntingGhost;

enum { FAINT = 0x40, CLEAR = 0xE0, ALPHA_STEP = 0x10 };
enum { BOARD_THAT_SHORTENS = 0xC };
enum { STAYS = 300, STAYS_SHORT = 30 };
enum { SOUND_GHOST = 0x1A };

extern GhostStep haunting_ghost_steps[];

/* Counts the ghost's picture on, round and round the list of its steps. */
void HauntingGhostNextPicture(HauntingGhost *ghost) {
    if (--ghost->left == 0) {
        WorldPictureSetFrame(&ghost->sprite, ghost->sheet, haunting_ghost_steps[ghost->step].picture);
        ghost->left = haunting_ghost_steps[ghost->step].steps;
        ghost->step++;
        if (haunting_ghost_steps[ghost->step].steps == 0) {
            ghost->step = 0;
        }
    }
}

/* The ghost comes to its target, which counts it. */
void HauntingGhostArrive(HauntingGhost *ghost) {
    ghost->target->ghost_count++;
    if (ghost->target->board == BOARD_THAT_SHORTENS) {
        ghost->stays = STAYS_SHORT;
    } else {
        ghost->stays = STAYS;
    }
}

/* Shows the ghost in all views. */
void HauntingGhostShow(HauntingGhost *ghost) {
    s32 i;

    for (i = 0; i < 4; i++) {
        FadedPictureShow(i, &ghost->sprite);
    }
}

/*
 * @routine 80042A6C HauntingGhostAnimate
 * WHAT IT DOES: Moves the ghost's picture on, and makes it fainter and clearer.
 * HOW: Goes round the list of its steps. The alpha goes between 0x40 and 0xE0 by 0x10 a step.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostAnimate(HauntingGhost *ghost) {
    if (TickLast()) {
        HauntingGhostNextPicture(ghost);
    }
    if (ghost->fading != 0) {
        ghost->sprite.alpha -= TickPart(ALPHA_STEP);
        if (ghost->sprite.alpha == FAINT) {
            ghost->fading++;
        }
    } else {
        ghost->sprite.alpha += TickPart(ALPHA_STEP);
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
 * HOW: Counts its delay down. It starts 0x20 units over its sender, or with at_once beside the target, which counts it in ghost_count. One board makes it stay 30 steps in place of 300.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostAppear(HauntingGhost *ghost) {
    Race *race;

    if (!TickWhole()) {
        return; /* nothing is seen of it yet */
    }
    race = SceneMemory();
    if (ghost->left == 0) {
        ghost->left = 1;
        ghost->fading = 0;
        ghost->sprite.alpha = ALPHA_STEP;
        ghost->sprite.corners = &race->corners[0xF0];
        ghost->lift.x = 0;
        ghost->lift.y = 0x200000;
        ghost->lift.z = 0;
        ghost->step = 0;
        ghost->fresh = 1;
        HauntingGhostNextPicture(ghost);
        if (ghost->at_once != 0) {
            HauntingGhostArrive(ghost);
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
 * HOW: A unit a step up to 0x30 units. Its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostRise(HauntingGhost *ghost) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        ghost->lift.y += TickPart(0x10000);
        if (ghost->lift.y >= 0x300000) {
            TaskSetStep(HauntingGhostCrossOver);
        }
        PointThroughXform(&ghost->lift, &ghost->rider->stance, &ghost->sprite.at);
        if (ghost->fresh != 0) {
            ghost->fresh = 0;
            SoundAt(&ghost->sprite.at, SOUND_GHOST);
        }
        HauntingGhostAnimate(ghost);
    }
    HauntingGhostShow(ghost);
}

/*
 * @routine 80042D54 HauntingGhostCrossOver
 * WHAT IT DOES: Waits until the ghost is faint and moves it to the target.
 * HOW: A boss has it farther out than a rider. From then on ghost_count counts it.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostCrossOver(HauntingGhost *ghost) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        HauntingGhostAnimate(ghost);
        PointThroughXform(&ghost->lift, &ghost->rider->stance, &ghost->sprite.at);
        if (ghost->sprite.alpha == FAINT) {
            if (ghost->target->boss != KIND_RIDER) {
                ghost->lift.x = 0x300000;
                ghost->lift.y = 0x300000;
            } else {
                ghost->lift.x = 0x140000;
                ghost->lift.y = 0x190000;
            }
            HauntingGhostArrive(ghost);
            ghost->fresh = 1;
            TaskSetStep(HauntingGhostCircle);
        }
    }
    HauntingGhostShow(ghost);
}

/*
 * @routine 80042E40 HauntingGhostCircle
 * WHAT IT DOES: Lets the ghost circle round the target.
 * HOW: Turns by 0x100 a step. When its time is over it ends as soon as it is faint.
 * Entry: its work. Exit: nothing.
 */
void HauntingGhostCircle(HauntingGhost *ghost) {
    Vec3i turned;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        HauntingGhostAnimate(ghost);
        ghost->turn += TickPart(0x100);
        PointTurnY(&ghost->lift, ghost->turn, &turned);
        PointThroughXform(&turned, &ghost->target->stance, &ghost->sprite.at);
        if (ghost->fresh != 0) {
            ghost->fresh = 0;
            DrawCut(&ghost->sprite);
            SoundAt(&ghost->sprite.at, SOUND_GHOST);
        }
        if (ghost->stays != 0) {
            if (TickLast()) {
                ghost->stays--;
            }
        } else if (ghost->sprite.alpha == FAINT) {
            ghost->target->ghost_count--;
            TaskEnd();
        }
    }
    HauntingGhostShow(ghost);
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
 * Entry: who sends it, the target, how many steps it waits. Exit: its work, or NULL.
 */
HauntingGhost *HauntingGhostSend(Player *rider, Player *target, s16 delay) {
    HauntingGhost *ghost;

    ghost = TaskStart(HauntingGhostInit, 0, 0, 0xDC);
    if (ghost != NULL) {
        ghost->rider = rider;
        ghost->target = target;
        ghost->left = delay;
        ghost->at_once = 0;
    }
    return ghost;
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
