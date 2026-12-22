/* The snowboards of the ending: two that glide in beside the third and the
 * fourth rider, fly off spinning, and lie where they fell until the scene is
 * done with them. */
#include "sbk.h"

#define UNITS(n) ((n) * 0x10000)

typedef struct EndBoard {
    OBJECT_HEAD(EndBoard); /* arg: 1 the third rider's, 2 the fourth's */
    Xform form;            /* 0x18 */
    s16 board;             /* 0x38 */
    s16 paint;
    u16 timer;
} EndBoard;

extern u16 ending_step; /* the scene's step */
extern Object *menu_object_b;
extern void *scene_draw_lists; /* a list of things to draw */

void ObjectSetUpdate();
EndBoard *ObjectMakeWithArg();
void ObjectFree();
void DrawQueueAdd();
void *MatrixMake(Xform *form);
void BoardDraw(void *matrix, s32 board, s32 paint);
void TurnX(Xform *form, s16 angle);
void TurnZ(Xform *form, s16 angle);
void TurnJoin(Xform *a, Xform *b, Xform *out);
void TurnYX(Xform *form, s16 turn_x, s16 turn_y);
void EndBoardGlideIn(EndBoard *o);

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
    void *matrix;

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
    if (ending_step == 0x1B) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&scene_draw_lists, EndBoardDraw, o);
    }
}

/*
 * @routine 8003B430 EndBoardFly
 * WHAT IT DOES: A board in flight, spinning, until it lands or has left the
 *   picture.
 * HOW: x moves by a fixed step and y by one that falls every frame. The turn
 *   is made anew from the timer. The third rider's flies out to the right; the
 *   fourth's comes down after 20 frames at a set height, tilted in the snow.
 * Entry: the board. Exit: nothing.
 */
void EndBoardFly(EndBoard *o) {
    s32 unused1;
    s32 unused2;
    Xform tilt;
    Xform spin;

    o->timer++;
    if (o->arg == 1) {
        if (o->timer < 6) {
            o->form.y = o->form.y - o->timer * 0x15000 + 0x80000;
        } else {
            o->form.y = o->form.y - o->timer * 0x15000 + 0x124000;
        }
        o->form.x += 0xC0000;
    } else {
        if (o->timer < 5) {
            o->form.y = o->form.y - o->timer * 0x8000 + 0x40000;
        } else {
            o->form.y = o->form.y - o->timer * 0x3800 - 0x17800;
        }
        o->form.x += 0x1D000;
    }
    TurnYX(&tilt, 0x400, 0x400);
    if (o->arg == 1) {
        TurnZ(&spin, 0x1000 - o->timer * 64);
    } else {
        TurnZ(&spin, 0x1000 - o->timer * 40);
    }
    TurnJoin(&tilt, &spin, &o->form);
    if (o->arg == 1) {
        if (o->form.x >= UNITS(400)) {
            o->timer = 0;
            ObjectSetUpdate(o, EndBoardLie);
        }
    } else if (o->timer == 20) {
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
    DrawQueueAdd(&scene_draw_lists, EndBoardDraw, o);
}

/*
 * @routine 8003B6F0 EndBoardWait
 * WHAT IT DOES: A board that has come in and waits to fly off.
 * HOW: Flies at step 0x15 of the scene.
 * Entry: the board. Exit: nothing.
 */
void EndBoardWait(EndBoard *o) {
    if (ending_step == 0x15) {
        ObjectSetUpdate(o, EndBoardFly);
    }
    DrawQueueAdd(&scene_draw_lists, EndBoardDraw, o);
}

/*
 * @routine 8003B740 EndBoardGlideIn
 * WHAT IT DOES: A board that glides in from the right beside its rider.
 * HOW: x falls as fast as the riders' does, for 162 frames.
 * Entry: the board. Exit: nothing.
 */
void EndBoardGlideIn(EndBoard *o) {
    o->form.x -= 0x48000;
    o->timer++;
    if (o->timer == 162) {
        o->timer = 0;
        ObjectSetUpdate(o, EndBoardWait);
    }
    DrawQueueAdd(&scene_draw_lists, EndBoardDraw, o);
}
