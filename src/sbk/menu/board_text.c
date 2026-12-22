/* The text of the board menu for a single player: what the board under the
 * cursor is like, its level, and in the shop its price. */
#include "sbk.h"
#include "save.h"

enum { TEXT_FADE_IN, TEXT_HOLD, TEXT_LEAVE, TEXT_GONE, TEXT_AWAY, TEXT_RETURN, TEXT_BACK };
enum { FLOW_STAY, FLOW_TO_SHOP, FLOW_RETURN = 3, FLOW_BACK, FLOW_LEAVE = 9 };

#define MODE_SHOP 3
#define KINDS 3
#define OPAQUE 0x100
#define HOME_X -0x84

/* signs a line of text is made of, besides the digits and letters */
#define SIGN_MONEY 0x10
#define SIGN_UNKNOWN 0x2B
#define SIGN_COLOR 0xFFFC
#define SIGN_END 0xFFFF

typedef struct BoardText {
    OBJECT_HEAD(BoardText);
    /* 0x18 */ s16 x;
    /* 0x1A */ s16 y;
    /* 0x1C */ s16 alpha;
    /* 0x1E */ u8 state;
    /* 0x1F */ u8 level; /* kept while the levels fold up */
    /* 0x20 */ u8 held;
} BoardText;

typedef struct BoardMenu {
    /* 0x00 */ u8 states[0x2C];
    /* 0x2C */ u16 notice; /* 1 not enough money, 2 out of stock */
    /* 0x2E */ u8 way_back;
} BoardMenu;

typedef struct MenuFlow {
    /* 0x00 */ u8 pad00[0x20];
    /* 0x20 */ s32 step;
} MenuFlow;

extern u32 board_prices[];        /* the boards' prices */
extern u16 board_kind_texts[][35];    /* "SLOW, BUT EASY TO CONTROL." ... */
extern u16 select_board_level_text[];        /* "SELECT BOARD LEVEL." */
extern u16 board_level_texts[][24];    /* "FREE STYLE LEVEL" ... */
extern u16 special_board_texts[][48];    /* "FAST AND EASY TO CONTROL." ... */
extern u16 shop_refusal_texts[][25];    /* "NOT ENOUGH MONEY.", "OUT OF STOCK." */
extern u8 menu_mode;
extern s16 menu_question_step[4];
extern u8 shop_menu_choice;
extern s8 menu_places[4];
extern u8 board_level_text_on[4];
extern u8 special_boards[4][KINDS]; /* the special boards in the list */
extern BoardMenu board_menu;
extern MenuFlow *current_task;
extern void *front_draw_list;

void TextDrawColour(s16 x, s16 y, u16 *text, u8 small, u16 alpha, u16 arg);
void BoardMenuPartEnded(s32 part);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));

/*
 * @routine 80026C4C BoardTextDraw
 * WHAT IT DOES: Writes the text: while the cursor is on a kind what that kind is
 *   like, while it is on the levels which level, and in the shop the level's
 *   number and price.
 * HOW: A notice takes everything else's place. The level is kept while the
 *   levels fold up, since the step in menu_question_step no longer tells it. The price is
 *   turned into signs from its last digit on, in a field of 5, 6 or 7; an
 *   ordinary board's first level has five signs that are no digits instead.
 * Entry: the text. Exit: nothing.
 */
void BoardTextDraw(Object *arg) {
    BoardText *o = (BoardText *)arg;
    u16 *text;
    u16 line[10];
    s32 i;
    s32 digits;
    u32 price;
    s32 unused[2];
    u16 level;
    u16 kind;

    if (board_menu.notice == 0) {
        if (board_level_text_on[0] == 0 && (riders[0].menu_stage == 0 || riders[0].menu_stage == 3 || riders[0].menu_stage == 9)) {
            if (board_menu.way_back == 1) {
                kind = 3;
            } else if (board_menu.way_back == 2) {
                kind = 4;
            } else if (riders[0].chosen_board >= 9 && riders[0].chosen_board < 12) {
                kind = 5;
            } else {
                kind = riders[0].chosen_board % KINDS;
            }
            text = board_kind_texts[kind];
        } else {
            if (menu_question_step[0] < 2 || menu_question_step[0] == 9) {
                level = 1;
            } else if (menu_question_step[0] < 5) {
                level = menu_question_step[0] - 1;
            }
            if (menu_question_step[0] >= 5 && menu_question_step[0] != 9) {
                o->held = 1;
            }
            if (o->held == 0) {
                o->level = level;
            } else {
                level = o->level;
            }
            if (menu_mode == MODE_SHOP && riders[0].chosen_board < 9) {
                text = board_level_texts[riders[0].chosen_board % KINDS];
            } else if (riders[0].chosen_board >= 9 && riders[0].chosen_board < 12) {
                i = special_boards[0][level - 1] % KINDS;
                text = special_board_texts[i];
            } else {
                text = select_board_level_text;
            }
        }
        TextDrawColour(o->x, o->y, text, 1, o->alpha, 0);
        if (menu_mode == MODE_SHOP && (riders[0].menu_stage == 1 || riders[0].menu_stage == 2)) {
            if (menu_places[0] != 3 || (save_records[0].specials_on_sale & 7) == 0) {
                line[0] = SIGN_COLOR;
                line[1] = 6;
                line[2] = level;
                line[3] = SIGN_END;
                TextDrawColour(o->x + 0x48, o->y + 0x10, line, 1, o->alpha, 0);
            }
            if (shop_menu_choice == 0) {
                line[0] = SIGN_COLOR;
                line[1] = 6;
                if (level >= 2 || riders[0].chosen_board >= 9) {
                    if (riders[0].chosen_board >= 9) {
                        i = special_boards[0][level - 1];
                    } else {
                        i = riders[0].chosen_board % KINDS + level * KINDS - KINDS;
                    }
                    price = board_prices[i];
                    if (price < 10000) {
                        digits = 5;
                    } else if (price < 100000) {
                        digits = 6;
                    } else {
                        digits = 7;
                    }
                    for (i = 0; price != 0; i++) {
                        line[digits - i] = price % 10;
                        price /= 10;
                    }
                    line[digits + 1] = SIGN_MONEY;
                    line[digits + 2] = SIGN_END;
                    if (riders[0].chosen_board >= 9) {
                        price = 0;
                    }
                } else {
                    for (i = 2; i < 7; i++) line[i] = SIGN_UNKNOWN;
                    line[7] = SIGN_END;
                }
                TextDrawColour(o->x + 0x20, o->y + 0x20, line, 1, o->alpha, 0);
            }
        }
    } else {
        text = shop_refusal_texts[board_menu.notice - 1];
        TextDrawColour(o->x, o->y, text, 1, o->alpha, 0);
    }
}

/*
 * @routine 800271CC BoardTextUpdate
 * WHAT IT DOES: Fades the text in and moves it out and back with its window.
 * HOW: Follows the menu's flow as the window does. The kept level is let go as
 *   soon as the cursor is on the kinds again.
 * Entry: the text. Exit: nothing.
 */
void BoardTextUpdate(Object *arg) {
    BoardText *o = (BoardText *)arg;

    if (current_task->step == FLOW_TO_SHOP) {
        o->state = TEXT_LEAVE;
    }
    if (current_task->step == FLOW_RETURN && o->state < TEXT_RETURN) {
        o->state = TEXT_RETURN;
    }
    switch (o->state) {
    case TEXT_FADE_IN:
        o->alpha += 0x26;
        if (o->alpha >= OPAQUE) {
            o->alpha = OPAQUE;
            o->state = TEXT_HOLD;
        }
        break;
    case TEXT_HOLD:
        if (riders[0].menu_stage == 3) {
            o->state = TEXT_LEAVE;
        }
        break;
    case TEXT_LEAVE:
        o->x -= 0x20;
        if (o->x <= -0x100) {
            if (current_task->step != FLOW_STAY) {
                o->state = TEXT_AWAY;
            } else {
                o->state = TEXT_GONE;
            }
        }
        break;
    case TEXT_GONE:
        break;
    case TEXT_AWAY:
        if (current_task->step == FLOW_LEAVE) {
            o->state = TEXT_GONE;
        }
        break;
    case TEXT_RETURN:
        o->x += 0x20;
        if (o->x >= HOME_X) {
            o->x = HOME_X;
            o->state = TEXT_BACK;
        }
        break;
    case TEXT_BACK:
        if (current_task->step == FLOW_BACK) {
            o->state = TEXT_HOLD;
        }
        break;
    }
    if (riders[0].menu_stage == 0) {
        o->held = 0;
    }
    if (o->state == TEXT_GONE) {
        ObjectFree(arg);
        BoardMenuPartEnded(6);
    } else {
        DrawQueueAdd(&front_draw_list, BoardTextDraw, arg);
    }
}

/*
 * @routine 800273C4 BoardTextInit
 * WHAT IT DOES: Starts the text, clear.
 * HOW: Sets its place and state and hands it to BoardTextUpdate.
 * Entry: the object. Exit: nothing.
 */
void BoardTextInit(Object *arg) {
    BoardText *o = (BoardText *)arg;

    o->x = HOME_X;
    o->y = 0xC;
    o->alpha = 0;
    o->state = TEXT_FADE_IN;
    o->held = 0;
    o->level = 0;
    ObjectSetUpdate(arg, BoardTextUpdate);
}
