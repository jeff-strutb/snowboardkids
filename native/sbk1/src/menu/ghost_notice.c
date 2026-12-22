/* The notice that a race could not be kept as a ghost. */
#include "sbk.h"

#define LETTERS_BLOCK 0x28   /* where the small letters are loaded */

extern u16 ghost_notice_text[];      /* "Unable to make this data into a ghost." */

/*
 * @routine 800524D4 GhostNoticeDraw
 * WHAT IT DOES: Writes the notice.
 * HOW: In narrow letters.
 * Entry: the object, not used. Exit: nothing.
 */
void GhostNoticeDraw(Object *o) {
    TextDrawAlphabetColour(-0x78, -0x58, ghost_notice_text, 1, 0x100, 5, LETTERS_BLOCK);
}

/*
 * @routine 80052520 GhostNoticeUpdate
 * WHAT IT DOES: Keeps the notice on the screen.
 * HOW: Asks to be drawn each tick.
 * Entry: the object. Exit: nothing.
 */
void GhostNoticeUpdate(Object *o) {
    DrawQueueAdd(&front_draw_list, GhostNoticeDraw, o);
}
