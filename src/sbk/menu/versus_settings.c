/* The screen with the settings of races of several players. */
#include "sbk.h"

#define FILE_LABELS 40
#define FILE_WINDOW 42
#define FILE_LETTERS 0x29

/* images of the labels' file */
#define LABEL_LEAVE 2
#define LABEL_SETTING_1 4
#define LABEL_SETTING_2 5
#define LABEL_SETTING_3 6
#define LABEL_1_LEFT 7        /* what the first setting can be */
#define LABEL_1_RIGHT 8
#define LABEL_LEFT 9          /* the second and the third */
#define LABEL_RIGHT 10
#define LABEL_FRAME 11

#define PALETTE_DIM 1
#define PALETTE_LIT 2

extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u16 versus_settings_text[];      /* "Change the settings in multiplayer." */
extern s32 scene_signal;        /* the line */
extern u8 laps_choosable;         /* the three settings */
extern u8 course_boxes_off;
extern u8 course_coins_off;
extern void *front_draw_list;

void *MemoryAddress(s32 handle);
void SheetSpriteDraw(s16 x, s16 y, void *file, u16 index, s32 width, s32 height, s32 flip, s32 palette);
void TextDrawAlphabetColour(s16 x, s16 y, u16 *text, u8 narrow, s32 scale, s32 palette, s32 file);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void SpriteDrawGlowing(s16 x, s16 y, void *file, u16 index);
void SpriteDrawRecoloured(s16 x, s16 y, void *file, u16 index, s32 palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 80052550 VersusSettingsDrawWindow
 * WHAT IT DOES: Draws the window with what to do, at the top of the screen.
 * HOW: Corners, edges and filling are 32 by 32 tiles laid 16 apart.
 * Entry: the screen, not used. Exit: nothing.
 */
void VersusSettingsDrawWindow(Object *o) {
    s32 i;
    s32 j;

    SheetSpriteDraw(-0x84, -0x64, MemoryAddress(loaded_blocks[FILE_WINDOW]), 2, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(0x78, -0x64, MemoryAddress(loaded_blocks[FILE_WINDOW]), 4, 0x20, 0x20, 0, 0);
    for (i = 0; i < 15; i++) {
        SheetSpriteDraw(i * 16 - 0x74, -0x64, MemoryAddress(loaded_blocks[FILE_WINDOW]), 3, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(i * 16 - 0x74, -0x2C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 8, 0x20, 0x20, 0, 0);
    }
    SheetSpriteDraw(-0x84, -0x2C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 7, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(0x78, -0x2C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 9, 0x20, 0x20, 0, 0);
    for (i = 0; i < 3; i++) {
        SheetSpriteDraw(-0x84, i * 16 - 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 5, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(0x78, i * 16 - 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 6, 0x20, 0x20, 0, 0);
    }
    for (i = 0; i < 15; i++) {
        for (j = 0; j < 3; j++) {
            SheetSpriteDraw(i * 16 - 0x74, j * 16 - 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 0xB, 0x20, 0x20, 0, 0);
        }
    }
    TextDrawAlphabetColour(-0x76, -0x58, versus_settings_text, 0, 0x100, 5, FILE_LETTERS);
}

/*
 * @routine 80052868 VersusSettingsDrawLines
 * WHAT IT DOES: Draws the three settings and the way out.
 * HOW: A setting's two values stand side by side, the one that holds lit. It is
 *   framed one way on the chosen line and another on the rest. The first
 *   setting has its left value for 1, the other two for 0.
 * Entry: the screen, not used. Exit: nothing.
 */
void VersusSettingsDrawLines(Object *o) {
    s32 unused;
    s32 palette;

    palette = PALETTE_DIM;
    if (scene_signal == 0) {
        palette = PALETTE_LIT;
    }
    SpriteDrawRecoloured(-0x78, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_SETTING_1, palette);
    palette = PALETTE_DIM;
    if (laps_choosable == 1) {
        SpriteDrawRecoloured(0x10, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_1_LEFT, PALETTE_LIT);
        SpriteDrawRecoloured(0x48, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_1_RIGHT, PALETTE_DIM);
        if (scene_signal == 0) {
            SpriteDrawGlowing(0x10, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        } else {
            SpriteDraw(0x10, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        }
    } else {
        SpriteDrawRecoloured(0x10, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_1_LEFT, PALETTE_DIM);
        SpriteDrawRecoloured(0x48, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_1_RIGHT, PALETTE_LIT);
        if (scene_signal == 0) {
            SpriteDrawGlowing(0x48, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        } else {
            SpriteDraw(0x48, -0x10, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        }
    }
    if (scene_signal == 1) {
        palette = PALETTE_LIT;
    }
    SpriteDrawRecoloured(-0x78, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_SETTING_2, palette);
    palette = PALETTE_DIM;
    if (course_boxes_off == 0) {
        SpriteDrawRecoloured(0x10, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_LEFT, PALETTE_LIT);
        SpriteDrawRecoloured(0x48, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_RIGHT, PALETTE_DIM);
        if (scene_signal == 1) {
            SpriteDrawGlowing(0x10, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        } else {
            SpriteDraw(0x10, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        }
    } else {
        SpriteDrawRecoloured(0x10, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_LEFT, PALETTE_DIM);
        SpriteDrawRecoloured(0x48, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_RIGHT, PALETTE_LIT);
        if (scene_signal == 1) {
            SpriteDrawGlowing(0x48, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        } else {
            SpriteDraw(0x48, 8, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        }
    }
    if (scene_signal == 2) {
        palette = PALETTE_LIT;
    }
    SpriteDrawRecoloured(-0x78, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_SETTING_3, palette);
    palette = PALETTE_DIM;
    if (course_coins_off == 0) {
        SpriteDrawRecoloured(0x10, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_LEFT, PALETTE_LIT);
        SpriteDrawRecoloured(0x48, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_RIGHT, PALETTE_DIM);
        if (scene_signal == 2) {
            SpriteDrawGlowing(0x10, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        } else {
            SpriteDraw(0x10, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        }
    } else {
        SpriteDrawRecoloured(0x10, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_LEFT, PALETTE_DIM);
        SpriteDrawRecoloured(0x48, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_RIGHT, PALETTE_LIT);
        if (scene_signal == 2) {
            SpriteDrawGlowing(0x48, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        } else {
            SpriteDraw(0x48, 0x20, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_FRAME);
        }
    }
    if (scene_signal == 3) {
        palette = PALETTE_LIT;
    }
    SpriteDrawRecoloured(-0x68, 0x48, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_LEAVE, palette);
}

/*
 * @routine 80052E00 VersusSettingsUpdate
 * WHAT IT DOES: Runs the screen's picture.
 * HOW: Asks for the window and then the settings to be drawn; the choosing is
 *   done elsewhere.
 * Entry: the screen. Exit: nothing.
 */
void VersusSettingsUpdate(Object *o) {
    DrawQueueAdd(&front_draw_list, VersusSettingsDrawWindow, o);
    DrawQueueAdd(&front_draw_list, VersusSettingsDrawLines, o);
}

/*
 * @routine 80052E4C VersusSettingsInit
 * WHAT IT DOES: Starts the screen's picture.
 * HOW: It runs from the next frame on.
 * Entry: the screen. Exit: nothing.
 */
void VersusSettingsInit(Object *o) {
    ObjectSetUpdate(o, VersusSettingsUpdate);
}
