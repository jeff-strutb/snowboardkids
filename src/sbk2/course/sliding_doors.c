/* Two doors of one course, each of two wings that slide apart when a rider comes
 * near and close behind him. */
#include "sbk2.h"

/* A model that stands somewhere, as the course's drawing takes it. */
typedef struct Body {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *model;
    /* 0x24 */ void *shapes;    /* the model's file */
    /* 0x28 */ void *pictures;  /* its textures' file */
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;      /* made when it is first drawn in a frame */
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Body; /* 0x3C */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x4A];
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[0x17];
    /* 0x76 */ u8 paused;
} Race;

typedef struct SlidingDoor {
    /* 0x00 */ Body left;
    /* 0x3C */ Body right;
    /* 0x78 */ s32 open;      /* how far each wing has gone, 0x600000 at most */
    /* 0x7C */ u8 number;
} SlidingDoor;

enum { DOOR_TURN = 0x1BEC, DOOR_STEP = 0x100000, DOOR_OPEN = 0x600000 };

extern Vec3i sliding_door_places[2];    /* where the doors stand */
extern s16 sliding_door_cells[2];      /* the ground cell before each */

void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Body *body);
void TurnY(Xform *m, u16 turn);
void PointTurnY(Vec3i *in, s16 turn, Vec3i *out);

void SlidingDoorRun(SlidingDoor *door);
void SlidingDoorEnd(SlidingDoor *door);

/*
 * @routine 8A0BC6C4 SlidingDoorSetUp
 * WHAT IT DOES: Sets up a door, closed.
 * HOW: Its wings are two models of the course's file and stand slanted.
 * Entry: the door. Exit: nothing.
 */
void SlidingDoorSetUp(SlidingDoor *door) {
    door->left.shapes = CourseLoadPlainFile(8);
    door->left.pictures = CourseLoadThirdFile(8);
    door->left.more_pictures = 0;
    door->left.model = CourseThirdRecord(8) + 0xA0;
    door->right.more_pictures = 0;
    door->right.shapes = door->left.shapes;
    door->right.pictures = door->left.pictures;
    door->right.model = CourseThirdRecord(8) + 0xB0;
    TurnY(&door->left.place, DOOR_TURN);
    TurnY(&door->right.place, DOOR_TURN);
    door->open = 0;
    TaskSetEnd(SlidingDoorEnd);
    TaskSetStep(SlidingDoorRun);
}

/*
 * @routine 8A0BC768 SlidingDoorRun
 * WHAT IT DOES: Opens and closes a door and draws it in the four views.
 * HOW: It opens in six frames while any rider is on the cell before it and closes when none is. The wings go apart along the slanted line.
 * Entry: the door. Exit: nothing.
 */
void SlidingDoorRun(SlidingDoor *door) {
    Vec3i shift;
    s32 i;
    s32 near;
    Race *race;
    s16 unused;

    race = SceneMemory();
    near = 0;
    for (i = 0; i < race->rider_count; i++) {
        if (race->riders[i].ground_cell == sliding_door_cells[door->number]) {
            near = 1;
        }
    }
    if (near != 0) {
        if (race->paused == 0 && door->open != DOOR_OPEN) {
            door->open += DOOR_STEP;
        }
    } else {
        if (race->paused == 0 && door->open != 0) {
            door->open -= DOOR_STEP;
        }
    }
    shift.x = -door->open;
    shift.y = 0;
    shift.z = 0;
    PointTurnY(&shift, DOOR_TURN, &door->left.place.t);
    shift.x = door->open;
    PointTurnY(&shift, DOOR_TURN, &door->right.place.t);
    door->left.place.t.x += sliding_door_places[door->number].x;
    door->left.place.t.y += sliding_door_places[door->number].y;
    door->left.place.t.z += sliding_door_places[door->number].z;
    door->right.place.t.x += sliding_door_places[door->number].x;
    door->right.place.t.y += sliding_door_places[door->number].y;
    i = 0;
    door->right.place.t.z += sliding_door_places[door->number].z;
    do {
        SeenModelShow(i, &door->left);
        SeenModelShow(i, &door->right);
        i++;
    } while (4 > i);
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
