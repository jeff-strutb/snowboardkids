/* The words that ask for START during a demo. */
#include "sbk2.h"

typedef struct PushStart {
    /* 0x00 */ void *sheet;
    /* 0x04 */ void *letters;
    /* 0x08 */ s16 y;
    /* 0x0A */ s16 translated; /* the words in the letters of a sheet, not in the plain ones */
    /* 0x0C */ s16 view;
    /* 0x0E */ s16 layer;
    /* 0x10 */ s16 alpha;
    /* 0x12 */ s16 step;
} PushStart;

enum { WORDS_X = -0x68, PLAIN_X = -0x44 };

extern u16 push_start_letters[]; /* the words, in the numbers of the sheet's letters */
extern u8 pads_present;    /* bit 0: the plain letters are wanted */
extern s32 frame_made;   /* the game's frames */

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *LettersLoad();
void *CourseThingsLoadFirstSmall();
void LettersWrite(void *letters, u16 *text, s16 x, s16 y, s16 pad10, s16 pad14, s16 pad18, u8 view, u8 layer);
void SmallLettersShow(s32 x, s32 y, s32 palette, char *text, s32 view, s32 layer);
void WindowFrameDrawColour(void *sheet, s16 x, s16 y, s16 frame, s32 pad10, s32 pad14, u8 alpha, u8 pad1C, u8 pad20, u8 pad24, u8 pad28, u8 view, u8 layer);
void PushStartShowPlain(PushStart *words);
void PushStartShowPulsing(PushStart *words);
void PushStartFree(PushStart *words);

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
 * WHAT IT DOES: Shows PUSH START BUTTON in the plain letters.
 * HOW: On for eight frames, off for eight.
 * Entry: its work. Exit: nothing.
 */
void PushStartShowPlain(PushStart *words) {
    if (frame_made & 8) {
        SmallLettersShow(PLAIN_X, words->y, 0, "PUSH START BUTTON", words->view, words->layer);
    }
}

/*
 * @routine 80040E4C PushStartShowPulsing
 * WHAT IT DOES: Shows the words in the letters of the sheet, over a bar that pulses.
 * HOW: The bar's alpha goes between 0x20 and 0x80 by 8 a frame.
 * Entry: its work. Exit: nothing.
 */
void PushStartShowPulsing(PushStart *words) {
    LettersWrite(words->letters, push_start_letters, WORDS_X, words->y, 0xFF, 0xFF, 0, words->view, words->layer);
    words->alpha += words->step;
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
