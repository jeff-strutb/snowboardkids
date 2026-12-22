/* The Controller Pak: the part of the work done by the controllers' thread.
 * Every job answers on the paks' queue. The calls that would ask for these jobs
 * were emptied before the game was finished, so none of them is ever asked for. */
#include "sbk2.h"

#define PADS 4
#define FILES 16
#define BLOCK_SIZE 256
#define SIZE_STEP 32

#define PAK_READ 0
#define PAK_WRITE 1

#define PFS_ERR_NEW_PACK 2
#define PFS_ERR_INVALID 5

/* the answers this file adds to the library's */
#define PAK_NO_NOTE 12
#define PAK_NO_ROOM 13
#define PAK_BAD_FILE 14
#define PAK_BAD_SIZE 15

typedef struct {
    s32 words[0x1A];
} OSPfs; /* 0x68 */

typedef struct {
    /* 0x00 */ u32 file_size;
    /* 0x04 */ u32 game_code;
    /* 0x08 */ u16 company_code;
    /* 0x0A */ u8 ext_name[4];
    /* 0x0E */ u8 game_name[16];
} OSPfsState; /* 0x20 */

/* A file on a pak, as asked for and as listed. */
typedef struct {
    /* 0x00 */ u32 size;
    /* 0x04 */ u32 game;
    /* 0x08 */ u16 company;
    /* 0x0A */ u8 name[16];
    /* 0x1A */ u8 ext[4];
    /* 0x20 */ u8 *data; /* begins with the sum of the bytes after it */
} PakFile; /* 0x24 */

/* The names a file is looked for by. */
typedef struct {
    /* 0x0 */ s32 size; /* what it takes on the pak */
    /* 0x4 */ u32 game;
} FileKind;

typedef struct {
    /* 0x0 */ u16 company;
    /* 0x2 */ u8 ext[4];
    /* 0x6 */ u8 name[16];
} FileName;

extern FileKind pak_file_kind;
extern FileName pak_file_name;
extern s32 pak_file_numbers[PADS];   /* its number on each pak */
extern OSMesgQueue pads_save_answers; /* the answers */
extern OSPfs pak_files[PADS];
extern s32 pak_file_count;         /* files on the pak */
extern s32 pak_free_bytes;         /* free bytes on the pak */
extern OSMesgQueue pads_port_events; /* the controller port's events */

s32 osPfsInitPak(OSMesgQueue *queue, OSPfs *pfs, s32 channel);
s32 osPfsFindFile(OSPfs *pfs, u16 company, u32 game, u8 *name, u8 *ext, s32 *file);
s32 osPfsAllocateFile(OSPfs *pfs, u16 company, u32 game, u8 *name, u8 *ext, s32 size, s32 *file);
s32 osPfsReadWriteFile(OSPfs *pfs, s32 file, u8 flag, s32 offset, s32 size, u8 *data);
s32 osPfsDeleteFile(OSPfs *pfs, u16 company, u32 game, u8 *name, u8 *ext);
s32 osPfsFileState(OSPfs *pfs, s32 file, OSPfsState *state);
s32 osPfsNumFiles(OSPfs *pfs, s32 *max, s32 *used);
s32 osPfsFreeBlocks(OSPfs *pfs, s32 *bytes);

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
 * HOW: Once more when the pak was changed.
 * Entry: the pad. Exit: nothing; the library's answer is posted.
 */
void PakSetup(u16 pad) {
    s32 answer;

    answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    if (answer == PFS_ERR_NEW_PACK) {
        answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    }
    osSendMesg(&pads_save_answers, (OSMesg)answer, OS_MESG_BLOCK);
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
 * Entry: the pad, the file asked for. Exit: nothing; 0 or what went wrong is posted.
 */
void PakLoad(u16 pad, PakFile *file) {
    s32 max;
    s32 used;
    s32 bytes;
    s32 answer;
    s32 i;
    s32 sum;
    u8 *data;
    u16 blocks;

    answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    if (answer == PFS_ERR_NEW_PACK) {
        answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    }
    if (answer == 0) {
        if ((file->size & (SIZE_STEP - 1)) == 0) {
            blocks = (file->size >> 8) + 1;
            if ((file->size & (BLOCK_SIZE - 1)) == 0) {
                blocks = file->size >> 8;
            }
            pak_file_kind.game = file->game;
            pak_file_name.company = file->company;
            for (i = 0; i < 4; i++) {
                pak_file_name.ext[i] = file->ext[i];
            }
            for (i = 0; i < 16; i++) {
                pak_file_name.name[i] = file->name[i];
            }
            answer = osPfsFindFile(&pak_files[pad], pak_file_name.company, pak_file_kind.game, pak_file_name.name,
                                   pak_file_name.ext, &pak_file_numbers[pad]);
            if (answer == 0) {
                if (osPfsReadWriteFile(&pak_files[pad], pak_file_numbers[pad], PAK_READ, 0, file->size, file->data) == 0) {
                    sum = 0;
                    data = file->data;
                    data += 4;
                    for (i = 4; i < (s32)file->size; i++) {
                        sum += *data++;
                    }
                    if (sum != *(s32 *)file->data) {
                        answer = PAK_BAD_FILE;
                    } else {
                        answer = 0;
                    }
                } else {
                    answer = PAK_BAD_FILE;
                }
            } else {
                osPfsNumFiles(&pak_files[pad], &max, &used);
                if (used == FILES) {
                    answer = PAK_NO_NOTE;
                } else {
                    osPfsFreeBlocks(&pak_files[pad], &bytes);
                    bytes /= BLOCK_SIZE;
                    if (bytes < blocks) {
                        answer = PAK_NO_ROOM;
                    }
                }
            }
        } else {
            answer = PAK_BAD_SIZE;
        }
    }
    osSendMesg(&pads_save_answers, (OSMesg)answer, OS_MESG_BLOCK);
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
 * HOW: Finds it by its names. When it is not there and a note and enough blocks are free, makes it; how
 *      that went is not looked at. Then puts the sum of the bytes in front and writes them.
 * Entry: the pad, the file. Exit: nothing; 0 or what went wrong is posted.
 */
void PakSave(u16 pad, PakFile *file) {
    s32 max;
    s32 used;
    s32 bytes;
    s32 answer;
    s32 i;
    s32 sum;
    u8 *data;
    u16 blocks;

    answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    if (answer == PFS_ERR_NEW_PACK) {
        answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    }
    if (answer == 0) {
        blocks = (file->size >> 8) + 1;
        if ((file->size & (BLOCK_SIZE - 1)) == 0) {
            blocks = file->size >> 8;
        }
        pak_file_kind.size = blocks << 8;
        pak_file_kind.game = file->game;
        pak_file_name.company = file->company;
        for (i = 0; i < 4; i++) {
            pak_file_name.ext[i] = file->ext[i];
        }
        for (i = 0; i < 16; i++) {
            pak_file_name.name[i] = file->name[i];
        }
        answer = osPfsFindFile(&pak_files[pad], pak_file_name.company, pak_file_kind.game, pak_file_name.name, pak_file_name.ext,
                               &pak_file_numbers[pad]);
        if (answer == PFS_ERR_INVALID) {
            osPfsNumFiles(&pak_files[pad], &max, &used);
            answer = 0;
            if (used == FILES) {
                answer = PAK_NO_NOTE;
            } else {
                osPfsFreeBlocks(&pak_files[pad], &bytes);
                bytes /= BLOCK_SIZE;
                if (bytes < blocks) {
                    answer = PAK_NO_ROOM;
                }
            }
            if (answer == 0) {
                osPfsAllocateFile(&pak_files[pad], pak_file_name.company, pak_file_kind.game, pak_file_name.name, pak_file_name.ext,
                                  pak_file_kind.size, &pak_file_numbers[pad]);
            }
        }
        if (answer == 0) {
            if (file->size & (SIZE_STEP - 1)) {
                answer = PAK_BAD_SIZE;
            } else {
                sum = 0;
                data = file->data;
                data += 4;
                for (i = 4; i < (s32)file->size; i++) {
                    sum += *data++;
                }
                *(s32 *)file->data = sum;
                answer = osPfsReadWriteFile(&pak_files[pad], pak_file_numbers[pad], PAK_WRITE, 0, file->size, file->data);
            }
        }
    }
    osSendMesg(&pads_save_answers, (OSMesg)answer, OS_MESG_BLOCK);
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
 * Entry: the pad, the list. Exit: nothing; 0 or why the pak was not ready is posted.
 */
void PakList(u16 pad, PakFile *list) {
    OSPfsState state;
    s32 answer;
    s32 i;
    s32 j;

    answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    if (answer == 0) {
        for (i = 0; i < FILES; i++) {
            if (osPfsFileState(&pak_files[pad], i, &state) != 0) {
                list[pad * FILES + i].game = 0;
                list[pad * FILES + i].company = 0;
            } else {
                list[pad * FILES + i].size = state.file_size;
                list[pad * FILES + i].game = state.game_code;
                list[pad * FILES + i].company = state.company_code;
                for (j = 0; j < 16; j++) {
                    list[pad * FILES + i].name[j] = state.game_name[j];
                }
                for (j = 0; j < 4; j++) {
                    list[pad * FILES + i].ext[j] = state.ext_name[j];
                }
            }
        }
        answer = 0;
    }
    osSendMesg(&pads_save_answers, (OSMesg)answer, OS_MESG_BLOCK);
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
 * Entry: the pad, the file's place in the list, the list. Exit: nothing; the library's answer is posted.
 */
void PakEraseListed(u16 pad, u16 number, PakFile *list) {
    s32 answer;

    answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    if (answer == 0) {
        answer = osPfsDeleteFile(&pak_files[pad], list[pad * FILES + number].company,
                                 list[pad * FILES + number].game, list[pad * FILES + number].name,
                                 list[pad * FILES + number].ext);
        if (answer == 0) {
            list[pad * FILES + number].company = 0;
            list[pad * FILES + number].game = 0;
            list[pad * FILES + number].size = 0;
        }
    }
    osSendMesg(&pads_save_answers, (OSMesg)answer, OS_MESG_BLOCK);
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
 * Entry: the pad, the file. Exit: nothing; the library's answer is posted.
 */
void PakErase(u16 pad, PakFile *file) {
    s32 answer;

    answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    if (answer == 0) {
        answer = osPfsDeleteFile(&pak_files[pad], file->company, file->game, file->name, file->ext);
        if (answer == 0) {
            file->company = 0;
            file->game = 0;
        }
    }
    osSendMesg(&pads_save_answers, (OSMesg)answer, OS_MESG_BLOCK);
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
 * HOW: Sets up the pak asked for, but then always measures the first pad's.
 * Entry: the pad. Exit: nothing; the library's last answer is posted.
 */
void PakMeasure(u16 pad) {
    s32 max;
    s32 answer;

    answer = osPfsInitPak(&pads_port_events, &pak_files[pad], pad);
    if (answer == 0) {
        answer = osPfsFreeBlocks(&pak_files[0], &pak_free_bytes);
        if (answer == 0) {
            answer = osPfsNumFiles(&pak_files[0], &max, &pak_file_count);
            if (answer != 0) {
                pak_file_count = 0;
            }
        } else {
            pak_free_bytes = 0;
        }
    }
    osSendMesg(&pads_save_answers, (OSMesg)answer, OS_MESG_BLOCK);
}
