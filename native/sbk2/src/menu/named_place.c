/* A place of the town that has no screen of its own: only its name is shown.
 * The town's list of places leads here from its eighth. */
#include "sbk2.h"
#include "menu.h"

enum { BUTTON_A = 0x8000 };

#define SHOW_TIME 60 /* steps */

extern s32 pads_pressed[4]; /* the buttons pressed in this step, by pad */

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
 * WHAT IT DOES: Shows the name for two seconds, or until A is pressed.
 * HOW: A press sets the time to its end.
 * Entry: nothing. Exit: nothing.
 */
void NamedPlaceWait(void) {
    NamedPlace *place;

    place = SceneMemory();
    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    if (!TickWhole()) {
        return;
    }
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
