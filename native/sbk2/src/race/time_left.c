/* The time that runs down in the games of shooting and of tricks. */
#include "panels.h"

typedef struct TimePanel {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ const SpriteSheet *letters;
    /* 0x10 */ s16 left; /* steps, thirty a second */
} TimePanel;
TASK_FITS(TimePanel);

/*
 * @routine 8004EE24 TimeLeftInit
 * WHAT IT DOES: Starts the panel with the time that runs down.
 * HOW: 90 seconds for tricks, 150 for shooting.
 * Entry: the panel. Exit: nothing.
 */
void TimeLeftInit(TimePanel *panel) {
    Race *race;

    race = SceneMemory();
    if (race->mode == MODE_TRICKS) {
        panel->left = 90 * 30;
    } else {
        panel->left = 150 * 30;
    }
    panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
    panel->sign.sheet = CourseThingsLoadLargeFile();
    panel->sign.frame = PICTURE_CLOCK;
    TaskSetEnd(TimeLeftEnd);
    TaskSetStep(TimeLeftRun);
}

/*
 * @routine 8004EEB4 TimeLeftRun
 * WHAT IT DOES: Runs the time down and shows it as minutes, seconds and hundredths.
 * HOW: It stands still while the race is paused or the rider is over the goal. The last thirty seconds have another color. At nothing it marks the scene.
 * Entry: the panel. Exit: nothing.
 */
void TimeLeftRun(TimePanel *panel) {
    char text[16];
    Race *race;
    s32 minutes;
    s32 seconds;
    s32 hundredths;
    s32 rest;

    race = SceneMemory();
    if (TickWhole() && race->waiting == 0 && race->paused == 0 && !(race->riders->rider_flags & REACHED_GOAL) && panel->left != 0) {
        panel->left--;
        if (panel->left == 0) {
            race->lost = 1;
        }
    }
    minutes = panel->left / 1800;
    rest = panel->left - minutes * 1800;
    seconds = rest / 30;
    hundredths = (rest - seconds * 30) * 100 / 30;
    if (panel->left < 900) {
        sprintf(text, "\001%2.2d'%2.2d\"%2.2d", minutes, seconds, hundredths);
    } else {
        sprintf(text, "\003%2.2d'%2.2d\"%2.2d", minutes, seconds, hundredths);
    }
    panel->sign.x = PanelX(0, PANEL_RIGHT, 0x68);
    panel->sign.y = PanelY(0, PANEL_BOTTOM, 0x48);
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &panel->sign);
    MarkTextDraw(text, panel->sign.x - 0x20, panel->sign.y + 8, 0xFF, panel->letters, VIEW_PANELS, 0);
}

/*
 * @routine 8004F04C TimeLeftEnd
 * WHAT IT DOES: Ends the panel with the time that runs down.
 * HOW: Gives its picture and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void TimeLeftEnd(TimePanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}
