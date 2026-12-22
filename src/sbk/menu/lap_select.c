/* The screen where the number of laps is chosen before a race. */
#include "sbk.h"

#define FILE_EFFECTS 28       /* also holds the sign with the course's number */
#define FILE_NUMBERS 29
#define FILE_LABELS 40
#define FILE_WINDOW 42
#define FILE_LETTERS 0x29
#define SIGN_LEFT 0x5D
#define SIGN_RIGHT 0x5E
#define LABEL_LESS 0xC
#define LABEL_MORE 0xD
#define LAPS_MAX 9

extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u16 lap_select_text[];      /* "Select number of laps and press A." */
extern u16 *lap_texts[];     /* "1 lap", "2 laps" and on, by number */
extern s16 course_name_images[];      /* per course, the first of the two halves of its name */
extern s16 course;        /* the course */
extern s16 lap_count;        /* the laps */
extern s32 scene_signal;        /* 0 while choosing */
extern s16 frames_built;        /* counts frames */
extern void *front_draw_list;

void *MemoryAddress(s32 handle);
void SheetSpriteDraw(s16 x, s16 y, void *file, u16 index, s32 width, s32 height, s32 flip, s32 palette);
void TextDrawAlphabetColour(s16 x, s16 y, u16 *text, u8 narrow, s32 scale, s32 palette, s32 file);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 80052E70 LapSelectDraw
 * WHAT IT DOES: Draws the whole screen: the window with what to do, the box
 *   with the laps, the marks that there are more or fewer, the course's sign.
 * HOW: Windows are laid from 32 by 32 tiles 16 apart. The marks blink, and are
 *   left out at 1 and at 9 laps. Once chosen, the number flickers.
 * Entry: the screen, not used. Exit: nothing.
 */
void LapSelectDraw(Object *o) {
    s32 i;
    s32 j;

    SheetSpriteDraw(-0x84, 0x1C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 2, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(0x78, 0x1C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 4, 0x20, 0x20, 0, 0);
    for (i = 0; i < 15; i++) {
        SheetSpriteDraw(i * 16 - 0x74, 0x1C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 3, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(i * 16 - 0x74, 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 8, 0x20, 0x20, 0, 0);
    }
    SheetSpriteDraw(-0x84, 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 7, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(0x78, 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 9, 0x20, 0x20, 0, 0);
    for (i = 0; i < 3; i++) {
        SheetSpriteDraw(-0x84, i * 16 + 0x2C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 5, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(0x78, i * 16 + 0x2C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 6, 0x20, 0x20, 0, 0);
    }
    for (i = 0; i < 15; i++) {
        for (j = 0; j < 3; j++) {
            SheetSpriteDraw(i * 16 - 0x74, j * 16 + 0x2C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 0xB, 0x20, 0x20, 0, 0);
        }
    }
    TextDrawAlphabetColour(-0x76, 0x28, lap_select_text, 0, 0x100, 7, FILE_LETTERS);

    SheetSpriteDraw(-0x40, -0x30, MemoryAddress(loaded_blocks[FILE_WINDOW]), 2, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(0x30, -0x30, MemoryAddress(loaded_blocks[FILE_WINDOW]), 4, 0x20, 0x20, 0, 0);
    for (i = 0; i < 6; i++) {
        SheetSpriteDraw(i * 16 - 0x30, -0x30, MemoryAddress(loaded_blocks[FILE_WINDOW]), 3, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(i * 16 - 0x30, 0, MemoryAddress(loaded_blocks[FILE_WINDOW]), 8, 0x20, 0x20, 0, 0);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDraw(-0x40, i * 16 - 0x20, MemoryAddress(loaded_blocks[FILE_WINDOW]), 5, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(0x30, i * 16 - 0x20, MemoryAddress(loaded_blocks[FILE_WINDOW]), 6, 0x20, 0x20, 0, 0);
    }
    for (i = 0; i < 6; i++) {
        for (j = 0; j < 2; j++) {
            SheetSpriteDraw(i * 16 - 0x30, j * 16 - 0x20, MemoryAddress(loaded_blocks[FILE_WINDOW]), 0xB, 0x20, 0x20, 0, 0);
        }
    }
    SheetSpriteDraw(-0x40, 0, MemoryAddress(loaded_blocks[FILE_WINDOW]), 7, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(0x30, 0, MemoryAddress(loaded_blocks[FILE_WINDOW]), 9, 0x20, 0x20, 0, 0);

    if (scene_signal == 0) {
        if (lap_count != 1 && (frames_built & 8)) {
            SpriteDraw(-0x30, -0x2A, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_LESS);
        }
        if (lap_count != LAPS_MAX && (frames_built & 8)) {
            SpriteDraw(-0x30, -6, MemoryAddress(loaded_blocks[FILE_LABELS]), LABEL_MORE);
        }
    }
    if (scene_signal != 0 && (frames_built & 1)) {
        TextDrawAlphabetColour(-0x30, -0x18, lap_texts[lap_count], 0, 0x100, 0, FILE_LETTERS);
    } else {
        TextDrawAlphabetColour(-0x30, -0x18, lap_texts[lap_count], 0, 0x100, 5, FILE_LETTERS);
    }
    SpriteDraw(-0x54, -0x60, MemoryAddress(loaded_blocks[FILE_EFFECTS]), SIGN_LEFT);
    SpriteDraw(4, -0x60, MemoryAddress(loaded_blocks[FILE_EFFECTS]), SIGN_RIGHT);
    SpriteDraw(-0x4C, -0x5C, MemoryAddress(loaded_blocks[FILE_NUMBERS]), course_name_images[course]);
    SpriteDraw(4, -0x5C, MemoryAddress(loaded_blocks[FILE_NUMBERS]), course_name_images[course] + 1);
}

/*
 * @routine 80053604 LapSelectUpdate
 * WHAT IT DOES: Runs the screen's picture.
 * HOW: Only asks to be drawn; the choosing is done elsewhere.
 * Entry: the screen. Exit: nothing.
 */
void LapSelectUpdate(Object *o) {
    DrawQueueAdd(&front_draw_list, LapSelectDraw, o);
}

/*
 * @routine 80053634 LapSelectInit
 * WHAT IT DOES: Starts the screen's picture.
 * HOW: It runs from the next frame on.
 * Entry: the screen. Exit: nothing.
 */
void LapSelectInit(Object *o) {
    ObjectSetUpdate(o, LapSelectUpdate);
}
