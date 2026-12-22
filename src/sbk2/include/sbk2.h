/* sbk2.h: what every file of the game shares: the machine's types, the scenes
 * and their tasks. */
#ifndef SBK2_H
#define SBK2_H

#include "ultra.h"
#include "gbi.h"

typedef struct { s32 x, y, z; } Vec3i;
typedef struct { s16 x, y, z; } Vec3s;

/* A turn and a place: a 3 by 3 matrix of fixed point and a translation. */
typedef struct Xform {
    s16 m[3][3];
    Vec3i t; /* 0x14 */
} Xform; /* 0x20 */

/* What a scene or a task is about to do. */
enum { STATE_NEW = 0, STATE_RUN = 1, STATE_END = 2, STATE_LOAD = 3, STATE_LOAD_THEN_END = 4 };

/* A task: one thing in a scene that acts by itself (a menu's cursor, a rider, a
 * snowflake). The scene calls update once a frame with the task's work, and a
 * task changes what it does by changing update (TaskSetUpdate). What lies in
 * work means what the task's own routines make of it, so each file declares its
 * tasks as records of its own and its routines take a pointer to one. */
typedef struct Task {
    /* 0x00 */ struct Task *prev;
    /* 0x04 */ struct Task *next;
    /* 0x08 */ struct Task *next_free;
    /* 0x0C */ u8 kind;      /* the budget it was taken from, 0 to 7 */
    /* 0x0D */ u8 id;        /* what its maker calls it */
    /* 0x0E */ u8 state;
    /* 0x0F */ u8 priority;  /* the list is kept in this order, low first */
    /* 0x10 */ u8 again;     /* run once more in this frame */
    /* 0x11 */ u8 waits;     /* it holds memory something is being loaded into */
    /* 0x12 */ u8 pad12[2];
    /* 0x14 */ s32 pad14;
    /* 0x18 */ u32 load_order; /* the latest load it waits for */
    /* 0x1C */ void *load;
    /* 0x20 */ void (*update)(void *work);
    /* 0x24 */ void (*on_end)(void *work);
    /* 0x28 */ s32 work[0x40];
} Task; /* 0x128 */

/* A scene: a screen or a part of the game with its own tasks and memory. */
typedef struct Scene {
    /* 0x00 */ struct Scene *prev;
    /* 0x04 */ struct Scene *next;
    /* 0x08 */ struct Scene *next_free;
    /* 0x0C */ struct Scene *parent;
    /* 0x10 */ void (*update)(void);
    /* 0x14 */ void (*on_end)(void);
    /* 0x18 */ u8 state;
    /* 0x19 */ u8 priority;
    /* 0x1A */ u8 mark;
    /* 0x1B */ u8 again;
    /* 0x1C */ s32 ended_at;   /* the frame it ended, while its memory may still be drawn from */
    /* 0x20 */ u32 load_order;
    /* 0x24 */ void *load;
    /* 0x28 */ void *work;     /* its own memory (SceneAlloc) */
    /* 0x2C */ Task *pool;     /* its tasks' memory */
    /* 0x30 */ Task *tasks;    /* the running ones */
    /* 0x34 */ Task *free;
    /* 0x38 */ s16 budget[8];  /* how many more tasks of each kind it may have */
    /* 0x48 */ s16 pool_size;
    /* 0x4A */ s16 result;     /* what a child scene told it */
    /* 0x4C */ s16 children;
    /* 0x4E */ s16 pad4E;
} Scene; /* 0x50 */

#include "player.h"

/* the C library's, in Nintendo's; the game copies even small records with it */
void *memcpy(void *to, const void *from, u32 size);

/* system/scenes.c: the routines most files call */
void *SceneGetMemory(u32 size);
void *SceneMemory(void);
s16 SceneTakeResult(void);
void *LoadPlain();
void *LoadPacked();
void *TaskGetBlock(s32 size);
void *BlockFree(void *block);

#endif
