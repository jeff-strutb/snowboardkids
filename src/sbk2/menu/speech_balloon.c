/* The balloon a figure of the story scenes speaks in: it springs open, writes
 * its text letter by letter, waits for a button after each page and closes. */
#include "sbk2.h"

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

/* the codes in a text that are no letters */
enum { TEXT_POSE = 0xFFF0, TEXT_ONE_WORD = 0xFFF1, TEXT_TWO_WORDS = 0xFFFC, TEXT_LINE = 0xFFFD, TEXT_END = 0xFFFF };

enum { ALL_SHOWN = 100, CORNERS = 4 };

#define FIX_MUL(a, b) (((a) >> 8) * ((b) >> 8))

typedef struct { s16 x, y; } Point;

typedef struct Corner {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 picture;
    /* 0x0A */ u16 scale_x;   /* what is stepped over for each dot: 0x400 for 1, more is smaller */
    /* 0x0C */ u16 scale_y;
    /* 0x0E */ s16 turn;
    /* 0x10 */ s16 light;
    /* 0x12 */ s8 flip_x;
    /* 0x13 */ s8 flip_y;
    /* 0x14 */ u8 alpha;
} Corner; /* 0x18 */

typedef struct Writing {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ u16 *text;
    /* 0x08 */ void *letters;
    /* 0x0C */ s16 light;
    /* 0x0E */ s16 alpha;
    /* 0x10 */ u8 palette;
    /* 0x11 */ u8 shown;      /* how many codes of the text are drawn */
} Writing; /* 0x14 */

typedef struct Mark {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 picture;
} Mark; /* 0x0C */

typedef struct Story {
    /* 0x000 */ u8 pad000[0xFF7];
    /* 0xFF7 */ s8 speaking;  /* set while a balloon is up; clearing it closes the balloon */
} Story;

typedef struct Balloon {
    /* 0x00 */ Story *story;
    /* 0x04 */ void *speaker;    /* the figure's model */
    /* 0x08 */ void *sheet;
    /* 0x0C */ void *texts;
    /* 0x10 */ s16 x;
    /* 0x12 */ s16 y;
    /* 0x14 */ Corner corners[CORNERS];
    /* 0x74 */ s32 width;        /* 0x10000 for 1 */
    /* 0x78 */ s32 height;
    /* 0x7C */ s32 ease;
    /* 0x80 */ s32 growth;
    /* 0x84 */ s16 state;
    /* 0x86 */ s16 speech;
    /* 0x88 */ s16 page;
    /* 0x8C */ Writing writing;
    /* 0xA0 */ void *letters;
    /* 0xA4 */ Mark mark;        /* asks for the button */
    /* 0xB0 */ u16 blink;
} Balloon;

extern s32 pads_pressed[];     /* buttons just pressed */
extern Point balloon_corner_places[];   /* the four corners, from the middle */

void ActorPlayThen(void *model, s16 pose, s16 next, s8 repeat);
void *SpriteSheetLoad(s16 number);
u16 *MessageFind(void *texts, s16 speech, s16 page);
void *MessageFileLoad(s16 number);
void *LettersLoad(u8 number);
void SoundOnceFullLowEcho(s32 sound);
void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void TaskEnd(void);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *work);
void SheetSpriteDraw();
void SheetSpriteDrawScaledLit();
void LettersDrawLineStart();

void BalloonRun(Balloon *balloon);
void BalloonEnd(Balloon *balloon);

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
 * @routine 860B9440 BalloonCornersFit
 * WHAT IT DOES: Fits the balloon's four corners to its size.
 * HOW: Each gets the steps of the size, and its distance from the middle is divided by them.
 * Entry: the balloon. Exit: nothing.
 */
void BalloonCornersFit(Balloon *balloon) {
    s32 i;

    for (i = 0; i < CORNERS; i++) {
        balloon->corners[i].scale_x = BalloonStepOfSize(balloon->width);
        balloon->corners[i].scale_y = BalloonStepOfSize(balloon->height);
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
 * @routine 860B956C BalloonPartsSetUp
 * WHAT IT DOES: Sets up the balloon's corners, its text and the mark that asks for the button.
 * HOW: The size starts at 0. The text's place is taken from corner i after the loop, which is one past the last: it reads the size, still 0, so the text stands right.
 * Entry: the balloon. Exit: the next state.
 */
s32 BalloonPartsSetUp(Balloon *balloon) {
    s32 i;

    balloon->width = 0;
    balloon->height = 0;
    for (i = 0; i < CORNERS; i++) {
        balloon->corners[i].x = balloon_corner_places[i].x + balloon->x;
        balloon->corners[i].y = balloon_corner_places[i].y + balloon->y;
        balloon->corners[i].sheet = balloon->sheet;
        balloon->corners[i].picture = i + 100;
        balloon->corners[i].scale_x = balloon->width;
        balloon->corners[i].scale_y = balloon->height;
        balloon->corners[i].turn = 0;
        balloon->corners[i].light = 0xFF;
        balloon->corners[i].flip_x = 0;
        balloon->corners[i].flip_y = 0;
        balloon->corners[i].alpha = 0xFF;
    }
    balloon->writing.x = balloon->corners[i].x + balloon->x - 60;
    balloon->writing.y = balloon->corners[i].y + balloon->y - 32;
    balloon->writing.letters = balloon->letters;
    balloon->writing.palette = 0;
    balloon->writing.shown = 0;
    balloon->writing.light = 0xFF;
    balloon->writing.alpha = 0xFF;
    balloon->mark.x = balloon->x + 48;
    balloon->mark.y = balloon->y + 4;
    balloon->mark.sheet = balloon->sheet;
    balloon->mark.picture = 104;
    return BALLOON_START;
}

/*
 * @routine 860B9680 BalloonOpenStart
 * WHAT IT DOES: Starts the balloon opening.
 * HOW: Sets how fast it grows and eases, and plays the sound.
 * Entry: the balloon. Exit: the next state.
 */
s32 BalloonOpenStart(Balloon *balloon) {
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
s32 BalloonOpen(Balloon *balloon) {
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
 * HOW: Goes half the way each frame until the step is 0.
 * Entry: the balloon. Exit: the next state.
 */
s32 BalloonSpringBack(Balloon *balloon) {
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
u16 *BalloonPageTake(Balloon *balloon) {
    u16 *text;

    text = MessageFind(balloon->texts, balloon->speech, balloon->page);
    if (text == NULL) {
        balloon->state = BALLOON_SWELL;
    }
    balloon->writing.text = text;
    balloon->state = BALLOON_WRITE;
    return text;
}

/*
 * @routine 860B97C8 BalloonPageWrite
 * WHAT IT DOES: Writes a page letter by letter and turns to the next one.
 * HOW: Shows one code more each frame; codes that carry words are passed with them, and one of them gives the speaker a pose. The A button shows the rest of the page, then takes the next page; after the last one the balloon closes.
 * Entry: the balloon. Exit: the text to draw, or NULL.
 */
u16 *BalloonPageWrite(Balloon *balloon) {
    u16 *text;
    u8 shown;

    text = MessageFind(balloon->texts, balloon->speech, balloon->page);
    balloon->writing.text = text;
    shown = balloon->writing.shown;
    if (shown != ALL_SHOWN) {
        if (text[shown] != TEXT_END) {
            switch (text[shown]) {
            case TEXT_ONE_WORD:
            case TEXT_LINE:
                balloon->writing.shown += 1;
                break;
            case TEXT_POSE:
                ActorPlayThen(balloon->speaker, text[shown + 1], text[shown + 3], text[shown + 2]);
                balloon->writing.shown += 4;
                break;
            case TEXT_TWO_WORDS:
                balloon->writing.shown += 2;
                break;
            }
            balloon->writing.shown++;
        } else {
            balloon->writing.shown = ALL_SHOWN;
        }
    }
    if (balloon->story->speaking != 0) {
        if (pads_pressed[0] & 0x8000) {
            if (balloon->writing.shown != ALL_SHOWN) {
                balloon->writing.shown = ALL_SHOWN;
            } else {
                balloon->page++;
                text = MessageFind(balloon->texts, balloon->speech, balloon->page);
                if (text == NULL) {
                    balloon->story->speaking = 0;
                    balloon->state = BALLOON_SWELL;
                } else {
                    SoundOnceFullLowEcho(0x2B);
                    balloon->writing.shown = 0;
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
void BalloonSetUp(Balloon *balloon) {
    balloon->state = BALLOON_SET_UP;
    balloon->page = 0;
    balloon->sheet = SpriteSheetLoad(0);
    balloon->letters = LettersLoad(1);
    balloon->texts = MessageFileLoad(0);
    TaskSetEnd(BalloonEnd);
    TaskSetStep(BalloonRun);
}

/*
 * @routine 860B99A0 BalloonRun
 * WHAT IT DOES: Runs a balloon each frame.
 * HOW: Runs its state, lets its height follow (a quarter of the way while it opens, 0x800 more a frame while it closes), then draws the text, the blinking mark once the page is all there, and the corners that are not too small.
 * Entry: the balloon. Exit: nothing.
 */
void BalloonRun(Balloon *balloon) {
    s32 shown;
    u16 *text;
    s32 step;
    s32 i;
    s32 rest;

    shown = 0;
    text = NULL;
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
        balloon->story->speaking = 0;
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
        if (balloon->writing.shown == ALL_SHOWN) {
            if ((balloon->blink & 0x10) == 0) {
                balloon->mark.picture = 105;
            } else {
                balloon->mark.picture = 104;
            }
            DrawAdd(1, 0, SheetSpriteDraw, &balloon->mark);
            balloon->blink++;
        } else {
            balloon->blink = 0;
        }
        DrawAdd(1, 0, LettersDrawLineStart, &balloon->writing);
    }
    if (shown != 0) {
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
void BalloonEnd(Balloon *balloon) {
    balloon->letters = BlockFree(balloon->letters);
    balloon->sheet = BlockFree(balloon->sheet);
    balloon->texts = BlockFree(balloon->texts);
}
