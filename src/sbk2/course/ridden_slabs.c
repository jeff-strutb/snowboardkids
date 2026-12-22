/* The slabs that stand on some courses: a rider can ride on top of one, and is
 * pushed off its sides. */
#include "sbk2.h"

/* a view of the frame: what part of the screen it covers and what is drawn into it */
typedef struct View {
    s32 pad000[0x76];
} View; /* 0x1D8 */

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ View *screen;       /* the whole screen */
    /* 0x04 */ View *panels;       /* one view for each person playing: the display, */
    /* 0x08 */ View *worlds;       /* the course, */
    /* 0x0C */ View *skies;        /* and what lies behind it */
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 *snapshots;      /* the demo's riders as they were at its cuts */
    /* 0x18 */ void *pad18;
    /* 0x1C */ void *pad1C;
    /* 0x20 */ void *pad20;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ u8 *pad28;
    /* 0x2C */ s32 targets;
    /* 0x30 */ void *ground[5];
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ u8 *pad48;
    /* 0x4C */ s32 timer;
    /* 0x50 */ u32 frame;
    /* 0x54 */ s32 pad54;
    /* 0x58 */ s16 pad58;
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 demo_ends;
    /* 0x62 */ u8 pad62;
    /* 0x63 */ u8 pad63;
    /* 0x64 */ u8 order[4];
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice;
    /* 0x78 */ s8 pad78;
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 results;
    /* 0x7D */ u8 lost;
    /* 0x7E */ u8 pad7E;
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 pad80[2];
    /* 0x82 */ u8 snapshot;
    /* 0x83 */ u8 pad83;
    /* 0x84 */ u8 pad84;
    /* 0x85 */ u8 shot;
    /* 0x86 */ u8 boss;
    /* 0x87 */ u8 pad87;
} Race; /* 0x88 */

/* what a model is drawn from: its lists, one for each of the passes */
typedef struct ModelParts {
    /* 0x0 */ void *unk0;
    /* 0x4 */ void *solid;
    /* 0x8 */ void *clear;
    /* 0xC */ void *overlay;
} ModelParts; /* 0x10 */

/* a model that stands in the course */
typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *lists;
    /* 0x28 */ void *textures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 pad30;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} Model; /* 0x3C */

/* where a slab stands and how large it is, in whole units */
typedef struct SlabPlace {
    /* 0x00 */ ModelParts *parts;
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

enum { UNIT = 16, SIDE = 0xC0000 }; /* how wide a rider is at the sides */
enum { ON_SLAB = 0x20000 };         /* in rider_flags */

extern SlabPlace ridden_slab_places[];

void *TaskStart();
void TaskRunStep();
void TaskSetEnd();
void *CourseLoadPlainFile();
void *CourseLoadThirdFile();
void FullModelShow();
void TurnXY(void *turn, u16 pitch, u16 angle);
void PointTurn();
void PointSeenFrom();
void RiddenSlabCarry(Slab *slab);
void RiddenSlabFree(Slab *slab);

/*
 * @routine 800440B4 RiddenSlabInit
 * WHAT IT DOES: Puts a slab in its place.
 * HOW: The table gives its model, its place and how it is turned.
 * Entry: its work. Exit: nothing.
 */
void RiddenSlabInit(Slab *slab) {
    Race *race;

    race = SceneMemory();
    TurnXY(&slab->model.place, ridden_slab_places[slab->number].pitch, ridden_slab_places[slab->number].turn);
    slab->model.place.t = ridden_slab_places[slab->number].at;
    slab->model.parts = ridden_slab_places[slab->number].parts + ridden_slab_places[slab->number].part;
    slab->model.lists = CourseLoadPlainFile(race->course);
    slab->model.textures = CourseLoadThirdFile(race->course);
    slab->model.more_pictures = 0;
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
        p = &race->players[i];
        if (p->boss != 0) {
            continue;
        }
        PointSeenFrom(&p->place_x, &slab->model.place, &in);
        in.y -= ridden_slab_places[slab->number].top << UNIT;
        if (in.z < ridden_slab_places[slab->number].back << UNIT || in.z > ridden_slab_places[slab->number].front << UNIT) {
            continue;
        }
        if (p->hurt_flags == 0 && in.y > -0x100000 && in.y <= 0 && in.x >= ridden_slab_places[slab->number].left << UNIT
            && in.x <= ridden_slab_places[slab->number].right << UNIT) {
            in.x = -in.x;
            in.y = -in.y;
            in.z = 0;
            PointTurn(&in, &slab->model.place, &out);
            p->place_x += out.x;
            p->place_y += out.y;
            p->place_z += out.z;
            in.y = 0;
            PointTurn(&in, &slab->model.place, &out);
            p->last_place_x += out.x;
            p->last_place_y += out.y;
            p->last_place_z += out.z;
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
                    PointTurn(&in, &slab->model.place, &out);
                    p->place_x += out.x;
                    p->place_y += out.y;
                    p->place_z += out.z;
                }
            } else {
                over = in.x + SIDE;
                in.x = over - (ridden_slab_places[slab->number].left << UNIT);
                if (in.x > 0) {
                    in.x = -in.x;
                    in.y = 0;
                    in.z = 0;
                    PointTurn(&in, &slab->model.place, &out);
                    p->place_x += out.x;
                    p->place_y += out.y;
                    p->place_z += out.z;
                }
            }
        }
    }
    for (i = 0; i < 4; i++) {
        FullModelShow(i, &slab->model);
    }
}

/*
 * @routine 80044500 RiddenSlabFree
 * WHAT IT DOES: Gives a slab's files back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void RiddenSlabFree(Slab *slab) {
    slab->model.lists = BlockFree(slab->model.lists);
    slab->model.textures = BlockFree(slab->model.textures);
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
