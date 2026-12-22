/* The controllers' own thread: it alone talks to the controller port, for the
 * sticks, the Rumble Pak, the Controller Pak and the cartridge's EEPROM. The
 * rest of the game posts it commands. */
#include "sbk2.h"

#define PADS 4
#define COMMANDS 15
#define CONT_EVENT 5
#define THREAD_ID 6
#define THREAD_PRIORITY 3

/* the stick */
#define STICK_DEAD 8     /* less than this is nothing */
#define STICK_RANGE 55   /* what is left of its way after that */
#define STICK_STEPS 30
#define STICK_PRESS 20   /* past this the stick counts as a button */
#define STICK_HOLD 10    /* and stays one down to this */

#define STICK_UP 0x10000
#define STICK_DOWN 0x20000
#define STICK_RIGHT 0x40000
#define STICK_LEFT 0x80000

/* the commands; the pad is in the low bits */
enum {
    PAD_READ = 0x10,
    PAK_INIT = 0x20,
    PAK_LOAD = 0x30,
    PAK_SAVE = 0x40,
    PAK_LIST = 0x50,
    PAK_DELETE_LISTED = 0x60,
    PAK_SPACE = 0x70,
    MOTOR_INIT = 0x80,
    MOTOR_RETRY = 0x90,
    MOTOR_ON = 0xA0,
    MOTOR_OFF = 0xB0,
    PAK_DELETE = 0xC0,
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
    s32 words[0x1A];
} OSPfs; /* 0x68 */

/* What becomes of the Rumble Paks. */
typedef struct {
    /* 0x00 */ s16 wanted[PADS];
    /* 0x08 */ s32 errors[PADS];
    /* 0x18 */ u8 mode[PADS];
    /* 0x1C */ u8 pad1C[PADS];
    /* 0x20 */ u8 left[PADS];
} Rumble;

extern u8 pads_connected;             /* the ports with a controller, a bit each */
extern s16 pads_next_command;            /* the next free command */
extern u8 pads_command_running;             /* a command is under way */
extern u8 pads_hold_time[PADS];       /* how long each pad's buttons have been held */
extern OSContStatus pads_status[PADS];
extern OSThread pads_thread;       /* the thread */
extern OSMesgQueue pads_commands;    /* its commands; its stack ends here too */
extern OSMesg pads_commands_buffer[12];
extern OSMesgQueue pads_read_done;    /* says that the pads have been read */
extern OSMesg pads_read_done_buffer[1];
extern OSMesgQueue pads_save_answers;    /* the paks' and the EEPROM's answers */
extern OSMesg pads_save_answers_buffer[1];
extern OSMesgQueue rumble_answers;    /* the Rumble Paks' answers */
extern OSMesg rumble_answers_buffer[1];
extern OSPfs rumble_paks[PADS];    /* the Rumble Paks */
extern OSContPad pads_raw[PADS];
extern Command pads_command_list[COMMANDS];
extern u8 pads_reading;             /* a reading is on its way */
extern OSMesg pads_port_buffer[1];
extern u8 pads_present;             /* the ports up to the first empty one, a bit each */
extern s8 pads_stick_y[PADS];       /* the sticks, up and down */
extern s8 pads_stick_x[PADS];       /* the sticks, left and right */
extern s32 pads_held[PADS];      /* buttons held */
extern s32 pads_repeated[PADS];      /* buttons pressed, again and again while held */
extern s32 pads_held_before[PADS];      /* buttons held the frame before */
extern u8 reset_seen;             /* 1: the motors are left alone */
extern OSMesgQueue pads_port_events;    /* the controller port's events */
extern s32 pads_pressed[PADS];      /* buttons just pressed */

s32 osContInit(OSMesgQueue *queue, u8 *present, OSContStatus *status);
s32 osContStartReadData(OSMesgQueue *queue);
void osContGetReadData(OSContPad *pads);
s32 osMotorInit(OSMesgQueue *queue, OSPfs *pfs, s32 channel);
s32 __osMotorAccess(OSPfs *pfs, s32 on);

void PadsThread(void *arg);
void PakSetup(u16 pad);
void PakLoad(u16 pad, void *request);
void PakSave(u16 pad, void *request);
void PakList(u16 pad, void *notes);
void PakEraseListed(u16 pad, u16 file, void *notes);
void PakErase(u16 pad, void *request);
void PakMeasure(u16 pad);
void RumbleClear(void);
void EepromLook(void);
void EepromRead(u8 slot, void *data);
void EepromSave(u8 slot);
void EepromWriteAll(void *data);

/*
 * @routine 800395F0 PadsInit
 * WHAT IT DOES: Sets the controllers up and starts their thread.
 * HOW: Makes the queues and looks which ports hold a controller, up to four times until that works.
 *      Then marks the ports up to the first empty one, clears the readings and starts the thread. If
 *      it never works there is no thread.
 * Entry: nothing. Exit: nothing.
 */
void PadsInit(void) {
    s32 i;
    s32 j;

    osCreateMesgQueue(&pads_port_events, pads_port_buffer, 1);
    osCreateMesgQueue(&pads_commands, pads_commands_buffer, 12);
    osCreateMesgQueue(&pads_read_done, pads_read_done_buffer, 1);
    osCreateMesgQueue(&pads_save_answers, pads_save_answers_buffer, 1);
    osCreateMesgQueue(&rumble_answers, rumble_answers_buffer, 1);
    osSetEventMesg(CONT_EVENT, &pads_port_events, (OSMesg)1);
    for (i = 0; i < 4; i++) {
        j = osContInit(&pads_port_events, &pads_connected, pads_status);
        pads_present = 0;
        if (j == 0) {
            for (i = 0; i < PADS; i++) {
                if (!((pads_connected >> i) & 1)) {
                    break;
                }
                pads_present |= 1 << i;
            }
            for (i = 0; i < PADS; i++) {
                pads_raw[i].button = 0;
                pads_raw[i].stick_x = 0;
                pads_raw[i].stick_y = 0;
            }
            pads_reading = 0;
            RumbleClear();
            reset_seen = 1;
            osCreateThread(&pads_thread, THREAD_ID, PadsThread, NULL, &pads_commands, THREAD_PRIORITY);
            osStartThread(&pads_thread);
            break;
        }
        pads_reading = 0;
        reset_seen = 1;
    }
}

/*
 * @routine 800397CC PadsThread
 * WHAT IT DOES: The controllers' thread: waits for a command and does it.
 * HOW: The command's low bits are the pad, or the slot of the EEPROM; the rest say what. A reading is
 *      answered on a queue of its own, as is the look for a Rumble Pak. A Rumble Pak that failed is set
 *      up again instead of being switched.
 * Entry: arg, unused. Exit: never.
 */
void PadsThread(void *arg) {
    Command *command = NULL;
    OSMesg event;
    Rumble *rumble;

    while (1) {
        osRecvMesg(&pads_commands, (OSMesg *)&command, OS_MESG_BLOCK);
        switch (command->command & 0x1F0) {
        case PAD_READ:
            osContStartReadData(&pads_port_events);
            osRecvMesg(&pads_port_events, &event, OS_MESG_BLOCK);
            osContGetReadData(pads_raw);
            osSendMesg(&pads_read_done, (OSMesg)1, OS_MESG_NOBLOCK);
            break;
        case PAK_INIT:
            PakSetup(command->command & 3);
            break;
        case PAK_LOAD:
            PakLoad(command->command & 3, command->data);
            break;
        case PAK_SAVE:
            PakSave(command->command & 3, command->data);
            break;
        case PAK_LIST:
            PakList(command->command & 3, command->data);
            break;
        case PAK_DELETE_LISTED:
            PakEraseListed(command->command & 3, command->file, command->data);
            break;
        case PAK_DELETE:
            PakErase(command->command & 3, command->data);
            break;
        case PAK_SPACE:
            PakMeasure(command->command & 3);
            break;
        case MOTOR_INIT:
            rumble = command->data;
            rumble->errors[command->command & 3] =
                osMotorInit(&pads_port_events, &rumble_paks[command->command & 3], command->command & 3);
            osSendMesg(&rumble_answers, (OSMesg)rumble->errors[command->command & 3], OS_MESG_NOBLOCK);
            break;
        case MOTOR_RETRY:
            rumble = command->data;
            rumble->errors[command->command & 3] =
                osMotorInit(&pads_port_events, &rumble_paks[command->command & 3], command->command & 3);
            break;
        case MOTOR_ON:
            rumble = command->data;
            if (rumble->errors[command->command & 3] == 0) {
                rumble->errors[command->command & 3] = __osMotorAccess(&rumble_paks[command->command & 3], TRUE);
            } else {
                rumble->errors[command->command & 3] =
                    osMotorInit(&pads_port_events, &rumble_paks[command->command & 3], command->command & 3);
            }
            break;
        case MOTOR_OFF:
            rumble = command->data;
            if (rumble->errors[command->command & 3] == 0) {
                rumble->errors[command->command & 3] = __osMotorAccess(&rumble_paks[command->command & 3], FALSE);
            } else {
                rumble->errors[command->command & 3] =
                    osMotorInit(&pads_port_events, &rumble_paks[command->command & 3], command->command & 3);
            }
            break;
        case EEPROM_PROBE:
            EepromLook();
            break;
        case EEPROM_READ:
            EepromRead(command->command & 3, command->data);
            break;
        case EEPROM_WRITE:
            EepromSave(command->command & 3);
            break;
        case EEPROM_WRITE_ALL:
            EepromWriteAll(command->data);
            break;
        }
    }
}

/*
 * @routine 80039B88 PadsAskRead
 * WHAT IT DOES: Asks for a reading of the controllers.
 * HOW: Only when there is one, no reading is on its way and no pak is being worked on.
 * Entry: nothing. Exit: nothing.
 */
void PadsAskRead(void) {
    if (pads_command_running == 0 && pads_reading == 0 && pads_connected != 0) {
        pads_command_list[pads_next_command].command = PAD_READ;
        osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
        pads_next_command++;
        if (pads_next_command >= COMMANDS) {
            pads_next_command = 0;
        }
        pads_reading = 1;
    }
}

/*
 * @routine 80039C34 PadsTakeRead
 * WHAT IT DOES: Takes over a finished reading of the controllers and works out what was pressed.
 * HOW: A stick's way is cut to a dead middle and 31 steps each side. Pushed far enough it also counts
 *      as one of four buttons, which it stays until it is nearly back. A button held gives itself again
 *      after five frames and then every second one. When no reading came the buttons held stay held.
 * Entry: nothing. Exit: nothing.
 */
void PadsTakeRead(void) {
    OSMesg reply = NULL;
    u16 i;
    s16 stick;

    if (osRecvMesg(&pads_read_done, &reply, OS_MESG_NOBLOCK) == 0) {
        for (i = 0; i < PADS; i++) {
            if (((pads_connected >> i) & 1) && pads_raw[i].errno == 0) {
                stick = pads_raw[i].stick_x;
                if (stick > 0) {
                    if (stick < STICK_DEAD) {
                        stick = 0;
                    } else {
                        stick -= STICK_DEAD - 1;
                        if (stick > STICK_RANGE) {
                            stick = STICK_RANGE;
                        }
                        stick = stick * STICK_STEPS / STICK_RANGE + 1;
                    }
                    pads_stick_x[i] = stick;
                } else {
                    stick = -stick;
                    if (stick < STICK_DEAD) {
                        stick = 0;
                    } else {
                        stick -= STICK_DEAD - 1;
                        if (stick > STICK_RANGE) {
                            stick = STICK_RANGE;
                        }
                        stick = stick * STICK_STEPS / STICK_RANGE + 1;
                    }
                    pads_stick_x[i] = -stick;
                }
                stick = pads_raw[i].stick_y;
                if (stick > 0) {
                    if (stick < STICK_DEAD) {
                        stick = 0;
                    } else {
                        stick -= STICK_DEAD - 1;
                        if (stick > STICK_RANGE) {
                            stick = STICK_RANGE;
                        }
                        stick = stick * STICK_STEPS / STICK_RANGE + 1;
                    }
                    pads_stick_y[i] = stick;
                } else {
                    stick = -stick;
                    if (stick < STICK_DEAD) {
                        stick = 0;
                    } else {
                        stick -= STICK_DEAD - 1;
                        if (stick > STICK_RANGE) {
                            stick = STICK_RANGE;
                        }
                        stick = stick * STICK_STEPS / STICK_RANGE + 1;
                    }
                    pads_stick_y[i] = -stick;
                }
                pads_held_before[i] = pads_held[i];
                pads_held[i] = 0;
                pads_held[i] |= pads_raw[i].button;
                if (pads_held_before[i] & STICK_RIGHT) {
                    if (pads_stick_x[i] > STICK_HOLD) {
                        pads_held[i] |= STICK_RIGHT;
                    }
                } else {
                    if (pads_stick_x[i] > STICK_PRESS) {
                        pads_held[i] |= STICK_RIGHT;
                    }
                }
                if (pads_held_before[i] & STICK_LEFT) {
                    if (pads_stick_x[i] < -STICK_HOLD) {
                        pads_held[i] |= STICK_LEFT;
                    }
                } else {
                    if (pads_stick_x[i] < -STICK_PRESS) {
                        pads_held[i] |= STICK_LEFT;
                    }
                }
                if (pads_held_before[i] & STICK_DOWN) {
                    if (pads_stick_y[i] < -STICK_HOLD) {
                        pads_held[i] |= STICK_DOWN;
                    }
                } else {
                    if (pads_stick_y[i] < -STICK_PRESS) {
                        pads_held[i] |= STICK_DOWN;
                    }
                }
                if (pads_held_before[i] & STICK_UP) {
                    if (pads_stick_y[i] > STICK_HOLD) {
                        pads_held[i] |= STICK_UP;
                    }
                } else {
                    if (pads_stick_y[i] > STICK_PRESS) {
                        pads_held[i] |= STICK_UP;
                    }
                }
                pads_pressed[i] = pads_held[i] & ~pads_held_before[i];
                if (pads_held[i] == 0) {
                    pads_hold_time[i] = 0;
                    pads_repeated[i] = pads_held[i];
                } else if (pads_hold_time[i] >= 5) {
                    pads_hold_time[i] = 3;
                    pads_repeated[i] = pads_held[i];
                } else {
                    pads_hold_time[i]++;
                    pads_repeated[i] = pads_pressed[i];
                }
            }
        }
        pads_reading = 0;
    } else {
        for (i = 0; i < PADS; i++) {
            pads_held_before[i] = pads_held[i];
            pads_pressed[i] = pads_held[i] & ~pads_held_before[i];
            if (pads_held[i] == 0) {
                pads_hold_time[i] = 0;
                pads_repeated[i] = pads_held[i];
            } else if (pads_hold_time[i] >= 5) {
                pads_hold_time[i] = 3;
                pads_repeated[i] = pads_held[i];
            } else {
                pads_hold_time[i]++;
                pads_repeated[i] = pads_pressed[i];
            }
        }
    }
}
