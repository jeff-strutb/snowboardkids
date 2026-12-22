/* The pans: one goes up from the rider who uses them for each of the others,
 * and comes down on that one's head. */
#include "sbk.h"

extern u8 pan_dl[];

typedef struct Pan {
    OBJECT_HEAD(Pan);
    Vec3i pos;       /* 0x18 */
    Xform turn;      /* 0x24 */
    Mtx *mtx;        /* 0x44 */
    s32 height;      /* 0x48: over the rider it belongs to */
    s32 speed;       /* 0x4C */
    s16 from;        /* 0x50: the rider who used it */
    s16 target;      /* 0x52 */
    s16 grow;        /* 0x54: 64ths */
    s16 wait;        /* 0x56 */
    u8 redo;         /* 0x58 */
    u8 falling;      /* 0x59: has not hit yet */
} Pan;

#define THING_MODELS 10 /* in the list of loaded files */
#define THING_TEXTURES 11
#define PAN_MODEL pan_dl

extern u8 race_paused;                     /* the race stands still */
extern s8 rider_count;                     /* riders in the race */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern Xform xform_identity;                  /* no turn, no place */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_2;                  /* draw list */
extern void *scene_draw_list_3;                  /* draw list */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void *ObjectMakeRaw(void (*update)(), u16 pool, s32 priority);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);

/*
 * @routine 80060544 PanDraw
 * WHAT IT DOES: Draws a pan.
 * HOW: 3.5 units above its place; one matrix a frame for all views.
 * Entry: the pan. Exit: nothing.
 */
void PanDraw(Pan *o) {
    s32 unused;
    Xform unused_turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->turn.x = o->pos.x;
        o->turn.y = o->pos.y + 0x38000;
        o->turn.z = o->pos.z;
        o->mtx = MatrixMake(&o->turn);
    }
    if (o->mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[THING_MODELS]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[THING_TEXTURES]));
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, PAN_MODEL);
    }
}

/*
 * @routine 8006069C PanBounce
 * WHAT IT DOES: Lets a pan bounce off the head it hit, for 20 frames.
 * HOW: Sideways at a steady speed, up and down under its weight.
 * Entry: the pan. Exit: nothing.
 */
void PanBounce(Pan *o) {
    if (race_paused == 0) {
        o->speed -= 0x10000;
        o->pos.x += 0x20000;
        o->pos.y += o->speed;
        o->pos.z += 0x10000;
        o->wait--;
    }
    if (o->wait == 0) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&scene_draw_list_2, PanDraw, o);
    }
}

/*
 * @routine 80060738 PanFall
 * WHAT IT DOES: Lets a pan come down on its target.
 * HOW: Falls faster and faster over the rider's head. Under 32 units it hits:
 *   the sound, bit 0x1000 in touches and the sender's number in hit_by. Under 16 it
 *   goes over to bouncing off.
 * Entry: the pan. Exit: the target's touches, hit_by and attack_coming.
 */
void PanFall(Pan *o) {
    if (race_paused == 0) {
        o->speed -= 0x10000;
        o->height += o->speed;
        if (o->height < 0x200000 && o->falling != 0) {
            SoundRequestOnce(0xC, &riders[o->target].pos, 127, 50);
            riders[o->target].touches |= 0x1000;
            riders[o->target].hit_by = o->from;
            o->falling = 0;
        }
        if (o->height < 0x100000) {
            o->wait = 20;
            o->speed = 0x80000;
            ObjectSetUpdate(o, PanBounce);
        }
        o->pos.x = riders[o->target].drawn_pos.x;
        o->pos.y = riders[o->target].drawn_pos.y + o->height;
        o->pos.z = riders[o->target].drawn_pos.z;
    }
    riders[o->target].attack_coming = 1;
    DrawQueueAdd(&scene_draw_list_3, PanDraw, o);
}

/*
 * @routine 80060914 PanRise
 * WHAT IT DOES: Sends a pan up from the rider who used it.
 * HOW: Waits its turn, then rises faster and faster over him, growing to 16
 *   64ths. Above 160 units it goes over to its target.
 * Entry: the pan. Exit: the target's attack_coming.
 */
void PanRise(Pan *o) {
    if (o->wait == 0) {
        if (race_paused == 0) {
            o->speed += 0x10000;
            o->height += o->speed;
            o->turn = xform_identity;
            o->pos.x = riders[o->from].drawn_pos.x;
            o->pos.y = riders[o->from].drawn_pos.y + o->height;
            o->pos.z = riders[o->from].drawn_pos.z;
            o->turn.m[0][0] = o->turn.m[0][0] * o->grow / 64;
            o->turn.m[0][1] = o->turn.m[0][1] * o->grow / 64;
            o->turn.m[0][2] = o->turn.m[0][2] * o->grow / 64;
            o->turn.m[1][0] = o->turn.m[1][0] * o->grow / 64;
            o->turn.m[1][1] = o->turn.m[1][1] * o->grow / 64;
            o->turn.m[1][2] = o->turn.m[1][2] * o->grow / 64;
            o->turn.m[2][0] = o->turn.m[2][0] * o->grow / 64;
            o->turn.m[2][1] = o->turn.m[2][1] * o->grow / 64;
            o->turn.m[2][2] = o->turn.m[2][2] * o->grow / 64;
            if (o->grow != 16) {
                o->grow++;
            }
            if (o->height > 0xA00000) {
                o->speed = -0x10000;
                ObjectSetUpdate(o, PanFall);
            }
        }
        riders[o->target].attack_coming = 1;
        DrawQueueAdd(&scene_draw_list_3, PanDraw, o);
    } else if (race_paused == 0) {
        o->wait--;
    }
}

/*
 * @routine 80060BC4 PanInit
 * WHAT IT DOES: Sets a pan up.
 * HOW: Tiny, at its sender's middle, with the sound of throwing.
 * Entry: the pan. Exit: nothing.
 */
void PanInit(Pan *o) {
    o->grow = 1;
    o->height = 0;
    o->speed = 0;
    o->falling = 1;
    SoundRequestOnce(0xD, &riders[o->from].pos, 127, 50);
    ObjectSetUpdate(o, PanRise);
}

/*
 * @routine 80060C4C PanMakeAll
 * WHAT IT DOES: Uses the pans: one for every rider but the one who has them.
 * HOW: Each goes up three frames after the one before.
 * Entry: the rider's number. Exit: nothing.
 */
void PanMakeAll(s16 from) {
    Pan *o;
    s32 sent;
    s32 i;

    sent = 0;
    for (i = 0; i < rider_count; i++) {
        if (i != from) {
            o = ObjectMakeRaw(PanInit, 0, 0x1E);
            if (o != NULL) {
                o->from = from;
                o->target = i;
                o->wait = sent * 3;
                sent++;
            }
        }
    }
}
