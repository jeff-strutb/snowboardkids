/* A sign in the middle of one player's part of the screen. */
#include "sbk.h"

extern s16 loaded_blocks[];     /* handles of the loaded files */
extern s32 scene_signal;       /* what the race waits for, one bit each */
extern void *view_front_draw_list;
extern u8 view_number;        /* the view being drawn */

void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *bank, u16 index);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
s32 SoundPlay(s16 sound, s16 volume);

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
    SoundPlay(0x52, 0x5A);
    ObjectSetUpdate(o, ViewSignUpdate);
}
