/* The notice that a race could not be kept as a ghost. */
#include "sbk.h"

#define FILE_SMALL_LETTERS 0x28

extern u16 ghost_notice_text[];      /* "Unable to make this data into a ghost." */
extern void *front_draw_list;

void TextDrawAlphabetColour(s16 x, s16 y, u16 *text, u8 narrow, s32 scale, s32 palette, s32 file);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);

/*
 * @routine 800524D4 GhostNoticeDraw
 * WHAT IT DOES: Writes the notice.
 * HOW: In narrow letters.
 * Entry: the object, not used. Exit: nothing.
 */
void GhostNoticeDraw(Object *o) {
    TextDrawAlphabetColour(-0x78, -0x58, ghost_notice_text, 1, 0x100, 5, FILE_SMALL_LETTERS);
}

/*
 * @routine 80052520 GhostNoticeUpdate
 * WHAT IT DOES: Keeps the notice on the screen.
 * HOW: Asks to be drawn each frame.
 * Entry: the object. Exit: nothing.
 */
void GhostNoticeUpdate(Object *o) {
    DrawQueueAdd(&front_draw_list, GhostNoticeDraw, o);
}
