/* The shots a rider fires: five kinds that seek the nearest rider ahead, and
 * the snowball a snowman throws, which flies straight on. Each kind has a
 * routine that draws it, one that moves it and one that starts it, alike but
 * for the numbers and what happens at the end. */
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
#define SOUND_BOUNCE 0x11
#define OWNER_SAFE 75            /* frames left when a bouncing shot may hit its owner */

/* marks left in touches of the rider that is hit */
#define MARK_PLAIN 8
#define MARK_ICE 0x10
#define MARK_SNOWMAN 0x40
#define MARK_BOMB 0x80
#define MARK_PARACHUTE 0x100
#define MARK_SNOWBALL 0x2000

typedef struct SpriteSheet SpriteSheet;

typedef struct Shot {
    OBJECT_HEAD(Shot);          /* arg is the rider who fired it */
    Vec3i pos;                  /* 0x18 */
    Mtx *mtx;
    s32 speed;                  /* 0x28: negative, a heading looks backwards */
    s32 rise;
    s32 texels;                 /* 0x30 */
    s32 palette;
    s16 timer;                  /* 0x38: frames it still flies */
    s16 target;                 /* the rider it turns to, or -1 */
    s16 heading;
    s16 segment;                /* the part of the course it is over */
    s8 moved;                   /* 0x40: its matrix must be made again */
} Shot;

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
s16 DirectionOfLine(s32 x, s32 z);
s16 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z);
void HitBurstMakeAtPlace(s32 x, s32 y, s32 z, s16 kind);
void ShotTrailMake(s32 x, s32 y, s32 z, s32 kind);
void BombBlastMake(s32 x, s32 y, s32 z, s32 owner);
void SoundRequestOnce(s16 sound, Vec3i *at, s16 loud, s16 pitch);
s32 GroundCellFind(s32 segment, s32 x, s32 z);
void GroundWallsPushSpeed(s32 segment, s32 x, s32 z, s32 width, s32 *push_x, s32 *push_z, s32 *step_x, s32 *step_z);
void GroundWallsPush(s32 segment, s32 x, s32 z, s32 width, s32 *push_x, s32 *push_z);
s32 GroundHeight(s32 segment, s32 x, s32 z);
s32 TouchBallRider(Vec3i *at, s32 radius, s32 mark, s16 rider);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnPoint(Xform *turn, Vec3i *from, Vec3i *to);
s32 SquareRoot(s64 square);

/*
 * @routine 80049440 ShotSeek
 * WHAT IT DOES: Finds the rider a shot should turn to.
 * HOW: Passes over its owner, riders not taking part, those flicker_timer protects and
 *   those in the states of flags 0x402000. Of the ones within reach each way
 *   and no more than 79 degrees to either side it takes the nearest.
 * Entry: where the shot is, its reach, its heading, its owner, where to put the
 *   direction. Exit: the rider or -1; *way, the direction to him.
 */
s32 ShotSeek(Vec3i *at, s32 reach, s16 heading, s16 owner, s16 *way) {
    s32 i;
    s32 best;
    s32 nearest;
    s32 dx;
    s32 dy;
    s32 dz;
    s32 dist;
    s16 found;
    s16 turn;

    nearest = reach + 0x1000;
    best = -1;
    for (i = 0; i < 4; i++) {
        if (owner != i) {
            if (riders[i].flicker_timer == 0 && !(riders[i].flags & 0x402000) && riders[i].takes_part != 0) {
                dx = riders[i].pos.x - at->x;
                if (dx < 0) {
                    dx = -dx;
                }
                if (dx < reach) {
                    dy = riders[i].feet_y - at->y;
                    if (dy < 0) {
                        dy = -dy;
                    }
                    if (dy < reach) {
                        dz = riders[i].pos.z - at->z;
                        if (dz < 0) {
                            dz = -dz;
                        }
                        if (dz < reach) {
                            found = DirectionBetween(at->x, at->z, riders[i].pos.x, riders[i].pos.z);
                            turn = found - heading;
                            turn = (turn + 0x380) & 0xFFF;
                            if (turn < 0x700) {
                                dist = SquareRoot((s64)dx * dx + (s64)dz * dz);
                                if (dist < reach && dist < nearest) {
                                    best = i;
                                    nearest = dist;
                                    *way = found;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    return best;
}

/*
 * @routine 80049664 ShotPlainDraw
 * WHAT IT DOES: Draws the plain shot.
 * HOW: A flat square turned to the eye. The matrix is made once a frame, by the
 *   first view that is near enough.
 * Entry: the shot. Exit: nothing.
 */
void ShotPlainDraw(Shot *o) {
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
 * @routine 800499A4 ShotPlainFly
 * WHAT IT DOES: Moves the plain shot and hits the rider in its way,
 *   who is thrown into a slide.
 * HOW: Turns towards the nearest rider ahead by up to 28 a frame, keeps 10 units
 *   over the ground, and ends at a wall, at a rider or when its time is up.
 * Entry: the shot. Exit: hit_by of the rider hit is the owner; attack_coming of the one it seeks
 *   is 1, so that he can guard himself.
 */
void ShotPlainFly(Shot *o) {
    s32 i;
    s32 sine;
    s32 cosine;
    s32 ground;
    s32 push_x;
    s32 push_z;
    s32 old_y;
    s32 unused1[1];
    s16 way;
    s32 unused2[1];
    Vec3i step;

    if (race_paused == 0) {
        o->target = ShotSeek(&o->pos, 0x1600000, o->heading, o->arg, &way);
        if (o->target != -1) {
            riders[o->target].attack_coming = 1;
            way = (way - o->heading) & 0xFFF;
            if (way > 0x800) {
                way -= 0x1000;
            }
            if (way > 28) {
                way = 28;
            }
            if (way < -28) {
                way = -28;
            }
            o->heading += way;
        }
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
        }
        for (i = 0; i < 4; i++) {
            if (i != o->arg) {
                if (TouchBallRider(&o->pos, SHOT_REACH, MARK_PLAIN, i)) {
                    riders[i].hit_by = o->arg;
                    o->timer = 0;
                    i = 4;
                }
            }
        }
        if (o->timer == 0) {
            SoundRequestOnce(SOUND_BURST, &o->pos, 127, 50);
            HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 2);
            ObjectFree(o);
            return;
        }
        o->timer--;
        ShotTrailMake(o->pos.x, o->pos.y, o->pos.z, 0);
    }
    DrawQueueAdd(&scene_draw_list_1, ShotPlainDraw, o);
}

/*
 * @routine 80049CE0 ShotPlainInit
 * WHAT IT DOES: Starts the plain shot.
 * HOW: The rider's body gives the way it rises and the place it starts from, 40
 *   units up and 16 ahead, or behind when he rides tail first; his own rise is
 *   added. Then it takes its first step.
 * Entry: the shot; arg is the rider who fires. Exit: nothing.
 */
void ShotPlainInit(Shot *o) {
    s32 unused;
    Vec3i from;
    Vec3i aim;
    s32 length;

    o->timer = 300;
    o->target = -1;
    o->speed = 0x130000;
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
    SpriteFind(MemoryAddress(loaded_blocks[FILE_SHOTS]), 0, &o->texels, &o->palette);
    ShotPlainFly(o);
    ObjectSetUpdate(o, ShotPlainFly);
}

/*
 * @routine 80049FB4 ShotIceDraw
 * WHAT IT DOES: Draws the freezing shot.
 * HOW: As ShotPlainDraw.
 * Entry: the shot. Exit: nothing.
 */
void ShotIceDraw(Shot *o) {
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
 * @routine 8004A2F4 ShotIceFly
 * WHAT IT DOES: Moves the freezing shot and hits the rider in its way,
 *   who is frozen.
 * HOW: As ShotPlainFly, turning by up to 24. When it hits a rider the burst makes
 *   no sound of its own.
 * Entry: the shot. Exit: hit_by of the rider hit is the owner; attack_coming of the one it seeks
 *   is 1, so that he can guard himself.
 */
void ShotIceFly(Shot *o) {
    s32 i;
    s32 sine;
    s32 cosine;
    s32 ground;
    s32 push_x;
    s32 push_z;
    s32 old_y;
    s32 unused1[1];
    s16 way;
    s32 unused2[1];
    s32 hit;
    Vec3i step;

    if (race_paused == 0) {
        o->target = ShotSeek(&o->pos, 0xE00000, o->heading, o->arg, &way);
        if (o->target != -1) {
            riders[o->target].attack_coming = 1;
            way = (way - o->heading) & 0xFFF;
            if (way > 0x800) {
                way -= 0x1000;
            }
            if (way > 24) {
                way = 24;
            }
            if (way < -24) {
                way = -24;
            }
            o->heading += way;
        }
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
        hit = 0;
        if (push_x != 0 || push_z != 0) {
            o->timer = 0;
            o->pos.x += push_x;
            o->pos.z += push_z;
        }
        for (i = 0; i < 4; i++) {
            if (i != o->arg) {
                if (TouchBallRider(&o->pos, SHOT_REACH, MARK_ICE, i)) {
                    riders[i].hit_by = o->arg;
                    hit = 1;
                    o->timer = 0;
                    i = 4;
                }
            }
        }
        if (o->timer == 0) {
            if (hit == 0) {
                SoundRequestOnce(SOUND_BURST, &o->pos, 127, 50);
            }
            HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 2);
            ObjectFree(o);
            return;
        }
        o->timer--;
        ShotTrailMake(o->pos.x, o->pos.y, o->pos.z, 2);
    }
    DrawQueueAdd(&scene_draw_list_1, ShotIceDraw, o);
}

/*
 * @routine 8004A648 ShotIceInit
 * WHAT IT DOES: Starts the freezing shot.
 * HOW: As ShotPlainInit.
 * Entry: the shot; arg is the rider who fires. Exit: nothing.
 */
void ShotIceInit(Shot *o) {
    s32 unused;
    Vec3i from;
    Vec3i aim;
    s32 length;

    o->timer = 300;
    o->target = -1;
    o->speed = 0x150000;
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
    SpriteFind(MemoryAddress(loaded_blocks[FILE_SHOTS]), 2, &o->texels, &o->palette);
    ShotIceFly(o);
    ObjectSetUpdate(o, ShotIceFly);
}

/*
 * @routine 8004A91C ShotSnowmanDraw
 * WHAT IT DOES: Draws the snowman shot.
 * HOW: As ShotPlainDraw.
 * Entry: the shot. Exit: nothing.
 */
void ShotSnowmanDraw(Shot *o) {
    s32 unused1[1];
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
 * @routine 8004AC5C ShotSnowmanFly
 * WHAT IT DOES: Moves the snowman shot and hits the rider in its way,
 *   who becomes a snowman.
 * HOW: As ShotPlainFly, but it bounces off the walls, and once it has 74 frames
 *   left it hits its owner as well.
 * Entry: the shot. Exit: hit_by of the rider hit is the owner; attack_coming of the one it seeks
 *   is 1, so that he can guard himself.
 */
void ShotSnowmanFly(Shot *o) {
    s32 i;
    s32 sine;
    s32 cosine;
    s32 ground;
    s32 push_x;
    s32 push_z;
    s32 old_y;
    s32 unused1[1];
    s16 way;
    s32 unused2[1];
    Vec3i step;

    if (race_paused == 0) {
        o->target = ShotSeek(&o->pos, 0x600000, o->heading, o->arg, &way);
        if (o->target != -1) {
            riders[o->target].attack_coming = 1;
            way = (way - o->heading) & 0xFFF;
            if (way > 0x800) {
                way -= 0x1000;
            }
            if (way > 28) {
                way = 28;
            }
            if (way < -28) {
                way = -28;
            }
            o->heading += way;
        }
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
        GroundWallsPushSpeed(o->segment, o->pos.x, o->pos.z, SHOT_WIDTH, &push_x, &push_z, &step.x, &step.z);
        if (push_x != 0 || push_z != 0) {
            o->rise = 0;
            o->pos.x += push_x;
            o->pos.z += push_z;
            o->heading = DirectionOfLine(step.x, step.z);
            SoundRequestOnce(SOUND_BOUNCE, &o->pos, 127, 50);
        }
        for (i = 0; i < 4; i++) {
            if (i != o->arg || o->timer < OWNER_SAFE) {
                if (TouchBallRider(&o->pos, SHOT_REACH, MARK_SNOWMAN, i)) {
                    riders[i].hit_by = o->arg;
                    o->timer = 0;
                    i = 4;
                }
            }
        }
        if (o->timer == 0) {
            SoundRequestOnce(SOUND_BURST, &o->pos, 127, 50);
            HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 2);
            ObjectFree(o);
            return;
        }
        o->timer--;
        ShotTrailMake(o->pos.x, o->pos.y, o->pos.z, 3);
    }
    DrawQueueAdd(&scene_draw_list_1, ShotSnowmanDraw, o);
}

/*
 * @routine 8004AFE4 ShotSnowmanInit
 * WHAT IT DOES: Starts the snowman shot.
 * HOW: As ShotPlainInit.
 * Entry: the shot; arg is the rider who fires. Exit: nothing.
 */
void ShotSnowmanInit(Shot *o) {
    s32 unused;
    Vec3i from;
    Vec3i aim;
    s32 length;

    o->timer = 180;
    o->target = -1;
    o->speed = 0x170000;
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
    SpriteFind(MemoryAddress(loaded_blocks[FILE_SHOTS]), 3, &o->texels, &o->palette);
    ShotSnowmanFly(o);
    ObjectSetUpdate(o, ShotSnowmanFly);
}

/*
 * @routine 8004B2B8 SnowballDraw
 * WHAT IT DOES: Draws the snowman's snowball.
 * HOW: As ShotPlainDraw.
 * Entry: the snowball. Exit: nothing.
 */
void SnowballDraw(Shot *o) {
    s32 unused1[1];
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
 * @routine 8004B5F8 SnowballFly
 * WHAT IT DOES: Moves the snowman's snowball and hits whoever is in its way.
 * HOW: Straight on, 10 units over the ground at the lowest. It bursts at a rider;
 *   at a wall or when its time is up it is just gone.
 * Entry: the snowball. Exit: nothing.
 */
void SnowballFly(Shot *o) {
    s32 i;
    s32 sine;
    s32 cosine;
    s32 ground;
    s32 push_x;
    s32 push_z;
    s32 unused1;
    s32 old_y;
    s32 unused[2];
    Vec3i step;

    if (race_paused == 0) {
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
        }
        for (i = 0; i < 4; i++) {
            if (TouchBallRider(&o->pos, SHOT_REACH, MARK_SNOWBALL, i)) {
                SoundRequestOnce(SOUND_BURST, &o->pos, 127, 50);
                HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 2);
                o->timer = 0;
                i = 4;
            }
        }
        if (o->timer == 0) {
            ObjectFree(o);
            return;
        }
        o->timer--;
        ShotTrailMake(o->pos.x, o->pos.y, o->pos.z, 3);
    }
    DrawQueueAdd(&scene_draw_list_1, SnowballDraw, o);
}

/*
 * @routine 8004B83C SnowballInit
 * WHAT IT DOES: Starts the snowman's snowball.
 * HOW: It lasts a second and does not turn. Its place and heading are there
 *   already, from SnowballThrow.
 * Entry: the snowball. Exit: nothing.
 */
void SnowballInit(Shot *o) {
    SpriteSheet *sheet;

    o->timer = 60;
    o->target = -1;
    o->speed = -0x100000;
    o->rise = 0;
    sheet = MemoryAddress(loaded_blocks[FILE_SHOTS]);
    SpriteFind(sheet, 3, &o->texels, &o->palette);
    SnowballFly(o);
    ObjectSetUpdate(o, SnowballFly);
}

/*
 * @routine 8004B8B4 SnowballThrow
 * WHAT IT DOES: Throws a snowman's snowball.
 * HOW: Makes the object and fills in where it starts and where it goes; without
 *   room for one nothing is thrown.
 * Entry: the place, the part of the course it is over, the heading. Exit: nothing.
 */
void SnowballThrow(s32 x, s32 y, s32 z, s16 segment, s16 heading) {
    Shot *o;

    o = (Shot *)ObjectMake(SnowballInit, 0, 30);
    if (o != NULL) {
        o->pos.x = x;
        o->pos.y = y;
        o->pos.z = z;
        o->heading = heading;
        o->segment = segment;
    }
}

/*
 * @routine 8004B934 ShotBombDraw
 * WHAT IT DOES: Draws the bomb.
 * HOW: As ShotPlainDraw.
 * Entry: the shot. Exit: nothing.
 */
void ShotBombDraw(Shot *o) {
    s32 unused1[1];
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
 * @routine 8004BC74 ShotBombFly
 * WHAT IT DOES: Moves the bomb and hits the rider in its way,
 *   who is blown up.
 * HOW: As ShotPlainFly, turning by up to 16. It ends in a blast, which tells the
 *   riders it hits whose it was.
 * Entry: the shot. Exit: hit_by of a rider it touches is the owner; attack_coming of the one it
 *   seeks is 1.
 */
void ShotBombFly(Shot *o) {
    s32 i;
    s32 sine;
    s32 cosine;
    s32 ground;
    s32 push_x;
    s32 push_z;
    s32 old_y;
    s32 unused1[1];
    s16 way;
    s32 unused2[1];
    Vec3i step;

    if (race_paused == 0) {
        o->target = ShotSeek(&o->pos, 0xA00000, o->heading, o->arg, &way);
        if (o->target != -1) {
            riders[o->target].attack_coming = 1;
            way = (way - o->heading) & 0xFFF;
            if (way > 0x800) {
                way -= 0x1000;
            }
            if (way > 16) {
                way = 16;
            }
            if (way < -16) {
                way = -16;
            }
            o->heading += way;
        }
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
        }
        for (i = 0; i < 4; i++) {
            if (i != o->arg) {
                if (TouchBallRider(&o->pos, SHOT_REACH, MARK_BOMB, i)) {
                    riders[i].hit_by = o->arg;
                    o->timer = 0;
                    i = 4;
                }
            }
        }
        if (o->timer == 0) {
            BombBlastMake(o->pos.x, o->pos.y, o->pos.z, o->arg);
            ObjectFree(o);
            return;
        }
        o->timer--;
        ShotTrailMake(o->pos.x, o->pos.y, o->pos.z, 4);
    }
    DrawQueueAdd(&scene_draw_list_1, ShotBombDraw, o);
}

/*
 * @routine 8004BFA0 ShotBombInit
 * WHAT IT DOES: Starts the bomb.
 * HOW: As ShotPlainInit.
 * Entry: the shot; arg is the rider who fires. Exit: nothing.
 */
void ShotBombInit(Shot *o) {
    s32 unused;
    Vec3i from;
    Vec3i aim;
    s32 length;

    o->timer = 300;
    o->target = -1;
    o->speed = 0x110000;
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
    SpriteFind(MemoryAddress(loaded_blocks[FILE_SHOTS]), 4, &o->texels, &o->palette);
    ShotBombFly(o);
    ObjectSetUpdate(o, ShotBombFly);
}

/*
 * @routine 8004C274 ShotParachuteDraw
 * WHAT IT DOES: Draws the parachute shot.
 * HOW: As ShotPlainDraw.
 * Entry: the shot. Exit: nothing.
 */
void ShotParachuteDraw(Shot *o) {
    s32 unused1[1];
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
 * @routine 8004C5B4 ShotParachuteFly
 * WHAT IT DOES: Moves the parachute shot and hits the rider in its way,
 *   who is sent up on a parachute.
 * HOW: As ShotPlainFly, turning by up to 18.
 * Entry: the shot. Exit: hit_by of the rider hit is the owner; attack_coming of the one it seeks
 *   is 1, so that he can guard himself.
 */
void ShotParachuteFly(Shot *o) {
    s32 i;
    s32 sine;
    s32 cosine;
    s32 ground;
    s32 push_x;
    s32 push_z;
    s32 old_y;
    s32 unused1[1];
    s16 way;
    s32 unused2[1];
    Vec3i step;

    if (race_paused == 0) {
        o->target = ShotSeek(&o->pos, 0x1200000, o->heading, o->arg, &way);
        if (o->target != -1) {
            riders[o->target].attack_coming = 1;
            way = (way - o->heading) & 0xFFF;
            if (way > 0x800) {
                way -= 0x1000;
            }
            if (way > 18) {
                way = 18;
            }
            if (way < -18) {
                way = -18;
            }
            o->heading += way;
        }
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
        }
        for (i = 0; i < 4; i++) {
            if (i != o->arg) {
                if (TouchBallRider(&o->pos, SHOT_REACH, MARK_PARACHUTE, i)) {
                    riders[i].hit_by = o->arg;
                    o->timer = 0;
                    i = 4;
                }
            }
        }
        if (o->timer == 0) {
            SoundRequestOnce(SOUND_BURST, &o->pos, 127, 50);
            HitBurstMakeAtPlace(o->pos.x, o->pos.y, o->pos.z, 2);
            ObjectFree(o);
            return;
        }
        o->timer--;
        ShotTrailMake(o->pos.x, o->pos.y, o->pos.z, 1);
    }
    DrawQueueAdd(&scene_draw_list_1, ShotParachuteDraw, o);
}

/*
 * @routine 8004C8F0 ShotParachuteInit
 * WHAT IT DOES: Starts the parachute shot.
 * HOW: As ShotPlainInit.
 * Entry: the shot; arg is the rider who fires. Exit: nothing.
 */
void ShotParachuteInit(Shot *o) {
    s32 unused;
    Vec3i from;
    Vec3i aim;
    s32 length;

    o->timer = 300;
    o->target = -1;
    o->speed = 0x130000;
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
    SpriteFind(MemoryAddress(loaded_blocks[FILE_SHOTS]), 1, &o->texels, &o->palette);
    ShotParachuteFly(o);
    ObjectSetUpdate(o, ShotParachuteFly);
}
