/* The shots of the shot game: they fly straight on, and the targets look for
 * them on a list the rider keeps. */
#include "sbk.h"

#define FILE_SHOTS 30
#define SHOT_HEIGHT 0xA0000     /* it never comes nearer to the ground */
#define SHOT_WIDTH 0x20000      /* against the walls */
#define GRAVITY 0x20000
#define BACKWARDS 0x400         /* in flags: the rider goes tail first */
#define SOUND_BURST 10
#define SOUND_TARGET 0x11

typedef struct TargetShot {
    OBJECT_HEAD(TargetShot);    /* arg is the rider who fired it */
    Vec3i pos;
    Mtx *mtx;
    s32 speed;                  /* a console's frame; negative, a heading looks backwards */
    s32 rise;                   /* the same */
    const SbkImage *texels;
    const SbkPalette *palette;
    s16 timer;                  /* ticks it still flies */
    s16 target;                 /* set to -1 and not used */
    s16 heading;
    s16 segment;                /* the part of the course it is over */
    ShotNode node;
    s8 moved;                   /* its matrix must be made again */
} TargetShot;
OBJECT_FITS(TargetShot);

extern u8 race_paused;            /* the race is paused */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Xform xform_identity;         /* no turn, no move */
extern Gfx flat_drawing_begin[];         /* sets up: see-through sprites */
extern Gfx flat_drawing_end[];         /* and back */
extern Vtx shot_square[];         /* the square a shot is drawn on */

/*
 * @routine 8004D280 TargetShotDraw
 * WHAT IT DOES: Draws a shot of the shot game.
 * HOW: A flat square turned to the eye. The matrix is made once a frame, by the
 *   first view that is near enough.
 * Entry: the shot. Exit: nothing.
 */
void TargetShotDraw(TargetShot *o) {
    Xform place;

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
            gDPLoadTextureBlock_4b(gfx_next++, o->texels, G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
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
 *   fire again. Each tick it goes to the front of the rider's list, which
 *   starts empty.
 * Entry: the shot. Exit: shots is its node; shots_left goes up when it ends.
 */
void TargetShotFly(TargetShot *o) {
    s32 sine;
    s32 cosine;
    s32 ground;
    s32 push_x;
    s32 push_z;
    s32 old_y;
    Vec3i step;

    if (race_paused == 0) {
        if (o->node.hit == 0) {
            sine = Sine(o->heading);
            cosine = Cosine(o->heading);
            step.x = (s64)sine * o->speed / 0x1000;
            step.z = (s64)cosine * o->speed / 0x1000;
            old_y = o->pos.y;
            o->pos.x += TickStep(step.x);
            o->pos.y += TickStep(o->rise) + TickRest(GRAVITY);
            o->pos.z += TickStep(step.z);
            o->segment = GroundCellFind(o->segment, o->pos.x, o->pos.z);
            ground = GroundHeight(o->segment, o->pos.x, o->pos.z) + SHOT_HEIGHT;
            if (o->pos.y < ground) {
                o->pos.y = ground;
                o->rise = (ground - old_y) * (tick_hz / 30);
            }
            o->rise -= TickStep(GRAVITY);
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
            ObjectFree((Object *)o);
            riders[o->arg].shots_left++;
            return;
        }
        o->timer--;
        if (TICK_WHOLE) {
            ShotTrailMake(o->pos.x, o->pos.y, o->pos.z, 5);
        }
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
void TargetShotInit(TargetShot *o) {
    Vec3i from;
    Vec3i aim;
    s32 length;

    o->timer = TICKS(300);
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
