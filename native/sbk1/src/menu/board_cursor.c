/* The glowing frame on the board menu's list, one for each player. */
#include "menu.h"

enum { CURSOR_FADE_IN, CURSOR_HOLD, CURSOR_AWAY, CURSOR_UNUSED, CURSOR_GONE };

#define PLAYERS 4
#define MODE_SHOP 3
#define FLOW_LEAVE 9
#define CHARACTER_OWN_BOARDS 5
#define SHEET_SELECT 0x21
#define SHEET_BANNER 0x25
#define FULL_SIZE 0x20
#define OPAQUE 0x100

typedef struct BoardCursor {
    OBJECT_HEAD(BoardCursor);
    s16 x[PLAYERS];
    s16 y[PLAYERS];
    s16 glow[PLAYERS];
    u8 state[PLAYERS];
    u8 tick[PLAYERS];
    u8 pitch[PLAYERS];
} BoardCursor;
OBJECT_FITS(BoardCursor);

extern u8 menu_mode;
extern s8 menu_places[PLAYERS];
extern u8 board_first_level[PLAYERS];      /* the level the levels' frame starts on */
extern u8 has_special_board[PLAYERS];
extern u8 board_menu_left;
extern s32 board_list_offset[PLAYERS];     /* how far the boards have to move */
extern u8 player_count;
extern u8 shop_menu_choice;
extern s32 scene_signal;                   /* not 0 once the menu is left */
extern MenuFlow *current_task;

/*
 * WHAT IT DOES: Tells what of the first player's list there is to tap.
 * HOW: Four entries, the way out among them, or five with a special board, which the shop does
 *   not paint; with more players the way out is none of them.
 */
static void BoardListTaps(BoardCursor *o) {
    s32 count = riders[0].chosen_character == CHARACTER_OWN_BOARDS || has_special_board[0] == 0 || shop_menu_choice == 1 ? 4 : 5;
    s32 place;

    if (player_count >= 2) {
        count--;
    }
    place = TapRows(count, menu_places[0], o->x[0], o->y[0], o->pitch[0], player_count == 1 ? 0x68 : 0x48,
            board_list_offset[0] == 0 ? TAP_TAKES : 0);
    if (place != menu_places[0]) {      /* (the tapped board is there at once, without the list's slide) */
        menu_places[0] = place;
        board_first_level[0] = 0;
    }
    MachineTapBack(1);
}

/*
 * @routine 80025AA8 BoardCursorDraw
 * WHAT IT DOES: Draws each player's frame on the entry his cursor is on.
 * HOW: A single player has a larger frame from another sheet. Nothing is drawn
 *   while board_menu_left is set.
 * Entry: the frames. Exit: nothing.
 */
void BoardCursorDraw(Object *arg) {
    BoardCursor *o = (BoardCursor *)arg;
    s32 player;
    u16 sheet;
    u16 n;

    if (board_menu_left == 0) {
        for (player = 0; player < player_count; player++) {
            if (o->state[player] < CURSOR_AWAY) {
                if (player_count == 1) {
                    n = 7;
                    sheet = SHEET_BANNER;
                } else {
                    n = 0x13;
                    sheet = SHEET_SELECT;
                }
                if (player == 0 && riders[0].menu_stage == 0) {
                    BoardListTaps(o);
                }
                SheetSpriteDrawLit(o->x[player], o->y[player] + menu_places[player] * o->pitch[player], MemoryAddress(loaded_blocks[sheet]), n, FULL_SIZE, FULL_SIZE, 0, o->glow[player], 0);
            }
        }
    }
}

/*
 * @routine 80025BE4 BoardCursorUpdate
 * WHAT IT DOES: Fades the frames in, lets them glow, and hides one while its
 *   player looks at the levels.
 * HOW: Each state is copied to board_menu for the menu. Player 0's state ends the object.
 * Entry: the frames. Exit: nothing.
 */
void BoardCursorUpdate(Object *arg) {
    BoardCursor *o = (BoardCursor *)arg;
    s32 player;

    for (player = 0; player < player_count; player++) {
        if (scene_signal != 0 && menu_mode != MODE_SHOP) {
            o->state[player] = CURSOR_GONE;
        }
        switch (o->state[player]) {
        case CURSOR_FADE_IN:
            o->glow[player] += TickStep(0x26);
            if (o->glow[player] >= OPAQUE) {
                o->glow[player] = OPAQUE;
                o->state[player] = CURSOR_HOLD;
            }
            break;
        case CURSOR_HOLD:
            if (o->tick[player] < TICKS(0x10)) {
                o->glow[player] -= TickStep(9);
            } else {
                o->glow[player] += TickStep(9);
            }
            o->tick[player] = (o->tick[player] + 1) % TICKS(32);
            if (riders[player].menu_stage == 1 || riders[0].menu_stage == 3) {
                o->state[player] = CURSOR_AWAY;
            }
            break;
        case CURSOR_AWAY:
            if (riders[player].menu_stage == 3) {
                o->state[player] = CURSOR_GONE;
            }
            if (riders[player].menu_stage == 0) {
                o->state[player] = CURSOR_HOLD;
                o->glow[player] = OPAQUE;
                o->tick[player] = 0;
            }
            if (current_task->flow == FLOW_LEAVE) {
                o->state[player] = CURSOR_GONE;
            }
            break;
        case CURSOR_UNUSED:
        case CURSOR_GONE:
            break;
        }
        board_menu.cursor_state[player] = o->state[player];
    }
    if (o->state[0] == CURSOR_GONE) {
        ObjectFree(arg);
    } else {
        DrawQueueAdd(&front_draw_list, BoardCursorDraw, arg);
    }
}

/*
 * @routine 80025E6C BoardCursorInit
 * WHAT IT DOES: Starts the frames on the lists' places, clear.
 * HOW: Reads the tables the list itself is placed by.
 * Entry: the object. Exit: nothing.
 */
void BoardCursorInit(Object *arg) {
    BoardCursor *o = (BoardCursor *)arg;
    s32 player;
    s32 layout;
    s16 longer;

    if (player_count < 3) {
        layout = player_count - 1;
    } else {
        layout = 2;
    }
    for (player = 0; player < player_count; player++) {
        if (has_special_board[player] == 0 || riders[player].chosen_character == CHARACTER_OWN_BOARDS) {
            longer = 0;
        } else {
            longer = 1;
        }
        o->pitch[player] = board_list_layouts[layout].pitch[longer];
        o->y[player] = board_list_layouts[layout].y[player & 1][longer];
        o->x[player] = board_list_places[layout][player >= 2][1];
        o->glow[player] = 0;
        o->state[player] = CURSOR_FADE_IN;
        o->tick[player] = 0;
    }
    ObjectSetUpdate(arg, BoardCursorUpdate);
}
