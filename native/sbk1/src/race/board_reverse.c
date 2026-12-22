/* The warning a player gets who rides with the board the wrong way round. */
#include "sbk.h"

typedef struct ReverseSign {
    OBJECT_HEAD(ReverseSign);  /* arg: the player */
    u32 held;                  /* how long the board has been reversed, in ticks */
    s16 y;
} ReverseSign;
OBJECT_FITS(ReverseSign);

#define REVERSED 0x400
#define OFF_BOARD 0x1040           /* either bit takes the sign down */
#define SHOW_AFTER TICKS(30)

extern u8 player_count;            /* how many players */
extern u8 net_race;               /* each has a whole screen */
extern u8 view_number;            /* which player's view is being drawn */
extern s16 frames_built;           /* counts ticks */

/*
 * @routine 80057694 BoardReverseDraw
 * WHAT IT DOES: Draws "Board Reverse" in the player's own view.
 * HOW: In two colours by turns, one of the console's frames each.
 * Entry: the object. Exit: nothing.
 */
void BoardReverseDraw(ReverseSign *o) {
    if (view_number == o->arg) {
        if (FRAMES(frames_built) & 1) {
            SmallLettersWrite(-0x34, o->y, "Board Reverse", 0);
        } else {
            SmallLettersWrite(-0x34, o->y, "Board Reverse", 1);
        }
    }
}

/*
 * @routine 80057710 BoardReverseUpdate
 * WHAT IT DOES: Watches a player's board and shows the sign once it has been
 *   reversed for a second.
 * HOW: Counts up to SHOW_AFTER while the flag is set; any other flag of
 *   OFF_BOARD starts the count again.
 * Entry: the object. Exit: nothing.
 */
void BoardReverseUpdate(ReverseSign *o) {
    if (riders[o->arg].flags & REVERSED) {
        if (o->held < SHOW_AFTER) {
            o->held++;
        }
    } else {
        o->held = 0;
    }
    if (riders[o->arg].flags & OFF_BOARD) {
        o->held = 0;
    }
    if (o->held >= SHOW_AFTER) {
        DrawQueueAdd(&view_text_list, BoardReverseDraw, o);
    }
}

/*
 * @routine 80057810 BoardReverseInit
 * WHAT IT DOES: Sets up the sign.
 * HOW: A little lower on a divided screen.
 * Entry: the object. Exit: nothing.
 */
void BoardReverseInit(ReverseSign *o) {
    o->y = -0x10;
    if (player_count != 1 && net_race == 0) {
        o->y = -8;
    }
    ObjectSetUpdate(o, BoardReverseUpdate);
}
