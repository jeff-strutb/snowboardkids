/* The blast of a bomb: a ball that grows, fades, and throws whoever it
 * touches. */
#include "sbk.h"

extern u8 bomb_blast_dl[];

typedef struct Blast {
    OBJECT_HEAD(Blast); /* arg is what the riders it hits are told */
    Xform turn;      /* 0x18 */
    Vec3i pos;       /* 0x38 */
    Mtx *mtx;        /* 0x44 */
    s16 angle;       /* 0x48 */
    s16 alpha;       /* 0x4A */
    s16 grow;        /* 0x4C: 64ths */
    u8 redo;         /* 0x4E */
} Blast;

#define THING_MODELS 10 /* in the list of loaded files */
#define THING_TEXTURES 11
#define BLAST_MODEL bomb_blast_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_7;                  /* draw list, see-through things */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void *ObjectMakeRawWithArg(void (*update)(), u16 pool, s32 priority, s32 arg);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);
s32 TouchBallRider(Vec3i *pos, s32 radius, s32 mark, s16 rider);
void TurnY(Xform *to, s16 angle);

/*
 * @routine 80061DE8 BombBlastDraw
 * WHAT IT DOES: Draws the blast.
 * HOW: The model takes its alpha from the primitive colour.
 * Entry: the blast. Exit: nothing.
 */
void BombBlastDraw(Blast *o) {
    s32 unused;
    Xform unused_turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->mtx = MatrixMake(&o->turn);
    }
    if (o->mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[THING_MODELS]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[THING_TEXTURES]));
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, 255, o->alpha);
        gSPDisplayList(gfx_next++, BLAST_MODEL);
    }
}

/*
 * @routine 80061F38 BombBlastUpdate
 * WHAT IT DOES: Grows the blast, hits the riders in it, fades it and ends it.
 * HOW: Four 64ths bigger each frame up to 52; above 32 it fades. While its alpha
 *   is above 0x70 each rider within 72 units times its size is hit, mark 0x80,
 *   and hit_by gets arg.
 * Entry: the blast. Exit: hit_by of the riders hit.
 */
void BombBlastUpdate(Blast *o) {
    s32 unused;
    Xform unused_turn;
    Vec3i unused_pos;
    s32 radius;
    s32 unused_word;

    if (race_paused == 0) {
        o->angle += 0x100;
        TurnY(&o->turn, o->angle);
        o->turn.m[0][0] = o->turn.m[0][0] * o->grow / 64;
        o->turn.m[0][1] = o->turn.m[0][1] * o->grow / 64;
        o->turn.m[0][2] = o->turn.m[0][2] * o->grow / 64;
        o->turn.m[1][0] = o->turn.m[1][0] * o->grow / 64;
        o->turn.m[1][1] = o->turn.m[1][1] * o->grow / 64;
        o->turn.m[1][2] = o->turn.m[1][2] * o->grow / 64;
        o->turn.m[2][0] = o->turn.m[2][0] * o->grow / 64;
        o->turn.m[2][1] = o->turn.m[2][1] * o->grow / 64;
        o->turn.m[2][2] = o->turn.m[2][2] * o->grow / 64;
        if (o->grow != 52) {
            o->grow += 4;
        }
        if (o->grow > 32) {
            o->alpha -= 16;
        }
        if (o->alpha > 0x70) {
            radius = (o->grow * 0x480000) / 64;
            if (TouchBallRider(&o->pos, radius, 0x80, 0)) {
                riders[0].hit_by = o->arg;
            }
            if (TouchBallRider(&o->pos, radius, 0x80, 1)) {
                riders[1].hit_by = o->arg;
            }
            if (TouchBallRider(&o->pos, radius, 0x80, 2)) {
                riders[2].hit_by = o->arg;
            }
            if (TouchBallRider(&o->pos, radius, 0x80, 3)) {
                riders[3].hit_by = o->arg;
            }
        }
    }
    if (o->alpha <= 0) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&scene_draw_list_7, BombBlastDraw, o);
    }
}

/*
 * @routine 800621DC BombBlastInit
 * WHAT IT DOES: Sets a blast up, with its sound.
 * HOW: Small and not see-through yet.
 * Entry: the blast. Exit: nothing.
 */
void BombBlastInit(Blast *o) {
    o->grow = 4;
    o->alpha = 255;
    o->angle = 0;
    o->turn.x = o->pos.x;
    o->turn.y = o->pos.y;
    o->turn.z = o->pos.z;
    SoundRequestOnce(0x13, &o->pos, 127, 50);
    ObjectSetUpdate(o, BombBlastUpdate);
}

/*
 * @routine 8006224C BombBlastMake
 * WHAT IT DOES: Makes a blast.
 * HOW: Priority 3, behind nearly everything.
 * Entry: where, and what goes into hit_by of the riders it hits. Exit: nothing.
 */
void BombBlastMake(s32 x, s32 y, s32 z, s32 from) {
    Blast *o;

    o = ObjectMakeRawWithArg(BombBlastInit, 0, 3, from);
    if (o != NULL) {
        o->pos.x = x;
        o->pos.y = y;
        o->pos.z = z;
    }
}
