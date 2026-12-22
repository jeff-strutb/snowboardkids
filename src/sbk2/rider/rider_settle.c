/* A rider and the course after he has moved: kept out of the walls, laid on the
 * snow, and told what he rides on. */
#include "sbk2.h"

#define UNIT 0x2000            /* 1 in the game's fractions */
#define PUSH_LEAST 0x8000      /* a wall that moves him less than this is only leant against */
#define SPEED_LEAST 0x30000
#define PUSH_BACK_MOST 0x40000
#define SEARCH_HEIGHT 0x100000
#define JUMP_ROOM 0x3C00000    /* how far above the ground he may get */

/* rider_flags */
enum {
    ON_SNOW = 0x1, RIDES_BACKWARDS = 0x2, AT_WALL = 0x10, KEPT_IN_PLACE = 0x100, OFF_GROUND = 0x200, KNOCKED = 0x1000, HELD = 0x10000,
    CARRIED = 0x20000
};
/* which side of the board hit the wall */
enum { SIDE_NONE = 0, SIDE_1 = 1, SIDE_2 = 2 };
/* Race.mode */
enum { MODE_BOSS_7 = 1, MODE_BOSS_3 = 2, MODE_BOSS_11 = 3 };

/* the scene of the race, as far as it is used here */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ s32 ground[5];
    /* 0x44 */ u8 pad44[0x36];
    /* 0x7A */ u8 mode;
} Race;

/* a place or a speed in a rider's record */
#define VEC(field) (*(Vec3i *)&(field))

void TouchRiders();
void TouchBoss();
s32 GroundFindCell();
s32 GroundKeepOffWalls();
s32 SquareRootLong(s64 square);
void HitAskHardPush();
void TurnY(Xform *turn, u16 angle);
void PointTurnBack();
s16 DirectionOfLine();
void HitAskGround();
void GroundKeepBelowCeiling();
s32 GroundHeightGet();
void GroundLayRider();
void GroundKindGet();
void HitAskStrong();
void HitAskStrongest();

/*
 * @routine 820B82D8 RiderSettle
 * WHAT IT DOES: Settles a rider against the course after his state has moved him: other riders and walls push him out, a hard knock throws
 *   him back, he is laid on the snow, and what kind of ground he is on is read.
 * HOW: When the course moved him he is at a wall. If that was more than PUSH_LEAST the way he was pushed is seen from him: from one side
 *   or the other, at some speed, he is thrown back. For that his speed is split along the wall and into it, the part into the wall turned
 *   round and held to PUSH_BACK_MOST. He may not get more than JUMP_ROOM above the ground. ground_kind is the kind of ground, ground_echo what its
 *   byte holds beside, and after three frames on kind 1 or at once on kind 2 something is done about it.
 * Entry: the rider. Exit: nothing.
 */
void RiderSettle(Player *p) {
    Vec3i moved;
    Vec3i way;
    Vec3i unused;
    Xform turn;
    Race *race;
    s32 push;
    s32 angle;
    s32 side;
    s32 x;
    s32 z;
    s32 speed_x;
    s32 speed_z;
    s32 along;
    s32 into;
    s32 limit;

    race = SceneMemory();
    switch (race->mode) {
    case 0:
    case 4:
    case 5:
    case 6:
    case 7:
    case 8:
    default:
        TouchRiders(p);
        break;
    case MODE_BOSS_7:
    case MODE_BOSS_3:
    case MODE_BOSS_11:
        TouchBoss(p);
        break;
    }
    p->ground_cell = GroundFindCell(p, race->ground, p->ground_cell, &p->place_x);
    VEC(p->drawn_place_x) = VEC(p->place_x);
    if (!(p->rider_flags & KEPT_IN_PLACE)) {
        moved = VEC(p->place_x);
        if (GroundKeepOffWalls(p) == -1 && (moved.x != p->place_x || moved.z != p->place_z)) {
            p->rider_flags |= AT_WALL;
            moved.x = p->place_x - moved.x;
            moved.z = p->place_z - moved.z;
            push = SquareRootLong((s64)moved.x * moved.x + (s64)moved.z * moved.z);
            if (push > PUSH_LEAST) {
                if (p->rider_flags & KNOCKED) {
                    HitAskHardPush(p, &moved);
                } else {
                    TurnY(&turn, p->turn + p->board_tilt);
                    PointTurnBack(&moved, &turn, &way);
                    side = SIDE_NONE;
                    angle = DirectionOfLine(way.x, way.z);
                    if (p->rider_flags & RIDES_BACKWARDS) {
                        if (angle >= 0x1000 && angle < 0x1680) {
                            side = SIDE_1;
                        }
                        if (angle > 0x980 && angle < 0x1000) {
                            side = SIDE_2;
                        }
                    } else {
                        if (angle > 0x1980) {
                            side = SIDE_1;
                        }
                        if (angle < 0x680) {
                            side = SIDE_2;
                        }
                    }
                    if (side != SIDE_NONE && SquareRootLong((s64)p->speed_x * p->speed_x + (s64)p->speed_z * p->speed_z) > SPEED_LEAST) {
                        x = (s64)moved.x * UNIT / push;
                        z = (s64)moved.z * UNIT / push;
                        speed_x = p->speed_x;
                        speed_z = p->speed_z;
                        along = ((s64)z * speed_x + (s64)-x * speed_z) / UNIT;
                        into = ((s64)x * speed_x + (s64)z * speed_z) / UNIT;
                        if (into < 0) {
                            into = -into;
                            if (into > PUSH_BACK_MOST) {
                                into = PUSH_BACK_MOST;
                            }
                            way.x = (s64)z * along / UNIT + (s64)x * into / UNIT;
                            way.z = (s64)-x * along / UNIT + (s64)z * into / UNIT;
                            HitAskGround(p, side, &way);
                        }
                    }
                }
            }
        } else {
            p->rider_flags &= ~AT_WALL;
        }
        GroundKeepBelowCeiling(p);
        limit = GroundHeightGet(race->ground, p->ground_cell, &p->place_x, SEARCH_HEIGHT) + JUMP_ROOM;
        if (limit < p->place_y) {
            p->place_y = limit;
        }
    }
    if (!(p->rider_flags & OFF_GROUND)) {
        GroundLayRider(p);
        VEC(p->drawn_place_x) = VEC(p->place_x);
    }
    if (p->rider_flags & CARRIED) {
        p->rider_flags &= ~ON_SNOW;
    }
    GroundKindGet(race->ground, p->ground_cell, &p->place_x, &p->ground_kind, &p->ground_tint);
    p->ground_echo = p->ground_kind >> 4;
    p->ground_kind &= 0xF;
    if (p->rider_flags & HELD) {
        p->ground_kind = 0;
    } else if (p->rider_flags & CARRIED) {
        p->ground_kind = 0;
        p->ground_tint &= 0xF0;
    }
    if (p->ground_kind == 1) {
        if (p->unsteady_frames == 3) {
            HitAskStrong(p);
        } else {
            p->unsteady_frames++;
        }
    } else {
        p->unsteady_frames = 0;
    }
    if (p->ground_kind == 2) {
        HitAskStrongest(p);
    }
}
