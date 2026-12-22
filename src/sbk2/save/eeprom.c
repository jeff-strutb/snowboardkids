/* The saved games in the cartridge's EEPROM. Each job comes in three: a call
 * that posts the command, one that takes the answer, and the work itself, done
 * by the controllers' thread. */
#include "sbk2.h"

#define COMMANDS 15
#define SAVE_SIZE 0x58
#define SAVE_BLOCKS 16     /* EEPROM blocks from one saved game to the next */
#define EEPROM_SIZE 0x200

/* the commands of the controllers' thread */
enum {
    EEPROM_PROBE = 0xD0,
    EEPROM_READ = 0xE0,
    EEPROM_WRITE = 0xF0,
    EEPROM_WRITE_ALL = 0x140
};

typedef struct {
    /* 0x0 */ u16 command;
    /* 0x2 */ u16 file;
    /* 0x4 */ void *data;
} Command; /* 0x8 */

typedef struct {
    /* 0x00 */ u8 unk0[8];
    /* 0x08 */ s32 sum; /* of all its bytes, taken while this is 0 */
    /* 0x0C */ u8 unkC[0x4C];
} SavedGame; /* 0x58 */

extern s16 pads_next_command;         /* the next free command */
extern u8 pads_command_running;          /* a command is under way */
extern OSMesgQueue pads_commands; /* the thread's commands */
extern OSMesgQueue pads_save_answers; /* its answers */
extern Command pads_command_list[COMMANDS];
extern SavedGame *saved_game;  /* the game being played */
extern OSMesgQueue pads_port_events; /* the controller port's events */

s32 osEepromProbe(OSMesgQueue *queue);
s32 osEepromLongRead(OSMesgQueue *queue, u8 block, u8 *data, s32 size);
s32 osEepromLongWrite(OSMesgQueue *queue, u8 block, u8 *data, s32 size);

/*
 * @routine 8003B0E8 EepromLookAsk
 * WHAT IT DOES: Has the EEPROM looked for.
 * HOW: Posts the command; EepromLookAnswer gives the answer.
 * Entry: nothing. Exit: nothing.
 */
void EepromLookAsk(void) {
    pads_command_running = 1;
    pads_command_list[pads_next_command].command = EEPROM_PROBE;
    osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
    pads_next_command++;
    if (pads_next_command >= COMMANDS) {
        pads_next_command = 0;
    }
}

/*
 * @routine 8003B170 EepromLookAnswer
 * WHAT IT DOES: Says whether an EEPROM was found.
 * HOW: Takes the answer if it has come.
 * Entry: nothing. Exit: -1 while there is no answer, 0 for none, else its kind.
 */
s32 EepromLookAnswer(void) {
    s32 answer = -1;
    OSMesg reply = NULL;

    if (osRecvMesg(&pads_save_answers, &reply, OS_MESG_NOBLOCK) == 0) {
        answer = (s32)reply;
        pads_command_running = 0;
    }
    return answer;
}

/*
 * @routine 8003B1C0 EepromLook
 * WHAT IT DOES: Looks for the EEPROM.
 * HOW: Posts what the library says.
 * Entry: nothing. Exit: nothing.
 */
void EepromLook(void) {
    osSendMesg(&pads_save_answers, (OSMesg)osEepromProbe(&pads_port_events), OS_MESG_BLOCK);
}

/*
 * @routine 8003B1F4 EepromReadAsk
 * WHAT IT DOES: Has a saved game read.
 * HOW: Posts the command; EepromReadAnswer gives the answer.
 * Entry: its slot, where it goes. Exit: nothing.
 */
void EepromReadAsk(u8 slot, void *data) {
    pads_command_running = 1;
    pads_command_list[pads_next_command].command = EEPROM_READ + slot;
    pads_command_list[pads_next_command].data = data;
    osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
    pads_next_command++;
    if (pads_next_command >= COMMANDS) {
        pads_next_command = 0;
    }
}

/*
 * @routine 8003B28C EepromReadAnswer
 * WHAT IT DOES: Says how the reading went.
 * HOW: Takes the answer if it has come.
 * Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else the library's error.
 */
s32 EepromReadAnswer(void) {
    s32 answer = -1;
    OSMesg reply = NULL;

    if (osRecvMesg(&pads_save_answers, &reply, OS_MESG_NOBLOCK) == 0) {
        answer = (s32)reply;
        pads_command_running = 0;
    }
    return answer;
}

/*
 * @routine 8003B2DC EepromRead
 * WHAT IT DOES: Reads a saved game.
 * HOW: The games lie 16 blocks apart. Posts what the library says.
 * Entry: its slot, where it goes. Exit: nothing.
 */
void EepromRead(u8 slot, u8 *data) {
    u8 block;

    block = slot * SAVE_BLOCKS;
    osSendMesg(&pads_save_answers, (OSMesg)osEepromLongRead(&pads_port_events, block, data, SAVE_SIZE), OS_MESG_BLOCK);
}

/*
 * @routine 8003B324 EepromSaveAsk
 * WHAT IT DOES: Has the game being played saved.
 * HOW: Posts the command; EepromSaveAnswer gives the answer.
 * Entry: the slot. Exit: nothing.
 */
void EepromSaveAsk(u8 slot) {
    pads_command_running = 1;
    pads_command_list[pads_next_command].command = EEPROM_WRITE + slot;
    osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
    pads_next_command++;
    if (pads_next_command >= COMMANDS) {
        pads_next_command = 0;
    }
}

/*
 * @routine 8003B3B0 EepromSaveAnswer
 * WHAT IT DOES: Says how the saving went.
 * HOW: Takes the answer if it has come.
 * Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else the library's error.
 */
s32 EepromSaveAnswer(void) {
    s32 answer = -1;
    OSMesg reply = NULL;

    if (osRecvMesg(&pads_save_answers, &reply, OS_MESG_NOBLOCK) == 0) {
        answer = (s32)reply;
        pads_command_running = 0;
    }
    return answer;
}

/*
 * @routine 8003B400 EepromSave
 * WHAT IT DOES: Saves the game being played.
 * HOW: Adds its bytes up with the sum at 0, puts the sum in and writes it. Posts what the library says.
 * Entry: the slot. Exit: nothing.
 */
void EepromSave(u8 slot) {
    u8 *data = (u8 *)saved_game;
    s32 size = SAVE_SIZE;
    s32 sum = 0;
    s32 i;
    u8 block;

    saved_game->sum = 0;
    for (i = 0; i < size; i++) {
        sum += *data++;
    }
    saved_game->sum = sum;
    block = slot * SAVE_BLOCKS;
    osSendMesg(&pads_save_answers, (OSMesg)osEepromLongWrite(&pads_port_events, block, (u8 *)saved_game, size), OS_MESG_BLOCK);
}

/*
 * @routine 8003B47C EepromWriteAllAsk
 * WHAT IT DOES: Has the whole EEPROM written.
 * HOW: Posts the command; EepromWriteAllAnswer gives the answer.
 * Entry: what to write. Exit: nothing.
 */
void EepromWriteAllAsk(void *data) {
    pads_command_running = 1;
    pads_command_list[pads_next_command].command = EEPROM_WRITE_ALL;
    pads_command_list[pads_next_command].data = data;
    osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
    pads_next_command++;
    if (pads_next_command >= COMMANDS) {
        pads_next_command = 0;
    }
}

/*
 * @routine 8003B510 EepromWriteAllAnswer
 * WHAT IT DOES: Says how writing the whole EEPROM went.
 * HOW: Takes the answer if it has come.
 * Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else the library's error.
 */
s32 EepromWriteAllAnswer(void) {
    s32 answer = -1;
    OSMesg reply = NULL;

    if (osRecvMesg(&pads_save_answers, &reply, OS_MESG_NOBLOCK) == 0) {
        answer = (s32)reply;
        pads_command_running = 0;
    }
    return answer;
}

/*
 * @routine 8003B560 EepromWriteAll
 * WHAT IT DOES: Writes the whole EEPROM.
 * HOW: Posts what the library says.
 * Entry: what to write. Exit: nothing.
 */
void EepromWriteAll(u8 *data) {
    osSendMesg(&pads_save_answers, (OSMesg)osEepromLongWrite(&pads_port_events, 0, data, EEPROM_SIZE), OS_MESG_BLOCK);
}
