/* What comes over the screen once the game is won: a sign that unfolds, and
 * the panel with the bonus. */
#include "panels.h"

typedef struct UnfoldingSign {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ s16 wait;
} UnfoldingSign;
TASK_FITS(UnfoldingSign);
TASK_FITS(PrizePanel);

/*
 * @routine 8004F084 UnfoldingSignWait
 * WHAT IT DOES: Waits, then starts the sign that unfolds.
 * HOW: Counts the steps down and loads the picture at nothing.
 * Entry: the sign, its wait already set. Exit: nothing.
 */
void UnfoldingSignWait(UnfoldingSign *sign) {
    if (!TickWhole()) {
        return;
    }
    if (sign->wait == 0) {
        sign->sprite.sheet = CourseThingsLoadLargeFile();
        sign->sprite.frame = PICTURE_SIGN;
        sign->sprite.x = -0x48;
        sign->sprite.y = -0x10;
        sign->wait = 1;
        TaskSetEnd(UnfoldingSignEnd);
        TaskSetStep(UnfoldingSignShow);
    } else {
        sign->wait--;
    }
}

/*
 * @routine 8004F104 UnfoldingSignShow
 * WHAT IT DOES: Shows the sign as it unfolds.
 * HOW: A new picture every other step until the fifth, which stays.
 * Entry: the sign. Exit: nothing.
 */
void UnfoldingSignShow(UnfoldingSign *sign) {
    if (TickWhole()) {
        if (sign->wait == 0) {
            sign->wait = 1;
            if (sign->sprite.frame != 34) {
                sign->sprite.frame++;
            }
        } else {
            sign->wait--;
        }
    }
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &sign->sprite);
}

/*
 * @routine 8004F168 UnfoldingSignEnd
 * WHAT IT DOES: Ends the sign that unfolds.
 * HOW: Gives its pictures back.
 * Entry: the sign. Exit: nothing.
 */
void UnfoldingSignEnd(UnfoldingSign *sign) {
    sign->sprite.sheet = BlockFree(sign->sprite.sheet);
}

/*
 * @routine 8004F194 UnfoldingSignMake
 * WHAT IT DOES: Shows the sign that unfolds after some frames.
 * HOW: Makes its task.
 * Entry: how many steps to wait. Exit: nothing.
 */
void UnfoldingSignMake(s32 wait) {
    UnfoldingSign *sign;

    sign = TaskStart(UnfoldingSignWait, 1, 1, 0xE6);
    if (sign != NULL) {
        sign->wait = wait;
    }
}

/*
 * @routine 8004F1D4 BonusPanelInit
 * WHAT IT DOES: Starts the panel with the bonus.
 * HOW: Like the panel with the coins won; it stands higher in the race against the clock.
 * Entry: the panel. Exit: nothing.
 */
void BonusPanelInit(PrizePanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->seen = 0;
    panel->sign.sheet = CourseThingsLoadLargeFile();
    PrizePanelClear(panel);
    panel->sign.frame = PICTURE_BONUS;
    panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
    if (race->mode == MODE_COINS) {
        panel->sign.x = 12;
        panel->sign.y = -0x3C;
    } else {
        panel->sign.x = 12;
        panel->sign.y = -0x20;
    }
    TaskSetEnd(BonusPanelEnd);
    TaskSetStep(BonusPanelShow);
}

/*
 * @routine 8004F27C BonusPanelShow
 * WHAT IT DOES: Shows the bonus, and brings the panel with the coins there are now when it is up.
 * HOW: Against the clock it is 5000; for tricks 5000 from 300 points on; for shooting 10000 when all twenty are hit, and 20000 when ten shots are left as well. The number is put in the middle.
 * Entry: the panel. Exit: nothing.
 */
void BonusPanelShow(PrizePanel *panel) {
    char text[24];
    Race *race;
    s32 number; /* the bonus, then how many letters it has */
    char *letter;
    s32 x;
    s32 y;

    race = SceneMemory();
    if (panel->seen != 0xFF) {
        panel->seen += TickPart(0x10);
        if (panel->seen >= 0x100) {
            panel->seen = 0xFF;
            TaskStart(CoinTotalInit, 1, 0, 0xE6);
        }
    }
    panel->sign.alpha = panel->seen;
    DrawAdd(VIEW_PANELS, 6, SheetSpriteDrawFaded, &panel->sign);
    number = 0;
    switch (race->mode) {
    case MODE_COINS:
        number = 5000;
        break;
    case MODE_TRICKS:
        if (race->riders->points >= 300) {
            number = 5000;
        }
        break;
    default:
        if (race->targets_hit == 20) {
            if (race->riders->weapon_shots == 10) {
                number = 20000;
            } else {
                number = 10000;
            }
        }
        break;
    }
    sprintf(text, "\002%dG", number);
    number = 0;
    for (letter = text + 1; *letter != 0; letter++) {
        number++;
    }
    y = panel->sign.y + 0x14;
    x = panel->sign.x + ((0x50 - number * 8) >> 1);
    MarkTextDraw(text, x, y, panel->seen, panel->letters, VIEW_PANELS, 6);
}

/*
 * @routine 8004F3EC BonusPanelEnd
 * WHAT IT DOES: Ends the panel with the bonus.
 * HOW: Gives its picture and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void BonusPanelEnd(PrizePanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}
