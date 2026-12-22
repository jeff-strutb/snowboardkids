/* A house with nothing in it but its name: it stands in the table for the
 * ones that were not made. */
#include "sbk2.h"

/* the buttons newly pressed, for each player; the stick counts as the cross */
extern s32 pads_pressed[4];
#define PRESSED_A 0x8000

typedef struct EmptyHouse {
    /* 0x000 */ View camera;
    /* 0x1D8 */ u16 timer; /* whole steps */
} EmptyHouse; /* 0x1E0 */

/*
 * @routine 8001AE80 EmptyHouseStart
 * WHAT IT DOES: Makes an empty house.
 * HOW: One camera and the task that shows the name.
 * Entry: nothing. Exit: nothing.
 */
void EmptyHouseStart(void) {
    EmptyHouse *house = SceneGetMemory(sizeof(EmptyHouse));

    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    house->timer = 0;
    MenuViewFullScreen(&house->camera, 0, 10, 0);
    ViewFade(NULL, 0, 8);
    TaskStart(HouseNameStart, 0, 0, 0x5A);
    SceneSetStep(EmptyHouseWait);
}

/*
 * @routine 8001AF18 EmptyHouseWait
 * WHAT IT DOES: Leaves the empty house.
 * HOW: After 60 steps, two seconds, or at once with A.
 * Entry: nothing. Exit: nothing.
 */
void EmptyHouseWait(void) {
    EmptyHouse *house = SceneMemory();

    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    if (!TickWhole()) {
        return;
    }
    house->timer++;
    if (pads_pressed[0] & PRESSED_A) {
        house->timer = 60;
    }
    if (house->timer >= 60) {
        ViewRemove(&house->camera);
        SceneEnd(EmptyHouseTell);
    }
}

/*
 * @routine 8001AF80 EmptyHouseTell
 * WHAT IT DOES: Tells the parent scene that the house was left.
 * HOW: Result 1.
 * Entry: nothing. Exit: nothing.
 */
void EmptyHouseTell(void) {
    SceneSetResult(1);
}
