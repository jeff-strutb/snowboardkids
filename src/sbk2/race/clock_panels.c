/* The panels of the race against the clock: the time of day, which must not
 * come to half past eight, and the one item the rider holds. */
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
    /* 0x00 */ Sprite sign;
    /* 0x0C */ void *letters;
    /* 0x10 */ s32 time;
    /* 0x14 */ s16 blink;
} Clock;

typedef struct {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ void *letters;
    /* 0x10 */ s16 blink;
} GoalClock;

typedef struct {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ Player *rider;
    /* 0x10 */ s32 who;
} ItemBox;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x40];
    /* 0x54 */ s32 time;
    /* 0x58 */ u8 pad58[0x1E];
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[2];
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 pad7A[3];
    /* 0x7D */ u8 time_is_up;
    /* 0x7E */ u8 in_time;
} RaceScene;

/* the clock's time: nine to a second */
#define SECOND 9
#define MINUTE (60 * SECOND)
#define HOUR (60 * MINUTE)
#define START (8 * HOUR + 25 * MINUTE)
#define END (8 * HOUR + 30 * MINUTE)

enum { AT_THE_GOAL = 0x80000 };
enum { NEW_ITEM = 2 }; /* the rider has just been given one */

extern u8 shots_and_items_large_file[]; /* the shots' and items' file in the ROM */
extern u8 shots_and_items_large_file_end[];
extern u8 number_letters_file[]; /* the numbers' file in the ROM */
extern u8 number_letters_file_end[];

int sprintf(char *to, const char *format, ...);
void SheetSpriteDraw();
void MarkTextDraw(char *text, s16 x, s16 y, s16 shade, void *letters, s16 layer, s16 order);
void BoxFlashMake(s32 x, s32 y, s32 is_item, s32 layer, s32 small);
void *CourseThingsLoadLargeFile(void);
void SoundOnceFullEcho(s32 sound, s32 channel);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void RaceClockRun(Clock *clock);
void RaceClockEnd(Clock *clock);
void ItemBoxAloneShow(ItemBox *panel);
void ItemBoxAloneEnd(ItemBox *panel);
void GoalClockShow(GoalClock *clock);
void GoalClockEnd(GoalClock *clock);

/*
 * @routine 8004F424 RaceClockInit
 * WHAT IT DOES: Starts the clock.
 * HOW: Sets it to 25 past eight.
 * Entry: the clock. Exit: nothing.
 */
void RaceClockInit(Clock *clock) {
    clock->time = START;
    clock->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    clock->sign.sheet = CourseThingsLoadLargeFile();
    clock->sign.frame = 35;
    clock->sign.x = 0x68;
    clock->sign.y = 0x48;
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
    RaceScene *race;
    s32 hours;
    s32 minutes;

    race = SceneMemory();
    if (race->waiting == 0 && race->paused == 0 && !(race->riders->rider_flags & AT_THE_GOAL) && clock->time != END) {
        clock->time++;
        if (clock->time == END) {
            race->time_is_up = 1;
            SoundOnceFullEcho(0x46, 6);
        }
    }
    if ((race->riders->rider_flags & AT_THE_GOAL) && clock->time <= 0x4309E) {
        race->in_time = 1;
    }
    race->time = clock->time;
    hours = clock->time / HOUR;
    minutes = (clock->time - hours * HOUR) / MINUTE;
    clock->blink++;
    if (clock->blink == 40) {
        clock->blink = 0;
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
    DrawAdd(8, 0, SheetSpriteDraw, clock);
    MarkTextDraw(text, 0x68, 0x50, 0xFF, clock->letters, 8, 0);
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
void ItemBoxAloneInit(ItemBox *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->rider = &race->riders[panel->who];
    panel->sprite.x = -0x10;
    panel->sprite.y = -0x60;
    panel->sprite.sheet = LoadPacked(shots_and_items_large_file, shots_and_items_large_file_end, 0x2608);
    TaskRunStep(ItemBoxAloneShow);
    TaskSetEnd(ItemBoxAloneEnd);
}

/*
 * @routine 8004F760 ItemBoxAloneShow
 * WHAT IT DOES: Shows the item a rider holds.
 * HOW: A new one gets a flash, and the rider's mark for that is cleared.
 * Entry: the panel. Exit: nothing.
 */
void ItemBoxAloneShow(ItemBox *panel) {
    panel->sprite.frame = panel->rider->item + 7;
    DrawAdd(panel->who + 8, 0, SheetSpriteDraw, panel);
    if (panel->rider->just_given[0] & NEW_ITEM) {
        BoxFlashMake(panel->sprite.x - 8, panel->sprite.y - 8, 1, panel->who + 8, 0);
        panel->rider->just_given[0] &= ~NEW_ITEM;
    }
}

/*
 * @routine 8004F7F4 ItemBoxAloneEnd
 * WHAT IT DOES: Ends the box that shows the item a rider holds.
 * HOW: Gives the pictures back.
 * Entry: the panel. Exit: nothing.
 */
void ItemBoxAloneEnd(ItemBox *panel) {
    panel->sprite.sheet = BlockFree(panel->sprite.sheet);
}

/*
 * @routine 8004F820 GoalClockInit
 * WHAT IT DOES: Starts the clock that shows when the rider came to the goal.
 * HOW: Loads its picture and the numbers.
 * Entry: the clock. Exit: nothing.
 */
void GoalClockInit(GoalClock *clock) {
    clock->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    clock->sign.sheet = CourseThingsLoadLargeFile();
    clock->sign.frame = 35;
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
    RaceScene *race;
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
    clock->blink++;
    if (clock->blink == 40) {
        clock->blink = 0;
    }
    if (clock->blink < 20) {
        sprintf(text, "\003%d:%2.2d %2.2d", hours, minutes, seconds);
    } else {
        sprintf(text, "\003%d %2.2d %2.2d", hours, minutes, seconds);
    }
    DrawAdd(8, 0, SheetSpriteDraw, clock);
    MarkTextDraw(text, -0x54, -0x28, 0xFF, clock->letters, 8, 0);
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
