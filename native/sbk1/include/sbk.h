/* sbk.h: what every file of the game shares: the plain types, drawing, the
 * object list, the riders, the loaded files, and one prototype of every
 * function. */
#ifndef SBK_H
#define SBK_H

#include "types.h"
#include "tick.h"
#include "gbi.h"

typedef struct { s32 x, y, z; } Vec3i;
typedef struct { s16 x, y, z; } Vec3s;

/* A turn and a place: a 3 by 3 matrix of 4.12 fixed point and a translation. */
typedef struct Xform {
    s16 m[3][3];
    s32 x, y, z;
} Xform;

/* One entry of the object list. Everything that acts by itself (a menu's
 * cursor, a sign, a snowflake, a shot) is one: the list calls update once a
 * frame, and an object changes what it does by changing update. What lies in
 * work means what the object's own routines make of it, so each file declares
 * its objects as a record of its own that starts with OBJECT_HEAD, and says
 * OBJECT_FITS(record) after it. */
#define OBJECT_HEAD(T)                                                        \
    struct Object *prev;                                                      \
    struct Object *next;                                                      \
    void (*update)(struct T *);                                               \
    u16 pool;     /* the budget it was taken from, 0 to 6 */                  \
    u16 priority; /* the list is kept in this order, high first */            \
    u16 arg;      /* what its maker told it */                                \
    u16 pad12;                                                                \
    u16 drawn;    /* 0 at the start of each pass over the list */             \
    u16 active

typedef struct Object {
    OBJECT_HEAD(Object);
    s32 work[0xA0]; /* room for the largest record, whose pointers are 8 bytes */
} Object;

#define OBJECT_FITS(T) _Static_assert(sizeof(T) <= sizeof(Object), #T " is larger than an object")

/* One of the game's tasks (system/game_tasks.c). A file that keeps numbers of its
 * own in the running task declares a record that starts with TASK_HEAD, and says
 * TASK_FITS(record) after it. */
#define TASK_HEAD                                                             \
    struct GameTask *prev;                                                    \
    struct GameTask *next;                                                    \
    void (*step[3])(void); /* called in this order, NULL for none */          \
    u8 priority;           /* the list is kept in this order, high first */   \
    u8 id;                                                                    \
    u16 state

typedef struct GameTask {
    TASK_HEAD;
    s32 work[4];
} GameTask;

#define TASK_FITS(T) _Static_assert(sizeof(T) <= sizeof(GameTask), #T " is larger than a task")

#include "player.h"
#include "save.h"
#include "files.h"
#include "records.h"
#include "functions.h"
#include "models.h"
#include "machine.h"

#ifndef SBK_RAW_NAMES  /* (the files that define them) */
/* Routines that take a record of their own are handed over as what the lists
 * keep: a pointer to a record is one, whatever the record. (Every host the game
 * is built for passes them alike.) */
#define ObjectSetUpdate(o, f)               (ObjectSetUpdate)((Object *)(o), (void (*)(Object *))(f))
#define ObjectMake(f, pool, pri)            (ObjectMake)((void (*)(Object *))(f), pool, pri)
#define ObjectMakeRaw(f, pool, pri)         (ObjectMakeRaw)((void (*)(Object *))(f), pool, pri)
#define ObjectMakeWithArg(f, pool, pri, arg) \
    (ObjectMakeWithArg)((void (*)(Object *))(f), pool, pri, arg)
#define ObjectMakeRawWithArg(f, pool, pri, arg) \
    (ObjectMakeRawWithArg)((void (*)(Object *))(f), pool, pri, arg)
#define ObjectFree(o)                       (ObjectFree)((Object *)(o))
#define DrawQueueAdd(list, f, arg) \
    (DrawQueueAdd)(list, (void (*)(void *))(f), arg)
#endif

#endif
