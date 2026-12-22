/* drawer.h: a frame's display list onto the renderer (drawer.c). */
#ifndef SBK_DRAWER_H
#define SBK_DRAWER_H
#include "gbi.h"
#include "frames.h"

#define FRAME_W 320         /* the picture, in the pixels the game counts in */
#define FRAME_H 240
#define SHOWN_W 288.0f      /* what the console showed of it, in the middle */
#define SHOWN_H 208.0f

/* All of these with sbk_gfx_lock held. The frames are given in the order the game made them,
 * each at least once; one that was may be drawn again. */
int sbk_draw_start(void);           /* 1 when there is a renderer to draw with */
/* One picture: f's list drawn onto a black picture of w by h pixels, then the picture finished.
 * older: the frame before it, k: how far from that one to f the picture is, 0 to 1; or NULL: f
 * as it is */
void sbk_draw_frame(Frame *f, const Frame *older, float k, int w, int h);
/* a frame that is not drawn: what its list sets is there for the next all the same */
void sbk_frame_skip(Frame *f);
/* what of the plane the 320 by 240 lie in a filled window of w by h shows: left, top, right, bottom */
void sbk_picture_seen(int w, int h, float seen[4]);

#endif
