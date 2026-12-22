/* A house with nothing in it but its name: it stands in the table for the
 * ones that were not made. */
#include "sbk2.h"

typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the buttons newly pressed, for each player; the stick counts as the cross */
extern s32 pads_pressed[];
#define PRESSED_A 0x8000
#define PRESSED_B 0x4000
#define PRESSED_START 0x1000
#define PRESSED_UP 0x10800
#define PRESSED_DOWN 0x20400
#define PRESSED_RIGHT 0x40100
#define PRESSED_LEFT 0x80200

typedef struct EmptyHouse {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ u16 timer;
    /* 0x1DA */ u8 pad1DA[6];
} EmptyHouse; /* 0x1E0 */

void HouseNameStart(void *);
void EmptyHouseWait(void);
void EmptyHouseTell(void);
void MenuViewFullScreen();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart();
void ViewFade();
void ViewRemove();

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
    ViewFade(0, 0, 8);
    TaskStart(HouseNameStart, 0, 0, 0x5A);
    SceneSetStep(EmptyHouseWait);
}

/*
 * @routine 8001AF18 EmptyHouseWait
 * WHAT IT DOES: Leaves the empty house.
 * HOW: After a second, or at once with A.
 * Entry: nothing. Exit: nothing.
 */
void EmptyHouseWait(void) {
    EmptyHouse *house = SceneMemory();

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
