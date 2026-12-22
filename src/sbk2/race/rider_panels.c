/* The panels that stand by a rider's view during a race: his place, the two
 * things he holds, his lap and his coins. With one or two views the panels are
 * large, with more they are small. */
#include "sbk2.h"

/* A picture on the screen. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 shade;
    /* 0xB */ u8 padB;
} Sprite; /* 0xC */

/* A line of small letters. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ s16 color;
    /* 0x8 */ char *text;
} TextLine; /* 0xC */

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x4B];
    /* 0x5F */ u8 views;
    /* 0x60 */ u8 pad60[0x14];
    /* 0x74 */ u8 laps; /* one less than the race has */
} RaceScene;

typedef struct {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ Player *rider;
    /* 0x10 */ s32 who;
} PlacePanel;

typedef struct {
    /* 0x00 */ Sprite shot;
    /* 0x0C */ Sprite item;
    /* 0x18 */ Sprite count;
    /* 0x24 */ TextLine line;
    /* 0x30 */ char digits[4];
    /* 0x34 */ Player *rider;
    /* 0x38 */ s32 who;
} ItemPanel;

typedef struct {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ Sprite lap;
    /* 0x18 */ Sprite slash;
    /* 0x24 */ Sprite laps;
    /* 0x30 */ TextLine line;
    /* 0x3C */ char text[8];
    /* 0x44 */ Player *rider;
    /* 0x48 */ s32 who;
} LapPanel;

typedef struct {
    /* 0x00 */ void *letters;
    /* 0x04 */ s16 x, y;
    /* 0x08 */ Sprite coin;
    /* 0x14 */ TextLine line;
    /* 0x20 */ char text[8];
    /* 0x28 */ Player *rider;
    /* 0x2C */ s16 who;
    /* 0x2E */ s16 step;
} CoinPanel;

enum { NEW_SHOT = 1, NEW_ITEM = 2 }; /* a rider has just been given one */

/* files in the ROM */
extern u8 places_large_file[]; /* the places, large */
extern u8 places_small_file[], places_large_file_end[]; /* the places, small */
extern u8 shots_and_items_large_file[], places_small_file_end[]; /* the shots and the items, large */
extern u8 shots_and_items_small_file[]; /* the shots and the items, small */
extern u8 lap_sign_large_file[], shots_and_items_small_file_end[]; /* the lap sign, large */
extern u8 lap_sign_small_file[], lap_sign_large_file_end[]; /* the lap sign, small */
extern u8 coin_file[], lap_sign_small_file_end[]; /* the coin */
extern u8 number_letters_file[]; /* the numbers */
extern u8 number_letters_file_end[];

/* Where a file ends. The next file begins there, but the original loads the two
 * apart, so each end has a name of its own. */
extern u8 shots_and_items_large_file_end[];
extern u8 coin_file_end[];

int sprintf(char *to, const char *format, ...);
void SheetSpriteDraw();
void SheetSpriteDrawPalette();
void SheetSpriteDrawHalf();
void SmallLettersDraw();
void MarkTextDraw(char *text, s16 x, s16 y, s16 shade, void *letters, s16 layer, s16 order);
void BoxFlashMake(s32 x, s32 y, s32 is_item, s32 layer, s32 small);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void PlacePanelShow(PlacePanel *panel);
void PlacePanelEnd(PlacePanel *panel);
void ItemPanelShowLarge(ItemPanel *panel);
void ItemPanelShowSmall(ItemPanel *panel);
void ItemPanelEnd(ItemPanel *panel);
void LapPanelShowLarge(LapPanel *panel);
void LapPanelShowSmall(LapPanel *panel);
void LapPanelEnd(LapPanel *panel);
void CoinPanelShowLarge(CoinPanel *panel);
void CoinPanelShowSmall(CoinPanel *panel);
void CoinPanelEnd(CoinPanel *panel);

/*
 * @routine 8004C170 PlacePanelInit
 * WHAT IT DOES: Starts the sign that shows a rider's place.
 * HOW: Finds the rider, sets where the sign stands for this number of views, and loads the large or the small pictures.
 * Entry: the panel, its who already set. Exit: nothing.
 */
void PlacePanelInit(PlacePanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    switch (race->views) {
    case 1:
    case 2:
        panel->sign.x = -0x88;
        panel->sign.y = 0x40;
        if (race->views == 2) {
            panel->sign.y = 0x10;
        }
        panel->sign.sheet = LoadPacked(places_large_file, places_large_file_end, 0x888);
        break;
    default:
        panel->sign.x = -0x44;
        panel->sign.y = 0x20;
        panel->sign.sheet = LoadPacked(places_small_file, places_small_file_end, 0x288);
        break;
    }
    TaskSetEnd(PlacePanelEnd);
    TaskSetStep(PlacePanelShow);
}

/*
 * @routine 8004C254 PlacePanelShow
 * WHAT IT DOES: Shows a rider's place.
 * HOW: The place is the picture's number.
 * Entry: the panel. Exit: nothing.
 */
void PlacePanelShow(PlacePanel *panel) {
    panel->sign.frame = panel->rider->rank;
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, panel);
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
 * HOW: Sets places and pictures for the number of views; the count is a picture in the large panel and a letter in the small one.
 * Entry: the panel, its who already set. Exit: nothing.
 */
void ItemPanelInit(ItemPanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    switch (race->views) {
    case 1:
    case 2:
        if (race->views == 1) {
            panel->shot.x = -0x20;
            panel->shot.y = -0x60;
            panel->item.x = 0;
            panel->item.y = -0x60;
        } else {
            panel->shot.x = -0x88;
            panel->shot.y = -0x30;
            panel->item.x = -0x68;
            panel->item.y = -0x30;
        }
        panel->shot.sheet = LoadPacked(shots_and_items_large_file, shots_and_items_large_file_end, 0x2608);
        panel->item.sheet = panel->shot.sheet;
        panel->count.x = panel->shot.x + 0x18;
        panel->count.y = panel->shot.y + 0x10;
        panel->count.sheet = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
        break;
    default:
        panel->shot.x = -0x10;
        panel->shot.y = -0x30;
        panel->item.x = 0;
        panel->item.y = -0x30;
        panel->shot.sheet = LoadPacked(shots_and_items_small_file, shots_and_items_small_file_end, 0xB08);
        panel->item.sheet = panel->shot.sheet;
        panel->line.x = panel->shot.x + 8;
        panel->line.y = panel->shot.y + 8;
        panel->line.color = 0;
        panel->line.text = panel->digits;
        panel->count.sheet = LoadPacked(shots_and_items_large_file, shots_and_items_large_file_end, 0x2608);
        panel->digits[1] = 0;
        break;
    }
    if (race->views < 3) {
        TaskRunStep(ItemPanelShowLarge);
    } else {
        TaskRunStep(ItemPanelShowSmall);
    }
    TaskSetEnd(ItemPanelEnd);
}

/*
 * @routine 8004C46C ItemPanelShowLarge
 * WHAT IT DOES: Shows what a rider holds, in the large boxes.
 * HOW: The count is drawn when there is one. A box whose thing is new gets a flash, and the rider's mark for that is cleared.
 * Entry: the panel. Exit: nothing.
 */
void ItemPanelShowLarge(ItemPanel *panel) {
    if (panel->rider->weapon_shots != 0) {
        panel->count.frame = panel->rider->weapon_shots;
        DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->count);
    }
    panel->shot.frame = panel->rider->weapon;
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->shot);
    if (panel->rider->just_given[0] & NEW_SHOT) {
        BoxFlashMake(panel->shot.x - 8, panel->shot.y - 8, 0, panel->who + 8, 0);
        panel->rider->just_given[0] &= ~NEW_SHOT;
    }
    panel->item.frame = panel->rider->item + 7;
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->item);
    if (panel->rider->just_given[0] & NEW_ITEM) {
        BoxFlashMake(panel->item.x - 8, panel->item.y - 8, 1, panel->who + 8, 0);
        panel->rider->just_given[0] &= ~NEW_ITEM;
    }
}

/*
 * @routine 8004C5A8 ItemPanelShowSmall
 * WHAT IT DOES: Shows what a rider holds, in the small boxes.
 * HOW: As ItemPanelShowLarge, with the count as a letter and small flashes.
 * Entry: the panel. Exit: nothing.
 */
void ItemPanelShowSmall(ItemPanel *panel) {
    if (panel->rider->weapon_shots != 0) {
        panel->digits[0] = panel->rider->weapon_shots + '0';
        DrawAdd(panel->who + 8, 0, SmallLettersDraw, &panel->line);
    }
    panel->shot.frame = panel->rider->weapon;
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->shot);
    if (panel->rider->just_given[0] & NEW_SHOT) {
        BoxFlashMake(panel->shot.x - 4, panel->shot.y - 4, 0, panel->who + 8, 1);
        panel->rider->just_given[0] &= ~NEW_SHOT;
    }
    panel->item.frame = panel->rider->item + 7;
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->item);
    if (panel->rider->just_given[0] & NEW_ITEM) {
        BoxFlashMake(panel->item.x - 4, panel->item.y - 4, 1, panel->who + 8, 1);
        panel->rider->just_given[0] &= ~NEW_ITEM;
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
    RaceScene *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    if (race->views == 1) {
        panel->sign.x = -0x88;
        panel->sign.y = -0x60;
        panel->sign.sheet = LoadPacked(lap_sign_large_file, lap_sign_large_file_end, 0x168);
        panel->sign.frame = 0;
        panel->lap.x = panel->sign.x + 0x1C;
        panel->lap.y = panel->sign.y;
        panel->lap.sheet = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
        panel->lap.shade = 1;
        panel->slash.x = panel->lap.x + 8;
        panel->slash.y = panel->sign.y;
        panel->slash.sheet = panel->sign.sheet;
        panel->slash.frame = 1;
        panel->laps.x = panel->slash.x + 8;
        panel->laps.y = panel->sign.y;
        panel->laps.sheet = panel->lap.sheet;
        panel->laps.frame = race->laps + 1;
        panel->laps.shade = 3;
    } else {
        panel->sign.y = -0x30;
        if (race->views == 2) {
            panel->sign.x = -0x18;
            panel->line.x = 0;
            panel->line.y = panel->sign.y;
        } else {
            if (panel->who >= 2) {
                panel->sign.x = 0x2C;
            } else {
                panel->sign.x = -0x44;
            }
            panel->line.x = panel->sign.x;
            panel->line.y = panel->sign.y + 8;
        }
        panel->sign.sheet = LoadPacked(lap_sign_small_file, lap_sign_small_file_end, 0x98);
        panel->sign.frame = 0;
        panel->lap.sheet = NULL;
        sprintf(panel->text, "%d\a/\004%d", 1, race->laps + 1);
        panel->line.color = 1;
        panel->line.text = panel->text;
    }
    TaskSetEnd(LapPanelEnd);
    if (race->views == 1) {
        TaskRunStep(LapPanelShowLarge);
    } else {
        TaskRunStep(LapPanelShowSmall);
    }
}

/*
 * @routine 8004C928 LapPanelShowLarge
 * WHAT IT DOES: Shows a rider's lap in the large panel.
 * HOW: Draws the sign, the lap, the stroke and the number of laps.
 * Entry: the panel. Exit: nothing.
 */
void LapPanelShowLarge(LapPanel *panel) {
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->sign);
    panel->lap.frame = panel->rider->lap + 1;
    DrawAdd(panel->who + 8, 0, SheetSpriteDrawPalette, &panel->lap);
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->slash);
    DrawAdd(panel->who + 8, 0, SheetSpriteDrawPalette, &panel->laps);
}

/*
 * @routine 8004C9E8 LapPanelShowSmall
 * WHAT IT DOES: Shows a rider's lap in the small panel.
 * HOW: Writes the lap over the line's first letter and draws the sign and the line.
 * Entry: the panel. Exit: nothing.
 */
void LapPanelShowSmall(LapPanel *panel) {
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->sign);
    panel->text[0] = panel->rider->lap + '1';
    DrawAdd(panel->who + 8, 0, SmallLettersDraw, &panel->line);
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
 * HOW: Sets the places for the number of views; the large panel writes with number pictures, the small one with small letters.
 * Entry: the panel, its who already set. Exit: nothing.
 */
void CoinPanelInit(CoinPanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    switch (race->views) {
    case 1:
    case 2:
        panel->x = 0x50;
        if (race->views == 1) {
            panel->y = 0x50;
        } else if (panel->who == 0) {
            panel->y = -0x30;
        } else {
            panel->y = 0x20;
        }
        panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
        panel->coin.x = panel->x + 0x28;
        panel->coin.y = panel->y;
        panel->coin.sheet = LoadPacked(coin_file, coin_file_end, 0x388);
        break;
    default:
        panel->line.x = 0x12;
        panel->line.y = 0x28;
        panel->letters = NULL;
        panel->line.color = 1;
        panel->coin.x = 0x28 + panel->line.x;
        panel->coin.y = panel->line.y;
        panel->line.text = panel->text;
        panel->coin.sheet = LoadPacked(coin_file, coin_file_end, 0x388);
        break;
    }
    panel->step = 0;
    TaskSetEnd(CoinPanelEnd);
    if (race->views < 3) {
        TaskRunStep(CoinPanelShowLarge);
    } else {
        TaskRunStep(CoinPanelShowSmall);
    }
}

/*
 * @routine 8004CBF0 CoinPanelShowLarge
 * WHAT IT DOES: Shows a rider's coins in the large panel, with a turning coin.
 * HOW: Another color stands for 100 or more, enough for an item box. The coin has six pictures, two frames each.
 * Entry: the panel. Exit: nothing.
 */
void CoinPanelShowLarge(CoinPanel *panel) {
    if (panel->rider->coins < 100) {
        sprintf(panel->text, "\001%5d", panel->rider->coins);
    } else {
        sprintf(panel->text, "\002%5d", panel->rider->coins);
    }
    MarkTextDraw(panel->text, panel->x, panel->y, 0xFF, panel->letters, panel->who + 8, 0);
    panel->step++;
    if (panel->step >= 12) {
        panel->step = 0;
    }
    panel->coin.frame = panel->step >> 1;
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, &panel->coin);
}

/*
 * @routine 8004CCC4 CoinPanelShowSmall
 * WHAT IT DOES: Shows a rider's coins in the small panel, with a turning coin.
 * HOW: As CoinPanelShowLarge, with small letters.
 * Entry: the panel. Exit: nothing.
 */
void CoinPanelShowSmall(CoinPanel *panel) {
    if (panel->rider->coins >= 100) {
        panel->line.color = 2;
    } else {
        panel->line.color = 1;
    }
    sprintf(panel->text, "%5d", panel->rider->coins);
    DrawAdd(panel->who + 8, 0, SmallLettersDraw, &panel->line);
    panel->step++;
    if (panel->step >= 12) {
        panel->step = 0;
    }
    panel->coin.frame = panel->step >> 1;
    DrawAdd(panel->who + 8, 0, SheetSpriteDrawHalf, &panel->coin);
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
