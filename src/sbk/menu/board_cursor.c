/* The glowing frame on the board menu's list, one for each player. */
#include "sbk.h"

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
    /* 0x18 */ s16 x[PLAYERS];
    /* 0x20 */ s16 y[PLAYERS];
    /* 0x28 */ s16 glow[PLAYERS];
    /* 0x30 */ u8 state[PLAYERS];
    /* 0x34 */ u8 tick[PLAYERS];
    /* 0x38 */ u8 pitch[PLAYERS];
} BoardCursor;

typedef struct BoardLayout {
    s16 pitch[2];
    s16 y[2][2];
} BoardLayout;

typedef struct BoardMenu {
    /* 0x00 */ u8 cursor_state[PLAYERS];
    /* 0x04 */ u8 pad04[0x28];
    /* 0x2C */ u16 notice;
    /* 0x2E */ u8 way_back;
} BoardMenu;

typedef struct MenuFlow {
    /* 0x00 */ u8 pad00[0x20];
    /* 0x20 */ s32 step;
} MenuFlow;

extern BoardLayout board_list_layouts[3];
extern s16 board_list_places[3][2][2];
extern u8 menu_mode;
extern s8 menu_places[PLAYERS];
extern u8 has_special_board[PLAYERS];
extern u8 board_menu_left;
extern BoardMenu board_menu;
extern s16 loaded_blocks[];
extern u8 player_count;
extern Object *scene_signal;
extern MenuFlow *current_task;
extern void *front_draw_list;

void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u16 alpha, u8 color);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));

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
        if (scene_signal != NULL && menu_mode != MODE_SHOP) {
            o->state[player] = CURSOR_GONE;
        }
        switch (o->state[player]) {
        case CURSOR_FADE_IN:
            o->glow[player] += 0x26;
            if (o->glow[player] >= OPAQUE) {
                o->glow[player] = OPAQUE;
                o->state[player] = CURSOR_HOLD;
            }
            break;
        case CURSOR_HOLD:
            if (o->tick[player] < 0x10) {
                o->glow[player] -= 9;
            } else {
                o->glow[player] += 9;
            }
            o->tick[player] = (o->tick[player] + 1) & 0x1F;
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
            if (current_task->step == FLOW_LEAVE) {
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
        o->y[player] = board_list_layouts[layout].y[0][(player & 1) * 2 + longer];
        o->x[player] = board_list_places[layout][0][(player >= 2) * 2 + 1];
        o->glow[player] = 0;
        o->state[player] = CURSOR_FADE_IN;
        o->tick[player] = 0;
    }
    ObjectSetUpdate(arg, BoardCursorUpdate);
}
