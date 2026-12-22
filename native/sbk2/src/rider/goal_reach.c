/* Reaching the goal. */
#include "sbk2.h"

/* how far he is from the goal's gate, without up and down */
static s32 LengthTo(const Player *p, const CourseFacts *goal) {
    s64 x;
    s64 z;

    x = p->place.x - goal->end_x;
    z = p->place.z - goal->end_z;
    return SquareRootLong(x * x + z * z);
}

/*
 * @routine 8005A9A8 GoalReachLap
 * WHAT IT DOES: Looks whether a rider comes to the goal between two laps.
 * HOW: He must be over a cell of the goal and nearer to it than 48. The first one also takes the place that is left. Nothing is done on the last lap, nor before the last one was dealt with.
 * Entry: the rider. Exit: 1 when he is there, else 0.
 */
s32 GoalReachLap(Player *p) {
    Race *race;
    const CourseFacts *goal;

    race = SceneMemory();
    if (race->lift == LIFT_FREE && p->lap != race->last_lap && GroundCellNumber(&race->ground, p->ground_cell) == 0) {
        goal = CourseFactsFind(race->course);
        if (LengthTo(p, goal) < 0x300000) {
            race->lift = LIFT_TAKEN;
            p->arrival = race->places_left;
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
    const CourseFacts *goal;

    race = SceneMemory();
    if (GroundCellNumber(&race->ground, p->ground_cell) == 0) {
        goal = CourseFactsFind(race->course);
        if (LengthTo(p, goal) < 0x200000) {
            return 1;
        }
    }
    return 0;
}
