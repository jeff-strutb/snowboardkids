/* sbk_touch.h: the game on a touch screen (os/touch.c).
 *
 * In a menu a finger taps what is shown or swipes, in a race it has a joystick and a few buttons:
 * the game says which (include/machine.h, the touch screen). All of it becomes player 1's pad.
 * The buttons are drawn while the screen is played on, and go when a game controller or a
 * keyboard is used. */
#ifndef SBK_TOUCH_H
#define SBK_TOUCH_H
#include <stdint.h>

/* a finger: which, HOST_TOUCH_DOWN, _MOVED or _UP, and where in the window's pixels (under the
 * input's lock) */
void sbk_touch(int finger, int what, float x, float y);
/* the same with the place in thousandths of the window (a script's) */
void sbk_touch_thousandths(int finger, int what, float x, float y);
void sbk_touch_release(void);           /* no finger is down any more */
/* once a tick, first of all: what the game has said of its screen goes for this one (under the
 * input's lock) */
void sbk_touch_turn(void);
/* once a tick, before the pads are read: what the fingers make of the pad, its buttons and stick
 * (-80 to 80, up positive); 1 while the screen is what player 1 plays on (under the input's lock) */
int  sbk_touch_read(uint16_t *buttons, int *x, int *y);
void sbk_touch_other(void);             /* a controller or a key was used: they go */
int  sbk_touch_shown(void);
/* the buttons, over the picture that is being drawn: w x h pixels, whose dots are fb_w x fb_h
 * (the pictures' thread, before rdr_frame_end) */
void sbk_touch_draw(int w, int h, float fb_w, float fb_h);
void sbk_touch_size(int w, int h);      /* the window's pixels, before the first picture */
void sbk_touch_window_size(int *w, int *h);     /* what they are now (under the input's lock) */
/* the window's edges no button may be under, and its pixels to an inch (0: not known) */
void sbk_touch_window(const int unsafe[4], float dpi);

#endif
