/* Reaching the goal. */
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

enum { GOAL_REACHED = 3 };

CourseFacts *CourseFactsFind(s32 course);
s16 GroundCellNumber(Ground *ground, u16 cell);
s32 SquareRootLong(s64 square);

/*
 * @routine 8005A9A8 GoalReachLap
 * WHAT IT DOES: Looks whether a rider comes to the goal between two laps.
 * HOW: He must be over a cell of the goal and nearer to it than 48. The first one also takes the place that is left. Nothing is done on the last lap, nor before the last one was dealt with.
 * Entry: the rider. Exit: 1 when he is there, else 0.
 */
s32 GoalReachLap(Player *p) {
    Race *race;
    CourseFacts *goal;

    race = SceneMemory();
    if (race->goal_state == 0 && p->lap != race->last_lap && GroundCellNumber(&race->ground, p->ground_cell) == 0) {
        goal = CourseFactsFind(race->course);
        if (SquareRootLong((s64)(p->place_x - goal->goal_x) * (p->place_x - goal->goal_x) + (s64)(p->place_z - goal->goal_z) * (p->place_z - goal->goal_z)) < 0x300000) {
            race->goal_state = GOAL_REACHED;
            p->lap_goal_order = race->places_left;
            race->places_left--;
            return 1;
        }
    }
    return 0;
}

/*
 * @routine 8005AA9C GoalIsNear
 * WHAT IT DOES: Looks whether a rider is at the goal.
 * HOW: He must be over a cell of the goal and nearer to it than 32.
 * Entry: the rider. Exit: 1 when he is there, else 0.
 */
s32 GoalIsNear(Player *p) {
    Race *race;
    CourseFacts *goal;

    race = SceneMemory();
    if (GroundCellNumber(&race->ground, p->ground_cell) == 0) {
        goal = CourseFactsFind(race->course);
        if (SquareRootLong((s64)(p->place_x - goal->goal_x) * (p->place_x - goal->goal_x) + (s64)(p->place_z - goal->goal_z) * (p->place_z - goal->goal_z)) < 0x200000) {
            return 1;
        }
    }
    return 0;
}
