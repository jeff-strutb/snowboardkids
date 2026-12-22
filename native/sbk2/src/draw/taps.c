/* What can be tapped on a touch screen: the menus name it in each tick, beside what they draw.
 * The places count from the middle of a view, as sprites do. */
#include "sbk2.h"
#include "machine.h"

enum { CROSS_UP = 0x800, CROSS_DOWN = 0x400, CROSS_LEFT = 0x200, CROSS_RIGHT = 0x100 };

/*
 * WHAT IT DOES: Names a place on the screen.
 * Entry: the view, the place in it and the rest of what is told. Exit: nothing.
 */
static void TapName(u16 view, s32 x, s32 y, s32 width, s32 height, TapPlace *place) {
    s32 middle_x;
    s32 middle_y;

    ViewMiddle(view, &middle_x, &middle_y);
    place->left = middle_x + x;
    place->top = middle_y + y;
    place->right = place->left + width;
    place->bottom = place->top + height;
    MachineTapPlace(place);
}

/*
 * WHAT IT DOES: Names something that presses buttons when it is tapped: an arrow, an answer.
 * Entry: the view, the place, the buttons of the pad. Exit: nothing.
 */
void TapButton(u16 view, s32 x, s32 y, s32 width, s32 height, u16 buttons) {
    TapPlace place = { 0, 0, 0, 0, buttons, -1, 0, 0, 0 };

    TapName(view, x, y, width, height, &place);
}

/*
 * WHAT IT DOES: Names a row of a list in which up and down move the cursor.
 * HOW: A tap takes the cursor to it and then presses the buttons.
 * Entry: the view, the place, the row, the row the cursor is on now, the buttons (0: only the cursor goes there). Exit: nothing.
 */
void TapRow(u16 view, s32 x, s32 y, s32 width, s32 height, s32 row, s32 cursor, u16 buttons) {
    TapPlace place = { 0, 0, 0, 0, buttons, row, cursor, CROSS_UP, CROSS_DOWN };

    TapName(view, x, y, width, height, &place);
}

/*
 * WHAT IT DOES: TapRow for things side by side, where left and right move the cursor.
 */
void TapColumn(u16 view, s32 x, s32 y, s32 width, s32 height, s32 column, s32 cursor, u16 buttons) {
    TapPlace place = { 0, 0, 0, 0, buttons, column, cursor, CROSS_LEFT, CROSS_RIGHT };

    TapName(view, x, y, width, height, &place);
}
