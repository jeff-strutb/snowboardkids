/* The boulders of a course: thrown in at the edge of the track, they bounce
 * down the slope and are gone at the second bounce. */
#include "sbk.h"

typedef struct Boulder {
    OBJECT_HEAD(Boulder);
    Mtx *mtx;      /* 0x18 */
    Vec3i at;      /* 0x1C */
    s16 pitch;     /* 0x28 */
    s16 turn;      /* 0x2A */
    s16 node;      /* 0x2C: the piece of the course it is over */
    s8 stale;      /* 0x2E: its matrix belongs to an older frame */
    Vec3i speed;   /* 0x30 */
    Vec3i thrown;  /* 0x3C: the speed it starts with, before the turn */
    s16 bounces;   /* 0x48 */
    s16 wait;      /* 0x4A: frames in the air before it looks for the ground */
} Boulder;

typedef struct {
    Vec3i at;
    s16 turn;      /* 0xC */
    s16 node;      /* 0xE */
} BoulderPlace; /* 0x10 */

typedef struct BoulderMaker {
    OBJECT_HEAD(BoulderMaker);
    s16 wait;      /* 0x18 */
    s8 last;       /* 0x1A: the place used the last time */
} BoulderMaker;

extern s16 loaded_blocks[];             /* handles of the loaded files */
extern u8 race_paused;                /* the race is paused */
extern u8 menu_mode;
extern Gfx *gfx_next;              /* where the display list goes on */
extern void *scene_draw_list_2;
extern u8 first_view_of_frame;                /* the first drawing of this frame */
extern BoulderPlace *boulder_places[];   /* four places to throw from */
extern Gfx *thing_models[];            /* the display list of each model */

void *MemoryAddress(s32 handle);
s32 RandomDrawCourse(void);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *at);
void *ObjectMake(void (*update)(), u16 pool, s32 priority);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, Vec3i *at, s16 volume, s16 priority);
s32 GroundCellFind(s32 node, s32 x, s32 z);
s32 GroundHeight(s32 node, s32 x, s32 z);
void TouchBallRiders(Vec3i *at, s32 radius, s16 how);
void TurnY(Xform *m, s16 turn);
void TurnXY(Xform *m, s16 pitch, s16 turn);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);

/*
 * @routine 800671F4 BoulderDraw
 * WHAT IT DOES: Draws a boulder.
 * HOW: The matrix is made once a frame, at the first view that sees it, with
 *   the middle of the boulder 0x190000 over the place it touches the ground.
 * Entry: the object. Exit: nothing.
 */
void BoulderDraw(Boulder *o) {
    s32 unused;
    Xform m;

    if (first_view_of_frame != 0) {
        o->stale = 1;
    }
    if (ViewDrawsPoint(&o->at)) {
        if (o->stale != 0) {
            TurnXY(&m, o->pitch, o->turn);
            m.x = o->at.x;
            m.y = o->at.y + 0x190000;
            m.z = o->at.z;
            o->mtx = MatrixMake(&m);
            o->stale = 0;
        }
        if (o->mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[10]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[11]));
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gSPDisplayList(gfx_next++, thing_models[12]);
        }
    }
}

/*
 * @routine 80067364 BoulderFly
 * WHAT IT DOES: Moves a boulder in the air and lets it bounce.
 * HOW: Adds the speed and the pull downward. After its wait it looks up the
 *   ground: under it, it is put back on top and leaves with half the speed
 *   it was thrown with. While it falls it knocks riders over. It is removed
 *   at the second bounce.
 * Entry: the object. Exit: nothing.
 */
void BoulderFly(Boulder *o) {
    s32 unused;
    s32 ground;

    if (race_paused == 0) {
        o->at.x += o->speed.x;
        o->at.y += o->speed.y;
        o->at.z += o->speed.z;
        o->speed.y -= 0x5000;
        o->pitch -= 0x20;
        if (o->wait == 0) {
            o->node = GroundCellFind(o->node, o->at.x, o->at.z);
            ground = GroundHeight(o->node, o->at.x, o->at.z);
            if (o->at.y < ground) {
                SoundRequestOnce(0x20, &o->at, 0x7F, 0x32);
                o->at.y = ground;
                o->speed.y = o->thrown.y / 2;
                o->bounces++;
            }
            if (o->speed.y <= 0) {
                TouchBallRiders(&o->at, 0x170000, 0x20);
            }
        } else {
            o->wait--;
        }
    }
    if (o->bounces == 2) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&scene_draw_list_2, BoulderDraw, o);
    }
}

/*
 * @routine 800674B4 BoulderInit
 * WHAT IT DOES: Throws a new boulder.
 * HOW: Turns the starting speed, up and forward, by the boulder's turn.
 * Entry: the object. Exit: nothing.
 */
void BoulderInit(Boulder *o) {
    Vec3i unused;
    Xform m;

    if (race_paused == 0) {
        TurnY(&m, o->turn);
        o->wait = 50;
        o->thrown.x = 0;
        o->thrown.y = 0xB0000;
        o->thrown.z = -0x70000;
        TurnPoint(&m, &o->thrown, &o->speed);
        ObjectSetUpdate(o, BoulderFly);
    }
}

/*
 * @routine 8006752C BoulderMake
 * WHAT IT DOES: Makes a boulder at a place. Nothing is known to reach it.
 * HOW: Takes an object and fills in the place, the turn and the course piece.
 * Entry: x, y, z, the turn, the piece of the course. Exit: nothing.
 */
void BoulderMake(s32 x, s32 y, s32 z, s16 turn, s16 node) {
    Boulder *o;

    o = ObjectMake(BoulderInit, 0, 100);
    if (o != NULL) {
        o->at.x = x;
        o->at.y = y;
        o->at.z = z;
        o->turn = turn;
        o->node = node;
    }
}

/*
 * @routine 800675AC BoulderMakerUpdate
 * WHAT IT DOES: Throws a boulder every 33 frames while a rider is near.
 * HOW: In mode 2 it always throws. Else a rider must be within 0x14000000 of
 *   the first of the four places, along x and along z. One of the four is
 *   picked at random; if it is the last one again, the next is taken.
 * Entry: the object; its arg is the number of its places. Exit: nothing.
 */
void BoulderMakerUpdate(BoulderMaker *o) {
    Boulder *boulder;
    s32 near;
    s32 pick;
    s32 i;
    s32 dx;
    s32 dz;
    s32 unused[2];
    BoulderPlace *places;

    if (race_paused == 0) {
        if (o->wait == 0) {
            o->wait = 32;
            near = 0;
            places = boulder_places[o->arg];
            if (menu_mode != 2) {
                for (i = 0; i < 4; i++) {
                    if (riders[i].takes_part != 0) {
                        dx = riders[i].pos.x - places->at.x;
                        dz = riders[i].pos.z - places->at.z;
                        if (dx < 0x14000000 && dx > -0x14000000 && dz < 0x14000000 && dz > -0x14000000) {
                            near = 1;
                        }
                    }
                }
            } else {
                near = 1;
            }
            if (near) {
                boulder = ObjectMake(BoulderInit, 0, 100);
                if (boulder != NULL) {
                    pick = RandomDrawCourse() & 3;
                    if (pick == o->last) {
                        pick = (o->last + 1) & 3;
                    }
                    o->last = pick;
                    boulder->at.x = places[pick].at.x;
                    boulder->at.y = places[pick].at.y;
                    boulder->at.z = places[pick].at.z;
                    boulder->turn = places[pick].turn;
                    boulder->node = places[pick].node;
                }
            }
        } else {
            o->wait--;
        }
    }
}
