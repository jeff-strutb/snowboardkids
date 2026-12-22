/* The line at the title that asks for the start button. */
#include "sbk.h"

#define LETTER 8
#define START_BUTTON 0x1000

extern u8 controller_count;         /* how many controllers there are */
extern s16 frame_counter;        /* counts ticks */

/*
 * @routine 8005408C StartPromptDraw
 * WHAT IT DOES: Writes the line, or that there is no controller.
 * HOW: The second has a palette of its own. The first names the player's own key or
 *   button, or says where a finger will do.
 * Entry: nothing. Exit: nothing.
 */
void StartPromptDraw(Object *o) {
    char name[24];
    char text[40];
    s32 kind;

    if (controller_count != 0) {
        kind = MachineButtonName(START_BUTTON, name, sizeof(name), 0);
        snprintf(text, sizeof(text), "Push %s %s", kind == BUTTON_AS_IT_IS ? "Start" : name, kind == BUTTON_IS_KEY ? "Key" : "Button");
        if (MachineTouched()) {
            snprintf(text, sizeof(text), "Tap to Start");
        }
        SmallLettersWrite(-(s32)strlen(text) * LETTER / 2, 0x38, text, 0);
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
    if (FRAMES(frame_counter) & 8) {
        DrawQueueAdd(&front_text_list, StartPromptDraw, NULL);
    }
}
