/* A fan whose time is up: it comes off the board and drops away spinning. */
#include "sbk.h"

extern u8 fan_frame_dl[];
extern u8 fan_blades_dl[];

typedef struct LostFan {
    OBJECT_HEAD(LostFan);
    u8 pad18[0xC];
    Vec3i blades_place; /* 0x24: of the blades on the body */
    Vec3i pos;       /* 0x30 */
    s32 rise;        /* 0x3C */
    Xform body;      /* 0x40 */
    Xform blades;    /* 0x60 */
    s16 rider;       /* 0x80: whose it was */
    s16 pad82;
    s16 spin;        /* 0x84 */
    s16 pad86;
    Mtx *body_mtx;   /* 0x88 */
    Mtx *blades_mtx; /* 0x8C */
    s16 unread; /* 0x90: set to 1 and never read */
    s16 time;        /* 0x92: frames left */
    u8 redo;         /* 0x94: the matrices have to be made again */
} LostFan;

#define THING_MODELS 10 /* in the list of loaded files */
#define THING_TEXTURES 11
#define BODY_MODEL fan_frame_dl
#define BLADES_MODEL fan_blades_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_2;                  /* draw list */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void *ObjectMakeRaw(void (*update)(), u16 pool, s32 priority);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void TurnX(Xform *to, s16 angle);
void XformJoin(Xform *part, Xform *body, Xform *to);

/*
 * @routine 8005F2DC LostFanDraw
 * WHAT IT DOES: Draws the lost fan.
 * HOW: Makes the body's and the blades' matrix once a frame, keeps them for the
 *   other views, then a display list each.
 * Entry: the fan. Exit: nothing.
 */
void LostFanDraw(LostFan *o) {
    s32 unused;
    Xform unused_turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->body_mtx = MatrixMake(&o->body);
        o->blades_mtx = MatrixMake(&o->blades);
    }
    if (o->body_mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[THING_MODELS]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[THING_TEXTURES]));
        gSPMatrix(gfx_next++, o->body_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, BODY_MODEL);
        gSPMatrix(gfx_next++, o->blades_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, BLADES_MODEL);
    }
}

/*
 * @routine 8005F448 LostFanFall
 * WHAT IT DOES: Drops the lost fan for 15 frames, then is done.
 * HOW: Its rise gets half a unit less each frame; the blades turn on even in a
 *   pause. Not drawn while its rider's is_ghost is set.
 * Entry: the fan. Exit: nothing.
 */
void LostFanFall(LostFan *o) {
    Xform turn;
    s32 unused[4];

    o->spin += 0x240;
    if (race_paused == 0) {
        o->pos.y += o->rise;
        o->rise -= 0x8000;
    }
    o->body.x = o->pos.x;
    o->body.y = o->pos.y;
    o->body.z = o->pos.z;
    TurnX(&turn, o->spin);
    turn.x = o->blades_place.x;
    turn.y = o->blades_place.y;
    turn.z = o->blades_place.z;
    XformJoin(&turn, &o->body, &o->blades);
    o->time--;
    if (o->time == 0) {
        ObjectFree(o);
    } else if (riders[o->rider].is_ghost == 0) {
        DrawQueueAdd(&scene_draw_list_2, LostFanDraw, o);
    }
}

/*
 * @routine 8005F56C LostFanInit
 * WHAT IT DOES: Sets a lost fan up and runs it for the first time.
 * HOW: Four units a frame upwards to begin with.
 * Entry: the fan. Exit: nothing.
 */
void LostFanInit(LostFan *o) {
    o->unread = 1;
    o->blades_place.x = 0xF0000;
    o->blades_place.y = 0x230000;
    o->blades_place.z = 0;
    o->time = 15;
    o->rise = 0x20000;
    LostFanFall(o);
    ObjectSetUpdate(o, LostFanFall);
}

/*
 * @routine 8005F5C8 LostFanMake
 * WHAT IT DOES: Makes the fan on a rider's board come off.
 * HOW: An object with the place, turn and spin the fan has on the board.
 * Entry: the rider. Exit: nothing.
 */
void LostFanMake(Player *p) {
    LostFan *o;

    o = ObjectMakeRaw(LostFanInit, 0, 0x62);
    if (o != NULL) {
        o->rider = p->number;
        o->pos = p->fan.place;
        o->body = p->fan.frame;
        o->spin = p->fan.spin;
    }
}
