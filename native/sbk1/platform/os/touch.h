/* touch.h: the game played on a screen that is touched (touch.c). */
#ifndef SBK_TOUCH_H
#define SBK_TOUCH_H
#include <stdint.h>

/* the host's side: a finger, HOST_TOUCH_* (host.h), at x, y of the window's pixels; and the
 * system's Back: B in a menu, START in a race */
void sbk_touch_finger(int id, int what, float x, float y);
void sbk_touch_back(void);
void sbk_touch_release(void);               /* no finger is on the screen any more */

int  sbk_touch_there(void);                 /* the screen is one to touch */
int  sbk_touch_shown(void);                 /* and the player uses it */
void sbk_touch_hide(void);                  /* he has taken a game controller or the keys */
void sbk_touch_script(void);                /* a script has fingers */

/* the game's side, once a tick: the console's buttons, and the stick, -1..1, y down */
void sbk_touch_read(uint16_t *buttons, float *x, float *y);
/* for the pause menu, every tick it is open: what that gave last, as a game controller's buttons
 * (SBK_PAD_*, a bit each); asks: it waits for a button, and only B, which calls that off,
 * counts (as View) */
unsigned sbk_touch_page(int asks);
/* a tap on it, or a click of the pointer (the host's side: at x, y of the window's pixels): 1 when
 * there was one, and where, from the middle of the game's screen */
void sbk_touch_click(float x, float y);
int  sbk_touch_point(float *x, float *y);

/* the picture's side. How much of a picture w by h pixels large is under a camera or a round
 * corner: left, top, right, bottom, pixels */
void sbk_touch_safe(int w, int h, float safe[4]);
/* what the fingers have, drawn over a picture of fb_w by fb_h that is w by h pixels large, in a window of
 * ww by wh (rdr.h) */
void sbk_touch_draw(float fb_w, float fb_h, int w, int h, int ww, int wh);

#endif
