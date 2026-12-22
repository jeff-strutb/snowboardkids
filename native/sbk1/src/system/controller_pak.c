/* The Controller Pak: loading and saving a player's game, and listing, erasing
 * and counting the files on a pak. A game lies on the pak as the cartridge
 * wrote it, byte for byte, so that a save can go to a real pak and come from
 * one: here its numbers are turned into the host's order and back. */
#include "sbk.h"

#define PADS 4
#define FILES 16
#define COURSES 11
#define PLACES 5
#define TRIES 3

#define BLOCK_SIZE 256
#define FILE_SIZE 0x7900           /* what the file takes on the pak */
#define SAVE_SIZE 0x78E0           /* what is written of it */
#define FILE_BLOCKS (FILE_SIZE / BLOCK_SIZE)
#define SPARE_SAVED 8              /* of the spare bytes, how many are written */
#define GAME_CODE 0x4E534B45       /* NSKE */
#define COMPANY_CODE 0x4542        /* EB */

/* what a pad's pak is found to be, as the loading screen shows it */
enum {
    PAK_READY = 1,
    PAK_HAS_GAME = 2,
    PAK_UNREADABLE = 7,
    PAK_NO_FILE = 9,
    PAK_ABSENT = 10,
    PAK_NO_ROOM = 11,
    PAK_NO_NOTE = 12
};

extern u8 save_file_name[16];             /* the file's name on the pak */
extern u8 save_file_ext[4];              /* and its extension */
extern s32 save_file_numbers[PADS];          /* each pak's file number of the game */
extern s16 pak_findings[PADS];          /* what the pak is found to be */
extern u8 pak_tries[PADS];           /* failed tries */
extern u8 pak_done[PADS];           /* the pad is done with */
extern PakFile pak_notes[FILES];     /* the files on the first pak */
extern s32 pak_free_bytes;                /* its free bytes */
extern s32 pak_free_notes;                /* its free notes */

/* ---- the saved game as it lies on the pak ---- */

/* Goes through a saved game's numbers in the order they lie in, to the pak's bytes
 * or from them: a number of one, two or four bytes, the high one first. */
typedef struct SaveBytes {
    u8 *at;
    u8 write;               /* 1 to the bytes, 0 from them */
} SaveBytes;

static u32 SaveNumber(SaveBytes *b, u32 value, s32 size) {
    s32 i;

    if (b->write) {
        for (i = 0; i < size; i++) b->at[i] = value >> (8 * (size - 1 - i));
    } else {
        value = 0;
        for (i = 0; i < size; i++) value = value << 8 | b->at[i];
    }
    b->at += size;
    return value;
}

#define SAVE_NUMBER(b, field) ((field) = SaveNumber(b, (field), sizeof(field)))

static void SaveTimes(SaveBytes *b, RaceTime *times, s32 count) {
    s32 i;

    for (i = 0; i < count; i++) {
        SAVE_NUMBER(b, times[i].minutes);
        SAVE_NUMBER(b, times[i].seconds);
        SAVE_NUMBER(b, times[i].fraction);
    }
}

static void SaveByteList(SaveBytes *b, u8 *list, s32 count) {
    s32 i;

    for (i = 0; i < count; i++) SAVE_NUMBER(b, list[i]);
}

/*
 * WHAT IT DOES: Turns a saved game into the bytes on the pak, or back.
 * HOW: Field by field; the byte at 0x4D, which no field has, is zero.
 * Entry: the game; SAVE_SIZE bytes; write, 1 to the bytes and 0 from them. Exit:
 *   nothing.
 */
static void SaveConvert(SaveGame *save, u8 *bytes, u8 write) {
    SaveBytes b;
    u8 gap = 0;
    s32 i;

    b.at = bytes;
    b.write = write;
    SAVE_NUMBER(&b, save->checksum);
    SAVE_NUMBER(&b, save->money);
    for (i = 0; i < SAVE_COURSES; i++) SAVE_NUMBER(&b, save->prize_record[i]);
    SaveByteList(&b, save->best_place, SAVE_COURSES);
    for (i = 0; i < 12; i++) SAVE_NUMBER(&b, save->boards[i]);
    SAVE_NUMBER(&b, save->extras);
    SAVE_NUMBER(&b, save->courses_open);
    SAVE_NUMBER(&b, gap);
    SaveTimes(&b, save->trial_times[0], SAVE_COURSES * SAVE_PLACES);
    SaveTimes(&b, save->lap_times, SAVE_COURSES);
    SaveTimes(&b, save->speed_times[0], SAVE_COURSES * SAVE_PLACES);
    for (i = 0; i < SAVE_RUNS; i++) {
        SAVE_NUMBER(&b, save->runs[i].size);
        SAVE_NUMBER(&b, save->runs[i].start);
    }
    for (i = 0; i < SAVE_RUN_WORDS; i++) SAVE_NUMBER(&b, save->run_data[i]);
    for (i = 0; i < SAVE_COURSES * SAVE_PLACES; i++) SAVE_NUMBER(&b, save->trick_points[i / SAVE_PLACES][i % SAVE_PLACES]);
    SaveByteList(&b, save->trick_riders[0], SAVE_COURSES * SAVE_PLACES);
    SaveByteList(&b, save->trial_riders[0], SAVE_COURSES * SAVE_PLACES);
    SaveByteList(&b, save->shots[0], SAVE_COURSES * SAVE_PLACES);
    SaveByteList(&b, save->shot_riders[0], SAVE_COURSES * SAVE_PLACES);
    SaveByteList(&b, save->speed_riders[0], SAVE_COURSES * SAVE_PLACES);
    SAVE_NUMBER(&b, save->specials_on_sale);
    SaveByteList(&b, save->spare, SPARE_SAVED);
}

/*
 * WHAT IT DOES: Adds up a save's bytes after the sum itself.
 */
static s32 SaveSum(const u8 *bytes) {
    s32 i;
    s32 sum;

    sum = 0;
    for (i = 4; i < SAVE_SIZE; i++) {
        sum += bytes[i];
    }
    return sum;
}

/* ---- the pak ---- */

/*
 * WHAT IT DOES: Names the game's file, to look for it or make it.
 */
static void SaveFileName(PakFile *file) {
    file->file_size = FILE_SIZE;
    file->game_code = GAME_CODE;
    file->company_code = COMPANY_CODE;
    memcpy(file->ext_name, save_file_ext, sizeof(file->ext_name));
    memcpy(file->game_name, save_file_name, sizeof(file->game_name));
}

/*
 * @routine 80000C48 PakCheck
 * WHAT IT DOES: Looks what is in a pad's slot.
 * HOW: Opens the pak and turns the answer into what the loading screen shows.
 *   A Rumble Pak is never in the pak's place: a pad has both.
 * Entry: pad. Exit: nothing; pak_findings, and pak_done counts up when the pad
 *   needs no more looking at.
 */
void PakCheck(u16 pad) {
    s32 ret;

    ret = MachinePakOpen(pad);
    if (ret == 0) {
        pak_findings[pad] = PAK_READY;
    } else if (ret == MACHINE_PAK_DAMAGED) {
        pak_findings[pad] = PAK_UNREADABLE;
    } else {
        pak_findings[pad] = PAK_ABSENT;
    }
    if (ret != 0) {
        pak_done[pad]++;
    }
}

/*
 * @routine 80000DB4 PakFindGame
 * WHAT IT DOES: Looks for the game's file on a pad's pak.
 * HOW: When it is not there, looks whether one could be made: a free note and
 *   enough free blocks.
 * Entry: pad. Exit: nothing; pak_findings, save_file_numbers the file's number, and
 *   pak_done counts up when there is no file.
 */
void PakFindGame(u16 pad) {
    PakFile file;
    s32 ret;
    s32 max = FILES;
    s32 used = 0;
    s32 bytes = 0;

    SaveFileName(&file);
    MachinePakOpen(pad);
    ret = MachinePakFind(pad, &file, &save_file_numbers[pad]);
    if (ret == 0) {
        pak_findings[pad] = PAK_HAS_GAME;
    } else {
        MachinePakNotes(pad, &max, &used);
        if (used == FILES) {
            pak_findings[pad] = PAK_NO_NOTE;
        } else {
            MachinePakSpace(pad, &bytes);
            bytes /= BLOCK_SIZE;
            if (bytes < FILE_BLOCKS) {
                pak_findings[pad] = PAK_NO_ROOM;
            } else if (ret == MACHINE_PAK_INVALID) {
                pak_findings[pad] = PAK_NO_FILE;
            }
        }
    }
    if (ret != 0) {
        pak_done[pad]++;
    }
}

/*
 * @routine 80001010 PakLoadGame
 * WHAT IT DOES: Loads a player's game from the pak.
 * HOW: Reads the file, adds its bytes up against the sum it starts with and
 *   has the records looked over. When the sum is right but a record is not,
 *   the count of failed tries stays as it is.
 * Entry: pad. Exit: nothing; pak_tries is 0 after a good load and counts the
 *   failed tries; pak_done counts up after a good one or the third bad one.
 */
void PakLoadGame(u16 pad) {
    static u8 bytes[SAVE_SIZE];
    PakFile file;
    s32 ret;

    SaveFileName(&file);
    MachinePakOpen(pad);
    ret = MachinePakFind(pad, &file, &save_file_numbers[pad]);
    if (ret == 0) {
        ret = MachinePakRead(pad, save_file_numbers[pad], 0, SAVE_SIZE, bytes);
    }
    if (ret == 0) {
        SaveConvert(&save_records[pad], bytes, 0);
        if (SaveSum(bytes) == save_records[pad].checksum) {
            if (SaveValuesLookOver(pad) == 0) {
                pak_tries[pad] = 0;
            }
        } else {
            pak_tries[pad]++;
        }
    } else {
        pak_tries[pad]++;
    }
    if ((ret == 0 && pak_tries[pad] == 0) || pak_tries[pad] == TRIES) {
        pak_done[pad]++;
    }
}

/*
 * @routine 800012CC PakSaveGame
 * WHAT IT DOES: Saves a player's game on the pak.
 * HOW: Finds the file, or makes it, puts the sum of all bytes in front and
 *   writes it.
 * Entry: pad. Exit: nothing; pak_tries is 0 when it went well, else one more.
 */
void PakSaveGame(u16 pad) {
    static u8 bytes[SAVE_SIZE];
    PakFile file;
    s32 ret;

    SaveFileName(&file);
    MachinePakOpen(pad);
    ret = MachinePakFind(pad, &file, &save_file_numbers[pad]);
    if (ret == MACHINE_PAK_INVALID) {
        ret = MachinePakMake(pad, &file, &save_file_numbers[pad]);
    }
    if (ret == 0) {
        SaveConvert(&save_records[pad], bytes, 1);
        save_records[pad].checksum = SaveSum(bytes);
        SaveConvert(&save_records[pad], bytes, 1);
        ret = MachinePakWrite(pad, save_file_numbers[pad], 0, SAVE_SIZE, bytes);
    }
    if (ret == 0) {
        pak_tries[pad] = 0;
    } else {
        pak_tries[pad]++;
    }
}

/*
 * @routine 80001538 PakRepair
 * WHAT IT DOES: Repairs a pad's pak that cannot be read.
 * Entry: pad. Exit: nothing; pak_tries counts up when that failed.
 */
void PakRepair(u16 pad) {
    s32 ret;

    MachinePakOpen(pad);
    ret = MachinePakRepair(pad);
    if (ret == MACHINE_PAK_FAILED || ret == MACHINE_PAK_DAMAGED) {
        pak_tries[pad]++;
    }
}

/*
 * @routine 80001618 PakListFiles
 * WHAT IT DOES: Lists the files on the first pad's pak.
 * HOW: Asks for the state of each of the 16 notes. An empty place's entry stays
 *   as it was, so who erases a note clears its codes.
 * Entry: nothing. Exit: nothing; pak_notes.
 */
void PakListFiles(void) {
    s32 i;

    MachinePakOpen(0);
    for (i = 0; i < FILES; i++) {
        MachinePakState(0, i, &pak_notes[i]);
    }
}

/*
 * @routine 800016D8 PakEraseFile
 * WHAT IT DOES: Erases a file on the first pad's pak.
 * HOW: Takes the codes and names from the list PakListFiles made and tries up
 *   to three times.
 * Entry: file, its place in the list. Exit: nothing; pak_tries is 0 when it
 *   is gone, else counts the failed tries.
 */
void PakEraseFile(u16 file) {
    s32 i;

    MachinePakOpen(0);
    for (i = 0; i < TRIES; i++) {
        if (MachinePakErase(0, &pak_notes[file]) == 0) {
            pak_tries[0] = 0;
            break;
        }
        pak_tries[0]++;
    }
}

/*
 * @routine 80001858 PakMeasure
 * WHAT IT DOES: Measures the room on the first pad's pak.
 * HOW: Free bytes, and the notes it can hold less those in use.
 * Entry: nothing. Exit: nothing; pak_free_bytes free bytes, pak_free_notes free notes.
 */
void PakMeasure(void) {
    s32 max = FILES;
    s32 used = FILES;

    MachinePakOpen(0);
    MachinePakSpace(0, &pak_free_bytes);
    MachinePakNotes(0, &max, &used);
    pak_free_notes = max - used;
}

/*
 * @routine 80001904 SaveValuesLookOver
 * WHAT IT DOES: Looks a loaded game over for values the game never writes.
 * HOW: Checks the money, the prize records, the best places, the boards, the hidden
 *   rider and the open courses, but drops what it finds, so a wrong value there
 *   goes unseen. That hides two mistakes: it takes 100 or more coins in a prize
 *   record for wrong, though the game counts them to 99999, and a best place of
 *   2 or 3, though the game saves both. Only the walk is left in the ROM. Then
 *   has the records looked over.
 * Entry: pad. Exit: 1 when a record is wrong, else 0.
 */
u16 SaveValuesLookOver(s32 pad) {
    s32 i;
    s32 bad;

    bad = FALSE;
    if (save_records[pad].money < 0 || save_records[pad].money >= 1000000) {
        bad = TRUE;
    }
    for (i = 0; i < COURSES; i++) {
        if (save_records[pad].prize_record[i] < 0 || save_records[pad].prize_record[i] >= 100) {
            bad = TRUE;
        }
        if (save_records[pad].best_place[i] >= 2) {
            bad = TRUE;
        }
    }
    for (i = 0; i < 12; i++) {
        if (save_records[pad].boards[i] != -1 && (save_records[pad].boards[i] < 0 || save_records[pad].boards[i] >= 12)) {
            bad = TRUE;
        }
    }
    if (save_records[pad].extras >= 2) {
        bad = TRUE;
    }
    if (save_records[pad].courses_open >= 4) {
        bad = TRUE;
    }
    return SaveRecordsLookOver(pad);
}

/*
 * @routine 80001994 SaveRecordsLookOver
 * WHAT IT DOES: Looks the records of a loaded game over.
 * HOW: For every place on every course: times below 100 minutes, 60 seconds
 *   and 99 hundredths, one of six riders and one of fifteen boards beside each
 *   record, counts of at most 60 (30 on the tenth course), points below 10000.
 *   Goes on to the end after a wrong one.
 * Entry: pad. Exit: 1 when a value is out of its range, else 0.
 */
s32 SaveRecordsLookOver(s32 pad) {
    s32 row;
    s32 place;
    s32 bad;

    bad = FALSE;
    for (row = 0; row < COURSES; row++) {
        for (place = 0; place < PLACES; place++) {
            if (save_records[pad].trial_times[row][place].minutes < 0 || save_records[pad].trial_times[row][place].minutes >= 100) {
                bad = TRUE;
            }
            if (save_records[pad].trial_times[row][place].seconds < 0 || save_records[pad].trial_times[row][place].seconds >= 60) {
                bad = TRUE;
            }
            if (save_records[pad].trial_times[row][place].fraction < 0 || save_records[pad].trial_times[row][place].fraction >= 99 * 256 + 1) {
                bad = TRUE;
            }
            if ((save_records[pad].trial_riders[row][place] & 7) >= 6) {
                bad = TRUE;
            }
            if (((save_records[pad].trial_riders[row][place] >> 3) & 0xF) >= 15) {
                bad = TRUE;
            }
            if (save_records[pad].speed_times[row][place].minutes < 0 || save_records[pad].speed_times[row][place].minutes >= 100) {
                bad = TRUE;
            }
            if (save_records[pad].speed_times[row][place].seconds < 0 || save_records[pad].speed_times[row][place].seconds >= 60) {
                bad = TRUE;
            }
            if (save_records[pad].speed_times[row][place].fraction < 0 || save_records[pad].speed_times[row][place].fraction >= 99 * 256 + 1) {
                bad = TRUE;
            }
            if ((save_records[pad].speed_riders[row][place] & 7) >= 6) {
                bad = TRUE;
            }
            if (((save_records[pad].speed_riders[row][place] >> 3) & 0xF) >= 15) {
                bad = TRUE;
            }
            if (row == 9) {
                if (save_records[pad].shots[row][place] >= 31) {
                    bad = TRUE;
                }
            } else {
                if (save_records[pad].shots[row][place] >= 61) {
                    bad = TRUE;
                }
            }
            if ((save_records[pad].shot_riders[row][place] & 7) >= 6) {
                bad = TRUE;
            }
            if (((save_records[pad].shot_riders[row][place] >> 3) & 0xF) >= 15) {
                bad = TRUE;
            }
            if (save_records[pad].trick_points[row][place] >= 10000) {
                bad = TRUE;
            }
            if ((save_records[pad].trick_riders[row][place] & 7) >= 6) {
                bad = TRUE;
            }
            if (((save_records[pad].trick_riders[row][place] >> 3) & 0xF) >= 15) {
                bad = TRUE;
            }
        }
        if (save_records[pad].lap_times[row].minutes < 0 || save_records[pad].lap_times[row].minutes >= 100) {
            bad = TRUE;
        }
        if (save_records[pad].lap_times[row].seconds < 0 || save_records[pad].lap_times[row].seconds >= 60) {
            bad = TRUE;
        }
        if (save_records[pad].lap_times[row].fraction < 0 || save_records[pad].lap_times[row].fraction >= 99 * 256 + 1) {
            bad = TRUE;
        }
    }
    return bad;
}
