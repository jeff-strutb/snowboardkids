/* The boulders of a course: thrown in at the edge of the track, they bounce
 * down the slope and are gone at the second bounce. */
#include "sbk.h"

typedef struct Boulder {
    OBJECT_HEAD(Boulder);
    Mtx *mtx;
    Vec3i at;
    s16 pitch;
    s16 turn;
    s16 node;      /* the piece of the course it is over */
    s8 stale;      /* its matrix belongs to an older frame */
    Vec3i speed;   /* a console's frame */
    Vec3i thrown;  /* the speed it starts with, before the turn */
    s16 bounces;
    s16 wait;      /* ticks in the air before it looks for the ground */
} Boulder;
OBJECT_FITS(Boulder);

typedef struct {
    Vec3i at;
    s16 turn;      /* 0xC */
    s16 node;      /* 0xE */
} BoulderPlace; /* 0x10 */

typedef struct BoulderMaker {
    OBJECT_HEAD(BoulderMaker);
    s16 wait;      /* ticks */
    s8 last;       /* the place used the last time */
} BoulderMaker;
OBJECT_FITS(BoulderMaker);

extern u8 race_paused;                /* the race is paused */
extern u8 menu_mode;
extern u8 first_view_of_frame;                /* the first drawing of this frame */
extern BoulderPlace *boulder_places[];   /* four places to throw from */
extern Gfx *thing_models[];            /* the display list of each model */

/*
 * @routine 800671F4 BoulderDraw
 * WHAT IT DOES: Draws a boulder.
 * HOW: The matrix is made once a frame, at the first view that sees it, with
 *   the middle of the boulder 0x190000 over the place it touches the ground.
 * Entry: the object. Exit: nothing.
 */
void BoulderDraw(Boulder *o) {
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
    s32 ground;

    if (race_paused == 0) {
        o->at.x += TickStep(o->speed.x);
        o->at.y += TickStep(o->speed.y) - TickRest(-0x5000);
        o->at.z += TickStep(o->speed.z);
        o->speed.y -= TickStep(0x5000);
        o->pitch -= TickStep(0x20);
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
        ObjectFree((Object *)o);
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
    Xform m;

    if (race_paused == 0) {
        TurnY(&m, o->turn);
        o->wait = TICKS(50);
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

    o = (Boulder *)ObjectMake(BoulderInit, 0, 100);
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
 * WHAT IT DOES: Throws a boulder every 33 of the console's frames while a rider is
 *   near.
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
    BoulderPlace *places;

    if (race_paused == 0) {
        if (o->wait == 0) {
            o->wait = TICKS(33) - 1;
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
                boulder = (Boulder *)ObjectMake(BoulderInit, 0, 100);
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
