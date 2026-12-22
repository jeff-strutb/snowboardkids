/* The ghost and the item box among the actors: one fades in and out, the other
 * stretches and rocks. */
#include "sbk2.h"

#define ONE 0x10000

enum { GHOST_FULL = 0xC80000, GHOST_LOW = 0x640000, GHOST_STEP = 0x80000 };

/* the tasks */
typedef struct Ghost {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ WorldSprite sprite;
    /* 0x54 */ s32 alpha;
    /* 0x58 */ s32 step;
} Ghost;
TASK_FITS(Ghost);

typedef struct Box {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ Model part;
    /* 0x40 */ s16 rock;
    /* 0x42 */ s16 stretch;
} Box;
TASK_FITS(Box);

extern ModelLists item_box_lists;  /* the box */

/*
 * @routine 80006C50 GhostFadeStart
 * WHAT IT DOES: Starts the ghost's own task.
 * HOW: Loads its sprite; it starts at its most solid.
 * Entry: the task. Exit: nothing.
 */
void GhostFadeStart(Ghost *t) {
    t->alpha = GHOST_FULL;
    t->step = GHOST_STEP;
    SpriteOpen(&t->sprite, 7);
    SpritePlay(&t->sprite, ONE, 0, -1);
    TaskSetEnd(GhostFadeEnd);
    TaskSetStep(GhostFadeUpdate);
}

/*
 * @routine 80006CBC GhostFadeUpdate
 * WHAT IT DOES: Fades the ghost and draws it at its actor, until the actor ends.
 * HOW: By itself it goes to and fro between 100 and 200; signal 1 makes it vanish, signal 2 come back and then go on by itself. The original's slip stays: when it is back the top value goes into its step instead of how solid it is, so the next step jumps.
 * Entry: the task. Exit: nothing.
 */
void GhostFadeUpdate(Ghost *t) {
    s32 x;
    s32 y;
    s32 z;

    if (t->actor->ended == 1) {
        TaskEnd();
        return;
    }
    switch (t->actor->signal) {
    case 0:
    default:
        t->alpha += TickPart(t->step);
        if (!TickLast()) {
            break;
        }
        if (t->alpha > GHOST_FULL) {
            t->step = -GHOST_STEP;
        } else if (t->alpha < GHOST_LOW) {
            t->step = GHOST_STEP;
        }
        break;
    case 1:
        t->alpha -= TickPart(GHOST_STEP);
        if (t->alpha < 0) {
            t->alpha = 0;
        }
        break;
    case 2:
        t->alpha += TickPart(GHOST_STEP / 2);
        if (t->alpha > GHOST_FULL && TickLast()) {
            t->step = GHOST_FULL;
            t->actor->signal = 0;
        }
        break;
    }
    x = t->actor->at.t.x;
    y = t->actor->at.t.y;
    z = t->actor->at.t.z;
    if (TickWhole()) {
        SpriteAdvance(&t->sprite, ONE);
    }
    if (t->actor->visible && t->actor->shown) {
        SpriteDrawFaded(&t->sprite, t->actor->view->number, x, y, z, ONE, ONE, 0, 0, t->alpha >> 16);
    }
}

/*
 * @routine 80006E44 GhostFadeEnd
 * WHAT IT DOES: Gives the ghost's memory back.
 * HOW: Hands the sprite on.
 * Entry: the task. Exit: nothing.
 */
void GhostFadeEnd(Ghost *t) {
    SpriteClose(&t->sprite);
}

/*
 * @routine 80006E60 ItemBoxRockStart
 * WHAT IT DOES: Starts the item box's own task.
 * HOW: Loads the actor's files once more for the box it moves.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxRockStart(Box *t) {
    t->part.at = identity_matrix;
    t->part.shapes = ActorLoadLists(t->actor);
    t->part.pictures = ActorLoadTextures(t->actor);
    t->part.paint = NULL;
    t->part.lists = &item_box_lists;
    t->rock = 0;
    t->stretch = 0;
    TaskSetEnd(ItemBoxRockEnd);
    TaskSetStep(ItemBoxRockUpdate);
}

/*
 * @routine 80006EE0 ItemBoxRockUpdate
 * WHAT IT DOES: Stretches and rocks the item box and draws it, until its actor ends.
 * HOW: Two waves, the stretching one twice as fast.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxRockUpdate(Box *t) {
    Xform turn;
    s32 high;
    s16 angle;

    turn = identity_matrix;
    if (t->actor->ended == 1) {
        TaskEnd();
        return;
    }
    high = (Sine(t->stretch) * 307 >> 8) + 0x3000;
    angle = (Sine(t->rock) >> 7) * 6;
    TurnZ(&turn, angle);
    TurnScale(&turn, 0x2000, high, 0x2000);
    XformJoin(&turn, &t->actor->at, &t->part.at);
    t->part.at.t.y += 0x33333;
    ActorDrawModel(t->actor, &t->part);
    t->rock = (t->rock + TickPart(0xB6)) & 0x1FFF;
    t->stretch = (t->stretch + TickPart(0x16C)) & 0x1FFF;
}

/*
 * @routine 80007030 ItemBoxRockEnd
 * WHAT IT DOES: Gives the item box's memory back.
 * HOW: Frees both files.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxRockEnd(Box *t) {
    t->part.shapes = BlockFree(t->part.shapes);
    t->part.pictures = BlockFree(t->part.pictures);
}
