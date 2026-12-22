/* The Rumble Paks: once a frame each pad's motor is switched on or off as was
 * asked for since the frame before. */
#include "sbk2.h"

#define PADS 4
#define COMMANDS 15
#define OFF_TIMES 5 /* how many frames a motor is told to stop */
#define PFS_ERR_NOPACK 1

/* the commands of the controllers' thread */
enum {
    MOTOR_INIT = 0x80,
    MOTOR_RETRY = 0x90,
    MOTOR_ON = 0xA0,
    MOTOR_OFF = 0xB0
};

/* what a pad's motor is at */
enum {
    RUMBLE_RUN = 0,
    RUMBLE_RETRY = 1,
    RUMBLE_SETTLE = 2
};

typedef struct {
    /* 0x0 */ u16 command;
    /* 0x2 */ u16 file;
    /* 0x4 */ void *data;
} Command; /* 0x8 */

typedef struct {
    /* 0x00 */ s16 wanted[PADS]; /* rumble this frame */
    /* 0x08 */ s32 errors[PADS]; /* what became of the pak */
    /* 0x18 */ u8 mode[PADS];
    /* 0x1C */ u8 cleared_at_start[PADS];
    /* 0x20 */ u8 left[PADS];    /* how often it is still to be told to stop */
} Rumble;

extern s16 pads_next_command;         /* the next free command */
extern u8 pads_command_running;          /* a command is under way */
extern OSMesgQueue pads_commands; /* the thread's commands */
extern OSMesgQueue rumble_answers; /* the Rumble Paks' answers */
extern Command pads_command_list[COMMANDS];
extern Rumble rumble_state;
extern u8 reset_seen;          /* 1: the motors are left alone */
extern u8 rumble_present;          /* pads with a Rumble Pak, a bit each */

void RumblePadsRun(Rumble *rumble);

/*
 * @routine 8003AC30 RumbleEmpty
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty.
 * Entry: nothing. Exit: nothing.
 */
void RumbleEmpty(void) {
}

/*
 * @routine 8003AC38 RumbleFrame
 * WHAT IT DOES: Works the Rumble Paks for a frame.
 * HOW: Hands their record on.
 * Entry: nothing. Exit: nothing.
 */
void RumbleFrame(void) {
    RumblePadsRun(&rumble_state);
}

/*
 * @routine 8003AC58 RumblePadsRun
 * WHAT IT DOES: Works every pad's Rumble Pak for a frame.
 * HOW: A pak that was asked for since the last frame is switched on; one that was not is switched off,
 *      five frames running in case a command is lost. A pak to be set up again is, and then kept off for
 *      five frames.
 * Entry: the paks' record. Exit: nothing; what was asked for is used up.
 */
void RumblePadsRun(Rumble *rumble) {
    s32 i;

    for (i = 0; i < PADS; i++) {
        switch (rumble->mode[i]) {
        case RUMBLE_RUN:
            if (reset_seen == 0 && ((rumble_present >> i) & 1)) {
                if (rumble->wanted[i] == 0) {
                    if (rumble->left[i] != 0) {
                        pads_command_list[pads_next_command].command = MOTOR_OFF + i;
                        pads_command_list[pads_next_command].data = rumble;
                        osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
                        pads_next_command++;
                        if (pads_next_command >= COMMANDS) {
                            pads_next_command = 0;
                        }
                        rumble->left[i]--;
                    }
                } else {
                    pads_command_list[pads_next_command].command = MOTOR_ON + i;
                    pads_command_list[pads_next_command].data = rumble;
                    osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
                    pads_next_command++;
                    if (pads_next_command >= COMMANDS) {
                        pads_next_command = 0;
                    }
                    rumble->left[i] = OFF_TIMES;
                }
                rumble->wanted[i] = 0;
            }
            break;
        case RUMBLE_RETRY:
            pads_command_list[pads_next_command].command = MOTOR_RETRY + i;
            pads_command_list[pads_next_command].data = rumble;
            osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
            pads_next_command++;
            if (pads_next_command >= COMMANDS) {
                pads_next_command = 0;
            }
            rumble->left[i] = OFF_TIMES;
            rumble->mode[i] = RUMBLE_SETTLE;
            break;
        case RUMBLE_SETTLE:
            pads_command_list[pads_next_command].command = MOTOR_OFF + i;
            pads_command_list[pads_next_command].data = rumble;
            osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
            pads_next_command++;
            if (pads_next_command >= COMMANDS) {
                pads_next_command = 0;
            }
            rumble->left[i]--;
            if (rumble->left[i] == 0) {
                rumble->mode[i] = RUMBLE_RUN;
            }
            break;
        }
    }
}

/*
 * @routine 8003AF38 RumbleAsk
 * WHAT IT DOES: Asks for a pad to rumble this frame.
 * HOW: Heeded when a Rumble Pak is in it.
 * Entry: the pad. Exit: nothing.
 */
void RumbleAsk(u16 pad) {
    if ((rumble_present >> pad) & 1) {
        rumble_state.wanted[pad] = 1;
    }
}

/*
 * @routine 8003AF6C RumbleStopAll
 * WHAT IT DOES: Has every Rumble Pak set up again and stopped.
 * HOW: A pak this is happening to already is left alone.
 * Entry: nothing. Exit: nothing.
 */
void RumbleStopAll(void) {
    s32 i;

    for (i = 0; i < PADS; i++) {
        if (rumble_state.mode[i] == RUMBLE_RUN) {
            rumble_state.mode[i] = RUMBLE_RETRY;
        }
    }
}

/*
 * @routine 8003AFA0 RumbleClear
 * WHAT IT DOES: Clears the Rumble Paks' record.
 * HOW: Every pak counts as absent until it is looked for.
 * Entry: nothing. Exit: nothing.
 */
void RumbleClear(void) {
    s32 i;

    for (i = 0; i < PADS; i++) {
        rumble_state.mode[i] = RUMBLE_RUN;
        rumble_state.errors[i] = PFS_ERR_NOPACK;
        rumble_state.wanted[i] = 0;
        rumble_state.cleared_at_start[i] = 0;
        rumble_state.left[i] = 0;
    }
}

/*
 * @routine 8003B000 RumbleLookAsk
 * WHAT IT DOES: Has a pad looked at for a Rumble Pak.
 * HOW: Posts the command; RumbleLookAnswer gives the answer.
 * Entry: the pad. Exit: nothing.
 */
void RumbleLookAsk(u16 pad) {
    pads_command_list[pads_next_command].command = MOTOR_INIT + pad;
    pads_command_list[pads_next_command].data = &rumble_state;
    osSendMesg(&pads_commands, &pads_command_list[pads_next_command], OS_MESG_BLOCK);
    pads_next_command++;
    if (pads_next_command >= COMMANDS) {
        pads_next_command = 0;
    }
    pads_command_running = 1;
}

/*
 * @routine 8003B098 RumbleLookAnswer
 * WHAT IT DOES: Says how the look for a Rumble Pak went.
 * HOW: Takes the answer if it has come.
 * Entry: nothing. Exit: -1 while there is no answer, 0 for a Rumble Pak, else the library's error.
 */
s32 RumbleLookAnswer(void) {
    s32 answer = -1;
    OSMesg reply = NULL;

    if (osRecvMesg(&rumble_answers, &reply, OS_MESG_NOBLOCK) == 0) {
        answer = (s32)reply;
        pads_command_running = 0;
    }
    return answer;
}
