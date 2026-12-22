/* The panels at the end of a race: the place, the coins won, the coins there
 * are now, and the rounds a rider has won. They come up out of nothing. */
#include "panels.h"

TASK_FITS(PlacePanel);
TASK_FITS(PrizePanel);

extern s32 first_prizes[16]; /* what the first wins on each course */
extern s32 second_prizes[16]; /* the second */
extern s32 third_prizes[16]; /* the third */
extern u16 frame_counter;     /* the steps since the start */

/*
 * @routine 8004D8E4 GoalPlaceInit
 * WHAT IT DOES: Starts the sign that shows the player's place when he is over the goal.
 * HOW: Loads the large pictures; the player is the first rider.
 * Entry: the sign. Exit: nothing.
 */
void GoalPlaceInit(PlacePanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->rider = race->riders;
    panel->sign.sheet = LoadPacked(FILE_PLACE_LETTERS_LARGE);
    panel->sign.x = -0x48;
    panel->sign.y = -0x38;
    TaskSetEnd(GoalPlaceEnd);
    TaskSetStep(GoalPlaceShow);
}

/*
 * @routine 8004D954 GoalPlaceShow
 * WHAT IT DOES: Shows the player's place.
 * HOW: The place is the picture's number.
 * Entry: the sign. Exit: nothing.
 */
void GoalPlaceShow(PlacePanel *panel) {
    panel->sign.frame = panel->rider->rank;
    DrawAdd(VIEW_PANELS, 6, SheetSpriteDraw, &panel->sign);
}

/*
 * @routine 8004D98C GoalPlaceEnd
 * WHAT IT DOES: Ends the sign that shows the player's place.
 * HOW: Gives its pictures back.
 * Entry: the sign. Exit: nothing.
 */
void GoalPlaceEnd(PlacePanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
}

/*
 * @routine 8004D9B8 PrizePanelClear
 * WHAT IT DOES: Makes a panel that cannot be seen yet.
 * HOW: Clears its flip, palette and alpha, and gives it its full brightness.
 * Entry: the panel. Exit: nothing.
 */
void PrizePanelClear(PrizePanel *panel) {
    panel->sign.flip = 0;
    panel->sign.palette = 0;
    panel->sign.alpha = 0;
    panel->sign.bright = 0xFF;
}

/*
 * @routine 8004D9D0 CoinsWonInit
 * WHAT IT DOES: Starts the panel that shows the coins won.
 * HOW: Shooting snowmen gives 300 for each hit, tricks 50 for each point. In a race the place and the course give the prize, and the coins picked up are added, up to 99999.
 * Entry: the panel. Exit: nothing.
 */
void CoinsWonInit(PrizePanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->seen = 0;
    panel->sign.sheet = CourseThingsLoadLargeFile();
    PrizePanelClear(panel);
    panel->sign.frame = PICTURE_COINS_WON;
    panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
    switch (race->mode) {
    case MODE_SHOTS:
        panel->amount = race->targets_hit * 300;
        panel->sign.x = 0x10;
        panel->sign.y = -0x48;
        break;
    case MODE_TRICKS:
        panel->amount = race->riders->points * 50;
        panel->sign.x = 0x10;
        panel->sign.y = -0x48;
        break;
    default:
        switch (race->riders->rank) {
        case 0:
            panel->amount = first_prizes[race->course];
            break;
        case 1:
            panel->amount = second_prizes[race->course];
            break;
        case 2:
            panel->amount = third_prizes[race->course];
            break;
        default:
            panel->amount = 0;
            break;
        }
        panel->sign.x = 0x10;
        panel->sign.y = -0x3C;
        panel->amount += race->riders->coins;
        if (panel->amount > 99999) {
            panel->amount = 99999;
        }
        break;
    }
    TaskSetEnd(CoinsWonEnd);
    TaskSetStep(CoinsWonShow);
}

/*
 * @routine 8004DB98 CoinsWonShow
 * WHAT IT DOES: Shows the coins won, and brings the next panel when it is up.
 * HOW: After shooting or tricks the next is the bonus, else the coins there are now. The number is put in the middle: 72 points less eight for each letter, halved; the first character is only its color.
 * Entry: the panel. Exit: nothing.
 */
void CoinsWonShow(PrizePanel *panel) {
    char text[24];
    Race *race;
    char *letter;
    s32 length;
    s32 x;
    s32 y;

    race = SceneMemory();
    if (panel->seen != 0xFF) {
        panel->seen += TickPart(0x10);
        if (panel->seen >= 0x100) {
            panel->seen = 0xFF;
            switch (race->mode) {
            case MODE_SHOTS:
            case MODE_TRICKS:
                TaskStart(BonusPanelInit, 1, 0, 0xE6);
                break;
            default:
                TaskStart(CoinTotalInit, 1, 0, 0xE6);
                break;
            }
        }
    }
    panel->sign.alpha = panel->seen;
    DrawAdd(VIEW_PANELS, 6, SheetSpriteDrawFaded, &panel->sign);
    sprintf(text, "\002%dG", panel->amount);
    length = 0;
    for (letter = text + 1; *letter != 0; letter++) {
        length++;
    }
    y = panel->sign.y + 0x14;
    x = panel->sign.x + ((0x48 - length * 8) >> 1);
    MarkTextDraw(text, x, y, panel->seen, panel->letters, VIEW_PANELS, 6);
}

/*
 * @routine 8004DCC4 CoinsWonEnd
 * WHAT IT DOES: Ends the panel that shows the coins won.
 * HOW: Gives its picture and the letters back.
 * Entry: the panel. Exit: nothing.
 */
void CoinsWonEnd(PrizePanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004DCFC CoinTotalInit
 * WHAT IT DOES: Starts the panel that shows the coins there are now.
 * HOW: It stands lower where a bonus is shown above it.
 * Entry: the panel. Exit: nothing.
 */
void CoinTotalInit(PrizePanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->seen = 0;
    panel->sign.sheet = CourseThingsLoadLargeFile();
    PrizePanelClear(panel);
    panel->sign.frame = PICTURE_COIN_TOTAL;
    panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
    switch (race->mode) {
    case MODE_SHOTS:
        panel->sign.x = 0x10;
        panel->sign.y = 8;
        break;
    case MODE_TRICKS:
        panel->sign.x = 0x10;
        panel->sign.y = 8;
        break;
    case MODE_COINS:
    default:
        panel->sign.x = 0x10;
        panel->sign.y = -0x10;
        break;
    }
    TaskSetEnd(CoinTotalEnd);
    TaskSetStep(CoinTotalShow);
}

/*
 * @routine 8004DDD0 CoinTotalShow
 * WHAT IT DOES: Shows the coins there are now.
 * HOW: As CoinsWonShow; the number is asked for in each tick.
 * Entry: the panel. Exit: nothing.
 */
void CoinTotalShow(PrizePanel *panel) {
    char text[24];
    char *letter;
    s32 length;
    s32 x;
    s32 y;

    if (panel->seen != 0xFF) {
        panel->seen += TickPart(0x10);
        if (panel->seen >= 0x100) {
            panel->seen = 0xFF;
        }
    }
    panel->sign.alpha = panel->seen;
    DrawAdd(VIEW_PANELS, 6, SheetSpriteDrawFaded, &panel->sign);
    sprintf(text, "\002%dG", PlayerMoneyGet());
    length = 0;
    for (letter = text + 1; *letter != 0; letter++) {
        length++;
    }
    y = panel->sign.y + 0x14;
    x = panel->sign.x + ((0x48 - length * 8) >> 1);
    MarkTextDraw(text, x, y, panel->seen, panel->letters, VIEW_PANELS, 6);
}

/*
 * @routine 8004DEC0 CoinTotalEnd
 * WHAT IT DOES: Ends the panel that shows the coins there are now.
 * HOW: Gives its picture and the letters back.
 * Entry: the panel. Exit: nothing.
 */
void CoinTotalEnd(PrizePanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004DEF8 RoundsWonInit
 * WHAT IT DOES: Starts the panel that shows how many rounds a rider has won.
 * HOW: A number of one digit stands four points further left.
 * Entry: the panel, its rider already set. Exit: nothing.
 */
void RoundsWonInit(PrizePanel *panel) {
    SceneMemory();
    panel->seen = 0;
    panel->sign.sheet = CourseThingsLoadLargeFile();
    PrizePanelClear(panel);
    panel->sign.frame = PICTURE_ROUNDS_WON;
    panel->sign.x = 0;
    if (session->wins[panel->rider->rider_number] < 10) {
        panel->sign.x = -4;
    }
    panel->sign.y = 0x10;
    panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
    TaskSetEnd(RoundsWonEnd);
    TaskSetStep(RoundsWonShow);
}

/*
 * @routine 8004DFA0 RoundsWonShow
 * WHAT IT DOES: Shows how many rounds a rider has won.
 * HOW: The number of the one who came first changes its color every step.
 * Entry: the panel. Exit: nothing.
 */
void RoundsWonShow(PrizePanel *panel) {
    char text[16];

    if (panel->seen != 0xFF) {
        panel->seen += TickPart(0x10);
        if (panel->seen >= 0x100) {
            panel->seen = 0xFF;
        }
    }
    if (panel->rider->rank == 0 && (frame_counter & 1)) {
        sprintf(text, "%2d", session->wins[panel->rider->rider_number]);
    } else {
        sprintf(text, "\002%2d", session->wins[panel->rider->rider_number]);
    }
    panel->sign.alpha = panel->seen;
    DrawAdd(panel->rider->rider_number + VIEW_PANELS, 6, SheetSpriteDrawFaded, &panel->sign);
    MarkTextDraw(text, panel->sign.x - 0x18, panel->sign.y, panel->seen, panel->letters, panel->rider->rider_number + VIEW_PANELS, 6);
}

/*
 * @routine 8004E0BC RoundsWonEnd
 * WHAT IT DOES: Ends the panel that shows how many rounds a rider has won.
 * HOW: Gives its picture and the letters back.
 * Entry: the panel. Exit: nothing.
 */
void RoundsWonEnd(PrizePanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004E0F4 RoundsWonMake
 * WHAT IT DOES: Shows how many rounds a rider has won.
 * HOW: Makes the panel's task.
 * Entry: the rider. Exit: nothing.
 */
void RoundsWonMake(Player *rider) {
    PrizePanel *panel;

    panel = TaskStart(RoundsWonInit, 1, 0, 0xE6);
    if (panel != NULL) {
        panel->rider = rider;
    }
}
