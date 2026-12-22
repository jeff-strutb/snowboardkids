/* The levels of a board kind on the board menu: up to three lines that unfold
 * under the chosen kind, with a glowing frame. */
#include "sbk.h"
#include "save.h"

/* menu_question_step: what a player's levels do. While they are open it is the line the
 * frame is on, from 2; adding 3 to it folds them up. */
enum { LEVELS_SHUT, LEVELS_UNFOLD, LEVELS_OPEN, LEVELS_FOLD = 5, LEVELS_TAKEN = 9 };
enum { FLOW_TO_SHOP = 1, FLOW_RETURN = 3, FLOW_BACK = 4, FLOW_LEAVE = 9 };

#define PLAYERS 4
#define LEVELS 3
#define KINDS 3
#define MODE_SHOP 3
#define CHARACTER_OWN_BOARDS 5
#define SHEET_SELECT 0x21
#define FULL_SIZE 0x20
#define OPAQUE 0x100
#define HALF_SEEN 0x60
#define HOME_X -0x74

typedef struct BoardLevels {
    OBJECT_HEAD(BoardLevels);
    /* 0x18 */ s16 x[PLAYERS][LEVELS];
    /* 0x30 */ s16 y[PLAYERS][LEVELS];
    /* 0x48 */ s16 window_x;
    /* 0x4A */ s16 window_width;
    /* 0x4C */ s16 window_y;
    /* 0x4E */ s16 window_height;
    /* 0x50 */ u8 pitch[PLAYERS];
    /* 0x54 */ u8 tick[PLAYERS];
    /* 0x58 */ u8 unfolded[PLAYERS]; /* frames, three for each line */
    /* 0x5C */ u8 count[PLAYERS];
    /* 0x60 */ u16 glow[PLAYERS];
    /* 0x68 */ u16 picture[PLAYERS][LEVELS];
} BoardLevels;

typedef struct BoardLayout {
    s16 pitch[2];
    s16 y[2][2];
} BoardLayout;

typedef struct BoardMenu {
    /* 0x00 */ u8 states[0x24];
    /* 0x24 */ u8 level_count[PLAYERS];
    /* 0x28 */ u8 pad28[0x4];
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
extern s16 menu_question_step[PLAYERS];
extern u8 shop_menu_choice;
extern Object *board_levels_object;
extern u8 board_first_level[PLAYERS]; /* the line the frame starts on */
extern u8 board_menu_left;
extern BoardMenu board_menu;
extern s16 loaded_blocks[];
extern u8 player_count;
extern MenuFlow *current_task;
extern void *front_draw_list;

void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u16 alpha, u8 color);
void SheetSpriteDrawLitInWindow(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u16 alpha, u8 color, s16 window_x, s16 window_y, s16 window_width, s16 window_height);
void BoardMenuPartEnded(s32 part);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));
void BoardLevelsLeave(Object *arg);
void BoardLevelsUpdate(Object *arg);

/*
 * @routine 800275E0 BoardLevelsDraw
 * WHAT IT DOES: Draws each player's levels, the one with the frame full, the
 *   others half seen, and the frame.
 * HOW: From the last line up, so that the first lies on top while they unfold.
 * Entry: the levels. Exit: nothing.
 */
void BoardLevelsDraw(Object *arg) {
    BoardLevels *o = (BoardLevels *)arg;
    s32 player;
    s32 i;
    u16 alpha;
    u16 n;

    for (player = 0; player < player_count; player++) {
        if (menu_question_step[player] != LEVELS_SHUT) {
            if (menu_question_step[player] != LEVELS_TAKEN) {
                for (i = o->count[player] - 1; i >= 0; i--) {
                    if (menu_question_step[player] == LEVELS_UNFOLD) {
                        alpha = OPAQUE;
                    } else if (i + LEVELS_OPEN == menu_question_step[player]) {
                        alpha = OPAQUE;
                    } else {
                        alpha = HALF_SEEN;
                    }
                    SheetSpriteDrawLitInWindow(o->x[player][i], o->y[player][i], MemoryAddress(loaded_blocks[SHEET_SELECT]), o->picture[player][i], FULL_SIZE, FULL_SIZE, 0, alpha, 0, o->window_x - (player >= 2) * 0x8C, o->window_y, o->window_width, o->window_height);
                }
                if (board_menu_left == 0 && menu_question_step[player] >= LEVELS_OPEN && menu_question_step[player] < LEVELS_FOLD) {
                    if (player_count == 1) {
                        n = 0xF;
                    } else {
                        n = 0x1B;
                    }
                    SheetSpriteDrawLit(o->x[player][0], o->y[player][0] + (menu_question_step[player] - LEVELS_OPEN) * o->pitch[player], MemoryAddress(loaded_blocks[SHEET_SELECT]), n, FULL_SIZE, FULL_SIZE, 0, o->glow[player], 0);
                }
            }
        }
    }
}

/*
 * @routine 8002784C BoardLevelsReturn
 * WHAT IT DOES: Brings the single player's levels back in from the left.
 * HOW: Until they stand at home; then it waits for the flow to go on and hands
 *   back to BoardLevelsUpdate.
 * Entry: the levels. Exit: nothing.
 */
void BoardLevelsReturn(Object *arg) {
    BoardLevels *o = (BoardLevels *)arg;
    s32 i;

    if (o->x[0][0] < HOME_X) {
        for (i = 0; i < o->count[0]; i++) {
            o->x[0][i] += 0x20;
            if (o->x[0][i] >= HOME_X) {
                o->x[0][i] = HOME_X;
            }
        }
    } else if (current_task->step == FLOW_BACK) {
        ObjectSetUpdate(arg, BoardLevelsUpdate);
    }
    DrawQueueAdd(&front_draw_list, BoardLevelsDraw, arg);
}

/*
 * @routine 80027914 BoardLevelsLeave
 * WHAT IT DOES: Takes the single player's levels out to the left when the menu
 *   goes over to another one.
 * HOW: Out there it waits: the flow either calls them back or ends them.
 * Entry: the levels. Exit: nothing.
 */
void BoardLevelsLeave(Object *arg) {
    BoardLevels *o = (BoardLevels *)arg;
    s32 i;

    if (o->x[0][0] > -0xE8) {
        for (i = 0; i < o->count[0]; i++) {
            o->x[0][i] -= 0x20;
        }
        if (o->x[0][0] <= -0xE8) {
            o->x[0][0] = -0xE8;
        }
    } else if (current_task->step == FLOW_RETURN) {
        ObjectSetUpdate(arg, BoardLevelsReturn);
    }
    if (current_task->step == FLOW_LEAVE) {
        ObjectFree(arg);
    } else {
        DrawQueueAdd(&front_draw_list, BoardLevelsDraw, arg);
    }
}

/*
 * @routine 80027A08 BoardLevelsEnd
 * WHAT IT DOES: Takes all levels out to the left when the boards are chosen.
 * HOW: Ends when player 0's first line is out, or at once when a single player
 *   has none. That first way out leaves board_levels_object set and does not report.
 * Entry: the levels. Exit: nothing; it frees itself and clears board_levels_object.
 */
void BoardLevelsEnd(Object *arg) {
    BoardLevels *o = (BoardLevels *)arg;
    s32 player;
    s32 i;

    for (player = 0; player < player_count; player++) {
        for (i = 0; i < o->count[player]; i++) {
            o->x[player][i] -= 0x20;
        }
    }
    if (player_count == 1 && o->count[0] == 0) {
        ObjectFree(arg);
    } else if (o->x[0][0] <= -0xE0) {
        ObjectFree(arg);
        BoardMenuPartEnded(8);
        board_levels_object = NULL;
    } else {
        DrawQueueAdd(&front_draw_list, BoardLevelsDraw, arg);
    }
}

/*
 * @routine 80027AF8 BoardLevelsUpdate
 * WHAT IT DOES: Runs each player's levels: finds which ones he has, unfolds
 *   them, lets the frame glow, folds them up.
 * HOW: A line is there when its board is owned; of the special boards the shop
 *   shows those in stock, and of the others one level more than is owned. The
 *   character with boards of his own has one line. Unfolding, line n starts to
 *   move at the top and stops after 3n+3 frames of a third of the pitch; folding
 *   takes 2n+3 frames of a half. Then the lines are put back at the top.
 * Entry: the levels. Exit: nothing; menu_question_step goes to the frame's line when they are
 *   open, to 0 when they are shut, and board_menu has their number.
 */
void BoardLevelsUpdate(Object *arg) {
    BoardLevels *o = (BoardLevels *)arg;
    s32 player;
    s32 i;
    s32 bit;
    s32 layout;
    s16 dir;

    if (riders[0].menu_stage == 3) {
        ObjectSetUpdate(arg, BoardLevelsEnd);
        for (player = 0; player < player_count; player++) {
            o->glow[player] = OPAQUE;
        }
    } else if (current_task->step == FLOW_TO_SHOP) {
        ObjectSetUpdate(arg, BoardLevelsLeave);
        o->glow[0] = OPAQUE;
        o->tick[0] = 0;
    } else {
        for (player = 0; player < player_count; player++) {
            if (riders[player].menu_stage != 2) {
                if (menu_question_step[player] == LEVELS_UNFOLD || (menu_question_step[player] >= LEVELS_FOLD && menu_question_step[player] < LEVELS_TAKEN)) {
                    if (menu_question_step[player] == LEVELS_UNFOLD && o->count[player] == 0) {
                        if (riders[player].chosen_character == CHARACTER_OWN_BOARDS) {
                            o->count[player] = 1;
                            if (player_count == 1) {
                                o->picture[player][0] = 9;
                            } else {
                                o->picture[player][0] = 0x1C;
                            }
                        } else {
                            bit = 1;
                            for (i = 0; i < LEVELS; i++) {
                                if (riders[player].chosen_board >= 9) {
                                    if (menu_mode == MODE_SHOP) {
                                        if (save_records[player].specials_on_sale & bit) {
                                            o->count[player]++;
                                            if (player_count == 1) {
                                                o->picture[player][o->count[player] - 1] = i + 0xC;
                                            } else {
                                                o->picture[player][o->count[player] - 1] = i + 0x1F;
                                            }
                                        }
                                        bit <<= 1;
                                    } else if (save_records[player].boards[i + 9] != -1) {
                                        o->count[player]++;
                                        if (player_count == 1) {
                                            o->picture[player][o->count[player] - 1] = i + 0xC;
                                        } else {
                                            o->picture[player][o->count[player] - 1] = i + 0x1F;
                                        }
                                    }
                                } else if (save_records[player].boards[riders[player].chosen_board % KINDS + i * KINDS] != -1) {
                                    o->count[player]++;
                                    if (player_count == 1) {
                                        o->picture[player][i] = i + 9;
                                    } else {
                                        o->picture[player][i] = i + 0x1C;
                                    }
                                }
                            }
                            if (menu_mode == MODE_SHOP && shop_menu_choice == 0) {
                                if (riders[player].chosen_board < 9) {
                                    o->count[player]++;
                                }
                                if (o->count[player] >= 4) {
                                    o->count[player] = 3;
                                }
                                if (riders[player].chosen_board < 9) {
                                    o->picture[player][o->count[player] - 1] = o->count[player] + 8;
                                }
                            }
                        }
                    }
                    if (menu_question_step[player] == LEVELS_UNFOLD) {
                        dir = 1;
                    } else {
                        dir = -1;
                    }
                    for (i = 0; i < o->count[player]; i++) {
                        if (dir == 1) {
                            if (o->unfolded[player] < i * 3 + 3) {
                                o->y[player][i] += o->pitch[player] / 3;
                            }
                        } else {
                            if (o->unfolded[player] <= i * 2 + 2) {
                                o->y[player][i] -= o->pitch[player] / 2;
                            }
                        }
                    }
                    if (dir == 1) {
                        o->unfolded[player]++;
                    } else {
                        o->unfolded[player]--;
                    }
                    if (dir == 1) {
                        if (o->unfolded[player] == o->count[player] * 3) {
                            menu_question_step[player] = board_first_level[player] + LEVELS_OPEN;
                        }
                    } else {
                        if (o->unfolded[player] == 0) {
                            menu_question_step[player] = LEVELS_SHUT;
                            o->count[player] = 0;
                            if (player_count < 3) {
                                layout = player_count - 1;
                            } else {
                                layout = 2;
                            }
                            for (i = 0; i < LEVELS; i++) {
                                o->y[player][i] = board_list_layouts[layout].y[0][(player & 1) * 2];
                            }
                        }
                    }
                }
                if (menu_question_step[player] >= LEVELS_OPEN && menu_question_step[player] < LEVELS_FOLD) {
                    if (o->tick[player] < 0x10) {
                        o->glow[player] -= 9;
                    } else {
                        o->glow[player] += 9;
                    }
                    o->tick[player] = (o->tick[player] + 1) & 0x1F;
                }
            }
            board_menu.level_count[player] = o->count[player];
        }
    }
    DrawQueueAdd(&front_draw_list, BoardLevelsDraw, arg);
}

/*
 * @routine 80028194 BoardLevelsInit
 * WHAT IT DOES: Starts the levels, folded up at the top of each player's list.
 * HOW: The places come from the list's two tables, a little further right.
 *   With three or four players the pitch is always 0xC.
 * Entry: the object. Exit: nothing.
 */
void BoardLevelsInit(Object *arg) {
    BoardLevels *o = (BoardLevels *)arg;
    s32 player;
    s32 i;
    s32 layout;
    s32 indent;

    if (player_count < 3) {
        layout = player_count - 1;
    } else {
        layout = 2;
    }
    for (player = 0; player < player_count; player++) {
        if (player_count >= 3) {
            o->pitch[player] = 0xC;
        } else {
            o->pitch[player] = board_list_layouts[layout].pitch[0];
        }
        o->count[player] = 0;
        o->glow[player] = OPAQUE;
        if (player_count == 1) {
            indent = 8;
        } else {
            indent = 4;
        }
        for (i = 0; i < LEVELS; i++) {
            o->x[player][i] = board_list_places[layout][0][(player >= 2) * 2 + 1] + indent;
            o->y[player][i] = board_list_layouts[layout].y[0][(player & 1) * 2];
        }
    }
    o->window_width = 0xA0;
    o->window_y = 0x78;
    o->window_height = 0x78;
    if (player_count == 1) {
        o->window_x = 0xA0;
    } else if (player_count == 2) {
        o->window_x = 0x7E;
    } else {
        o->window_x = 0x88;
    }
    ObjectSetUpdate(arg, BoardLevelsUpdate);
}
