/* The two counts of the game of shooting snowmen: the shots left and the
 * hits. */
#include "panels.h"

typedef struct ShotCount {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ Sprite cross;
    /* 0x18 */ const SpriteSheet *letters;
    /* 0x1C */ Player *rider;
} ShotCount;

typedef struct CountPanel {
    /* 0x00 */ const SpriteSheet *letters;
    /* 0x04 */ Sprite sign;
    /* 0x10 */ s16 blink;
    /* 0x12 */ s16 shown;
    /* 0x14 */ s16 at_goal;
} CountPanel;
TASK_FITS(ShotCount);
TASK_FITS(CountPanel);

/*
 * @routine 8004EA54 ShotCountInit
 * WHAT IT DOES: Starts the panel that shows how many shots are left.
 * HOW: Two pictures of one sheet, and the numbers.
 * Entry: the panel, its rider already set. Exit: nothing.
 */
void ShotCountInit(ShotCount *panel) {
    SceneMemory();
    panel->sign.sheet = CourseThingsLoadSecondSmall();
    panel->sign.frame = 2;
    panel->cross.sheet = panel->sign.sheet;
    panel->cross.frame = 3;
    panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
    TaskSetEnd(ShotCountEnd);
    TaskSetStep(ShotCountShow);
}

/*
 * @routine 8004EAF0 ShotCountShow
 * WHAT IT DOES: Shows how many shots are left.
 * HOW: Writes the number and draws the two pictures.
 * Entry: the panel. Exit: nothing.
 */
void ShotCountShow(ShotCount *panel) {
    char text[16];

    panel->sign.x = PanelX(0, PANEL_LEFT, -0x88);
    panel->sign.y = PanelY(0, PANEL_TOP, -0x60);
    panel->cross.x = panel->sign.x + 4;
    panel->cross.y = panel->sign.y + 0xC;
    sprintf(text, "%d", panel->rider->weapon_shots);
    MarkTextDraw(text, panel->sign.x + 0x18, panel->cross.y, 0xFF, panel->letters, panel->rider->rider_number + VIEW_PANELS, 0);
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &panel->sign);
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &panel->cross);
}

/*
 * @routine 8004EB90 ShotCountEnd
 * WHAT IT DOES: Ends the panel that shows how many shots are left.
 * HOW: Gives the pictures and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void ShotCountEnd(ShotCount *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004EBC8 ShotCountMake
 * WHAT IT DOES: Shows how many shots a rider has left.
 * HOW: Makes the panel's task.
 * Entry: the rider. Exit: nothing.
 */
void ShotCountMake(Player *rider) {
    ShotCount *panel;

    panel = TaskStart(ShotCountInit, 0, 1, 0xE6);
    if (panel != NULL) {
        panel->rider = rider;
    }
}

/*
 * @routine 8004EC08 HitCountInit
 * WHAT IT DOES: Starts the panel that counts the hits.
 * HOW: Loads its picture and the numbers.
 * Entry: the panel, its at_goal already set. Exit: nothing.
 */
void HitCountInit(CountPanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->shown = race->targets_hit;
    panel->sign.sheet = CourseThingsLoadSecondSmall();
    panel->sign.frame = 1;
    panel->blink = 0;
    panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
    TaskSetEnd(HitCountEnd);
    TaskSetStep(HitCountShow);
}

/*
 * @routine 8004ECA4 HitCountShow
 * WHAT IT DOES: Shows the count of hits.
 * HOW: During the game it stands in a corner, at the goal in the middle. For nine steps after a new hit the number changes its
 *   color every step.
 * Entry: the panel. Exit: nothing.
 */
void HitCountShow(CountPanel *panel) {
    char text[16];
    Race *race;

    race = SceneMemory();
    if (panel->at_goal == 0) {
        panel->sign.x = PanelX(0, PANEL_RIGHT, 0x68);
        panel->sign.y = PanelY(0, PANEL_TOP, -0x60);
    } else {
        panel->sign.x = -0x48;
        panel->sign.y = -0x38;
    }
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &panel->sign);
    if (TickWhole() && panel->blink != 0) {
        panel->blink--;
    }
    if (panel->shown != race->targets_hit) {
        panel->blink = 9;
        panel->shown = race->targets_hit;
    }
    if (panel->blink & 1) {
        sprintf(text, "%2d", race->targets_hit);
    } else {
        sprintf(text, "\002%2d", race->targets_hit);
    }
    MarkTextDraw(text, panel->sign.x + 0x10, panel->sign.y + 0x10, 0xFF, panel->letters, VIEW_PANELS, 1);
}

/*
 * @routine 8004ED94 HitCountEnd
 * WHAT IT DOES: Ends the panel that counts the hits.
 * HOW: Gives the picture and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void HitCountEnd(CountPanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004EDCC HitCountMake
 * WHAT IT DOES: Shows the count of hits.
 * HOW: Makes the panel's task; the one at the goal is of another kind, so it stays when the race's panels end.
 * Entry: 0 during the game, 1 at the goal. Exit: nothing.
 */
void HitCountMake(s16 at_goal) {
    CountPanel *panel;

    if (at_goal == 0) {
        panel = TaskStart(HitCountInit, 0, 1, 0xE6);
    } else {
        panel = TaskStart(HitCountInit, 1, 1, 0xE6);
    }
    if (panel != NULL) {
        panel->at_goal = at_goal;
    }
}
