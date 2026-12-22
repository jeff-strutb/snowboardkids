/* The end of the trick course: the points and the tricks made, the prizes for
 * them, and the course's five best scores. The prizes run into the player's
 * money. */
#include "sbk.h"
#include "save.h"

typedef struct TrickScreen {
    OBJECT_HEAD(TrickScreen);  /* arg: the new record's place, 5 or more none */
    s16 fade;                  /* 0x18: 0 clear, 0xFF solid */
    s16 timer;                 /* 0x1A */
    s16 lines;                 /* 0x1C: how many of the sums are shown, less one */
    s16 trick_prize;           /* 0x1E: these three are what is left to pay */
    s16 make_prize;            /* 0x20 */
    s16 complete_prize;        /* 0x22 */
} TrickScreen;

#define A_BUTTON 0x8000
#define SOLID 0xFF               /* a fade that has ended */
#ifndef G_RM_XLU_SURF
#endif
#define MONEY riders[0].money /* the first rider's, in G */
#define MONEY_LIMIT 1000000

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

int sprintf(char *out, const char *format, ...);
void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *sheet, u16 image);
void SpriteDrawRecoloured(s16 x, s16 y, void *sheet, u16 image, u16 colour);
void SmallLettersWrite(s16 x, s16 y, char *text, u16 colour);
void DrawQueueAdd();
void ObjectSetUpdate();
s32 SoundPlay(s16 sound, s16 a1);

/*
 * @routine 8005CF60 TrickScreenDrawPoints
 * WHAT IT DOES: Draws the trick points and the number of tricks made.
 * HOW: The start moves left by half a figure for each further one, so that they
 *   stand in the middle.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenDrawPoints(TrickScreen *o) {
    s32 i;
    s32 x;
    s32 unused;
    char text[32];

    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    sprintf(text, "%d", riders[0].trick_points);
    x = -0x50;
    if (riders[0].trick_points >= 10) {
        x = -0x54;
    }
    if (riders[0].trick_points >= 100) {
        x = -0x58;
    }
    if (riders[0].trick_points >= 1000) {
        x = -0x5C;
    }
    i = 0;
    while (1) {
        if (text[i] == 0) {
            break;
        }
        if (text[i] != ' ') {
            SpriteDraw(x, -0x37, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5);
        }
        i++;
        x += 8;
    }
    x = -0x50;
    sprintf(text, "%d", riders[0].trick_count);
    if (riders[0].trick_count >= 10) {
        x = -0x54;
    }
    i = 0;
    while (1) {
        if (text[i] == 0) {
            break;
        }
        if (text[i] != ' ') {
            SpriteDrawRecoloured(x, -0x13, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5, 0xE);
        }
        i++;
        x += 8;
    }
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005D1CC TrickScreenDrawSums
 * WHAT IT DOES: Draws the prizes still to be paid out and the money, as far as they
 *   are shown yet.
 * HOW: One under the other.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenDrawSums(TrickScreen *o) {
    s32 x;
    s32 y;
    s32 i;
    s32 unused;
    char text[32];

    y = -0x47;
    if (o->lines >= 0) {
        x = 0x20;
        sprintf(text, "%5d", o->trick_prize);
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
        y += 0x28;
    }
    if (o->lines > 0) {
        x = 0x20;
        sprintf(text, "%5d", o->make_prize);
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
        y += 0x28;
    }
    if (o->lines >= 2) {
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
        y += 0x28;
    }
    if (o->lines >= 3) {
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
 * @routine 8005D558 TrickScreenDrawBest
 * WHAT IT DOES: Draws the course's five best scores with rider and board.
 * HOW: The new one, if it is among them, blinks in a colour of its own; the first
 *   three have another than the rest.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenDrawBest(TrickScreen *o) {
    s32 y;
    s32 i;
    s32 colour;
    s32 unused1;
    s32 unused2;
    char text[32];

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
        sprintf(text, "%4d", save_records[0].trick_points[course][i]);
        if (text[0] != ' ') {
            SpriteDrawRecoloured(0x10, y, MemoryAddress(loaded_blocks[0x1F]), text[0] - 5, colour);
        }
        if (text[1] != ' ') {
            SpriteDrawRecoloured(0x18, y, MemoryAddress(loaded_blocks[0x1F]), text[1] - 5, colour);
        }
        if (text[2] != ' ') {
            SpriteDrawRecoloured(0x20, y, MemoryAddress(loaded_blocks[0x1F]), text[2] - 5, colour);
        }
        if (text[3] != ' ') {
            SpriteDrawRecoloured(0x28, y, MemoryAddress(loaded_blocks[0x1F]), text[3] - 5, colour);
        }
        SpriteDraw(0x40, y, MemoryAddress(loaded_blocks[0x1F]), (save_records[0].trick_riders[course][i] & 7) + 0x51);
        SpriteDraw(0x54, y, MemoryAddress(loaded_blocks[0x1F]), (save_records[0].trick_riders[course][i] >> 3) + 0x7C);
        y += 0x20;
    }
}

/*
 * @routine 8005D860 TrickScreenDrawPointHeadings
 * WHAT IT DOES: Draws the headings of points and tricks, and "Time Out" when it was.
 * HOW: Through the fade while the screen fades in.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenDrawPointHeadings(TrickScreen *o) {
    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    SmallLettersWrite(-0x68, -0x40, "-Trick-", 6);
    SmallLettersWrite(-0x64, -0x1C, "-Make-", 5);
    if (time_up != 0) {
        SmallLettersWrite(-0x6C, 8, "Time Out", 4);
    }
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005D9B4 TrickScreenDrawHeadings
 * WHAT IT DOES: Draws the headings of the sums.
 * HOW: Through the fade while the screen fades in.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenDrawHeadings(TrickScreen *o) {
    s32 y;

    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    y = -0x50;
    SmallLettersWrite(-0xC, y, "  -Trick Prize-", 5);
    y += 0x28;
    SmallLettersWrite(-8, y, "  -Make Bonus-", 5);
    y += 0x28;
    SmallLettersWrite(-8, y, "-Complete Bonus-", 5);
    y += 0x28;
    SmallLettersWrite(-0xC, y, "  -Total Money-", 5);
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005DB3C TrickScreenDrawUnits
 * WHAT IT DOES: Draws "P" after each of the five best.
 * HOW: The first three in one colour, the rest in another.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenDrawUnits(TrickScreen *o) {
    SmallLettersWrite(0x30, -0x48, "P", 6);
    SmallLettersWrite(0x30, -0x28, "P", 6);
    SmallLettersWrite(0x30, -8, "P", 6);
    SmallLettersWrite(0x30, 0x18, "P", 4);
    SmallLettersWrite(0x30, 0x38, "P", 4);
}

/*
 * @routine 8005DBD0 TrickScreenBestEnd
 * WHAT IT DOES: Shows the five best until the race is taken down.
 * HOW: Only draws.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenBestEnd(TrickScreen *o) {
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawBest, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawUnits, o);
}

/*
 * @routine 8005DC4C TrickScreenBestAwaitButton
 * WHAT IT DOES: Shows the five best until the player presses A.
 * HOW: Then sets the flag that ends the results.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenBestAwaitButton(TrickScreen *o) {
    if (buttons_pressed[0] & A_BUTTON) {
        SoundPlay(0x18, 0x32);
        scene_signal |= 0x10;
        ObjectSetUpdate(o, TrickScreenBestEnd);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawBest, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawUnits, o);
}

/*
 * @routine 8005DD0C TrickScreenSumsEnd
 * WHAT IT DOES: Shows the sums until the race is taken down.
 * HOW: Only draws.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenSumsEnd(TrickScreen *o) {
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005DD88 TrickScreenSumsAwaitButton
 * WHAT IT DOES: Shows the finished sums until the player presses A.
 * HOW: With a new record the five best come next, and end the results; without one
 *   the results end here.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenSumsAwaitButton(TrickScreen *o) {
    if (buttons_pressed[0] & A_BUTTON) {
        SoundPlay(0x18, 0x32);
        if (o->arg < 5) {
            ObjectSetUpdate(o, TrickScreenBestAwaitButton);
        } else {
            scene_signal |= 0x10;
            ObjectSetUpdate(o, TrickScreenSumsEnd);
        }
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005DE6C TrickScreenPay
 * WHAT IT DOES: Pays the prizes out into the player's money.
 * HOW: 8 of each a frame, or all at once while A is down. The money stops at
 *   999999. A sound every third frame, another at the end.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenPay(TrickScreen *o) {
    s32 amount;

    if (o->timer == 0) {
        o->timer = 2;
        SoundPlay(0x1A, 0x32);
    } else {
        o->timer--;
    }
    amount = o->trick_prize;
    if (o->trick_prize >= 8 && !(buttons_pressed[0] & A_BUTTON)) {
        amount = 8;
    }
    MONEY += amount;
    o->trick_prize -= amount;
    amount = o->make_prize;
    if (o->make_prize >= 8 && !(buttons_pressed[0] & A_BUTTON)) {
        amount = 8;
    }
    MONEY += amount;
    o->make_prize -= amount;
    amount = o->complete_prize;
    if (o->complete_prize >= 8 && !(buttons_pressed[0] & A_BUTTON)) {
        amount = 8;
    }
    MONEY += amount;
    o->complete_prize -= amount;
    if (MONEY >= MONEY_LIMIT) {
        MONEY = MONEY_LIMIT - 1;
    }
    if (o->trick_prize == 0 && o->make_prize == 0 && o->complete_prize == 0) {
        SoundPlay(2, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, TrickScreenSumsAwaitButton);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005E064 TrickScreenShowAll
 * WHAT IT DOES: Shows all sums a little longer before they are paid out.
 * HOW: Waits for the timer, then the next step.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenShowAll(TrickScreen *o) {
    o->lines = 3;
    o->timer--;
    if (o->timer == 0) {
        ObjectSetUpdate(o, TrickScreenPay);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005E10C TrickScreenShowMoney
 * WHAT IT DOES: Shows all sums, the money among them.
 * HOW: Waits for the timer, then the next step.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenShowMoney(TrickScreen *o) {
    o->lines = 3;
    o->timer--;
    if (o->timer == 0) {
        o->timer = 10;
        ObjectSetUpdate(o, TrickScreenShowAll);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005E1BC TrickScreenShowComplete
 * WHAT IT DOES: Shows the prizes down to the one for finishing.
 * HOW: Waits for the timer, then a sound and the next one.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenShowComplete(TrickScreen *o) {
    o->lines = 2;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, TrickScreenShowMoney);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005E27C TrickScreenShowMakePrize
 * WHAT IT DOES: Shows the prizes for points and tricks.
 * HOW: Waits for the timer, then a sound and the next one.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenShowMakePrize(TrickScreen *o) {
    o->lines = 1;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, TrickScreenShowComplete);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005E33C TrickScreenShowTrickPrize
 * WHAT IT DOES: Shows the prize for the points.
 * HOW: Waits for the timer, then a sound and the next one.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenShowTrickPrize(TrickScreen *o) {
    o->lines = 0;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, TrickScreenShowMakePrize);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_draw_list, TrickScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005E3F8 TrickScreenShowPoints
 * WHAT IT DOES: Shows points and headings, then the first prize too.
 * HOW: 20 frames, and a sound for the change.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenShowPoints(TrickScreen *o) {
    o->timer--;
    if (o->timer == 0) {
        o->timer = 20;
        SoundPlay(0x1A, 0x32);
        ObjectSetUpdate(o, TrickScreenShowTrickPrize);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005E498 TrickScreenFadeIn
 * WHAT IT DOES: Fades points and headings in.
 * HOW: 16 steps.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenFadeIn(TrickScreen *o) {
    o->fade += 0x10;
    if (o->fade >= 0x100) {
        o->timer = 20;
        o->fade = SOLID;
        ObjectSetUpdate(o, TrickScreenShowPoints);
    }
    DrawQueueAdd(&front_draw_list, TrickScreenDrawPoints, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawPointHeadings, o);
    DrawQueueAdd(&front_text_list, TrickScreenDrawHeadings, o);
}

/*
 * @routine 8005E534 TrickScreenInit
 * WHAT IT DOES: Sets up the screen and works out the prizes.
 * HOW: 300 for finishing; 3 a point and 10 a trick, neither when the time ran out.
 * Entry: the object. Exit: nothing.
 */
void TrickScreenInit(TrickScreen *o) {
    o->fade = 0;
    *(u16 *)&o->make_prize = 0;
    o->complete_prize = 300;
    if (time_up != 0) {
        o->trick_prize = 0;
        o->make_prize = 0;
    } else {
        o->trick_prize = riders[0].trick_points * 3;
        o->make_prize = riders[0].trick_count * 10;
    }
    ObjectSetUpdate(o, TrickScreenFadeIn);
}
