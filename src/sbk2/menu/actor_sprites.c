/* The actors that are pictures instead of models: one that drops small
 * pictures, the butterfly and the flame of a bomb. */
#include "sbk2.h"

#define ONE 0x10000

enum { KIND_BOMB2 = 0x4F, FLUTTER = 0x66666 };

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

typedef struct Sprite {
    void *pictures;
    s16 kind;
    u8 unk6;
    u8 pad07[0x45];
} Sprite; /* 0x4C */

/* the tasks */
typedef struct Drop {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ Sprite sprite;
    /* 0x50 */ Vec3i from;
    /* 0x5C */ Vec3i at;
    /* 0x68 */ s16 time;
    /* 0x6A */ s16 colors;
} Drop;

typedef struct Butterfly {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ Sprite sprite;
    /* 0x50 */ s32 size;
    /* 0x54 */ Vec3i at;         /* seen from its actor */
    /* 0x60 */ Vec3i goal;
    /* 0x6C */ Vec3i speed;
    /* 0x78 */ Vec3i speed_goal;
    /* 0x84 */ Vec3s time;       /* until each axis takes another goal */
    /* 0x8A */ s16 colors;
    /* 0x8C */ u8 flipped;
} Butterfly;

typedef struct Flame {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ Sprite sprite;
} Flame;

void SpriteOpen(Sprite *sprite, s16 kind);
void SpriteClose(Sprite *sprite);
void SpritePlay(Sprite *sprite, s32 speed, s16 row, s16 times);
s32 SpriteAdvance(Sprite *sprite, s32 speed);
void SpriteDraw(Sprite *sprite, u16 view, s32 x, s32 y, s32 z, s32 wide, s32 high, s16 angle, u8 flip);
void SpriteDrawTinted(Sprite *sprite, u16 view, s32 x, s32 y, s32 z, s32 wide, s32 high, s16 angle, u8 flip, u8 alpha, s16 colors);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
u8 RandomNext(void);

void ActorDropUpdate();
void ActorDropEnd();
void ButterflyUpdate();
void ButterflyEnd();
void BombFlameUpdate();
void BombFlameEnd();

/*
 * @routine 800061D0 ActorDropStart
 * WHAT IT DOES: Starts a small picture that falls from an actor. Nothing is known to reach it.
 * HOW: Picks a spot of 8 units around the point its maker set, and one of three colourings.
 * Entry: the task. Exit: nothing.
 */
void ActorDropStart(Drop *t) {
    s32 x;
    s32 z;

    SpriteOpen(&t->sprite, 2);
    SpritePlay(&t->sprite, ONE, 1, -1);
    x = RandomNext() << 11;
    z = RandomNext() << 11;
    t->at.x = x - 0x40000;
    t->at.y = 0;
    t->at.z = z - 0x40000;
    t->colors = RandomNext() % 3 + 2;
    TaskSetEnd(ActorDropEnd);
    TaskSetStep(ActorDropUpdate);
}

/*
 * @routine 8000629C ActorDropUpdate
 * WHAT IT DOES: Lets such a picture fall and draws it, until its time is over or its actor ends.
 * HOW: Falls by 1.28 units a frame.
 * Entry: the task. Exit: nothing.
 */
void ActorDropUpdate(Drop *t) {
    if (t->actor->ended == 1 || t->time < 0) {
        TaskEnd();
    } else {
        t->time--;
        SpriteAdvance(&t->sprite, ONE);
        if (t->actor->visible && t->actor->shown) {
            SpriteDrawTinted(&t->sprite, t->actor->view->number, t->from.x + t->at.x, t->from.y + t->at.y, t->from.z + t->at.z, 0x18000, 0x18000, 0, 0, 255, t->colors);
        }
        t->at.y -= 0x147AE;
    }
}

/*
 * @routine 80006398 ActorDropEnd
 * WHAT IT DOES: Gives such a picture's memory back.
 * HOW: Hands the sprite on.
 * Entry: the task. Exit: nothing.
 */
void ActorDropEnd(Drop *t) {
    SpriteClose(&t->sprite);
}

/*
 * @routine 800063B4 ButterflyStart
 * WHAT IT DOES: Starts the butterfly's own task.
 * HOW: Loads its sprite; it starts at its actor and stands still.
 * Entry: the task. Exit: nothing.
 */
void ButterflyStart(Butterfly *t) {
    SpriteOpen(&t->sprite, 2);
    SpritePlay(&t->sprite, ONE, 0, -1);
    t->size = ONE;
    t->at.x = t->at.y = t->at.z = 0;
    t->speed.x = t->speed.y = t->speed.z = 0;
    t->speed_goal.x = t->speed_goal.y = t->speed_goal.z = 0;
    t->time.x = t->time.y = t->time.z = 0;
    t->colors = 0;
    t->flipped = 0;
    TaskSetEnd(ButterflyEnd);
    TaskSetStep(ButterflyUpdate);
}

/*
 * @routine 80006458 ButterflyUpdate
 * WHAT IT DOES: Lets the butterfly flutter around its actor and draws it, until the actor ends.
 * HOW: Every 4 to 35 frames each axis takes a new goal within 6.4 units and the speed that leads there; the real speed follows that one by a quarter each frame, and the place stands still in the frame the goal changes. Signal 1 turns it to the other side, 2 and 3 choose its colours.
 * Entry: the task. Exit: nothing.
 */
void ButterflyUpdate(Butterfly *t) {
    s8 sign[2] = { 1, -1 };
    s32 dx;
    s32 dy;
    s32 dz;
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
        t->flipped = 0;
        break;
    case 1:
        t->flipped = 1;
        break;
    case 2:
        t->colors = 0;
        break;
    case 3:
        t->colors = 1;
        break;
    }
    if (t->time.x < 0) {
        t->time.x = (RandomNext() & 0x1F) + 4;
        t->goal.x = sign[RandomNext() & 1] * ((RandomNext() << 16) % FLUTTER);
        t->speed_goal.x = (t->goal.x - t->at.x) / t->time.x;
    } else {
        t->at.x += t->speed.x;
    }
    if (t->time.y < 0) {
        t->time.y = (RandomNext() & 0x1F) + 4;
        t->goal.y = sign[RandomNext() & 1] * ((RandomNext() << 16) % FLUTTER);
        t->speed_goal.y = (t->goal.y - t->at.y) / t->time.y;
    } else {
        t->at.y += t->speed.y;
    }
    if (t->time.z < 0) {
        t->time.z = (RandomNext() & 0x1F) + 4;
        t->goal.z = sign[RandomNext() & 1] * ((RandomNext() << 16) % FLUTTER);
        t->speed_goal.z = (t->goal.z - t->at.z) / t->time.z;
    } else {
        t->at.z += t->speed.z;
    }
    dx = (t->speed_goal.x - t->speed.x) / 4;
    dy = (t->speed_goal.y - t->speed.y) / 4;
    dz = (t->speed_goal.z - t->speed.z) / 4;
    t->speed.x += dx;
    t->speed.y += dy;
    t->speed.z += dz;
    if (dx == 0) {
        t->speed.x = t->speed_goal.x;
    }
    if (dy == 0) {
        t->speed.y = t->speed_goal.y;
    }
    if (dz == 0) {
        t->speed.z = t->speed_goal.z;
    }
    t->time.x--;
    t->time.y--;
    t->time.z--;
    x = t->actor->at.t.x + t->at.x;
    y = t->actor->at.t.y + t->at.y;
    z = t->actor->at.t.z + t->at.z;
    SpriteAdvance(&t->sprite, ONE);
    if (t->actor->visible && t->actor->shown) {
        SpriteDrawTinted(&t->sprite, t->actor->view->number, x, y, z, t->size, t->size, 0, t->flipped, 255, t->colors);
    }
}

/*
 * @routine 80006924 ButterflyEnd
 * WHAT IT DOES: Gives the butterfly's memory back.
 * HOW: Hands the sprite on.
 * Entry: the task. Exit: nothing.
 */
void ButterflyEnd(Butterfly *t) {
    SpriteClose(&t->sprite);
}

/*
 * @routine 80006940 BombFlameStart
 * WHAT IT DOES: Starts the flame of a bomb.
 * HOW: The second kind of bomb has a sprite of its own.
 * Entry: the task. Exit: nothing.
 */
void BombFlameStart(Flame *t) {
    if (t->actor->kind == KIND_BOMB2) {
        SpriteOpen(&t->sprite, 6);
    } else {
        SpriteOpen(&t->sprite, 3);
    }
    SpritePlay(&t->sprite, ONE, 0, -1);
    TaskSetEnd(BombFlameEnd);
    TaskSetStep(BombFlameUpdate);
}

/*
 * @routine 800069B4 BombFlameUpdate
 * WHAT IT DOES: Plays a bomb's flame and draws it at its actor, until the actor ends.
 * HOW: Has the two signs of ButterflyUpdate on its stack without using them.
 * Entry: the task. Exit: nothing.
 */
void BombFlameUpdate(Flame *t) {
    s8 sign[2] = { 1, -1 };
    s32 x;
    s32 y;
    s32 z;

    if (t->actor->ended == 1) {
        TaskEnd();
        return;
    }
    x = t->actor->at.t.x;
    y = t->actor->at.t.y;
    z = t->actor->at.t.z;
    SpriteAdvance(&t->sprite, ONE);
    if (t->actor->visible && t->actor->shown) {
        SpriteDraw(&t->sprite, t->actor->view->number, x, y, z, ONE, ONE, 0, 0);
    }
}

/*
 * @routine 80006A88 BombFlameEnd
 * WHAT IT DOES: Gives the flame's memory back.
 * HOW: Hands the sprite on.
 * Entry: the task. Exit: nothing.
 */
void BombFlameEnd(Flame *t) {
    SpriteClose(&t->sprite);
}
