/* Which panels stand on the screen in each kind of race. */
#include "sbk2.h"

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x4B];
    /* 0x5F */ u8 views;
    /* 0x60 */ u8 pad60[0x1A];
    /* 0x7A */ u8 mode;
} RaceScene;

/* Of each panel only the field that says whose it is. */
typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ s32 who;
} PlacePanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x38];
    /* 0x38 */ s32 who;
} ItemPanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x48];
    /* 0x48 */ s32 who;
} LapPanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x2C];
    /* 0x2C */ s16 who;
} CoinPanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x78];
    /* 0x78 */ s16 character;
} BossGauge;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ s32 who;
} ItemBox;

void PlacePanelInit();
void ItemPanelInit();
void LapPanelInit();
void CoinPanelInit();
void ProgressBarInit();
void BossGaugeInit();
void ShotCountMake(Player *rider);
void HitCountMake(s16 at_goal);
void TimeLeftInit();
void RaceClockInit();
void ItemBoxAloneInit();
void TrickPointsMake(s16 at_goal);
void CornerSignInit();
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);

/*
 * @routine 8005011C RacePanelsMake
 * WHAT IT DOES: Puts up the panels a race needs.
 * HOW: Goes through the views. A plain race has the place, the things held, the lap, the coins and the bar; race 1 goes without coins; races 2 and 3 have a boss's gauge and no place; 4 is against the clock, 5 is shooting and 6 is tricks. Race 7 has none.
 * Entry: nothing. Exit: nothing.
 */
void RacePanelsMake(void) {
    RaceScene *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->views; i++) {
        switch (race->mode) {
        case 0:
        case 8:
        case 9:
        case 10: {
            PlacePanel *place;
            ItemPanel *items;
            LapPanel *lap;
            CoinPanel *coins;

            place = TaskStart(PlacePanelInit, 0, 1, 0xE6);
            if (place != NULL) {
                place->who = i;
            }
            items = TaskStart(ItemPanelInit, 0, 1, 0xE6);
            if (items != NULL) {
                items->who = i;
            }
            lap = TaskStart(LapPanelInit, 0, 1, 0xE6);
            if (lap != NULL) {
                lap->who = i;
            }
            coins = TaskStart(CoinPanelInit, 0, 1, 0xE6);
            if (coins != NULL) {
                coins->who = i;
            }
            TaskStart(ProgressBarInit, 0, 1, 0xE6);
            break;
        }
        case 1: {
            PlacePanel *place;
            ItemPanel *items;
            LapPanel *lap;

            place = TaskStart(PlacePanelInit, 0, 1, 0xE6);
            if (place != NULL) {
                place->who = i;
            }
            items = TaskStart(ItemPanelInit, 0, 1, 0xE6);
            if (items != NULL) {
                items->who = i;
            }
            lap = TaskStart(LapPanelInit, 0, 1, 0xE6);
            if (lap != NULL) {
                lap->who = i;
            }
            TaskStart(ProgressBarInit, 0, 1, 0xE6);
            break;
        }
        case 2: {
            ItemPanel *items;
            LapPanel *lap;
            BossGauge *gauge;

            items = TaskStart(ItemPanelInit, 0, 1, 0xE6);
            if (items != NULL) {
                items->who = i;
            }
            lap = TaskStart(LapPanelInit, 0, 1, 0xE6);
            if (lap != NULL) {
                lap->who = i;
            }
            gauge = TaskStart(BossGaugeInit, 0, 1, 0xE6);
            if (gauge != NULL) {
                gauge->character = 10;
            }
            TaskStart(ProgressBarInit, 0, 1, 0xE6);
            break;
        }
        case 3: {
            ItemPanel *items;
            LapPanel *lap;
            BossGauge *gauge;

            items = TaskStart(ItemPanelInit, 0, 1, 0xE6);
            if (items != NULL) {
                items->who = i;
            }
            lap = TaskStart(LapPanelInit, 0, 1, 0xE6);
            if (lap != NULL) {
                lap->who = i;
            }
            gauge = TaskStart(BossGaugeInit, 0, 1, 0xE6);
            if (gauge != NULL) {
                gauge->character = 11;
            }
            TaskStart(ProgressBarInit, 0, 1, 0xE6);
            break;
        }
        case 4: {
            ItemBox *item;

            TaskStart(RaceClockInit, 0, 1, 0xF0);
            item = TaskStart(ItemBoxAloneInit, 0, 1, 0xE6);
            if (item != NULL) {
                item->who = i;
            }
            TaskStart(CornerSignInit, 0, 1, 0xF0);
            break;
        }
        case 5:
            ShotCountMake(race->riders);
            HitCountMake(0);
            TaskStart(TimeLeftInit, 0, 1, 0xF0);
            TaskStart(CornerSignInit, 0, 1, 0xF0);
            break;
        case 6:
            TrickPointsMake(0);
            TaskStart(CornerSignInit, 0, 1, 0xF0);
            TaskStart(TimeLeftInit, 0, 1, 0xF0);
            break;
        case 7:
            break;
        }
    }
}
