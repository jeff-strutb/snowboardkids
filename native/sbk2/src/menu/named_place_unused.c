/* A place of the town that has no screen of its own: only its name is shown.
 * Nothing leads to this one. */
#include "sbk2.h"
#include "menu.h"

enum { BUTTON_A = 0x8000 };

#define SHOW_TIME 60 /* steps */

extern s32 pads_pressed[4]; /* the buttons pressed in this step, by pad */

/*
 * @routine 8001C810 NamedPlaceUnusedInit
 * WHAT IT DOES: Shows the name of the place the player has gone into. Nothing is known to reach it.
 * HOW: One view and one task that writes the name.
 * Entry: nothing. Exit: nothing.
 */
void NamedPlaceUnusedInit(void) {
    NamedPlace *place;

    place = SceneGetMemory(sizeof(NamedPlace));
    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    place->timer = 0;
    MenuViewFullScreen(&place->view, 0, 10, 0);
    TaskStart(HouseNameStart, 0, 0, 0x5A);
    SceneSetStep(NamedPlaceUnusedWait);
}

/*
 * @routine 8001C898 NamedPlaceUnusedWait
 * WHAT IT DOES: Shows the name for two seconds, or until A is pressed.
 * HOW: A press sets the time to its end.
 * Entry: nothing. Exit: nothing.
 */
void NamedPlaceUnusedWait(void) {
    NamedPlace *place;

    place = SceneMemory();
    if (!TickWhole()) {
        return;
    }
    place->timer++;
    if (pads_pressed[0] & BUTTON_A) {
        place->timer = SHOW_TIME;
    }
    if (place->timer >= SHOW_TIME) {
        ViewRemove(&place->view);
        SceneEnd(NamedPlaceUnusedReturn);
    }
}

/*
 * @routine 8001C900 NamedPlaceUnusedReturn
 * WHAT IT DOES: Tells the scene that opened it that the name has been shown.
 * HOW: Its result is 1.
 * Entry: nothing. Exit: nothing.
 */
void NamedPlaceUnusedReturn(void) {
    SceneSetResult(1);
}
