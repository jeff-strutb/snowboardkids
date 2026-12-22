/* The row of ten marks that shows how much the second rider, the boss of the
 * race, can still take. */
#include "sbk2.h"

/* A picture on the screen. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 shade;
    /* 0xB */ u8 padB;
} Sprite; /* 0xC */

typedef struct {
    /* 0x00 */ Sprite marks[10];
    /* 0x78 */ s16 character; /* whose pictures */
    /* 0x7A */ s16 full;      /* how many marks are lit */
    /* 0x7C */ s16 wait;
} BossGauge;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
} RaceScene;

void SheetSpriteDraw();
void *TaskFileLoad(s32 character);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void BossGaugeRun(BossGauge *gauge);
void BossGaugeEnd(BossGauge *gauge);

/*
 * @routine 8004E8BC BossGaugeInit
 * WHAT IT DOES: Starts the boss's gauge.
 * HOW: Reads the number from the second rider and gives all marks one sheet.
 * Entry: the gauge, its character already set. Exit: nothing.
 */
void BossGaugeInit(BossGauge *gauge) {
    RaceScene *race;
    s32 i;

    race = SceneMemory();
    gauge->full = race->riders[1].hits_left;
    gauge->wait = 0;
    gauge->marks[0].sheet = TaskFileLoad(gauge->character);
    for (i = 0; i < 10; i++) {
        gauge->marks[i].sheet = gauge->marks[0].sheet;
        gauge->marks[i].frame = 0;
        gauge->marks[i].y = 0x58;
    }
    TaskSetEnd(BossGaugeEnd);
    TaskSetStep(BossGaugeRun);
}

/*
 * @routine 8004E940 BossGaugeRun
 * WHAT IT DOES: Draws the boss's gauge and brings it to the boss's number.
 * HOW: It falls by one a frame, and grows by one every five frames. The marks go from right to left.
 * Entry: the gauge. Exit: nothing.
 */
void BossGaugeRun(BossGauge *gauge) {
    RaceScene *race;
    s32 i;
    s32 x;

    race = SceneMemory();
    i = race->riders[1].hits_left - gauge->full;
    if (i != 0) {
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
        x -= 0x10;
        DrawAdd(8, 0, SheetSpriteDraw, &gauge->marks[i]);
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
