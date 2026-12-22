/* drawer.h: a tick's display list onto the renderer (drawer.c). */
#ifndef SBK_DRAWER_H
#define SBK_DRAWER_H
#include "gbi.h"
#include "frames.h"

/* Both from one thread at a time. */
int sbk_draw_start(void);           /* 1 when there is a renderer to draw with */
/* One picture: f's list drawn onto a black picture of w by h pixels, then the picture finished.
 * older: the list before it, k: how far from that one to f the picture is, 0 to 1; or NULL: f
 * as it is */
void sbk_draw_frame(const Frame *f, const Frame *older, float k, int w, int h);

#endif
