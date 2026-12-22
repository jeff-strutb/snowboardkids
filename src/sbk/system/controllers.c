/* The controllers' own thread: it alone talks to the controller port, for the
 * sticks, the Rumble Pak and the Controller Pak. The rest of the game posts it
 * a message, a command in the high nibble and a pad in the low bits. */
#include "sbk.h"

#define PADS 4
#define CONT_EVENT 5
#define THREAD_ID 4
#define THREAD_PRIORITY 20
#define REPLY_KIND 9

/* what osMotorInit and the motor calls give back */
#define PFS_ERR_NOPACK 1
#define PFS_ERR_CONTRFAIL 4
#define PFS_ERR_DEVICE 11

/* the commands */
enum {
    PAD_READ = 0x10,
    PAK_INIT = 0x20,
    PAK_FIND = 0x30,
    PAK_LOAD = 0x40,
    PAK_SAVE = 0x50,
    PAK_REPAIR = 0x60,
    MOTOR_INIT = 0x70,
    MOTOR_ON = 0x80,
    MOTOR_OFF = 0x90,
    PAK_LIST = 0xA0,
    PAK_DELETE = 0xB0,
    PAK_SPACE = 0xC0,
    MOTOR_RETRY = 0xD0
};

typedef struct {
    s32 words[0x1A];
} OSPfs; /* 0x68 */

extern u8 controller_ports;              /* which ports hold a controller, a bit each */
u8 controller_count;              /* how many controllers */
extern OSThread controllers_thread;
OSMesgQueue controllers_commands;     /* the thread's commands; its stack ends here too */
OSMesg controllers_command_messages[8];
OSMesgQueue controllers_replies;     /* its replies */
OSMesg controllers_reply_message;
OSMesgQueue controllers_events;     /* the controller port's events */
OSMesg controllers_event_message;
s16 controllers_answer;             /* the reply: its kind */
u8 controllers_reading;              /* a reading was asked for */
OSContStatus controllers_status[PADS];
OSContPad controllers_new_pads[PADS]; /* the sticks as just read */
OSContPad controllers_pads[PADS]; /* the last good reading */
OSPfs rumble_paks[PADS];     /* the Rumble Paks */
s32 rumble_errors[PADS];       /* what became of each Rumble Pak */
s16 rumble_wanted[PADS];       /* rumble this frame */
u8 rumble_on;              /* rumble is on */
extern void *controllers_thread_arg;
extern u8 rumble_pads;              /* pads with a Rumble Pak, a bit each */
extern OSMesgQueue pads_queue;     /* the scheduler's queue */

void osContInit(OSMesgQueue *queue, u8 *present, OSContStatus *status);
s32 osContStartReadData(OSMesgQueue *queue);
void osContGetReadData(OSContPad *pads);
s32 osMotorInit(OSMesgQueue *queue, OSPfs *pfs, s32 channel);
s32 osMotorStart(OSPfs *pfs);
s32 osMotorStop(OSPfs *pfs);

void ControllersThread(void *arg);
void PakCheckDo(u16 pad);
void PakFindGameDo(u16 pad);
void PakLoadGameDo(u16 pad);
void PakSaveGameDo(u16 pad);
void PakRepairDo(u16 pad);
void PakListFilesDo(void);
void PakEraseFileDo(u16 file);
void PakMeasureDo(void);

/*
 * @routine 80000450 ControllersInit
 * WHAT IT DOES: Sets the controllers up and starts their thread.
 * HOW: Makes the three queues, looks which ports hold a controller and counts
 *   them up to the first empty port, clears the last readings and marks every
 *   Rumble Pak as absent.
 * Entry: nothing. Exit: nothing; controller_count the number of controllers.
 */
void ControllersInit(void) {
    s32 i;

    osCreateMesgQueue(&controllers_events, &controllers_event_message, 1);
    osCreateMesgQueue(&controllers_commands, controllers_command_messages, 8);
    osCreateMesgQueue(&controllers_replies, &controllers_reply_message, 1);
    osSetEventMesg(CONT_EVENT, &controllers_events, (OSMesg)1);
    osContInit(&controllers_events, &controller_ports, controllers_status);
    controller_count = 0;
    controllers_reading = 0;
    for (i = 0; i < PADS; i++) {
        if (!((controller_ports >> i) & 1)) {
            break;
        }
        controller_count++;
    }
    controllers_answer = REPLY_KIND;
    for (i = 0; i < PADS; i++) {
        controllers_pads[i].button = 0;
        controllers_pads[i].stick_x = 0;
        controllers_pads[i].stick_y = 0;
        rumble_errors[i] = PFS_ERR_NOPACK;
    }
    osCreateThread(&controllers_thread, THREAD_ID, ControllersThread, controllers_thread_arg, &controllers_commands, THREAD_PRIORITY);
    osStartThread(&controllers_thread);
}

/*
 * @routine 800005E4 ControllersThread
 * WHAT IT DOES: The controllers' thread: waits for a command and does it.
 * HOW: The high nibble says what, the low bits which pad (or which file of the
 *   Controller Pak). A reading is answered on the scheduler's queue, a pak's
 *   command on the thread's own; the motor's commands are not answered. The
 *   motor is only driven while its last state was good.
 * Entry: arg, unused. Exit: never.
 */
void ControllersThread(void *arg) {
    OSMesg msg = NULL;
    OSMesg event;
    s32 command;

    while (1) {
        osRecvMesg(&controllers_commands, &msg, OS_MESG_BLOCK);
        command = (s32)msg;
        switch (command & 0xF0) {
        case PAD_READ:
            osContStartReadData(&controllers_events);
            osRecvMesg(&controllers_events, &event, OS_MESG_BLOCK);
            osContGetReadData(controllers_new_pads);
            osSendMesg(&pads_queue, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case PAK_INIT:
            PakCheckDo(command & 3);
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case PAK_FIND:
            PakFindGameDo(command & 3);
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case PAK_LOAD:
            PakLoadGameDo(command & 3);
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case PAK_SAVE:
            PakSaveGameDo(command & 3);
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case PAK_REPAIR:
            PakRepairDo(command & 3);
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case MOTOR_INIT:
            rumble_errors[command & 3] = osMotorInit(&controllers_events, &rumble_paks[command & 3], command & 3);
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case MOTOR_RETRY:
            rumble_errors[command & 3] = osMotorInit(&controllers_events, &rumble_paks[command & 3], command & 3);
            break;
        case MOTOR_ON:
            if (rumble_errors[command & 3] != PFS_ERR_NOPACK && rumble_errors[command & 3] != PFS_ERR_DEVICE && rumble_errors[command & 3] != PFS_ERR_CONTRFAIL) {
                if (osMotorStart(&rumble_paks[command & 3]) == PFS_ERR_CONTRFAIL) {
                    rumble_errors[command & 3] = PFS_ERR_CONTRFAIL;
                }
            }
            break;
        case MOTOR_OFF:
            if (rumble_errors[command & 3] != PFS_ERR_NOPACK && rumble_errors[command & 3] != PFS_ERR_DEVICE && rumble_errors[command & 3] != PFS_ERR_CONTRFAIL) {
                if (osMotorStop(&rumble_paks[command & 3]) == PFS_ERR_CONTRFAIL) {
                    rumble_errors[command & 3] = PFS_ERR_CONTRFAIL;
                }
            }
            break;
        case PAK_LIST:
            PakListFilesDo();
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case PAK_DELETE:
            PakEraseFileDo(command & 0xF);
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        case PAK_SPACE:
            PakMeasureDo();
            osSendMesg(&controllers_replies, &controllers_answer, OS_MESG_NOBLOCK);
            break;
        }
    }
}

/*
 * @routine 80000960 ControllersReadStart
 * WHAT IT DOES: Asks for a reading of the controllers.
 * HOW: Only when there is one and no reading is on its way.
 * Entry: nothing. Exit: nothing; controllers_reading is 1 until ControllersReadTake.
 */
void ControllersReadStart(void) {
    if (controllers_reading == 0 && controller_ports != 0) {
        osSendMesg(&controllers_commands, (OSMesg)PAD_READ, OS_MESG_BLOCK);
        controllers_reading = 1;
    }
}

/*
 * @routine 800009B0 ControllersReadTake
 * WHAT IT DOES: Takes over a finished reading of the controllers.
 * HOW: Copies each present pad that read without error; a failed one keeps
 *   its last reading.
 * Entry: nothing. Exit: nothing; controllers_pads the sticks and buttons.
 */
void ControllersReadTake(void) {
    u16 i;

    for (i = 0; i < PADS; i++) {
        if ((controller_ports >> i) & 1) {
            if (controllers_new_pads[i].errno == 0) {
                controllers_pads[i] = controllers_new_pads[i];
            }
        }
    }
    controllers_reading = 0;
}

/*
 * @routine 80000A40 RumbleFind
 * WHAT IT DOES: Looks for a Rumble Pak in a pad and waits for the answer.
 * HOW: Posts the command and sleeps on the reply queue.
 * Entry: pad. Exit: nothing; rumble_errors the result, 0 when there is one.
 */
void RumbleFind(u16 pad) {
    OSMesg reply = NULL;

    osSendMesg(&controllers_commands, (OSMesg)(pad + MOTOR_INIT), OS_MESG_BLOCK);
    osRecvMesg(&controllers_replies, &reply, OS_MESG_BLOCK);
}

/*
 * @routine 80000A8C RumbleRun
 * WHAT IT DOES: Works a pad's Rumble Pak once a frame.
 * HOW: A pak that failed, but is one of those the game uses, is set up again;
 *   a good one runs if RumbleAsk asked for it since the last frame and
 *   stops if not.
 * Entry: pad. Exit: nothing; the request is used up.
 */
void RumbleRun(u16 pad) {
    if (rumble_errors[pad] == PFS_ERR_NOPACK) {
        rumble_wanted[pad] = 0;
        if (rumble_pads & (1 << pad)) {
            osSendMesg(&controllers_commands, (OSMesg)(pad + MOTOR_RETRY), OS_MESG_BLOCK);
        }
    } else if (rumble_errors[pad] == PFS_ERR_DEVICE) {
        rumble_wanted[pad] = 0;
        if (rumble_pads & (1 << pad)) {
            osSendMesg(&controllers_commands, (OSMesg)(pad + MOTOR_RETRY), OS_MESG_BLOCK);
        }
    } else if (rumble_errors[pad] == PFS_ERR_CONTRFAIL) {
        rumble_wanted[pad] = 0;
        if (rumble_pads & (1 << pad)) {
            osSendMesg(&controllers_commands, (OSMesg)(pad + MOTOR_RETRY), OS_MESG_BLOCK);
        }
    } else if (rumble_wanted[pad] == 0) {
        osSendMesg(&controllers_commands, (OSMesg)(pad + MOTOR_OFF), OS_MESG_BLOCK);
        rumble_wanted[pad] = 0;
    } else {
        osSendMesg(&controllers_commands, (OSMesg)(pad + MOTOR_ON), OS_MESG_BLOCK);
        rumble_wanted[pad] = 0;
    }
}

/*
 * @routine 80000C00 RumbleAsk
 * WHAT IT DOES: Asks for a pad to rumble this frame.
 * HOW: Heeded when rumble is on and the pad has a Rumble Pak.
 * Entry: pad. Exit: nothing; rumble_wanted.
 */
void RumbleAsk(u16 pad) {
    if (rumble_on != 0 && (rumble_pads & (1 << pad))) {
        rumble_wanted[pad] = 1;
    }
}
