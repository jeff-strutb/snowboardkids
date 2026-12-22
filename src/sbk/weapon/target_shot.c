/* The shots of the shot game: they fly straight on, and the targets look for
 * them on a list the rider keeps. */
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

#define FILE_SHOTS 30
#define SHOT_HEIGHT 0xA0000     /* it never comes nearer to the ground */
#define SHOT_WIDTH 0x20000      /* against the walls */
#define SHOT_REACH 0x30000      /* against the riders */
#define GRAVITY 0x20000
#define BACKWARDS 0x400         /* in flags: the rider goes tail first */
#define SOUND_BURST 10
#define SOUND_TARGET 0x11

typedef struct SpriteSheet SpriteSheet;

typedef struct TargetShot {
    OBJECT_HEAD(TargetShot);    /* arg is the rider who fired it */
    Vec3i pos;                  /* 0x18 */
    Mtx *mtx;
    s32 speed;                  /* 0x28: negative, a heading looks backwards */
    s32 rise;
    s32 texels;                 /* 0x30 */
    s32 palette;
    s16 timer;                  /* 0x38: frames it still flies */
    s16 target;                 /* set to -1 and not used */
    s16 heading;
    s16 segment;                /* the part of the course it is over */
    ShotNode node;              /* 0x40 */
    s8 moved;                   /* 0x58: its matrix must be made again */
} TargetShot;

extern u8 race_paused;            /* the race is paused */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* turns a flat picture towards the eye */
extern Xform xform_identity;         /* no turn, no move */
extern Gfx flat_drawing_begin[];         /* sets up: see-through sprites */
extern Gfx flat_drawing_end[];         /* and back */
extern s16 loaded_blocks[];         /* the loaded files' handles */
extern void *scene_draw_list_1;         /* draw list, things of the course */
extern Vtx shot_square[];         /* the square a shot is drawn on */

SpriteSheet *MemoryAddress(s32 block);
void SpriteFind(SpriteSheet *sheet, u16 index, s32 *texels, s32 *palette);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *at);
void HitBurstMakeAtPlace(s32 x, s32 y, s32 z, s16 kind);
void ShotTrailMake(s32 x, s32 y, s32 z, s32 kind);
void ObjectFree();
void SoundRequestOnce(s16 sound, Vec3i *at, s16 loud, s16 pitch);
s32 GroundCellFind(s32 segment, s32 x, s32 z);
void GroundWallsPush(s32 segment, s32 x, s32 z, s32 width, s32 *push_x, s32 *push_z);
s32 GroundHeight(s32 segment, s32 x, s32 z);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnPoint(Xform *turn, Vec3i *from, Vec3i *to);
s32 SquareRoot(s64 square);

/*
 * @routine 8004D280 TargetShotDraw
 * WHAT IT DOES: Draws a shot of the shot game.
 * HOW: A flat square turned to the eye. The matrix is made once a frame, by the
 *   first view that is near enough.
 * Entry: the shot. Exit: nothing.
 */
void TargetShotDraw(TargetShot *o) {
    s32 unused1[1];
    Xform place;
    s32 unused2[1];

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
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
            gSPVertex(gfx_next++, shot_square, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
            gSPDisplayList(gfx_next++, flat_drawing_end);
        }
    }
}

/*
 * @routine 8004D5C0 TargetShotFly
 * WHAT IT DOES: Moves a shot of the shot game and puts it where the targets look.
 * HOW: Straight on, 10 units over the ground at the lowest. It ends at a wall, at a
 *   target or when its time is up, and only then does the rider get it back to
 *   fire again. Each frame it goes to the front of the rider's list, which
 *   starts empty.
 * Entry: the shot. Exit: shots is its node; shots_left goes up when it ends.
 */
void TargetShotFly(TargetShot *o) {
    s32 unused1[1];
    s32 sine;
    s32 cosine;
    s32 ground;
    s32 push_x;
    s32 push_z;
    s32 old_y;
    s32 unused2[3];
    Vec3i step;

    if (race_paused == 0) {
        if (o->node.hit == 0) {
            sine = Sine(o->heading);
            cosine = Cosine(o->heading);
            step.x = (s64)sine * o->speed / 0x1000;
            step.z = (s64)cosine * o->speed / 0x1000;
            old_y = o->pos.y;
            o->pos.x += step.x;
            o->pos.y += o->rise;
            o->pos.z += step.z;
            o->segment = GroundCellFind(o->segment, o->pos.x, o->pos.z);
            ground = GroundHeight(o->segment, o->pos.x, o->pos.z) + SHOT_HEIGHT;
            if (o->pos.y < ground) {
                o->pos.y = ground;
            }
            o->rise = o->pos.y - old_y - GRAVITY;
            GroundWallsPush(o->segment, o->pos.x, o->pos.z, SHOT_WIDTH, &push_x, &push_z);
            if (push_x != 0 || push_z != 0) {
                o->timer = 0;
                o->pos.x += push_x;
                o->pos.z += push_z;
                SoundRequestOnce(SOUND_BURST, &o->pos, 127, 50);
            }
        } else {
            o->timer = 0;
            SoundRequestOnce(SOUND_TARGET, &o->pos, 127, 50);
        }
        if (o->timer == 0) {
            HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 2);
            ObjectFree(o);
            riders[o->arg].shots_left++;
            return;
        }
        o->timer--;
        ShotTrailMake(o->pos.x, o->pos.y, o->pos.z, 5);
        o->node.pos = o->pos;
        o->node.radius = 0x30000;
        o->node.next = riders[o->arg].shots;
        riders[o->arg].shots = &o->node;
    }
    DrawQueueAdd(&scene_draw_list_1, TargetShotDraw, o);
}

/*
 * @routine 8004D880 TargetShotInit
 * WHAT IT DOES: Starts a shot of the shot game.
 * HOW: The rider's body gives the way it rises and the place it starts from, 40
 *   units up and 16 ahead, or behind when he rides tail first; his own rise is
 *   added. Then it takes its first step.
 * Entry: the shot; arg is the rider who fires. Exit: nothing.
 */
void TargetShotInit(Object *arg) {
    TargetShot *o = (TargetShot *)arg;
    Vec3i from;
    Vec3i aim;
    s32 length;

    o->timer = 300;
    o->target = -1;
    o->speed = 0x120000;
    from.z = 0;
    from.y = 0;
    from.x = 0x1000;
    if (riders[o->arg].flags & BACKWARDS) {
        from.x = -0x1000;
    }
    TurnPoint(&riders[o->arg].part_places[0], &from, &aim);
    length = SquareRoot((s64)aim.x * aim.x + (s64)aim.z * aim.z);
    if (length != 0) {
        o->rise = (s64)o->speed * aim.y / length;
    } else {
        o->rise = -o->speed;
    }
    o->rise += riders[o->arg].speed.y;
    o->speed = -o->speed;
    o->heading = riders[o->arg].heading;
    from.z = 0;
    from.y = 0x280000;
    from.x = 0x100000;
    if (riders[o->arg].flags & BACKWARDS) {
        from.x = -0x100000;
        o->heading += 0x800;
    }
    TurnPoint(&riders[o->arg].part_places[0], &from, &o->pos);
    o->pos.x += riders[o->arg].part_places[0].x;
    o->pos.y += riders[o->arg].part_places[0].y;
    o->pos.z += riders[o->arg].part_places[0].z;
    o->segment = riders[o->arg].path_piece;
    SpriteFind(MemoryAddress(loaded_blocks[FILE_SHOTS]), 5, &o->texels, &o->palette);
    o->node.hit = 0;
    TargetShotFly(o);
    ObjectSetUpdate(o, TargetShotFly);
}
