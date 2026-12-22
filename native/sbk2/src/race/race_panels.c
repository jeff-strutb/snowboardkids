/* Which panels stand on the screen in each kind of race. */
#include "panels.h"

/* Puts up one of the panels that stand by a view; its who is the view's number. */
static void PlacePanelMake(s32 who) {
    PlacePanel *place;

    place = TaskStart(PlacePanelInit, 0, 1, 0xE6);
    if (place != NULL) {
        place->who = who;
    }
}

static void ItemPanelMake(s32 who) {
    ItemPanel *items;

    items = TaskStart(ItemPanelInit, 0, 1, 0xE6);
    if (items != NULL) {
        items->who = who;
    }
}

static void LapPanelMake(s32 who) {
    LapPanel *lap;

    lap = TaskStart(LapPanelInit, 0, 1, 0xE6);
    if (lap != NULL) {
        lap->who = who;
    }
}

static void CoinPanelMake(s32 who) {
    CoinPanel *coins;

    coins = TaskStart(CoinPanelInit, 0, 1, 0xE6);
    if (coins != NULL) {
        coins->who = who;
    }
}

static void BossGaugeMake(s32 character) {
    BossGauge *gauge;

    gauge = TaskStart(BossGaugeInit, 0, 1, 0xE6);
    if (gauge != NULL) {
        gauge->character = character;
    }
}

/*
 * @routine 8005011C RacePanelsMake
 * WHAT IT DOES: Puts up the panels a race needs.
 * HOW: Goes through the views. A plain race has the place, the things held, the lap, the coins and the bar; the first boss's goes
 *   without coins; the other two have a boss's gauge and no place. The three games have panels of their own, the intro has none.
 * Entry: nothing. Exit: nothing.
 */
void RacePanelsMake(void) {
    Race *race;
    GoodsPanel *item;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->human_count; i++) {
        switch (race->mode) {
        case MODE_RACE:
        case MODE_VERSUS:
        case MODE_LESSON:
        case MODE_DEMO:
            PlacePanelMake(i);
            ItemPanelMake(i);
            LapPanelMake(i);
            CoinPanelMake(i);
            TaskStart(ProgressBarInit, 0, 1, 0xE6);
            break;
        case MODE_BOSS_7:
            PlacePanelMake(i);
            ItemPanelMake(i);
            LapPanelMake(i);
            TaskStart(ProgressBarInit, 0, 1, 0xE6);
            break;
        case MODE_BOSS_3:
            ItemPanelMake(i);
            LapPanelMake(i);
            BossGaugeMake(10);
            TaskStart(ProgressBarInit, 0, 1, 0xE6);
            break;
        case MODE_BOSS_11:
            ItemPanelMake(i);
            LapPanelMake(i);
            BossGaugeMake(11);
            TaskStart(ProgressBarInit, 0, 1, 0xE6);
            break;
        case MODE_COINS:
            TaskStart(RaceClockInit, 0, 1, 0xF0);
            item = TaskStart(ItemBoxAloneInit, 0, 1, 0xE6);
            if (item != NULL) {
                item->who = i;
            }
            TaskStart(CornerSignInit, 0, 1, 0xF0);
            break;
        case MODE_SHOTS:
            ShotCountMake(race->riders);
            HitCountMake(0);
            TaskStart(TimeLeftInit, 0, 1, 0xF0);
            TaskStart(CornerSignInit, 0, 1, 0xF0);
            break;
        case MODE_TRICKS:
            TrickPointsMake(0);
            TaskStart(CornerSignInit, 0, 1, 0xF0);
            TaskStart(TimeLeftInit, 0, 1, 0xF0);
            break;
        }
    }
}
