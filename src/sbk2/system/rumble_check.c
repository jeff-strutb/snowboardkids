/* The short scene that looks in every player's controller for a Rumble Pak
 * before a race. */
#include "sbk2.h"

/* How far the look into one controller has come. */
enum { PAK_ASK = 0, PAK_WAIT = 1, PAK_KNOWN = 2 };

typedef struct {
    /* 0x0 */ u8 pads[4];
} RumbleCheck;

typedef struct {
    /* 0x0 */ u8 unk0[7];
    /* 0x7 */ u8 course;
    /* 0x8 */ u8 players;
} GameSetup;

extern GameSetup *session;
extern u8 reset_seen; /* 1: the motors are left alone */
extern u8 rumble_present; /* the controllers with a Rumble Pak, a bit each */

void RumbleLookAsk(u16 pad);
s32 RumbleLookAnswer(void);
void SceneSetStep();
void SceneEnd();
void SceneSetResult(s16 result);

void RumbleCheckAsk(void);
void RumbleCheckEnd(void);

/*
 * @routine 80033200 RumbleCheckStart
 * WHAT IT DOES: Starts the look for Rumble Paks.
 * HOW: Nobody has one until it is found; every controller is still to be asked.
 * Entry: nothing. Exit: nothing.
 */
void RumbleCheckStart(void) {
    RumbleCheck *check;
    s32 i;

    check = SceneGetMemory(sizeof(RumbleCheck));
    reset_seen = 1;
    rumble_present = 0;
    for (i = 0; i < 4; i++) {
        check->pads[i] = PAK_ASK;
    }
    SceneSetStep(RumbleCheckAsk);
}

/*
 * @routine 80033254 RumbleCheckAsk
 * WHAT IT DOES: Asks the players' controllers one after another whether a Rumble Pak is in them.
 * HOW: Asks and waits on the spot for the answer; an answer of 0 sets the controller's bit. The scene
 *      ends in the first frame that finds all of them known.
 * Entry: nothing. Exit: nothing.
 */
void RumbleCheckAsk(void) {
    RumbleCheck *check;
    s32 i;
    s32 known;
    s32 answer;

    check = SceneMemory();
    known = 0;
    for (i = 0; i < session->players; i++) {
        switch (check->pads[i]) {
        case PAK_ASK:
            RumbleLookAsk(i);
            while (TRUE) {
                answer = RumbleLookAnswer();
                if (answer == -1) {
                    continue;
                }
                if (answer == 0) {
                    rumble_present |= 1 << i;
                }
                check->pads[i] = PAK_KNOWN;
                break;
            }
            break;
        case PAK_WAIT:
            answer = RumbleLookAnswer();
            if (answer >= 0) {
                if (answer == 0) {
                    rumble_present |= 1 << i;
                }
                check->pads[i] = PAK_KNOWN;
            }
            break;
        case PAK_KNOWN:
            known++;
            break;
        }
    }
    if (known == session->players) {
        SceneEnd(RumbleCheckEnd);
    }
}

/*
 * @routine 800333BC RumbleCheckEnd
 * WHAT IT DOES: Tells the scene that asked for the look that it is over.
 * HOW: Hands 1 to the parent.
 * Entry: nothing. Exit: nothing.
 */
void RumbleCheckEnd(void) {
    SceneSetResult(1);
}
