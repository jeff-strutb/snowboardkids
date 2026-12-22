/* Grabbing the board in the air. A grab has four steps, kept in grab_step: wait
 * for a button, reach and hold, let go, done. grab_kind and air_frames tell the
 * scoring which grab it was and how late it came. */
#include "sbk.h"

#define SWITCHED 0x400            /* flags: rides with the other foot ahead */
#define BUSY 0x800                /* flags: landing now is a fall */

enum { GRAB_RIGHT = 1, GRAB_LEFT = 2, GRAB_DOWN = 4, GRAB_UP = 8 };   /* grab_button, the C buttons */

extern void (*grab_steps[4])(Player *);

void RiderMotionStart(Player *p, s32 animation);
s32 RiderMotionOnce(Player *p);

/*
 * @routine 8008F1B4 GrabReset
 * WHAT IT DOES: Makes a rider ready to grab.
 * HOW: Clears the step, the button, the letting go, a spare and the clock.
 * Entry: the rider. Exit: nothing.
 */
void GrabReset(Player *p) {
    p->grab_step = 0;
    p->grab_button = 0;
    p->grab_released = 0;
    p->grab_spare = 0;
    p->air_frames = 0;
}

/*
 * @routine 8008F1CC GrabStep
 * WHAT IT DOES: Runs a rider's grab for a frame.
 * HOW: Through a table by grab_step.
 * Entry: the rider. Exit: nothing.
 */
void GrabStep(Player *p) {
    grab_steps[p->grab_step](p);
}

/*
 * @routine 8008F204 GrabWaitForButton
 * WHAT IT DOES: The first step of a grab: waits for a C button and starts the reach.
 * HOW: Only for a person. Notes the button and the grab's number, one higher
 *   within the first six frames of the jump. Right and left change places
 *   for a rider that rides switched.
 * Entry: the rider. Exit: nothing.
 */
void GrabWaitForButton(Player *p) {
    p->grab_button = 0;
    p->grab_released = 0;
    p->grab_kind = 0;
    p->grab_frames = 0;
    if (p->by_computer == 0) {
        if (p->pad_pressed & GRAB_RIGHT) {
            p->grab_button = GRAB_RIGHT;
            p->grab_kind = 1;
        }
        if (p->pad_pressed & GRAB_LEFT) {
            p->grab_button = GRAB_LEFT;
            p->grab_kind = 3;
        }
        if (p->pad_pressed & GRAB_UP) {
            p->grab_button = GRAB_UP;
            p->grab_kind = 7;
        }
        if (p->pad_pressed & GRAB_DOWN) {
            p->grab_button = GRAB_DOWN;
            p->grab_kind = 5;
        }
        if (p->grab_button != 0) {
            if (p->air_frames < 6) {
                p->grab_kind++;
            }
            p->grab_step++;
            if (p->flags & SWITCHED) {
                if (p->grab_button & GRAB_RIGHT) {
                    RiderMotionStart(p, 0x17);
                }
                if (p->grab_button & GRAB_LEFT) {
                    RiderMotionStart(p, 0x15);
                }
            } else {
                if (p->grab_button & GRAB_RIGHT) {
                    RiderMotionStart(p, 0x15);
                }
                if (p->grab_button & GRAB_LEFT) {
                    RiderMotionStart(p, 0x17);
                }
            }
            if (p->grab_button & GRAB_UP) {
                RiderMotionStart(p, 0x19);
            }
            if (p->grab_button & GRAB_DOWN) {
                RiderMotionStart(p, 0x1B);
            }
            p->flags |= BUSY;
        }
        p->air_frames++;
    }
}

/*
 * @routine 8008F3C8 GrabReachAndHold
 * WHAT IT DOES: The second step of a grab: reaches, holds while the button is
 *   down, and starts to let go.
 * HOW: Once the reach has played out, counts the frames held in grab_frames until the
 *   button was seen up, then plays the animation back.
 * Entry: the rider. Exit: nothing.
 */
void GrabReachAndHold(Player *p) {
    if (!(p->pad_held & p->grab_button)) {
        p->grab_released = 1;
    }
    if (RiderMotionOnce(p) != 0) {
        if (p->grab_released != 0) {
            p->grab_step++;
            if (p->flags & SWITCHED) {
                if (p->grab_button & GRAB_RIGHT) {
                    RiderMotionStart(p, 0x18);
                }
                if (p->grab_button & GRAB_LEFT) {
                    RiderMotionStart(p, 0x16);
                }
            } else {
                if (p->grab_button & GRAB_RIGHT) {
                    RiderMotionStart(p, 0x16);
                }
                if (p->grab_button & GRAB_LEFT) {
                    RiderMotionStart(p, 0x18);
                }
            }
            if (p->grab_button & GRAB_UP) {
                RiderMotionStart(p, 0x1A);
            }
            if (p->grab_button & GRAB_DOWN) {
                RiderMotionStart(p, 0x1C);
            }
        } else {
            p->grab_frames++;
        }
    }
    p->flags |= BUSY;
}

/*
 * @routine 8008F514 GrabLetGo
 * WHAT IT DOES: The third step of a grab: letting go.
 * HOW: Goes on when the animation has played out. Still a fall to land in.
 * Entry: the rider. Exit: nothing.
 */
void GrabLetGo(Player *p) {
    if (RiderMotionOnce(p) != 0) {
        p->grab_step++;
    }
    p->flags |= BUSY;
}

/*
 * @routine 8008F560 GrabDone
 * WHAT IT DOES: The last step of a grab: nothing, one grab a jump.
 * HOW: Returns.
 * Entry: the rider. Exit: nothing.
 */
void GrabDone(Player *p) {
}
