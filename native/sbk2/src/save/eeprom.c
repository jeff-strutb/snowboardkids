/* The saved games. They are in a file of the player's, with the bytes that the cartridge's
 * own memory held: numbers lie high byte first. Each job comes in two: a call that does it
 * and keeps the answer, and one that takes the answer. */
#include "sbk2.h"

#define SAVE_SIZE 0x58
#define SAVE_APART 0x80     /* bytes from one saved game to the next */
#define EEPROM_KIND 1       /* the smaller of the two the console knew */
#define EEPROM_FAILED (-2)

static s32 save_answer = -1;    /* how the last job went, until that is asked */

static s32 AnswerTake(void) {
    s32 answer;

    answer = save_answer;
    save_answer = -1;
    return answer;
}

/* a number's bytes the other way round, in place */
static void NumberTurn(s32 *number) {
    *number = (s32)__builtin_bswap32((u32)*number);
}

/* a saved game between the host's numbers and the file's */
static void SaveTurn(SaveData *data) {
    NumberTurn(&data->checksum);
    NumberTurn(&data->money);
}

/*
 * @routine 8003B0E8 EepromLookAsk
 * @routine 8003B1C0 EepromLook
 * WHAT IT DOES: Has the memory for saved games looked for.
 * HOW: Asks the machine; EepromLookAnswer gives the answer.
 * Entry: nothing. Exit: nothing.
 */
void EepromLookAsk(void) {
    save_answer = MachineSavePresent() ? EEPROM_KIND : 0;
}

/*
 * @routine 8003B170 EepromLookAnswer
 * WHAT IT DOES: Says whether there is memory for saved games.
 * HOW: Takes the answer.
 * Entry: nothing. Exit: -1 while there is no answer, 0 for none, else its kind.
 */
s32 EepromLookAnswer(void) {
    return AnswerTake();
}

/*
 * @routine 8003B1F4 EepromReadAsk
 * @routine 8003B2DC EepromRead
 * WHAT IT DOES: Has a saved game read.
 * HOW: Reads it and turns its numbers; EepromReadAnswer gives the answer.
 * Entry: its slot, where it goes. Exit: nothing.
 */
void EepromReadAsk(u8 slot, SaveData *data) {
    if (MachineSaveRead(slot * SAVE_APART, SAVE_SIZE, (u8 *)data) == 0) {
        SaveTurn(data);
        save_answer = 0;
    } else {
        save_answer = EEPROM_FAILED;
    }
}

/*
 * @routine 8003B28C EepromReadAnswer
 * WHAT IT DOES: Says how the reading went.
 * HOW: Takes the answer.
 * Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else another number.
 */
s32 EepromReadAnswer(void) {
    return AnswerTake();
}

/*
 * @routine 8003B324 EepromSaveAsk
 * @routine 8003B400 EepromSave
 * WHAT IT DOES: Has the game being played saved.
 * HOW: Adds its bytes up with the sum at 0, puts the sum in, and writes it with its numbers turned.
 *   EepromSaveAnswer gives the answer.
 * Entry: the slot. Exit: nothing.
 */
void EepromSaveAsk(u8 slot) {
    SaveData turned;
    const u8 *data;
    s32 sum;
    s32 i;

    saved_game->checksum = 0;
    data = (const u8 *)saved_game;
    sum = 0;
    for (i = 0; i < SAVE_SIZE; i++) {
        sum += data[i];
    }
    saved_game->checksum = sum;
    turned = *saved_game;
    SaveTurn(&turned);
    save_answer = MachineSaveWrite(slot * SAVE_APART, SAVE_SIZE, (const u8 *)&turned) == 0 ? 0 : EEPROM_FAILED;
}

/*
 * @routine 8003B3B0 EepromSaveAnswer
 * WHAT IT DOES: Says how the saving went.
 * HOW: Takes the answer.
 * Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else another number.
 */
s32 EepromSaveAnswer(void) {
    return AnswerTake();
}

/*
 * @routine 8003B47C EepromWriteAllAsk
 * @routine 8003B560 EepromWriteAll
 * WHAT IT DOES: Has all of the memory for saved games written.
 * HOW: Writes it as it is given; EepromWriteAllAnswer gives the answer.
 * Entry: what to write, 512 bytes. Exit: nothing.
 */
void EepromWriteAllAsk(const void *data) {
    save_answer = MachineSaveWrite(0, MACHINE_SAVE_BYTES, data) == 0 ? 0 : EEPROM_FAILED;
}

/*
 * @routine 8003B510 EepromWriteAllAnswer
 * WHAT IT DOES: Says how writing all of it went.
 * HOW: Takes the answer.
 * Entry: nothing. Exit: -1 while there is no answer, 0 when it went well, else another number.
 */
s32 EepromWriteAllAnswer(void) {
    return AnswerTake();
}
