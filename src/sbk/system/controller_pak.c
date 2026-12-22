/* The Controller Pak: loading and saving a player's game, and listing, erasing
 * and counting the files on a pak. Each job comes twice: a call that posts the
 * command and waits, and the work itself, done by the controllers' thread. */
#include "sbk.h"
#include "save.h"

#define PADS 4
#define FILES 16
#define COURSES 11
#define PLACES 5
#define TRIES 3

#define BLOCK_SIZE 256
#define FILE_SIZE 0x7900           /* what the file takes on the pak */
#define SAVE_SIZE 0x78E0           /* what is written of it */
#define FILE_BLOCKS (FILE_SIZE / BLOCK_SIZE)
#define GAME_CODE 0x4E534B45       /* NSKE */
#define COMPANY_CODE 0x4542        /* EB */

#define PAK_READ 0
#define PAK_WRITE 1

#define PFS_ERR_NOPACK 1
#define PFS_ERR_NEW_PACK 2
#define PFS_ERR_CONTRFAIL 4
#define PFS_ERR_INVALID 5
#define PFS_ERR_ID_FATAL 10
#define PFS_ERR_DEVICE 11

/* the commands of the controllers' thread */
enum {
    PAK_INIT = 0x20,
    PAK_FIND = 0x30,
    PAK_LOAD = 0x40,
    PAK_SAVE = 0x50,
    PAK_REPAIR = 0x60,
    PAK_LIST = 0xA0,
    PAK_DELETE = 0xB0,
    PAK_SPACE = 0xC0
};

/* what a pad's pak is found to be, as the loading screen shows it */
enum {
    PAK_READY = 1,
    PAK_HAS_GAME = 2,
    PAK_UNREADABLE = 7,
    PAK_NO_FILE = 9,
    PAK_ABSENT = 10,
    PAK_NO_ROOM = 11,
    PAK_NO_NOTE = 12,
    PAK_IS_RUMBLE = 16
};

typedef struct {
    s32 words[0x1A];
} OSPfs; /* 0x68 */

typedef struct {
    u32 file_size;
    u32 game_code;
    u16 company_code;
    u8 ext_name[4];
    u8 game_name[16];
} OSPfsState; /* 0x20 */

extern u8 save_file_name[16];             /* the file's name on the pak */
extern u8 save_file_ext[4];              /* and its extension */
extern OSMesgQueue controllers_commands;        /* the thread's commands */
extern OSMesgQueue controllers_replies;        /* its replies */
extern OSMesgQueue controllers_events;        /* the controller port's events */
extern s32 save_file_numbers[PADS];          /* each pak's file number of the game */
extern OSPfs controller_paks[PADS];
extern OSPfsState save_file_state;         /* the file looked for */
extern u8 pad_has_rumble[PADS];           /* the pad has a Rumble Pak */
extern s16 pak_findings[PADS];          /* what the pak is found to be */
extern u8 pak_tries[PADS];           /* failed tries */
extern u8 pak_done[PADS];           /* the pad is done with */
extern OSPfsState pak_notes[FILES];  /* the files on the first pak */
extern s32 pak_free_bytes;                /* its free bytes */
extern s32 pak_free_notes;                /* its free notes */

s32 osPfsInitPak(OSMesgQueue *queue, OSPfs *pfs, s32 channel);
s32 osPfsFindFile(OSPfs *pfs, u16 company, u32 game, u8 *name, u8 *ext, s32 *file);
s32 osPfsAllocateFile(OSPfs *pfs, u16 company, u32 game, u8 *name, u8 *ext, s32 size, s32 *file);
s32 osPfsReadWriteFile(OSPfs *pfs, s32 file, u8 flag, s32 offset, s32 size, u8 *data);
s32 osPfsDeleteFile(OSPfs *pfs, u16 company, u32 game, u8 *name, u8 *ext);
s32 osPfsFileState(OSPfs *pfs, s32 file, OSPfsState *state);
s32 osPfsNumFiles(OSPfs *pfs, s32 *max, s32 *used);
s32 osPfsFreeBlocks(OSPfs *pfs, s32 *bytes);
s32 osPfsRepairId(OSPfs *pfs);

u16 SaveValuesLookOver(s32 pad);
s32 SaveRecordsLookOver(s32 pad);

/*
 * @routine 80000C48 PakCheck
 * WHAT IT DOES: Has a pad's Controller Pak looked at and waits for it.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: pad. Exit: nothing; pak_findings what it is.
 */
void PakCheck(u16 pad) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)(pad + PAK_INIT), OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 80000C94 PakCheckDo
 * WHAT IT DOES: Looks what is in a pad's slot.
 * HOW: Sets the pak up, once more when it was changed, and turns the answer
 *   into what the loading screen shows. A pak without a file system may be a
 *   Rumble Pak.
 * Entry: pad. Exit: nothing; pak_findings, and pak_done counts up when the pad
 *   needs no more looking at.
 */
void PakCheckDo(u16 pad) {
    u32 ret;

    ret = osPfsInitPak(&controllers_events, &controller_paks[pad], pad);
    if (ret == PFS_ERR_NEW_PACK) {
        ret = osPfsInitPak(&controllers_events, &controller_paks[pad], pad);
    }
    if (ret == 0) {
        pak_findings[pad] = PAK_READY;
    }
    if (ret == PFS_ERR_NOPACK || ret == PFS_ERR_DEVICE) {
        pak_findings[pad] = PAK_ABSENT;
    }
    if (ret == PFS_ERR_ID_FATAL) {
        if (pad_has_rumble[pad] == 1) {
            pak_findings[pad] = PAK_IS_RUMBLE;
        } else {
            pak_findings[pad] = PAK_UNREADABLE;
        }
    }
    if (ret != 0) {
        pak_done[pad]++;
    }
}

/*
 * @routine 80000DB4 PakFindGame
 * WHAT IT DOES: Has the game's file looked for on a pad's pak and waits for it.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: pad. Exit: nothing; pak_findings what was found.
 */
void PakFindGame(u16 pad) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)(pad + PAK_FIND), OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 80000E00 PakFindGameDo
 * WHAT IT DOES: Looks for the game's file on a pad's pak.
 * HOW: When it is not there, looks whether one could be made: a free note and
 *   enough free blocks.
 * Entry: pad. Exit: nothing; pak_findings, save_file_numbers the file's number, and
 *   pak_done counts up when there is no file.
 */
void PakFindGameDo(u16 pad) {
    s32 ret;
    s32 max;
    s32 used;
    s32 bytes;
    s32 i;

    save_file_state.file_size = FILE_SIZE;
    save_file_state.game_code = GAME_CODE;
    save_file_state.company_code = COMPANY_CODE;
    for (i = 0; i < 4; i++) {
        save_file_state.ext_name[i] = save_file_ext[i];
    }
    for (i = 0; i < 16; i++) save_file_state.game_name[i] = save_file_name[i];
    osPfsInitPak(&controllers_events, &controller_paks[pad], pad);
    ret = osPfsFindFile(&controller_paks[pad], save_file_state.company_code, save_file_state.game_code, save_file_state.game_name, save_file_state.ext_name, &save_file_numbers[pad]);
    if (ret == 0) {
        pak_findings[pad] = PAK_HAS_GAME;
    } else {
        osPfsNumFiles(&controller_paks[pad], &max, &used);
        if (used == FILES) {
            pak_findings[pad] = PAK_NO_NOTE;
        } else {
            osPfsFreeBlocks(&controller_paks[pad], &bytes);
            bytes /= BLOCK_SIZE;
            if (bytes < FILE_BLOCKS) {
                pak_findings[pad] = PAK_NO_ROOM;
            } else if (ret == PFS_ERR_INVALID) {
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
 * WHAT IT DOES: Has a player's game loaded from the pak and waits for it.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: pad. Exit: nothing; pak_tries is 0 when it was read well.
 */
void PakLoadGame(u16 pad) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)(pad + PAK_LOAD), OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 8000105C PakLoadGameDo
 * WHAT IT DOES: Loads a player's game from the pak.
 * HOW: Reads the file, adds its bytes up against the sum it starts with and
 *   has the records looked over. When the sum is right but a record is not,
 *   the count of failed tries stays as it is.
 * Entry: pad. Exit: nothing; pak_tries is 0 after a good load and counts the
 *   failed tries; pak_done counts up after a good one or the third bad one.
 */
void PakLoadGameDo(u16 pad) {
    s32 i;
    s32 sum;
    s32 ret;
    u16 bad = FALSE;
    u8 *bytes;
    s32 unused;

    osPfsInitPak(&controllers_events, &controller_paks[pad], pad);
    save_file_state.game_code = GAME_CODE;
    save_file_state.company_code = COMPANY_CODE;
    for (i = 0; i < 4; i++) {
        save_file_state.ext_name[i] = save_file_ext[i];
    }
    for (i = 0; i < 16; i++) {
        save_file_state.game_name[i] = save_file_name[i];
    }
    osPfsFindFile(&controller_paks[pad], save_file_state.company_code, save_file_state.game_code, save_file_state.game_name, save_file_state.ext_name, &save_file_numbers[pad]);
    ret = osPfsReadWriteFile(&controller_paks[pad], save_file_numbers[pad], PAK_READ, 0, SAVE_SIZE, (u8 *)&save_records[pad]);
    if (ret == 0) {
        sum = 0;
        bytes = (u8 *)&save_records[pad] + 4;
        for (i = 4; i < SAVE_SIZE; i++) {
            sum += *bytes++;
        }
        if (sum != save_records[pad].checksum) {
            bad = TRUE;
        }
        if (!bad) {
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
 * WHAT IT DOES: Has a player's game saved on the pak and waits for it.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: pad. Exit: nothing; pak_tries is 0 when it was written well.
 */
void PakSaveGame(u16 pad) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)(pad + PAK_SAVE), OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 80001318 PakSaveGameDo
 * WHAT IT DOES: Saves a player's game on the pak.
 * HOW: Finds the file, or makes it, puts the sum of all bytes in front and
 *   writes it.
 * Entry: pad. Exit: nothing; pak_tries is 0 when it went well, else one more.
 */
void PakSaveGameDo(u16 pad) {
    s32 i;
    s32 sum;
    s32 ret;
    u8 *bytes;
    s32 unused[2];

    save_file_state.file_size = FILE_SIZE;
    save_file_state.game_code = GAME_CODE;
    save_file_state.company_code = COMPANY_CODE;
    for (i = 0; i < 4; i++) {
        save_file_state.ext_name[i] = save_file_ext[i];
    }
    for (i = 0; i < 16; i++) {
        save_file_state.game_name[i] = save_file_name[i];
    }
    osPfsInitPak(&controllers_events, &controller_paks[pad], pad);
    ret = osPfsFindFile(&controller_paks[pad], save_file_state.company_code, save_file_state.game_code, save_file_state.game_name, save_file_state.ext_name, &save_file_numbers[pad]);
    if (ret == PFS_ERR_INVALID) {
        osPfsAllocateFile(&controller_paks[pad], save_file_state.company_code, save_file_state.game_code, save_file_state.game_name, save_file_state.ext_name, FILE_SIZE, &save_file_numbers[pad]);
    }
    sum = 0;
    bytes = (u8 *)&save_records[pad] + 4;
    for (i = 4; i < SAVE_SIZE; i++) {
        sum += *bytes++;
    }
    save_records[pad].checksum = sum;
    ret = osPfsReadWriteFile(&controller_paks[pad], save_file_numbers[pad], PAK_WRITE, 0, SAVE_SIZE, (u8 *)&save_records[pad]);
    if (ret == 0) {
        pak_tries[pad] = 0;
    } else {
        pak_tries[pad]++;
    }
}

/*
 * @routine 80001538 PakRepair
 * WHAT IT DOES: Has a pad's broken pak repaired and waits for it.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: pad. Exit: nothing; pak_tries counts up when it failed.
 */
void PakRepair(u16 pad) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)(pad + PAK_REPAIR), OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 80001584 PakRepairDo
 * WHAT IT DOES: Repairs a pad's pak whose file system cannot be read.
 * HOW: Sets it up, whatever that says, and lets the library write a new ID.
 * Entry: pad. Exit: nothing; pak_tries counts up when that failed.
 */
void PakRepairDo(u16 pad) {
    s32 ret;

    osPfsInitPak(&controllers_events, &controller_paks[pad], pad);
    ret = osPfsRepairId(&controller_paks[pad]);
    if (ret == PFS_ERR_CONTRFAIL || ret == PFS_ERR_ID_FATAL) {
        pak_tries[pad]++;
    }
}

/*
 * @routine 80001618 PakListFiles
 * WHAT IT DOES: Has the files on the first pad's pak listed and waits for it.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: nothing. Exit: nothing; pak_notes the files.
 */
void PakListFiles(void) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)PAK_LIST, OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 8000165C PakListFilesDo
 * WHAT IT DOES: Lists the files on the first pad's pak.
 * HOW: Asks for the state of each of the 16 notes.
 * Entry: nothing. Exit: nothing; pak_notes.
 */
void PakListFilesDo(void) {
    s32 i;

    osPfsInitPak(&controllers_events, &controller_paks[0], 0);
    for (i = 0; i < FILES; i++) {
        osPfsFileState(&controller_paks[0], i, &pak_notes[i]);
    }
}

/*
 * @routine 800016D8 PakEraseFile
 * WHAT IT DOES: Has a file on the first pad's pak erased and waits for it.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: file. Exit: nothing; pak_tries is 0 when it is gone.
 */
void PakEraseFile(u16 file) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)(file + PAK_DELETE), OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 80001724 PakEraseFileDo
 * WHAT IT DOES: Erases a file on the first pad's pak.
 * HOW: Takes the codes and names from the list PakListFilesDo made and tries up
 *   to three times.
 * Entry: file, its place in the list. Exit: nothing; pak_tries is 0 when it
 *   is gone, else counts the failed tries.
 */
void PakEraseFileDo(u16 file) {
    s32 i;
    s32 ret;
    u16 company;
    u32 game;
    u8 name[16];
    u8 ext[4];

    osPfsInitPak(&controllers_events, &controller_paks[0], 0);
    company = pak_notes[file].company_code;
    game = pak_notes[file].game_code;
    for (i = 0; i < 16; i++) {
        name[i] = pak_notes[file].game_name[i];
    }
    for (i = 0; i < 4; i++) {
        ext[i] = pak_notes[file].ext_name[i];
    }
    for (i = 0; i < TRIES; i++) {
        ret = osPfsDeleteFile(&controller_paks[0], company, game, name, ext);
        if (ret == 0) {
            pak_tries[0] = 0;
            break;
        }
        pak_tries[0]++;
    }
}

/*
 * @routine 80001858 PakMeasure
 * WHAT IT DOES: Has the first pad's pak measured and waits for it.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: nothing. Exit: nothing; pak_free_bytes and pak_free_notes.
 */
void PakMeasure(void) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)PAK_SPACE, OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 8000189C PakMeasureDo
 * WHAT IT DOES: Measures the room on the first pad's pak.
 * HOW: Free bytes, and the notes it can hold less those in use.
 * Entry: nothing. Exit: nothing; pak_free_bytes free bytes, pak_free_notes free notes.
 */
void PakMeasureDo(void) {
    s32 unused;
    s32 max;
    s32 used;

    osPfsInitPak(&controllers_events, &controller_paks[0], 0);
    osPfsFreeBlocks(&controller_paks[0], &pak_free_bytes);
    osPfsNumFiles(&controller_paks[0], &max, &used);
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
