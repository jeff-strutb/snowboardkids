/* The thin frame of a window: four filled rectangles. Part of a set of window
 * routines that nothing is known to load. */
#include "sbk2.h"

/* A scrolled part of the screen, as far as it is used here. */
typedef struct View {
    /* 0x00 */ u8 pad00[0x16];
    /* 0x16 */ u16 number;
    /* 0x18 */ u8 pad18[0x8C];
    /* 0xA4 */ s16 x;
    /* 0xA6 */ s16 y;
} View;

typedef struct Window {
    /* 0x0 */ u16 x, y;
    /* 0x4 */ u16 width, height;
    /* 0x8 */ u8 red, green, blue;
    /* 0xB */ u8 state;     /* 1 hides it */
} Window;

typedef struct Bar {
    /* 0x0 */ u16 x, y;
    /* 0x4 */ u16 width, height;
    /* 0x8 */ u8 red, green, blue;
    /* 0xB */ u8 always_zero;
} Bar; /* 0xC */

typedef struct Frame {
    /* 0x00 */ Window *window;
    /* 0x04 */ View *view;
    /* 0x08 */ Bar bars[4];     /* top, right, bottom, left */
} Frame;

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void RectFill();
void DrawAdd(u16 view, s32 list, void (*draw)(), void *o);
void WindowBorderSetPlace(Window *window, s16 x, s16 y, u16 width, u16 height);
void WindowBorderSetColour(Window *window, u8 red, u8 green, u8 blue);
void WindowBorderStart(Frame *o);
void WindowBorderDraw(Frame *o);
void WindowBorderEnd(Frame *o);

/*
 * @routine 950BAF10 WindowBorderMake
 * WHAT IT DOES: Makes a window with a frame.
 * HOW: Fills in the window's record and starts the task that draws the frame. Without a free task the record stays
 *   as it was.
 * Entry: the record, the view, place, size and colour. Exit: nothing.
 */
void WindowBorderMake(Window *window, View *view, s16 x, s16 y, u16 width, u16 height, u8 red, u8 green, u8 blue) {
    Frame *frame;

    frame = TaskStart(WindowBorderStart, 0, 0, 0x64);
    if (frame != NULL) {
        WindowBorderSetPlace(window, x, y, width, height);
        WindowBorderSetColour(window, red, green, blue);
        frame->window = window;
        frame->view = view;
    }
}

/*
 * @routine 950BAFF0 WindowBorderSetPlace
 * WHAT IT DOES: Sets place and size of a window.
 * HOW: Four stores.
 * Entry: the window, its place and size. Exit: nothing.
 */
void WindowBorderSetPlace(Window *window, s16 x, s16 y, u16 width, u16 height) {
    window->x = x;
    window->y = y;
    window->width = width;
    window->height = height;
}

/*
 * @routine 950BB008 WindowBorderSetCorners
 * WHAT IT DOES: Sets a window by its corners. Nothing is known to reach it.
 * HOW: The size is the difference.
 * Entry: the window, its left, top, right and bottom. Exit: nothing.
 */
void WindowBorderSetCorners(Window *window, s32 left, s32 top, s32 right, s32 bottom) {
    window->x = left;
    window->y = top;
    window->width = right - left;
    window->height = bottom - top;
}

/*
 * @routine 950BB028 WindowBorderSetColour
 * WHAT IT DOES: Sets the colour of a window's frame.
 * HOW: Three stores.
 * Entry: the window, red, green and blue. Exit: nothing.
 */
void WindowBorderSetColour(Window *window, u8 red, u8 green, u8 blue) {
    window->red = red;
    window->green = green;
    window->blue = blue;
}

/*
 * @routine 950BB038 WindowBorderShow
 * WHAT IT DOES: Shows a window's frame. Nothing is known to reach it.
 * HOW: State 0.
 * Entry: the window. Exit: nothing.
 */
void WindowBorderShow(Window *window) {
    window->state = 0;
}

/*
 * @routine 950BB040 WindowBorderHide
 * WHAT IT DOES: Hides a window's frame. Nothing is known to reach it.
 * HOW: State 1.
 * Entry: the window. Exit: nothing.
 */
void WindowBorderHide(Window *window) {
    window->state = 1;
}

/*
 * @routine 950BB04C WindowBorderThirdState
 * WHAT IT DOES: Puts a window in its third state. Nothing is known to reach it.
 * HOW: State 2 is drawn like state 0.
 * Entry: the window. Exit: nothing.
 */
void WindowBorderThirdState(Window *window) {
    window->state = 2;
}

/*
 * @routine 950BB058 WindowBorderStart
 * WHAT IT DOES: Starts the task of a frame.
 * HOW: Goes over to drawing in the next frame.
 * Entry: the task. Exit: nothing.
 */
void WindowBorderStart(Frame *o) {
    TaskSetEnd(WindowBorderEnd);
    TaskSetStep(WindowBorderDraw);
}

/*
 * @routine 950BB084 WindowBorderDraw
 * WHAT IT DOES: Draws the frame of a window.
 * HOW: Each side is a rectangle one dot thick. They are set out anew each frame from the window's record.
 * Entry: the task. Exit: nothing.
 */
void WindowBorderDraw(Frame *o) {
    Window *window;
    s32 i;

    window = o->window;
    if (window->state != 1) {
        o->bars[0].x = window->x;
        o->bars[0].y = window->y;
        o->bars[0].width = window->width - 1;
        o->bars[0].height = 1;
        o->bars[1].x = window->x + window->width - 1;
        o->bars[1].y = window->y;
        o->bars[1].width = 1;
        o->bars[1].height = window->height - 1;
        o->bars[2].x = window->x;
        o->bars[2].y = window->y + window->height - 1;
        o->bars[2].width = window->width - 1;
        o->bars[2].height = 1;
        o->bars[3].x = window->x;
        o->bars[3].y = window->y;
        o->bars[3].width = 1;
        o->bars[3].height = window->height - 1;
        for (i = 0; i < 4; i++) {
            o->bars[i].red = window->red;
            o->bars[i].green = window->green;
            o->bars[i].blue = window->blue;
            o->bars[i].always_zero = 0;
            DrawAdd(o->view->number, 7, RectFill, &o->bars[i]);
        }
    }
}

/*
 * @routine 950BB1CC WindowBorderEnd
 * WHAT IT DOES: Does nothing when the task of a frame ends.
 * HOW: It has no memory of its own.
 * Entry: the task. Exit: nothing.
 */
void WindowBorderEnd(Frame *o) {
}
