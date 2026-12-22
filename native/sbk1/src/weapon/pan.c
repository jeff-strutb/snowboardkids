/* The pans: one goes up from the rider who uses them for each of the others,
 * and comes down on that one's head. */
#include "sbk.h"

typedef struct Pan {
    OBJECT_HEAD(Pan);
    Vec3i pos;
    Xform turn;
    Mtx *mtx;
    s32 height;      /* over the rider it belongs to */
    s32 speed;
    s16 from;        /* the rider who used it */
    s16 target;
    s16 grow;        /* 64ths, by ticks: TICKS(64) is the model's size */
    s16 wait;        /* ticks */
    u8 redo;
    u8 falling;      /* has not hit yet */
    u8 part;         /* 1 between two of the console's frames of its flight */
} Pan;
OBJECT_FITS(Pan);

#define PAN_MODEL pan_dl

extern u8 race_paused;                     /* the race stands still */
extern s8 rider_count;                     /* riders in the race */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Xform xform_identity;                  /* no turn, no place */

/*
 * @routine 80060544 PanDraw
 * WHAT IT DOES: Draws a pan.
 * HOW: 3.5 units above its place; one matrix a frame for all views.
 * Entry: the pan. Exit: nothing.
 */
void PanDraw(Pan *o) {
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
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, PAN_MODEL);
    }
}

/*
 * @routine 8006069C PanBounce
 * WHAT IT DOES: Lets a pan bounce off the head it hit, for two thirds of a second.
 * HOW: Sideways at a steady speed, up and down under its weight.
 * Entry: the pan. Exit: nothing.
 */
void PanBounce(Pan *o) {
    if (race_paused == 0) {
        o->speed += TickStep(-0x10000);
        o->pos.x += TickStep(0x20000);
        o->pos.y += TickStep(o->speed) + TickRest(-0x10000);
        o->pos.z += TickStep(0x10000);
        o->wait--;
    }
    if (o->wait == 0) {
        ObjectFree((Object *)o);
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
        o->speed += TickStep(-0x10000);
        o->height += TickStep(o->speed) + TickRest(-0x10000);
        if (o->height < 0x200000 && o->falling != 0) {
            SoundRequestOnce(0xC, &riders[o->target].pos, 127, 50);
            riders[o->target].touches |= 0x1000;
            riders[o->target].hit_by = o->from;
            o->falling = 0;
        }
        if (o->height < 0x100000) {
            o->wait = TICKS(20);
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
 *   64ths. Above 160 units it goes over to its target,
 *   at the end of one of the console's frames, so that it always falls from the same height.
 * Entry: the pan. Exit: the target's attack_coming.
 */
void PanRise(Pan *o) {
    if (o->wait == 0) {
        if (race_paused == 0) {
            o->part = (o->part + 1) % TICKS(1);
            o->speed += TickStep(0x10000);
            o->height += TickStep(o->speed) + TickRest(0x10000);
            o->turn = xform_identity;
            o->pos.x = riders[o->from].drawn_pos.x;
            o->pos.y = riders[o->from].drawn_pos.y + o->height;
            o->pos.z = riders[o->from].drawn_pos.z;
            o->turn.m[0][0] = o->turn.m[0][0] * o->grow / TICKS(64);
            o->turn.m[0][1] = o->turn.m[0][1] * o->grow / TICKS(64);
            o->turn.m[0][2] = o->turn.m[0][2] * o->grow / TICKS(64);
            o->turn.m[1][0] = o->turn.m[1][0] * o->grow / TICKS(64);
            o->turn.m[1][1] = o->turn.m[1][1] * o->grow / TICKS(64);
            o->turn.m[1][2] = o->turn.m[1][2] * o->grow / TICKS(64);
            o->turn.m[2][0] = o->turn.m[2][0] * o->grow / TICKS(64);
            o->turn.m[2][1] = o->turn.m[2][1] * o->grow / TICKS(64);
            o->turn.m[2][2] = o->turn.m[2][2] * o->grow / TICKS(64);
            if (o->grow != TICKS(16)) {
                o->grow++;
            }
            if (o->height > 0xA00000 && o->part == 0) {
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
 * HOW: Tiny, at its sender's middle, with the sound of throwing. It has no size at
 *   all until its first step has made its turn, which a pause may put off.
 * Entry: the pan. Exit: nothing.
 */
void PanInit(Pan *o) {
    o->grow = TICKS(1);
    o->part = 0;
    o->height = 0;
    o->speed = 0;
    o->falling = 1;
    o->pos = riders[o->from].drawn_pos;
    memset(&o->turn, 0, sizeof(o->turn));
    SoundRequestOnce(0xD, &riders[o->from].pos, 127, 50);
    ObjectSetUpdate(o, PanRise);
}

/*
 * @routine 80060C4C PanMakeAll
 * WHAT IT DOES: Uses the pans: one for every rider but the one who has them.
 * HOW: Each goes up a tenth of a second after the one before.
 * Entry: the rider's number. Exit: nothing.
 */
void PanMakeAll(s16 from) {
    Pan *o;
    s32 sent;
    s32 i;

    sent = 0;
    for (i = 0; i < rider_count; i++) {
        if (i != from) {
            o = (Pan *)ObjectMakeRaw(PanInit, 0, 0x1E);
            if (o != NULL) {
                o->from = from;
                o->target = i;
                o->wait = TICKS(sent * 3);
                sent++;
            }
        }
    }
}
