/* sbk.h: what every file of the game shares: the machine's types, the object
 * list, the riders. */
#ifndef SBK_H
#define SBK_H

#include "ultra.h"
#include "gbi.h"

typedef struct { s32 x, y, z; } Vec3i;
typedef struct { s16 x, y, z; } Vec3s;

/* A turn and a place: a 3 by 3 matrix of 4.12 fixed point and a translation. */
typedef struct Xform {
    s16 m[3][3];
    s32 x, y, z;
} Xform; /* 0x20 */

/* One entry of the object list. Everything that acts by itself (a menu's
 * cursor, a sign, a snowflake, a shot) is one: the list calls update once a
 * frame, and an object changes what it does by changing update. What lies in
 * work means what the object's own routines make of it, so each file declares
 * its objects as a record of its own that starts with OBJECT_HEAD. */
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
    s32 work[0x40]; /* 0x18 */
} Object; /* 0x118 */

#include "player.h"

#endif
