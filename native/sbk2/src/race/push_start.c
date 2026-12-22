/* The words that ask for START during a demo. */
#include "sbk2.h"

typedef struct PushStart {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ const SpriteSheet *letters;
    /* 0x08 */ s16 y;
    /* 0x0A */ s16 translated; /* the words in the letters of a sheet, not in the plain ones */
    /* 0x0C */ s16 view;
    /* 0x0E */ s16 layer;
    /* 0x10 */ s16 alpha;
    /* 0x12 */ s16 step;
} PushStart;
TASK_FITS(PushStart);

enum { WORDS_X = -0x68, PLAIN_X = -0x44, TOUCH_X = -0x30 };

extern u16 push_start_letters[]; /* the words, in the numbers of the sheet's letters */
extern u8 pads_present;    /* bit 0: the plain letters are wanted */
extern u16 frame_counter;   /* the game's steps */

/*
 * @routine 80040D80 PushStartInit
 * WHAT IT DOES: Starts the words that ask for START.
 * HOW: The plain ones need no files; the others load a sheet and letters and start to pulse.
 * Entry: its work. Exit: nothing.
 */
void PushStartInit(PushStart *words) {
    if (words->translated == 0) {
        words->sheet = NULL;
        words->letters = NULL;
        TaskSetStep(PushStartShowPlain);
    } else {
        words->letters = LettersLoad(1);
        words->sheet = CourseThingsLoadFirstSmall();
        words->alpha = 0x80;
        words->step = -8;
        TaskSetStep(PushStartShowPulsing);
    }
    TaskSetEnd(PushStartFree);
}

/*
 * @routine 80040E00 PushStartShowPlain
 * WHAT IT DOES: Shows PUSH START BUTTON in the plain letters, or TAP TO START when the game is played by touch.
 * HOW: On for eight steps, off for eight.
 * Entry: its work. Exit: nothing.
 */
void PushStartShowPlain(PushStart *words) {
    if (frame_counter & 8) {
        if (MachineTouchShown()) {
            SmallLettersShow(TOUCH_X, words->y, 0, "TAP TO START", words->view, words->layer);
        } else {
            SmallLettersShow(PLAIN_X, words->y, 0, "PUSH START BUTTON", words->view, words->layer);
        }
    }
}

/*
 * @routine 80040E4C PushStartShowPulsing
 * WHAT IT DOES: Shows the words in the letters of the sheet, over a bar that pulses.
 * HOW: The bar's alpha goes between 0x20 and 0x80 by 8 a step.
 * Entry: its work. Exit: nothing.
 */
void PushStartShowPulsing(PushStart *words) {
    LettersWrite(words->letters, push_start_letters, WORDS_X, words->y, 0xFF, 0xFF, 0, words->view, words->layer);
    words->alpha += TickPart(words->step);
    if (words->alpha == 0x20) {
        words->step = 8;
    }
    if (words->alpha == 0x80) {
        words->step = -8;
    }
    WindowFrameDrawColour(words->sheet, WORDS_X, words->y, 0xD, 2, 0, words->alpha, 0xFF, 0, 0, 0xC0, words->view, words->layer);
}

/*
 * @routine 80040F34 PushStartFree
 * WHAT IT DOES: Gives the files of the words back when they end.
 * HOW: Two blocks; the plain words have none.
 * Entry: its work. Exit: nothing.
 */
void PushStartFree(PushStart *words) {
    words->sheet = BlockFree(words->sheet);
    words->letters = BlockFree(words->letters);
}

/*
 * @routine 80040F6C PushStartMake
 * WHAT IT DOES: Makes the words that ask for START.
 * HOW: With optional set they are left out where the plain letters are wanted.
 * Entry: whether they are optional, their height, the task's kind and id, the view, the layer. Exit: nothing.
 */
void PushStartMake(s16 optional, s16 y, u8 kind, u8 id, s16 view, s16 layer) {
    PushStart *words;

    if (optional == 0 || !(pads_present & 1)) {
        words = TaskStart(PushStartInit, kind, id, 0xC8);
        if (words != NULL) {
            if (pads_present & 1) {
                words->translated = 0;
            } else {
                words->translated = 1;
            }
            words->y = y;
            words->view = view;
            words->layer = layer;
        }
    }
}
