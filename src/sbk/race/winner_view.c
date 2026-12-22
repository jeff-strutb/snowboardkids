/* The winner's view growing over the whole screen when it was split, while the
 * others slide out of it. */
#include "sbk.h"

#define DARK_COURSE 6
#define GROW_FRAMES 15

typedef struct Task {
    /* 0x00 */ u8 pad00[0x18];
    /* 0x18 */ s32 frames;
    /* 0x1C */ s32 step;
    /* 0x20 */ s32 hold;
} Task;

typedef struct Camera {
    /* 0x00 */ u8 pad00[0xAC];
    /* 0xAC */ s8 shown;
    /* 0xAD */ u8 padAD[3];
} Camera; /* 0xB0 */

extern Camera cameras[4];
extern s16 course;       /* the course */
extern Task *current_task;     /* the task being run */

void ViewClose(s32 number);
void ViewOpen(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void ViewOpenNear(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void RaceFrameOutside(void);
void TaskSetStep(void (*scene)(void), s32 which);
void ResultJudge(void);

/*
 * @routine 80074F50 WinnerViewMove
 * WHAT IT DOES: Sets a view on its way from one place and size to another.
 * HOW: Each number goes in a straight line, by the task's frames of 15.
 * Entry: the view; its centre, size, viewport and ratio at first; the same at
 *   last. Exit: nothing.
 */
void WinnerViewMove(s32 number, s32 x0, s32 y0, s32 width0, s32 height0, s32 port_width0, s32 port_height0, f32 aspect0, s32 x1, s32 y1, s32 width1, s32 height1, s32 port_width1, s32 port_height1, f32 aspect1) {
    s32 x;
    s32 y;
    s32 width;
    s32 height;
    s32 port_width;
    s32 port_height;
    f32 aspect;
    s32 frames;

    frames = GROW_FRAMES;
    x = (x1 - x0) * current_task->frames / frames + x0;
    y = (y1 - y0) * current_task->frames / frames + y0;
    width = (width1 - width0) * current_task->frames / frames + width0;
    height = (height1 - height0) * current_task->frames / frames + height0;
    port_width = (port_width1 - port_width0) * current_task->frames / frames + port_width0;
    port_height = (port_height1 - port_height0) * current_task->frames / frames + port_height0;
    aspect = (aspect1 - aspect0) * current_task->frames / frames + aspect0;
    if (course != DARK_COURSE) {
        ViewOpen(number, x, y, width, height, port_width, port_height, aspect);
    } else {
        ViewOpenNear(number, x, y, width, height, port_width, port_height, aspect);
    }
}

/*
 * @routine 800751C4 WinnerViewGrow
 * WHAT IT DOES: Lets the winner's view grow in 15 frames.
 * HOW: A case for each winner of two, of three and of four: his view goes to
 *   the full size, each other one out past the nearest edges. At the end the
 *   others and their cameras are turned off.
 * Entry: step, 0 and 1 of two, 2 to 4 of three, 5 to 8 of four. Exit: nothing.
 */
void WinnerViewGrow(void) {
    current_task->frames++;
    switch (current_task->step) {
    case 0:
        WinnerViewMove(0, 160, 67, 288, 104, 320, 120, 2.6666667f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(1, 160, 173, 288, 104, 320, 120, 2.6666667f, 160, 277, 288, 104, 320, 120, 2.6666667f);
        if (current_task->frames == GROW_FRAMES) {
            ViewClose(1);
            cameras[1].shown = 0;
        }
        break;
    case 1:
        WinnerViewMove(1, 160, 173, 288, 104, 320, 120, 2.6666667f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(0, 160, 67, 288, 104, 320, 120, 2.6666667f, 160, -37, 288, 104, 320, 120, 2.6666667f);
        if (current_task->frames == GROW_FRAMES) {
            ViewClose(0);
            cameras[0].shown = 0;
        }
        break;
    case 2:
        WinnerViewMove(0, 87, 67, 144, 104, 160, 120, 1.3333334f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(1, 87, 173, 144, 104, 160, 120, 1.3333334f, 87, 277, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(2, 233, 67, 144, 104, 160, 120, 1.3333334f, 377, 67, 144, 104, 160, 120, 1.3333334f);
        if (current_task->frames == GROW_FRAMES) {
            cameras[1].shown = 0;
            cameras[2].shown = 0;
            ViewClose(1);
            ViewClose(2);
        }
        break;
    case 3:
        WinnerViewMove(1, 87, 173, 144, 104, 160, 120, 1.3333334f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(0, 87, 67, 144, 104, 160, 120, 1.3333334f, 87, -37, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(2, 233, 67, 144, 104, 160, 120, 1.3333334f, 377, -37, 144, 104, 160, 120, 1.3333334f);
        if (current_task->frames == GROW_FRAMES) {
            cameras[0].shown = 0;
            cameras[2].shown = 0;
            ViewClose(0);
            ViewClose(2);
        }
        break;
    case 4:
        WinnerViewMove(2, 233, 67, 144, 104, 160, 120, 1.3333334f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(0, 87, 67, 144, 104, 160, 120, 1.3333334f, -57, 67, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(1, 87, 173, 144, 104, 160, 120, 1.3333334f, -57, 277, 144, 104, 160, 120, 1.3333334f);
        if (current_task->frames == GROW_FRAMES) {
            cameras[0].shown = 0;
            cameras[1].shown = 0;
            ViewClose(0);
            ViewClose(1);
        }
        break;
    case 5:
        WinnerViewMove(0, 87, 67, 144, 104, 160, 120, 1.3333334f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(1, 87, 173, 144, 104, 160, 120, 1.3333334f, 87, 277, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(2, 233, 67, 144, 104, 160, 120, 1.3333334f, 377, 67, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(3, 233, 173, 144, 104, 160, 120, 1.3333334f, 377, 277, 144, 104, 160, 120, 1.3333334f);
        if (current_task->frames == GROW_FRAMES) {
            ViewClose(1);
            ViewClose(2);
            ViewClose(3);
            cameras[1].shown = 0;
            cameras[2].shown = 0;
            cameras[3].shown = 0;
        }
        break;
    case 6:
        WinnerViewMove(1, 87, 173, 144, 104, 160, 120, 1.3333334f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(0, 87, 67, 144, 104, 160, 120, 1.3333334f, 87, -37, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(2, 233, 67, 144, 104, 160, 120, 1.3333334f, 377, -37, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(3, 233, 173, 144, 104, 160, 120, 1.3333334f, 377, 173, 144, 104, 160, 120, 1.3333334f);
        if (current_task->frames == GROW_FRAMES) {
            cameras[0].shown = 0;
            cameras[2].shown = 0;
            cameras[3].shown = 0;
            ViewClose(0);
            ViewClose(2);
            ViewClose(3);
        }
        break;
    case 7:
        WinnerViewMove(2, 233, 67, 144, 104, 160, 120, 1.3333334f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(0, 87, 67, 144, 104, 160, 120, 1.3333334f, -57, 67, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(1, 87, 173, 144, 104, 160, 120, 1.3333334f, -57, 277, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(3, 233, 173, 144, 104, 160, 120, 1.3333334f, 233, 277, 144, 104, 160, 120, 1.3333334f);
        if (current_task->frames == GROW_FRAMES) {
            cameras[0].shown = 0;
            cameras[1].shown = 0;
            cameras[3].shown = 0;
            ViewClose(0);
            ViewClose(1);
            ViewClose(3);
        }
        break;
    case 8:
        WinnerViewMove(3, 233, 173, 144, 104, 160, 120, 1.3333334f, 160, 120, 288, 208, 320, 240, 1.3333334f);
        WinnerViewMove(0, 87, 67, 144, 104, 160, 120, 1.3333334f, -57, -37, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(1, 87, 173, 144, 104, 160, 120, 1.3333334f, -57, 173, 144, 104, 160, 120, 1.3333334f);
        WinnerViewMove(2, 233, 67, 144, 104, 160, 120, 1.3333334f, 233, -37, 144, 104, 160, 120, 1.3333334f);
        if (current_task->frames == GROW_FRAMES) {
            cameras[0].shown = 0;
            cameras[1].shown = 0;
            cameras[2].shown = 0;
            ViewClose(0);
            ViewClose(1);
            ViewClose(2);
        }
        break;
    }
    RaceFrameOutside();
    if (current_task->frames == GROW_FRAMES) {
        TaskSetStep(ResultJudge, 0);
    }
}
