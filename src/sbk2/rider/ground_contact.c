/* How a rider stands on the ground: three points along his board are kept off
 * the walls, and six points under it say how high it lies and how it tips. */
#include "sbk2.h"

/* The ground of a course: corners and the cells between them. */
typedef struct Cell {
    /* 0x00 */ s16 next;       /* below 0 on the last ones before the goal */
    /* 0x02 */ u8 pad02[0x14];
    /* 0x16 */ u16 corner_from;
    /* 0x18 */ u8 pad18[4];
    /* 0x1C */ u16 corner_to;
    /* 0x1E */ u8 pad1E[6];
} Cell; /* 0x24 */

typedef struct Ground {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ Vec3s *corners;
    /* 0x08 */ s32 pad08;
    /* 0x0C */ Cell *cells;
    /* 0x10 */ s32 pad10;
} Ground;

typedef struct Race {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ Ground ground;
    /* 0x44 */ u8 pad44[0x14];
    /* 0x58 */ u16 places_left;
    /* 0x5A */ u8 pad5A[2];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[6];
    /* 0x63 */ u8 goal_state;
    /* 0x64 */ u8 pad64[0x10];
    /* 0x74 */ u8 last_lap;
} Race;

/* parts of a rider's record that are turns with a place */
#define XFORM_AT(p, offset) ((Xform *)((u8 *)(p) + (offset)))
#define HEADING(p) XFORM_AT(p, 0x970)  /* his way and his place */
#define SLOPE(p) XFORM_AT(p, 0x990)    /* how the ground tips him forward */
#define LEAN(p) XFORM_AT(p, 0x9B0)     /* and sideways */

/* A point of a rider and how much room it needs. */
typedef struct WallPoint {
    Vec3i at;
    s32 radius;
} WallPoint;

#define WALL_POINTS 3
#define FEET 6
#define ABOVE 0x100000     /* from how far above the ground is looked for */
#define ONE 0x2000         /* 1 in a turn's numbers */
#define WHOLE_TURN 0x2000

enum { WALL_BLOCKED = -1, WALL_EDGE = -2 };

extern WallPoint wall_points[WALL_POINTS]; /* middle, tail, tip */
extern Vec3i ground_points[FEET];            /* two behind, two before, two far aside */
extern Vec3i lean_points[2];               /* one on each side */

u16 GroundCellFind(Ground *ground, u16 cell, Vec3i *at);
s32 GroundWallsPush(Ground *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(Ground *ground, u16 cell, Vec3i *at, s32 above);
s32 GroundHeightAndNormal(Ground *ground, u16 cell, Vec3i *at, s32 above, Vec3i *normal);
s32 GroundRoomAbove(Ground *ground, u16 cell, Vec3i *at, s32 above);
void XformJoin(Xform *first, Xform *then, Xform *to);
void PointThroughXform(Vec3i *point, Xform *turn, Vec3i *to);
s32 SquareRootLong(s64 square);
s16 DirectionOfLine(s32 x, s32 z);
void TurnZ(Xform *to, u16 angle);
void TurnXY(Xform *to, u16 angle, u16 other_angle);

/*
 * @routine 80059E90 GroundFindCell
 * WHAT IT DOES: Finds the ground cell under a point of a rider.
 * HOW: One whose flag 0x100 is set stays with the cell he is known to be over.
 * Entry: the rider, the ground, a cell near by, the point. Exit: the cell.
 */
u16 GroundFindCell(Player *p, Ground *ground, u16 cell, Vec3i *at) {
    if (!(p->rider_flags & 0x100)) {
        return GroundCellFind(ground, cell, at);
    }
    return p->ground_cell;
}

/*
 * @routine 80059ED0 GroundKeepOffWalls
 * WHAT IT DOES: Keeps a rider out of the walls.
 * HOW: Tries the middle of him and both ends of his board, each with its own room; a push moves the points still to come and himself. With flag 0x20 the room of the middle grows from 7 to 16 over some frames, so that he is not thrown out at once. An end that only comes near an edge of the ground pushes him, and counts when it lies low.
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
    s32 i;
    s32 j;

    result = 0;
    race = SceneMemory();
    XformJoin(SLOPE(p), HEADING(p), &turn);
    XformJoin(LEAN(p), &turn, &body);
    for (i = 0; i < WALL_POINTS; i++) {
        PointThroughXform(&wall_points[i].at, &body, &points[i]);
    }
    for (i = 0; i < WALL_POINTS; i++) {
        cell = GroundFindCell(p, &race->ground, p->ground_cell, &points[i]);
        if (i == 0) {
            if (p->rider_flags & 0x20) {
                if (p->wall_room_steps < 10) {
                    p->wall_room_steps++;
                }
                hit = GroundWallsPush(&race->ground, cell, &points[i], (p->wall_room_steps + 6) << 16, &push);
                p->rider_flags &= ~0x20;
            } else {
                p->wall_room_steps = 0;
                hit = GroundWallsPush(&race->ground, cell, &points[i], wall_points[i].radius, &push);
            }
            for (j = i; j < WALL_POINTS; j++) {
                points[j].x += push.x;
                points[j].z += push.z;
            }
            p->place_x += push.x;
            p->place_z += push.z;
            if (hit == WALL_BLOCKED) {
                result = -1;
            }
            if (hit == WALL_EDGE) {
                cell = GroundFindCell(p, &race->ground, p->ground_cell, &points[i]);
                if (points[i].y < GroundHeightGet(&race->ground, cell, &points[i], ABOVE) + ABOVE) {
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
                p->place_x += push.x;
                p->place_z += push.z;
            }
            if (hit == WALL_EDGE) {
                cell = GroundFindCell(p, &race->ground, p->ground_cell, &points[i]);
                if (points[i].y < GroundHeightGet(&race->ground, cell, &points[i], ABOVE) + ABOVE) {
                    result = -1;
                }
                for (j = i; j < WALL_POINTS; j++) {
                    points[j].x += push.x;
                    points[j].z += push.z;
                }
                p->place_x += push.x;
                p->place_z += push.z;
            }
        }
    }
    return result;
}

/*
 * @routine 8005A26C GroundLayRider
 * WHAT IT DOES: Lays a rider on the ground.
 * HOW: With flag 0x40, once, leans him as the ground lies at his sides. Then up to three times: finds the ground under four points, lifts a pair whose one end is below it, and tips him so that they fit. After that he is raised by what is still missing, and the ground's normals under all six points that are near it are added up and brought to length 1. He is in the air (flag 1) unless points of two different pairs touch.
 * Entry: the rider. Exit: nothing; his place, his angles, ground_normal_x to ground_normal_z and flag 1.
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
    XformJoin(SLOPE(p), HEADING(p), &turn);
    XformJoin(LEAN(p), &turn, &body);
    if (p->rider_flags & 0x40) {
        p->rider_flags &= ~0x40;
        for (i = 0; i < 2; i++) {
            PointThroughXform(&lean_points[i], HEADING(p), &points[i]);
        }
        for (i = 0; i < 2; i++) {
            heights[i] = GroundHeightGet(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, &points[i]), &points[i], ABOVE);
        }
        p->roll = DirectionOfLine(heights[1] - heights[0], -0xC0000) & (WHOLE_TURN - 1);
        if (p->roll > WHOLE_TURN / 2) {
            p->roll -= WHOLE_TURN;
        }
        TurnZ(LEAN(p), p->roll);
        XformJoin(LEAN(p), &turn, &body);
    }
    for (pass = 0; pass < 3; pass++) {
        old = p->pitch_angle;
        marks = 0;
        for (i = 0; i < 4; i++) {
            PointThroughXform(&ground_points[i], &body, &points[i]);
            heights[i] = GroundHeightGet(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, &points[i]), &points[i], ABOVE);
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
        p->pitch_angle = DirectionOfLine(points[0].y - points[2].y, -SquareRootLong((s64)(points[2].x - points[0].x) * (points[2].x - points[0].x) + (s64)(points[2].z - points[0].z) * (points[2].z - points[0].z)));
        TurnXY(SLOPE(p), p->pitch_angle, p->board_tilt);
        XformJoin(SLOPE(p), HEADING(p), &turn);
        XformJoin(LEAN(p), &turn, &body);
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
    p->ground_normal_x = 0;
    p->ground_normal_y = 0;
    p->ground_normal_z = 0;
    marks = 0;
    for (i = 0; i < FEET; i++) {
        gap = points[i].y - heights[i];
        gap = (gap >> 16) * (turn.m[1][1] << 3) + (gap & 0xFFFF) * turn.m[1][1] / ONE;
        if (gap < 0x24000) {
            p->ground_normal_x += normals[i].x;
            p->ground_normal_y += normals[i].y;
            p->ground_normal_z += normals[i].z;
            marks |= 1 << i;
        }
    }
    p->rider_flags |= 1;
    if (((marks & 3) && (marks & 0x3C)) || ((marks & 0x30) && (marks & 0xC))) {
        p->rider_flags &= ~1;
        if (lift > 0) {
            p->place_y += lift;
        }
        length = SquareRootLong((s64)p->ground_normal_x * p->ground_normal_x + (s64)p->ground_normal_y * p->ground_normal_y + (s64)p->ground_normal_z * p->ground_normal_z);
        p->ground_normal_x = (s64)p->ground_normal_x * ONE / length;
        p->ground_normal_y = (s64)p->ground_normal_y * ONE / length;
        p->ground_normal_z = (s64)p->ground_normal_z * ONE / length;
    } else {
        p->ground_normal_x = 0;
        p->ground_normal_y = ONE;
        p->ground_normal_z = 0;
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
    p->ground_cell = GroundFindCell(p, &race->ground, p->ground_cell, (Vec3i *)&p->place_x);
    ceiling = GroundRoomAbove(&race->ground, p->ground_cell, (Vec3i *)&p->place_x, 0x200000);
    if (p->place_y > ceiling) {
        p->place_y = ceiling;
    }
}
