/* The snowboards of the ending: two that glide in beside the third and the
 * fourth rider, fly off spinning, and lie where they fell until the scene is
 * done with them. */
#include "menu.h"
#include "ending.h"

#define UNITS(n) ((n) * 0x10000)

typedef struct EndBoard {
    OBJECT_HEAD(EndBoard); /* arg: 1 the third rider's, 2 the fourth's */
    Xform form;
    s16 board;
    s16 paint;
    u16 timer;          /* the console's frames */
} EndBoard;
OBJECT_FITS(EndBoard);

extern u16 ending_step; /* the scene's step */

/*
 * @routine 8003B308 EndBoardMake
 * WHAT IT DOES: Makes one of the ending's boards.
 * HOW: Sets its place, a quarter turn about two axes, and what it looks like.
 *   Does not look whether there was an object to be had.
 * Entry: its place, the board and its paint, 1 for the third rider's or 2 for
 *   the fourth's. Exit: nothing; menu_object_b is the object.
 */
void EndBoardMake(s32 x, s32 y, s32 z, u16 board, u16 paint, u8 owner) {
    EndBoard *o;

    menu_object_b = ObjectMakeWithArg(EndBoardGlideIn, 0, 100, owner);
    o = (EndBoard *)menu_object_b;
    o->form.x = x;
    o->form.y = y;
    o->form.z = z;
    TurnYX(&o->form, 0x400, 0x400);
    o->board = board;
    o->paint = paint;
}

/*
 * @routine 8003B39C EndBoardDraw
 * WHAT IT DOES: Draws one of the ending's boards.
 * HOW: Turns its form into a matrix; nothing is drawn when there is no room
 *   for one.
 * Entry: the board. Exit: nothing.
 */
void EndBoardDraw(EndBoard *o) {
    Mtx *matrix;

    matrix = MatrixMake(&o->form);
    if (matrix != NULL) {
        BoardDraw(matrix, o->board, o->paint);
    }
}

/*
 * @routine 8003B3E0 EndBoardLie
 * WHAT IT DOES: A board that lies where it fell.
 * HOW: Drawn until step 0x1B of the scene, then given back.
 * Entry: the board. Exit: nothing.
 */
void EndBoardLie(EndBoard *o) {
    if (ending_step == 0x1B && TICK_LAST) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(scene_draw_lists, EndBoardDraw, o);
    }
}

/*
 * @routine 8003B430 EndBoardFly
 * WHAT IT DOES: A board in flight, spinning, until it lands or has left the
 *   picture.
 * HOW: x moves by a fixed step and y by one that falls every frame. The turn
 *   is made anew from the timer. The third rider's flies out to the right; the
 *   fourth's comes down after 20 frames at a set height, tilted in the snow.
 *   The first of a frame's two ticks takes half of that frame's steps, and half
 *   of its turn.
 * Entry: the board. Exit: nothing.
 */
void EndBoardFly(EndBoard *o) {
    Xform tilt;
    Xform spin;
    s32 time;
    s32 turned;

    time = o->timer + 1;
    turned = TICK_LAST ? time * 2 : time * 2 - 1;
    o->timer += TICK_LAST;
    if (o->arg == 1) {
        if (time < 6) {
            o->form.y += TickStep(0x80000 - time * 0x15000);
        } else {
            o->form.y += TickStep(0x124000 - time * 0x15000);
        }
        o->form.x += TickStep(0xC0000);
    } else {
        if (time < 5) {
            o->form.y += TickStep(0x40000 - time * 0x8000);
        } else {
            o->form.y += TickStep(-0x17800 - time * 0x3800);
        }
        o->form.x += TickStep(0x1D000);
    }
    TurnYX(&tilt, 0x400, 0x400);
    if (o->arg == 1) {
        TurnZ(&spin, 0x1000 - turned * 32);
    } else {
        TurnZ(&spin, 0x1000 - turned * 20);
    }
    TurnJoin(&tilt, &spin, &o->form);
    if (o->arg == 1) {
        if (o->form.x >= UNITS(400) && TICK_LAST) {
            o->timer = 0;
            ObjectSetUpdate(o, EndBoardLie);
        }
    } else if (o->timer == 20 && TICK_LAST) {
        o->timer = 0;
        o->form.y = 0x8BD1E;
        ObjectSetUpdate(o, EndBoardLie);
        TurnYX(&tilt, 0x400, 0x400);
        TurnZ(&spin, 0xC00);
        TurnJoin(&tilt, &spin, &o->form);
        TurnX(&tilt, 0x300);
        spin = o->form;
        TurnJoin(&spin, &tilt, &o->form);
    }
    DrawQueueAdd(scene_draw_lists, EndBoardDraw, o);
}

/*
 * @routine 8003B6F0 EndBoardWait
 * WHAT IT DOES: A board that has come in and waits to fly off.
 * HOW: Flies at step 0x15 of the scene.
 * Entry: the board. Exit: nothing.
 */
void EndBoardWait(EndBoard *o) {
    if (ending_step == 0x15 && TICK_LAST) {
        ObjectSetUpdate(o, EndBoardFly);
    }
    DrawQueueAdd(scene_draw_lists, EndBoardDraw, o);
}

/*
 * @routine 8003B740 EndBoardGlideIn
 * WHAT IT DOES: A board that glides in from the right beside its rider.
 * HOW: x falls as fast as the riders' does, for 162 frames.
 * Entry: the board. Exit: nothing.
 */
void EndBoardGlideIn(EndBoard *o) {
    o->form.x -= TickStep(0x48000);
    o->timer += TICK_LAST;
    if (o->timer == 162 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndBoardWait);
    }
    DrawQueueAdd(scene_draw_lists, EndBoardDraw, o);
}
