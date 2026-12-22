/* The Controller Pak. Every job gives its answer. The calls that would ask for these jobs
 * were emptied before the game was finished, so none of them is ever asked for. */
#include "sbk2.h"

#define PADS 4
#define NOTES 16
#define PAGE_SIZE 256
#define SIZE_STEP 32

/* the answers this file adds to the machine's */
#define PAK_NO_NOTE 12
#define PAK_NO_ROOM 13
#define PAK_BAD_FILE 14
#define PAK_BAD_SIZE 15

/* A file on a pak, as asked for and as listed. */
typedef struct PakFile {
    /* 0x00 */ u32 size;
    /* 0x04 */ u32 game;
    /* 0x08 */ u16 company;
    /* 0x0A */ u8 name[16];
    /* 0x1A */ u8 ext[4];
    /* 0x20 */ u8 *data; /* begins with the sum of the bytes after it */
} PakFile; /* 0x24 */

static s32 pak_note_count;         /* notes on the pak that was measured */
static s32 pak_free_bytes;         /* free bytes on it */

/* what the machine looks for a file by */
static PakNote NoteOf(const PakFile *file) {
    PakNote note;

    note.file_size = file->size;
    note.game_code = file->game;
    note.company_code = file->company;
    memcpy(note.ext_name, file->ext, sizeof note.ext_name);
    memcpy(note.game_name, file->name, sizeof note.game_name);
    return note;
}

/* the sum of a file's bytes after the four that hold it */
static s32 FileSum(const PakFile *file) {
    s32 sum;
    s32 i;

    sum = 0;
    for (i = 4; i < (s32)file->size; i++) {
        sum += file->data[i];
    }
    return sum;
}

/* why there is no room for a file of so many pages, or 0 */
static s32 RoomLacks(u16 pad, u16 pages) {
    s32 most;
    s32 used;
    s32 bytes;

    if (MachinePakNotes(pad, &most, &used) == 0 && used == NOTES) {
        return PAK_NO_NOTE;
    }
    if (MachinePakSpace(pad, &bytes) == 0 && bytes / PAGE_SIZE < pages) {
        return PAK_NO_ROOM;
    }
    return 0;
}

/*
 * @routine 8003A1DC PakSetupAsk
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty; it stands where the call that asks for the pak to be set up would be.
 * Entry: nothing. Exit: nothing.
 */
void PakSetupAsk(void) {
}

/*
 * @routine 8003A1E4 PakSetupAnswer
 * WHAT IT DOES: Says that the pak is set up. Nothing is known to reach it.
 * HOW: Always 0.
 * Entry: nothing. Exit: 0.
 */
s32 PakSetupAnswer(void) {
    return 0;
}

/*
 * @routine 8003A1EC PakSetup
 * WHAT IT DOES: Sets a pad's pak up.
 * HOW: The machine opens its file.
 * Entry: the pad. Exit: the machine's answer.
 */
s32 PakSetup(u16 pad) {
    return MachinePakOpen(pad);
}

/*
 * @routine 8003A284 PakLoadAsk
 * WHAT IT DOES: Would ask for a file to be loaded, but does nothing.
 * HOW: Empty.
 * Entry: nothing used. Exit: nothing.
 */
void PakLoadAsk(void) {
}

/*
 * @routine 8003A28C PakLoadAnswer
 * WHAT IT DOES: Says that the file is loaded.
 * HOW: Always 0.
 * Entry: nothing. Exit: 0.
 */
s32 PakLoadAnswer(void) {
    return 0;
}

/*
 * @routine 8003A294 PakLoad
 * WHAT IT DOES: Loads a file from a pad's pak.
 * HOW: Finds it by its names, reads it and adds its bytes up against the sum it begins with. When it is
 *      not there the answer is that, or that no note or not enough room is left to make it.
 * Entry: the pad, the file asked for. Exit: 0 or what went wrong.
 */
s32 PakLoad(u16 pad, PakFile *file) {
    PakNote note;
    s32 answer;
    s32 number;
    s32 sum;

    answer = MachinePakOpen(pad);
    if (answer != 0) {
        return answer;
    }
    if (file->size & (SIZE_STEP - 1)) {
        return PAK_BAD_SIZE;
    }
    note = NoteOf(file);
    answer = MachinePakFind(pad, &note, &number);
    if (answer != 0) {
        sum = RoomLacks(pad, (file->size + PAGE_SIZE - 1) / PAGE_SIZE);
        return sum != 0 ? sum : answer;
    }
    if (MachinePakRead(pad, number, 0, file->size, file->data) != 0) {
        return PAK_BAD_FILE;
    }
    memcpy(&sum, file->data, sizeof sum);
    return sum == FileSum(file) ? 0 : PAK_BAD_FILE;
}

/*
 * @routine 8003A51C PakSaveAsk
 * WHAT IT DOES: Would ask for a file to be saved, but does nothing.
 * HOW: Empty.
 * Entry: nothing used. Exit: nothing.
 */
void PakSaveAsk(void) {
}

/*
 * @routine 8003A524 PakSaveAnswer
 * WHAT IT DOES: Says that the file is saved.
 * HOW: Always 0.
 * Entry: nothing. Exit: 0.
 */
s32 PakSaveAnswer(void) {
    return 0;
}

/*
 * @routine 8003A52C PakSave
 * WHAT IT DOES: Saves a file on a pad's pak.
 * HOW: Finds it by its names. When it is not there and a note and enough blocks are free, makes it. Then puts the sum of the bytes in front and writes them.
 * Entry: the pad, the file. Exit: 0 or what went wrong.
 */
s32 PakSave(u16 pad, PakFile *file) {
    PakNote note;
    s32 answer;
    s32 number;
    s32 sum;

    answer = MachinePakOpen(pad);
    if (answer != 0) {
        return answer;
    }
    note = NoteOf(file);
    note.file_size = (file->size + PAGE_SIZE - 1) / PAGE_SIZE * PAGE_SIZE;
    answer = MachinePakFind(pad, &note, &number);
    if (answer == MACHINE_PAK_INVALID) {
        answer = RoomLacks(pad, note.file_size / PAGE_SIZE);
        if (answer == 0) {
            answer = MachinePakMake(pad, &note, &number);
        }
    }
    if (answer != 0) {
        return answer;
    }
    if (file->size & (SIZE_STEP - 1)) {
        return PAK_BAD_SIZE;
    }
    sum = FileSum(file);
    memcpy(file->data, &sum, sizeof sum);
    return MachinePakWrite(pad, number, 0, file->size, file->data);
}

/*
 * @routine 8003A854 PakListAsk
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty; it stands where the call that asks for the files to be listed would be.
 * Entry: nothing. Exit: nothing.
 */
void PakListAsk(void) {
}

/*
 * @routine 8003A85C PakListAnswer
 * WHAT IT DOES: Says that the files are listed. Nothing is known to reach it.
 * HOW: Always 0.
 * Entry: nothing. Exit: 0.
 */
s32 PakListAnswer(void) {
    return 0;
}

/*
 * @routine 8003A864 PakList
 * WHAT IT DOES: Lists the files on a pad's pak.
 * HOW: Each pad has 16 lines in the list; a note that cannot be read gives a line without a game code.
 * Entry: the pad, the list. Exit: 0 or why the pak was not ready.
 */
s32 PakList(u16 pad, PakFile *list) {
    PakNote note;
    PakFile *line;
    s32 answer;
    s32 i;

    answer = MachinePakOpen(pad);
    if (answer != 0) {
        return answer;
    }
    for (i = 0; i < NOTES; i++) {
        line = &list[pad * NOTES + i];
        if (MachinePakState(pad, i, &note) != 0) {
            line->game = 0;
            line->company = 0;
        } else {
            line->size = note.file_size;
            line->game = note.game_code;
            line->company = note.company_code;
            memcpy(line->name, note.game_name, sizeof line->name);
            memcpy(line->ext, note.ext_name, sizeof line->ext);
        }
    }
    return 0;
}

/*
 * @routine 8003A9DC PakEraseListedAsk
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty; it stands where the call that asks for a listed file to be erased would be.
 * Entry: nothing. Exit: nothing.
 */
void PakEraseListedAsk(void) {
}

/*
 * @routine 8003A9E4 PakEraseListedAnswer
 * WHAT IT DOES: Says that the file is erased. Nothing is known to reach it.
 * HOW: Always 0.
 * Entry: nothing. Exit: 0.
 */
s32 PakEraseListedAnswer(void) {
    return 0;
}

/*
 * @routine 8003A9EC PakEraseListed
 * WHAT IT DOES: Erases one of the listed files from a pad's pak.
 * HOW: By the names in the list; the line is cleared when it is gone.
 * Entry: the pad, the file's place in the list, the list. Exit: the machine's answer.
 */
s32 PakEraseListed(u16 pad, u16 number, PakFile *list) {
    PakNote note;
    PakFile *line;
    s32 answer;

    answer = MachinePakOpen(pad);
    if (answer == 0) {
        line = &list[pad * NOTES + number];
        note = NoteOf(line);
        answer = MachinePakErase(pad, &note);
        if (answer == 0) {
            line->company = 0;
            line->game = 0;
            line->size = 0;
        }
    }
    return answer;
}

/*
 * @routine 8003AAC4 PakEraseAsk
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty; it stands where the call that asks for a file to be erased would be.
 * Entry: nothing. Exit: nothing.
 */
void PakEraseAsk(void) {
}

/*
 * @routine 8003AACC PakEraseAnswer
 * WHAT IT DOES: Says that the file is erased. Nothing is known to reach it.
 * HOW: Always 0.
 * Entry: nothing. Exit: 0.
 */
s32 PakEraseAnswer(void) {
    return 0;
}

/*
 * @routine 8003AAD4 PakErase
 * WHAT IT DOES: Erases a file from a pad's pak.
 * HOW: By its names, which are cleared when it is gone.
 * Entry: the pad, the file. Exit: the machine's answer.
 */
s32 PakErase(u16 pad, PakFile *file) {
    PakNote note;
    s32 answer;

    answer = MachinePakOpen(pad);
    if (answer == 0) {
        note = NoteOf(file);
        answer = MachinePakErase(pad, &note);
        if (answer == 0) {
            file->company = 0;
            file->game = 0;
        }
    }
    return answer;
}

/*
 * @routine 8003AB74 PakMeasureAsk
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty; it stands where the call that asks for the pak to be measured would be.
 * Entry: nothing. Exit: nothing.
 */
void PakMeasureAsk(void) {
}

/*
 * @routine 8003AB7C PakMeasureAnswer
 * WHAT IT DOES: Says that the pak is measured. Nothing is known to reach it.
 * HOW: Always 0.
 * Entry: nothing. Exit: 0.
 */
s32 PakMeasureAnswer(void) {
    return 0;
}

/*
 * @routine 8003AB84 PakMeasure
 * WHAT IT DOES: Measures how much is free on a pak and how many files it has.
 * HOW: Asks the machine. (The original measured the first pad's, whichever was asked for.)
 * Entry: the pad. Exit: the machine's last answer.
 */
s32 PakMeasure(u16 pad) {
    s32 most;
    s32 answer;

    answer = MachinePakOpen(pad);
    if (answer == 0) {
        answer = MachinePakSpace(pad, &pak_free_bytes);
        if (answer == 0) {
            answer = MachinePakNotes(pad, &most, &pak_note_count);
            if (answer != 0) {
                pak_note_count = 0;
            }
        } else {
            pak_free_bytes = 0;
        }
    }
    return answer;
}
