/* The clock tower of the town. */
#include "sbk2.h"
#include "town.h"

extern DoorRange town_door_ranges[]; /* between which turns round the town each is reached */
extern char clock_tower_name[]; /* its name */

#define FULL_TURN 0x2000

TASK_FITS(TownDoor);

/*
 * @routine 80019970 ClockTowerStart
 * WHAT IT DOES: Sets up the clock tower.
 * HOW: Notes its number, name and the place of the name.
 * Entry: the task's work. Exit: nothing.
 */
void ClockTowerStart(TownDoor *door) {
    door->which = 8;
    door->unk01 = 0;
    door->x = 0;
    door->y = -104;
    door->color = 0;
    door->name = clock_tower_name;
    TaskSetStep(ClockTowerCheck);
}

/*
 * @routine 800199B8 ClockTowerCheck
 * WHAT IT DOES: Tells whether the walker is at the clock tower.
 * HOW: He must be in the middle of the ring and between two turns round the town, and face it.
 * Entry: the task's work. Exit: the mark and the door's number in the town's memory.
 */
void ClockTowerCheck(TownDoor *door) {
    Town *town = SceneMemory();
    s16 turn;
    s32 face;

    if (town->radius > 0x4C0000 && town->radius < 0x580000) {
        turn = town->turn;
        if (turn > FULL_TURN / 2) {
            turn -= FULL_TURN;
        }
        if (turn < town_door_ranges[door->which].end && turn > town_door_ranges[door->which].start) {
            face = town->face;
            if (face > 0xC00 && face < 0x1400) {
                town->at_door = 1;
                town->door = door->which;
            }
        }
    }
}
