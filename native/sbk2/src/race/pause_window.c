/* The window with three lines that stands on the screen while the race is
 * paused. */
#include "panels.h"

typedef struct PausePanel {
    /* 0x00 */ Sprite lines[3];
    /* 0x24 */ const SpriteSheet *window;
} PausePanel;
TASK_FITS(PausePanel);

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
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == PAUSE_MENU) {
        for (i = 0; i < 3; i++) {
            if (race->choice == i) {
                panel->lines[i].palette = 18;
            } else {
                panel->lines[i].palette = 17;
            }
            DrawAdd(VIEW_SCREEN, 6, SheetSpriteDrawPalette, &panel->lines[i]);
        }
        WindowFrameDrawColour(panel->window, -0x20, -8, 4, 1, 0, 0x80, 0, 0, 0xFF, 0x80, VIEW_SCREEN, 6);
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
