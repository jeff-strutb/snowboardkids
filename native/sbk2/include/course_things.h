/* course_things.h: what several files of the course's things share. */
#ifndef COURSE_THINGS_H
#define COURSE_THINGS_H
#include "sbk2.h"

enum { VIEWS = 4 };     /* the views of the course; those nobody has take nothing */

/* the flying lift of the second course: its body and its wings (flapping_wings.c, lift_flyer.c) */
typedef struct LiftFlyer {
    /* 0x00 */ Model body;
    /* 0x3C */ Model left_wing;
    /* 0x78 */ Model right_wing;
    /* 0xB4 */ Player *rider;
    /* 0xB8 */ Vec3i speed;     /* before the turn is applied */
    /* 0xC4 */ s16 wait;
    /* 0xC6 */ s16 pitch;
    /* 0xC8 */ u16 turn;
    /* 0xCA */ s16 beat;        /* of its wings */
} LiftFlyer;
TASK_FITS(LiftFlyer);

/* a thing with an arm that rises from the ground (snatching_arms.c); course_gun.c makes them */
typedef struct Snatcher {
    /* 0x00 */ Model body;
    /* 0x3C */ Model arm;
    /* 0x78 */ Xform stand;     /* where it is when it is down */
    /* 0x98 */ Vec3i raised;    /* how far it has come up */
    /* 0xA4 */ s16 swing;       /* of the arm */
    /* 0xA6 */ s16 spot;
    /* 0xA8 */ s16 wait;
} Snatcher;
TASK_FITS(Snatcher);

/* Moves a place by this tick's part of a step's way. */
static inline void PlaceMove(Vec3i *at, const Vec3i *step) {
    at->x += TickPart(step->x);
    at->y += TickPart(step->y);
    at->z += TickPart(step->z);
}

/* Has a model drawn in every view where it can be seen. */
static inline void SeenModelShowAll(Model *model) {
    s32 i;

    for (i = 0; i < VIEWS; i++) {
        SeenModelShow(i, model);
    }
}

/* How many bits a picture's side has, for one that repeats: the zeros its number ends in. */
static inline s32 SideBits(s32 side) {
    s32 bits;

    for (bits = 0; bits < 16; bits++) {
        if (side & 1) {
            break;
        }
        side >>= 1;
    }
    return bits;
}

#endif
