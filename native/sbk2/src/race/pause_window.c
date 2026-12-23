/* The window with three lines that stands on the screen while the race is
 * paused. */
#include "panels.h"
#include "menu.h"

typedef struct PausePanel {
    /* 0x00 */ Sprite lines[3];
    /* 0x24 */ const SpriteSheet *window;
} PausePanel;
TASK_FITS(PausePanel);

enum { TAP_START = 0x1000, TAP_WIDTH = 144, TAP_HEIGHT = 24, TWICE = 0x200 };

/* The line that stands at a place: over a network nobody can start the race anew. */
static s32 LineShown(s32 place) {
    return NetRaceOn() && place == 1 ? 2 : place;
}

/*
 * WHAT IT DOES: Draws the pause window for a finger: twice as large, its lines far enough apart to tap one of them.
 * HOW: The lines and the frame are those of the small window. A tap on a line goes there and takes it.
 * Entry: the panel, the line under the cursor. Exit: the line it is to be on: one that was tapped, at once.
 */
static s32 PauseWindowShowLarge(PausePanel *panel, s32 choice) {
    ScaledSprite *line;
    s32 count;
    s32 lower;
    s32 i;

    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    count = NetRaceOn() ? 2 : 3;
    lower = (3 - count) * TAP_HEIGHT / 2;
    MenuRoomBegin(MENU_RACE_PAUSE);
    for (i = 0; i < count; i++) {
        line = NodeAllocAny(sizeof(ScaledSprite));
        if (line != NULL) {
            line->x = 0;
            line->y = (i - 1) * TAP_HEIGHT + lower;
            line->sheet = panel->lines[i].sheet;
            line->frame = panel->lines[LineShown(i)].frame;
            line->scale_x = TWICE;
            line->scale_y = TWICE;
            line->turn = 0;
            line->bright = 0xFF;
            line->flip = 0;
            line->palette = choice == i ? 19 : 18;     /* (as 18 and 17 below, but counted from 1) */
            line->alpha = 0xFF;
            DrawAdd(VIEW_SCREEN, 6, SheetSpriteDrawScaledLit, line);
        }
        if (TapRow(VIEW_SCREEN, -TAP_WIDTH / 2, i * TAP_HEIGHT - 36 + lower, TAP_WIDTH, TAP_HEIGHT, i, choice, TAP_START)) {
            choice = i;
        }
    }
    WindowFrameDrawColour(panel->window, -0x40, -0x20, 8, 4, 0, 0x80, 0, 0, 0xFF, 0x80, VIEW_SCREEN, 6);
    MenuRoomEnd();
    return choice;
}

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
 * HOW: The line under the cursor has another palette. On a touch screen it is larger. In a race over the network it is this
 *   player's own, and the race goes on under it (net_play.c).
 * Entry: the panel. Exit: nothing.
 */
void PauseWindowShow(PausePanel *panel) {
    Race *race;
    s32 choice;
    s32 i;

    race = SceneMemory();
    if (NetRaceOn()) {
        choice = NetPauseLine();
        if (choice >= 0 && MachineTouchShown()) {
            NetPauseLinePut(PauseWindowShowLarge(panel, choice));
        } else if (choice >= 0) {
            for (i = 0; i < 2; i++) {
                panel->lines[LineShown(i)].palette = choice == i ? 18 : 17;
                panel->lines[LineShown(i)].y = i * 8 - 8;
                DrawAdd(VIEW_SCREEN, 6, SheetSpriteDrawPalette, &panel->lines[LineShown(i)]);
            }
            WindowFrameDrawColour(panel->window, -0x20, -8, 4, 1, 0, 0x80, 0, 0, 0xFF, 0x80, VIEW_SCREEN, 6);
        }
    } else if (race->paused == PAUSE_MENU && MachineTouchShown()) {
        race->choice = PauseWindowShowLarge(panel, race->choice);
    } else if (race->paused == PAUSE_MENU) {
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
