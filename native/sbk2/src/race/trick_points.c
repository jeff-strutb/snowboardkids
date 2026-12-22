/* The panel with the points altogether in the game of tricks, and the sign in
 * the corner that three of the special games have. */
#include "panels.h"

typedef struct PointPanel {
    /* 0x00 */ const SpriteSheet *letters;
    /* 0x04 */ Sprite sign;
    /* 0x10 */ s16 blink;
    /* 0x12 */ s16 shown;
    /* 0x14 */ s16 at_goal;
} PointPanel;

typedef struct CornerSign {
    /* 0x00 */ Sprite under;
    /* 0x0C */ Sprite over;
} CornerSign;
TASK_FITS(PointPanel);
TASK_FITS(CornerSign);

/*
 * @routine 8004FD30 TrickPointsInit
 * WHAT IT DOES: Starts the panel with the points altogether.
 * HOW: Loads its picture and the numbers.
 * Entry: the panel, its at_goal already set. Exit: nothing.
 */
void TrickPointsInit(PointPanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->shown = race->riders->points;
    panel->sign.sheet = CourseThingsLoadFourthSmall();
    panel->sign.frame = 3;
    panel->blink = 0;
    panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
    TaskSetEnd(TrickPointsEnd);
    TaskSetStep(TrickPointsShow);
}

/*
 * @routine 8004FDD0 TrickPointsShow
 * WHAT IT DOES: Shows the points altogether.
 * HOW: During the game it stands at the top, at the goal in the middle. For nine steps after new points the number changes its color
 *   every step. It is put in the middle; the character that gives the color is not counted.
 * Entry: the panel. Exit: nothing.
 */
void TrickPointsShow(PointPanel *panel) {
    char text[16];
    Race *race;
    char *letter;
    s32 length;
    s32 x;

    race = SceneMemory();
    if (panel->at_goal == 0) {
        panel->sign.x = -0x10;
        panel->sign.y = PanelY(0, PANEL_TOP, -0x60);
    } else {
        panel->sign.x = -0x48;
        panel->sign.y = -0x30;
    }
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &panel->sign);
    if (TickWhole() && panel->blink != 0) {
        panel->blink--;
    }
    if (panel->shown != race->riders->points) {
        panel->blink = 9;
        panel->shown = race->riders->points;
    }
    if (panel->blink & 1) {
        sprintf(text, "%d", race->riders->points);
        length = 0;
        for (letter = text; *letter != 0; letter++) {
            length++;
        }
    } else {
        sprintf(text, "\002%d", race->riders->points);
        length = 0;
        for (letter = text; *letter != 0; letter++) {
            length++;
        }
        length--;
    }
    x = panel->sign.x + 0x10;
    x = x - (length << 2);
    MarkTextDraw(text, x, panel->sign.y + 8, 0xFF, panel->letters, VIEW_PANELS, 1);
}

/*
 * @routine 8004FF28 TrickPointsEnd
 * WHAT IT DOES: Ends the panel with the points altogether.
 * HOW: Gives the picture and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void TrickPointsEnd(PointPanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004FF60 TrickPointsMake
 * WHAT IT DOES: Shows the points altogether.
 * HOW: Makes the panel's task; the one at the goal is of another kind, so it stays when the race's panels end.
 * Entry: 0 during the game, 1 at the goal. Exit: nothing.
 */
void TrickPointsMake(s16 at_goal) {
    PointPanel *panel;

    if (at_goal == 0) {
        panel = TaskStart(TrickPointsInit, 0, 1, 0xE6);
    } else {
        panel = TaskStart(TrickPointsInit, 1, 1, 0xE6);
    }
    if (panel != NULL) {
        panel->at_goal = at_goal;
    }
}

/*
 * @routine 8004FFB8 CornerSignInit
 * WHAT IT DOES: Starts the sign in the corner of the special games.
 * HOW: Each of the three games has its own sheet; the sign is two pictures at one place.
 * Entry: the sign. Exit: nothing.
 */
void CornerSignInit(CornerSign *sign) {
    Race *race;

    race = SceneMemory();
    switch (race->mode) {
    case MODE_COINS:
        sign->under.sheet = CourseThingsLoadThirdSmall();
        sign->under.frame = 0;
        sign->over.frame = 1;
        break;
    case MODE_SHOTS:
        sign->under.sheet = CourseThingsLoadSecondSmall();
        sign->under.frame = 4;
        sign->over.frame = 5;
        break;
    case MODE_TRICKS:
        sign->under.sheet = CourseThingsLoadFourthSmall();
        sign->under.frame = 0;
        sign->over.frame = 1;
        break;
    }
    sign->over.sheet = sign->under.sheet;
    TaskRunStep(CornerSignShow);
    TaskSetEnd(CornerSignEnd);
}

/*
 * @routine 80050098 CornerSignShow
 * WHAT IT DOES: Draws the sign in the corner.
 * HOW: Asks for both pictures.
 * Entry: the sign. Exit: nothing.
 */
void CornerSignShow(CornerSign *sign) {
    sign->under.x = PanelX(0, PANEL_LEFT, -0x88);
    sign->under.y = PanelY(0, PANEL_BOTTOM, 0x40);
    sign->over.x = sign->under.x;
    sign->over.y = sign->under.y;
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &sign->over);
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &sign->under);
}

/*
 * @routine 800500F0 CornerSignEnd
 * WHAT IT DOES: Ends the sign in the corner.
 * HOW: Gives its sheet back.
 * Entry: the sign. Exit: nothing.
 */
void CornerSignEnd(CornerSign *sign) {
    sign->under.sheet = BlockFree(sign->under.sheet);
}
