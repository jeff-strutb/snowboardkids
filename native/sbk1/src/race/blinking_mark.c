/* A picture that blinks on the screen as long as its object lives. */
#include "sbk.h"

extern s16 frames_built;           /* counts ticks */

/*
 * @routine 80057E10 BlinkingMarkDraw
 * WHAT IT DOES: Draws the picture eight of the console's frames out of sixteen.
 * HOW: By bit 3 of the frame count.
 * Entry: the object. Exit: nothing.
 */
void BlinkingMarkDraw(Object *o) {
    if (FRAMES(frames_built) & 8) {
        SpriteDraw(0x20, 0x4A, MemoryAddress(loaded_blocks[0x1F]), 0x5B);
    }
}

/*
 * @routine 80057E60 BlinkingMarkUpdate
 * WHAT IT DOES: Has the blinking picture drawn, every frame.
 * HOW: Puts BlinkingMarkDraw on the picture list.
 * Entry: the object. Exit: nothing.
 */
void BlinkingMarkUpdate(Object *o) {
    DrawQueueAdd(&front_draw_list, BlinkingMarkDraw, o);
}
