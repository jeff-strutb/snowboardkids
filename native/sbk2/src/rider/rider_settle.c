/* A rider and the course after he has moved: kept out of the walls, laid on the
 * snow, and told what he rides on. */
#include "ride.h"

#define UNIT 0x2000            /* 1 in the game's fractions */
#define PUSH_LEAST 0x8000      /* a wall that moves him less than this is only leant against */
#define SPEED_LEAST 0x30000
#define PUSH_BACK_MOST 0x40000
#define JUMP_ROOM 0x3C00000    /* how far above the ground he may get */

/* which side of the board hit the wall: the blow asked for */
enum { SIDE_NONE = 0, SIDE_1 = BLOW_SHOVED, SIDE_2 = BLOW_SHOVED_BACK };

/*
 * @routine 820B82D8 RiderSettle
 * WHAT IT DOES: Settles a rider against the course after his state has moved him: other riders and walls push him out, a hard knock throws
 *   him back, he is laid on the snow, and what kind of ground he is on is read.
 * HOW: When the course moved him he is at a wall. If that was more than PUSH_LEAST the way he was pushed is seen from him: from one side
 *   or the other, at some speed, he is thrown back. For that his speed is split along the wall and into it, the part into the wall turned
 *   round and held to PUSH_BACK_MOST. He may not get more than JUMP_ROOM above the ground. ground_kind is the kind of ground, in_tunnel what its
 *   byte holds beside, and after three steps on kind 1 or at once on kind 2 something is done about it. It is called in
 *   every tick; how far the wall moved him counts as the push of a whole step.
 * Entry: the rider. Exit: nothing.
 */
void RiderSettle(Player *p) {
    Vec3i moved;
    Vec3i way;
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
    case MODE_BOSS_7:
    case MODE_BOSS_3:
    case MODE_BOSS_11:
        TouchBoss(p);
        break;
    default:
        TouchRiders(p);
        break;
    }
    p->ground_cell = GroundFindCell(p, &race->ground, p->ground_cell, &p->place);
    p->heading.t = p->place;
    if (!(p->rider_flags & KEPT_IN_CELL)) {
        moved = p->place;
        if (GroundKeepOffWalls(p) == -1 && (moved.x != p->place.x || moved.z != p->place.z)) {
            p->rider_flags |= AT_WALL;
            moved.x = (p->place.x - moved.x) * tick_rate;
            moved.z = (p->place.z - moved.z) * tick_rate;
            push = SquareRootLong((s64)moved.x * moved.x + (s64)moved.z * moved.z);
            if (push > PUSH_LEAST) {
                if (p->rider_flags & IN_TRICK) {
                    HitAskHardPush(p, &moved);
                } else {
                    TurnY(&turn, p->turn + p->board_tilt);
                    PointTurnBack(&moved, &turn, &way);
                    side = SIDE_NONE;
                    angle = DirectionOfLine(way.x, way.z);
                    if (p->rider_flags & BACKWARDS) {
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
                    if (side != SIDE_NONE && SquareRootLong((s64)p->speed.x * p->speed.x + (s64)p->speed.z * p->speed.z) > SPEED_LEAST) {
                        x = (s64)moved.x * UNIT / push;
                        z = (s64)moved.z * UNIT / push;
                        speed_x = p->speed.x;
                        speed_z = p->speed.z;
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
        limit = GroundHeightGet(&race->ground, p->ground_cell, &p->place) + JUMP_ROOM;
        if (limit < p->place.y) {
            p->place.y = limit;
        }
    }
    if (!(p->rider_flags & KEPT_IN_PLACE)) {
        GroundLayRider(p);
        p->heading.t = p->place;
    }
    if (p->rider_flags & ON_WALL) {
        p->rider_flags &= ~AIRBORNE;
    }
    GroundKindGet(&race->ground, p->ground_cell, &p->place, &p->ground_kind, &p->ground_tint);
    p->in_tunnel = p->ground_kind >> 4;
    p->ground_kind &= 0xF;
    if (p->rider_flags & WAS_AIRBORNE) {
        p->ground_kind = 0;
    } else if (p->rider_flags & ON_WALL) {
        p->ground_kind = 0;
        p->ground_tint &= 0xF0;
    }
    if (p->ground_kind == 1) {
        if (p->ground_1_steps == 3) {
            HitAskStrong(p);
        } else {
            p->ground_1_steps += TickLast();
        }
    } else {
        p->ground_1_steps = 0;
    }
    if (p->ground_kind == 2) {
        HitAskStrongest(p);
    }
}
