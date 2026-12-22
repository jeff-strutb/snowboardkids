/* The warning a player gets who rides with the board the wrong way round. */
#include "sbk.h"

typedef struct ReverseSign {
    OBJECT_HEAD(ReverseSign);  /* arg: the player */
    u32 held;                  /* 0x18: how long the board has been reversed */
    s16 y;                     /* 0x1C */
} ReverseSign;

#define REVERSED 0x400
#define OFF_BOARD 0x1040           /* either bit takes the sign down */
#define SHOW_AFTER 30

extern u8 player_count;            /* how many players */
extern u8 view_number;            /* which player's view is being drawn */
extern s16 frames_built;           /* counts frames */
extern void *view_text_list;

void SmallLettersWrite(s16 x, s16 y, char *text, u16 colour);
void DrawQueueAdd();
void ObjectSetUpdate();

/*
 * @routine 80057694 BoardReverseDraw
 * WHAT IT DOES: Draws "Board Reverse" in the player's own view.
 * HOW: In two colours by turns, one frame each.
 * Entry: the object. Exit: nothing.
 */
void BoardReverseDraw(ReverseSign *o) {
    if (view_number == o->arg) {
        if (frames_built & 1) {
            SmallLettersWrite(-0x34, o->y, "Board Reverse", 0);
        } else {
            SmallLettersWrite(-0x34, o->y, "Board Reverse", 1);
        }
    }
}

/*
 * @routine 80057710 BoardReverseUpdate
 * WHAT IT DOES: Watches a player's board and shows the sign once it has been
 *   reversed for half a second.
 * HOW: Counts frames up to 30 while the flag is set; any other flag of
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
    if (player_count != 1) {
        o->y = -8;
    }
    ObjectSetUpdate(o, BoardReverseUpdate);
}
