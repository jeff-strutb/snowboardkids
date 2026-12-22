/* Two panels shown for a moment during a race. One has a number and, at times, a
 * line with 300 under it; it slides in from the right, stays in the middle and
 * slides on. The other is a single picture that goes through the same steps
 * but stands still. */
#include "sbk.h"

typedef struct Panel {
    OBJECT_HEAD(Panel);
    u16 timer;             /* ticks */
    s32 x;
    s32 y;
    s32 step;              /* a console's frame */
    s32 number;
    s8 extra;              /* the second line is shown */
} Panel;
OBJECT_FITS(Panel);

extern u8 view_number;            /* which player's view is being drawn */

/*
 * @routine 80057854 NumberPanelDraw
 * WHAT IT DOES: Draws the panel with the number, in the first view only.
 * HOW: A picture each side of two figures, and under it, if asked for, the
 *   same with "300". A figure's picture is its character less 5.
 * Entry: the object. Exit: nothing.
 */
void NumberPanelDraw(Panel *o) {
    s32 i;
    char text[32];

    if (view_number == 0) {
        SpriteDraw(o->x - 0x3C, o->y, MemoryAddress(loaded_blocks[0x1F]), 0x8B);
        SpriteDraw(o->x + 0x14, o->y, MemoryAddress(loaded_blocks[0x1F]), 0x8E);
        sprintf(text, "%2d", o->number);
        for (i = 0; i < 2; i++) {
            if (text[i] != ' ') {
                SpriteDrawRecoloured(o->x + i * 8 + 4, o->y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5, 0xE);
            }
        }
        if (o->extra != 0) {
            SpriteDraw(o->x - 0x48, o->y + 0x12, MemoryAddress(loaded_blocks[0x1F]), 0x8D);
            SpriteDraw(o->x + 0x20, o->y + 0x12, MemoryAddress(loaded_blocks[0x1F]), 0x8E);
            sprintf(text, "%3d", 300);
            for (i = 0; i < 3; i++) {
                if (text[i] != ' ') {
                    SpriteDrawRecoloured(o->x + i * 8 + 8, o->y + 0x12, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5, 0xE);
                }
            }
        }
    }
}

/*
 * @routine 80057AA4 NumberPanelSlideOut
 * WHAT IT DOES: Slides the panel with the number on, out of the view, and ends it.
 * HOW: Its step grows by 4 in each of the console's frames, up to 0x38.
 * Entry: the object. Exit: nothing.
 */
void NumberPanelSlideOut(Panel *o) {
    o->x += TickStep(o->step) - TickRest(4);
    o->step += TickStep(4);
    if (o->step == 0x38) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&view_front_draw_list, NumberPanelDraw, o);
    }
}

/*
 * @routine 80057B04 NumberPanelStay
 * WHAT IT DOES: Keeps the panel with the number in the middle for a second
 *   and a half.
 * HOW: Then NumberPanelSlideOut takes it on.
 * Entry: the object. Exit: nothing.
 */
void NumberPanelStay(Panel *o) {
    if (--o->timer == 0) {
        ObjectSetUpdate(o, NumberPanelSlideOut);
    }
    DrawQueueAdd(&view_front_draw_list, NumberPanelDraw, o);
}

/*
 * @routine 80057B60 NumberPanelSlideIn
 * WHAT IT DOES: Slides the panel with the number in from the right.
 * HOW: Its step shrinks by 4 in each of the console's frames, so it comes to
 *   rest in the middle.
 * Entry: the object. Exit: nothing.
 */
void NumberPanelSlideIn(Panel *o) {
    o->x -= TickStep(o->step) - TickRest(-4);
    o->step -= TickStep(4);
    if (o->step == 0) {
        o->timer = TICKS(45);
        ObjectSetUpdate(o, NumberPanelStay);
    }
    DrawQueueAdd(&view_front_draw_list, NumberPanelDraw, o);
}

/*
 * @routine 80057BCC NumberPanelInit
 * WHAT IT DOES: Starts the panel with the number off the right of the screen.
 * HOW: A first step of 0x38 brings it to the middle.
 * Entry: the object. Exit: nothing.
 */
void NumberPanelInit(Panel *o) {
    o->y = -0x2C;
    o->step = 0x38;
    o->x = 0x1A4;
    ObjectSetUpdate(o, NumberPanelSlideIn);
}

/*
 * @routine 80057C08 NumberPanelMake
 * WHAT IT DOES: Makes the panel with the number.
 * HOW: Nothing is shown when there is no object left.
 * Entry: the number, and whether the line with 300 is shown. Exit: nothing.
 */
void NumberPanelMake(s32 number, s16 extra) {
    Panel *o;

    o = (Panel *)ObjectMake(NumberPanelInit, 0, 100);
    if (o != NULL) {
        o->number = number;
        o->extra = extra;
    }
}

/*
 * @routine 80057C5C PicturePanelDraw
 * WHAT IT DOES: Draws the other panel, in the first view only.
 * HOW: One picture. Its x is a fixed one, so it does not slide: it stands
 *   there as long as the panel lasts.
 * Entry: the object. Exit: nothing.
 */
void PicturePanelDraw(Panel *o) {
    if (view_number == 0) {
        SpriteDraw(-0x3C, o->y, MemoryAddress(loaded_blocks[0x1F]), 0x8F);
    }
}

/*
 * @routine 80057CAC PicturePanelSlideOut
 * WHAT IT DOES: Counts the picture panel's way out, then ends it.
 * HOW: As NumberPanelSlideOut; the picture itself does not move.
 * Entry: the object. Exit: nothing.
 */
void PicturePanelSlideOut(Panel *o) {
    o->x += TickStep(o->step) - TickRest(4);
    o->step += TickStep(4);
    if (o->step == 0x38) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&view_front_draw_list, PicturePanelDraw, o);
    }
}

/*
 * @routine 80057D0C PicturePanelStay
 * WHAT IT DOES: Keeps the picture panel for a second and a half.
 * HOW: Then PicturePanelSlideOut takes it on.
 * Entry: the object. Exit: nothing.
 */
void PicturePanelStay(Panel *o) {
    if (--o->timer == 0) {
        ObjectSetUpdate(o, PicturePanelSlideOut);
    }
    DrawQueueAdd(&view_front_draw_list, PicturePanelDraw, o);
}

/*
 * @routine 80057D68 PicturePanelSlideIn
 * WHAT IT DOES: Counts the picture panel's way in.
 * HOW: As NumberPanelSlideIn; the picture itself does not move.
 * Entry: the object. Exit: nothing.
 */
void PicturePanelSlideIn(Panel *o) {
    o->x -= TickStep(o->step) - TickRest(-4);
    o->step -= TickStep(4);
    if (o->step == 0) {
        o->timer = TICKS(45);
        ObjectSetUpdate(o, PicturePanelStay);
    }
    DrawQueueAdd(&view_front_draw_list, PicturePanelDraw, o);
}

/*
 * @routine 80057DD4 PicturePanelInit
 * WHAT IT DOES: Starts the picture panel.
 * HOW: As the other one, lower.
 * Entry: the object. Exit: nothing.
 */
void PicturePanelInit(Panel *o) {
    o->y = 0xC;
    o->step = 0x38;
    o->x = 0x1A4;
    ObjectSetUpdate(o, PicturePanelSlideIn);
}
