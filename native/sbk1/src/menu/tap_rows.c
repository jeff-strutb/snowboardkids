/* What a menu has to tap on a screen that is touched (MachineTap, machine.h). */
#include "sbk.h"

#define TAP_UP 0x0800
#define TAP_DOWN 0x0400
#define TAP_LEFT 0x0200
#define TAP_RIGHT 0x0100

/*
 * WHAT IT DOES: Which of some things a tap is on its way to.
 * Entry: the first one's number, how many; the one the cursor is on; what takes one, 0 while
 *   none can be. Exit: the one that was tapped, else the cursor's.
 */
s32 TapGoes(s32 first, s32 count, s32 cursor, s32 press) {
    s32 i;

    for (i = first; press != 0 && i < first + count; i++) {
        if (MachineTapGoes(i)) {
            return i;
        }
    }
    return cursor;
}

/*
 * WHAT IT DOES: Tells of lines one below the other, with a cursor that goes up and down, and
 *   leaves the cursor where it is.
 * HOW: For a window that draws only a copy of the cursor. What has the cursor itself puts it on
 *   the line that is tapped (TapGoes).
 * Entry: as for TapRows. Exit: nothing.
 */
void TapRowsTell(s32 count, s32 cursor, s32 x, s32 y, s32 pitch, s32 width, s32 press) {
    s32 i;

    for (i = 0; i < count; i++) {
        MachineTap(i, i < cursor ? TAP_UP : i > cursor ? TAP_DOWN : 0, press, x, y + i * pitch, width, pitch);
    }
}

/*
 * WHAT IT DOES: Tells of lines one below the other, with a cursor that goes up and down.
 * HOW: At a tap the cursor is to be on its line at once, without a walk over those between; the
 *   menu's own press then takes it.
 * Entry: how many; the one the cursor is on; the first one's place from the middle of the
 *   screen, how far it is to the next, how wide they are; the button that takes one. Exit:
 *   the one the cursor is to be on now.
 */
s32 TapRows(s32 count, s32 cursor, s32 x, s32 y, s32 pitch, s32 width, s32 press) {
    cursor = TapGoes(0, count, cursor, press);
    TapRowsTell(count, cursor, x, y, pitch, width, press);
    return cursor;
}

/*
 * WHAT IT DOES: The same for things side by side, with a cursor that goes left and right.
 * Entry: as there, but for the number of the first, and their height. Exit: as there.
 */
s32 TapColumns(s32 first, s32 count, s32 cursor, s32 x, s32 y, s32 pitch, s32 height, s32 press) {
    s32 i;

    cursor = TapGoes(first, count, cursor, press);
    for (i = first; i < first + count; i++) {
        MachineTap(i, i < cursor ? TAP_LEFT : i > cursor ? TAP_RIGHT : 0, press, x + (i - first) * pitch, y, pitch, height);
    }
    return cursor;
}

/*
 * WHAT IT DOES: Tells that a tap anywhere is this button.
 */
void TapScreen(s32 press) {
    MachineTap(0, 0, press, -2000, -2000, 4000, 4000);
}
