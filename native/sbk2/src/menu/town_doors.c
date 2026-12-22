/* The six houses of the town with a door to walk in at. */
#include "sbk2.h"
#include "town.h"

extern DoorRange town_door_ranges[]; /* between which turns round the town each is reached */
extern char town_door_names[][20]; /* the names of the houses */

#define FULL_TURN 0x2000

TASK_FITS(TownDoor);

/*
 * @routine 80018CB0 TownDoorStart
 * WHAT IT DOES: Sets up one of the six houses.
 * HOW: Notes its number, name and the place of the name.
 * Entry: the task's work, with the number. Exit: nothing.
 */
void TownDoorStart(TownDoor *door) {
    door->unk01 = 0;
    door->x = 0;
    door->y = -104;
    door->color = 0;
    door->name = town_door_names[door->which];
    TaskSetStep(TownDoorCheck);
}

/*
 * @routine 80018D04 TownDoorCheck
 * WHAT IT DOES: Tells whether the walker is at one of the six houses.
 * HOW: He must be near the houses and between two turns round the town, and face it.
 * Entry: the task's work. Exit: the mark and the door's number in the town's memory.
 */
void TownDoorCheck(TownDoor *door) {
    Town *town = SceneMemory();
    s16 turn;
    s32 face;

    if (town->radius > 0x6E0000) {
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
