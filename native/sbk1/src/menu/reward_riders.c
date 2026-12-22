/* The riders in the reward scene: the player's in front, four others in a row. */
#include "sbk.h"

#define ROW_HEIGHT 0xFFB50000 /* -0x4B in 16.16 */
#define ROW_DEPTH 0xA00000
#define HALF_TURN 0x800

typedef struct FrontRider {
    OBJECT_HEAD(FrontRider); /* arg: the character */
    u8 silent;                /* has not called out yet */
} FrontRider;
OBJECT_FITS(FrontRider);

typedef struct RowRider {
    OBJECT_HEAD(RowRider); /* arg: the character */
    s32 figure;               /* 1 to 4 */
    s16 wait;                 /* ticks */
} RowRider;
OBJECT_FITS(RowRider);

extern u8 reward_front_motions[];       /* per character, how the front one moves */
extern s16 reward_front_voices[];      /* and the sound of its voice */
extern u8 reward_row_motions[];       /* per character, how one in the row moves */
extern s32 reward_row_places[];      /* per figure, how far to the side it stands */
extern s16 screen_dark;        /* how dark the screen is; 0 when a fade is over */

/*
 * @routine 80053DFC RewardFrontRiderUpdate
 * WHAT IT DOES: Runs the front rider once the fade is over.
 * HOW: Moves the figure on and draws it.
 * Entry: the rider, not used. Exit: nothing.
 */
void RewardFrontRiderUpdate(FrontRider *o) {
    FigurePlayLoop(0);
    FigureShowAgain(0);
}

/*
 * @routine 80053E28 RewardFrontRiderAwaitLight
 * WHAT IT DOES: Keeps the front rider still during the fade, then lets it call
 *   out and move.
 * HOW: While the screen is dark at all it is drawn another way.
 * Entry: the rider. Exit: nothing.
 */
void RewardFrontRiderAwaitLight(FrontRider *o) {
    if (screen_dark == 0) {
        if (o->silent != 0) {
            SoundPlay(reward_front_voices[o->arg], 0x32);
            o->silent = 0;
        }
        FigurePlayLoop(0);
        ObjectSetUpdate(o, RewardFrontRiderUpdate);
        FigureShowAgain(0);
    } else {
        FigureShow(0);
    }
}

/*
 * @routine 80053EBC RewardFrontRiderInit
 * WHAT IT DOES: Starts the front rider.
 * HOW: Figure 0 gets its character and its motion, at the middle and unturned. The
 *   motion's first frame is taken in the second tick of one of the console's.
 * Entry: the rider. Exit: nothing.
 */
void RewardFrontRiderInit(FrontRider *o) {
    if (!TICK_LAST) {
        return;
    }
    o->silent = 1;
    FigureInit(0, o->arg);
    FigureStartMotion(0, reward_front_motions[o->arg]);
    FigurePlayLoop(0);
    FigurePlace(0, 0, 0, 0);
    FigureTurn(0, 0, 0, 0);
    ObjectSetUpdate(o, RewardFrontRiderAwaitLight);
}

/*
 * @routine 80053F50 RewardRowRiderUpdate
 * WHAT IT DOES: Runs a rider of the row.
 * HOW: Each starts to move fifteen frames after the one before.
 * Entry: the rider. Exit: nothing.
 */
void RewardRowRiderUpdate(RowRider *o) {
    if (o->wait == 0) {
        FigurePlayLoop(o->figure);
    } else {
        o->wait--;
    }
    FigureShowInView(o->figure, 1);
}

/*
 * WHAT IT DOES: Tells how a character in the row moves.
 * HOW: The table has four; the fifth character's lies on the cartridge in the first byte of
 *   the next one, whose first entry no figure uses.
 */
static s32 RowMotion(s32 character) {
    return character < 4 ? reward_row_motions[character] : (reward_row_places[0] >> 24) & 0xFF;
}

/*
 * @routine 80053FA0 RewardRowRiderInit
 * WHAT IT DOES: Starts a rider of the row.
 * HOW: Its figure's number says where it stands and how long it waits; it is
 *   turned by half. As with the front one, the motion's first frame is taken here.
 * Entry: the rider. Exit: nothing.
 */
void RewardRowRiderInit(RowRider *o) {
    if (!TICK_LAST) {
        return;
    }
    o->wait = TICKS(o->figure * 15);
    FigureInit(o->figure, o->arg);
    FigureStartMotion(o->figure, RowMotion(o->arg));
    FigurePlayLoop(o->figure);
    FigurePlace(o->figure, reward_row_places[o->figure], ROW_HEIGHT, ROW_DEPTH);
    FigureTurn(o->figure, 0, HALF_TURN, 0);
    ObjectSetUpdate(o, RewardRowRiderUpdate);
}

/*
 * @routine 80054044 RewardRowRiderMake
 * WHAT IT DOES: Makes a rider of the row.
 * HOW: Leaves the rest to its first frame.
 * Entry: the figure's number, 1 to 4; the character. Exit: nothing.
 */
void RewardRowRiderMake(s32 figure, s32 character) {
    RowRider *o;

    o = (RowRider *)ObjectMakeWithArg(RewardRowRiderInit, 0, 0x64, character);
    if (o != NULL) {
        o->figure = figure;
    }
}
