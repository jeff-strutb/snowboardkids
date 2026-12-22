/* The parachute over a rider who was hit with one: it holds him until he is
 * down, then sinks. */
#include "sbk.h"

typedef struct Parachute {
    OBJECT_HEAD(Parachute); /* arg is the rider */
    Xform turn;
    Mtx *mtx;
    s32 speed;       /* up and down, once it is let go */
    s16 held;
    s16 life;
    u8 redo;
} Parachute;
OBJECT_FITS(Parachute);

#define PARACHUTE_MODEL parachute_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */

/*
 * @routine 800622B0 ParachuteDraw
 * WHAT IT DOES: Draws the parachute.
 * HOW: One matrix a frame for all views.
 * Entry: the parachute. Exit: nothing.
 */
void ParachuteDraw(Parachute *o) {
    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->mtx = MatrixMake(&o->turn);
    }
    if (o->mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, PARACHUTE_MODEL);
    }
}

/*
 * @routine 800623E8 ParachuteUpdate
 * WHAT IT DOES: Keeps the parachute over its rider; lets it fall in when he is
 *   down.
 * HOW: Held while flags has bit 0x800000: it goes where the second part of his
 *   model is. Let go, it sinks faster and faster and gets a 16th flatter every
 *   second tick, so that what is left of it is what the console leaves. It should end when life is 0, but nothing counts life down: it stays
 *   until the race's objects are thrown away.
 * Entry: the parachute. Exit: nothing.
 */
void ParachuteUpdate(Parachute *o) {
    if (race_paused == 0) {
        if (!(riders[o->arg].flags & 0x800000)) {
            o->held = 0;
        }
        if (o->held != 0) {
            o->turn.x = riders[o->arg].part_places[1].x;
            o->turn.y = riders[o->arg].part_places[1].y;
            o->turn.z = riders[o->arg].part_places[1].z;
        } else {
            if (o->life == 0) {
                ObjectFree((Object *)o);
                return;
            }
            o->speed += TickStep(-0x1000);
            o->turn.y += TickStep(o->speed) + TickRest(-0x1000);
            if (TICK_WHOLE) {
                o->turn.m[0][1] -= o->turn.m[0][1] / 16;
                o->turn.m[1][1] -= o->turn.m[1][1] / 16;
                o->turn.m[2][1] -= o->turn.m[2][1] / 16;
            }
        }
    }
    DrawQueueAdd(&scene_draw_list_3, ParachuteDraw, o);
}

/*
 * @routine 80062530 ParachuteInit
 * WHAT IT DOES: Opens a parachute over the rider in arg.
 * HOW: Stood up a quarter turn, at a quarter of the model's size, with the sound
 *   of opening; runs once at once.
 * Entry: the parachute. Exit: nothing.
 */
void ParachuteInit(Parachute *o) {
    o->speed = 0;
    TurnX(&o->turn, 0x400);
    XformQuarter(&o->turn);
    o->turn.x = riders[o->arg].part_places[1].x;
    o->turn.y = riders[o->arg].part_places[1].y;
    o->turn.z = riders[o->arg].part_places[1].z;
    o->held = 1;
    o->life = 15;
    SoundRequestOnce(0xB, &riders[o->arg].pos, 127, 50);
    ParachuteUpdate(o);
    ObjectSetUpdate(o, ParachuteUpdate);
}
