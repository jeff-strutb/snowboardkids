/* The window with a note: it opens sideways, then down, shows a message until
 * the button is pressed, and closes the same way back. */
#include "sbk2.h"
#include "cutscene.h"

enum { NOTE_START = 0, NOTE_WIDEN = 1, NOTE_HEIGHTEN = 2, NOTE_READ = 3, NOTE_LOWER = 4, NOTE_NARROW = 5, NOTE_END = 6 };

#define FULL_WIDTH 13           /* in tiles of 16 dots; it is 8 from the middle for each */
#define FULL_HEIGHT 6
#define NOTE_FILE 2
#define NOTE_FONT 1
#define BUTTON_A 0x8000
#define SOUND_OPEN 0x2C
#define SOUND_CLOSE 0x2D
#define LIGHT_STEP 0x10
#define LIGHT_LOW 0x40

TASK_FITS(NoteWindow);

extern s32 pads_pressed[4]; /* the buttons that have just been pressed, for each player */

/*
 * @routine 8000D090 NoteWindowReady
 * WHAT IT DOES: Makes the note's text ready.
 * HOW: Full light, the first palette; then the window opens.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowReady(NoteWindow *work) {
    work->words.sheet = work->font;
    work->words.bright = 0xFF;
    work->words.alpha = 0xFF;
    work->words.x = 0;
    work->words.y = 0;
    work->words.palette = 0;
    work->step = NOTE_WIDEN;
}

/*
 * @routine 8000D0BC NoteWindowWiden
 * WHAT IT DOES: Opens the window sideways.
 * HOW: A tile wider in each step, while its light goes down to 0x40.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowWiden(NoteWindow *work) {
    work->width++;
    if (work->width >= FULL_WIDTH) {
        work->step = NOTE_HEIGHTEN;
    }
    if (work->light > LIGHT_LOW) {
        work->light -= LIGHT_STEP;
    } else {
        work->light = LIGHT_LOW;
    }
}

/*
 * @routine 8000D100 NoteWindowHeighten
 * WHAT IT DOES: Opens the window down.
 * HOW: A tile higher in each step, while its light goes down to 0x40.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowHeighten(NoteWindow *work) {
    work->height++;
    if (work->height >= FULL_HEIGHT) {
        work->step = NOTE_READ;
    }
    if (work->light > LIGHT_LOW) {
        work->light -= LIGHT_STEP;
    } else {
        work->light = LIGHT_LOW;
    }
}

/*
 * @routine 8000D144 NoteWindowRead
 * WHAT IT DOES: Finds the message and waits for the button.
 * HOW: Without a message the window ends at once; the button closes it.
 * Entry: the note. Exit: the message.
 */
const u16 *NoteWindowRead(NoteWindow *work) {
    const u16 *text;

    text = MessageFind(work->messages, work->group, work->number);
    if (text == NULL) {
        work->step = NOTE_END;
    }
    work->words.text = text;
    if (pads_pressed[0] & BUTTON_A) {
        SoundOnceFullLowEcho(SOUND_CLOSE);
        work->step = NOTE_LOWER;
    }
    return text;
}

/*
 * @routine 8000D1BC NoteWindowLower
 * WHAT IT DOES: Closes the window from below.
 * HOW: A tile lower in each step, while it fades.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowLower(NoteWindow *work) {
    work->height--;
    if (work->height < 2) {
        work->step = NOTE_NARROW;
    }
    if (work->alpha > 0) {
        work->alpha -= LIGHT_STEP;
    } else {
        work->alpha = 0;
    }
}

/*
 * @routine 8000D200 NoteWindowNarrow
 * WHAT IT DOES: Closes the window sideways.
 * HOW: A tile narrower in each step, while it fades.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowNarrow(NoteWindow *work) {
    work->width--;
    if (work->width < 2) {
        work->step = NOTE_END;
    }
    if (work->alpha > 0) {
        work->alpha -= LIGHT_STEP;
    } else {
        work->alpha = 0;
    }
}

/*
 * @routine 8000D244 NoteWindowOpen
 * WHAT IT DOES: Opens a note.
 * HOW: Loads the frame, the letters and the messages; the window is one tile large.
 * Entry: the task's work, with the message's group set. Exit: nothing.
 */
void NoteWindowOpen(NoteWindow *work) {
    work->step = NOTE_START;
    work->number = 0;
    work->frame = CourseThingsLoadFirstSmall();
    work->font = LettersLoad(NOTE_FONT);
    work->messages = MessageFileLoad(NOTE_FILE);
    work->width = 1;
    work->height = 1;
    work->light = 0xFF;
    work->alpha = 0xC0;
    SoundOnceFullLowEcho(SOUND_OPEN);
    TaskSetEnd(NoteWindowEnd);
    TaskSetStep(NoteWindowUpdate);
}

/*
 * @routine 8000D2C8 NoteWindowUpdate
 * WHAT IT DOES: Runs a note and draws it.
 * HOW: Each step has a routine of its own; it runs once a step, the window is drawn in every tick. The text is drawn only while it can be read. The scene is told when the note is gone.
 * Entry: the task's work. Exit: nothing.
 */
void NoteWindowUpdate(NoteWindow *work) {
    if (TickWhole()) {
        work->open = 0;
        switch (work->step) {
        case NOTE_START:
            NoteWindowReady(work);
            break;
        case NOTE_WIDEN:
            NoteWindowWiden(work);
            break;
        case NOTE_HEIGHTEN:
            NoteWindowHeighten(work);
            break;
        case NOTE_READ:
            NoteWindowRead(work);
            work->open = 1;
            break;
        case NOTE_LOWER:
            NoteWindowLower(work);
            break;
        case NOTE_NARROW:
            NoteWindowNarrow(work);
            break;
        case NOTE_END:
            work->scene->waiting = 0;
            TaskEnd();
            return;
        }
    }
    work->left = -(work->width * 8);
    work->top = -(work->height * 8);
    if (work->open && work->words.text != NULL) {
        work->words.x = work->left;
        work->words.y = work->top;
        LettersWrite(work->words.sheet, work->words.text, work->words.x, work->words.y, work->words.bright, work->words.alpha, work->words.palette, 1, 0);
    }
    WindowFrameDraw(work->frame, work->left, work->top, work->width, work->height, work->open, work->light, work->alpha, 1, 0);
}

/*
 * @routine 8000D448 NoteWindowEnd
 * WHAT IT DOES: Gives back what the note loaded.
 * HOW: The letters, the frame, the messages.
 * Entry: the task's work. Exit: nothing.
 */
void NoteWindowEnd(NoteWindow *work) {
    work->font = BlockFree(work->font);
    work->frame = BlockFree(work->frame);
    work->messages = BlockFree(work->messages);
}
