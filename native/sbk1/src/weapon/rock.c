/* The rock a rider drops behind him: it falls, lies on the slope for half a
 * minute, and knocks over whoever runs into it. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define ROCK_HEIGHT 0x30000     /* over the ground when it lies */
#define ROCK_REACH 0x30000
#define MARK_ROCK 0x400         /* in touches of the rider that is hit */
#define BLINK_TIME 30           /* the console's frames for which it blinks at the end */
#define SOUND_CRUSH 0x14
#define SOUND_DROP 0x6A

typedef struct Rock {
    OBJECT_HEAD(Rock);          /* arg is the rider who dropped it */
    Vec3i pos;
    Mtx *mtx;
    s32 rise;
    const SbkImage *texels;
    const SbkPalette *palette;
    s16 safe;                   /* ticks for which its owner is not hit */
    s16 life;                   /* ticks it lies there */
    s16 segment;                /* the part of the course it is over */
    s8 moved;                   /* its matrix must be made again */
} Rock;
OBJECT_FITS(Rock);

extern u8 race_paused;            /* the race is paused */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Xform xform_identity;         /* no turn, no move */
extern Gfx flat_drawing_begin[];         /* sets up: see-through sprites */
extern Gfx flat_drawing_end[];         /* and back */
extern s16 frames_built;           /* counts ticks */
extern Vtx rock_square[];         /* the square it is drawn on */

/*
 * @routine 8004CBC4 RockDraw
 * WHAT IT DOES: Draws the rock.
 * HOW: A flat square turned to the eye. In its last second only every other of
 *   the console's frames.
 * Entry: the rock. Exit: nothing.
 */
void RockDraw(Rock *o) {
    Xform place;

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
    if (o->life > TICKS(BLINK_TIME) || (FRAMES(frames_built) & 1)) {
        if (ViewDrawsPoint(&o->pos)) {
            if (o->moved != 0) {
                o->moved = 0;
                place = xform_identity;
                place.x = o->pos.x;
                place.y = o->pos.y;
                place.z = o->pos.z;
                o->mtx = MatrixMake(&place);
            }
            if (o->mtx != NULL) {
                gSPDisplayList(gfx_next++, flat_drawing_begin);
                gDPLoadTextureBlock_4b(gfx_next++, o->texels, G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
                gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
                gSPVertex(gfx_next++, rock_square, 4, 0);
                gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
                gSPDisplayList(gfx_next++, flat_drawing_end);
            }
        }
    }
}

/*
 * @routine 8004CF28 RockLie
 * WHAT IT DOES: Keeps the rock where it lies until somebody hits it or its time is up.
 * HOW: Tries all four riders each tick. A pause does not stop its time.
 * Entry: the rock. Exit: nothing.
 */
void RockLie(Rock *o) {
    s32 i;

    if (o->life != 0) {
        o->life--;
    } else {
        ObjectFree((Object *)o);
        return;
    }
    for (i = 0; i < 4; i++) {
        if (TouchBallRider(&o->pos, ROCK_REACH, MARK_ROCK, i)) {
            SoundRequestOnce(SOUND_CRUSH, &o->pos, 127, 50);
            HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 1);
            ObjectFree((Object *)o);
            return;
        }
    }
    DrawQueueAdd(&scene_draw_list_1, RockDraw, o);
}

/*
 * @routine 8004D018 RockFall
 * WHAT IT DOES: Lets the rock fall until it lies on the slope.
 * HOW: Its owner is spared for the first second. Touching the ground it goes over
 *   to RockLie.
 * Entry: the rock. Exit: nothing.
 */
void RockFall(Rock *o) {
    s32 i;
    s32 ground;

    if (race_paused == 0) {
        o->pos.y += TickStep(o->rise) - TickRest(-0x6000);
        o->rise += TickStep(-0x6000);
        o->segment = GroundCellFind(o->segment, o->pos.x, o->pos.z);
        ground = GroundHeight(o->segment, o->pos.x, o->pos.z);
        if (o->pos.y < ground + ROCK_HEIGHT) {
            o->pos.y = ground + ROCK_HEIGHT;
            ObjectSetUpdate(o, RockLie);
        }
        for (i = 0; i < 4; i++) {
            if (i != o->arg || o->safe == 0) {
                if (TouchBallRider(&o->pos, ROCK_REACH, MARK_ROCK, i)) {
                    SoundRequestOnce(SOUND_CRUSH, &o->pos, 127, 50);
                    HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 1);
                    ObjectFree((Object *)o);
                    return;
                }
            }
        }
        if (o->safe != 0) {
            o->safe--;
        }
    }
    DrawQueueAdd(&scene_draw_list_1, RockDraw, o);
}

/*
 * @routine 8004D184 RockInit
 * WHAT IT DOES: Drops a rock behind the rider in arg.
 * HOW: It starts at the tenth part of his body with a small hop, and lasts half a
 *   minute.
 * Entry: the rock; arg is the rider. Exit: nothing.
 */
void RockInit(Rock *o) {
    SpriteSheet *sheet;

    o->safe = TICKS(60);
    o->life = TICKS(1800);
    o->rise = 0x30000;
    o->pos.x = riders[o->arg].part_places[9].x;
    o->pos.y = riders[o->arg].part_places[9].y;
    o->pos.z = riders[o->arg].part_places[9].z;
    SoundRequestOnce(SOUND_DROP, &o->pos, 127, 50);
    o->segment = riders[o->arg].path_piece;
    sheet = MemoryAddress(loaded_blocks[FILE_EFFECTS]);
    SpriteFind(sheet, 2, &o->texels, &o->palette);
    RockFall(o);
    ObjectSetUpdate(o, RockFall);
}
