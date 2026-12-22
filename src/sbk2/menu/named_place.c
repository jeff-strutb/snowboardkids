/* A place of the town that has no screen of its own: only its name is shown.
 * The town's list of places leads here from its eighth. */
#include "sbk2.h"

enum { BUTTON_A = 0x8000 };

#define SHOW_TIME 60 /* frames */

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

typedef struct NamedPlace {
    /* 0x000 */ View view;
    /* 0x1D8 */ u16 timer;
    /* 0x1DA */ u16 pad1DA[3];
} NamedPlace; /* 0x1E0 */

extern u32 pads_pressed[]; /* the buttons pressed in this frame, by pad */

void HouseNameStart();
void MenuViewFullScreen();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart();
void ViewFade();
void ViewRemove();
void NamedPlaceWait(void);
void NamedPlaceReturn(void);

/*
 * @routine 8001E470 NamedPlaceInit
 * WHAT IT DOES: Shows the name of the place the player has gone into.
 * HOW: One view and one task that writes the name.
 * Entry: nothing. Exit: nothing.
 */
void NamedPlaceInit(void) {
    NamedPlace *place;

    place = SceneGetMemory(sizeof(NamedPlace));
    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    place->timer = 0;
    MenuViewFullScreen(&place->view, 0, 10, 0);
    ViewFade(NULL, 0, 8);
    TaskStart(HouseNameStart, 0, 0, 0x5A);
    SceneSetStep(NamedPlaceWait);
}

/*
 * @routine 8001E508 NamedPlaceWait
 * WHAT IT DOES: Shows the name for a second, or until A is pressed.
 * HOW: A press sets the time to its end.
 * Entry: nothing. Exit: nothing.
 */
void NamedPlaceWait(void) {
    NamedPlace *place;

    place = SceneMemory();
    place->timer++;
    if (pads_pressed[0] & BUTTON_A) {
        place->timer = SHOW_TIME;
    }
    if (place->timer >= SHOW_TIME) {
        ViewRemove(&place->view);
        SceneEnd(NamedPlaceReturn);
    }
}

/*
 * @routine 8001E570 NamedPlaceReturn
 * WHAT IT DOES: Tells the scene that opened it that the name has been shown.
 * HOW: Its result is 1.
 * Entry: nothing. Exit: nothing.
 */
void NamedPlaceReturn(void) {
    SceneSetResult(1);
}
