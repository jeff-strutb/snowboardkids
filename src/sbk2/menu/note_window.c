/* The window with a note: it opens sideways, then down, shows a message until
 * the button is pressed, and closes the same way back. */
#include "sbk2.h"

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

typedef struct NoteScene {
    /* 0x000 */ u8 pad000[0xFF7];
    /* 0xFF7 */ s8 note_open;
} NoteScene;

typedef struct Note {
    /* 0x00 */ NoteScene *scene;
    /* 0x04 */ void *frame;     /* the pictures of the window's frame */
    /* 0x08 */ void *messages;
    /* 0x0C */ s16 step;
    /* 0x0E */ s16 group;       /* the message */
    /* 0x10 */ s16 number;
    /* 0x12 */ s16 pad12;
    /* 0x14 */ s16 x;
    /* 0x16 */ s16 y;
    /* 0x18 */ u16 *text;
    /* 0x1C */ void *text_font;
    /* 0x20 */ s16 text_light;
    /* 0x22 */ s16 text_alpha;
    /* 0x24 */ u8 text_palette;
    /* 0x28 */ void *font;
    /* 0x2C */ s32 left;
    /* 0x30 */ s32 top;
    /* 0x34 */ s32 width;
    /* 0x38 */ s32 height;
    /* 0x3C */ s16 light;
    /* 0x3E */ s16 alpha;
} Note;

extern s32 pads_pressed[4]; /* the buttons that have just been pressed, for each player */

void *MessageFileLoad(s16 number);
u16 *MessageFind(void *file, s32 group, s32 number);
void LettersWrite(void *font, u16 *text, s16 x, s16 y, u8 light, u8 alpha, u8 palette, u8 a7, u8 a8);
void *LettersLoad(s32 number);
void *CourseThingsLoadFirstSmall(void);
void SoundOnceFullLowEcho(s32 sound);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
void WindowFrameDraw(void *frame, s16 x, s16 y, s16 width, s16 height, u8 shade, u8 light, u8 alpha, u8 a8, u8 a9);

void NoteWindowUpdate(Note *work);
void NoteWindowEnd(Note *work);

/*
 * @routine 8000D090 NoteWindowReady
 * WHAT IT DOES: Makes the note's text ready.
 * HOW: Full light, the first palette; then the window opens.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowReady(Note *work) {
    work->text_font = work->font;
    work->text_light = 0xFF;
    work->text_alpha = 0xFF;
    work->x = 0;
    work->y = 0;
    work->text_palette = 0;
    work->step = NOTE_WIDEN;
}

/*
 * @routine 8000D0BC NoteWindowWiden
 * WHAT IT DOES: Opens the window sideways.
 * HOW: A tile wider in each frame, while its light goes down to 0x40.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowWiden(Note *work) {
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
 * HOW: A tile higher in each frame, while its light goes down to 0x40.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowHeighten(Note *work) {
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
u16 *NoteWindowRead(Note *work) {
    u16 *text;

    text = MessageFind(work->messages, work->group, work->number);
    if (text == NULL) {
        work->step = NOTE_END;
    }
    work->text = text;
    if (pads_pressed[0] & BUTTON_A) {
        SoundOnceFullLowEcho(SOUND_CLOSE);
        work->step = NOTE_LOWER;
    }
    return text;
}

/*
 * @routine 8000D1BC NoteWindowLower
 * WHAT IT DOES: Closes the window from below.
 * HOW: A tile lower in each frame, while it fades.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowLower(Note *work) {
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
 * HOW: A tile narrower in each frame, while it fades.
 * Entry: the note. Exit: nothing.
 */
void NoteWindowNarrow(Note *work) {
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
void NoteWindowOpen(Note *work) {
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
 * HOW: Each step has a routine of its own; the text is drawn only while it can be read. The scene is told when the note is gone.
 * Entry: the task's work. Exit: nothing.
 */
void NoteWindowUpdate(Note *work) {
    u16 *text;
    s32 open;

    text = NULL;
    open = 0;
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
        text = NoteWindowRead(work);
        open = 1;
        break;
    case NOTE_LOWER:
        NoteWindowLower(work);
        break;
    case NOTE_NARROW:
        NoteWindowNarrow(work);
        break;
    case NOTE_END:
        work->scene->note_open = 0;
        TaskEnd();
        return;
    }
    work->left = -(work->width * 8);
    work->top = -(work->height * 8);
    if (text != NULL) {
        work->x = work->left;
        work->y = work->top;
        LettersWrite(work->text_font, work->text, work->x, work->y, work->text_light, work->text_alpha, work->text_palette, 1, 0);
    }
    WindowFrameDraw(work->frame, work->left, work->top, work->width, work->height, open, work->light, work->alpha, 1, 0);
}

/*
 * @routine 8000D448 NoteWindowEnd
 * WHAT IT DOES: Gives back what the note loaded.
 * HOW: The letters, the frame, the messages.
 * Entry: the task's work. Exit: nothing.
 */
void NoteWindowEnd(Note *work) {
    work->font = BlockFree(work->font);
    work->frame = BlockFree(work->frame);
    work->messages = BlockFree(work->messages);
}
