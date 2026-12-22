/* screen.h: the window's shape as the game counts it (screen.c). */
#ifndef SBK2_SCREEN_H
#define SBK2_SCREEN_H

#define SCREEN_W 320            /* the console's screen, in its dots */
#define SCREEN_H 240

/* what a window of w by h pixels shows: left, top, right, bottom in dots */
void screen_seen(int w, int h, float seen[4]);
/* the window's size, from the thread that draws; the game has it from its next tick on */
void screen_window(int w, int h);
/* the game's thread, between two ticks: the size that ScreenLeft and the others go by now */
void screen_tick(void);
/* what the tick before that went by, for its list */
void screen_ticks_own(float seen[4]);

#endif
