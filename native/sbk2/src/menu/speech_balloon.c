/* The balloon a figure of the story scenes speaks in: it springs open, writes
 * its text letter by letter, waits for a button after each page and closes. */
#include "sbk2.h"
#include "cutscene.h"

enum {
    BALLOON_SET_UP = 0,
    BALLOON_START = 1,
    BALLOON_OPEN = 2,     /* grows a little past its size */
    BALLOON_EASE = 3,     /* back to its size */
    BALLOON_PAGE = 4,
    BALLOON_WRITE = 5,
    BALLOON_SWELL = 6,    /* grows once more before it closes */
    BALLOON_CLOSE = 7,
    BALLOON_END = 8
};

enum { ALL_SHOWN = 100, CORNERS = 4 };

#define FIX_MUL(a, b) (((a) >> 8) * ((b) >> 8))

typedef struct Point { s16 x, y; } Point;

TASK_FITS(SpeechBalloon);

extern s32 pads_pressed[4];    /* buttons just pressed */
extern Point balloon_corner_places[];   /* the four corners, from the middle */

/*
 * @routine 860B93F0 BalloonStepOfSize
 * WHAT IT DOES: Turns a size into the step a picture is drawn with.
 * HOW: 0x4000000 divided by it, 0x4000 at most.
 * Entry: the size, 0x10000 for 1. Exit: the step, 0x400 for 1.
 */
s32 BalloonStepOfSize(s32 size) {
    if (size == 0) {
        size = 1;
    }
    size = 0x4000000 / size;
    if (size >= 0x4000) {
        size = 0x4000;
    }
    return size;
}

/*
 * BalloonCornersFitTo: fits the balloon's four corners to a size. Each gets the steps of the size, and its
 * distance from the middle is divided by them.
 */
void BalloonCornersFitTo(SpeechBalloon *balloon, s32 width, s32 height) {
    s32 i;

    for (i = 0; i < CORNERS; i++) {
        balloon->corners[i].scale_x = BalloonStepOfSize(width);
        balloon->corners[i].scale_y = BalloonStepOfSize(height);
        if (balloon->corners[i].scale_x == 0) {
            balloon->corners[i].scale_x = 1;
        }
        if (balloon->corners[i].scale_y == 0) {
            balloon->corners[i].scale_y = 1;
        }
        balloon->corners[i].x = balloon->x + balloon_corner_places[i].x * 0x400 / balloon->corners[i].scale_x;
        balloon->corners[i].y = balloon->y + balloon_corner_places[i].y * 0x400 / balloon->corners[i].scale_y;
    }
}

/*
 * @routine 860B9440 BalloonCornersFit
 * WHAT IT DOES: Fits the balloon's four corners to its size.
 * HOW: Hands on to BalloonCornersFitTo and notes the size, which the ticks of the step share out.
 * Entry: the balloon. Exit: nothing.
 */
void BalloonCornersFit(SpeechBalloon *balloon) {
    balloon->fit_width = balloon->width;
    balloon->fit_height = balloon->height;
    BalloonCornersFitTo(balloon, balloon->width, balloon->height);
}

/*
 * @routine 860B956C BalloonPartsSetUp
 * WHAT IT DOES: Sets up the balloon's corners, its text and the mark that asks for the button.
 * HOW: The size starts at 0.
 * Entry: the balloon. Exit: the next state.
 */
s32 BalloonPartsSetUp(SpeechBalloon *balloon) {
    s32 i;

    balloon->width = 0;
    balloon->height = 0;
    balloon->fit_width = 0;
    balloon->fit_height = 0;
    for (i = 0; i < CORNERS; i++) {
        balloon->corners[i].x = balloon_corner_places[i].x + balloon->x;
        balloon->corners[i].y = balloon_corner_places[i].y + balloon->y;
        balloon->corners[i].sheet = balloon->sheet;
        balloon->corners[i].frame = i + 100;
        balloon->corners[i].scale_x = balloon->width;
        balloon->corners[i].scale_y = balloon->height;
        balloon->corners[i].turn = 0;
        balloon->corners[i].bright = 0xFF;
        balloon->corners[i].flip = 0;
        balloon->corners[i].palette = 0;
        balloon->corners[i].alpha = 0xFF;
    }
    balloon->writing.x = balloon->x - 60;
    balloon->writing.y = balloon->y - 32;
    balloon->writing.sheet = balloon->letters;
    balloon->writing.palette = 0;
    balloon->writing.limit = 0;
    balloon->writing.bright = 0xFF;
    balloon->writing.alpha = 0xFF;
    balloon->mark.x = balloon->x + 48;
    balloon->mark.y = balloon->y + 4;
    balloon->mark.sheet = balloon->sheet;
    balloon->mark.frame = 104;
    return BALLOON_START;
}

/*
 * @routine 860B9680 BalloonOpenStart
 * WHAT IT DOES: Starts the balloon opening.
 * HOW: Sets how fast it grows and eases, and plays the sound.
 * Entry: the balloon. Exit: the next state.
 */
s32 BalloonOpenStart(SpeechBalloon *balloon) {
    balloon->growth = 0x6600;
    balloon->ease = 0x8000;
    BalloonCornersFit(balloon);
    SoundOnceFullLowEcho(0x2C);
    return BALLOON_OPEN;
}

/*
 * @routine 860B96B4 BalloonOpen
 * WHAT IT DOES: Opens the balloon.
 * HOW: Grows it in width until it is one and a half wide.
 * Entry: the balloon. Exit: the next state.
 */
s32 BalloonOpen(SpeechBalloon *balloon) {
    s32 next;

    next = BALLOON_OPEN;
    balloon->width += balloon->growth;
    if (balloon->width > 0x18000) {
        balloon->width = 0x18000;
        next = BALLOON_EASE;
    }
    BalloonCornersFit(balloon);
    return next;
}

/*
 * @routine 860B9708 BalloonSpringBack
 * WHAT IT DOES: Lets the balloon spring back to its width.
 * HOW: Goes half the way each step until the step is 0.
 * Entry: the balloon. Exit: the next state.
 */
s32 BalloonSpringBack(SpeechBalloon *balloon) {
    s32 next;
    s32 step;

    next = BALLOON_EASE;
    step = FIX_MUL(0x10000 - balloon->width, balloon->ease);
    if (step != 0) {
        balloon->width += step;
    } else {
        balloon->width = 0x10000;
        next = BALLOON_PAGE;
    }
    BalloonCornersFit(balloon);
    return next;
}

/*
 * @routine 860B9774 BalloonPageTake
 * WHAT IT DOES: Takes the page to be written.
 * HOW: Finds its text and goes on to writing. It would close when there is none, but the state is set again right after.
 * Entry: the balloon. Exit: the text, or NULL.
 */
const u16 *BalloonPageTake(SpeechBalloon *balloon) {
    const u16 *text;

    text = MessageFind(balloon->texts, balloon->speech, balloon->page);
    if (text == NULL) {
        balloon->state = BALLOON_SWELL;
    }
    balloon->writing.text = text;
    balloon->state = BALLOON_WRITE;
    return text;
}

/*
 * WHAT IT DOES: Tells whether a page still goes on to the place that is written next.
 * HOW: Its buttons are named as the player has them (MessageFind), and when he takes up another device in the middle
 *   of the page it may have become shorter than what was shown. Codes that carry words are passed with them.
 * Entry: the text, the place. Exit: TRUE or FALSE.
 */
static s32 PageReaches(const u16 *text, s32 place) {
    s32 i;

    i = 0;
    while (i < place) {
        switch (text[i]) {
        case TEXT_END:
            return FALSE;
        case TEXT_SKIP:
            i += 4;
            break;
        case TEXT_COLOUR:
            i += 2;
            break;
        default:
            i++;
            break;
        }
    }
    return TRUE;
}

/*
 * @routine 860B97C8 BalloonPageWrite
 * WHAT IT DOES: Writes a page letter by letter and turns to the next one.
 * HOW: Shows one code more each step; codes that carry words are passed with them, and one of them gives the speaker a pose. The A button shows the rest of the page, then takes the next page; after the last one the balloon closes.
 * Entry: the balloon. Exit: the text to draw, or NULL.
 */
const u16 *BalloonPageWrite(SpeechBalloon *balloon) {
    const u16 *text;
    u8 shown;

    text = MessageFind(balloon->texts, balloon->speech, balloon->page);
    balloon->writing.text = text;
    shown = balloon->writing.limit;
    if (shown != ALL_SHOWN) {
        if (PageReaches(text, shown) && text[shown] != TEXT_END) {
            switch (text[shown]) {
            case TEXT_NOTHING:
            case TEXT_NEW_LINE:
                balloon->writing.limit += 1;
                break;
            case TEXT_SKIP:
                ActorPlayThen(balloon->speaker, text[shown + 1], text[shown + 3], text[shown + 2]);
                balloon->writing.limit += 4;
                break;
            case TEXT_COLOUR:
                balloon->writing.limit += 2;
                break;
            }
            balloon->writing.limit++;
        } else {
            balloon->writing.limit = ALL_SHOWN;
        }
    }
    if (balloon->story->waiting != 0) {
        if (pads_pressed[0] & 0x8000) {
            if (balloon->writing.limit != ALL_SHOWN) {
                balloon->writing.limit = ALL_SHOWN;
            } else {
                balloon->page++;
                text = MessageFind(balloon->texts, balloon->speech, balloon->page);
                if (text == NULL) {
                    balloon->story->waiting = 0;
                    balloon->state = BALLOON_SWELL;
                } else {
                    SoundOnceFullLowEcho(0x2B);
                    balloon->writing.limit = 0;
                    balloon->state = BALLOON_PAGE;
                }
            }
        }
    } else {
        balloon->state = BALLOON_SWELL;
    }
    return text;
}

/*
 * @routine 860B993C BalloonSetUp
 * WHAT IT DOES: Sets up a balloon's task.
 * HOW: Loads the sheet, the letters and the texts.
 * Entry: the balloon. Exit: nothing.
 */
void BalloonSetUp(SpeechBalloon *balloon) {
    balloon->state = BALLOON_SET_UP;
    balloon->page = 0;
    balloon->sheet = SpriteSheetLoad(0);
    balloon->letters = LettersLoad(1);
    balloon->texts = MessageFileLoad(0);
    TaskSetEnd(BalloonEnd);
    TaskSetStep(BalloonRun);
}

/*
 * BalloonStep: a balloon's step. Runs its state and lets its height follow (a quarter of the way while it
 * opens, 0x800 more a step while it closes); notes what is to be drawn.
 */
void BalloonStep(SpeechBalloon *balloon) {
    s32 shown;
    const u16 *text;
    s32 step;
    s32 rest;

    shown = 0;
    text = NULL;
    balloon->last_width = balloon->fit_width;
    balloon->last_height = balloon->fit_height;
    switch (balloon->state) {
    case BALLOON_SET_UP:
        balloon->state = BalloonPartsSetUp(balloon);
        break;
    case BALLOON_START:
        balloon->state = BalloonOpenStart(balloon);
        shown = 1;
        break;
    case BALLOON_OPEN:
        balloon->state = BalloonOpen(balloon);
        shown = 1;
        break;
    case BALLOON_EASE:
        balloon->state = BalloonSpringBack(balloon);
        shown = 1;
        break;
    case BALLOON_PAGE:
        text = BalloonPageTake(balloon);
        shown = 1;
        break;
    case BALLOON_WRITE:
        text = BalloonPageWrite(balloon);
        shown = 1;
        break;
    case BALLOON_SWELL:
        balloon->width += balloon->growth;
        if (balloon->width > 0x1AAAA) {
            SoundOnceFullLowEcho(0x2D);
            balloon->width = 0x1AAAA;
            balloon->state = BALLOON_CLOSE;
        }
        BalloonCornersFit(balloon);
        shown = 1;
        break;
    case BALLOON_CLOSE:
        balloon->ease = 0xA666;
        step = FIX_MUL(-balloon->width, balloon->ease);
        if (step != 0) {
            balloon->width += step;
        } else {
            balloon->state = BALLOON_END;
        }
        if (balloon->width <= 0) {
            balloon->width = 0;
            balloon->state = BALLOON_END;
        }
        BalloonCornersFit(balloon);
        shown = 1;
        break;
    case BALLOON_END:
        balloon->story->waiting = 0;
        TaskEnd();
        break;
    }
    switch (balloon->state) {
    case BALLOON_START:
    case BALLOON_OPEN:
    case BALLOON_EASE:
        rest = (0x10000 - balloon->height) / 4;
        if (rest != 0) {
            balloon->height += rest;
        } else {
            balloon->height = 0x10000;
        }
        break;
    case BALLOON_SWELL:
    case BALLOON_CLOSE:
        balloon->height += 0x800;
        break;
    }
    if (text != NULL) {
        if (balloon->writing.limit == ALL_SHOWN) {
            if ((balloon->blink & 0x10) == 0) {
                balloon->mark.frame = 105;
            } else {
                balloon->mark.frame = 104;
            }
            balloon->blink++;
        } else {
            balloon->blink = 0;
        }
    }
    balloon->shows = shown;
    balloon->shows_text = text != NULL;
}

/*
 * @routine 860B99A0 BalloonRun
 * WHAT IT DOES: Runs a balloon.
 * HOW: Takes its step in the step's first tick. Every tick draws the text, the blinking mark once the page is all there, and the corners
 *   that are not too small; until the last tick these have gone a part of the way to their new size.
 * Entry: the balloon. Exit: nothing.
 */
void BalloonRun(SpeechBalloon *balloon) {
    s32 i;

    if (TickWhole()) {
        BalloonStep(balloon);
    }
    if (balloon->shows_text) {
        if (balloon->writing.limit == ALL_SHOWN) {
            DrawAdd(1, 0, SheetSpriteDraw, &balloon->mark);
        }
        DrawAdd(1, 0, LettersDrawLineStart, &balloon->writing);
    }
    if (balloon->shows) {
        if (!TickLast()) {
            BalloonCornersFitTo(balloon, balloon->last_width + TickPart(balloon->fit_width - balloon->last_width),
                balloon->last_height + TickPart(balloon->fit_height - balloon->last_height));
        } else if (!TickWhole()) {
            BalloonCornersFitTo(balloon, balloon->fit_width, balloon->fit_height);
        }
        for (i = 0; i < CORNERS; i++) {
            if (balloon->corners[i].scale_x < 0x4000) {
                DrawAdd(1, 0, SheetSpriteDrawScaledLit, &balloon->corners[i]);
            }
        }
    }
}

/*
 * @routine 860B9C20 BalloonEnd
 * WHAT IT DOES: Ends a balloon's task.
 * HOW: Gives back the letters, the sheet and the texts.
 * Entry: the balloon. Exit: nothing.
 */
void BalloonEnd(SpeechBalloon *balloon) {
    balloon->letters = BlockFree(balloon->letters);
    balloon->sheet = BlockFree(balloon->sheet);
    balloon->texts = BlockFree(balloon->texts);
}
