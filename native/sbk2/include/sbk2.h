/* sbk2.h: what every file of the game shares: the plain types, drawing, the scenes and
 * their tasks, the records several files use, and one prototype of every function. */
#ifndef SBK2_H
#define SBK2_H

#include "types.h"
#include "gbi.h"

typedef struct { s32 x, y, z; } Vec3i;
typedef struct { s16 x, y, z; } Vec3s;

/* A turn and a place: a 3 by 3 matrix of fixed point and a translation. */
typedef struct Xform {
    s16 m[3][3];
    Vec3i t;
} Xform;

/* What a scene or a task is about to do. */
enum { STATE_NEW = 0, STATE_RUN = 1, STATE_END = 2, STATE_LOAD = 3, STATE_LOAD_THEN_END = 4 };

/* A task: one thing in a scene that acts by itself (a menu's cursor, a rider, a
 * snowflake). The scene calls update in every tick with the task's work, and a
 * task changes what it does by changing update (TaskSetStep). What lies in
 * work means what the task's own routines make of it, so each file declares its
 * tasks as records of its own, its routines take a pointer to one, and
 * TASK_FITS(record) stands after it. */
typedef struct Task {
    struct Task *prev;
    struct Task *next;
    struct Task *next_free;
    u8 kind;                /* the budget it was taken from, 0 to 7 */
    u8 id;                  /* what its maker calls it */
    u8 state;
    u8 priority;            /* the list is kept in this order, low first */
    u8 again;               /* run once more in this tick */
    u8 waits;               /* it holds a file that is being loaded */
    u8 loading;             /* it waits for the next whole step */
    void (*update)(void *work);
    void (*on_end)(void *work);
    _Alignas(16) void *work[0x80]; /* room for the largest record, whose pointers are 8 bytes */
} Task;

#define TASK_FITS(T) _Static_assert(sizeof(T) <= sizeof(((Task *)0)->work), #T " is larger than a task's work")

/* A scene: a screen or a part of the game with its own tasks and memory. */
typedef struct Scene {
    struct Scene *prev;
    struct Scene *next;
    struct Scene *next_free;
    struct Scene *parent;
    void (*update)(void);
    void (*on_end)(void);
    u8 state;
    u8 priority;
    u8 mark;                /* set and cleared, looked at by nothing known */
    u8 again;
    u8 loading;             /* it waits for the next whole step */
    s32 ended;              /* it has ended and goes with the next whole step */
    void *work;             /* its own memory (SceneGetMemory) */
    Task *pool;             /* its tasks' memory */
    Task *tasks;            /* the running ones */
    Task *free;
    s16 budget[8];          /* how many more tasks of each kind it may have */
    s16 pool_size;
    s16 result;             /* what a child scene told it */
    s16 children;
} Scene;

/* A routine as the lists keep it: it takes a pointer to a record of its own. */
typedef void (*TaskRoutine)(void *work);
typedef void (*DrawRoutine)(void *arg);

#include "draw.h"
#include "tick.h"
#include "machine.h"
#include "save.h"
#include "sound.h"
/* the other areas' records */
#if __has_include("files.h")
#include "files.h"
#endif
#if __has_include("actor.h")
#include "actor.h"
#endif
#include "player.h"
#if __has_include("race.h")
#include "race.h"
#endif

#include "functions.h"

#ifndef SBK_RAW_NAMES  /* (the files that define them) */
/* Routines are handed over with whatever record they take: a pointer to a record is
 * one, whatever the record, and every host the game is built for passes them alike. */
#define TaskStart(f, kind, id, priority)    (TaskStart)((TaskRoutine)(f), kind, id, priority)
#define TaskSetStep(f)                      (TaskSetStep)((TaskRoutine)(f))
#define TaskRunStep(f)                      (TaskRunStep)((TaskRoutine)(f))
#define TaskSetEnd(f)                       (TaskSetEnd)((TaskRoutine)(f))
#define DrawAdd(view, layer, f, arg)        (DrawAdd)(view, layer, (DrawRoutine)(f), arg)
#define DrawAddToView(view, layer, f, arg)  (DrawAddToView)(view, layer, (DrawRoutine)(f), arg)
#define DrawAddToGroup(group, layer, f, arg) (DrawAddToGroup)(group, layer, (DrawRoutine)(f), arg)
#endif

#endif
