/* What can be tapped on a touch screen: the menus name it in each tick, beside what they draw.
 * The places count from the middle of a view, as sprites do. */
#include "sbk2.h"
#include "machine.h"

enum { CROSS_UP = 0x800, CROSS_DOWN = 0x400, CROSS_LEFT = 0x200, CROSS_RIGHT = 0x100 };

/*
 * WHAT IT DOES: Names a place on the screen.
 * HOW: A row that was tapped has the cursor from then on: the caller puts it there, so that it does not walk there.
 * Entry: the view, the place in it and the rest of what is told. Exit: 1 when a tap is on its way to this row.
 */
static s32 TapName(u16 view, s32 x, s32 y, s32 width, s32 height, TapPlace *place) {
    s32 middle_x;
    s32 middle_y;

    ViewMiddle(view, &middle_x, &middle_y);
    MenuRoomPlace(&x, &y, &width, &height);
    place->left = middle_x + x;
    place->top = middle_y + y;
    place->right = place->left + width;
    place->bottom = place->top + height;
    if (place->row >= 0 && MachineTapGoes(place)) {
        place->cursor = place->row;
        MachineTapPlace(place);
        return 1;
    }
    MachineTapPlace(place);
    return 0;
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
 * HOW: A tap takes the cursor to it, which the caller does, and then presses the buttons.
 * Entry: the view, the place, the row, the row the cursor is on now, the buttons (0: only the cursor goes there). Exit:
 *   1 when it was tapped: the caller puts the cursor there.
 */
s32 TapRow(u16 view, s32 x, s32 y, s32 width, s32 height, s32 row, s32 cursor, u16 buttons) {
    TapPlace place = { 0, 0, 0, 0, buttons, row, cursor, CROSS_UP, CROSS_DOWN };

    return TapName(view, x, y, width, height, &place);
}

/*
 * WHAT IT DOES: TapRow for things side by side, where left and right move the cursor.
 */
s32 TapColumn(u16 view, s32 x, s32 y, s32 width, s32 height, s32 column, s32 cursor, u16 buttons) {
    TapPlace place = { 0, 0, 0, 0, buttons, column, cursor, CROSS_LEFT, CROSS_RIGHT };

    return TapName(view, x, y, width, height, &place);
}
