/* The snowmen that stand along a course in the shooting game. */
#include "sbk.h"

typedef struct Target {
    s16 there;       /* 0 shot down, -1 ends the list */
    s16 pad02;
    Vec3i pos;       /* 0x04 */
    s16 facing;      /* 0x10 */
    s16 pad12;
} Target; /* 0x14 */

typedef struct TargetField {
    OBJECT_HEAD(TargetField);
    Mtx *mtx;        /* one for each */
    s16 count;
} TargetField;
OBJECT_FITS(TargetField);

#define MATRICES_BLOCK 38
#define SNOWMAN_MODEL snowman_dl
#define SNOWMAN_RADIUS 0xE0000
#define PIECES 8

extern s16 course;                    /* the course being raced */
extern Target *target_snowman_lists[];              /* the snowmen of each course */

/*
 * @routine 80065FD8 TargetSnowmenDraw
 * WHAT IT DOES: Draws the snowmen that still stand and are near the view.
 * HOW: Goes through the list, each with the matrix of its place in it.
 * Entry: the snowmen. Exit: nothing.
 */
void TargetSnowmenDraw(TargetField *o) {
    Target *target;
    s32 i;

    i = 0;
    for (target = target_snowman_lists[course]; target->there != -1; target++) {
        if (target->there != 0 && ViewDrawsPoint(&target->pos)) {
            gSPMatrix(gfx_next++, &o->mtx[i], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, SNOWMAN_MODEL);
        }
        i++;
    }
}

/*
 * @routine 80066158 TargetSnowmenUpdate
 * WHAT IT DOES: Makes the snowmen solid and has the first rider's shots knock
 *   them down, in a pause too.
 * HOW: For each that stands goes through the shots under way (a list from
 *   shots); one whose ball touches the snowman's, 14 units up, is spent, the
 *   snowman flies into eight pieces and the count goes up. Tests the box before
 *   the distance.
 * Entry: the snowmen. Exit: riders[0].targets_hit.
 */
void TargetSnowmenUpdate(TargetField *o) {
    Target *target;
    ShotNode *shot;
    s32 reach;
    s32 dx;
    s32 dy;
    s32 dz;
    s32 i;

    for (target = target_snowman_lists[course]; target->there != -1; target++) {
        if (target->there != 0) {
            TouchPushRiders(&target->pos, SNOWMAN_RADIUS, 0x100000, 2);
            for (shot = riders[0].shots; shot != NULL; shot = shot->next) {
                if (shot->hit == 0) {
                    reach = shot->radius + SNOWMAN_RADIUS;
                    dx = shot->pos.x - target->pos.x;
                    if (dx < reach && -reach < dx) {
                        dy = shot->pos.y - target->pos.y - SNOWMAN_RADIUS;
                        if (dy < reach && -reach < dy) {
                            dz = shot->pos.z - target->pos.z;
                            if (dz < reach && -reach < dz) {
                                if (SquareRoot((s64)dx * dx + (s64)dy * dy + (s64)dz * dz) < reach) {
                                    shot->hit = 1;
                                    for (i = 0; i < PIECES; i++) {
                                        PieceMakeSnow(target->pos.x, target->pos.y + 0x70000, target->pos.z, i);
                                    }
                                    target->there = 0;
                                    riders[0].targets_hit++;
                                    break;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    DrawQueueAdd(&scene_draw_list_2, TargetSnowmenDraw, o);
}

/*
 * @routine 800663C8 TargetSnowmenReset
 * WHAT IT DOES: Stands all snowmen up and makes their matrices.
 * HOW: A twelfth of the model's size, each facing its way.
 * Entry: the snowmen. Exit: nothing.
 */
void TargetSnowmenReset(TargetField *o) {
    Xform turn;
    Target *target;
    s32 i;

    target = target_snowman_lists[course];
    for (i = 0; i < o->count; i++) {
        TurnY(&turn, target->facing);
        turn.m[0][0] /= 12;
        turn.m[0][1] /= 12;
        turn.m[0][2] /= 12;
        turn.m[1][0] /= 12;
        turn.m[1][1] /= 12;
        turn.m[1][2] /= 12;
        turn.m[2][0] /= 12;
        turn.m[2][1] /= 12;
        turn.m[2][2] /= 12;
        turn.x = target->pos.x;
        turn.y = target->pos.y;
        turn.z = target->pos.z;
        MatrixFromXform(&turn, &o->mtx[i]);
        target->there = 1;
        target++;
    }
}

/*
 * @routine 800666B0 TargetSnowmenInit
 * WHAT IT DOES: Sets a course's snowmen up.
 * HOW: Counts them and gets memory for their matrices. A course with none keeps
 *   coming here every frame, to no effect.
 * Entry: the snowmen. Exit: how many there are, in riders[0].targets_in_all too.
 */
void TargetSnowmenInit(TargetField *o) {
    Target *target;
    s32 count;

    count = 0;
    target = target_snowman_lists[course];
    while (target->there != -1) {
        count++;
        target++;
    }
    riders[0].targets_in_all = count;
    o->count = count;
    if (count != 0) {
        loaded_blocks[MATRICES_BLOCK] = MemoryTake(count * sizeof(Mtx));
        o->mtx = MemoryAddress(loaded_blocks[MATRICES_BLOCK]);
        TargetSnowmenReset(o);
        ObjectSetUpdate(o, TargetSnowmenUpdate);
    }
}
