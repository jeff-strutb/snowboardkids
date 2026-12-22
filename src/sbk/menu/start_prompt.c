/* The line at the title that asks for the start button. */
#include "sbk.h"

extern u8 controller_count;         /* how many controllers there are */
extern s16 frame_counter;        /* counts frames */
extern void *front_text_list;

void SmallLettersWrite(s16 x, s16 y, char *text, u16 palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);

/*
 * @routine 8005408C StartPromptDraw
 * WHAT IT DOES: Writes the line, or that there is no controller.
 * HOW: The second has a palette of its own.
 * Entry: nothing. Exit: nothing.
 */
void StartPromptDraw(Object *o) {
    if (controller_count != 0) {
        SmallLettersWrite(-0x44, 0x38, "Push Start Button", 0);
    } else {
        SmallLettersWrite(-0x5C, 0x38, "No Control Pad detected", 1);
    }
}

/*
 * @routine 800540EC StartPromptUpdate
 * WHAT IT DOES: Shows the line, blinking.
 * HOW: Eight frames on, eight off.
 * Entry: the object, not used. Exit: nothing.
 */
void StartPromptUpdate(Object *o) {
    if (frame_counter & 8) {
        DrawQueueAdd(&front_text_list, StartPromptDraw, NULL);
    }
}
