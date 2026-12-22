/* The end of the course where a rider picks up speed fans: the time against the
 * target, the prizes for it and for the fans, and the course's five best
 * times. The prizes run into the player's money. */
#include "sbk.h"
#include "save.h"

typedef struct FanScreen {
    OBJECT_HEAD(FanScreen);    /* arg: the new record's place, 5 or more none */
    RaceTime fast;                 /* 0x18: how much faster than the target */
    s16 fade;                  /* 0x1C: 0 clear, 0xFF solid */
    s16 timer;                 /* 0x1E */
    s16 lines;                 /* 0x20: how many of the sums are shown, less one */
    s16 time_prize;            /* 0x22: these four are what is left to pay */
    s16 perfect_prize;         /* 0x24 */
    s16 complete_prize;        /* 0x26 */
    s16 fan_prize;             /* 0x28 */
    s16 perfect;               /* 0x2A: every fan was picked up */
} FanScreen;

#define A_BUTTON 0x8000
#define SOLID 0xFF               /* a fade that has ended */
#ifndef G_RM_XLU_SURF
#endif
#define MONEY riders[0].money /* the first rider's, in G */
#define MONEY_LIMIT 1000000
/* the first rider's */
#define FANS riders[0].fans_taken
#define FANS_IN_ALL riders[0].fans_in_all

extern s16 loaded_blocks[];         /* handles of the loaded files; 0x1F the panel pictures */
extern s16 course;           /* the course */
extern u8 time_up;            /* the time ran out */
extern s32 buttons_pressed[];         /* buttons newly down, a word for each pad */
extern s32 scene_signal;           /* the race's flags; 0x10 ends the results */
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *front_text_list;         /* draw list: text */
extern void *front_draw_list;         /* draw list: pictures */
extern s16 frames_built;           /* counts frames */
extern Gfx flat_dl[];         /* back to the usual colours after a fade */
extern RaceTime clock_up;          /* the clock that counts up */
extern RaceTime speed_game_targets[];         /* the target times, by course */

int sprintf(char *out, const char *format, ...);
void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *sheet, u16 image);
void SmallLettersWrite(s16 x, s16 y, char *text, u16 colour);
void DrawQueueAdd();
void ObjectSetUpdate();
s32 SoundPlay(s16 sound, s16 a1);
s32 TimeCompare(RaceTime *time, RaceTime *target, RaceTime *left);
void LapScreenDrawTime(RaceTime *time, s32 x, s32 y, s32 colour);

/*
 * @routine 8005B8E8 FanScreenDrawTime
 * WHAT IT DOES: Draws the time just ridden.
 * HOW: Through the fade while the screen fades in.
 * Entry: the object. Exit: nothing.
 */
void FanScreenDrawTime(FanScreen *o) {
    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    LapScreenDrawTime(&clock_up, -0x68, -0x37, 0xC);
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005B9F8 FanScreenDrawSums
 * WHAT IT DOES: Draws the prizes still to be paid out and the money, as far as they
 *   are shown yet.
 * HOW: One under the other; without a perfect prize its line closes up.
 * Entry: the object. Exit: nothing.
 */
void FanScreenDrawSums(FanScreen *o) {
    s32 x;
    s32 y;
    s32 i;
    s32 unused;
    char text[32];

    y = -0x47;
    if (o->lines >= 0) {
        x = 0x20;
        sprintf(text, "%5d", o->time_prize);
        i = 0;
        while (1) {
            if (text[i] == 0) {
                break;
            }
            if (text[i] != ' ') {
                SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5);
            }
            x += 8;
            i++;
        }
        SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), 0x37);
        y += 0x20;
    }
    if (o->lines > 0) {
        x = 0x20;
        sprintf(text, "%5d", o->fan_prize);
        i = 0;
        while (1) {
            if (text[i] == 0) {
                break;
            }
            if (text[i] != ' ') {
                SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5);
            }
            x += 8;
            i++;
        }
        SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), 0x37);
        y += 0x20;
    }
    if (o->lines >= 2 && o->perfect != 0) {
        x = 0x20;
        sprintf(text, "%5d", o->perfect_prize);
        i = 0;
        while (1) {
            if (text[i] == 0) {
                break;
            }
            if (text[i] != ' ') {
                SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5);
            }
            x += 8;
            i++;
        }
        SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), 0x37);
        y += 0x20;
    }
    if (o->lines >= 3) {
        x = 0x20;
        sprintf(text, "%5d", o->complete_prize);
        i = 0;
        while (1) {
            if (text[i] == 0) {
                break;
            }
            if (text[i] != ' ') {
                SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5);
            }
            x += 8;
            i++;
        }
        SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), 0x37);
        y += 0x20;
    }
    if (o->lines >= 4) {
        x = 0x18;
        sprintf(text, "%6d", MONEY);
        i = 0;
        while (1) {
            if (text[i] == 0) {
                break;
            }
            if (text[i] != ' ') {
                SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5);
            }
            x += 8;
            i++;
        }
        SpriteDraw(x, y, MemoryAddress(loaded_blocks[0x1F]), 0x37);
    }
}

/*
 * @routine 8005BE68 FanScreenDrawBest
 * WHAT IT DOES: Draws the course's five best times with rider and board.
 * HOW: The new one, if it is among them, blinks in a colour of its own; the first
 *   three have another than the rest.
 * Entry: the object. Exit: nothing.
 */
void FanScreenDrawBest(FanScreen *o) {
    s32 y;
    s32 i;
    s32 colour;

    y = -0x50;
    for (i = 0; i < 5; i++) {
        SpriteDraw(-8, y, MemoryAddress(loaded_blocks[0x1F]), i + 0x77);
        if (i == o->arg && (frames_built & 1)) {
            colour = 0x10;
        } else if (i < 3) {
            colour = 0xC;
        } else {
            colour = 0xD;
        }
        LapScreenDrawTime(&save_records[0].speed_times[course][i], 0x10, y, colour);
        SpriteDraw(0x58, y, MemoryAddress(loaded_blocks[0x1F]), (save_records[0].speed_riders[course][i] & 7) + 0x51);
        SpriteDraw(0x6C, y, MemoryAddress(loaded_blocks[0x1F]), (save_records[0].speed_riders[course][i] >> 3) + 0x7C);
        y += 0x20;
    }
}

/*
 * @routine 8005C03C FanScreenDrawTimeHeading
 * WHAT IT DOES: Draws the heading of the time.
 * HOW: Through the fade while the screen fades in.
 * Entry: the object. Exit: nothing.
 */
void FanScreenDrawTimeHeading(FanScreen *o) {
    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    SmallLettersWrite(-0x70, -0x40, "-Lap Time-", 5);
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005C14C FanScreenDrawHeadings
 * WHAT IT DOES: Draws the target, how much faster the lap was, and the headings of
 *   the sums.
 * HOW: When the time ran out "Time Out" stands in place of the first two. Without
 *   a perfect prize its line closes up.
 * Entry: the object. Exit: nothing.
 */
void FanScreenDrawHeadings(FanScreen *o) {
    s32 y;
    char text[32];

    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    if (time_up == 0) {
        SmallLettersWrite(-0x68, -0x1F, "-Target-", 7);
        sprintf(text, "%2.2d'%2.2d\"%2.2d", speed_game_targets[course].minutes, speed_game_targets[course].seconds, speed_game_targets[course].fraction >> 8);
        SmallLettersWrite(-0x68, -0x16, text, 7);
        SmallLettersWrite(-0x68, -8, " -Fast-", 7);
        sprintf(text, "-%2.2d'%2.2d\"%2.2d", o->fast.minutes, o->fast.seconds, o->fast.fraction >> 8);
        SmallLettersWrite(-0x6C, 1, text, 7);
    } else {
        SmallLettersWrite(-0x68, -0x24, "Time Out", 4);
    }
    y = -0x50;
    SmallLettersWrite(-8, y, "  -Time Prize-", 5);
    y += 0x20;
    SmallLettersWrite(-0xC, y, " -Speed Fan Get-", 5);
    y += 0x20;
    if (o->perfect != 0) {
        SmallLettersWrite(-0xC, y, "  -Perfect Get-", 5);
        y += 0x20;
    }
    SmallLettersWrite(-8, y, "-Complete Bonus-", 5);
    y += 0x20;
    SmallLettersWrite(-0xC, y, "  -Total Money-", 5);
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005C3E4 FanScreenBestEnd
 * WHAT IT DOES: Shows the five best until the race is taken down.
 * HOW: Only draws.
 * Entry: the object. Exit: nothing.
 */
void FanScreenBestEnd(FanScreen *o) {
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawBest, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
}

/*
 * @routine 8005C448 FanScreenBestAwaitButton
 * WHAT IT DOES: Shows the five best until the player presses A.
 * HOW: Then sets the flag that ends the results.
 * Entry: the object. Exit: nothing.
 */
void FanScreenBestAwaitButton(FanScreen *o) {
    if (buttons_pressed[0] & A_BUTTON) {
        SoundPlay(0x18, 0x32);
        scene_signal |= 0x10;
        ObjectSetUpdate(o, FanScreenBestEnd);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawBest, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
}

/*
 * @routine 8005C4EC FanScreenSumsEnd
 * WHAT IT DOES: Shows the sums until the race is taken down.
 * HOW: Only draws.
 * Entry: the object. Exit: nothing.
 */
void FanScreenSumsEnd(FanScreen *o) {
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005C568 FanScreenSumsAwaitButton
 * WHAT IT DOES: Shows the finished sums until the player presses A.
 * HOW: With a new record the five best come next, and end the results; without one
 *   the results end here.
 * Entry: the object. Exit: nothing.
 */
void FanScreenSumsAwaitButton(FanScreen *o) {
    if (buttons_pressed[0] & A_BUTTON) {
        SoundPlay(0x18, 0x32);
        if (o->arg < 5) {
            ObjectSetUpdate(o, FanScreenBestAwaitButton);
        } else {
            scene_signal |= 0x10;
            ObjectSetUpdate(o, FanScreenSumsEnd);
        }
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005C64C FanScreenPay
 * WHAT IT DOES: Pays the prizes out into the player's money.
 * HOW: 8 of each a frame, or all at once while A is down. The money stops at
 *   999999. A sound every third frame, another at the end.
 * Entry: the object. Exit: nothing.
 */
void FanScreenPay(FanScreen *o) {
    s32 amount;

    if (o->timer == 0) {
        o->timer = 2;
        SoundPlay(0x1A, 0x32);
    } else {
        o->timer--;
    }
    amount = o->time_prize;
    if (o->time_prize >= 8 && !(buttons_pressed[0] & A_BUTTON)) {
        amount = 8;
    }
    MONEY += amount;
    o->time_prize -= amount;
    amount = o->fan_prize;
    if (o->fan_prize >= 8 && !(buttons_pressed[0] & A_BUTTON)) {
        amount = 8;
    }
    MONEY += amount;
    o->fan_prize -= amount;
    amount = o->perfect_prize;
    if (o->perfect_prize >= 8 && !(buttons_pressed[0] & A_BUTTON)) {
        amount = 8;
    }
    MONEY += amount;
    o->perfect_prize -= amount;
    amount = o->complete_prize;
    if (o->complete_prize >= 8 && !(buttons_pressed[0] & A_BUTTON)) {
        amount = 8;
    }
    MONEY += amount;
    o->complete_prize -= amount;
    if (MONEY >= MONEY_LIMIT) {
        MONEY = MONEY_LIMIT - 1;
    }
    if (o->fan_prize == 0 && o->time_prize == 0 && o->perfect_prize == 0 && o->complete_prize == 0) {
        SoundPlay(2, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, FanScreenSumsAwaitButton);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005C89C FanScreenShowAll
 * WHAT IT DOES: Shows all sums a little longer before they are paid out.
 * HOW: Waits for the timer, then the next step.
 * Entry: the object. Exit: nothing.
 */
void FanScreenShowAll(FanScreen *o) {
    o->lines = 4;
    o->timer--;
    if (o->timer == 0) {
        ObjectSetUpdate(o, FanScreenPay);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005C944 FanScreenShowMoney
 * WHAT IT DOES: Shows all sums, the money among them.
 * HOW: Waits for the timer, then the next step.
 * Entry: the object. Exit: nothing.
 */
void FanScreenShowMoney(FanScreen *o) {
    o->lines = 4;
    o->timer--;
    if (o->timer == 0) {
        o->timer = 10;
        ObjectSetUpdate(o, FanScreenShowAll);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005C9F4 FanScreenShowComplete
 * WHAT IT DOES: Shows the prizes down to the one for finishing.
 * HOW: Waits for the timer, then a sound and the next one.
 * Entry: the object. Exit: nothing.
 */
void FanScreenShowComplete(FanScreen *o) {
    o->lines = 3;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, FanScreenShowMoney);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005CAB4 FanScreenShowPerfect
 * WHAT IT DOES: Shows the prizes down to the perfect one.
 * HOW: Waits for the timer, then a sound and the next one.
 * Entry: the object. Exit: nothing.
 */
void FanScreenShowPerfect(FanScreen *o) {
    o->lines = 2;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, FanScreenShowComplete);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005CB74 FanScreenShowFanPrize
 * WHAT IT DOES: Shows the prizes for time and fans.
 * HOW: Waits for the timer, then a sound and the next one; the perfect prize is
 *   passed over when it was not won.
 * Entry: the object. Exit: nothing.
 */
void FanScreenShowFanPrize(FanScreen *o) {
    o->lines = 1;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        if (o->perfect != 0) {
            ObjectSetUpdate(o, FanScreenShowPerfect);
        } else {
            ObjectSetUpdate(o, FanScreenShowComplete);
        }
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005CC54 FanScreenShowTimePrize
 * WHAT IT DOES: Shows the prize for the time.
 * HOW: Waits for the timer, then a sound and the next one.
 * Entry: the object. Exit: nothing.
 */
void FanScreenShowTimePrize(FanScreen *o) {
    o->lines = 0;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, FanScreenShowFanPrize);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_draw_list, FanScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005CD10 FanScreenShowTime
 * WHAT IT DOES: Shows time and headings, then the first prize too.
 * HOW: 20 frames, and a sound for the change.
 * Entry: the object. Exit: nothing.
 */
void FanScreenShowTime(FanScreen *o) {
    o->timer--;
    if (o->timer == 0) {
        o->timer = 20;
        SoundPlay(0x1A, 0x32);
        ObjectSetUpdate(o, FanScreenShowTimePrize);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005CDB0 FanScreenFadeIn
 * WHAT IT DOES: Fades time and headings in.
 * HOW: 16 steps.
 * Entry: the object. Exit: nothing.
 */
void FanScreenFadeIn(FanScreen *o) {
    o->fade += 0x10;
    if (o->fade >= 0x100) {
        o->timer = 20;
        o->fade = SOLID;
        ObjectSetUpdate(o, FanScreenShowTime);
    }
    DrawQueueAdd(&front_draw_list, FanScreenDrawTime, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawTimeHeading, o);
    DrawQueueAdd(&front_text_list, FanScreenDrawHeadings, o);
}

/*
 * @routine 8005CE4C FanScreenInit
 * WHAT IT DOES: Sets up the screen and works out the prizes.
 * HOW: 300 for finishing, 100 on course 9; 20 for each second under the target and
 *   300 more for all fans, neither when the time ran out; 10 a fan.
 * Entry: the object. Exit: nothing.
 */
void FanScreenInit(FanScreen *o) {
    o->fade = 0;
    o->perfect = 0;
    o->perfect_prize = 0;
    o->complete_prize = 300;
    if (course == 9) {
        o->complete_prize = 100;
    }
    TimeCompare(&speed_game_targets[course], &clock_up, &o->fast);
    if (time_up != 0) {
        o->time_prize = 0;
    } else {
        o->time_prize = (o->fast.minutes * 60 + o->fast.seconds) * 20;
        if (FANS == FANS_IN_ALL) {
            o->perfect = 1;
            o->perfect_prize = 300;
        }
    }
    o->fan_prize = FANS * 10;
    ObjectSetUpdate(o, FanScreenFadeIn);
}
