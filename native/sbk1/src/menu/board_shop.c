/* The board shop: its entries, the list of boards to buy, and the paint box
 * where a board of one's own gets another design. The objects it starts draw
 * it; they and these routines talk through board_menu and its neighbours. */
#include "menu.h"

#define PLAYERS 4
#define KINDS 3             /* of boards in the list; each has three levels */
#define BOARDS 9            /* the ones that can be bought */
#define SPECIAL_BOARDS 3    /* 9 to 11, given for what the player has done */
#define NOT_OWNED -1
#define PAGE_LENGTH 7       /* designs on a page of the paint box */
#define PAGES 2

/* buttons, the stick counted as the pad's arrows */
#define BUTTON_A 0x8000
#define BUTTON_B 0x4000
#define BUTTON_START 0x1000
#define BUTTON_UP 0x10800
#define BUTTON_DOWN 0x20400
#define BUTTON_LEFT 0x80200

#define BLACK 0xFF
#define FADE_STEP 0x24
#define FULL_BRIGHT 0x100
#define LEAVE_FRAMES 8
#define LIST_SPEED 0x800000 /* how far the list moves for one board */

#define SOUND_PICK 1
#define SOUND_PAINT 0x17
#define SOUND_CANCEL 0x18
#define SOUND_MOVE 0x19
#define VOICE_WELCOME 0x44
#define VOICE_SOLD 0x45
#define VOICE_GOODBYE 0x46
#define VOICE_TOO_DEAR 0x47
#define VOICE_SURE 0x49
#define VOLUME 0x32

/* the shop's entries */
enum { ENTRY_BUY, ENTRY_PAINT, ENTRY_LEAVE };

/* the shop cursor's state */
enum { CURSOR_FADE_IN, CURSOR_GLOW, CURSOR_PICKED };

/* riders[0].menu_stage: what the shop and its objects tell each other */
enum { MENU_OPEN, MENU_CLOSING, MENU_CLOSED, LIST_LEAVES, LIST_DONE = 9 };

/* menu_question_step[0]: which level of the chosen kind is under the cursor */
enum { LEVEL_NONE, LEVEL_FIRST = 2, LEVEL_LAST = 4, LEVEL_CLOSING = 5, LEVEL_OPENING = 9 };

/* what a board in the window does */
enum { BOARD_HOLD = 1, BOARD_STILL = 7 };

/* what the shop has to say in the list */
enum { NOTICE_NONE, NOTICE_TOO_DEAR, NOTICE_OWNED };

/* the paint box's state and its entries after the designs */
enum { PAINT_OUT, PAINT_COMING, PAINT_OPEN, PAINT_TURNS_PAGE, PAINT_SPARKS = 6 };
enum { PAINT_NEXT_PAGE = 7, PAINT_BACK, PAINT_LEAVE };

#define MONEY riders[0].money /* the first rider's, in G */
#define BOARD riders[0].chosen_board
#define DESIGN riders[0].chosen_design

extern u32 board_prices[12];          /* what each board costs */
extern u16 shop_page_colors[PAGES * PAGE_LENGTH]; /* the designs of the paint box, page by page */
extern u8 draw_wait_length;
extern s16 screen_dark;              /* the fade as drawn */
extern u8 board_menu_leave_frames;               /* ticks since the list was left */
extern u8 choice_blink;               /* ticks since something was picked */
extern s16 menu_question_step[PLAYERS];
extern u8 shop_menu_choice;               /* the entry the shop's cursor is on */
extern u16 menu_hold_frames[4];           /* how long an arrow has been held, in ticks */
extern u8 menu_cancelled;
extern s8 menu_places[PLAYERS];      /* the place in the list the cursor is on */
extern u8 has_special_board[PLAYERS];      /* 1 when there are special boards to show */
extern u8 board_flash_frames[PLAYERS];      /* ticks since the levels began to open */
extern u8 board_level_text_on;
extern u8 board_first_level[PLAYERS];
extern u8 board_menu_left;
extern u8 board_scroll_step[PLAYERS];      /* 0 still, odd while the list moves */
extern u16 board_design_tried;              /* the design to show instead, from 1 */
extern s32 board_list_offset[PLAYERS];     /* how far the boards have to move */
extern u8 board_list[PLAYERS][4];   /* the boards in the list, by place */
extern u8 special_boards[PLAYERS][SPECIAL_BOARDS]; /* the special boards in stock, by level */
extern u8 shop_welcome_said;               /* the shop has said welcome */
extern u8 shop_greeting_due;               /* 1: the shop's second greeting is due */
extern u8 shop_color_cursor;               /* the paint box's entry the cursor is on */
extern u8 shop_color_page;               /* the paint box's page */
extern u8 shop_color_cursor_hidden;               /* 1: the paint box's cursor is hidden */
extern s16 paint_view_height;              /* the second view's height, as it closes */
extern u8 player_count;               /* how many players */
extern u8 frames_free;
extern u8 drawing_off;
extern s32 scene_signal;              /* objects that are ready; also the screen's result */
extern Scene *current_task;
extern s32 buttons_held[PLAYERS];     /* the buttons held */
extern s32 buttons_pressed[PLAYERS];     /* the buttons just pressed */

/*
 * @routine 800097E0 ShopOpen
 * WHAT IT DOES: Opens the board shop.
 * HOW: Sets the narrow view and the four cameras that go round a board, loads
 *   the sheets, the boards' models and textures, starts the backdrop and clears
 *   what the shop's objects read. A special board won since the last visit is
 *   marked as told and makes the shop greet the player with it.
 * Entry: nothing. Exit: the shop runs from the next tick on.
 */
void ShopOpen(void) {
    s32 i;
    s32 bit;

    net_board_choice = 0;
    SongPlay(3);
    CameraResetAll();
    ViewsReset();
    ViewOpen(0, 232, 120, 144, 208, 160, 240, 0.6666667f);
    for (i = 0; i < PLAYERS; i++) {
        cameras[i].update = OrbitViewRun;
        cameras[i].nearer = 0xA40000;
        has_special_board[i] = 0;
        board_first_level[i] = 0;
    }
    draw_wait_length = 0;
    current_task->fade = BLACK;
    FileLoad(FILE_BOARD_MENU_SPRITES, 33);
    FileLoad(FILE_BIG_LETTERS, 34);
    FileLoad(FILE_NARROW_LETTERS, 35);
    FileLoad(FILE_MENU_WINDOWS, 36);
    FileLoad(FILE_MAIN_MENU_SPRITES, 37);
    FileLoad(FILE_MENU_BACKGROUND, 38);
    FileLoad(FILE_SHOP_SPRITES, 39);
    FileLoad(FILE_BOARD_MODELS, 12);
    FileLoad(FILE_BOARD_DESIGNS, 13);
    FileLoad(FILE_EFFECT_SPRITES, 28);
    ObjectListInit(0);
    ObjectMake(MenuBackgroundInit, 0, 94);
    choice_blink = 0;
    board_menu_leave_frames = 0;
    shop_color_cursor_hidden = 0;
    riders[0].menu_stage = MENU_OPEN;
    BOARD = 0;
    menu_places[0] = 0;
    menu_object_a = NULL;
    current_task->count = 0;
    menu_cancelled = 0;
    shop_welcome_said = 0;
    shop_greeting_due = 0;
    shop_color_cursor = 0;
    shop_color_page = 0;
    board_design_tried = 0;
    board_level_text_on = 0;
    board_flash_frames[0] = 0;
    board_menu_left = 0;
    menu_question_step[0] = LEVEL_NONE;
    board_scroll_step[0] = 0;
    menu_hold_frames[0] = 0;
    screen_dark = current_task->fade;
    bit = 1;
    for (i = 0; i < SPECIAL_BOARDS; i++) {
        if ((save_records[0].specials_on_sale & bit) && !(save_records[0].specials_on_sale & (bit << 3))) {
            shop_greeting_due = 1;
            shop_welcome_said = 1;
            save_records[0].specials_on_sale |= bit << 3;
        }
        bit <<= 1;
    }
    if (shop_menu_choice == ENTRY_LEAVE) {
        shop_menu_choice = ENTRY_BUY;
    }
    TaskSetStep(ShopEntriesRun, 0);
    ObjectsRun();
    for (i = 0; i < PLAYERS; i++) {
        board_menu.cursor_state[i] = 0;
        board_menu.board_state[i] = 0;
        board_menu.next_state[i] = 0;
        board_menu.board_blink[i] = 0;
        board_menu.next_blink[i] = 0;
        board_menu.board_turn[i] = 0;
        board_menu.next_turn[i] = 0;
        board_menu.level_count[i] = 0;
    }
    board_menu.paint_state = PAINT_OUT;
    board_menu.shop_cursor = CURSOR_FADE_IN;
    board_menu.shop_bright = 0;
    board_menu.notice = NOTICE_NONE;
    board_menu.way_back = 0;
}

/*
 * @routine 80009C48 ShopEntriesRun
 * WHAT IT DOES: The shop's first menu: buy, paint or leave.
 * HOW: Fades in and starts the entries, with a word of welcome unless a special
 *   board is told instead. An arrow moves at once, then every third frame once
 *   it was held eleven. Eight frames after the pick the objects are told to
 *   leave; when they have, the list or the way out follows. B leaves too.
 * Entry: nothing. Exit: menu_cancelled is 1 while the player is leaving.
 */
void ShopEntriesRun(void) {
    u8 old;

    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 0);
        if (current_task->fade == 0) {
            ObjectMake(ShopMenuEntriesInit, 0, 99);
            if (shop_welcome_said == 0) {
                SoundPlay(VOICE_WELCOME, VOLUME);
            }
        }
    } else {
        if (choice_blink == 0) {
            if (riders[0].menu_stage == MENU_OPEN && board_menu.shop_cursor == CURSOR_GLOW) {
                old = shop_menu_choice;
                if (!(buttons_held[0] & BUTTON_UP) && !(buttons_held[0] & BUTTON_DOWN)) {
                    menu_hold_frames[0] = 0;
                }
                if ((buttons_pressed[0] & BUTTON_UP) || ((buttons_held[0] & BUTTON_UP) && HELD_REPEATS(menu_hold_frames[0], 12, 3))) {
                    if (menu_hold_frames[0] == 0) {
                        menu_hold_frames[0] = TICKS(1);
                    }
                    if (shop_menu_choice > ENTRY_BUY) {
                        shop_menu_choice--;
                    }
                } else if ((buttons_pressed[0] & BUTTON_DOWN) || ((buttons_held[0] & BUTTON_DOWN) && HELD_REPEATS(menu_hold_frames[0], 12, 3))) {
                    if (menu_hold_frames[0] == 0) {
                        menu_hold_frames[0] = TICKS(1);
                    }
                    if (shop_menu_choice < ENTRY_LEAVE) {
                        shop_menu_choice++;
                    }
                }
                if (menu_hold_frames[0]) {
                    menu_hold_frames[0]++;
                    if (menu_hold_frames[0] == 0xFFFF) {
                        menu_hold_frames[0] = TICKS(12);
                    }
                }
                if (old != shop_menu_choice) {
                    SoundPlay(SOUND_MOVE, VOLUME);
                    if (shop_welcome_said == 0) {
                        shop_welcome_said = 1;
                    }
                    if (shop_greeting_due == 1) {
                        shop_greeting_due = 0;
                    }
                }
                if (((buttons_pressed[0] & BUTTON_START) || (buttons_pressed[0] & BUTTON_A)) && scene_signal == 2) {
                    choice_blink = TICKS(1);
                    board_menu.shop_cursor = CURSOR_PICKED;
                    board_menu.shop_bright = FULL_BRIGHT;
                    if (shop_menu_choice < ENTRY_LEAVE) {
                        menu_cancelled = 0;
                        SoundPlay(SOUND_CANCEL, VOLUME);
                    } else {
                        menu_cancelled = 1;
                        SoundPlay(VOICE_GOODBYE, VOLUME);
                    }
                } else if ((buttons_pressed[0] & BUTTON_B) && scene_signal == 2 && choice_blink == 0) {
                    choice_blink = TICKS(1);
                    board_menu.shop_cursor = CURSOR_PICKED;
                    board_menu.shop_bright = FULL_BRIGHT;
                    menu_cancelled = 1;
                    SoundPlay(VOICE_GOODBYE, VOLUME);
                }
            }
        } else {
            choice_blink++;
        }
        if (choice_blink == TICKS(LEAVE_FRAMES)) {
            riders[0].menu_stage = MENU_CLOSING;
            choice_blink = TICKS(LEAVE_FRAMES + 1);
        }
        if (riders[0].menu_stage == MENU_CLOSED) {
            choice_blink = 0;
            if (menu_cancelled == 0) {
                TaskSetStep(ShopListOpen, 0);
            } else {
                TaskSetStep(ShopFadeOut, 0);
                SongStop(8);
                menu_cancelled = 0;
                board_menu.way_back = 0;
            }
        }
    }
    scene_signal = 0;
    ObjectsRun();
}

/*
 * @routine 8000A048 ShopListOpen
 * WHAT IT DOES: Opens the list of boards.
 * HOW: The list holds the three kinds and, when the player has any special
 *   board, the first of those in the fourth place; all of them go to the levels
 *   of that place. The cursor goes to the kind last looked at, or to the first
 *   when way_back is 1. The second test of way_back can then only be met with a
 *   special board, where the board shown is the one above the cursor.
 * Entry: nothing. Exit: the list runs from the next tick on.
 */
void ShopListOpen(void) {
    s32 i;
    s32 n; /* a special board's bit, then how many he has, then the place in the list */
    s32 mask;

    riders[0].menu_stage = MENU_OPEN;
    has_special_board[0] = 0;
    choice_blink = 0;
    menu_hold_frames[0] = 0;
    ObjectMake(BoardListInit, 0, 99);
    board_levels_object = ObjectMake(BoardLevelsInit, 0, 97);
    if (save_records[0].specials_on_sale & 7) {
        has_special_board[0] = 1;
    }
    for (i = 0; i < KINDS; i++) {
        board_list[0][i] = i;
    }
    if (has_special_board[0] == 1) {
        n = 1;
        for (i = BOARDS; i < BOARDS + SPECIAL_BOARDS; i++) {
            if (save_records[0].specials_on_sale & n) {
                board_list[0][KINDS] = i;
                break;
            }
            n <<= 1;
        }
        mask = 1;
        n = 0;
        for (i = BOARDS; i < BOARDS + SPECIAL_BOARDS; i++) {
            special_boards[0][n] = 0;
            if (save_records[0].specials_on_sale & mask) {
                special_boards[0][n] = i;
                n++;
            }
            mask <<= 1;
        }
    } else {
        board_list[0][KINDS] = 0;
    }
    if (BOARD >= BOARDS && BOARD < BOARDS + SPECIAL_BOARDS) {
        n = KINDS;
    } else {
        n = 0;
        if (board_menu.way_back == 1) {
            board_menu.way_back = 0;
        } else {
            n = BOARD % KINDS;
        }
    }
    menu_places[0] = n;
    if (board_menu.way_back == 1) {
        n--;
    }
    BOARD = board_list[0][n];
    TaskSetStep(ShopListRun, 0);
    ObjectsRun();
}

/*
 * @routine 8000A214 ShopListRun
 * WHAT IT DOES: The list of boards: choose a kind, then a level, then buy it.
 * HOW: While menu_stage is 9 it waits until nothing moves, then tells the objects to
 *   leave and counts board_menu_leave_frames from the 15th frame to the 27th,
 *   where the shop's first menu comes back. With one player the last place of
 *   the list is the way back. In the
 *   levels a board that is not owned is bought when the money is enough, which
 *   goes to the question in ShopBuyAsk, and otherwise the shop says why not.
 *   When painting, the levels are left to ShopPaintLevelRun. At the end each
 *   player's view is worked on.
 *   When the counting ends the first rider gets the board under the cursor, and
 *   loses it to board 0 at once, as scene_signal is always 1 by then.
 * Entry: nothing. Exit: nothing.
 */
void ShopListRun(void) {
    s32 i;
    s32 busy;
    s32 count;
    s32 j;
    s32 k;
    u8 rows;
    u8 last;
    u8 old;

    i = 0;
    busy = 0;
    if (riders[0].menu_stage == LIST_DONE) {
        for (i = 0; i < player_count; i++) {
            if (board_list_offset[i] != 0 || menu_question_step[i] == 1 || menu_question_step[i] >= LEVEL_CLOSING) {
                busy++;
            }
        }
        if (busy == 0) {
            if (player_count < 3) {
                count = player_count;
            } else {
                count = PLAYERS;
            }
            for (i = 0; i < count; i++) { riders[i].menu_stage = LIST_LEAVES; }
            board_menu_leave_frames = TICKS(15);
            scene_signal = 1;
        }
    } else if (board_menu_leave_frames == 0) {
        if (menu_question_step[0] == LEVEL_NONE) {
            if (board_menu.cursor_state[i] == 1 && riders[i].menu_stage == MENU_OPEN && !(board_scroll_step[i] & 1)) {
                if (riders[i].chosen_character == 5 || has_special_board[i] == 0 || shop_menu_choice == ENTRY_PAINT) {
                    rows = KINDS;
                } else {
                    rows = KINDS + 1;
                }
                last = rows;
                if (player_count >= 2) {
                    rows--;
                }
                old = menu_places[i];
                if (!(buttons_held[0] & BUTTON_UP) && !(buttons_held[0] & BUTTON_DOWN)) {
                    menu_hold_frames[0] = 0;
                }
                if ((buttons_pressed[0] & BUTTON_UP) || ((buttons_held[0] & BUTTON_UP) && HELD_REPEATS(menu_hold_frames[0], 9, 1))) {
                    if (menu_hold_frames[0] == 0) {
                        menu_hold_frames[0] = TICKS(1);
                    }
                    if (menu_places[0] > 0) {
                        menu_places[0]--;
                        SoundPlay(SOUND_MOVE, VOLUME);
                    }
                } else if ((buttons_pressed[0] & BUTTON_DOWN) || ((buttons_held[0] & BUTTON_DOWN) && HELD_REPEATS(menu_hold_frames[0], 9, 1))) {
                    if (menu_hold_frames[0] == 0) {
                        menu_hold_frames[0] = TICKS(1);
                    }
                    if (menu_places[0] < rows) {
                        menu_places[0]++;
                        SoundPlay(SOUND_MOVE, VOLUME);
                    }
                }
                if (menu_hold_frames[0] != 0) {
                    menu_hold_frames[0]++;
                    if (menu_hold_frames[0] == 0xFFFF) {
                        menu_hold_frames[0] = TICKS(10);
                    }
                }
                if (last != menu_places[i] && old != last && old != menu_places[i]) {
                    board_scroll_step[i]++;
                    if (old < menu_places[i]) {
                        board_list_offset[i] = -LIST_SPEED;
                    } else {
                        board_list_offset[i] = LIST_SPEED;
                    }
                }
                if (last == menu_places[i]) {
                    riders[i].chosen_board = board_list[0][last - 1];
                    board_menu.way_back = 2;
                } else {
                    riders[i].chosen_board = board_list[0][menu_places[i]];
                    board_menu.way_back = 0;
                }
                if (riders[0].chosen_board >= BOARDS) {
                    riders[0].chosen_design = 0;
                } else if (save_records[0].boards[riders[0].chosen_board] == NOT_OWNED) {
                    riders[0].chosen_design = riders[0].chosen_board % KINDS;
                } else {
                    riders[0].chosen_design = save_records[0].boards[riders[0].chosen_board];
                }
                if (board_list_offset[0] == 0 && ((buttons_pressed[i] & BUTTON_START) || (buttons_pressed[i] & BUTTON_A))) {
                    SoundPlay(SOUND_PICK, VOLUME);
                    if (player_count == 1 && rows == menu_places[0]) {
                        riders[0].menu_stage = LIST_DONE;
                        scene_signal = 1;
                    } else {
                        board_flash_frames[0] = TICKS(1);
                        menu_question_step[0] = LEVEL_OPENING;
                        menu_hold_frames[0] = 0;
                        riders[i].menu_stage = 1;
                        if (shop_menu_choice == ENTRY_BUY) {
                            ObjectMake(ShopPriceInit, 0, 98);
                        }
                    }
                } else if (buttons_pressed[i] & BUTTON_B) {
                    SoundPlay(SOUND_PICK, VOLUME);
                    menu_hold_frames[0] = 0;
                    for (j = 0; j < player_count; j++) {
                        riders[j].menu_stage = LIST_DONE;
                    }
                }
            }
            if (riders[0].menu_stage == 1 && shop_menu_choice == ENTRY_PAINT) {
                TaskSetStep(ShopPaintLevelRun, 0);
                current_task->flow = 0;
            }
        } else {
            if (menu_question_step[0] == LEVEL_OPENING) {
                board_flash_frames[0]++;
            } else {
                board_flash_frames[0] = 0;
            }
            if (menu_question_step[i] >= LEVEL_FIRST && menu_question_step[i] < LEVEL_CLOSING) {
                if (!(buttons_held[0] & BUTTON_UP) && !(buttons_held[0] & BUTTON_DOWN)) {
                    menu_hold_frames[0] = 0;
                }
                if ((buttons_pressed[i] & BUTTON_UP) || ((buttons_held[i] & BUTTON_UP) && HELD_REPEATS(menu_hold_frames[i], 9, 2))) {
                    if (menu_hold_frames[i] == 0) {
                        menu_hold_frames[i] = TICKS(1);
                    }
                    if (menu_question_step[i] >= LEVEL_FIRST + 1) {
                        menu_question_step[i]--;
                        SoundPlay(SOUND_MOVE, VOLUME);
                        board_menu.notice = NOTICE_NONE;
                    }
                } else if ((buttons_pressed[i] & BUTTON_DOWN) || ((buttons_held[i] & BUTTON_DOWN) && HELD_REPEATS(menu_hold_frames[i], 9, 2))) {
                    if (menu_hold_frames[i] == 0) {
                        menu_hold_frames[i] = TICKS(1);
                    }
                    if (menu_question_step[i] < board_menu.level_count[i] + 1) {
                        menu_question_step[i]++;
                        SoundPlay(SOUND_MOVE, VOLUME);
                        board_menu.notice = NOTICE_NONE;
                    }
                }
                if (menu_hold_frames[i] != 0) {
                    menu_hold_frames[i]++;
                    if (menu_hold_frames[i] == 0xFFFF) {
                        menu_hold_frames[i] = TICKS(10);
                    }
                }
                if (has_special_board[i] == 1 && menu_places[0] == KINDS) {
                    riders[0].chosen_board = special_boards[0][menu_question_step[0] - LEVEL_FIRST];
                } else {
                    riders[0].chosen_board = riders[0].chosen_board % 3 + (menu_question_step[0] - LEVEL_FIRST) * 3;
                }
                if (buttons_pressed[i] & BUTTON_B) {
                    SoundPlay(SOUND_CANCEL, VOLUME);
                    board_menu.notice = NOTICE_NONE;
                    riders[i].chosen_board = board_list[0][menu_places[i]];
                    menu_hold_frames[i] = 0;
                    menu_question_step[i] += 3;
                } else if ((buttons_pressed[i] & BUTTON_A) || (buttons_pressed[i] & BUTTON_START)) {
                    if (save_records[0].boards[riders[0].chosen_board] == NOT_OWNED) {
                        if (MONEY >= board_prices[riders[0].chosen_board]) {
                            SoundPlay(VOICE_SURE, VOLUME);
                            if (has_special_board[i] == 1 && menu_places[0] == KINDS) {
                                riders[i].chosen_board = special_boards[0][menu_question_step[0] - LEVEL_FIRST];
                            } else {
                                riders[i].chosen_board = riders[i].chosen_board % 3 + (menu_question_step[i] - LEVEL_FIRST) * 3;
                            }
                            riders[i].chosen_design = save_records[0].boards[riders[i].chosen_board];
                            if (board_scroll_step[i] == 0) {
                                board_menu.board_turn[i] = 0;
                                board_menu.board_state[i] = BOARD_STILL;
                            } else {
                                board_menu.next_turn[i] = 0;
                                board_menu.next_state[i] = BOARD_STILL;
                            }
                        } else if (board_menu.notice == NOTICE_NONE) {
                            SoundPlay(VOICE_TOO_DEAR, VOLUME);
                            board_menu.notice = NOTICE_TOO_DEAR;
                        }
                    } else if (board_menu.notice == NOTICE_NONE) {
                        board_menu.notice = NOTICE_OWNED;
                    }
                }
            }
        }
        if (board_menu.board_state[i] == BOARD_STILL || board_menu.next_state[i] == BOARD_STILL) {
            current_task->count = 0;
            TaskSetStep(ShopBuyAsk, 0);
            ObjectMake(ShopConfirmInit, 0, 100);
        }
    } else {
        board_menu_leave_frames++;
        if (board_menu_leave_frames >= TICKS(34)) {
            board_menu_leave_frames = 0;
        }
    }
    if (board_menu_leave_frames == TICKS(27)) {
        current_task->fade = 1;
        riders[0].menu_stage = MENU_OPEN;
        TaskSetStep(ShopEntriesRun, 0);
        riders[i].chosen_board = board_list[0][menu_places[0]];
        if (scene_signal == 1) {
            BOARD = 0;
        }
        scene_signal = 0;
        board_menu_leave_frames = 0;
        menu_question_step[0] = LEVEL_NONE;
        board_scroll_step[0] = 0;
        for (k = 0; k < PLAYERS; k++) {
            board_menu.cursor_state[k] = 0;
            board_menu.board_state[k] = 0;
            board_menu.next_state[k] = 0;
            board_menu.board_blink[k] = 0;
            board_menu.next_blink[k] = 0;
            board_menu.board_turn[k] = 0;
            board_menu.next_turn[k] = 0;
            board_menu.level_count[k] = 0;
        }
        board_menu.paint_state = PAINT_OUT;
        board_menu.shop_cursor = CURSOR_FADE_IN;
        board_menu.shop_bright = 0;
        board_menu.notice = NOTICE_NONE;
        board_menu.way_back = 0;
    }
    for (i = 0; i < player_count; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000AFE8 ShopBuyAsk
 * WHAT IT DOES: The question whether to buy the board.
 * HOW: The scene's count is the answer under the cursor, 0 yes and 1 no. Yes
 *   adds two; the window then does the buying and adds two more when it is
 *   through, and the list is left. No and B go back to the list.
 * Entry: nothing. Exit: scene_signal is 1 once an answer is given.
 */
void ShopBuyAsk(void) {
    s32 i;

    if (current_task->count < 2) {
        if ((buttons_pressed[0] & BUTTON_UP) && current_task->count != 0) {
            current_task->count--;
            SoundPlay(SOUND_MOVE, VOLUME);
        } else if ((buttons_pressed[0] & BUTTON_DOWN) && current_task->count != 1) {
            current_task->count++;
            SoundPlay(SOUND_MOVE, VOLUME);
        }
        if (buttons_pressed[0] & BUTTON_A) {
            scene_signal = 1;
            if (current_task->count == 1) {
                SoundPlay(SOUND_CANCEL, VOLUME);
                if (board_scroll_step[0] == 0) {
                    board_menu.board_state[0] = BOARD_HOLD;
                } else {
                    board_menu.next_state[0] = BOARD_HOLD;
                }
                TaskSetStep(ShopListRun, 0);
            } else {
                SoundPlay(VOICE_SOLD, VOLUME);
                current_task->count += 2;
            }
        } else if (buttons_pressed[0] & BUTTON_B) {
            scene_signal = 1;
            SoundPlay(SOUND_CANCEL, VOLUME);
            if (board_scroll_step[0] == 0) {
                board_menu.board_state[0] = BOARD_HOLD;
            } else {
                board_menu.next_state[0] = BOARD_HOLD;
            }
            TaskSetStep(ShopListRun, 0);
        }
    } else if (current_task->count >= 4) {
        current_task->count = 0;
        riders[0].menu_stage = LIST_DONE;
        TaskSetStep(ShopListRun, 0);
    }
    for (i = 0; i < player_count; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000B220 ShopPaintLevelRun
 * WHAT IT DOES: Chooses the level of a kind of board to paint.
 * HOW: Moves as in ShopListRun. A picks the board and brings the paint box in,
 *   B closes the levels; when they are closed the list goes on.
 * Entry: nothing. Exit: nothing.
 */
void ShopPaintLevelRun(void) {
    s32 i;

    i = 0;
    if (menu_question_step[0] == LEVEL_OPENING) {
        board_flash_frames[0]++;
    } else {
        board_flash_frames[0] = 0;
    }
    if (menu_question_step[i] >= LEVEL_FIRST && menu_question_step[i] < LEVEL_CLOSING) {
        if (!(buttons_held[i] & BUTTON_UP) && !(buttons_held[i] & BUTTON_DOWN)) {
            menu_hold_frames[i] = 0;
        }
        if ((buttons_pressed[i] & BUTTON_UP) || ((buttons_held[i] & BUTTON_UP) && HELD_REPEATS(menu_hold_frames[i], 9, 2))) {
            if (menu_hold_frames[i] == 0) {
                menu_hold_frames[i] = TICKS(1);
            }
            if (menu_question_step[i] >= LEVEL_FIRST + 1) {
                menu_question_step[i]--;
                SoundPlay(SOUND_MOVE, VOLUME);
            }
        } else if ((buttons_pressed[i] & BUTTON_DOWN) || ((buttons_held[i] & BUTTON_DOWN) && HELD_REPEATS(menu_hold_frames[i], 9, 2))) {
            if (menu_hold_frames[i] == 0) {
                menu_hold_frames[i] = TICKS(1);
            }
            if (menu_question_step[i] < board_menu.level_count[i] + 1) {
                menu_question_step[i]++;
                SoundPlay(SOUND_MOVE, VOLUME);
            }
        }
        if (menu_hold_frames[i] != 0) {
            menu_hold_frames[i]++;
            if (menu_hold_frames[i] == 0xFFFF) {
                menu_hold_frames[i] = TICKS(10);
            }
        }
        riders[i].chosen_board = riders[i].chosen_board % 3 + (menu_question_step[i] - LEVEL_FIRST) * 3;
        if (buttons_pressed[i] & BUTTON_B) {
            SoundPlay(SOUND_CANCEL, VOLUME);
            menu_hold_frames[i] = 0;
            menu_question_step[i] += 3;
            riders[i].chosen_board = riders[i].chosen_board % 3;
        } else if ((buttons_pressed[i] & BUTTON_A) || (buttons_pressed[i] & BUTTON_START)) {
            SoundPlay(SOUND_CANCEL, VOLUME);
            riders[i].chosen_board = riders[i].chosen_board % 3 + (menu_question_step[i] - LEVEL_FIRST) * 3;
            riders[i].chosen_design = save_records[0].boards[riders[i].chosen_board];
            if (board_scroll_step[i] == 0) {
                board_menu.board_turn[i] = 0;
                board_menu.board_state[i] = BOARD_STILL;
            } else {
                board_menu.next_turn[i] = 0;
                board_menu.next_state[i] = BOARD_STILL;
            }
        }
    } else if (menu_question_step[0] == LEVEL_NONE) {
        TaskSetStep(ShopListRun, 0);
    }
    if (board_menu.board_state[0] == BOARD_STILL || board_menu.next_state[0] == BOARD_STILL) {
        current_task->flow = 1;
        TaskSetStep(ShopPaintOpen, 0);
    }
    for (i = 0; i < player_count; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000B690 ShopPaintOpen
 * WHAT IT DOES: Opens the paint box once the list has made room for it.
 * HOW: Waits for step 2. The cursor starts on the board's own design: its page
 *   and place are the design's number divided by seven.
 * Entry: nothing. Exit: nothing.
 */
void ShopPaintOpen(void) {
    s32 i;

    if (current_task->flow == 2) {
        ObjectMake(ShopColorListInit, 0, 99);
        shop_color_cursor = save_records[0].boards[BOARD] % PAGE_LENGTH;
        shop_color_page = save_records[0].boards[BOARD] / PAGE_LENGTH;
        menu_hold_frames[0] = 0;
        menu_cancelled = 0;
        TaskSetStep(ShopPaintRun, 0);
    }
    for (i = 0; i < player_count; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000B7B8 ShopPaintRun
 * WHAT IT DOES: The paint box: seven designs, the other page, back, and out.
 * HOW: Moves as the shop's first menu does. menu_cancelled makes a button stand for
 *   an entry: left turns the page and B goes back. A or start on a design
 *   paints the board with it.
 * Entry: nothing. Exit: nothing.
 */
void ShopPaintRun(void) {
    s32 i;
    u8 old;

    if (board_menu.paint_state >= PAINT_OPEN) {
        old = shop_color_cursor;
        if (!(buttons_held[0] & BUTTON_UP) && !(buttons_held[0] & BUTTON_DOWN)) {
            menu_hold_frames[0] = 0;
        }
        if ((buttons_pressed[0] & BUTTON_UP) || ((buttons_held[0] & BUTTON_UP) && HELD_REPEATS(menu_hold_frames[0], 12, 3))) {
            if (menu_hold_frames[0] == 0) {
                menu_hold_frames[0] = TICKS(1);
            }
            if (shop_color_cursor > 0) {
                shop_color_cursor--;
            }
        } else if ((buttons_pressed[0] & BUTTON_DOWN) || ((buttons_held[0] & BUTTON_DOWN) && HELD_REPEATS(menu_hold_frames[0], 12, 3))) {
            if (menu_hold_frames[0] == 0) {
                menu_hold_frames[0] = TICKS(1);
            }
            if (shop_color_cursor < PAINT_LEAVE) {
                shop_color_cursor++;
            }
        } else if (buttons_pressed[0] & BUTTON_LEFT) {
            menu_cancelled = 1;
        }
        if (menu_hold_frames[0]) {
            menu_hold_frames[0]++;
            if (menu_hold_frames[0] == 0xFFFF) {
                menu_hold_frames[0] = TICKS(12);
            }
        }
        if (old != shop_color_cursor) {
            SoundPlay(SOUND_MOVE, VOLUME);
        }
        if (buttons_pressed[0] & BUTTON_B) {
            menu_cancelled = 2;
        }
        if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START) || menu_cancelled != 0) {
            if (shop_color_cursor >= PAINT_NEXT_PAGE || menu_cancelled != 0) {
                SoundPlay(SOUND_CANCEL, VOLUME);
            }
            if ((shop_color_cursor == PAINT_NEXT_PAGE || menu_cancelled == 1) && menu_cancelled != 2) {
                board_menu.paint_state = PAINT_TURNS_PAGE;
                if (menu_cancelled == 1) {
                    shop_color_cursor_hidden = 1;
                }
                menu_cancelled = 0;
                TaskSetStep(ShopPaintTurnPage, 0);
            } else if (shop_color_cursor == PAINT_BACK || menu_cancelled == 2) {
                TaskSetStep(ShopPaintBack, 0);
                menu_cancelled = 0;
                current_task->flow = 3;
            } else if (shop_color_cursor == PAINT_LEAVE) {
                TaskSetStep(ShopPaintLeave, 0);
                current_task->flow = 9;
            } else {
                TaskSetStep(ShopPaintBoard, 0);
            }
        }
    }
    for (i = 0; i < player_count; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000BAFC ShopPaintTurnPage
 * WHAT IT DOES: Waits until the paint box has turned its page.
 * HOW: The paint box sets its state back to open; the cursor then shows again.
 * Entry: nothing. Exit: nothing.
 */
void ShopPaintTurnPage(void) {
    s32 i;

    if (board_menu.paint_state == PAINT_OPEN) {
        menu_hold_frames[0] = 0;
        shop_color_cursor_hidden = 0;
        TaskSetStep(ShopPaintRun, 0);
    }
    for (i = 0; i < player_count; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000BBB4 ShopPaintBack
 * WHAT IT DOES: Goes back from the paint box to the levels.
 * HOW: Waits for step 5, which the paint box sets when it is gone, and lets the
 *   board in the window turn again.
 * Entry: nothing. Exit: nothing.
 */
void ShopPaintBack(void) {
    s32 i;

    if (current_task->flow == 5) {
        if (board_scroll_step[0] == 0) {
            board_menu.board_state[0] = BOARD_HOLD;
        } else {
            board_menu.next_state[0] = BOARD_HOLD;
        }
        board_menu.paint_state = PAINT_OUT;
        current_task->flow = 0;
        menu_hold_frames[0] = 0;
        TaskSetStep(ShopPaintLevelRun, 0);
    }
    for (i = 0; i < player_count; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000BCA0 ShopPaintLeave
 * WHAT IT DOES: Goes from the paint box to the shop's first menu.
 * HOW: Waits for step 11, then clears what the list and its objects use.
 * Entry: nothing. Exit: nothing.
 */
void ShopPaintLeave(void) {
    s32 i;
    s32 j;

    if (current_task->flow == 11) {
        TaskSetStep(ShopEntriesRun, 0);
        current_task->fade = 1;
        current_task->count = 0;
        current_task->flow = 0;
        BOARD = BOARD % 3;
        riders[0].menu_stage = MENU_OPEN;
        menu_question_step[0] = LEVEL_NONE;
        board_scroll_step[0] = 0;
        menu_hold_frames[0] = 0;
        for (j = 0; j < PLAYERS; j++) {
            board_menu.cursor_state[j] = 0;
            board_menu.board_state[j] = 0;
            board_menu.next_state[j] = 0;
            board_menu.board_blink[j] = 0;
            board_menu.next_blink[j] = 0;
            board_menu.board_turn[j] = 0;
            board_menu.next_turn[j] = 0;
            board_menu.level_count[j] = 0;
        }
        board_menu.shop_cursor = CURSOR_FADE_IN;
        board_menu.shop_bright = 0;
        board_menu.paint_state = PAINT_OUT;
        board_menu.notice = NOTICE_NONE;
        board_menu.way_back = 0;
    }
    for (i = 0; i < player_count; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000BEC0 ShopPaintBoard
 * WHAT IT DOES: Paints the board with the design under the cursor.
 * HOW: Opens a second view over the first that shows the board in its old
 *   design (board_design_tried), stores the new one, and starts the sparks. While the
 *   second view closes, the new design is seen from the edges in.
 * Entry: nothing. Exit: the save holds the new design.
 */
void ShopPaintBoard(void) {
    s32 i;

    paint_view_height = 120;
    ViewOpen(1, 232, 120, 144, paint_view_height, 160, 240, 0.6666667f);
    ViewMark(1);
    board_design_tried = save_records[0].boards[BOARD] + 1;
    save_records[0].boards[BOARD] = shop_page_colors[shop_color_page * PAGE_LENGTH + shop_color_cursor];
    board_menu.paint_state = PAINT_SPARKS;
    ObjectMake(ShopColorSparksInit, 0, 100);
    TaskSetStep(ShopPaintReveal, 0);
    for (i = 0; i < 2; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
    SoundPlay(SOUND_PAINT, VOLUME);
}

/*
 * @routine 8000C010 ShopPaintReveal
 * WHAT IT DOES: Closes the second view over the board that is being painted.
 * HOW: Four dots each 30th of a second; at none the view goes and the paint box is open again.
 * Entry: nothing. Exit: nothing.
 */
void ShopPaintReveal(void) {
    s32 i;

    paint_view_height -= TickStep(4);
    if (paint_view_height < 0) {
        paint_view_height = 0;
    }
    ViewOpen(1, 232, 120, 144, paint_view_height, 160, 240, 0.6666667f);
    if (paint_view_height == 0) {
        ViewClose(1);
        TaskSetStep(ShopPaintRun, 0);
        board_menu.paint_state = PAINT_OPEN;
        board_design_tried = 0;
    }
    for (i = 0; i < 2; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000C114 ShopFadeOut
 * WHAT IT DOES: Fades the shop out and ends it.
 * HOW: When the screen is black it asks for the drawing to stop, waits until it
 *   has and frees what was loaded. A player who then owns all nine boards gets
 *   the third special board.
 * Entry: nothing. Exit: scene_signal is 0.
 */
void ShopFadeOut(void) {
    s32 i;
    s32 missing;

    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        } else {
            ObjectsRun();
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        scene_signal = 0;
        TaskResume(2);
        TaskEnd(4);
        missing = 0;
        for (i = 0; i < BOARDS; i++) {
            if (save_records[0].boards[i] == NOT_OWNED) {
                missing++;
            }
        }
        if (missing == 0) {
            save_records[0].specials_on_sale |= 4;
        }
    }
}
