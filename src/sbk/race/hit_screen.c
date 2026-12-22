/* The end of the shooting course: the targets hit, the prizes for them, and the
 * course's five best counts. The prizes run into the player's money. */
#include "sbk.h"
#include "save.h"

typedef struct HitScreen {
    OBJECT_HEAD(HitScreen);    /* arg: the new record's place, 5 or more none */
    s16 fade;                  /* 0x18: 0 clear, 0xFF solid */
    s16 timer;                 /* 0x1A */
    s16 lines;                 /* 0x1C: how many of the sums are shown, less one */
    s16 hit_prize;             /* 0x1E: these three are what is left to pay */
    s16 perfect_prize;         /* 0x20 */
    s16 complete_prize;        /* 0x22 */
    s16 perfect;               /* 0x24: every target was hit */
} HitScreen;

#define A_BUTTON 0x8000
#define SOLID 0xFF               /* a fade that has ended */
#ifndef G_RM_XLU_SURF
#endif
#define MONEY riders[0].money /* the first rider's, in G */
#define MONEY_LIMIT 1000000
/* the first rider's */
#define HITS riders[0].targets_hit
#define TARGETS riders[0].targets_in_all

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
 * @routine 8005A31C HitScreenDrawHits
 * WHAT IT DOES: Draws the count of targets hit.
 * HOW: A picture and two figures, a blank ten left out; through the fade while
 *   the screen fades in.
 * Entry: the object. Exit: nothing.
 */
void HitScreenDrawHits(HitScreen *o) {
    s32 x;
    s32 unused1;
    s32 unused;
    char text[32];

    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    SpriteDraw(-0x6C, -0x24, MemoryAddress(loaded_blocks[0x1F]), 0x20);
    sprintf(text, "%2d", HITS);
    x = -0x4C;
    if (text[0] != ' ') {
        SpriteDraw(x, -0x1C, MemoryAddress(loaded_blocks[0x1F]), text[0] - 5);
    }
    x += 8;
    SpriteDraw(x, -0x1C, MemoryAddress(loaded_blocks[0x1F]), text[1] - 5);
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005A4BC HitScreenDrawSums
 * WHAT IT DOES: Draws the prizes still to be paid out and the money, as far as they
 *   are shown yet.
 * HOW: One under the other; without a perfect prize its line closes up.
 * Entry: the object. Exit: nothing.
 */
void HitScreenDrawSums(Object *arg) {
    s32 x;
    s32 y;
    s32 i;
    HitScreen *o = (HitScreen *)arg;
    char text[32];

    y = -0x47;
    if (o->perfect == 0) {
        y = -0x33;
    }
    if (o->lines >= 0) {
        x = 0x20;
        sprintf(text, "%5d", o->hit_prize);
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
    if (o->lines > 0 && o->perfect != 0) {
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
 * @routine 8005A884 HitScreenDrawBest
 * WHAT IT DOES: Draws the course's five best counts with rider and board.
 * HOW: The new one, if it is among them, blinks in a colour of its own; the first
 *   three have another than the rest.
 * Entry: the object. Exit: nothing.
 */
void HitScreenDrawBest(HitScreen *o) {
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
        sprintf(text, "%2d", save_records[0].shots[course][i]);
        if (text[0] != ' ') {
            SpriteDrawRecoloured(0x10, y, MemoryAddress(loaded_blocks[0x1F]), text[0] - 5, colour);
        }
        if (text[1] != ' ') {
            SpriteDrawRecoloured(0x18, y, MemoryAddress(loaded_blocks[0x1F]), text[1] - 5, colour);
        }
        SpriteDraw(0x46, y, MemoryAddress(loaded_blocks[0x1F]), (save_records[0].shot_riders[course][i] & 7) + 0x51);
        SpriteDraw(0x58, y, MemoryAddress(loaded_blocks[0x1F]), (save_records[0].shot_riders[course][i] >> 3) + 0x7C);
        y += 0x20;
    }
}

/*
 * @routine 8005AAE4 HitScreenDrawTargets
 * WHAT IT DOES: Draws how many targets there were, and "Time Out" when it was.
 * HOW: Through the fade while the screen fades in.
 * Entry: the object. Exit: nothing.
 */
void HitScreenDrawTargets(HitScreen *o) {
    char text[12];

    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    sprintf(text, "/%d", TARGETS);
    SmallLettersWrite(-0x54, -0x14, "*", 6);
    SmallLettersWrite(-0x3C, -0x14, text, 6);
    if (time_up != 0) {
        SmallLettersWrite(-0x68, -4, "Time Out", 4);
    }
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005AC44 HitScreenDrawHeadings
 * WHAT IT DOES: Draws the headings of the sums.
 * HOW: A hit is worth 50, or 1 when the time ran out. Without a perfect prize its
 *   line closes up.
 * Entry: the object. Exit: nothing.
 */
void HitScreenDrawHeadings(HitScreen *o) {
    s32 y;

    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    y = -0x50;
    if (o->perfect == 0) {
        y = -0x3C;
    }
    if (time_up != 0) {
        SmallLettersWrite(-8, y, "-Hit Prize(*1G)-", 5);
    } else {
        SmallLettersWrite(-0xC, y, "-Hit Prize(*50G)-", 5);
    }
    y += 0x28;
    if (o->perfect != 0) {
        SmallLettersWrite(-0xC, y, "  -Perfect Hit-", 5);
        y += 0x28;
    }
    SmallLettersWrite(-8, y, "-Complete Bonus-", 5);
    y += 0x28;
    SmallLettersWrite(4, y, "-Total Money-", 5);
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005AE1C HitScreenDrawUnits
 * WHAT IT DOES: Draws "Hit" after each of the five best.
 * HOW: The first three in one colour, the rest in another.
 * Entry: the object. Exit: nothing.
 */
void HitScreenDrawUnits(HitScreen *o) {
    SmallLettersWrite(0x20, -0x48, "Hit", 6);
    SmallLettersWrite(0x20, -0x28, "Hit", 6);
    SmallLettersWrite(0x20, -8, "Hit", 6);
    SmallLettersWrite(0x20, 0x18, "Hit", 4);
    SmallLettersWrite(0x20, 0x38, "Hit", 4);
}

/*
 * @routine 8005AEB0 HitScreenBestEnd
 * WHAT IT DOES: Shows the five best until the race is taken down.
 * HOW: Only draws.
 * Entry: the object. Exit: nothing.
 */
void HitScreenBestEnd(HitScreen *o) {
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawBest, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawUnits, o);
}

/*
 * @routine 8005AF2C HitScreenBestAwaitButton
 * WHAT IT DOES: Shows the five best until the player presses A.
 * HOW: Then sets the flag that ends the results.
 * Entry: the object. Exit: nothing.
 */
void HitScreenBestAwaitButton(HitScreen *o) {
    if (buttons_pressed[0] & A_BUTTON) {
        SoundPlay(0x18, 0x32);
        scene_signal |= 0x10;
        ObjectSetUpdate(o, HitScreenBestEnd);
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawBest, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawUnits, o);
}

/*
 * @routine 8005AFEC HitScreenSumsEnd
 * WHAT IT DOES: Shows the sums until the race is taken down.
 * HOW: Only draws.
 * Entry: the object. Exit: nothing.
 */
void HitScreenSumsEnd(HitScreen *o) {
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B068 HitScreenSumsAwaitButton
 * WHAT IT DOES: Shows the finished sums until the player presses A.
 * HOW: With a new record the five best come next, and end the results; without one
 *   the results end here.
 * Entry: the object. Exit: nothing.
 */
void HitScreenSumsAwaitButton(HitScreen *o) {
    if (buttons_pressed[0] & A_BUTTON) {
        SoundPlay(0x18, 0x32);
        if (o->arg < 5) {
            ObjectSetUpdate(o, HitScreenBestAwaitButton);
        } else {
            scene_signal |= 0x10;
            ObjectSetUpdate(o, HitScreenSumsEnd);
        }
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B14C HitScreenPay
 * WHAT IT DOES: Pays the prizes out into the player's money.
 * HOW: 8 of each a frame, or all at once while A is down. The money stops at
 *   999999. A sound every third frame, another at the end.
 * Entry: the object. Exit: nothing.
 */
void HitScreenPay(HitScreen *o) {
    s32 amount;

    if (o->timer == 0) {
        o->timer = 2;
        SoundPlay(0x1A, 0x32);
    } else {
        o->timer--;
    }
    amount = o->hit_prize;
    if (o->hit_prize >= 8 && !(buttons_pressed[0] & A_BUTTON)) {
        amount = 8;
    }
    MONEY += amount;
    o->hit_prize -= amount;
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
    if (o->hit_prize == 0 && o->perfect_prize == 0 && o->complete_prize == 0) {
        SoundPlay(2, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, HitScreenSumsAwaitButton);
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B344 HitScreenShowAll
 * WHAT IT DOES: Shows all sums a little longer before they are paid out.
 * HOW: Waits for the timer, then the next step.
 * Entry: the object. Exit: nothing.
 */
void HitScreenShowAll(HitScreen *o) {
    o->lines = 3;
    o->timer--;
    if (o->timer == 0) {
        ObjectSetUpdate(o, HitScreenPay);
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B3EC HitScreenShowMoney
 * WHAT IT DOES: Shows all sums, the money among them.
 * HOW: Waits for the timer, then the next step.
 * Entry: the object. Exit: nothing.
 */
void HitScreenShowMoney(HitScreen *o) {
    o->lines = 3;
    o->timer--;
    if (o->timer == 0) {
        o->timer = 10;
        ObjectSetUpdate(o, HitScreenShowAll);
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B49C HitScreenShowComplete
 * WHAT IT DOES: Shows the prizes down to the one for finishing.
 * HOW: Waits for the timer, then a sound and the next one.
 * Entry: the object. Exit: nothing.
 */
void HitScreenShowComplete(HitScreen *o) {
    o->lines = 2;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, HitScreenShowMoney);
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B55C HitScreenShowPerfect
 * WHAT IT DOES: Shows the prizes down to the perfect one.
 * HOW: Waits for the timer, then a sound and the next one.
 * Entry: the object. Exit: nothing.
 */
void HitScreenShowPerfect(HitScreen *o) {
    o->lines = 1;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, HitScreenShowComplete);
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B61C HitScreenShowHitPrize
 * WHAT IT DOES: Shows the prize for the hits.
 * HOW: Waits for the timer, then a sound and the next one; the perfect prize is
 *   passed over when it was not won.
 * Entry: the object. Exit: nothing.
 */
void HitScreenShowHitPrize(HitScreen *o) {
    o->lines = 0;
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        if (o->perfect != 0) {
            ObjectSetUpdate(o, HitScreenShowPerfect);
        } else {
            ObjectSetUpdate(o, HitScreenShowComplete);
        }
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_draw_list, HitScreenDrawSums, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B6F8 HitScreenShowHits
 * WHAT IT DOES: Shows count and headings, then the first prize too.
 * HOW: 20 frames, and a sound for the change.
 * Entry: the object. Exit: nothing.
 */
void HitScreenShowHits(HitScreen *o) {
    o->timer--;
    if (o->timer == 0) {
        o->timer = 20;
        SoundPlay(0x1A, 0x32);
        ObjectSetUpdate(o, HitScreenShowHitPrize);
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B798 HitScreenFadeIn
 * WHAT IT DOES: Fades count and headings in.
 * HOW: 16 steps.
 * Entry: the object. Exit: nothing.
 */
void HitScreenFadeIn(HitScreen *o) {
    o->fade += 0x10;
    if (o->fade >= 0x100) {
        o->timer = 20;
        o->fade = SOLID;
        ObjectSetUpdate(o, HitScreenShowHits);
    }
    DrawQueueAdd(&front_draw_list, HitScreenDrawHits, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawTargets, o);
    DrawQueueAdd(&front_text_list, HitScreenDrawHeadings, o);
}

/*
 * @routine 8005B834 HitScreenInit
 * WHAT IT DOES: Sets up the screen and works out the prizes.
 * HOW: 300 for finishing, 100 on course 9; 50 a hit and 1000 more for all of them,
 *   or 1 a hit when the time ran out.
 * Entry: the object. Exit: nothing.
 */
void HitScreenInit(HitScreen *o) {
    o->fade = 0;
    o->perfect = 0;
    o->perfect_prize = 0;
    o->complete_prize = 300;
    if (course == 9) {
        o->complete_prize = 100;
    }
    if (time_up != 0) {
        o->hit_prize = HITS;
    } else {
        o->hit_prize = HITS * 50;
        if (HITS == TARGETS) {
            o->perfect = 1;
            o->perfect_prize = 1000;
        }
    }
    ObjectSetUpdate(o, HitScreenFadeIn);
}
