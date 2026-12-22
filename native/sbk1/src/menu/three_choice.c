/* A menu of three lines, the chosen one lit and framed. */
#include "sbk.h"

#define SLOT_LABELS 40
#define LABEL_FRAME 3         /* the image laid over the chosen line */
#define PALETTE_DIM 1

extern s32 scene_signal;        /* the line */
extern u8 menu_answer;         /* it was taken */
extern s16 frame_counter;        /* counts ticks */

/*
 * @routine 80052034 ThreeChoiceDraw
 * WHAT IT DOES: Draws the three lines.
 * HOW: The chosen one has its own colours and a frame; once it is taken it
 *   flickers, dim every other frame.
 * Entry: the menu, not used. Exit: nothing.
 */
void ThreeChoiceDraw(Object *o) {
    if (scene_signal == 0) {
        if (menu_answer == 0 || (FRAMES(frame_counter) & 1)) {
            SpriteDraw(-0x30, -0x20, MemoryAddress(loaded_blocks[SLOT_LABELS]), 0);
            SpriteDrawGlowing(-0x30, -0x20, MemoryAddress(loaded_blocks[SLOT_LABELS]), LABEL_FRAME);
        } else {
            SpriteDrawRecoloured(-0x30, -0x20, MemoryAddress(loaded_blocks[SLOT_LABELS]), 0, PALETTE_DIM);
            SpriteDrawGlowing(-0x30, -0x20, MemoryAddress(loaded_blocks[SLOT_LABELS]), LABEL_FRAME);
        }
    } else {
        SpriteDrawRecoloured(-0x30, -0x20, MemoryAddress(loaded_blocks[SLOT_LABELS]), 0, PALETTE_DIM);
    }
    if (scene_signal == 1) {
        if (menu_answer == 0 || (FRAMES(frame_counter) & 1)) {
            SpriteDraw(-0x30, -8, MemoryAddress(loaded_blocks[SLOT_LABELS]), 1);
            SpriteDrawGlowing(-0x30, -8, MemoryAddress(loaded_blocks[SLOT_LABELS]), LABEL_FRAME);
        } else {
            SpriteDrawRecoloured(-0x30, -8, MemoryAddress(loaded_blocks[SLOT_LABELS]), 1, PALETTE_DIM);
            SpriteDrawGlowing(-0x30, -8, MemoryAddress(loaded_blocks[SLOT_LABELS]), LABEL_FRAME);
        }
    } else {
        SpriteDrawRecoloured(-0x30, -8, MemoryAddress(loaded_blocks[SLOT_LABELS]), 1, PALETTE_DIM);
    }
    if (scene_signal == 2) {
        if (menu_answer == 0 || (FRAMES(frame_counter) & 1)) {
            SpriteDraw(-0x30, 0x10, MemoryAddress(loaded_blocks[SLOT_LABELS]), 2);
            SpriteDrawGlowing(-0x30, 0x10, MemoryAddress(loaded_blocks[SLOT_LABELS]), LABEL_FRAME);
        } else {
            SpriteDrawRecoloured(-0x30, 0x10, MemoryAddress(loaded_blocks[SLOT_LABELS]), 2, PALETTE_DIM);
            SpriteDrawGlowing(-0x30, 0x10, MemoryAddress(loaded_blocks[SLOT_LABELS]), LABEL_FRAME);
        }
    } else {
        SpriteDrawRecoloured(-0x30, 0x10, MemoryAddress(loaded_blocks[SLOT_LABELS]), 2, PALETTE_DIM);
    }
}

/*
 * @routine 80052364 ThreeChoiceUpdate
 * WHAT IT DOES: Runs the menu's picture.
 * HOW: Only asks to be drawn; the choosing is done elsewhere.
 * Entry: the menu. Exit: nothing.
 */
void ThreeChoiceUpdate(Object *o) {
    DrawQueueAdd(&front_draw_list, ThreeChoiceDraw, o);
}

/*
 * @routine 80052394 ThreeChoiceInit
 * WHAT IT DOES: Starts the menu's picture.
 * HOW: It runs from the next tick on.
 * Entry: the menu. Exit: nothing.
 */
void ThreeChoiceInit(Object *o) {
    ObjectSetUpdate(o, ThreeChoiceUpdate);
}
