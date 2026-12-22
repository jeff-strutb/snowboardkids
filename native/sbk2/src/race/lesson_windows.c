/* The lessons of the practice course: at fourteen places the race stops and a
 * window opens that explains something, one page after the other. */
#include "sbk2.h"

typedef struct Lessons {
    /* 0x00 */ const SpriteSheet *paper;    /* the pictures of the window */
    /* 0x04 */ const SpriteSheet *letters;
    /* 0x08 */ const TextFile *messages;
    /* 0x0C */ s16 lesson;
    /* 0x0E */ s16 page;
    /* 0x10 */ s16 columns;     /* half the size of the window, in 8 dots */
    /* 0x12 */ s16 rows;
    /* 0x14 */ s16 shade;
    /* 0x16 */ s16 alpha;
} Lessons;
TASK_FITS(Lessons);

enum { IN_AIR = 0x1, PRESSED_A = 0x8000 };

extern s32 pads_pressed[];        /* what the pads' buttons just did */
extern s8 *lesson_pages[];        /* the pages of each lesson, by text number, -1 at the end */

/*
 * @routine 930BB2B0 LessonsLoad
 * WHAT IT DOES: Loads the lessons.
 * HOW: Letters, window and the packed file of texts. The race's scene starts it on the practice course.
 * Entry: the task. Exit: nothing.
 */
void LessonsLoad(Lessons *o) {
    SceneMemory();
    o->letters = LettersLoad(1);
    o->paper = CourseThingsLoadFirstSmall();
    o->messages = LoadPacked(FILE_LESSON_MESSAGES);
    o->lesson = 0;
    TaskSetEnd(LessonsEnd);
    TaskSetStep(LessonsWait);
}

/*
 * @routine 930BB320 LessonsWait
 * WHAT IT DOES: Waits for the place of the next lesson and opens the window.
 * HOW: The first comes at the start, the last in the second lap, the others when the rider reaches a piece of
 *   ground; two of them wait until he is on the ground. After the thirteenth there are no more.
 * Entry: the task. Exit: nothing.
 */
void LessonsWait(Lessons *o) {
    Race *race;

    race = SceneMemory();
    if (TickWhole() && race->paused == 0) {
        switch (o->lesson) {
        case 0:
            if (race->waiting != 0) {
                return;
            }
            break;
        case 1:
            if (race->riders->ground_cell < 3) {
                return;
            }
            if (race->riders->rider_flags & IN_AIR) {
                return;
            }
            break;
        case 2:
            if (race->riders->ground_cell < 0xE) {
                return;
            }
            break;
        case 3:
            if (race->riders->ground_cell < 0x12) {
                return;
            }
            if (race->riders->rider_flags & IN_AIR) {
                return;
            }
            break;
        case 4:
            if (race->riders->ground_cell < 0x14) {
                return;
            }
            break;
        case 5:
            if (race->riders->ground_cell < 0x1A) {
                return;
            }
            break;
        case 6:
            if (race->riders->ground_cell < 0x28) {
                return;
            }
            break;
        case 7:
            if (race->riders->ground_cell < 0x2D) {
                return;
            }
            break;
        case 8:
            if (race->riders->ground_cell < 0x30) {
                return;
            }
            break;
        case 9:
            if (race->riders->ground_cell < 0x32) {
                return;
            }
            break;
        case 10:
            if (race->riders->ground_cell < 0x35) {
                return;
            }
            break;
        case 11:
            if (race->riders->ground_cell < 0x38) {
                return;
            }
            break;
        case 12:
            if (race->riders->lap == 0) {
                return;
            }
            if (race->riders->ground_cell == 0) {
                return;
            }
            break;
        case 13:
            return;
        }
        race->message = 1;
        SoundOnceFullLowEcho(0x2C);
        o->page = 0;
        o->columns = 1;
        o->rows = 1;
        o->shade = 0xF0;
        o->alpha = 0xC0;
        TaskSetStep(LessonsOpenWide);
    }
}

/*
 * @routine 930BB51C LessonsOpenWide
 * WHAT IT DOES: The window opens to its width.
 * HOW: Grows by two columns a step to 13 and gets darker.
 * Entry: the task. Exit: nothing.
 */
void LessonsOpenWide(Lessons *o) {
    if (TickWhole()) {
        o->columns += 2;
        if (o->shade != 0x40) {
            o->shade -= 0x10;
        }
        if (o->columns == 13) {
            TaskSetStep(LessonsOpenHigh);
        }
    }
    WindowFrameDraw(o->paper, -o->columns * 8, -o->rows * 8, o->columns, o->rows, 0, o->shade, o->alpha, VIEW_SCREEN, 6);
}

/*
 * @routine 930BB5CC LessonsTurnPage
 * WHAT IT DOES: The window closes for the next page.
 * HOW: Loses a row a step and gets brighter, then opens again.
 * Entry: the task. Exit: nothing.
 */
void LessonsTurnPage(Lessons *o) {
    if (TickWhole()) {
        o->rows--;
        o->shade += 0x10;
        if (o->rows == 1) {
            TaskSetStep(LessonsOpenHigh);
        }
    }
    WindowFrameDraw(o->paper, -o->columns * 8, -o->rows * 8, o->columns, o->rows, 0, o->shade, o->alpha, VIEW_SCREEN, 6);
}

/*
 * @routine 930BB670 LessonsOpenHigh
 * WHAT IT DOES: The window opens to its height.
 * HOW: Grows by a row a step to 6.
 * Entry: the task. Exit: nothing.
 */
void LessonsOpenHigh(Lessons *o) {
    if (TickWhole()) {
        o->rows++;
        if (o->shade != 0x40) {
            o->shade -= 0x10;
        }
        if (o->rows == 6) {
            TaskSetStep(LessonsShowPage);
        }
    }
    WindowFrameDraw(o->paper, -o->columns * 8, -o->rows * 8, o->columns, o->rows, 0, o->shade, o->alpha, VIEW_SCREEN, 6);
}

/*
 * @routine 930BB724 LessonsShowPage
 * WHAT IT DOES: Shows a page until the button is pressed.
 * HOW: Goes to the next page of the lesson, or closes the window after the last.
 * Entry: the task. Exit: nothing.
 */
void LessonsShowPage(Lessons *o) {
    s8 *pages;

    pages = lesson_pages[o->lesson];
    LettersWrite(o->letters, TextWithButtons(o->messages->texts[pages[o->page]]), -0x68, -0x30, 0xFF, 0xFF, 0, VIEW_SCREEN, 6);
    WindowFrameDraw(o->paper, -0x68, -0x30, 13, 6, 1, o->shade, o->alpha, VIEW_SCREEN, 6);
    if (TickWhole() && (pads_pressed[0] & PRESSED_A)) {
        o->page++;
        pages = lesson_pages[o->lesson];
        if (pages[o->page] == -1) {
            SoundOnceFullLowEcho(0x2D);
            o->lesson++;
            TaskSetStep(LessonsCloseLow);
        } else {
            SoundOnceFullLowEcho(0x2B);
            TaskSetStep(LessonsTurnPage);
        }
    }
}

/*
 * @routine 930BB87C LessonsCloseLow
 * WHAT IT DOES: The window closes to one row.
 * HOW: Fades as it goes.
 * Entry: the task. Exit: nothing.
 */
void LessonsCloseLow(Lessons *o) {
    if (TickWhole()) {
        o->rows--;
        if (o->alpha != 0) {
            o->alpha -= 0x10;
        }
        if (o->rows == 1) {
            TaskSetStep(LessonsCloseNarrow);
        }
    }
    WindowFrameDraw(o->paper, -o->columns * 8, -o->rows * 8, o->columns, o->rows, 0, o->shade, o->alpha, VIEW_SCREEN, 6);
}

/*
 * @routine 930BB928 LessonsCloseNarrow
 * WHAT IT DOES: The window closes to nothing and the race goes on.
 * HOW: Then the wait for the next lesson begins.
 * Entry: the task. Exit: nothing.
 */
void LessonsCloseNarrow(Lessons *o) {
    Race *race;

    race = SceneMemory();
    if (TickWhole()) {
        o->columns--;
        if (o->alpha != 0) {
            o->alpha -= 0x10;
        }
        if (o->columns == 1) {
            race->message = -1;
            TaskSetStep(LessonsWait);
        }
    }
    WindowFrameDraw(o->paper, -o->columns * 8, -o->rows * 8, o->columns, o->rows, 0, o->shade, o->alpha, VIEW_SCREEN, 6);
}

/*
 * @routine 930BB9E0 LessonsEnd
 * WHAT IT DOES: Gives back the memory of the lessons.
 * HOW: Frees the window, the letters and the texts.
 * Entry: the task. Exit: nothing.
 */
void LessonsEnd(Lessons *o) {
    o->paper = BlockFree(o->paper);
    o->letters = BlockFree(o->letters);
    o->messages = BlockFree(o->messages);
}
