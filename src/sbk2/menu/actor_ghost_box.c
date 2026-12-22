/* The ghost and the item box among the actors: one fades in and out, the other
 * stretches and rocks. */
#include "sbk2.h"

#define ONE 0x10000

enum { GHOST_FULL = 0xC80000, GHOST_LOW = 0x640000, GHOST_STEP = 0x80000 };

typedef struct View {
    u8 pad00[0x16];
    /* 0x16 */ u16 number;
} View;

typedef struct Actor {
    u8 pad000[0xC];
    /* 0x00C */ s16 kind;
    u8 pad00E[2];
    /* 0x010 */ View *view;
    u8 pad014[4];
    /* 0x018 */ Xform at;
    u8 pad038[4];
    /* 0x03C */ s8 ended;
    /* 0x03D */ s8 signal;    /* what this task is told to do */
    /* 0x03E */ s8 times;
    /* 0x03F */ s8 shown;
    /* 0x040 */ s32 pad40;
    /* 0x044 */ s32 lift;
    u8 pad048[0x40];
    /* 0x088 */ s8 visible;
    u8 pad089[0x67];
    /* 0x0F0 */ Xform tilt;
} Actor;

/* A model's display lists, by the order they are drawn in. */
typedef struct ModelLists {
    s32 unk0;
    void *solid;
    void *clear;
    void *over;
} ModelLists;

typedef struct ModelPart {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelLists *lists;
    /* 0x24 */ void *display;
    /* 0x28 */ void *texture;
    /* 0x2C */ void *palette;
    /* 0x30 */ void *matrix;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} ModelPart; /* 0x3C */

typedef struct Sprite {
    void *pictures;
    s16 kind;
    u8 unk6;
    u8 pad07[0x45];
} Sprite; /* 0x4C */

/* the tasks */
typedef struct Ghost {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ Sprite sprite;
    /* 0x50 */ s32 pad50;
    /* 0x54 */ s32 alpha;
    /* 0x58 */ s32 step;
} Ghost;

typedef struct Box {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ ModelPart part;
    /* 0x40 */ s16 rock;
    /* 0x42 */ s16 stretch;
} Box;

extern ModelLists item_box_lists;  /* the box */
extern Xform identity_matrix;       /* no turn, at the origin */

void *ActorLoadLists(Actor *a);
void *ActorLoadTextures(Actor *a);
void ActorDrawModel(Actor *a, ModelPart *part);
void SpriteOpen(Sprite *sprite, s16 kind);
void SpriteClose(Sprite *sprite);
void SpritePlay(Sprite *sprite, s32 speed, s16 row, s16 times);
s32 SpriteAdvance(Sprite *sprite, s32 speed);
void SpriteDrawFaded(Sprite *sprite, u16 view, s32 x, s32 y, s32 z, s32 wide, s32 high, s16 angle, u8 flip, u8 alpha);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
s32 Sine(s16 angle);
void TurnZ(Xform *to, u16 angle);
void TurnScale(Xform *at, s16 x, s16 y, s16 z);
void XformJoin(Xform *a, Xform *b, Xform *to);

void GhostFadeUpdate();
void GhostFadeEnd();
void ItemBoxRockUpdate();
void ItemBoxRockEnd();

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
 * HOW: By itself it goes to and fro between 100 and 200; signal 1 makes it vanish, signal 2 come back and then go on by itself. The original's slip stays: when it is back the top value goes into its step instead of how solid it is, so the next frame jumps. Two signs lie on its stack unused.
 * Entry: the task. Exit: nothing.
 */
void GhostFadeUpdate(Ghost *t) {
    s8 sign[2] = { 1, -1 };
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
        t->alpha += t->step;
        if (t->alpha > GHOST_FULL) {
            t->step = -GHOST_STEP;
        } else if (t->alpha < GHOST_LOW) {
            t->step = GHOST_STEP;
        }
        break;
    case 1:
        t->alpha -= GHOST_STEP;
        if (t->alpha < 0) {
            t->alpha = 0;
        }
        break;
    case 2:
        t->alpha += GHOST_STEP / 2;
        if (t->alpha > GHOST_FULL) {
            t->step = GHOST_FULL;
            t->actor->signal = 0;
        }
        break;
    }
    x = t->actor->at.t.x;
    y = t->actor->at.t.y;
    z = t->actor->at.t.z;
    SpriteAdvance(&t->sprite, ONE);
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
    t->part.display = ActorLoadLists(t->actor);
    t->part.texture = ActorLoadTextures(t->actor);
    t->part.palette = NULL;
    t->part.lists = &item_box_lists;
    t->rock = 0;
    t->stretch = 0;
    TaskSetEnd(ItemBoxRockEnd);
    TaskSetStep(ItemBoxRockUpdate);
}

/*
 * @routine 80006EE0 ItemBoxRockUpdate
 * WHAT IT DOES: Stretches and rocks the item box and draws it, until its actor ends.
 * HOW: Two waves, the stretching one twice as fast. Copies the actor's place to its stack without using it.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxRockUpdate(Box *t) {
    Xform turn;
    Xform unused;
    Xform place;
    s32 high;
    s16 angle;

    turn = identity_matrix;
    unused = identity_matrix;
    place = t->actor->at;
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
    t->rock = (t->rock + 0xB6) & 0x1FFF;
    t->stretch = (t->stretch + 0x16C) & 0x1FFF;
}

/*
 * @routine 80007030 ItemBoxRockEnd
 * WHAT IT DOES: Gives the item box's memory back.
 * HOW: Frees both files.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxRockEnd(Box *t) {
    t->part.display = BlockFree(t->part.display);
    t->part.texture = BlockFree(t->part.texture);
}
