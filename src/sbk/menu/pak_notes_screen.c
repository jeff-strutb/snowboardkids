/* The screen that lists the notes on a Controller Pak and erases them: this
 * file opens it, runs it and leaves it. Its objects draw it and read what the
 * player is doing from pak_screen. */
#include "sbk.h"

#define BUTTON_A 0x8000
#define BUTTON_B 0x4000
#define BUTTON_START 0x1000
#define BUTTON_UP 0x10800
#define BUTTON_DOWN 0x20400
#define BUTTON_LEFT 0x80200
#define BUTTON_RIGHT 0x40100

#define BLACK 0xFF
#define FADE_STEP 0x24
#define NOTES 16
#define ROWS 5              /* of the list that are seen at once */

#define SOUND_PICK 0x18
#define SOUND_MOVE 0x19
#define VOLUME 0x32

/* pak_screen.part: where the player is */
enum { PICK_JOB, PICK_NOTE, PICK_REPLY, ASK_SURE, SHOW_NOTICE };

/* the buttons at the top and at the bottom */
enum { JOB_ERASE, JOB_LEAVE };
enum { REPLY_ERASE, REPLY_CANCEL };

/* the question's answers */
enum { SURE_YES, SURE_NO };

/* the notice window's state */
enum { NOTICE_COMING, NOTICE_SHOWN, NOTICE_ANSWERED, NOTICE_GONE };

enum { MOVED_NOT, MOVED_UP, MOVED_DOWN };

typedef struct Scene {
    u8 pad00[0x18];
    s32 fade;               /* 0x18: 0 clear, 255 black */
    s32 count;              /* 0x1C */
} Scene;

/* What the screen and its objects tell each other. */
typedef struct PakScreen {
    u8 job;                 /* 0x00: the button chosen at the top */
    u8 note;                /* 0x01: the note under the cursor */
    u8 reply;               /* 0x02: the button chosen at the bottom */
    u8 part;                /* 0x03 */
    u8 row;                 /* 0x04: the cursor's row in the list */
    u8 scrolled;            /* 0x05: the last move moved the list, not the cursor */
    u8 notice;              /* 0x06: the notice window's state */
} PakScreen;

typedef struct PakNote {
    u16 pages;              /* 0x00: 0 when there is no such note */
    u8 pad02[0x1E];
} PakNote; /* 0x20 */

extern u8 draw_wait_length;
extern s16 screen_dark;
extern u8 rumble_on;
extern s16 pak_findings[4];       /* 1 when the Pak was found and is sound */
extern u8 pak_tries;           /* the Pak's answer, 0 when all went well */
extern PakScreen pak_screen;
extern PakNote pak_note_list[NOTES];
extern s32 pak_free_bytes;          /* the Pak's free bytes */
extern s32 pak_free_notes;          /* the notes that can still be made on it */
extern u8 frames_free;
extern u8 drawing_off;
extern s32 scene_signal;
extern Scene *current_task;
extern s32 buttons_pressed[4];       /* the buttons just pressed */

extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 menu_windows_file[];
extern u8 menu_background_file[];
extern u8 pak_notes_sprites_file[];
extern u8 pak_notes_background_file[];
extern u8 second_logo_file[];
extern u8 message_window_file[];
extern u8 message_window_file_end[];

void PakCheck(u16 pad);
void PakListFiles(void);
void PakEraseFile(u16 note);
void PakMeasure(void);
void PakNotesPickJob(void);
void PakNotesPickNote(void);
void PakNotesPickReply(void);
void PakNotesAskSure(void);
void PakNotesShowNotice(void);
void PakNotesFadeOut(void);
s32 ScreenDarkStep(s16 fade, s16 step, u8 out);
void PakJobButtonsInit(Object *o);
void PakReplyButtonsInit(Object *o);
void PakSpaceInit(Object *o);
void PakNoteListInit(Object *o);
void PakBackdropInit(Object *o);
void EraseFailedInit(Object *o);
void EraseSureInit(Object *o);
void FileLoadPacked(u8 *start, u8 *end, s32 place);
void DataSlotsFreeScene(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 width, s32 height, s32 full_width, s32 full_height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
s32 SoundPlay(s16 sound, s16 volume);
void TaskEnd(s32 result);
void TaskSetStep(void (*routine)(void), s32 when);
void TaskResume(s32 slot);

/*
 * @routine 8000C600 PakNotesOpen
 * WHAT IT DOES: Opens the screen of the Controller Pak's notes, or passes it
 *   over when there is no sound Pak in the first controller.
 * HOW: Sets the view, loads the sheets, starts the screen's five objects and
 *   reads the notes and the free space.
 * Entry: nothing. Exit: the screen runs from the next frame on.
 */
void PakNotesOpen(void) {
    PakCheck(0);
    if (pak_findings[0] != 1) {
        TaskSetStep(PakNotesFadeOut, 0);
    } else {
        ViewsReset();
        ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
        draw_wait_length = 0;
        current_task->fade = 0;
        current_task->count = 0;
        scene_signal = 0;
        pak_tries = 0;
        pak_free_bytes = 0;
        pak_free_notes = 0;
        rumble_on = 0;
        screen_dark = current_task->fade;
        FileLoadPacked(pak_notes_sprites_file, pak_notes_background_file, 33);
        FileLoadPacked(big_letters_file, narrow_letters_file, 34);
        FileLoadPacked(narrow_letters_file, menu_windows_file, 35);
        FileLoadPacked(menu_windows_file, menu_background_file, 36);
        FileLoadPacked(pak_notes_background_file, second_logo_file, 38);
        FileLoadPacked(message_window_file, message_window_file_end, 41);
        ObjectListInit(0);
        ObjectMake(PakJobButtonsInit, 0, 99);
        ObjectMake(PakReplyButtonsInit, 0, 99);
        ObjectMake(PakSpaceInit, 0, 99);
        ObjectMake(PakNoteListInit, 0, 99);
        ObjectMake(PakBackdropInit, 0, 94);
        pak_screen.job = JOB_ERASE;
        pak_screen.note = 0;
        pak_screen.reply = 0;
        pak_screen.part = PICK_JOB;
        pak_screen.row = 0;
        pak_screen.scrolled = 0;
        PakListFiles();
        PakMeasure();
        TaskSetStep(PakNotesPickJob, 0);
    }
}

/*
 * @routine 8000C818 PakNotesPickJob
 * WHAT IT DOES: The two buttons at the top: erase notes, or leave.
 * HOW: Left and right move, A or start picks. There is no way out with B.
 * Entry: nothing. Exit: nothing.
 */
void PakNotesPickJob(void) {
    if ((buttons_pressed[0] & BUTTON_RIGHT) && pak_screen.job != JOB_LEAVE) {
        pak_screen.job = JOB_LEAVE;
        SoundPlay(SOUND_MOVE, VOLUME);
    } else if ((buttons_pressed[0] & BUTTON_LEFT) && pak_screen.job != JOB_ERASE) {
        pak_screen.job = JOB_ERASE;
        SoundPlay(SOUND_MOVE, VOLUME);
    }
    if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
        SoundPlay(SOUND_PICK, VOLUME);
        if (pak_screen.job == JOB_LEAVE) {
            TaskSetStep(PakNotesFadeOut, 0);
        } else {
            TaskSetStep(PakNotesPickNote, 0);
            pak_screen.part = PICK_NOTE;
            pak_screen.scrolled = 0;
        }
    }
    ObjectsRun();
}

/*
 * @routine 8000C924 PakNotesPickNote
 * WHAT IT DOES: The list of the sixteen notes: moves the cursor and picks one.
 * HOW: Five rows are seen. The cursor moves in them until it stands on the first
 *   or the last; from there the list moves under it, which scrolled tells the
 *   list's object. An empty note cannot be picked.
 * Entry: nothing. Exit: nothing.
 */
void PakNotesPickNote(void) {
    s16 unused;
    u8 moved;

    moved = MOVED_NOT;
    if ((buttons_pressed[0] & BUTTON_UP) && pak_screen.note != 0) {
        pak_screen.note--;
        moved = MOVED_UP;
    } else if ((buttons_pressed[0] & BUTTON_DOWN) && pak_screen.note != NOTES - 1) {
        pak_screen.note++;
        moved = MOVED_DOWN;
    }
    if (moved == MOVED_NOT) {
        pak_screen.scrolled = 0;
    } else {
        SoundPlay(SOUND_MOVE, VOLUME);
        if (pak_screen.row != 0 && pak_screen.row != ROWS - 1) {
            pak_screen.scrolled = 0;
        } else if (pak_screen.row == 0 && moved == MOVED_DOWN) {
            pak_screen.scrolled = 0;
        } else if (pak_screen.row == ROWS - 1 && moved == MOVED_UP) {
            pak_screen.scrolled = 0;
        } else {
            pak_screen.scrolled = 1;
        }
        if (pak_screen.scrolled == 0) {
            if (moved == MOVED_UP) {
                pak_screen.row--;
            } else {
                pak_screen.row++;
            }
        }
    }
    if (((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) && pak_note_list[pak_screen.note].pages != 0) {
        SoundPlay(SOUND_PICK, VOLUME);
        TaskSetStep(PakNotesPickReply, 0);
        pak_screen.part = PICK_REPLY;
        pak_screen.reply = REPLY_CANCEL;
    } else if (buttons_pressed[0] & BUTTON_B) {
        SoundPlay(SOUND_PICK, VOLUME);
        TaskSetStep(PakNotesPickJob, 0);
        pak_screen.part = PICK_JOB;
    }
    ObjectsRun();
}

/*
 * @routine 8000CB08 PakNotesPickReply
 * WHAT IT DOES: The two buttons at the bottom: erase the note or not.
 * HOW: Erase opens the window that asks whether the player is sure, with its
 *   cursor on no. The other button and B go back to the list.
 * Entry: nothing. Exit: nothing.
 */
void PakNotesPickReply(void) {
    if ((buttons_pressed[0] & BUTTON_RIGHT) && pak_screen.reply != REPLY_CANCEL) {
        pak_screen.reply = REPLY_CANCEL;
        SoundPlay(SOUND_MOVE, VOLUME);
    } else if ((buttons_pressed[0] & BUTTON_LEFT) && pak_screen.reply != REPLY_ERASE) {
        pak_screen.reply = REPLY_ERASE;
        SoundPlay(SOUND_MOVE, VOLUME);
    }
    if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
        SoundPlay(SOUND_PICK, VOLUME);
        if (pak_screen.reply == REPLY_ERASE) {
            ObjectMake(EraseSureInit, 0, 100);
            TaskSetStep(PakNotesAskSure, 0);
            pak_screen.part = ASK_SURE;
            pak_screen.reply = SURE_NO;
        } else {
            TaskSetStep(PakNotesPickNote, 0);
            pak_screen.part = PICK_NOTE;
        }
    } else if (buttons_pressed[0] & BUTTON_B) {
        SoundPlay(SOUND_PICK, VOLUME);
        TaskSetStep(PakNotesPickNote, 0);
        pak_screen.part = PICK_NOTE;
    }
    ObjectsRun();
}

/*
 * @routine 8000CC5C PakNotesAskSure
 * WHAT IT DOES: The question whether the player is sure, and the erasing.
 * HOW: After the erasing the list and the free space are read again; when the
 *   Pak refuses, a notice says so. No and B go back to the two buttons.
 * Entry: nothing. Exit: nothing.
 */
void PakNotesAskSure(void) {
    if ((buttons_pressed[0] & BUTTON_UP) && pak_screen.reply != SURE_YES) {
        pak_screen.reply = SURE_YES;
        SoundPlay(SOUND_MOVE, VOLUME);
    } else if ((buttons_pressed[0] & BUTTON_DOWN) && pak_screen.reply != SURE_NO) {
        pak_screen.reply = SURE_NO;
        SoundPlay(SOUND_MOVE, VOLUME);
    }
    if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
        SoundPlay(SOUND_PICK, VOLUME);
        if (pak_screen.reply == SURE_YES) {
            PakEraseFile(pak_screen.note);
            if (pak_tries == 0) {
                pak_note_list[pak_screen.note].pages = 0;
                PakListFiles();
                PakMeasure();
                TaskSetStep(PakNotesPickNote, 0);
                pak_screen.part = PICK_NOTE;
            } else {
                ObjectMake(EraseFailedInit, 0, 100);
                pak_screen.notice = NOTICE_COMING;
                pak_screen.part = SHOW_NOTICE;
                TaskSetStep(PakNotesShowNotice, 0);
            }
        } else {
            TaskSetStep(PakNotesPickReply, 0);
            pak_screen.part = PICK_REPLY;
            pak_screen.reply = REPLY_ERASE;
        }
    } else if (buttons_pressed[0] & BUTTON_B) {
        SoundPlay(SOUND_PICK, VOLUME);
        TaskSetStep(PakNotesPickReply, 0);
        pak_screen.part = PICK_REPLY;
        pak_screen.reply = REPLY_ERASE;
    }
    ObjectsRun();
}

/*
 * @routine 8000CE0C PakNotesShowNotice
 * WHAT IT DOES: Waits while the notice says that the note was not erased.
 * HOW: A button sends the window away; when it is gone the list goes on.
 * Entry: nothing. Exit: nothing.
 */
void PakNotesShowNotice(void) {
    if (pak_screen.notice == NOTICE_SHOWN) {
        if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
            SoundPlay(SOUND_PICK, VOLUME);
            pak_screen.notice = NOTICE_ANSWERED;
        }
    }
    if (pak_screen.notice == NOTICE_GONE) {
        pak_tries = 0;
        TaskSetStep(PakNotesPickNote, 0);
        pak_screen.part = PICK_NOTE;
    }
    ObjectsRun();
}

/*
 * @routine 8000CEA0 PakNotesFadeOut
 * WHAT IT DOES: Fades the notes' screen out and ends it.
 * HOW: When the screen is black it asks for the drawing to stop, waits until it
 *   has and frees what was loaded.
 * Entry: nothing. Exit: nothing.
 */
void PakNotesFadeOut(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        } else {
            ObjectsRun();
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskResume(0);
        TaskEnd(4);
    }
}
