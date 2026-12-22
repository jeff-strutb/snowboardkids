/* The parachute over a rider who was hit with one: it holds him until he is
 * down, then sinks. */
#include "sbk.h"

extern u8 parachute_dl[];

typedef struct Parachute {
    OBJECT_HEAD(Parachute); /* arg is the rider */
    u8 pad18[0xC];
    Xform turn;      /* 0x24 */
    u8 pad44[0x20];
    Mtx *mtx;        /* 0x64 */
    s32 speed;       /* 0x68: up and down, once it is let go */
    s16 held;        /* 0x6C */
    s16 life;        /* 0x6E */
    s16 pad70;
    u8 redo;         /* 0x72 */
} Parachute;

#define THING_MODELS 10 /* in the list of loaded files */
#define THING_TEXTURES 11
#define PARACHUTE_MODEL parachute_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_3;                  /* draw list */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void XformQuarter(Xform *x);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);
void TurnX(Xform *to, s16 angle);

/*
 * @routine 800622B0 ParachuteDraw
 * WHAT IT DOES: Draws the parachute.
 * HOW: One matrix a frame for all views.
 * Entry: the parachute. Exit: nothing.
 */
void ParachuteDraw(Parachute *o) {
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
        gSPDisplayList(gfx_next++, PARACHUTE_MODEL);
    }
}

/*
 * @routine 800623E8 ParachuteUpdate
 * WHAT IT DOES: Keeps the parachute over its rider; lets it fall in when he is
 *   down.
 * HOW: Held while flags has bit 0x800000: it goes where the second part of his
 *   model is. Let go, it sinks faster and faster and gets a 16th flatter each
 *   frame. It should end when life is 0, but nothing counts life down: it stays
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
                ObjectFree(o);
                return;
            }
            o->speed -= 0x1000;
            o->turn.y += o->speed;
            o->turn.m[0][1] -= o->turn.m[0][1] / 16;
            o->turn.m[1][1] -= o->turn.m[1][1] / 16;
            o->turn.m[2][1] -= o->turn.m[2][1] / 16;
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
    s32 unused;
    Xform unused_turn;

    o->speed = 0;
    TurnX(&o->turn, 0x400);
    XformQuarter(&o->turn);
    o->held = 1;
    o->life = 15;
    SoundRequestOnce(0xB, &riders[o->arg].pos, 127, 50);
    ParachuteUpdate(o);
    ObjectSetUpdate(o, ParachuteUpdate);
}
