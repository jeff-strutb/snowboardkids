/* The panels of the race against the clock: the time of day, which must not
 * come to half past eight, and the one item the rider holds. */
#include "panels.h"

typedef struct Clock {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ const SpriteSheet *letters;
    /* 0x10 */ s32 time;
    /* 0x14 */ s16 blink;
} Clock;

typedef struct GoalClock {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ const SpriteSheet *letters;
    /* 0x10 */ s16 blink;
} GoalClock;
TASK_FITS(Clock);
TASK_FITS(GoalClock);
TASK_FITS(GoodsPanel);

/* the clock's time: nine to a second of its own, which runs faster than ours */
#define SECOND 9
#define MINUTE (60 * SECOND)
#define HOUR (60 * MINUTE)
#define START (8 * HOUR + 25 * MINUTE)
#define END (8 * HOUR + 30 * MINUTE)

/*
 * @routine 8004F424 RaceClockInit
 * WHAT IT DOES: Starts the clock.
 * HOW: Sets it to 25 past eight.
 * Entry: the clock. Exit: nothing.
 */
void RaceClockInit(Clock *clock) {
    clock->time = START;
    clock->letters = LoadPacked(FILE_NUMBER_LETTERS);
    clock->sign.sheet = CourseThingsLoadLargeFile();
    clock->sign.frame = PICTURE_CLOCK;
    clock->blink = 0;
    TaskSetEnd(RaceClockEnd);
    TaskSetStep(RaceClockRun);
}

/*
 * @routine 8004F4A8 RaceClockRun
 * WHAT IT DOES: Runs the clock and shows it.
 * HOW: It stands still while the race is paused or the rider is over the goal. At half past eight the time is up; a rider at the goal before then, and by 0x4309E, has won. The colon blinks, and from 0x431AC on the color is another. The scene keeps the time for the clock at the goal.
 * Entry: the clock. Exit: nothing.
 */
void RaceClockRun(Clock *clock) {
    char text[16];
    Race *race;
    s32 hours;
    s32 minutes;

    race = SceneMemory();
    if (TickWhole() && race->waiting == 0 && race->paused == 0 && !(race->riders->rider_flags & REACHED_GOAL) && clock->time != END) {
        clock->time++;
        if (clock->time == END) {
            race->lost = 1;
            SoundOnceFullEcho(0x46, 6);
        }
    }
    if ((race->riders->rider_flags & REACHED_GOAL) && clock->time <= 0x4309E) {
        race->in_time = 1;
    }
    race->time = clock->time;
    hours = clock->time / HOUR;
    minutes = (clock->time - hours * HOUR) / MINUTE;
    if (TickWhole()) {
        clock->blink++;
        if (clock->blink == 40) {
            clock->blink = 0;
        }
    }
    if (clock->time > 0x431AB) {
        if (clock->blink < 20) {
            sprintf(text, "\001%d:%2.2d", hours, minutes);
        } else {
            sprintf(text, "\001%d %2.2d", hours, minutes);
        }
    } else {
        if (clock->blink < 20) {
            sprintf(text, "\003%d:%2.2d", hours, minutes);
        } else {
            sprintf(text, "\003%d %2.2d", hours, minutes);
        }
    }
    clock->sign.x = PanelX(0, PANEL_RIGHT, 0x68);
    clock->sign.y = PanelY(0, PANEL_BOTTOM, 0x48);
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &clock->sign);
    MarkTextDraw(text, clock->sign.x, clock->sign.y + 8, 0xFF, clock->letters, VIEW_PANELS, 0);
}

/*
 * @routine 8004F69C RaceClockEnd
 * WHAT IT DOES: Ends the clock.
 * HOW: Gives its picture and the numbers back.
 * Entry: the clock. Exit: nothing.
 */
void RaceClockEnd(Clock *clock) {
    clock->sign.sheet = BlockFree(clock->sign.sheet);
    clock->letters = BlockFree(clock->letters);
}

/*
 * @routine 8004F6D4 ItemBoxAloneInit
 * WHAT IT DOES: Starts the box that shows the item a rider holds, alone.
 * HOW: Finds the rider and loads the pictures.
 * Entry: the panel, its who already set. Exit: nothing.
 */
void ItemBoxAloneInit(GoodsPanel *panel) {
    Race *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    panel->sprite.sheet = LoadPacked(FILE_ITEM_PICTURES_LARGE);
    TaskRunStep(ItemBoxAloneShow);
    TaskSetEnd(ItemBoxAloneEnd);
}

/*
 * @routine 8004F760 ItemBoxAloneShow
 * WHAT IT DOES: Shows the item a rider holds.
 * HOW: A new one gets a flash, and the rider's mark for that is cleared.
 * Entry: the panel. Exit: nothing.
 */
void ItemBoxAloneShow(GoodsPanel *panel) {
    panel->sprite.x = -0x10;
    panel->sprite.y = PanelY(panel->who, PANEL_TOP, -0x60);
    panel->sprite.frame = panel->rider->item + 7;
    DrawAdd(panel->who + VIEW_PANELS, 0, SheetSpriteDraw, &panel->sprite);
    if (panel->rider->goods_new & GOODS_NEW_ITEM) {
        BoxFlashMake(panel->sprite.x - 8, panel->sprite.y - 8, 1, panel->who + VIEW_PANELS, 0);
        panel->rider->goods_new &= ~GOODS_NEW_ITEM;
    }
}

/*
 * @routine 8004F7F4 ItemBoxAloneEnd
 * WHAT IT DOES: Ends the box that shows the item a rider holds.
 * HOW: Gives the pictures back.
 * Entry: the panel. Exit: nothing.
 */
void ItemBoxAloneEnd(GoodsPanel *panel) {
    panel->sprite.sheet = BlockFree(panel->sprite.sheet);
}

/*
 * @routine 8004F820 GoalClockInit
 * WHAT IT DOES: Starts the clock that shows when the rider came to the goal.
 * HOW: Loads its picture and the numbers.
 * Entry: the clock. Exit: nothing.
 */
void GoalClockInit(GoalClock *clock) {
    clock->letters = LoadPacked(FILE_NUMBER_LETTERS);
    clock->sign.sheet = CourseThingsLoadLargeFile();
    clock->sign.frame = PICTURE_CLOCK;
    clock->sign.x = -0x4C;
    clock->sign.y = -0x30;
    clock->blink = 0;
    TaskSetEnd(GoalClockEnd);
    TaskSetStep(GoalClockShow);
}

/*
 * @routine 8004F898 GoalClockShow
 * WHAT IT DOES: Shows the time at the goal in hours, minutes and seconds.
 * HOW: The scene has kept it; the colon blinks.
 * Entry: the clock. Exit: nothing.
 */
void GoalClockShow(GoalClock *clock) {
    char text[16];
    Race *race;
    s32 hours;
    s32 minutes;
    s32 seconds;
    s32 rest;

    race = SceneMemory();
    hours = race->time / HOUR;
    rest = race->time - hours * HOUR;
    minutes = rest / MINUTE;
    rest -= minutes * MINUTE;
    seconds = rest / SECOND;
    if (TickWhole()) {
        clock->blink++;
        if (clock->blink == 40) {
            clock->blink = 0;
        }
    }
    if (clock->blink < 20) {
        sprintf(text, "\003%d:%2.2d %2.2d", hours, minutes, seconds);
    } else {
        sprintf(text, "\003%d %2.2d %2.2d", hours, minutes, seconds);
    }
    DrawAdd(VIEW_PANELS, 0, SheetSpriteDraw, &clock->sign);
    MarkTextDraw(text, -0x54, -0x28, 0xFF, clock->letters, VIEW_PANELS, 0);
}

/*
 * @routine 8004F9E8 GoalClockEnd
 * WHAT IT DOES: Ends the clock at the goal.
 * HOW: Gives its picture and the numbers back.
 * Entry: the clock. Exit: nothing.
 */
void GoalClockEnd(GoalClock *clock) {
    clock->sign.sheet = BlockFree(clock->sign.sheet);
    clock->letters = BlockFree(clock->letters);
}
