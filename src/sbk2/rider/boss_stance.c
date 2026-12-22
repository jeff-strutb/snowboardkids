/* How a boss lies on the ground, and the way along the course. */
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

/* What a course is told by (course/course_files.c). */
typedef struct CourseFacts {
    /* 0x00 */ s32 goal_x;
    /* 0x04 */ s32 goal_z;
    /* 0x08 */ s32 pad08[9];
} CourseFacts;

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

#define BOSS_FEET 3
#define ABOVE 0x100000
#define ONE 0x2000
#define WHOLE_TURN 0x2000

extern Vec3i first_boss_feet[BOSS_FEET]; /* the three points each boss stands on */
extern Vec3i second_boss_feet[BOSS_FEET];
extern Vec3i third_boss_feet[BOSS_FEET];

CourseFacts *CourseFactsFind(s32 course);
u16 GroundFindCell(Player *p, Ground *ground, u16 cell, Vec3i *at);
u16 GroundCellFind(Ground *ground, u16 cell, Vec3i *at);
s32 GroundWallsPush(Ground *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(Ground *ground, u16 cell, Vec3i *at, s32 above);
s32 GroundHeightAndNormal(Ground *ground, u16 cell, Vec3i *at, s32 above, Vec3i *normal);
s32 GroundRoomAbove(Ground *ground, u16 cell, Vec3i *at, s32 above);
void XformJoin(Xform *first, Xform *then, Xform *to);
void PointThroughXform(Vec3i *point, Xform *turn, Vec3i *to);
s32 SquareRootLong(s64 square);
s16 DirectionOfLine(s32 x, s32 z);
void TurnX(Xform *to, u16 angle);
void TurnY(Xform *to, u16 angle);
void PointTurnBack(Vec3i *point, Xform *turn, Vec3i *to);
s32 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z);

/*
 * @routine 8005C868 BossLayOnGround
 * WHAT IT DOES: Lays a boss on the ground.
 * HOW: Puts him on it when he is below, lifts his three points out of it, and takes the normal of the plane through them. Seen from the way he goes, that gives how he tips forward and how he leans.
 * Entry: the boss. Exit: nothing; his place, his angles and flag 1.
 */
void BossLayOnGround(Player *p) {
    Vec3i normal;
    Vec3i seen;
    Vec3i points[BOSS_FEET];
    Xform body;
    Xform turn;
    Race *race;
    Vec3i *feet;
    s32 floor;
    s32 height;
    s32 length;
    s32 i;

    p->rider_flags |= 1;
    race = SceneMemory();
    floor = GroundHeightGet(&race->ground, p->ground_cell, (Vec3i *)&p->place_x, ABOVE);
    if (p->place_y <= floor) {
        p->place_y = floor;
        p->rider_flags &= ~1;
    }
    *(Vec3i *)&p->drawn_place_x = *(Vec3i *)&p->place_x;
    TurnY(HEADING(p), p->turn);
    XformJoin(SLOPE(p), HEADING(p), &turn);
    XformJoin(LEAN(p), &turn, &body);
    switch (p->boss) {
    case 1:
        feet = first_boss_feet;
        break;
    case 2:
        feet = second_boss_feet;
        break;
    case 3:
        feet = third_boss_feet;
        break;
    }
    for (i = 0; i < BOSS_FEET; i++) {
        PointThroughXform(&feet[i], &body, &points[i]);
    }
    for (i = 0; i < BOSS_FEET; i++) {
        height = GroundHeightGet(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, &points[i]), &points[i], ABOVE);
        if (points[i].y < height) {
            points[i].y = height;
        }
    }
    points[1].x -= points[0].x;
    points[1].y -= points[0].y;
    points[1].z -= points[0].z;
    length = SquareRootLong((s64)points[1].x * points[1].x + (s64)points[1].y * points[1].y + (s64)points[1].z * points[1].z);
    points[1].x = (s64)points[1].x * ONE / length;
    points[1].y = (s64)points[1].y * ONE / length;
    points[1].z = (s64)points[1].z * ONE / length;
    points[2].x -= points[0].x;
    points[2].y -= points[0].y;
    points[2].z -= points[0].z;
    length = SquareRootLong((s64)points[2].x * points[2].x + (s64)points[2].y * points[2].y + (s64)points[2].z * points[2].z);
    points[2].x = (s64)points[2].x * ONE / length;
    points[2].y = (s64)points[2].y * ONE / length;
    points[2].z = (s64)points[2].z * ONE / length;
    normal.x = points[2].y * points[1].z - points[2].z * points[1].y;
    normal.y = points[2].z * points[1].x - points[2].x * points[1].z;
    normal.z = points[2].x * points[1].y - points[2].y * points[1].x;
    length = SquareRootLong((s64)normal.x * normal.x + (s64)normal.y * normal.y + (s64)normal.z * normal.z);
    normal.x = (s64)normal.x * ONE / length;
    normal.y = (s64)normal.y * ONE / length;
    normal.z = (s64)normal.z * ONE / length;
    PointTurnBack(&normal, HEADING(p), &seen);
    p->pitch_angle = -DirectionOfLine(seen.z, -seen.y) & (WHOLE_TURN - 1);
    p->roll = -DirectionOfLine(-seen.x, -SquareRootLong((s64)seen.y * seen.y + (s64)seen.z * seen.z)) & (WHOLE_TURN - 1);
    TurnX(SLOPE(p), p->pitch_angle);
}

/*
 * @routine 8005CE98 CourseWayAt
 * WHAT IT DOES: Finds the way along the course where a rider is.
 * HOW: From one corner of his cell to the one before it. On the last cells it is the way from the goal to him, or on the last lap across the cell. Turned round for one whose flag 2 is set.
 * Entry: the rider. Exit: the way.
 */
s16 CourseWayAt(Player *p) {
    Race *race;
    CourseFacts *goal;
    s32 way;

    race = SceneMemory();
    if (race->ground.cells[p->ground_cell].next < 0) {
        if (race->last_lap == p->lap) {
            return DirectionBetween(race->ground.corners[race->ground.cells[p->ground_cell].corner_to].x, race->ground.corners[race->ground.cells[p->ground_cell].corner_to].z, race->ground.corners[race->ground.cells[p->ground_cell].corner_from].x, race->ground.corners[race->ground.cells[p->ground_cell].corner_from].z) + 0x800;
        }
        goal = CourseFactsFind(race->course);
        way = DirectionBetween(goal->goal_x, goal->goal_z, p->place_x, p->place_z);
        if (p->rider_flags & 2) {
            way += WHOLE_TURN / 2;
        }
        return way;
    } else {
        way = DirectionBetween(race->ground.corners[race->ground.cells[p->ground_cell].corner_from].x, race->ground.corners[race->ground.cells[p->ground_cell].corner_from].z, race->ground.corners[race->ground.cells[p->ground_cell].corner_to].x, race->ground.corners[race->ground.cells[p->ground_cell].corner_to].z);
        if (p->rider_flags & 2) {
            way += WHOLE_TURN / 2;
        }
        return way;
    }
}
