/* How a rider stands on the ground: three points along his board are kept off
 * the walls, and six points under it say how high it lies and how it tips. */
#include "ride.h"

/* A point of a rider and how much room it needs. */
typedef struct WallPoint {
    Vec3i at;
    s32 radius;
} WallPoint;

#define WALL_POINTS 3
#define FEET 6
#define ABOVE 0x100000     /* from how far above the ground is looked for */
#define ONE 0x2000         /* 1 in a turn's numbers */

enum { WALL_BLOCKED = -1, WALL_EDGE = -2 };

extern WallPoint wall_points[WALL_POINTS]; /* middle, tail, tip */
extern Vec3i ground_points[FEET];            /* two behind, two before, two far aside */
extern Vec3i lean_points[2];               /* one on each side */

/*
 * @routine 80059E90 GroundFindCell
 * WHAT IT DOES: Finds the ground cell under a point of a rider.
 * HOW: One who is KEPT_IN_CELL stays with the cell he is known to be over.
 * Entry: the rider, the ground, a cell near by, the point. Exit: the cell.
 */
u16 GroundFindCell(Player *p, Ground *ground, u16 cell, Vec3i *at) {
    if (!(p->rider_flags & KEPT_IN_CELL)) {
        return GroundCellFind(ground, cell, at);
    }
    return p->ground_cell;
}

/*
 * @routine 80059ED0 GroundKeepOffWalls
 * WHAT IT DOES: Keeps a rider out of the walls.
 * HOW: Tries the middle of him and both ends of his board, each with its own room; a push moves the points still to come and himself. While he is NEAR_WALLS the room of the middle grows from 7 to 16 over ten steps, so that he is not thrown out at once. An end that only comes near an edge of the ground pushes him, and counts when it lies low.
 * Entry: the rider. Exit: 0, or -1 when he ran into something.
 */
s32 GroundKeepOffWalls(Player *p) {
    Vec3i push;
    Vec3i points[WALL_POINTS];
    Xform body;
    Xform turn;
    Race *race;
    s32 result;
    s32 hit;
    s32 cell;
    s32 room;
    s32 i;
    s32 j;

    result = 0;
    race = SceneMemory();
    XformJoin(&p->slope, &p->heading, &turn);
    XformJoin(&p->lean, &turn, &body);
    for (i = 0; i < WALL_POINTS; i++) {
        PointThroughXform(&wall_points[i].at, &body, &points[i]);
    }
    for (i = 0; i < WALL_POINTS; i++) {
        cell = GroundFindCell(p, &race->ground, p->ground_cell, &points[i]);
        if (i == 0) {
            if (p->rider_flags & NEAR_WALLS) {
                room = (p->wall_room_steps + 6) << 16;
                if (TickWhole() && p->wall_room_steps < 10) {
                    p->wall_room_steps++;
                    room += 0x10000 / tick_rate;        /* the rest of it in the next tick */
                }
                hit = GroundWallsPush(&race->ground, cell, &points[i], room, &push);
                p->rider_flags &= ~NEAR_WALLS;
            } else {
                p->wall_room_steps = 0;
                hit = GroundWallsPush(&race->ground, cell, &points[i], wall_points[i].radius, &push);
            }
            for (j = i; j < WALL_POINTS; j++) {
                points[j].x += push.x;
                points[j].z += push.z;
            }
            p->place.x += push.x;
            p->place.z += push.z;
            if (hit == WALL_BLOCKED) {
                result = -1;
            }
            if (hit == WALL_EDGE) {
                cell = GroundFindCell(p, &race->ground, p->ground_cell, &points[i]);
                if (points[i].y < GroundHeightGet(&race->ground, cell, &points[i]) + ABOVE) {
                    result = -1;
                }
            }
        } else {
            hit = GroundWallsPush(&race->ground, cell, &points[i], wall_points[i].radius, &push);
            if (hit == WALL_BLOCKED) {
                result = -1;
                for (j = i; j < WALL_POINTS; j++) {
                    points[j].x += push.x;
                    points[j].z += push.z;
                }
                p->place.x += push.x;
                p->place.z += push.z;
            }
            if (hit == WALL_EDGE) {
                cell = GroundFindCell(p, &race->ground, p->ground_cell, &points[i]);
                if (points[i].y < GroundHeightGet(&race->ground, cell, &points[i]) + ABOVE) {
                    result = -1;
                }
                for (j = i; j < WALL_POINTS; j++) {
                    points[j].x += push.x;
                    points[j].z += push.z;
                }
                p->place.x += push.x;
                p->place.z += push.z;
            }
        }
    }
    return result;
}

/* The pitch of a board that rises so far over so much level ground. DirectionOfLine drops what is left
 * of a division, so that a board steeper than an eighth of a turn comes out up to a sixth of a degree too steep, and a
 * flatter one too flat, each time it is laid. On the console the way a rider falls in a step made up for that. In a tick he
 * falls a quarter as far: the board would go on tipping till it stood upright, and stay so. So there the angle nearest
 * to the line is taken, by the same sines the board is turned with, in whole numbers for all machines alike. */
static u16 BoardPitch(s32 rise, s32 flat) {
    s64 miss;
    s64 least;
    s32 way;
    s32 best;
    s32 i;

    way = DirectionOfLine(rise, -flat);
    if (tick_rate == 1) {
        return way;
    }
    best = way;
    least = -1;
    for (i = -4; i <= 4; i++) {
        miss = (s64)rise * Cosine(way + i) + (s64)flat * Sine(way + i);
        if (miss < 0) {
            miss = -miss;
        }
        if (least < 0 || miss < least) {
            least = miss;
            best = way + i;
        }
    }
    return best & TURN_MASK;
}

/*
 * @routine 8005A26C GroundLayRider
 * WHAT IT DOES: Lays a rider on the ground.
 * HOW: When he is ON_SLOPE, once, leans him as the ground lies at his sides. Then up to three times: finds the ground under four points, lifts a pair whose one end is below it, and tips him so that they fit. After that he is raised by what is still missing, and the ground's normals under all six points that are near it are added up and brought to length 1. He is AIRBORNE unless points of two different pairs touch.
 * Entry: the rider. Exit: nothing; his place, his angles, ground_normal.x to ground_normal.z and AIRBORNE.
 */
void GroundLayRider(Player *p) {
    s32 heights[FEET];
    Vec3i points[FEET];
    Vec3i normals[FEET];
    Xform body;
    Xform turn;
    Race *race;
    s16 old;
    s16 marks; /* whether a point was lifted, then a bit for each point that touches */
    s32 pass;
    s32 lift;
    s32 length;
    s32 gap;
    s32 i;

    race = SceneMemory();
    XformJoin(&p->slope, &p->heading, &turn);
    XformJoin(&p->lean, &turn, &body);
    if (p->rider_flags & ON_SLOPE) {
        p->rider_flags &= ~ON_SLOPE;
        for (i = 0; i < 2; i++) {
            PointThroughXform(&lean_points[i], &p->heading, &points[i]);
        }
        for (i = 0; i < 2; i++) {
            heights[i] = GroundHeightGet(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, &points[i]), &points[i]);
        }
        p->roll = DirectionOfLine(heights[1] - heights[0], -0xC0000) & TURN_MASK;
        if (p->roll > HALF_TURN) {
            p->roll -= FULL_TURN;
        }
        TurnZ(&p->lean, p->roll);
        XformJoin(&p->lean, &turn, &body);
    }
    for (pass = 0; pass < 3; pass++) {
        old = p->pitch_angle;
        marks = 0;
        for (i = 0; i < 4; i++) {
            PointThroughXform(&ground_points[i], &body, &points[i]);
            heights[i] = GroundHeightGet(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, &points[i]), &points[i]);
        }
        if (points[0].y < heights[0]) {
            marks = 1;
            points[1].y += heights[0] - points[0].y;
            points[0].y = heights[0];
        }
        if (points[1].y < heights[1]) {
            marks = 1;
            points[0].y += heights[1] - points[1].y;
        }
        if (points[2].y < heights[2]) {
            marks = 1;
            points[3].y += heights[2] - points[2].y;
            points[2].y = heights[2];
        }
        if (points[3].y < heights[3]) {
            marks = 1;
            points[2].y += heights[3] - points[3].y;
        }
        if (marks == 0) {
            break;
        }
        p->pitch_angle = BoardPitch(points[0].y - points[2].y, SquareRootLong((s64)(points[2].x - points[0].x) * (points[2].x - points[0].x) + (s64)(points[2].z - points[0].z) * (points[2].z - points[0].z)));
        TurnXY(&p->slope, p->pitch_angle, p->board_tilt);
        XformJoin(&p->slope, &p->heading, &turn);
        XformJoin(&p->lean, &turn, &body);
        if ((s16)p->pitch_angle == old) {
            break;
        }
    }
    lift = 0;
    for (i = 0; i < 4; i++) {
        PointThroughXform(&ground_points[i], &body, &points[i]);
        heights[i] = GroundHeightAndNormal(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, &points[i]), &points[i], ABOVE, &normals[i]);
        if (points[i].y + lift < heights[i]) {
            lift += heights[i] - (points[i].y + lift);
        }
    }
    for (i = 4; i < FEET; i++) {
        PointThroughXform(&ground_points[i], &body, &points[i]);
        heights[i] = GroundHeightAndNormal(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, &points[i]), &points[i], ABOVE, &normals[i]);
    }
    p->ground_normal.x = 0;
    p->ground_normal.y = 0;
    p->ground_normal.z = 0;
    marks = 0;
    for (i = 0; i < FEET; i++) {
        gap = points[i].y - heights[i];
        gap = (gap >> 16) * (turn.m[1][1] << 3) + (gap & 0xFFFF) * turn.m[1][1] / ONE;
        if (gap < 0x24000) {
            p->ground_normal.x += normals[i].x;
            p->ground_normal.y += normals[i].y;
            p->ground_normal.z += normals[i].z;
            marks |= 1 << i;
        }
    }
    p->rider_flags |= AIRBORNE;
    if (((marks & 3) && (marks & 0x3C)) || ((marks & 0x30) && (marks & 0xC))) {
        p->rider_flags &= ~AIRBORNE;
        if (lift > 0) {
            p->place.y += lift;
        }
        length = SquareRootLong((s64)p->ground_normal.x * p->ground_normal.x + (s64)p->ground_normal.y * p->ground_normal.y + (s64)p->ground_normal.z * p->ground_normal.z);
        p->ground_normal.x = (s64)p->ground_normal.x * ONE / length;
        p->ground_normal.y = (s64)p->ground_normal.y * ONE / length;
        p->ground_normal.z = (s64)p->ground_normal.z * ONE / length;
    } else {
        p->ground_normal.x = 0;
        p->ground_normal.y = ONE;
        p->ground_normal.z = 0;
    }
}

/*
 * @routine 8005A930 GroundKeepBelowCeiling
 * WHAT IT DOES: Notes the ground cell a rider is over and keeps him from flying too high.
 * HOW: Finds the cell anew and the ceiling over it.
 * Entry: the rider. Exit: nothing.
 */
void GroundKeepBelowCeiling(Player *p) {
    Race *race;
    s32 ceiling;

    race = SceneMemory();
    p->ground_cell = GroundFindCell(p, &race->ground, p->ground_cell, &p->place);
    ceiling = GroundRoomAbove(&race->ground, p->ground_cell, &p->place, 0x200000);
    if (p->place.y > ceiling) {
        p->place.y = ceiling;
    }
}
