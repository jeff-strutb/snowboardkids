/* The board menu's list: a column of board kinds for each player, which folds
 * up into the chosen one while its levels are shown. */
#include "sbk.h"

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
    /* 0x18 */ s16 x[PLAYERS][ENTRIES];
    /* 0x40 */ s16 y[PLAYERS][ENTRIES];
    /* 0x68 */ s16 first_y[PLAYERS];
    /* 0x70 */ s16 dir[PLAYERS];
    /* 0x78 */ s16 out_x[PLAYERS];
    /* 0x80 */ s16 home_x[PLAYERS];
    /* 0x88 */ s16 top_y[PLAYERS];
    /* 0x90 */ u8 state[PLAYERS];
    /* 0x94 */ u8 tick[PLAYERS];
    /* 0x98 */ u8 count[PLAYERS];
    /* 0x9C */ u8 pitch[PLAYERS];
    /* 0xA0 */ s16 window_x;
    /* 0xA2 */ s16 window_width;
    /* 0xA4 */ s16 window_y;
    /* 0xA6 */ s16 window_height;
} BoardList;

/* Where the lists stand with one, two, or three and four players. The second
 * of each pair is for a player whose list has a fourth board. */
typedef struct BoardLayout {
    s16 pitch[2];
    s16 y[2][2];
} BoardLayout;

typedef struct MenuFlow {
    /* 0x00 */ u8 pad00[0x20];
    /* 0x20 */ s32 step;
} MenuFlow;

typedef struct BoardMenu {
    /* 0x00 */ u8 states[0x2C];
    /* 0x2C */ u16 notice;
    /* 0x2E */ u8 way_back;
} BoardMenu;

extern BoardLayout board_list_layouts[3];
extern s16 board_list_places[3][2][2]; /* out and home, for the left and the right half */
extern u8 menu_mode;
extern s16 menu_question_step[PLAYERS];
extern u8 shop_menu_choice;
extern Object *menu_object_a;
extern Object *menu_object_b;
extern Object *menu_object_c;
extern s8 menu_places[PLAYERS];
extern u8 has_special_board[PLAYERS];
extern u8 board_flash_frames[PLAYERS];
extern BoardMenu board_menu;
extern s16 loaded_blocks[];
extern u8 player_count;
extern Object *scene_signal;
extern MenuFlow *current_task;
extern void *front_draw_list;

void SheetSpriteDrawInWindow(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u8 color, s16 window_x, s16 window_y, s16 window_width, s16 window_height);
void BoardModelsInit(Object *arg);
void BoardNextModelsInit(Object *arg);
void BoardCursorInit(Object *arg);
void BoardBannerInit(Object *arg);
void BoardStatsInit(Object *arg);
void BoardMenuPartEnded(s32 part);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));

/*
 * @routine 80024A90 BoardListDraw
 * WHAT IT DOES: Draws each player's list, cut to his half of the screen; the
 *   chosen entry flashes white for a moment.
 * HOW: The last entry is the way back and is drawn with a single player only.
 *   board_flash_frames counts the flash from 1 to 7.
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
                if (board_flash_frames[player] > 0 && board_flash_frames[player] < 8) {
                    if (riders[player].chosen_board >= 9) {
                        if (i == 3 && (board_flash_frames[player] & 1)) {
                            color = 0xFF;
                        }
                    } else if (i == riders[player].chosen_board % KINDS && (board_flash_frames[player] & 1)) {
                        color = 0xFF;
                    }
                }
                SheetSpriteDrawInWindow(o->x[player][i], o->y[player][i], MemoryAddress(loaded_blocks[SHEET_SELECT]), n, FULL_SIZE, FULL_SIZE, 0, color, o->window_x - (player >= 2) * 0x8C, o->window_y, o->window_width, o->window_height);
            } else if (player_count == 1) {
                color = 0;
                if (board_flash_frames[player] > 0 && board_flash_frames[player] < 8 && board_menu.way_back == 1 && (board_flash_frames[player] & 1)) {
                    color = 0xFF;
                }
                if (menu_mode == MODE_SHOP) {
                    SheetSpriteDrawInWindow(o->x[player][i], o->y[player][i], MemoryAddress(loaded_blocks[SHEET_SHOP]), 5, FULL_SIZE, FULL_SIZE, 0, color, o->window_x - (player >= 2) * 0x88, o->window_y, o->window_width, o->window_height);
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
        if (current_task->step == FLOW_TO_SHOP) {
            o->state[player] = LIST_DRIVE_OUT;
        }
        if (current_task->step == FLOW_RETURN && o->state[player] < LIST_RETURN) {
            o->state[player] = LIST_RETURN;
        }
        if (current_task->step == FLOW_LEAVE) {
            o->state[player] = LIST_DONE;
        }
        if (scene_signal != NULL && o->state[player] < LIST_LEVELS) {
            o->state[player] = LIST_LEVELS;
        }
        switch (o->state[player]) {
        case LIST_ENTER:
            /* i counts the entries still on their way */
            i = 0;
            for (k = 0; k < o->count[player]; k++) {
                if (o->x[player][k] < o->home_x[player]) {
                    o->x[player][k] += 0x10;
                    i++;
                    if (o->x[player][k] >= o->home_x[player]) {
                        o->x[player][k] = o->home_x[player];
                    }
                }
            }
            o->tick[player]++;
            if (riders[player].chosen_character == CHARACTER_OWN_BOARDS || has_special_board[player] == 0 || shop_menu_choice == 1) {
                wanted = 4;
            } else if (has_special_board[player] != 0) {
                wanted = 5;
            }
            if (!(o->tick[player] & 1) && o->count[player] < wanted) {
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
            if (board_flash_frames[player] >= 9) {
                for (i = 0; i < o->count[player]; i++) {
                    if (i != menu_places[player]) {
                        o->x[player][i] -= 0x20;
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
            o->y[player][menu_places[player]] += o->pitch[player] * o->dir[player];
            if ((o->dir[player] == 1 && o->y[player][menu_places[player]] >= o->top_y[player]) || (o->dir[player] == -1 && o->y[player][menu_places[player]] <= o->top_y[player])) {
                o->y[player][menu_places[player]] = o->top_y[player];
                o->state[player] = LIST_LEVELS;
                menu_question_step[player] = 1;
            }
            break;
        case LIST_LEVELS:
            if (scene_signal == NULL && menu_question_step[player] == 0) {
                o->state[player] = LIST_LOWER;
            }
            if (riders[player].menu_stage == 3) {
                o->state[player] = LIST_TAKEN;
            }
            break;
        case LIST_LOWER:
            o->y[player][menu_places[player]] += o->pitch[player] * o->dir[player] * -1;
            if ((o->dir[player] == 1 && menu_places[player] * o->pitch[player] + o->first_y[player] >= o->y[player][menu_places[player]]) || (o->dir[player] == -1 && menu_places[player] * o->pitch[player] + o->first_y[player] <= o->y[player][menu_places[player]])) {
                o->y[player][menu_places[player]] = menu_places[player] * o->pitch[player] + o->first_y[player];
                o->state[player] = LIST_UNFOLD;
            }
            break;
        case LIST_UNFOLD:
            for (i = 0; i < o->count[player]; i++) {
                if (i != menu_places[player]) {
                    o->x[player][i] += 0x20;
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
            if (scene_signal != NULL) {
                for (i = 0; i < o->count[player]; i++) {
                    o->x[player][i] -= 0x20;
                }
            } else {
                o->x[player][menu_places[player]] -= 0x20;
            }
            if (o->out_x[player] >= o->x[player][menu_places[player]]) {
                o->state[player] = LIST_GONE;
            }
            break;
        case LIST_GONE:
            break;
        case LIST_DRIVE_OUT:
            o->x[player][menu_places[player]] -= 0x20;
            if (o->x[player][menu_places[player]] <= o->out_x[player]) {
                o->state[player] = LIST_OUT;
            }
            break;
        case LIST_OUT:
            break;
        case LIST_RETURN:
            o->x[player][menu_places[player]] += 0x20;
            if (o->x[player][menu_places[player]] >= o->home_x[player]) {
                o->x[player][menu_places[player]] = o->home_x[player];
                o->state[player] = LIST_BACK;
            }
            break;
        case LIST_BACK:
            if (current_task->step == FLOW_BACK) {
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
        o->first_y[player] = board_list_layouts[layout].y[0][(player & 1) * 2 + longer];
        o->top_y[player] = board_list_layouts[layout].y[0][(player & 1) * 2];
        o->home_x[player] = board_list_places[layout][0][(player >= 2) * 2 + 1];
        o->out_x[player] = board_list_places[layout][0][(player >= 2) * 2];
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
