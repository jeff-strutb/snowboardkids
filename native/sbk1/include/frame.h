/* frame.h: the frame being built (draw/frame_build.c), and the part of the screen
 * that is drawn on. */
#ifndef FRAME_H
#define FRAME_H

#define VIEWS 4
#define LIST_LENGTH 0x10000     /* commands a frame's list has room for */
#define LIST_FULL 0xF000        /* after which nothing more is noted down */

/* What a frame's display list needs beside it, one of each for every view. */
typedef struct FrameWork {
    Vp viewport[VIEWS];
    Mtx near_view[VIEWS];
    Mtx far_view[VIEWS];
    Mtx turn[VIEWS];
    Mtx place[VIEWS];
    Mtx model[VIEWS];
    Gfx list[LIST_LENGTH];
} FrameWork;

extern FrameWork *frame_work;   /* the work of the frame being built */

/* what is being drawn on, the whole screen or a view of it, in pixels */
extern s16 view_width;
extern s16 view_height;
extern s16 view_middle_x;
extern s16 view_middle_y;

/* A picture's rectangle on the screen, and the texel its upper left corner shows. */
typedef struct ScreenCut {
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
} ScreenCut;

#define SCREEN_BEYOND 4000      /* pixels; nothing the game draws lies farther out */

/*
 * WHAT IT DOES: Opens the sides of a window that reach the edges of what is being drawn on.
 * HOW: When the picture fills a window of another shape, what lies beyond those edges is
 *   seen too, and the drawer cuts it where it is to end. The console's picture ends there.
 * Entry: the window's edges in pixels. Exit: nothing.
 */
static inline void ScreenWindowOpen(s16 *left, s16 *top, s16 *right, s16 *bottom) {
    if (!gx_fills) {
        return;
    }
    if (*left <= view_middle_x - view_width / 2) *left = -SCREEN_BEYOND;
    if (*top <= view_middle_y - view_height / 2) *top = -SCREEN_BEYOND;
    if (*right >= view_middle_x + view_width / 2) *right = SCREEN_BEYOND;
    if (*bottom >= view_middle_y + view_height / 2) *bottom = SCREEN_BEYOND;
}

/*
 * WHAT IT DOES: Cuts a rectangle to what is being drawn on.
 * HOW: What is taken off at the left and top is added to the texel it starts with.
 * Entry: the rectangle; how far inside the right and lower edge it ends when it
 *   reaches them, 0 or 1. Exit: 0 when no part of it is to be seen.
 */
static inline s32 ScreenCutToView(ScreenCut *cut, s32 inside) {
    s32 left = view_middle_x - view_width / 2;
    s32 top = view_middle_y - view_height / 2;
    s32 right = view_middle_x + view_width / 2;
    s32 bottom = view_middle_y + view_height / 2;

    if (gx_fills) {             /* (the drawer cuts it) */
        return cut->left < SCREEN_BEYOND && cut->top < SCREEN_BEYOND && cut->right > -SCREEN_BEYOND && cut->bottom > -SCREEN_BEYOND;
    }
    if (cut->left >= right || cut->top >= bottom || cut->right < left || cut->bottom < top) {
        return 0;
    }
    if (cut->left < left) {
        cut->s += left - cut->left;
        cut->left = left;
    }
    if (cut->top < top) {
        cut->t += top - cut->top;
        cut->top = top;
    }
    if (cut->right >= right) {
        cut->right = right - inside;
    }
    if (cut->bottom >= bottom) {
        cut->bottom = bottom - inside;
    }
    return 1;
}

#endif
