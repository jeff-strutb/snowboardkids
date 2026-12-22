/* The motion viewer: a test screen that shows one rider and steps through its
 * motions with the C buttons. */
#include "sbk.h"

#define BUTTON_Z 0x2000
#define BUTTON_C_UP 8
#define BUTTON_C_DOWN 4
#define BUTTON_C_LEFT 2
#define BUTTON_C_RIGHT 1

extern s32 buttons_held[4]; /* the buttons held, by controller */
extern s32 buttons_pressed[4]; /* the buttons pressed this frame */

/*
 * @routine 80078250 MotionViewerInit
 * WHAT IT DOES: Puts the first rider at the origin with its first motion, ready
 *   to be looked at. Nothing is known to reach it.
 * HOW: Clears place, motion and speed, sets the height speed to -6.0 and loads
 *   the model.
 * Entry: nothing. Exit: nothing.
 */
void MotionViewerInit(void) {
    CameraSetMode(0, 2);
    riders[0].pos.x = 0;
    riders[0].pos.y = 0;
    riders[0].pos.z = 0;
    riders[0].motion = 0;
    riders[0].corner_lift = -0x60000;
    riders[0].height_over_board = 0;
    riders[0].state = 0;
    riders[0].number = 0;
    riders[0].pitch = riders[0].heading = riders[0].board_roll = 0;
    RiderJointsInit(riders);
}

/*
 * @routine 800782B4 MotionViewerTextDraw
 * WHAT IT DOES: Writes the number of the motion being shown.
 * HOW: A draw routine: one line of text at the top left.
 * Entry: its word, unused. Exit: nothing.
 */
void MotionViewerTextDraw(void *unused) {
    char text[100];

    sprintf(text, "MOTION NO %3.3i", riders[0].motion);
    SmallLettersWrite(40, 40, text, 1);
}

/*
 * @routine 800782FC MotionViewerStep
 * WHAT IT DOES: One tick of the motion viewer: starts the chosen motion or
 *   takes the buttons, then draws the rider. Nothing is known to reach it.
 * HOW: Z turns the mirror flag on and off, C up and C down choose the motion, C
 *   left runs it while held, C right steps it by one of its frames.
 * Entry: nothing. Exit: nothing.
 */
void MotionViewerStep(void) {
    s32 i;

    if (riders[0].state == 0) {
        riders[0].state = 1;
        RiderMotionStart(riders, riders[0].motion);
        RiderMotionLoop(riders);
    } else {
        if (buttons_pressed[0] & BUTTON_Z) {
            if (riders[0].flags != 0) {
                riders[0].flags = 0;
            } else {
                riders[0].flags = 0x400;
            }
        }
        if ((buttons_pressed[0] & BUTTON_C_UP) && riders[0].motion != 0) {
            riders[0].motion--;
            riders[0].state = 0;
        }
        if (buttons_pressed[0] & BUTTON_C_DOWN) {
            riders[0].motion++;
            riders[0].state = 0;
        }
        if (buttons_held[0] & BUTTON_C_LEFT) {
            RiderMotionLoop(riders);
        }
        if (buttons_pressed[0] & BUTTON_C_RIGHT) {
            for (i = 0; i < TICKS(1); i++) {
                RiderMotionLoop(riders);
            }
        }
    }
    DrawQueueAdd(&scene_draw_lists[0], RiderDraw, riders);
    DrawQueueAdd(&front_text_list, MotionViewerTextDraw, NULL);
}
