/* The four pictures in the corners around the guide's text page. */
#include "sbk.h"

#define FILE_MENU 6

extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u8 menu_answer;         /* the page was read to its end */
extern void *front_draw_list;

void *MemoryAddress(s32 handle);
void SpriteDrawDark(s16 x, s16 y, void *file, u16 index);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 800523B8 CornerMarksDraw
 * WHAT IT DOES: Draws the four corners.
 * HOW: Images 6 to 9.
 * Entry: the object, not used. Exit: nothing.
 */
void CornerMarksDraw(Object *o) {
    SpriteDrawDark(-0x84, -0x64, MemoryAddress(loaded_blocks[FILE_MENU]), 6);
    SpriteDrawDark(0x74, -0x64, MemoryAddress(loaded_blocks[FILE_MENU]), 7);
    SpriteDrawDark(-0x84, 4, MemoryAddress(loaded_blocks[FILE_MENU]), 8);
    SpriteDrawDark(0x74, 4, MemoryAddress(loaded_blocks[FILE_MENU]), 9);
}

/*
 * @routine 80052464 CornerMarksUpdate
 * WHAT IT DOES: Keeps the corners until the page is closed.
 * HOW: Then frees itself.
 * Entry: the object. Exit: nothing.
 */
void CornerMarksUpdate(Object *o) {
    if (menu_answer == 0) {
        DrawQueueAdd(&front_draw_list, CornerMarksDraw, o);
    } else {
        ObjectFree(o);
    }
}

/*
 * @routine 800524B0 CornerMarksInit
 * WHAT IT DOES: Starts the corners.
 * HOW: They run from the next frame on.
 * Entry: the object. Exit: nothing.
 */
void CornerMarksInit(Object *o) {
    ObjectSetUpdate(o, CornerMarksUpdate);
}
