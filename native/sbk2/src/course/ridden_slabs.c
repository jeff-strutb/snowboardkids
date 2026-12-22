/* The slabs that stand on some courses: a rider can ride on top of one, and is
 * pushed off its sides. */
#include "course_things.h"

/* where a slab stands and how large it is, in whole units */
typedef struct SlabPlace {
    /* 0x00 */ ModelLists *lists;
    /* 0x04 */ s32 part;
    /* 0x08 */ Vec3i at;
    /* 0x14 */ u16 pitch;
    /* 0x16 */ u16 turn;
    /* 0x18 */ s16 left;
    /* 0x1A */ s16 right;
    /* 0x1C */ s16 bottom;
    /* 0x1E */ s16 top;
    /* 0x20 */ s16 back;
    /* 0x22 */ s16 front;
} SlabPlace; /* 0x24 */

typedef struct Slab {
    /* 0x00 */ Model model;
    /* 0x3C */ s16 number;
} Slab;
TASK_FITS(Slab);

enum { UNIT = 16, SIDE = 0xC0000 }; /* how wide a rider is at the sides */
enum { ON_SLAB = 0x20000 };         /* in rider_flags */

extern SlabPlace ridden_slab_places[];

/*
 * @routine 800440B4 RiddenSlabInit
 * WHAT IT DOES: Puts a slab in its place.
 * HOW: The table gives its model, its place and how it is turned.
 * Entry: its work. Exit: nothing.
 */
void RiddenSlabInit(Slab *slab) {
    Race *race;

    race = SceneMemory();
    TurnXY(&slab->model.at, ridden_slab_places[slab->number].pitch, ridden_slab_places[slab->number].turn);
    slab->model.at.t = ridden_slab_places[slab->number].at;
    slab->model.lists = ridden_slab_places[slab->number].lists + ridden_slab_places[slab->number].part;
    slab->model.shapes = CourseLoadPlainFile(race->course);
    slab->model.pictures = CourseLoadThirdFile(race->course);
    slab->model.paint = NULL;
    TaskSetEnd(RiddenSlabFree);
    TaskRunStep(RiddenSlabCarry);
}

/*
 * @routine 800441A4 RiddenSlabCarry
 * WHAT IT DOES: Carries the riders on a slab, pushes them off its sides, and draws it.
 * HOW: Brings each rider's place into the slab's own directions. One no deeper than 16 units under the top is lifted onto it and gets its slope in slab_pitch and slab_turn; one down to 32 units under it is pushed out at the nearer side. A boss is left alone.
 * Entry: its work. Exit: nothing.
 */
void RiddenSlabCarry(Slab *slab) {
    Race *race;
    Player *p;
    Vec3i in;
    Vec3i out;
    s32 over;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        p = &race->riders[i];
        if (p->boss != 0) {
            continue;
        }
        PointSeenFrom(&p->place, &slab->model.at, &in);
        in.y -= ridden_slab_places[slab->number].top << UNIT;
        if (in.z < ridden_slab_places[slab->number].back << UNIT || in.z > ridden_slab_places[slab->number].front << UNIT) {
            continue;
        }
        if (p->hurt_flags == 0 && in.y > -0x100000 && in.y <= 0 && in.x >= ridden_slab_places[slab->number].left << UNIT
            && in.x <= ridden_slab_places[slab->number].right << UNIT) {
            in.x = -in.x;
            in.y = -in.y;
            in.z = 0;
            PointTurn(&in, &slab->model.at, &out);
            p->place.x += out.x;
            p->place.y += out.y;
            p->place.z += out.z;
            in.y = 0;
            PointTurn(&in, &slab->model.at, &out);
            p->last_place.x += out.x;
            p->last_place.y += out.y;
            p->last_place.z += out.z;
            p->rider_flags |= ON_SLAB;
            p->slab_pitch = ridden_slab_places[slab->number].pitch;
            p->slab_turn = ridden_slab_places[slab->number].turn;
        } else if (in.y > -0x200000 && in.y <= 0) {
            if (in.x > 0) {
                over = in.x - SIDE;
                in.x = over - (ridden_slab_places[slab->number].right << UNIT);
                if (in.x < 0) {
                    in.x = -in.x;
                    in.y = 0;
                    in.z = 0;
                    PointTurn(&in, &slab->model.at, &out);
                    p->place.x += out.x;
                    p->place.y += out.y;
                    p->place.z += out.z;
                }
            } else {
                over = in.x + SIDE;
                in.x = over - (ridden_slab_places[slab->number].left << UNIT);
                if (in.x > 0) {
                    in.x = -in.x;
                    in.y = 0;
                    in.z = 0;
                    PointTurn(&in, &slab->model.at, &out);
                    p->place.x += out.x;
                    p->place.y += out.y;
                    p->place.z += out.z;
                }
            }
        }
    }
    for (i = 0; i < VIEWS; i++) {
        FullModelShow(i, &slab->model);
    }
}

/*
 * @routine 80044500 RiddenSlabFree
 * WHAT IT DOES: Gives a slab's files back when it ends.
 * HOW: The shapes and the pictures.
 * Entry: its work. Exit: nothing.
 */
void RiddenSlabFree(Slab *slab) {
    slab->model.shapes = BlockFree(slab->model.shapes);
    slab->model.pictures = BlockFree(slab->model.pictures);
}

/*
 * @routine 80044538 RiddenSlabMake
 * WHAT IT DOES: Makes a slab.
 * HOW: A task of kind 0 that runs before the riders are drawn.
 * Entry: its number in the table. Exit: nothing.
 */
void RiddenSlabMake(s32 number) {
    Slab *slab;

    slab = TaskStart(RiddenSlabInit, 0, 0, 0x32);
    if (slab != NULL) {
        slab->number = number;
    }
}
