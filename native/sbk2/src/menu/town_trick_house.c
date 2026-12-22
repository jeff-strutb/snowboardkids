/* The trick house of the town, which the finished game leaves out. */
#include "sbk2.h"
#include "town.h"

extern DoorRange town_door_ranges[]; /* between which turns round the town each is reached */
extern char house_names[][20]; /* the trick house's own stands before the others' (house_name.c) */

#define FULL_TURN 0x2000

TASK_FITS(TownDoor);

/*
 * @routine 80019A80 TrickHouseStart
 * WHAT IT DOES: Sets up the trick house. Nothing is known to reach it.
 * HOW: Notes its number, name and the place of the name.
 * Entry: the task's work. Exit: nothing.
 */
void TrickHouseStart(TownDoor *door) {
    door->which = 9;
    door->unk01 = 0;
    door->x = 0;
    door->y = -104;
    door->color = 0;
    door->name = &house_names[0][4];
    TaskSetStep(TrickHouseCheck);
}

/*
 * @routine 80019AC8 TrickHouseCheck
 * WHAT IT DOES: Tells whether the walker is at the trick house. Nothing is known to reach it.
 * HOW: He must be at the edge of the ring and between two turns round the town.
 * Entry: the task's work. Exit: the mark and the door's number in the town's memory.
 */
void TrickHouseCheck(TownDoor *door) {
    Town *town = SceneMemory();
    s16 turn;

    if (town->radius > 0x800000) {
        turn = town->turn;
        if (turn > FULL_TURN / 2) {
            turn -= FULL_TURN;
        }
        if (turn < town_door_ranges[door->which].end && turn > town_door_ranges[door->which].start) {
            town->at_door = 1;
            town->door = door->which;
        }
    }
}
