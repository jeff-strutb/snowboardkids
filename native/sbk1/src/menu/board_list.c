/* The board menu's list: a column of board kinds for each player, which folds
 * up into the chosen one while its levels are shown. */
#include "menu.h"

enum {
    LIST_ENTER, LIST_CHOOSE, LIST_FOLD, LIST_LIFT, LIST_LEVELS, LIST_LOWER, LIST_UNFOLD,
    LIST_TAKEN, LIST_GONE, LIST_DRIVE_OUT, LIST_OUT, LIST_RETURN, LIST_BACK, LIST_DONE
};
enum { FLOW_TO_SHOP = 1, FLOW_RETURN = 3, FLOW_BACK = 4, FLOW_LEAVE = 9 };

#define PLAYERS 4
#define ENTRIES 5
#define KINDS 3
#define MODE_SHOP 3
#define CHARACTER_OWN_BOARDS 5
#define SHEET_SELECT 0x21
#define SHEET_SHOP 0x27
#define FULL_SIZE 0x20

typedef struct BoardList {
    OBJECT_HEAD(BoardList);
    s16 x[PLAYERS][ENTRIES];
    s16 y[PLAYERS][ENTRIES];
    s16 first_y[PLAYERS];
    s16 dir[PLAYERS];
    s16 out_x[PLAYERS];
    s16 home_x[PLAYERS];
    s16 top_y[PLAYERS];
    u8 state[PLAYERS];
    u8 tick[PLAYERS];
    u8 count[PLAYERS];
    u8 pitch[PLAYERS];
    s16 window_x;
    s16 window_width;
    s16 window_y;
    s16 window_height;
} BoardList;
OBJECT_FITS(BoardList);

extern u8 menu_mode;
extern s16 menu_question_step[PLAYERS];
extern u8 shop_menu_choice;
extern s8 menu_places[PLAYERS];
extern u8 has_special_board[PLAYERS];
extern u8 board_flash_frames[PLAYERS];
extern u8 player_count;
extern s32 scene_signal;               /* not 0 once the menu is left */
extern MenuFlow *current_task;

/*
 * @routine 80024A90 BoardListDraw
 * WHAT IT DOES: Draws each player's list, cut to his half of the screen; the
 *   chosen entry flashes white for a moment.
 * HOW: The last entry is the way back and is drawn with a single player only.
 *   board_flash_frames counts the flash, in ticks, through 7 frames.
 * Entry: the list. Exit: nothing.
 */
void BoardListDraw(Object *arg) {
    BoardList *o = (BoardList *)arg;
    s32 player;
    s32 i;
    u16 n;
    u8 color;

    for (player = 0; player < player_count; player++) {
        for (i = 0; i < o->count[player]; i++) {
            if (i < o->count[player] - 1) {
                if (player_count == 1) {
                    if (riders[player].chosen_character != CHARACTER_OWN_BOARDS) {
                        n = i + 1;
                    } else {
                        n = i + 6;
                    }
                } else {
                    if (riders[player].chosen_character != CHARACTER_OWN_BOARDS) {
                        n = i + 0x14;
                    } else {
                        n = i + 0x18;
                    }
                }
                color = 0;
                if (board_flash_frames[player] > 0 && board_flash_frames[player] < TICKS(8)) {
                    if (riders[player].chosen_board >= 9) {
                        if (i == 3 && (FRAMES(board_flash_frames[player]) & 1)) {
                            color = 0xFF;
                        }
                    } else if (i == riders[player].chosen_board % KINDS && (FRAMES(board_flash_frames[player]) & 1)) {
                        color = 0xFF;
                    }
                }
                SheetSpriteDrawInWindow(o->x[player][i], o->y[player][i], MemoryAddress(loaded_blocks[SHEET_SELECT]), n, FULL_SIZE, FULL_SIZE, 0, color, o->window_x - (player >= 2) * 0x8C, o->window_y, o->window_width, o->window_height);
            } else if (player_count == 1) {
                color = 0;
                if (board_flash_frames[player] > 0 && board_flash_frames[player] < TICKS(8) && board_menu.way_back == 1 && (FRAMES(board_flash_frames[player]) & 1)) {
                    color = 0xFF;
                }
                if (menu_mode == MODE_SHOP) {
                    SheetSpriteDrawInWindow(o->x[player][i], o->y[player][i], MemoryAddress(loaded_blocks[SHEET_SHOP]), 5, FULL_SIZE, FULL_SIZE, 0, color, o->window_x - (player >= 2) * 0x88, o->window_y, o->window_width, o->window_height);
                } else if (net_board_choice) {
                    BoxFill(o->x[player][i], o->y[player][i], 96, 16, 100, 90, 120);
                    BoxFill(o->x[player][i] + 1, o->y[player][i] + 1, 94, 14, color, color, color);
                    AsciiTextDraw(o->x[player][i] + 16, o->y[player][i] + 4, (const u8 *)"TO LOBBY", 0, 0x100);
                } else {
                    SheetSpriteDrawInWindow(o->x[player][i], o->y[player][i], MemoryAddress(loaded_blocks[SHEET_SELECT]), 5, FULL_SIZE, FULL_SIZE, 0, color, o->window_x - (player >= 2) * 0x88, o->window_y, o->window_width, o->window_height);
                }
            }
        }
    }
}

/*
 * @routine 80024E98 BoardListUpdate
 * WHAT IT DOES: Runs each player's list: the entries come in one after another,
 *   the others leave when a kind is chosen, that kind goes to the top, and back.
 * HOW: Every second frame one more entry sets off, up to four, or five for a
 *   player with a fourth board. When all stand the other parts of the menu are
 *   made. menu_question_step is set to 1 when the chosen kind is at the top: the levels open.
 *   Player 0's state decides for all when the list ends.
 * Entry: the list. Exit: nothing; it frees itself.
 */
void BoardListUpdate(Object *arg) {
    BoardList *o = (BoardList *)arg;
    s32 player;
    s32 i;
    s32 k;
    u8 wanted;

    for (player = 0; player < player_count; player++) {
        if (current_task->flow == FLOW_TO_SHOP) {
            o->state[player] = LIST_DRIVE_OUT;
        }
        if (current_task->flow == FLOW_RETURN && o->state[player] < LIST_RETURN) {
            o->state[player] = LIST_RETURN;
        }
        if (current_task->flow == FLOW_LEAVE) {
            o->state[player] = LIST_DONE;
        }
        if (scene_signal != 0 && o->state[player] < LIST_LEVELS) {
            o->state[player] = LIST_LEVELS;
        }
        switch (o->state[player]) {
        case LIST_ENTER:
            /* i counts the entries still on their way */
            i = 0;
            for (k = 0; k < o->count[player]; k++) {
                if (o->x[player][k] < o->home_x[player]) {
                    o->x[player][k] += TickStep(0x10);
                    i++;
                    if (o->x[player][k] >= o->home_x[player]) {
                        o->x[player][k] = o->home_x[player];
                    }
                }
            }
            o->tick[player]++;
            if (riders[player].chosen_character == CHARACTER_OWN_BOARDS || has_special_board[player] == 0 || shop_menu_choice == 1) {
                wanted = 4;
            } else {
                wanted = 5;
            }
            if (o->tick[player] % TICKS(2) == 0 && o->count[player] < wanted) {
                o->count[player]++;
            }
            if (i == 0) {
                o->state[player] = LIST_CHOOSE;
                if (player_count == 1) {
                    menu_object_b = ObjectMake(BoardModelsInit, 0, 0x63);
                    menu_object_c = ObjectMake(BoardNextModelsInit, 0, 0x62);
                    ObjectMake(BoardBannerInit, 0, 0x60);
                } else if (player == 0) {
                    ObjectMake(BoardStatsInit, 0, 0x62);
                    menu_object_a = ObjectMake(BoardCursorInit, 0, 0x64);
                }
            }
            break;
        case LIST_CHOOSE:
            if (riders[player].menu_stage == 1) {
                o->state[player] = LIST_FOLD;
            }
            break;
        case LIST_FOLD:
            if (board_flash_frames[player] >= TICKS(9)) {
                for (i = 0; i < o->count[player]; i++) {
                    if (i != menu_places[player]) {
                        o->x[player][i] -= TickStep(0x20);
                    }
                }
                if (menu_places[player] != 0) {
                    if (o->out_x[player] >= o->x[player][0]) {
                        o->state[player] = LIST_LIFT;
                    }
                } else {
                    if (o->out_x[player] >= o->x[player][1]) {
                        o->state[player] = LIST_LIFT;
                    }
                }
                if (o->state[player] == LIST_LIFT) {
                    if (o->y[player][menu_places[player]] < o->top_y[player]) {
                        o->dir[player] = 1;
                    } else {
                        o->dir[player] = -1;
                    }
                }
            }
            break;
        case LIST_LIFT:
            o->y[player][menu_places[player]] += TickStep(o->pitch[player]) * o->dir[player];
            if ((o->dir[player] == 1 && o->y[player][menu_places[player]] >= o->top_y[player]) || (o->dir[player] == -1 && o->y[player][menu_places[player]] <= o->top_y[player])) {
                o->y[player][menu_places[player]] = o->top_y[player];
                o->state[player] = LIST_LEVELS;
                menu_question_step[player] = 1;
            }
            break;
        case LIST_LEVELS:
            if (scene_signal == 0 && menu_question_step[player] == 0) {
                o->state[player] = LIST_LOWER;
            }
            if (riders[player].menu_stage == 3) {
                o->state[player] = LIST_TAKEN;
            }
            break;
        case LIST_LOWER:
            o->y[player][menu_places[player]] += TickStep(o->pitch[player]) * o->dir[player] * -1;
            if ((o->dir[player] == 1 && menu_places[player] * o->pitch[player] + o->first_y[player] >= o->y[player][menu_places[player]]) || (o->dir[player] == -1 && menu_places[player] * o->pitch[player] + o->first_y[player] <= o->y[player][menu_places[player]])) {
                o->y[player][menu_places[player]] = menu_places[player] * o->pitch[player] + o->first_y[player];
                o->state[player] = LIST_UNFOLD;
            }
            break;
        case LIST_UNFOLD:
            for (i = 0; i < o->count[player]; i++) {
                if (i != menu_places[player]) {
                    o->x[player][i] += TickStep(0x20);
                }
            }
            if (menu_places[player] != 0) {
                if (o->x[player][0] >= o->home_x[player]) {
                    o->state[player] = LIST_CHOOSE;
                }
            } else {
                if (o->x[player][1] >= o->home_x[player]) {
                    o->state[player] = LIST_CHOOSE;
                }
            }
            if (o->state[player] == LIST_CHOOSE) {
                riders[player].menu_stage = 0;
            }
            break;
        case LIST_TAKEN:
            if (scene_signal != 0) {
                for (i = 0; i < o->count[player]; i++) {
                    o->x[player][i] -= TickStep(0x20);
                }
            } else {
                o->x[player][menu_places[player]] -= TickStep(0x20);
            }
            if (o->out_x[player] >= o->x[player][menu_places[player]]) {
                o->state[player] = LIST_GONE;
            }
            break;
        case LIST_GONE:
            break;
        case LIST_DRIVE_OUT:
            o->x[player][menu_places[player]] -= TickStep(0x20);
            if (o->x[player][menu_places[player]] <= o->out_x[player]) {
                o->state[player] = LIST_OUT;
            }
            break;
        case LIST_OUT:
            break;
        case LIST_RETURN:
            o->x[player][menu_places[player]] += TickStep(0x20);
            if (o->x[player][menu_places[player]] >= o->home_x[player]) {
                o->x[player][menu_places[player]] = o->home_x[player];
                o->state[player] = LIST_BACK;
            }
            break;
        case LIST_BACK:
            if (current_task->flow == FLOW_BACK) {
                o->state[player] = LIST_LEVELS;
            }
            break;
        case LIST_DONE:
            break;
        }
    }
    if (o->state[0] == LIST_GONE || o->state[0] == LIST_DONE) {
        ObjectFree(arg);
        BoardMenuPartEnded(3);
    } else {
        DrawQueueAdd(&front_draw_list, BoardListDraw, arg);
    }
}

/*
 * @routine 800257F0 BoardListInit
 * WHAT IT DOES: Starts the lists, one entry each, out at the left.
 * HOW: Takes the places for this number of players from two tables; three and
 *   four share one. A list with a fourth board is packed closer.
 * Entry: the object. Exit: nothing.
 */
void BoardListInit(Object *arg) {
    BoardList *o = (BoardList *)arg;
    s32 player;
    s32 i;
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
        o->first_y[player] = board_list_layouts[layout].y[player & 1][longer];
        o->top_y[player] = board_list_layouts[layout].y[player & 1][0];
        o->home_x[player] = board_list_places[layout][player >= 2][1];
        o->out_x[player] = board_list_places[layout][player >= 2][0];
        o->window_y = 0x78;
        o->window_width = 0xA0;
        o->window_height = 0x78;
        if (player_count == 1) {
            o->window_x = 0xA0;
        } else if (player_count == 2) {
            o->window_x = 0x7E;
        } else {
            o->window_x = 0x88;
        }
        for (i = 0; i < ENTRIES; i++) {
            o->x[player][i] = o->out_x[player];
            o->y[player][i] = o->first_y[player] + i * o->pitch[player];
        }
        o->tick[player] = 0;
        o->count[player] = 1;
        o->state[player] = LIST_ENTER;
    }
    ObjectSetUpdate(arg, BoardListUpdate);
}
