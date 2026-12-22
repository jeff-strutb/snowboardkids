/* The screen where the players choose their boards for a game. */
#include "sbk.h"
#include "save.h"

#define PLAYERS 4
#define COLUMNS 3             /* of boards in the list, each with three levels */
#define LEVELS 3
#define BOARDS 9              /* the common ones */
#define ALL_BOARDS 12         /* 9 to 11 are the special ones */
#define NOT_OWNED (-1)
#define FILE_34_SIZE 0x4D60    /* in the ROM, of the picture files read as 34 to 36 */
#define FILE_35_SIZE 0x2030
#define FILE_36_SIZE 0x3540
#define OWN_BOARD_RIDER 5     /* he has three boards and no others */

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define BTN_A 0x8000
#define BTN_B 0x4000
#define BTN_START 0x1000

#define SND_OK 0x18
#define SND_MOVE 0x19
#define SND_OWN_BOARD 0x40
#define VOLUME 50

#define BLACK 255
#define FADE_STEP 36
#define LEAVE_FRAMES 25
#define LIST_SPEED 0x800000   /* how far the list moves for one place */

/* a direction held for `frames` frames counts as pressed again: from frame
 * `first` on, every `every` frames; with 1 that is every frame */
#define REPEATS(frames, first, every) ((frames) >= (first) && (frames) % (every) == 0)

/* a rider's menu_stage on this screen */
enum { CHOOSING, IN_LEVELS, READY, LIST_LEAVES, LEFT = 9 };

/* menu_question_step: which level of the chosen board the cursor is on; a further
 * three once it is taken */
enum { LEVEL_NONE, LEVEL_GONE, LEVEL_FIRST, LEVEL_LAST = 4, LEVEL_TAKEN = 5, LEVEL_OPENING = 9 };

/* one of the game's tasks: a screen that runs once a frame, and what a menu
 * keeps while it is up */
typedef struct Task {
    struct Task *prev;
    struct Task *next;
    void (*step[3])(void);
    u8 priority;
    u8 id;
    u16 state;
    s32 fade;     /* 0 clear, 255 black */
    s32 cursor;
    s32 wait;
    s32 timeout;
} Task;

/* a view on the screen; only what is used here */
typedef struct {
    /* 0x00 */ u8 pad00[0x24];
    /* 0x24 */ s32 nearer;
    /* 0x28 */ s32 raise;
    /* 0x2C */ void (*update)(void);
    /* 0x30 */ u8 pad30[0x80];
} View; /* 0xB0 */

/* what the screen's objects and its task tell each other, one of each a
 * player */
typedef struct {
    /* 0x00 */ u8 cursor_state[PLAYERS];
    /* 0x04 */ u8 board_state[PLAYERS];
    /* 0x08 */ u8 next_state[PLAYERS];
    /* 0x0C */ u8 board_blink[PLAYERS];
    /* 0x10 */ u8 next_blink[PLAYERS];
    /* 0x14 */ u16 board_turn[PLAYERS];
    /* 0x1C */ u16 next_turn[PLAYERS];
    /* 0x24 */ u8 level_count[PLAYERS];
    /* 0x28 */ u8 shop_cursor;
    /* 0x29 */ u8 paint_state;
    /* 0x2A */ u16 shop_bright;
    /* 0x2C */ u16 notice;
    /* 0x2E */ u8 way_back;
} BoardMenu;

/* pictures in the ROM, each from its own start to the next one's */
extern u8 board_models_file[];
extern u8 rider_0_model_file[];
extern u8 board_designs_file[];
extern u8 option_labels_file[];
extern u8 panel_sprites_file[];
extern u8 opening_scene_inputs_file[];
extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 menu_windows_file[];
extern u8 menu_background_file[];
extern u8 menu_background_file_end[];
extern u8 main_menu_sprites_file[];
extern u8 main_menu_sprites_file_end[];
extern u8 board_menu_sprites_file[];
extern u8 skill_menu_pictures_file[];

extern s16 board_column_voices[4];               /* what is said when a column is chosen */
extern u8 draw_wait_length;
extern s16 screen_dark;                  /* how dark the picture is, 0 to 255 */
extern u8 board_menu_leave_frames;                   /* frames since the players were ready */
extern u8 menu_mode;                   /* the game chosen */
extern View *view_now;                /* the view being worked on */
extern s16 menu_question_step[PLAYERS];         /* the level the cursor is on */
extern u8 rider_menu_files_loaded;
extern u8 shop_menu_choice;
extern Object *menu_object_a;
extern Object *menu_object_b;
extern Object *menu_object_c;
extern Object *board_levels_object;
extern u16 menu_hold_frames[4];               /* how long the cross has been held */
extern s8 menu_places[PLAYERS];          /* the place in the list the cursor is on */
extern u8 has_special_board[PLAYERS];          /* 1 when he owns a special board */
extern u8 board_flash_frames[PLAYERS];          /* frames since the levels began to open */
extern u8 board_level_text_on;
extern u8 board_first_level[PLAYERS];          /* the level the cursor starts on */
extern u8 board_menu_left;                   /* a player left the screen */
extern s8 board_column_owned[PLAYERS][COLUMNS]; /* he owns a board of the column */
extern u8 board_special_owned[PLAYERS];          /* 4 when he owns a special board */
extern u8 board_scroll_step[PLAYERS];          /* 0 still, odd while the list moves */
extern u16 board_design_tried;
extern s32 board_list_unread_offset[PLAYERS];
extern s32 board_list_offset[PLAYERS];         /* how far the list has to move */
extern u8 board_list[PLAYERS][4];       /* the boards in the list, by place */
extern u8 special_boards[PLAYERS][LEVELS];  /* the special boards he owns */
extern BoardMenu board_menu;
extern s16 loaded_blocks[];                /* what is loaded, a slot each */
extern View cameras[PLAYERS];
extern u8 player_count;                   /* how many players */
extern Player riders[4];
extern s32 scene_signal;                  /* the line chosen */
extern Task *current_task;                /* the task being run */
extern u8 frames_free;                   /* 2 once the last frame is off the screen */
extern u8 drawing_off;                   /* stop drawing: the screen is to change */
extern s32 buttons_held[4];               /* the buttons held */
extern s32 buttons_pressed[4];               /* the buttons just pressed */

s32 ScreenDarkStep(s32 level, s16 step, u8 darker);
s32 MemoryTake(s32 size);
void *MemoryAddress(s32 handle);
void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void DataSlotsFreeScene(void);
void CameraResetAll(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 clip_w, u16 clip_h, u16 width, u16 height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake();
void SongPlay(s32 song);
void SongStop(s32 frames);
s32 SoundPlay(s16 sound, s16 volume);
void TaskEnd(s32 id);
void TaskSetStep(void (*step)(void), s32 which);
void TaskResume(s32 id);
void CartRead(u8 *start, void *to, s32 size);

void MenuBackgroundInit(Object *o);
void BoardListInit(Object *o);
void BoardLevelsInit(Object *o);
void PlayerWindowsInit(Object *o);
void BoardDoneSignsInit(Object *o);

void BoardSelectSetup(void);
void BoardSelectRun(void);
void BoardSelectLeave(void);
void OrbitViewRun(void);

/*
 * @routine 80006F30 BoardSelectSetup
 * WHAT IT DOES: Sets up the screen where the players choose their boards.
 * HOW: Gives each player a window by how many there are, loads the pictures
 *   and lists what each may take: the columns of common boards he owns one
 *   of, and a fourth column when he owns a special one. Then turns the board
 *   each had last time into a place on that list. For a special board with the
 *   way back marked the place is one too low; that of rider 5 may so become
 *   -1, which reads the entry before his list.
 * Entry: nothing. Exit: nothing; the next frame runs BoardSelectRun.
 */
void BoardSelectSetup(void) {
    s32 j;
    s32 k;
    s32 n;
    s32 i; /* first how far the camera stands, then the player */
    s32 sum;
    s32 view;

    if (menu_mode == 1) {
        SongPlay(2);
    }
    CameraResetAll();
    ViewsReset();
    switch (player_count) {
    case 1:
        ViewOpen(0, 232, 120, 144, 208, 160, 240, 0.6666667f);
        i = 0xA40000;
        break;
    case 2:
        ViewOpen(0, 228, 74, 132, 84, 168, 116, 1.4482758f);
        ViewOpen(1, 228, 174, 132, 84, 168, 116, 1.4482758f);
        i = 0x894000;
        break;
    case 3:
    case 4:
        ViewOpen(0, 120, 68, 68, 64, 96, 96, 1.3333334f);
        ViewOpen(1, 120, 168, 68, 64, 96, 96, 1.3333334f);
        ViewOpen(2, 260, 68, 68, 64, 96, 96, 1.3333334f);
        ViewOpen(3, 260, 168, 68, 64, 96, 96, 1.3333334f);
        i = 0x894000;
        break;
    }
    for (view = 0; view < PLAYERS; view++) {
        cameras[view].update = OrbitViewRun;
        cameras[view].nearer = i;
        has_special_board[view] = 0;
        board_first_level[view] = 0;
    }
    draw_wait_length = 0;
    rider_menu_files_loaded = 0;
    board_level_text_on = 0;
    board_menu_left = 0;
    current_task->fade = BLACK;
    screen_dark = current_task->fade;
    FileLoadPacked(board_menu_sprites_file, skill_menu_pictures_file, 33);
    FileLoadPacked(big_letters_file, big_letters_file + FILE_34_SIZE, 34);
    FileLoadPacked(narrow_letters_file, narrow_letters_file + FILE_35_SIZE, 35);
    FileLoadPacked(menu_windows_file, menu_windows_file + FILE_36_SIZE, 36);
    FileLoadPacked(main_menu_sprites_file, main_menu_sprites_file_end, 37);
    FileLoadPacked(menu_background_file, menu_background_file_end, 38);
    loaded_blocks[12] = MemoryTake(rider_0_model_file - board_models_file);
    CartRead(board_models_file, MemoryAddress(loaded_blocks[12]), rider_0_model_file - board_models_file);
    FileLoadPacked(board_designs_file, option_labels_file, 13);
    FileLoadPacked(panel_sprites_file, opening_scene_inputs_file, 31);
    ObjectListInit(0);
    ObjectMake(MenuBackgroundInit, 0, 99);
    board_menu_leave_frames = 0;
    menu_object_a = NULL;
    menu_object_b = NULL;
    menu_object_c = NULL;
    scene_signal = 0;
    board_design_tried = 0;
    shop_menu_choice = 0;
    current_task->cursor = 0;
    current_task->wait = 0;
    TaskSetStep(BoardSelectRun, 0);
    for (i = 0; i < PLAYERS; i++) {
        riders[i].menu_stage = CHOOSING;
    }
    for (i = 0; i < player_count; i++) {
        board_flash_frames[i] = 0;
        board_special_owned[i] = 0;
        board_scroll_step[i] = 0;
        menu_question_step[i] = LEVEL_NONE;
        menu_hold_frames[i] = 0;
        board_list_unread_offset[i] = 0;
        board_list_offset[i] = 0;
        for (j = 0; j < COLUMNS; j++) {
            sum = 0;
            for (k = 0; k < LEVELS; k++) {
                sum += save_records[i].boards[k * COLUMNS + j];
            }
            if (sum != LEVELS * NOT_OWNED) {
                board_column_owned[i][j] = 1;
            } else {
                board_column_owned[i][j] = 0;
            }
        }
        k = 0;
        for (j = BOARDS; j < ALL_BOARDS; j++) {
            k += save_records[i].boards[j];
        }
        if (k > 3 * NOT_OWNED) {
            board_special_owned[i] = 4;
        }
        if (board_special_owned[i] == 4) {
            has_special_board[i] = 1;
        }
        for (j = 0; j < COLUMNS; j++) {
            board_list[i][j] = j;
        }
        if (has_special_board[i] == 1) {
            for (j = BOARDS; j < ALL_BOARDS; j++) {
                if (save_records[i].boards[j] != NOT_OWNED) {
                    board_list[i][3] = j;
                    break;
                }
            }
            k = 0;
            for (j = BOARDS; j < ALL_BOARDS; j++) {
                special_boards[i][k] = 0;
                if (save_records[i].boards[j] != NOT_OWNED) {
                    special_boards[i][k] = j;
                    k++;
                }
            }
        } else {
            board_list[i][3] = 0;
        }
    }
    for (j = 0; j < player_count; j++) {
        if (riders[j].chosen_board >= BOARDS && riders[j].chosen_board < ALL_BOARDS) {
            if (riders[j].chosen_character == OWN_BOARD_RIDER) {
                k = 0;
            } else {
                k = 3;
            }
        } else if (board_menu.way_back == 1) {
            k = 0;
            board_menu.way_back = 0;
        } else {
            k = riders[j].chosen_board % COLUMNS;
        }
        menu_places[j] = k;
        if (board_menu.way_back == 1) {
            k--;
        }
        if (riders[j].chosen_character == OWN_BOARD_RIDER) {
            board_first_level[j] = 0;
        } else if (riders[j].chosen_board < BOARDS) {
            board_first_level[j] = riders[j].chosen_board / COLUMNS;
        } else {
            if (riders[j].chosen_board >= ALL_BOARDS) {
                board_first_level[j] = 0;
            }
            if (riders[j].chosen_board >= BOARDS && riders[j].chosen_board < ALL_BOARDS) {
                for (n = 0; n < LEVELS; n++) {
                    if (special_boards[j][n] == riders[j].chosen_board) {
                        board_first_level[j] = n;
                        break;
                    }
                }
            }
        }
        riders[j].chosen_board = board_list[j][k];
        board_menu.cursor_state[j] = 0;
        board_menu.board_state[j] = 0;
        board_menu.next_state[j] = 0;
        board_menu.board_blink[j] = 0;
        board_menu.next_blink[j] = 0;
        board_menu.board_turn[j] = 0;
        board_menu.next_turn[j] = 0;
        board_menu.level_count[j] = 0;
    }
    board_menu.shop_cursor = 0;
    board_menu.shop_bright = 0;
    board_menu.notice = 0;
}

/*
 * @routine 80007840 BoardSelectRun
 * WHAT IT DOES: Runs the choosing of boards.
 * HOW: First a player moves along the columns, and the list moves with him;
 *   A or START opens the three levels of the board. There up and down choose the
 *   level, A or START takes it and B closes it again. B in the list leaves the
 *   screen for all, and so does its last place, which only one player alone
 *   can reach. All ready, or all left and the lists still, starts a count, and
 *   at 25 the screen ends. At the end each view is worked on in turn.
 * Entry: nothing. Exit: nothing; each rider's chosen_board the board and chosen_design its
 *   design, scene_signal 1 on the way back.
 */
void BoardSelectRun(void) {
    s32 i;
    s32 players;
    s32 base;
    s32 count;
    s32 unused[2];
    u8 last;
    u8 back;
    u8 old;
    u8 gone;
    s32 unused2[5];

    count = 0;
    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 0);
        if (current_task->fade == 0) {
            if (player_count == 1) {
                ObjectMake(BoardListInit, 0, 99);
            } else {
                ObjectMake(PlayerWindowsInit, 0, 98);
                ObjectMake(BoardDoneSignsInit, 0, 99);
            }
            board_levels_object = ObjectMake(BoardLevelsInit, 0, 97);
        }
    } else {
        gone = 0;
        for (base = 0; base < player_count; base++) {
            if (riders[base].menu_stage == LEFT) {
                gone++;
            }
        }
        if (gone == player_count) {
            for (i = 0; i < player_count; i++) {
                if (board_list_offset[i] != 0 || menu_question_step[i] == LEVEL_GONE || menu_question_step[i] == LEVEL_OPENING || menu_question_step[i] >= LEVEL_TAKEN) {
                    count++;
                }
            }
            if (count == 0) {
                if (player_count < 3) {
                    players = player_count;
                } else {
                    players = PLAYERS;
                }
                for (i = 0; i < players; i++) riders[i].menu_stage = LIST_LEAVES;
                board_menu_leave_frames = 15;
                scene_signal = 1;
            }
        } else if (board_menu_leave_frames == 0) {
            for (i = 0; i < player_count; i++) {
                if (menu_question_step[i] == LEVEL_NONE) {
                    if (board_menu.cursor_state[i] == 1 && riders[i].menu_stage == CHOOSING && !(board_scroll_step[i] & 1)) {
                        if (board_menu_left == 1) {
                            riders[i].menu_stage = LEFT;
                        } else {
                            if (riders[i].chosen_character == OWN_BOARD_RIDER || has_special_board[i] == 0) {
                                last = 3;
                            } else {
                                last = 4;
                            }
                            back = last;
                            if (player_count >= 2) {
                                last--;
                            }
                            old = menu_places[i];
                            if (!(buttons_held[i] & PRESS_UP) && !(buttons_held[i] & PRESS_DOWN)) {
                                menu_hold_frames[i] = 0;
                            }
                            if ((buttons_pressed[i] & PRESS_UP) || ((buttons_held[i] & PRESS_UP) && REPEATS(menu_hold_frames[i], 9, 1))) {
                                if (menu_hold_frames[i] == 0) {
                                    menu_hold_frames[i]++;
                                }
                                if (menu_places[i] > 0) {
                                    menu_places[i]--;
                                    SoundPlay(SND_MOVE, VOLUME);
                                    board_first_level[i] = 0;
                                }
                            } else if ((buttons_pressed[i] & PRESS_DOWN) || ((buttons_held[i] & PRESS_DOWN) && REPEATS(menu_hold_frames[i], 9, 1))) {
                                if (menu_hold_frames[i] == 0) {
                                    menu_hold_frames[i]++;
                                }
                                if (menu_places[i] < last) {
                                    menu_places[i]++;
                                    SoundPlay(SND_MOVE, VOLUME);
                                    board_first_level[i] = 0;
                                }
                            }
                            if (menu_hold_frames[i] != 0) {
                                menu_hold_frames[i]++;
                                if (menu_hold_frames[i] == 0xFFFF) {
                                    menu_hold_frames[i] = 10;
                                }
                            }
                            if (back != menu_places[i] && old != back && old != menu_places[i]) {
                                board_scroll_step[i]++;
                                if (old < menu_places[i]) {
                                    board_list_offset[i] = -LIST_SPEED;
                                } else {
                                    board_list_offset[i] = LIST_SPEED;
                                }
                            }
                            if (back == menu_places[i]) {
                                riders[i].chosen_board = board_list[i][back - 1];
                                board_menu.way_back = 1;
                            } else {
                                riders[i].chosen_board = board_list[i][menu_places[i]];
                                board_menu.way_back = 0;
                            }
                            if (board_list_offset[i] == 0 && ((buttons_pressed[i] & BTN_START) || (buttons_pressed[i] & BTN_A))) {
                                if (player_count == 1 && last == menu_places[0]) {
                                    SoundPlay(SND_OK, VOLUME);
                                    riders[0].menu_stage = LEFT;
                                    board_menu_left = 1;
                                    scene_signal = 1;
                                } else if (riders[i].chosen_board >= BOARDS || (riders[i].chosen_board < BOARDS && board_column_owned[i][menu_places[i]] != 0)) {
                                    SoundPlay(SND_OK, VOLUME);
                                    riders[i].menu_stage = IN_LEVELS;
                                    if (riders[i].chosen_character == OWN_BOARD_RIDER) {
                                        SoundPlay(SND_OWN_BOARD, VOLUME);
                                    } else {
                                        SoundPlay(board_column_voices[menu_places[i]], VOLUME);
                                    }
                                    menu_question_step[i] = LEVEL_OPENING;
                                    board_flash_frames[i] = 1;
                                    menu_hold_frames[i] = 0;
                                }
                            } else if (buttons_pressed[i] & BTN_B) {
                                SoundPlay(SND_OK, VOLUME);
                                riders[i].menu_stage = LEFT;
                                board_menu_left = 1;
                            }
                        }
                    }
                } else {
                    if (menu_question_step[i] == LEVEL_OPENING) {
                        board_flash_frames[i]++;
                    } else {
                        board_flash_frames[i] = 0;
                    }
                    if (menu_question_step[i] >= LEVEL_FIRST && menu_question_step[i] < LEVEL_TAKEN) {
                        if (board_menu_left == 1) {
                            riders[i].menu_stage = LEFT;
                        } else {
                            if (!(buttons_held[i] & PRESS_UP) && !(buttons_held[i] & PRESS_DOWN)) {
                                menu_hold_frames[i] = 0;
                            }
                            if ((buttons_pressed[i] & PRESS_UP) || ((buttons_held[i] & PRESS_UP) && menu_hold_frames[i] >= 9 && (menu_hold_frames[i] & 1))) {
                                if (menu_hold_frames[i] == 0) {
                                    menu_hold_frames[i]++;
                                }
                                if (menu_question_step[i] >= LEVEL_FIRST + 1) {
                                    menu_question_step[i]--;
                                    SoundPlay(SND_MOVE, VOLUME);
                                }
                            } else if ((buttons_pressed[i] & PRESS_DOWN) || ((buttons_held[i] & PRESS_DOWN) && menu_hold_frames[i] >= 9 && (menu_hold_frames[i] & 1))) {
                                if (menu_hold_frames[i] == 0) {
                                    menu_hold_frames[i]++;
                                }
                                if (menu_question_step[i] < board_menu.level_count[i] + 1) {
                                    menu_question_step[i]++;
                                    SoundPlay(SND_MOVE, VOLUME);
                                }
                            }
                            if (menu_hold_frames[i] != 0) {
                                menu_hold_frames[i]++;
                                if (menu_hold_frames[i] == 0xFFFF) {
                                    menu_hold_frames[i] = 10;
                                }
                            }
                            if (has_special_board[i] == 1 && menu_places[i] == 3) {
                                riders[i].chosen_board = special_boards[i][menu_question_step[i] - LEVEL_FIRST];
                            } else {
                                riders[i].chosen_board = riders[i].chosen_board % COLUMNS + (menu_question_step[i] - LEVEL_FIRST) * COLUMNS;
                            }
                            if ((buttons_pressed[i] & BTN_A) || (buttons_pressed[i] & BTN_START)) {
                                SoundPlay(SND_OK, VOLUME);
                                riders[i].menu_stage = READY;
                                board_level_text_on = 1;
                                if (has_special_board[i] == 1 && menu_places[i] == 3) {
                                    riders[i].chosen_board = special_boards[i][menu_question_step[i] - LEVEL_FIRST];
                                } else {
                                    if (riders[i].chosen_character == OWN_BOARD_RIDER) {
                                        base = ALL_BOARDS;
                                    } else {
                                        base = 0;
                                    }
                                    riders[i].chosen_board = riders[i].chosen_board % COLUMNS + (menu_question_step[i] - LEVEL_FIRST) * COLUMNS + base;
                                }
                                if (riders[i].chosen_board >= BOARDS) {
                                    riders[i].chosen_design = 0;
                                } else {
                                    riders[i].chosen_design = save_records[i].boards[riders[i].chosen_board];
                                }
                                menu_question_step[i] += 3;
                                if (board_scroll_step[i] == 0) {
                                    board_menu.board_blink[i] = 1;
                                    board_menu.board_turn[i] = 0;
                                    board_menu.board_state[i] = 3;
                                } else {
                                    board_menu.next_blink[i] = 1;
                                    board_menu.next_turn[i] = 0;
                                    board_menu.next_state[i] = 3;
                                }
                            } else if (buttons_pressed[i] & BTN_B) {
                                SoundPlay(SND_OK, VOLUME);
                                menu_hold_frames[i] = 0;
                                menu_question_step[i] += 3;
                                riders[i].chosen_board = board_list[i][menu_places[i]];
                            }
                        }
                    }
                }
                if (riders[i].menu_stage == READY) {
                    if (board_menu_left == 1) {
                        riders[i].menu_stage = LEFT;
                    } else if (buttons_pressed[i] & BTN_B) {
                        SoundPlay(SND_OK, VOLUME);
                        menu_hold_frames[i] = 0;
                        board_level_text_on = 0;
                        riders[i].menu_stage = IN_LEVELS;
                        menu_question_step[i] -= 3;
                        if (board_scroll_step[i] == 0) {
                            board_menu.board_state[i] = 1;
                        } else {
                            board_menu.next_state[i] = 1;
                        }
                    } else {
                        count++;
                    }
                }
                if (count == player_count) {
                    board_menu_leave_frames = 1;
                }
            }
        } else {
            board_menu_leave_frames++;
        }
    }
    if (board_menu_leave_frames == LEAVE_FRAMES) {
        TaskSetStep(BoardSelectLeave, 0);
        if (scene_signal == 0) {
            SongStop(8);
        }
    }
    for (i = 0; i < PLAYERS; i++) {
        view_now = &cameras[i];
        view_now->update();
    }
    ObjectsRun();
}

/*
 * @routine 8000854C BoardSelectLeave
 * WHAT IT DOES: Leaves the choosing of boards.
 * HOW: Fades out; once the last frame is off the screen, wakes the task that
 *   set this one up and ends it.
 * Entry: nothing. Exit: nothing.
 */
void BoardSelectLeave(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        } else {
            ObjectsRun();
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskResume(2);
        TaskEnd(4);
    }
}
