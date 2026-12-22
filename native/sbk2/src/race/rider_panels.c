/* The panels that stand by a rider's view during a race: his place, the two
 * things he holds, his lap and his coins. With one or two views the panels are
 * large, with more they are small. */
#include "panels.h"

TASK_FITS(PlacePanel);
TASK_FITS(ItemPanel);
TASK_FITS(LapPanel);
TASK_FITS(CoinPanel);

/*
 * @routine 8004C170 PlacePanelInit
 * WHAT IT DOES: Starts the sign that shows a rider's place.
 * HOW: Finds the rider and loads the large or the small pictures, for this number of views.
 * Entry: the panel, its who already set. Exit: nothing.
 */
void PlacePanelInit(PlacePanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    if (race->human_count < 3) {
        panel->sign.sheet = LoadPacked(FILE_PLACE_LETTERS_LARGE);
    } else {
        panel->sign.sheet = LoadPacked(FILE_PLACE_LETTERS_SMALL);
    }
    TaskSetEnd(PlacePanelEnd);
    TaskSetStep(PlacePanelShow);
}

/*
 * @routine 8004C254 PlacePanelShow
 * WHAT IT DOES: Shows a rider's place.
 * HOW: The place is the picture's number. It stands in the lower left corner of the view.
 * Entry: the panel. Exit: nothing.
 */
void PlacePanelShow(PlacePanel *panel) {
    Race *race;

    race = SceneMemory();
    switch (race->human_count) {
    case 1:
        panel->sign.x = PanelX(panel->who, PANEL_LEFT, -0x88);
        panel->sign.y = PanelY(panel->who, PANEL_BOTTOM, 0x40);
        break;
    case 2:
        panel->sign.x = PanelX(panel->who, PANEL_LEFT, -0x88);
        panel->sign.y = PanelY(panel->who, PANEL_BOTTOM, 0x10);
        break;
    default:
        panel->sign.x = PanelX(panel->who, PANEL_LEFT, -0x44);
        panel->sign.y = PanelY(panel->who, PANEL_BOTTOM, 0x20);
        break;
    }
    panel->sign.frame = panel->rider->rank;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->sign);
}

/*
 * @routine 8004C294 PlacePanelEnd
 * WHAT IT DOES: Ends the sign that shows a rider's place.
 * HOW: Gives its pictures back.
 * Entry: the panel. Exit: nothing.
 */
void PlacePanelEnd(PlacePanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
}

/*
 * @routine 8004C2C0 ItemPanelInit
 * WHAT IT DOES: Starts the two boxes that show what a rider holds, and how many shots he has left.
 * HOW: Takes the pictures for the number of views; the count is a picture in the large panel and a letter in the small one.
 * Entry: the panel, its who already set. Exit: nothing.
 */
void ItemPanelInit(ItemPanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    if (race->human_count < 3) {
        panel->shot.sheet = LoadPacked(FILE_ITEM_PICTURES_LARGE);
        panel->item.sheet = panel->shot.sheet;
        panel->count.sheet = LoadPacked(FILE_NUMBER_LETTERS);
        TaskRunStep(ItemPanelShowLarge);
    } else {
        panel->shot.sheet = LoadPacked(FILE_ITEM_PICTURES_SMALL);
        panel->item.sheet = panel->shot.sheet;
        panel->line.palette = 0;
        panel->line.text = panel->digits;
        panel->count.sheet = LoadPacked(FILE_ITEM_PICTURES_LARGE);
        panel->digits[1] = 0;
        TaskRunStep(ItemPanelShowSmall);
    }
    TaskSetEnd(ItemPanelEnd);
}

/*
 * @routine 8004C46C ItemPanelShowLarge
 * WHAT IT DOES: Shows what a rider holds, in the large boxes.
 * HOW: They stand at the top, in the middle for one view and at the left for two. The count is drawn when there is one. A box whose thing is new gets a flash, and the rider's mark for that is cleared.
 * Entry: the panel. Exit: nothing.
 */
void ItemPanelShowLarge(ItemPanel *panel) {
    Race *race;

    race = SceneMemory();
    if (race->human_count == 1) {
        panel->shot.x = -0x20;
        panel->item.x = 0;
        panel->shot.y = PanelY(panel->who, PANEL_TOP, -0x60);
    } else {
        panel->shot.x = PanelX(panel->who, PANEL_LEFT, -0x88);
        panel->item.x = panel->shot.x + 0x20;
        panel->shot.y = PanelY(panel->who, PANEL_TOP, -0x30);
    }
    panel->item.y = panel->shot.y;
    if (panel->rider->weapon_shots != 0) {
        panel->count.x = panel->shot.x + 0x18;
        panel->count.y = panel->shot.y + 0x10;
        panel->count.frame = panel->rider->weapon_shots;
        DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->count);
    }
    panel->shot.frame = panel->rider->weapon;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->shot);
    if (panel->rider->goods_new & GOODS_NEW_SHOT) {
        BoxFlashMake(panel->shot.x - 8, panel->shot.y - 8, 0, panel->who + VIEW_PANELS, 0);
        panel->rider->goods_new &= ~GOODS_NEW_SHOT;
    }
    panel->item.frame = panel->rider->item + 7;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->item);
    if (panel->rider->goods_new & GOODS_NEW_ITEM) {
        BoxFlashMake(panel->item.x - 8, panel->item.y - 8, 1, panel->who + VIEW_PANELS, 0);
        panel->rider->goods_new &= ~GOODS_NEW_ITEM;
    }
}

/*
 * @routine 8004C5A8 ItemPanelShowSmall
 * WHAT IT DOES: Shows what a rider holds, in the small boxes.
 * HOW: As ItemPanelShowLarge, with the count as a letter and small flashes.
 * Entry: the panel. Exit: nothing.
 */
void ItemPanelShowSmall(ItemPanel *panel) {
    panel->shot.x = -0x10;
    panel->shot.y = PanelY(panel->who, PANEL_TOP, -0x30);
    panel->item.x = 0;
    panel->item.y = panel->shot.y;
    if (panel->rider->weapon_shots != 0) {
        panel->line.x = panel->shot.x + 8;
        panel->line.y = panel->shot.y + 8;
        panel->digits[0] = panel->rider->weapon_shots + '0';
        DrawAdd(panel->who + VIEW_PANELS, 0, SmallLettersDraw, &panel->line);
    }
    panel->shot.frame = panel->rider->weapon;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->shot);
    if (panel->rider->goods_new & GOODS_NEW_SHOT) {
        BoxFlashMake(panel->shot.x - 4, panel->shot.y - 4, 0, panel->who + VIEW_PANELS, 1);
        panel->rider->goods_new &= ~GOODS_NEW_SHOT;
    }
    panel->item.frame = panel->rider->item + 7;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->item);
    if (panel->rider->goods_new & GOODS_NEW_ITEM) {
        BoxFlashMake(panel->item.x - 4, panel->item.y - 4, 1, panel->who + VIEW_PANELS, 1);
        panel->rider->goods_new &= ~GOODS_NEW_ITEM;
    }
}

/*
 * @routine 8004C6F0 ItemPanelEnd
 * WHAT IT DOES: Ends the boxes that show what a rider holds.
 * HOW: Gives both sets of pictures back.
 * Entry: the panel. Exit: nothing.
 */
void ItemPanelEnd(ItemPanel *panel) {
    panel->shot.sheet = BlockFree(panel->shot.sheet);
    panel->count.sheet = BlockFree(panel->count.sheet);
}

/*
 * @routine 8004C728 LapPanelInit
 * WHAT IT DOES: Starts the panel that shows a rider's lap and how many there are.
 * HOW: With one view it is four pictures in a row, else a small sign and a line of letters.
 * Entry: the panel, its who already set. Exit: nothing.
 */
void LapPanelInit(LapPanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    panel->sign.frame = 0;
    TaskSetEnd(LapPanelEnd);
    if (race->human_count == 1) {
        panel->sign.sheet = LoadPacked(FILE_LAP_SIGN_LARGE);
        panel->lap.sheet = LoadPacked(FILE_NUMBER_LETTERS);
        panel->lap.palette = 1;
        panel->slash.sheet = panel->sign.sheet;
        panel->slash.frame = 1;
        panel->laps.sheet = panel->lap.sheet;
        panel->laps.frame = race->last_lap + 1;
        panel->laps.palette = 3;
        TaskRunStep(LapPanelShowLarge);
    } else {
        panel->sign.sheet = LoadPacked(FILE_LAP_SIGN_SMALL);
        panel->lap.sheet = NULL;
        sprintf(panel->text, "%d\a/\004%d", 1, race->last_lap + 1);
        panel->line.palette = 1;
        panel->line.text = panel->text;
        TaskRunStep(LapPanelShowSmall);
    }
}

/*
 * @routine 8004C928 LapPanelShowLarge
 * WHAT IT DOES: Shows a rider's lap in the large panel.
 * HOW: In the upper left corner it draws the sign, the lap, the stroke and the number of laps.
 * Entry: the panel. Exit: nothing.
 */
void LapPanelShowLarge(LapPanel *panel) {
    panel->sign.x = PanelX(panel->who, PANEL_LEFT, -0x88);
    panel->sign.y = PanelY(panel->who, PANEL_TOP, -0x60);
    panel->lap.x = panel->sign.x + 0x1C;
    panel->lap.y = panel->sign.y;
    panel->slash.x = panel->lap.x + 8;
    panel->slash.y = panel->sign.y;
    panel->laps.x = panel->slash.x + 8;
    panel->laps.y = panel->sign.y;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->sign);
    panel->lap.frame = panel->rider->lap + 1;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDrawPalette, &panel->lap);
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->slash);
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDrawPalette, &panel->laps);
}

/*
 * @routine 8004C9E8 LapPanelShowSmall
 * WHAT IT DOES: Shows a rider's lap in the small panel.
 * HOW: It stands at the top, in the middle for two views and at the outer side for more. Writes the lap over the line's first letter and
 *   draws the sign and the line.
 * Entry: the panel. Exit: nothing.
 */
void LapPanelShowSmall(LapPanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->sign.y = PanelY(panel->who, PANEL_TOP, -0x30);
    if (race->human_count == 2) {
        panel->sign.x = -0x18;
        panel->line.x = 0;
        panel->line.y = panel->sign.y;
    } else {
        if (panel->who >= 2) {
            panel->sign.x = PanelX(panel->who, PANEL_RIGHT, 0x2C);
        } else {
            panel->sign.x = PanelX(panel->who, PANEL_LEFT, -0x44);
        }
        panel->line.x = panel->sign.x;
        panel->line.y = panel->sign.y + 8;
    }
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->sign);
    panel->text[0] = panel->rider->lap + '1';
    DrawAdd(panel->who + VIEW_PANELS, 0, SmallLettersDraw, &panel->line);
}

/*
 * @routine 8004CA58 LapPanelEnd
 * WHAT IT DOES: Ends the panel that shows a rider's lap.
 * HOW: Gives both sets of pictures back.
 * Entry: the panel. Exit: nothing.
 */
void LapPanelEnd(LapPanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->lap.sheet = BlockFree(panel->lap.sheet);
}

/*
 * @routine 8004CA90 CoinPanelInit
 * WHAT IT DOES: Starts the panel that shows a rider's coins.
 * HOW: The large panel, for one or two views, writes with number pictures, the small one with small letters.
 * Entry: the panel, its who already set. Exit: nothing.
 */
void CoinPanelInit(CoinPanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    panel->coin.sheet = LoadPacked(FILE_COIN_PICTURE);
    panel->step = 0;
    TaskSetEnd(CoinPanelEnd);
    if (race->human_count < 3) {
        panel->letters = LoadPacked(FILE_NUMBER_LETTERS);
        TaskRunStep(CoinPanelShowLarge);
    } else {
        panel->letters = NULL;
        panel->line.text = panel->text;
        TaskRunStep(CoinPanelShowSmall);
    }
}

/* The next picture of the turning coin: it has six, two steps each. */
static void CoinTurn(CoinPanel *panel) {
    if (TickWhole()) {
        panel->step++;
        if (panel->step >= 12) {
            panel->step = 0;
        }
    }
    panel->coin.frame = panel->step >> 1;
}

/*
 * @routine 8004CBF0 CoinPanelShowLarge
 * WHAT IT DOES: Shows a rider's coins in the large panel, with a turning coin.
 * HOW: Another color stands for 100 or more, enough for an item box. It stands at the right, below for one view, for two at
 *   the outer edge of the screen.
 * Entry: the panel. Exit: nothing.
 */
void CoinPanelShowLarge(CoinPanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->x = PanelX(panel->who, PANEL_RIGHT, 0x50);
    if (race->human_count == 1) {
        panel->y = PanelY(panel->who, PANEL_BOTTOM, 0x50);
    } else if (panel->who == 0) {
        panel->y = PanelY(panel->who, PANEL_TOP, -0x30);
    } else {
        panel->y = PanelY(panel->who, PANEL_BOTTOM, 0x20);
    }
    if (panel->rider->coins < 100) {
        sprintf(panel->text, "\001%5d", panel->rider->coins);
    } else {
        sprintf(panel->text, "\002%5d", panel->rider->coins);
    }
    MarkTextDraw(panel->text, panel->x, panel->y, 0xFF, panel->letters, panel->who + VIEW_PANELS, 0);
    CoinTurn(panel);
    panel->coin.x = panel->x + 0x28;
    panel->coin.y = panel->y;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->coin);
}

/*
 * @routine 8004CCC4 CoinPanelShowSmall
 * WHAT IT DOES: Shows a rider's coins in the small panel, with a turning coin.
 * HOW: As CoinPanelShowLarge, with small letters.
 * Entry: the panel. Exit: nothing.
 */
void CoinPanelShowSmall(CoinPanel *panel) {
    if (panel->rider->coins >= 100) {
        panel->line.palette = 2;
    } else {
        panel->line.palette = 1;
    }
    panel->line.x = PanelX(panel->who, PANEL_RIGHT, 0x12);
    panel->line.y = PanelY(panel->who, PANEL_BOTTOM, 0x28);
    sprintf(panel->text, "%5d", panel->rider->coins);
    DrawAdd(panel->who + VIEW_PANELS, 0, SmallLettersDraw, &panel->line);
    CoinTurn(panel);
    panel->coin.x = panel->line.x + 0x28;
    panel->coin.y = panel->line.y;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDrawHalf, &panel->coin);
}

/*
 * @routine 8004CD88 CoinPanelEnd
 * WHAT IT DOES: Ends the panel that shows a rider's coins.
 * HOW: Gives the letters and the coin's pictures back.
 * Entry: the panel. Exit: nothing.
 */
void CoinPanelEnd(CoinPanel *panel) {
    panel->letters = BlockFree(panel->letters);
    panel->coin.sheet = BlockFree(panel->coin.sheet);
}
