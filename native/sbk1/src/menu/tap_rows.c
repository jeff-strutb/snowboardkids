/* What a menu has to tap on a screen that is touched (MachineTap, machine.h). */
#include "sbk.h"

#define TAP_UP 0x0800
#define TAP_DOWN 0x0400
#define TAP_LEFT 0x0200
#define TAP_RIGHT 0x0100

/*
 * WHAT IT DOES: Tells of lines one below the other, with a cursor that goes up and down.
 * Entry: how many; the one the cursor is on; the first one's place from the middle of the
 *   screen, how far it is to the next, how wide they are; the button that takes one. Exit:
 *   nothing.
 */
void TapRows(s32 count, s32 cursor, s32 x, s32 y, s32 pitch, s32 width, s32 press) {
    s32 i;

    for (i = 0; i < count; i++) {
        MachineTap(i, i < cursor ? TAP_UP : i > cursor ? TAP_DOWN : 0, press, x, y + i * pitch, width, pitch);
    }
}

/*
 * WHAT IT DOES: The same for things side by side, with a cursor that goes left and right.
 * Entry: as there, but for the number of the first, and their height. Exit: nothing.
 */
void TapColumns(s32 first, s32 count, s32 cursor, s32 x, s32 y, s32 pitch, s32 height, s32 press) {
    s32 i;

    for (i = first; i < first + count; i++) {
        MachineTap(i, i < cursor ? TAP_LEFT : i > cursor ? TAP_RIGHT : 0, press, x + (i - first) * pitch, y, pitch, height);
    }
}

/*
 * WHAT IT DOES: Tells that a tap anywhere is this button.
 */
void TapScreen(s32 press) {
    MachineTap(0, 0, press, -2000, -2000, 4000, 4000);
}
