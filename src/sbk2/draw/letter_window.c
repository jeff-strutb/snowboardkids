/* A window of letters in rows and columns that others write into, with a
 * blinking cursor. Part of a set of window routines that nothing is known to
 * load. */
#include "sbk2.h"

/* A scrolled part of the screen, as far as it is used here. */
typedef struct View {
    /* 0x00 */ u8 pad00[0x16];
    /* 0x16 */ u16 number;
    /* 0x18 */ u8 pad18[0x8C];
    /* 0xA4 */ s16 x;
    /* 0xA6 */ s16 y;
} View;

/* a row of letters, as the drawing routine takes it */
typedef struct LetterRow {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ s16 palette;
    /* 0x8 */ u8 *letters;
} LetterRow; /* 0xC */

typedef struct LetterWindow {
    /* 0x00 */ View *view;
    /* 0x04 */ LetterRow *rows;      /* NULL until the task has made them */
    /* 0x08 */ s16 x, y;             /* in letters of 8 dots */
    /* 0x0C */ u16 column_count;
    /* 0x0E */ u16 row_count;
    /* 0x10 */ LetterRow cursor;
    /* 0x1C */ u8 cursor_letters[8];
    /* 0x24 */ s16 cursor_column;
    /* 0x26 */ s16 cursor_row;
    /* 0x28 */ u8 shown;
    /* 0x29 */ s8 done;
} LetterWindow;

typedef struct LetterTask {
    /* 0x0 */ u8 cleared_at_start;
    /* 0x4 */ LetterWindow *window;
} LetterTask;

extern s32 frame_made;               /* counts the frames that are drawn */

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void SmallLettersDraw();
void DrawAdd(u16 view, s32 list, void (*draw)(), void *o);
void LetterWindowStart(LetterTask *o);
void LetterWindowDraw(LetterTask *o);
void LetterWindowEnd(LetterTask *o);

/*
 * @routine 950BB1F0 LetterWindowIsShown
 * WHAT IT DOES: Tells whether a letter window is shown. Nothing is known to reach it.
 * HOW: Reads its flag.
 * Entry: the window. Exit: 0 or 1.
 */
u8 LetterWindowIsShown(LetterWindow *window) {
    return window->shown;
}

/*
 * @routine 950BB1F8 LetterWindowMake
 * WHAT IT DOES: Makes a letter window. Nothing is known to reach it.
 * HOW: Fills in the record and starts its task; the rows are made when that first runs. The cursor is a star.
 * Entry: the record, the view, place and size in letters. Exit: nothing.
 */
void LetterWindowMake(LetterWindow *window, View *view, s16 x, s16 y, u16 column_count, u16 row_count) {
    LetterTask *task;

    task = TaskStart(LetterWindowStart, 0, 0, 0x65);
    if (task != NULL) {
        window->view = view;
        window->x = x;
        window->y = y;
        window->column_count = column_count;
        window->row_count = row_count;
        window->cursor.x = 0;
        window->cursor.y = 0;
        window->cursor.palette = 5;
        window->cursor.letters = window->cursor_letters;
        window->cursor_letters[0] = '*';
        window->cursor_letters[1] = 0;
        window->cursor_letters[2] = ' ';
        window->cursor_letters[3] = ' ';
        window->cursor_letters[4] = ' ';
        window->cursor_letters[5] = ' ';
        window->cursor_letters[6] = ' ';
        window->cursor_letters[7] = 0;
        window->cursor_column = 0;
        window->cursor_row = 0;
        window->shown = 1;
        window->done = 0;
        window->rows = NULL;
        task->cleared_at_start = 0;
        task->window = window;
    }
}

/*
 * @routine 950BB2E8 LetterWindowClose
 * WHAT IT DOES: Closes a letter window. Nothing is known to reach it.
 * HOW: The task ends in its next frame.
 * Entry: the window. Exit: nothing.
 */
void LetterWindowClose(LetterWindow *window) {
    window->done = 1;
}

/*
 * @routine 950BB2F4 LetterWindowSetRowPalette
 * WHAT IT DOES: Sets the palette of a row.
 * HOW: The row is not checked.
 * Entry: the window, the row, the palette. Exit: nothing.
 */
void LetterWindowSetRowPalette(LetterWindow *window, s16 row, u16 palette) {
    if (window->rows != NULL) {
        window->rows[row].palette = palette;
    }
}

/*
 * @routine 950BB320 LetterWindowPutLetter
 * WHAT IT DOES: Writes one letter. Nothing is known to reach it.
 * HOW: Outside the window nothing is written.
 * Entry: the window, column and row, the letter. Exit: nothing.
 */
void LetterWindowPutLetter(LetterWindow *window, s16 column, s16 row, u8 letter) {
    if (window->rows != NULL) {
        if (column >= 0 && column < window->column_count && row >= 0 && row < window->row_count) {
            window->rows[row].letters[column] = letter;
        }
    }
}

/*
 * @routine 950BB388 LetterWindowPutText
 * WHAT IT DOES: Writes a text into a row.
 * HOW: Stops at the end of the text or of the row. Column and row are not checked against going below 0.
 * Entry: the window, column and row, the text. Exit: nothing.
 */
void LetterWindowPutText(LetterWindow *window, s16 column, s16 row, u8 *text) {
    s32 x = column;
    u8 *letters;
    s32 i;

    if (window->rows != NULL && x < window->column_count && row < window->row_count) {
        letters = window->rows[row].letters;
        for (i = 0; text[i] != 0; i++, x++) {
            if (letters[x] == 0) {
                break;
            }
            letters[x] = text[i];
        }
    }
}

/*
 * @routine 950BB404 LetterWindowPutColouredText
 * WHAT IT DOES: Writes a text into a row and gives the row a palette.
 * HOW: The palette goes for the whole row.
 * Entry: the window, column and row, the text, the palette. Exit: nothing.
 */
void LetterWindowPutColouredText(LetterWindow *window, s16 column, s16 row, u8 *text, u16 palette) {
    if (window->rows != NULL) {
        LetterWindowSetRowPalette(window, row, palette);
        LetterWindowPutText(window, column, row, text);
    }
}

/*
 * @routine 950BB47C LetterWindowFill
 * WHAT IT DOES: Fills a rectangle of the window with one letter.
 * HOW: Stops altogether at the first letter that would be outside, so a rectangle that is too wide gets only its
 *   first row.
 * Entry: the window, column and row, width and height, the letter. Exit: nothing.
 */
void LetterWindowFill(LetterWindow *window, s16 column, s16 row, u16 width, u16 height, u8 letter) {
    s32 x;
    s32 y;

    if (window->rows != NULL && column < window->column_count && row < window->row_count) {
        for (y = row; y < height + row; y++) {
            if (y >= window->row_count) {
                return;
            }
            for (x = column; x < column + width; x++) {
                if (x >= window->column_count) {
                    return;
                }
                window->rows[y].letters[x] = letter;
            }
        }
    }
}

/*
 * @routine 950BB550 LetterWindowMoveCursor
 * WHAT IT DOES: Moves the cursor. Nothing is known to reach it.
 * HOW: Only once the rows are made.
 * Entry: the window, column and row. Exit: nothing.
 */
void LetterWindowMoveCursor(LetterWindow *window, s16 column, s16 row) {
    if (window->rows != NULL) {
        window->cursor_column = column;
        window->cursor_row = row;
    }
}

/*
 * @routine 950BB56C LetterWindowSetCursorPalette
 * WHAT IT DOES: Sets the palette of the cursor. Nothing is known to reach it.
 * HOW: Only once the rows are made.
 * Entry: the window, the palette. Exit: nothing.
 */
void LetterWindowSetCursorPalette(LetterWindow *window, u8 palette) {
    if (window->rows != NULL) {
        window->cursor.palette = palette;
    }
}

/*
 * @routine 950BB584 LetterWindowSetCursorLetters
 * WHAT IT DOES: Gives the cursor other letters. Nothing is known to reach it.
 * HOW: Up to seven. A shorter text is copied without its end, so what stood behind it stays.
 * Entry: the window, the text. Exit: nothing.
 */
void LetterWindowSetCursorLetters(LetterWindow *window, u8 *text) {
    s32 i;

    if (window->rows != NULL) {
        for (i = 0; i < 7; i++) {
            if (text[i] == 0) {
                return;
            }
            window->cursor_letters[i] = text[i];
        }
        window->cursor_letters[7] = 0;
    }
}

/*
 * @routine 950BB5C0 LetterWindowSetShown
 * WHAT IT DOES: Shows or hides a letter window. Nothing is known to reach it.
 * HOW: Only once the rows are made.
 * Entry: the window, 1 or 0. Exit: nothing.
 */
void LetterWindowSetShown(LetterWindow *window, u8 shown) {
    if (window->rows != NULL) {
        window->shown = shown;
    }
}

/*
 * @routine 950BB5D4 LetterWindowStart
 * WHAT IT DOES: Makes the rows of a letter window.
 * HOW: Each row gets its place on the screen and memory for its letters, all blank at first.
 * Entry: the task. Exit: nothing.
 */
void LetterWindowStart(LetterTask *o) {
    LetterWindow *window;
    s32 i;
    s32 j;

    window = o->window;
    window->rows = TaskGetBlock(window->row_count * sizeof(LetterRow));
    for (i = 0; i < window->row_count; i++) {
        window->rows[i].x = window->view->x + window->x * 8;
        window->rows[i].y = window->view->y + window->y * 8 + i * 8;
        window->rows[i].palette = 0;
        window->rows[i].letters = TaskGetBlock(window->column_count + 1);
        for (j = 0; j < window->column_count; j++) {
            window->rows[i].letters[j] = ' ';
        }
        window->rows[i].letters[window->column_count] = 0;
    }
    TaskSetEnd(LetterWindowEnd);
    TaskSetStep(LetterWindowDraw);
}

/*
 * @routine 950BB720 LetterWindowDraw
 * WHAT IT DOES: Draws a letter window.
 * HOW: The cursor blinks, 8 frames on and 8 off. The rows keep the places they got at the start; the cursor follows
 *   the view.
 * Entry: the task. Exit: nothing.
 */
void LetterWindowDraw(LetterTask *o) {
    LetterWindow *window;
    s32 column;
    s32 row;
    s32 i;

    window = o->window;
    if (window->done == 1) {
        TaskEnd();
    } else if (window->shown != 0) {
        if ((frame_made & 8) == 0) {
            column = window->x + window->cursor_column;
            window->cursor.x = window->view->x + column * 8;
            row = window->y + window->cursor_row;
            window->cursor.y = window->view->y + row * 8;
            DrawAdd(window->view->number, 7, SmallLettersDraw, &window->cursor);
        }
        for (i = 0; i < window->row_count; i++) {
            DrawAdd(window->view->number, 7, SmallLettersDraw, &window->rows[i]);
        }
    }
}

/*
 * @routine 950BB82C LetterWindowEnd
 * WHAT IT DOES: Gives back the memory of a letter window.
 * HOW: Frees the letters of each row, then the rows.
 * Entry: the task. Exit: nothing.
 */
void LetterWindowEnd(LetterTask *o) {
    LetterWindow *window;
    s32 i;

    window = o->window;
    for (i = 0; i < window->row_count; i++) {
        window->rows[i].letters = BlockFree(window->rows[i].letters);
    }
    window->rows = BlockFree(window->rows);
}
