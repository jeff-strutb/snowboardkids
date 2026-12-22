/* Two doors of one course, each of two wings that slide apart when a rider comes
 * near and close behind him. */
#include "course_things.h"

typedef struct SlidingDoor {
    /* 0x00 */ Model left;
    /* 0x3C */ Model right;
    /* 0x78 */ s32 open;      /* how far each wing has gone, 0x600000 at most */
    /* 0x7C */ u8 number;
} SlidingDoor;
TASK_FITS(SlidingDoor);

enum { DOOR_TURN = 0x1BEC, DOOR_STEP = 0x100000, DOOR_OPEN = 0x600000 };

extern Vec3i sliding_door_places[2];    /* where the doors stand */
extern s16 sliding_door_cells[2];      /* the ground cell before each */

/*
 * @routine 8A0BC6C4 SlidingDoorSetUp
 * WHAT IT DOES: Sets up a door, closed.
 * HOW: Its wings are two models of the course's file and stand slanted.
 * Entry: the door. Exit: nothing.
 */
void SlidingDoorSetUp(SlidingDoor *door) {
    door->left.shapes = CourseLoadPlainFile(8);
    door->left.pictures = CourseLoadThirdFile(8);
    door->left.paint = NULL;
    door->left.lists = CourseThirdRecord(8) + 10;
    door->right.paint = NULL;
    door->right.shapes = door->left.shapes;
    door->right.pictures = door->left.pictures;
    door->right.lists = CourseThirdRecord(8) + 11;
    TurnY(&door->left.at, DOOR_TURN);
    TurnY(&door->right.at, DOOR_TURN);
    door->open = 0;
    TaskSetEnd(SlidingDoorEnd);
    TaskSetStep(SlidingDoorRun);
}

/*
 * @routine 8A0BC768 SlidingDoorRun
 * WHAT IT DOES: Opens and closes a door and draws it in the four views.
 * HOW: It opens in six steps while any rider is on the cell before it and closes when none is. The wings go apart along the slanted line.
 * Entry: the door. Exit: nothing.
 */
void SlidingDoorRun(SlidingDoor *door) {
    Vec3i shift;
    s32 i;
    s32 near;
    Race *race;

    race = SceneMemory();
    near = 0;
    for (i = 0; i < race->rider_count; i++) {
        if (race->riders[i].ground_cell == sliding_door_cells[door->number]) {
            near = 1;
        }
    }
    if (near != 0) {
        if (race->paused == 0 && door->open != DOOR_OPEN) {
            door->open += TickPart(DOOR_STEP);
        }
    } else {
        if (race->paused == 0 && door->open != 0) {
            door->open -= TickPart(DOOR_STEP);
        }
    }
    shift.x = -door->open;
    shift.y = 0;
    shift.z = 0;
    PointTurnY(&shift, DOOR_TURN, &door->left.at.t);
    shift.x = door->open;
    PointTurnY(&shift, DOOR_TURN, &door->right.at.t);
    door->left.at.t.x += sliding_door_places[door->number].x;
    door->left.at.t.y += sliding_door_places[door->number].y;
    door->left.at.t.z += sliding_door_places[door->number].z;
    door->right.at.t.x += sliding_door_places[door->number].x;
    door->right.at.t.y += sliding_door_places[door->number].y;
    door->right.at.t.z += sliding_door_places[door->number].z;
    for (i = 0; i < VIEWS; i++) {
        SeenModelShow(i, &door->left);
        SeenModelShow(i, &door->right);
    }
}

/*
 * @routine 8A0BC984 SlidingDoorEnd
 * WHAT IT DOES: Ends a door.
 * HOW: Gives the model's two files back.
 * Entry: the task. Exit: nothing.
 */
void SlidingDoorEnd(SlidingDoor *door) {
    door->left.shapes = BlockFree(door->left.shapes);
    door->left.pictures = BlockFree(door->left.pictures);
}

/*
 * @routine 8A0BC9BC SlidingDoorsMake
 * WHAT IT DOES: Makes the two doors.
 * HOW: One task for each, with its number.
 * Entry: nothing. Exit: nothing.
 */
void SlidingDoorsMake(void) {
    SlidingDoor *door;

    door = TaskStart(SlidingDoorSetUp, 0, 0, 0xC8);
    if (door != NULL) {
        door->number = 0;
    }
    door = TaskStart(SlidingDoorSetUp, 0, 0, 0xC8);
    if (door != NULL) {
        door->number = 1;
    }
}
