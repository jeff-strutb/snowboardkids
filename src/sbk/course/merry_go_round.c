/* A merry-go-round beside a course: half of its horses go up when the others
 * go down. */
#include "sbk.h"

extern u8 carousel_dl[];
extern u8 carousel_first_horses_dl[];
extern u8 carousel_second_horses_dl[];

typedef struct MerryGoRound {
    OBJECT_HEAD(MerryGoRound); /* arg is the place in the table */
    Vec3i pos;       /* 0x18 */
    Mtx *base_mtx;   /* 0x24 */
    Mtx *left_mtx;   /* 0x28 */
    Mtx *right_mtx;  /* 0x2C */
    s16 angle;       /* 0x30 */
    u8 redo;         /* 0x32 */
} MerryGoRound;

#define SCENERY_MODELS 8 /* in the list of loaded files */
#define SCENERY_TEXTURES 9
#define BASE_MODEL carousel_dl
#define LEFT_MODEL carousel_first_horses_dl
#define RIGHT_MODEL carousel_second_horses_dl

extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_2;                  /* draw list */
extern Vec3i merry_go_round_places[];                /* where they stand */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate(void *o, void (*update)());
s32 Sine(s16 angle);
void TurnY(Xform *to, s16 angle);

/*
 * @routine 80061088 MerryGoRoundDraw
 * WHAT IT DOES: Draws the merry-go-round.
 * HOW: Only when near the view. The two halves of its horses lie 8 units up and
 *   swing 8 more against each other, 16 times in a turn of the whole.
 * Entry: the merry-go-round. Exit: nothing.
 */
void MerryGoRoundDraw(MerryGoRound *o) {
    s32 unused;
    Xform base;
    Xform left;
    Xform right;
    s32 swing;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->redo != 0) {
            o->redo = 0;
            TurnY(&base, o->angle);
            base.x = o->pos.x;
            base.y = o->pos.y;
            base.z = o->pos.z;
            left = right = base;
            swing = Sine(o->angle << 4) << 7;
            left.y = left.y - swing + 0x80000;
            right.y = right.y + swing + 0x80000;
            o->base_mtx = MatrixMake(&base);
            o->left_mtx = MatrixMake(&left);
            o->right_mtx = MatrixMake(&right);
        }
        if (o->base_mtx != NULL && o->left_mtx != NULL && o->right_mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[SCENERY_MODELS]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[SCENERY_TEXTURES]));
            gSPMatrix(gfx_next++, o->base_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, BASE_MODEL);
            gSPMatrix(gfx_next++, o->left_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, LEFT_MODEL);
            gSPMatrix(gfx_next++, o->right_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, RIGHT_MODEL);
        }
    }
}

/*
 * @routine 800613EC MerryGoRoundUpdate
 * WHAT IT DOES: Turns the merry-go-round, in a pause too.
 * HOW: 1024 frames for a full turn.
 * Entry: the merry-go-round. Exit: nothing.
 */
void MerryGoRoundUpdate(MerryGoRound *o) {
    o->angle += 4;
    DrawQueueAdd(&scene_draw_list_2, MerryGoRoundDraw, o);
}

/*
 * @routine 80061428 MerryGoRoundInit
 * WHAT IT DOES: Puts the merry-go-round in its place.
 * HOW: From the table, by arg.
 * Entry: the merry-go-round. Exit: nothing.
 */
void MerryGoRoundInit(MerryGoRound *o) {
    o->angle = 0;
    o->pos = merry_go_round_places[o->arg];
    ObjectSetUpdate(o, MerryGoRoundUpdate);
}
