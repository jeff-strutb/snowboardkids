/* A tool of the makers left in the game: shows the ending's small pictures one
 * by one and moves them with the pad, to read off places for them. */
#include "sbk.h"

#define PICTURES 0x35

#define BUTTON_A 0x8000
#define BUTTON_B 0x4000
#define BUTTON_Z 0x2000
#define BUTTON_C_UP 0x8

typedef struct PictureViewer {
    OBJECT_HEAD(PictureViewer);
    s16 x; /* 0x18 */
    s16 y;
    s16 number;
    u8 shown; /* 0x1E */
    u8 flipped;
} PictureViewer;

extern s16 menu_sprites_block;    /* the ending's pictures, as a memory handle */
extern s32 buttons_held[4]; /* the buttons held, by controller */
extern s32 buttons_pressed[4]; /* the buttons newly pressed, by controller */
extern void *front_draw_list;  /* a list of things to draw */

void ObjectSetUpdate();
void DrawQueueAdd();
void *MemoryAddress(s32 handle);
s32 SheetSpriteDraw(s16 x, s16 y, void *pictures, u16 number, s32 scale_x, s32 scale_y, s32 flip, s32 last);
s32 AsciiTextDraw(s16 x, s16 y, char *text, u16 color, s32 alpha);
s32 sprintf(char *out, const char *format, ...);
void osSyncPrintf(const char *format, ...);

/*
 * @routine 8003BC00 PictureViewerDraw
 * WHAT IT DOES: Draws the picture looked at and its number.
 * HOW: Only while the viewer is switched on.
 * Entry: the viewer. Exit: nothing.
 */
void PictureViewerDraw(PictureViewer *o) {
    char text[16];

    if (o->shown == 1) {
        SheetSpriteDraw(o->x, o->y, MemoryAddress(menu_sprites_block), o->number, 0x20, 0x20, o->flipped, 0);
        sprintf(text, "ENDOBJ %2d \n", o->number);
        AsciiTextDraw(0x40, -0x66, text, 0, 0x100);
    }
}

/*
 * @routine 8003BC9C PictureViewerRun
 * WHAT IT DOES: Runs the viewer from the first pad.
 * HOW: Z switches it on and off. Up, down, left and right, on the cross or the
 *   stick, move the picture; A and B step through the pictures; C up flips
 *   it. When it moved its place goes to the makers' console.
 * Entry: the viewer. Exit: nothing.
 */
void PictureViewerRun(PictureViewer *o) {
    s16 old_x;
    s16 old_y;

    if (buttons_pressed[0] & BUTTON_Z) {
        if (o->shown == 1) {
            o->shown = 0;
        } else {
            o->shown = 1;
        }
    }
    if (o->shown == 1) {
        old_x = o->x;
        old_y = o->y;
        if ((buttons_held[0] & 0x10800) && o->y >= -0x73) {
            o->y--;
        }
        if ((buttons_held[0] & 0x20400) && o->y < 0x68) {
            o->y++;
        }
        if ((buttons_held[0] & 0x80200) && o->x >= -0x67) {
            o->x--;
        }
        if ((buttons_held[0] & 0x40100) && o->x < 0x68) {
            o->x++;
        }
        if (buttons_pressed[0] & BUTTON_A) {
            o->number++;
            if (o->number == PICTURES) {
                o->number = 0;
            }
        }
        if (buttons_pressed[0] & BUTTON_B) {
            o->number--;
            if (o->number < 0) {
                o->number = PICTURES - 1;
            }
        }
        if (buttons_pressed[0] & BUTTON_C_UP) {
            o->flipped = (o->flipped + 1) & 1;
        }
        if (old_x != o->x || old_y != o->y) {
            osSyncPrintf("x = %d  y = %d \n", o->x, o->y);
        }
    }
    DrawQueueAdd(&front_draw_list, PictureViewerDraw, o);
}

/*
 * @routine 8003BEB4 PictureViewerInit
 * WHAT IT DOES: Starts the viewer, switched off. Nothing is known to reach it.
 * HOW: Picture 0 in the middle of the screen.
 * Entry: the viewer. Exit: nothing.
 */
void PictureViewerInit(PictureViewer *o) {
    o->x = 0;
    o->y = 0;
    o->number = 0;
    o->shown = 0;
    o->flipped = 0;
    ObjectSetUpdate(o, PictureViewerRun);
}
