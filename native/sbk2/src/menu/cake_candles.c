/* The flames on the cake. The cake's own task makes one task for each candle;
 * a flame is a sprite that stays at its place on the cake as the cake turns. */
#include "sbk2.h"

#define CANDLES 12
#define FLAME_SHEET 5
#define FLAME_HEIGHT 0x16147A   /* above the cake's middle */
#define FLAME_SIZE 0x4000
#define FLAME_ALPHA 0xAA

typedef struct Candle {
    /* 0x00 */ Actor *figure;
    /* 0x04 */ WorldSprite sprite;
    /* 0x50 */ s32 number;
    /* 0x54 */ s16 wait;        /* steps until it is lit */
    /* 0x56 */ s8 lit;
} Candle;
TASK_FITS(Candle);

typedef struct CandlePlace {
    s32 z;
    s32 x;
} CandlePlace;

extern CandlePlace candle_places[CANDLES];
extern s32 candle_count;

/*
 * @routine 80007070 CakeCandlesStart
 * WHAT IT DOES: Starts the flames of the cake.
 * HOW: Loads the flame's sheet, so that it stays, and makes a task for each candle.
 * Entry: the task's work. Exit: nothing.
 */
void CakeCandlesStart(Candle *work) {
    s32 i;
    Candle *candle;

    SpriteOpen(&work->sprite, FLAME_SHEET);
    for (i = 0; i < CANDLES; i++) {
        candle = TaskStart(CandleFlameStart, 0, 0, 0);
        if (candle != NULL) {
            candle->figure = work->figure;
            candle->number = i;
        }
    }
    TaskSetEnd(CakeCandlesEnd);
    TaskSetStep(CakeCandlesWait);
}

/*
 * @routine 80007100 CakeCandlesWait
 * WHAT IT DOES: Waits until the cake is gone.
 * HOW: Ends the task when the figure has ended.
 * Entry: the task's work. Exit: nothing.
 */
void CakeCandlesWait(Candle *work) {
    if (work->figure->ended == 1) {
        TaskEnd();
    }
}

/*
 * @routine 80007130 CakeCandlesEnd
 * WHAT IT DOES: Gives back the flame's sheet when the cake's task ends.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void CakeCandlesEnd(Candle *work) {
    SpriteClose(&work->sprite);
}

/*
 * @routine 8000714C CandleFlameStart
 * WHAT IT DOES: Starts one flame.
 * HOW: Sets its animation; it is lit after a wait of 0 to 14 steps, by chance.
 * Entry: the task's work. Exit: nothing.
 */
void CandleFlameStart(Candle *work) {
    SpriteOpen(&work->sprite, FLAME_SHEET);
    SpritePlay(&work->sprite, 0x10000, 0, -1);
    work->lit = 0;
    work->wait = RandomNext() % 15;
    TaskSetEnd(CandleFlameEnd);
    TaskSetStep(CandleFlameBurn);
}

/*
 * @routine 800071E4 CandleFlameBurn
 * WHAT IT DOES: Waits, then burns: draws one flame on the cake.
 * HOW: Turns the candle's place on the cake as the cake stands and adds the cake's own.
 * Entry: the task's work. Exit: nothing.
 */
void CandleFlameBurn(Candle *work) {
    Vec3i place;
    Vec3i turned;
    s32 x;
    s32 y;
    s32 z;

    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    if (work->lit == 0) {
        if (TickLast()) {
            if (work->wait == 0) {
                work->lit = 1;
            } else {
                work->wait--;
            }
        }
    } else if (work->number < candle_count) {
        place.x = candle_places[work->number].x;
        place.y = FLAME_HEIGHT;
        place.z = candle_places[work->number].z;
        PointTurn(&place, &work->figure->at, &turned);
        x = work->figure->at.t.x + turned.x;
        y = work->figure->at.t.y + turned.y;
        z = work->figure->at.t.z + turned.z;
        if (TickWhole()) {
            SpriteAdvance(&work->sprite, 0x10000);
        }
        if (work->figure->visible != 0 && work->figure->shown != 0) {
            SpriteDrawFaded(&work->sprite, work->figure->view->number, x, y, z, FLAME_SIZE, FLAME_SIZE, 0, 0, FLAME_ALPHA);
        }
    }
}

/*
 * @routine 80007360 CandleFlameEnd
 * WHAT IT DOES: Gives back one flame's sheet when it ends.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void CandleFlameEnd(Candle *work) {
    SpriteClose(&work->sprite);
}
