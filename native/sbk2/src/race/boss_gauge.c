/* The row of ten marks that shows how much the second rider, the boss of the
 * race, can still take. */
#include "panels.h"

TASK_FITS(BossGauge);

/*
 * @routine 8004E8BC BossGaugeInit
 * WHAT IT DOES: Starts the boss's gauge.
 * HOW: Reads the number from the second rider and gives all marks one sheet.
 * Entry: the gauge, its character already set. Exit: nothing.
 */
void BossGaugeInit(BossGauge *gauge) {
    Race *race;
    s32 i;

    race = SceneMemory();
    gauge->full = race->riders[1].boss_health;
    gauge->wait = 0;
    gauge->marks[0].sheet = TaskFileLoad(gauge->character);
    for (i = 0; i < 10; i++) {
        gauge->marks[i].sheet = gauge->marks[0].sheet;
        gauge->marks[i].frame = 0;
    }
    TaskSetEnd(BossGaugeEnd);
    TaskSetStep(BossGaugeRun);
}

/*
 * @routine 8004E940 BossGaugeRun
 * WHAT IT DOES: Draws the boss's gauge and brings it to the boss's number.
 * HOW: It falls by one a step, and grows by one every five steps. The marks go from right to left.
 * Entry: the gauge. Exit: nothing.
 */
void BossGaugeRun(BossGauge *gauge) {
    Race *race;
    s32 i;
    s32 x;

    race = SceneMemory();
    i = race->riders[1].boss_health - gauge->full;
    if (TickWhole() && i != 0) {
        if (i < 0) {
            gauge->full--;
            gauge->wait = 0;
        } else if (gauge->wait == 0) {
            gauge->full++;
            gauge->wait = 4;
        } else {
            gauge->wait--;
        }
    }
    x = 0x40;
    for (i = 0; i < 10; i++) {
        if (i >= gauge->full) {
            gauge->marks[i].frame = 2;
        } else {
            gauge->marks[i].frame = 0;
        }
        gauge->marks[i].x = x;
        gauge->marks[i].y = PanelY(0, PANEL_BOTTOM, 0x58);
        x -= 0x10;
        DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &gauge->marks[i]);
    }
}

/*
 * @routine 8004EA28 BossGaugeEnd
 * WHAT IT DOES: Ends the boss's gauge.
 * HOW: Gives the sheet back.
 * Entry: the gauge. Exit: nothing.
 */
void BossGaugeEnd(BossGauge *gauge) {
    gauge->marks[0].sheet = BlockFree(gauge->marks[0].sheet);
}
