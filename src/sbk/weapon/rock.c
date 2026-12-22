/* The rock a rider drops behind him: it falls, lies on the slope for half a
 * minute, and knocks over whoever runs into it. */
#include "sbk.h"

/* Loads a picture of 16 by 16 dots and 16 colours. */
#define gDPLoadBlock_4b_16x16(pkt, timg)                                \
{                                                                       \
    gDPSetTextureImage(pkt, G_IM_FMT_CI, G_IM_SIZ_16b, 1, timg);        \
    gDPSetTile(pkt, G_IM_FMT_CI, G_IM_SIZ_16b, 0, 0, G_TX_LOADTILE, 0, G_TX_CLAMP, 0, 0, G_TX_CLAMP, 0, 0); \
    gDPLoadSync(pkt);                                                   \
    gDPLoadBlock(pkt, G_TX_LOADTILE, 0, 0, 63, 0x800);                  \
    gDPPipeSync(pkt);                                                   \
    gDPSetTile(pkt, G_IM_FMT_CI, G_IM_SIZ_4b, 1, 0, G_TX_RENDERTILE, 0, G_TX_CLAMP, 0, 0, G_TX_CLAMP, 0, 0); \
    gDPSetTileSize(pkt, G_TX_RENDERTILE, 0, 0, 15 << 2, 15 << 2);       \
}

#define FILE_EFFECTS 28
#define ROCK_HEIGHT 0x30000     /* over the ground when it lies */
#define ROCK_REACH 0x30000
#define MARK_ROCK 0x400         /* in touches of the rider that is hit */
#define BLINK_TIME 30           /* it blinks for its last frames */
#define SOUND_CRUSH 0x14
#define SOUND_DROP 0x6A

typedef struct SpriteSheet SpriteSheet;

typedef struct Rock {
    OBJECT_HEAD(Rock);          /* arg is the rider who dropped it */
    Vec3i pos;                  /* 0x18 */
    Mtx *mtx;
    s32 pad28;
    s32 rise;                   /* 0x2C */
    s32 texels;
    s32 palette;
    s16 safe;                   /* 0x38: frames for which its owner is not hit */
    s16 life;                   /* frames it lies there */
    s16 pad3C[2];
    s16 segment;                /* 0x40: the part of the course it is over */
    s8 moved;                   /* its matrix must be made again */
} Rock;

extern u8 race_paused;            /* the race is paused */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* turns a flat picture towards the eye */
extern Xform xform_identity;         /* no turn, no move */
extern Gfx flat_drawing_begin[];         /* sets up: see-through sprites */
extern Gfx flat_drawing_end[];         /* and back */
extern s16 loaded_blocks[];         /* the loaded files' handles */
extern void *scene_draw_list_1;         /* draw list, things of the course */
extern s16 frames_built;           /* counts frames */
extern Vtx rock_square[];         /* the square it is drawn on */

SpriteSheet *MemoryAddress(s32 block);
void SpriteFind(SpriteSheet *sheet, u16 index, s32 *texels, s32 *palette);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *at);
void HitBurstMakeAtPlace(s32 x, s32 y, s32 z, s16 kind);
void SoundRequestOnce(s16 sound, Vec3i *at, s16 loud, s16 pitch);
s32 GroundCellFind(s32 segment, s32 x, s32 z);
s32 GroundHeight(s32 segment, s32 x, s32 z);
s32 TouchBallRider(Vec3i *at, s32 radius, s32 mark, s16 rider);

/*
 * @routine 8004CBC4 RockDraw
 * WHAT IT DOES: Draws the rock.
 * HOW: A flat square turned to the eye. In its last half second only every other
 *   frame.
 * Entry: the rock. Exit: nothing.
 */
void RockDraw(Rock *o) {
    s32 unused1[1];
    Xform place;

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
    if (o->life > BLINK_TIME || (frames_built & 1)) {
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
                gDPLoadBlock_4b_16x16(gfx_next++, o->texels);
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
 * HOW: Tries all four riders each frame. A pause does not stop its time.
 * Entry: the rock. Exit: nothing.
 */
void RockLie(Object *arg) {
    Rock *o = (Rock *)arg;
    s32 i;

    if (o->life != 0) {
        o->life--;
    } else {
        ObjectFree(o);
        return;
    }
    for (i = 0; i < 4; i++) {
        if (TouchBallRider(&o->pos, ROCK_REACH, MARK_ROCK, i)) {
            SoundRequestOnce(SOUND_CRUSH, &o->pos, 127, 50);
            HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 1);
            ObjectFree(o);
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
        o->pos.y += o->rise;
        o->rise -= 0x6000;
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
                    ObjectFree(o);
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

    o->safe = 60;
    o->life = 1800;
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
