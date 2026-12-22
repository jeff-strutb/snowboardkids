/* The tilted slabs of a course: solid boards that a rider slides over when he
 * comes from above and runs against when he comes from the side. */
#include "sbk.h"

typedef struct {
    s16 width;       /* half of each, in whole units */
    s16 height;
    s16 length;
    Vec3i at;        /* 0x8 */
    s16 pitch;       /* 0x14 */
    s16 turn;        /* 0x16 */
    Gfx *model;      /* 0x18 */
} SlabPlace; /* 0x1C */

typedef struct Slab {
    OBJECT_HEAD(Slab);
    Mtx *mtx;        /* 0x18 */
    Vec3i near_end;  /* 0x1C */
    Vec3i far_end;   /* 0x28 */
    s16 pitch;       /* 0x34 */
    s16 turn;        /* 0x36 */
    Vec3i half;      /* 0x38: half the width, height, length */
    Gfx *model;      /* 0x44 */
} Slab;

extern s16 loaded_blocks[];     /* handles of the loaded files */
extern u8 race_paused;        /* the race is paused */
extern Gfx *gfx_next;      /* where the display list goes on */
extern void *scene_draw_list_1;
extern u8 first_view_of_frame;        /* the first drawing of this frame */
extern SlabPlace slab_places[];

void *MemoryAddress(s32 handle);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void ObjectSetUpdate(void *o, void (*update)());
void TouchPushRiderOnly(Vec3i *at, s32 radius, s32 height, s16 player);
void TurnY(Xform *m, s16 turn);
void TurnXY(Xform *m, s16 pitch, s16 turn);
void TurnYX(Xform *m, s16 pitch, s16 turn);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);

/*
 * @routine 8006CCC0 SlabDraw
 * WHAT IT DOES: Draws a slab.
 * HOW: The matrix is made anew each frame though it never moves; it is drawn
 *   in every view.
 * Entry: the object. Exit: nothing.
 */
void SlabDraw(Slab *o) {
    s32 unused;
    Xform m;
    s32 unused2[2];

    if (first_view_of_frame != 0) {
        TurnXY(&m, slab_places[o->arg].pitch, slab_places[o->arg].turn);
        m.x = slab_places[o->arg].at.x;
        m.y = slab_places[o->arg].at.y;
        m.z = slab_places[o->arg].at.z;
        o->mtx = MatrixMake(&m);
    }
    if (o->mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[8]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[9]));
        gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
        gSPDisplayList(gfx_next++, o->model);
    }
}

/*
 * @routine 8006CE68 SlabTouchRider
 * WHAT IT DOES: Lets a slab act on one rider.
 * HOW: Turns the rider's place into the slab's own space. If bit 13 of flags
 *   is clear and he is over the slab, down to 16 units under its top, he is
 *   put on top and in the middle of it, bit 25 is set and the slab's slope is
 *   given to him. Else both ends push him like posts, and beside the slab he
 *   is moved out to the nearer side.
 * Entry: the rider, the object. Exit: nothing.
 */
void SlabTouchRider(Player *player, Object *arg) {
    Vec3i in;
    Vec3i out;
    Xform m;
    Slab *o = (Slab *)arg;
    s32 unused[3];
    s32 move;
    s32 unused1[4];

    if (race_paused == 0 && player->takes_part != 0) {
        TurnYX(&m, -slab_places[o->arg].pitch, -slab_places[o->arg].turn);
        if ((player->flags & 0x2000) == 0) {
            in.x = player->pos.x - slab_places[o->arg].at.x;
            in.y = player->feet_y - slab_places[o->arg].at.y;
            in.z = player->pos.z - slab_places[o->arg].at.z;
            TurnPoint(&m, &in, &out);
            if (out.z >= -o->half.z && out.z <= o->half.z
                && out.x >= -0x30000 - o->half.x && out.x <= o->half.x + 0x30000
                && out.y > -0x100000 && out.y <= o->half.y) {
                in.y = o->half.y - out.y;
                in.x = -out.x;
                in.z = 0;
                TurnXY(&m, slab_places[o->arg].pitch, slab_places[o->arg].turn);
                TurnPoint(&m, &in, &out);
                player->pos.x += out.x;
                player->feet_y += out.y;
                player->pos.z += out.z;
                player->flags |= 0x2000000;
                player->slide_heading = slab_places[o->arg].turn;
                player->slide_pitch = slab_places[o->arg].pitch;
                return;
            }
        }
        if (player->slab_grace == 0) {
            TouchPushRiderOnly(&o->near_end, o->half.x + 0x30000, 0x120000, player->number);
            TouchPushRiderOnly(&o->far_end, o->half.x + 0x30000, 0x100000, player->number);
        }
        in.x = player->pos.x - slab_places[o->arg].at.x;
        in.y = player->feet_y - slab_places[o->arg].at.y;
        in.z = player->pos.z - slab_places[o->arg].at.z;
        TurnPoint(&m, &in, &out);
        if (out.y > 0) {
            return;
        }
        if (out.y < -0x160000) {
            return;
        }
        if (out.z < -o->half.z) {
            return;
        }
        if (out.z > o->half.z) {
            return;
        }
        if (out.x < -o->half.x - player->width - 0x30000) {
            return;
        }
        if (out.x > o->half.x + player->width + 0x30000) {
            return;
        }
        move = 0;
        if (out.x >= 0) {
            if (out.x < o->half.x + player->width + 0x30000) {
                move = o->half.x + player->width - out.x + 0x30000;
            }
        } else {
            if (out.x > -(o->half.x + player->width) - 0x30000) {
                move = -(o->half.x + player->width) - out.x - 0x30000;
            }
        }
        if (move != 0) {
            TurnY(&m, slab_places[o->arg].turn);
            in.x = move;
            in.y = 0;
            in.z = 0;
            TurnPoint(&m, &in, &out);
            player->pos.x += out.x;
            player->pos.z += out.z;
        }
    }
}

/*
 * @routine 8006D2D0 SlabUpdate
 * WHAT IT DOES: Tries a slab on every rider in the race and has it drawn.
 * HOW: The four riders one by one, those with takes_part set.
 * Entry: the object. Exit: nothing.
 */
void SlabUpdate(Slab *o) {
    if (riders[0].takes_part != 0) {
        SlabTouchRider(&riders[0], o);
    }
    if (riders[1].takes_part != 0) {
        SlabTouchRider(&riders[1], o);
    }
    if (riders[2].takes_part != 0) {
        SlabTouchRider(&riders[2], o);
    }
    if (riders[3].takes_part != 0) {
        SlabTouchRider(&riders[3], o);
    }
    DrawQueueAdd(&scene_draw_list_1, SlabDraw, o);
}

/*
 * @routine 8006D384 SlabInit
 * WHAT IT DOES: Sets up a slab.
 * HOW: Copies its entry of the table and works out its two ends, each taken
 *   16 units lower.
 * Entry: the object; its arg is the number of the slab. Exit: nothing.
 */
void SlabInit(Slab *o) {
    s32 unused;
    Xform m;
    Vec3i in;
    Vec3i out;

    o->pitch = slab_places[o->arg].pitch;
    o->turn = slab_places[o->arg].turn;
    o->half.x = slab_places[o->arg].width << 16;
    o->half.y = slab_places[o->arg].height << 16;
    o->half.z = slab_places[o->arg].length << 16;
    o->model = slab_places[o->arg].model;
    TurnXY(&m, o->pitch, o->turn);
    in.y = 0;
    in.x = 0;
    in.z = o->half.z;
    TurnPoint(&m, &in, &out);
    o->near_end.x = slab_places[o->arg].at.x + out.x;
    o->near_end.y = slab_places[o->arg].at.y + out.y - 0x100000;
    o->near_end.z = slab_places[o->arg].at.z + out.z;
    in.x = 0;
    in.y = 0;
    in.z = -o->half.z;
    TurnPoint(&m, &in, &out);
    o->far_end.x = slab_places[o->arg].at.x + out.x;
    o->far_end.y = slab_places[o->arg].at.y + out.y - 0x100000;
    o->far_end.z = slab_places[o->arg].at.z + out.z;
    ObjectSetUpdate(o, SlabUpdate);
}
