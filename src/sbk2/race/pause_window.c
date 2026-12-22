/* The window with three lines that stands on the screen while the race is
 * paused. */
#include "sbk2.h"

/* A picture on the screen. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 shade;
    /* 0xB */ u8 padB;
} Sprite; /* 0xC */

typedef struct {
    /* 0x00 */ Sprite lines[3];
    /* 0x24 */ void *window;
} PausePanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x76];
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice; /* the line the cursor is on */
} RaceScene;

void SheetSpriteDrawPalette();
void *CourseThingsLoadLargeFile(void);
void *CourseThingsLoadFirstSmall(void);
void TaskSetStep();
void TaskSetEnd();
void WindowFrameDrawColour(void *window, s32 x, s32 y, s32 width, s32 height, s32 unk5, s32 unk6, s32 unk7, s32 unk8, s32 unk9, s32 pad10, s32 layer, s32 order);
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void PauseWindowShow(PausePanel *panel);
void PauseWindowEnd(PausePanel *panel);

/*
 * @routine 8004E6F8 PauseWindowInit
 * WHAT IT DOES: Starts the pause window.
 * HOW: Loads the window and the lines, which stand eight points apart.
 * Entry: the panel. Exit: nothing.
 */
void PauseWindowInit(PausePanel *panel) {
    s32 i;

    SceneMemory();
    panel->window = CourseThingsLoadFirstSmall();
    panel->lines[0].sheet = CourseThingsLoadLargeFile();
    for (i = 0; i < 3; i++) {
        panel->lines[i].x = -0x1C;
        panel->lines[i].y = i * 8 - 12;
        panel->lines[i].sheet = panel->lines[0].sheet;
    }
    panel->lines[0].frame = 27;
    panel->lines[1].frame = 28;
    panel->lines[2].frame = 29;
    TaskSetEnd(PauseWindowEnd);
    TaskSetStep(PauseWindowShow);
}

/*
 * @routine 8004E794 PauseWindowShow
 * WHAT IT DOES: Draws the pause window while the race is paused.
 * HOW: The line under the cursor has another palette.
 * Entry: the panel. Exit: nothing.
 */
void PauseWindowShow(PausePanel *panel) {
    RaceScene *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 1) {
        for (i = 0; i < 3; i++) {
            if (race->choice == i) {
                panel->lines[i].shade = 18;
            } else {
                panel->lines[i].shade = 17;
            }
            DrawAdd(12, 6, SheetSpriteDrawPalette, &panel->lines[i]);
        }
        WindowFrameDrawColour(panel->window, -0x20, -8, 4, 1, 0, 0x80, 0, 0, 0xFF, 0x80, 12, 6);
    }
}

/*
 * @routine 8004E884 PauseWindowEnd
 * WHAT IT DOES: Ends the pause window.
 * HOW: Gives the lines and the window back.
 * Entry: the panel. Exit: nothing.
 */
void PauseWindowEnd(PausePanel *panel) {
    panel->lines[0].sheet = BlockFree(panel->lines[0].sheet);
    panel->window = BlockFree(panel->window);
}
