/* A sign in the middle of one player's part of the screen. */
#include "sbk.h"

extern s32 scene_signal;       /* what the race waits for, one bit each */
extern u8 view_number;        /* the view being drawn */

/*
 * @routine 8006A7BC ViewSignDraw
 * WHAT IT DOES: Draws the sign, picture 0x41, in its own view only.
 * HOW: Every view asks; the others draw nothing.
 * Entry: the object; its arg is the number of the view. Exit: nothing.
 */
void ViewSignDraw(Object *o) {
    if (view_number == o->arg) {
        SpriteDraw(-0x30, -0xC, MemoryAddress(loaded_blocks[28]), 0x41);
    }
}

/*
 * @routine 8006A80C ViewSignUpdate
 * WHAT IT DOES: Shows the sign until bit 3 of the race's flags is set.
 * HOW: Then the object is removed.
 * Entry: the object. Exit: nothing.
 */
void ViewSignUpdate(Object *o) {
    if ((scene_signal & 8) != 0) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&view_front_draw_list, ViewSignDraw, o);
    }
}

/*
 * @routine 8006A85C ViewSignInit
 * WHAT IT DOES: Sets up the sign, with sound 0x52.
 * HOW: Plays the sound once and changes the update.
 * Entry: the object. Exit: nothing.
 */
void ViewSignInit(Object *o) {
    if (ShownHere(o->arg)) {
        SoundPlay(0x52, 0x5A);
    }
    ObjectSetUpdate(o, ViewSignUpdate);
}
