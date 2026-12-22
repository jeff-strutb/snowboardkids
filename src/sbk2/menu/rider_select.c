/* Choosing a rider, a board and its colour: up to four players at once, each in a
 * part of the screen of his own. */
#include "sbk2.h"

enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000 };
#define PRESS_RIGHT 0x40100 /* the pad or the stick */
#define PRESS_LEFT 0x80200

#define WHOLE_TURN 0x2000
#define MENU_STEP 0x200     /* how far the menu's wheel turns in a frame */
#define BOARDS_EACH 3       /* boards that belong to each of the first riders */
#define BOARDS_EXTRA 9      /* and to the one who comes later */
#define EXTRA_RIDER 3
#define FIRST_EXTRA 9
#define COLORS 4
#define LEAVE_BACK 99

enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

enum {
    SELECT_MENU = 0,
    SELECT_MENU_TURN = 1,
    SELECT_MENU_CHOSEN = 2,
    SELECT_RIDER = 3,
    SELECT_RIDER_COMES = 4,
    SELECT_RIDER_CHOSEN = 5,
    SELECT_BOARD_CHOSEN = 6,
    SELECT_BOARD_COMES = 9,
    SELECT_BOARD = 10,
    SELECT_COLOR = 15,
    SELECT_COLOR_COMES = 16,
    SELECT_COLOR_CHOSEN = 17,
    SELECT_LEFT = 20,
    SELECT_DONE = 25,
    SELECT_DONE_SHOWN = 26,
    SELECT_READY = 27,
    SELECT_NOT_READY = 30
};

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

typedef struct RiderSelect {
    /* 0x0000 */ View riders[4];
    /* 0x0760 */ View signs[4];
    /* 0x0EC0 */ View grounds[4];
    /* 0x1620 */ View whole;
    /* 0x17F8 */ Xform turned[4];  /* each player's menu */
    /* 0x1878 */ void *files[2];
    /* 0x1880 */ u16 turn[4];
    /* 0x1888 */ u16 spin[4];      /* the rider turns round while he is pointed at */
    /* 0x1890 */ u8 pad1890[8];
    /* 0x1898 */ u16 state[4];
    /* 0x18A0 */ u16 timer[4];
    /* 0x18A8 */ u8 rider[4];
    /* 0x18AC */ u8 old_rider[4];
    /* 0x18B0 */ u8 board[4];      /* counted within the rider's */
    /* 0x18B4 */ u8 old_board[4];
    /* 0x18B8 */ u8 color[4];
    /* 0x18BC */ u8 old_color[4];
    /* 0x18C0 */ u8 direction[4];
    /* 0x18C4 */ u8 arrived[4];    /* how many of the two moving models have stopped */
    /* 0x18C8 */ u8 flash[4];
    /* 0x18CC */ u8 entries;       /* the menu's: colour (not alone), ready, rider */
    /* 0x18CD */ u8 has_extra;
    /* 0x18CE */ s8 pick[4];       /* counted among the boards the player has */
    /* 0x18D2 */ u8 menu[4];
    /* 0x18D6 */ u8 old_menu[4];
    /* 0x18DA */ u8 pad18DA[6];
} RiderSelect; /* 0x18E0 */

typedef struct SaveData {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ u8 boards[18]; /* one more than how good it is, 0 when not bought */
} SaveData;

typedef struct Game {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 mode; /* 0 alone */
    /* 0x05 */ u8 pad05[3];
    /* 0x08 */ u8 players;
    /* 0x09 */ u8 pad09[4];
    /* 0x0D */ u8 boards[4];
    /* 0x11 */ u8 board_levels[4];
    /* 0x15 */ u8 colors[4];
} Game;

/* each kind of task has a place of its own for the player's number */
#define TASK_PLAYER(task, at) (((u8 *)(task))[at])

/* lights for a player's view, and the shade that goes with each */
extern u8 chosen_light_near[], chosen_light_far[]; /* the rider is being chosen */
extern u8 usual_light_near[], usual_light_far[]; /* as usual */
extern u8 flash_light_near[], flash_light_far[]; /* for the flash */
extern u16 rider_chosen_sounds[]; /* what each rider says when he is chosen */
extern u16 color_chosen_sounds[]; /* the sound of each colour */
extern Xform identity_matrix; /* no turn, no move */
extern SaveData *saved_game;
extern Game *session;
extern u32 pads_pressed[]; /* the buttons pressed in this frame, by pad */
extern u8 shop_letters_sheet[], shop_letters_sheet_end[], choice_background_file[], choice_background_file_end[];

void ChoiceBoardInit();
void ChoiceOldBoardInit();
void ChoiceRiderInit();
void ChoiceOldRiderInit();
void QualityBarsInit();
void QualityMarksInit();
void ChoiceEntriesInit();
void QualityNamesInit();
void BoardArrowsInit();
void ColorArrowsInit();
void BoardKindNamesInit();
void BoardNamesInit();
void WindowMarksInit();
void DropWindowInit();
void QualityNumbersInit();
void ChoiceBackgroundInit();
void MenuViewFullScreen();
void MenuViewsHalves();
void MenuViewsQuarters();
s32 RomLoadsLeft(void);
void SongFadeOut();
void ChannelPlayFullLowEcho();
void SoundOnceFullLowEcho();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskEndKindId(u8 kind, u8 id);
void TurnY(Xform *to, u16 angle);
void XformOrbit();
void ViewSetPlace(View *view, s16 x, s16 y, s16 left, s16 top, s16 right, s16 bottom);
void ViewGroupSetLights(u16 id, s32 count, u8 *light, u8 *shade);
void ViewGroupSetCamera(u16 id, Xform *place);
void ViewFade();
s32 ViewFadeLeft();
void ViewRemove();
void RiderSelectWaitLoad(void);
void RiderSelectWaitFade(void);
void RiderSelectUpdate(void);
void RiderSelectClose(void);
void RiderSelectReturnOn(void);
void RiderSelectReturnBack(void);
s32 RiderBoardsCount(u8 rider);

/*
 * @routine 800226F0 RiderSelectInit
 * WHAT IT DOES: Opens the choice of a rider.
 * HOW: Splits the screen for the players, stands the camera further off the fewer they are, and finds rider and board from the board each had last. Six tasks for every player and seven for all draw it.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectInit(void) {
    Xform place;
    RiderSelect *scene;
    void *task;
    s32 i;

    scene = SceneGetMemory(sizeof(RiderSelect));
    SceneMakeTasks(0x30, 8, 4, 8, 0, 0, 0, 0);
    if (session->mode == 0) {
        scene->entries = 2;
    } else {
        scene->entries = 3;
    }
    for (i = 0; i < 4; i++) {
        scene->state[i] = SELECT_MENU;
        scene->pick[i] = 0;
        scene->timer[i] = 0;
        scene->spin[i] = 0x800;
        scene->flash[i] = 0;
        scene->turned[i] = identity_matrix;
        scene->turned[i].t.z = -0x160000;
        scene->turn[i] = 0;
        scene->menu[i] = scene->entries - 2;
    }
    MenuViewFullScreen(&scene->whole, 7, 1, 1);
    switch (session->players) {
    case 1:
        MenuViewFullScreen(&scene->riders[0], 0, 10, 0);
        MenuViewFullScreen(&scene->signs[0], 8, 8, 1);
        MenuViewFullScreen(&scene->grounds[0], 12, 20, 1);
        break;
    case 2:
        MenuViewsHalves(&scene->riders[0], 0, 10, 0);
        ViewSetPlace(&scene->riders[0], -48, -53, -112, -52, 208, 52);
        ViewSetPlace(&scene->riders[1], -48, 53, -112, -52, 208, 52);
        MenuViewsHalves(&scene->signs[0], 8, 8, 1);
        MenuViewsHalves(&scene->grounds[0], 12, 20, 1);
        break;
    case 3:
    case 4:
        MenuViewsQuarters(&scene->riders[0], 0, 10, 0);
        MenuViewsQuarters(&scene->signs[0], 8, 8, 1);
        MenuViewsQuarters(&scene->grounds[0], 12, 20, 1);
        break;
    }
    ViewFade(NULL, 0xFF, 0);
    if (session->players == 1) {
        XformOrbit(&place, 0, 0, 0x540000, 0, 0, 0);
    } else if (session->players == 2) {
        XformOrbit(&place, 0, 0, 0x480000, 0, 0, 0);
    } else {
        XformOrbit(&place, 0, 0, 0x380000, 0, 0, 0);
    }
    for (i = 0; i < session->players; i++) {
        ViewGroupSetCamera(scene->riders[i].id, &place);
    }
    scene->files[0] = LoadPacked(shop_letters_sheet, shop_letters_sheet_end, 0x8A08);
    scene->files[1] = LoadPacked(choice_background_file, choice_background_file_end, 0xAE0);
    scene->has_extra = 0;
    if (RiderBoardsCount(EXTRA_RIDER) != 0) {
        scene->has_extra = 1;
    }
    for (i = 0; i < session->players; i++) {
        if (session->boards[i] < FIRST_EXTRA) {
            scene->rider[i] = session->boards[i] / BOARDS_EACH;
            scene->board[i] = session->boards[i] % BOARDS_EACH;
        } else {
            scene->rider[i] = EXTRA_RIDER;
            scene->board[i] = session->boards[i] - FIRST_EXTRA;
        }
        scene->old_rider[i] = scene->rider[i];
        scene->old_board[i] = scene->board[i];
        scene->old_color[i] = scene->color[i] = session->colors[i];
        task = TaskStart(ChoiceRiderInit, 0, 0, 0x5A);
        TASK_PLAYER(task, 0x28) = i;
        task = TaskStart(ChoiceBoardInit, 0, 0, 0x5A);
        TASK_PLAYER(task, 0xA1) = i;
        task = TaskStart(ChoiceEntriesInit, 0, 0, 0x5A);
        TASK_PLAYER(task, 0x34) = i;
        task = TaskStart(QualityMarksInit, 0, 0, 0x5A);
        TASK_PLAYER(task, 0x24) = i;
        task = TaskStart(QualityNumbersInit, 0, 0, 0x5A);
        TASK_PLAYER(task, 0x75) = i;
        task = TaskStart(DropWindowInit, 0, 0, 0x5A);
        TASK_PLAYER(task, 0x24) = i;
    }
    TaskStart(QualityNamesInit, 0, 0, 0x5A);
    TaskStart(BoardArrowsInit, 0, 0, 0x5A);
    TaskStart(ColorArrowsInit, 0, 0, 0x5A);
    TaskStart(WindowMarksInit, 0, 0, 0x5A);
    TaskStart(BoardKindNamesInit, 0, 0, 0x5A);
    TaskStart(BoardNamesInit, 0, 0, 0x5A);
    TaskStart(ChoiceBackgroundInit, 0, 0, 0x5A);
    SceneSetStep(RiderSelectWaitLoad);
}

/*
 * @routine 80022C80 RiderSelectWaitLoad
 * WHAT IT DOES: Waits until everything is loaded, then lets the picture come up.
 * HOW: At least three frames, and no loading left in hand.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectWaitLoad(void) {
    RiderSelect *scene;

    scene = SceneMemory();
    scene->timer[0]++;
    if (scene->timer[0] >= 3) {
        scene->timer[0] = 2;
        if (RomLoadsLeft() == 0) {
            scene->timer[0] = 0;
            ViewFade(NULL, 0, 10);
            SceneSetStep(RiderSelectWaitFade);
        }
    }
}

/*
 * @routine 80022CEC RiderSelectWaitFade
 * WHAT IT DOES: Waits until the picture is bright, then gives every player his menu.
 * HOW: Makes a task for each and lets them choose from the next frame on.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectWaitFade(void) {
    void *task;
    s32 i;

    if (ViewFadeLeft(NULL) == 0) {
        for (i = 0; i < session->players; i++) {
            task = TaskStart(QualityBarsInit, 1, i, 0x5A);
            if (task != NULL) {
                TASK_PLAYER(task, 0x52) = i;
            }
        }
        SceneSetStep(RiderSelectUpdate);
    }
}

/*
 * @routine 80022D74 RiderSelectUpdate
 * WHAT IT DOES: Runs every player's choice.
 * HOW: Each has a state of his own: the menu on its wheel, the rider and then one of the boards the player owns, the colour, and being ready. The scene ends when all are ready, or when one of them leaves the menu, which takes the others along.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectUpdate(void) {
    u8 owned[9];
    RiderSelect *scene;
    void *task;
    s32 i;
    s32 j; /* also how many boards were found */
    s32 k;
    s32 ready;
    s32 left;
    s32 entry;
    s32 old;
    s32 old_color;
    s32 most; /* also counts through the boards that were found */
    s32 board;
    s32 step;
    u8 pick;

    scene = SceneMemory();
    ready = 0;
    left = 0;
    for (i = 0; i < session->players; i++) {
        entry = scene->menu[i];
        switch (scene->state[i]) {
        case SELECT_MENU:
            if (pads_pressed[i] & PRESS_RIGHT) {
                if (scene->menu[i] < scene->entries - 1) {
                    scene->menu[i]++;
                }
            } else if (pads_pressed[i] & PRESS_LEFT) {
                if (scene->menu[i] != 0) {
                    scene->menu[i]--;
                }
            }
            if (entry != scene->menu[i]) {
                scene->state[i] = SELECT_MENU_TURN;
                scene->old_menu[i] = entry;
                ChannelPlayFullLowEcho(SOUND_MOVE, i);
            } else if (pads_pressed[i] & BUTTON_A) {
                scene->state[i] = SELECT_MENU_CHOSEN;
                ChannelPlayFullLowEcho(SOUND_ACCEPT, i);
            } else if (pads_pressed[i] & BUTTON_B) {
                SoundOnceFullLowEcho(SOUND_BACK);
                for (j = 0; j < session->players; j++) {
                    scene->state[j] = SELECT_LEFT;
                }
                i = j;
            }
            break;
        case SELECT_MENU_TURN:
            if (scene->menu[i] == scene->entries - 1) {
                step = -MENU_STEP;
            } else if (scene->menu[i] == scene->entries - 3) {
                step = MENU_STEP;
            } else {
                step = scene->old_menu[i] != scene->entries - 1 ? -MENU_STEP : MENU_STEP;
            }
            scene->turn[i] = (scene->turn[i] + step) & (WHOLE_TURN - 1);
            if (scene->turn[i] == 0x1800 || scene->turn[i] == 0x800 || scene->turn[i] == 0) {
                scene->state[i] = SELECT_MENU;
            }
            TurnY(&scene->turned[i], scene->turn[i]);
            break;
        case SELECT_MENU_CHOSEN:
            scene->timer[i]++;
            if (scene->timer[i] == 16) {
                scene->state[i] = SELECT_RIDER;
                scene->timer[i] = 0;
                if (scene->menu[i] == scene->entries - 1) {
                    ViewGroupSetLights(scene->riders[i].id, 1, chosen_light_near, chosen_light_far);
                    TaskEndKindId(1, i);
                } else if (scene->menu[i] == scene->entries - 3) {
                    scene->state[i] = SELECT_COLOR;
                    scene->flash[i] = 1;
                } else if (scene->menu[i] == scene->entries - 2) {
                    scene->state[i] = SELECT_DONE;
                }
            }
            break;
        case SELECT_RIDER:
            if (pads_pressed[i] & BUTTON_B) {
                ChannelPlayFullLowEcho(SOUND_BACK, i);
                scene->state[i] = SELECT_MENU;
                task = TaskStart(QualityBarsInit, 1, i, 0x5A);
                if (task != NULL) {
                    TASK_PLAYER(task, 0x52) = i;
                }
                scene->menu[i] = scene->entries - 2;
                scene->turn[i] = 0;
                TurnY(&scene->turned[i], 0);
                ViewGroupSetLights(scene->riders[i].id, 1, usual_light_near, usual_light_far);
                if (session->boards[i] < FIRST_EXTRA) {
                    scene->rider[i] = session->boards[i] / BOARDS_EACH;
                    scene->board[i] = session->boards[i] % BOARDS_EACH;
                } else {
                    scene->rider[i] = EXTRA_RIDER;
                    scene->board[i] = session->boards[i] - FIRST_EXTRA;
                }
            } else {
                old = scene->rider[i];
                if (pads_pressed[i] & PRESS_RIGHT) {
                    scene->rider[i] = old + 1;
                    if (scene->rider[i] > scene->has_extra + 2) {
                        scene->rider[i] = 0;
                    }
                    scene->direction[i] = 0;
                } else if (pads_pressed[i] & PRESS_LEFT) {
                    scene->rider[i] = old - 1;
                    if (scene->rider[i] > scene->has_extra + 2) {
                        scene->rider[i] = scene->has_extra + 2;
                    }
                    scene->direction[i] = 1;
                }
                if (old != scene->rider[i]) {
                    scene->state[i] = SELECT_RIDER_COMES;
                    scene->arrived[i] = 0;
                    scene->old_rider[i] = old;
                    scene->old_board[i] = scene->board[i];
                    if (scene->rider[i] == EXTRA_RIDER) {
                        for (k = 0; k < BOARDS_EXTRA; k++) {
                            if (saved_game->boards[k + FIRST_EXTRA] != 0) {
                                scene->board[i] = k;
                                break;
                            }
                        }
                    } else {
                        scene->board[i] = 0;
                    }
                    task = TaskStart(ChoiceOldBoardInit, 2, i, 0x59);
                    if (task != NULL) {
                        TASK_PLAYER(task, 0xA1) = i;
                    }
                    ChannelPlayFullLowEcho(SOUND_MOVE, i);
                } else if (pads_pressed[i] & BUTTON_A) {
                    scene->timer[i] = 0;
                    scene->pick[i] = 0;
                    scene->state[i] = SELECT_RIDER_CHOSEN;
                    ChannelPlayFullLowEcho(SOUND_ACCEPT, i);
                    SoundOnceFullLowEcho(rider_chosen_sounds[scene->rider[i]]);
                }
            }
            break;
        case SELECT_RIDER_COMES:
        case SELECT_BOARD_COMES:
            if (scene->arrived[i] == 2) {
                scene->arrived[i] = 0;
                if (scene->state[i] == SELECT_RIDER_COMES) {
                    scene->state[i] = SELECT_RIDER;
                } else {
                    scene->state[i] = SELECT_BOARD;
                }
            }
            break;
        case SELECT_RIDER_CHOSEN:
        case SELECT_BOARD_CHOSEN:
            scene->timer[i]++;
            if (scene->state[i] == SELECT_BOARD_CHOSEN) {
                if (scene->timer[i] & 1) {
                    scene->flash[i] = 2;
                } else {
                    scene->flash[i] = 0;
                }
            }
            if (scene->timer[i] == 16) {
                scene->timer[i] = 0;
                scene->flash[i] = 0;
                if (scene->state[i] == SELECT_RIDER_CHOSEN) {
                    scene->state[i] = SELECT_BOARD;
                    most = scene->rider[i] == EXTRA_RIDER ? BOARDS_EXTRA : BOARDS_EACH;
                    k = 0;
                    for (j = 0; j < most; j++) {
                        board = scene->rider[i] * BOARDS_EACH + j;
                        if (saved_game->boards[board] != 0) {
                            owned[k] = board;
                            k++;
                        }
                    }
                    j = RiderBoardsCount(scene->rider[i]);
                    for (most = 0; most < j; most++) {
                        pick = owned[most];
                        if (scene->rider[i] == EXTRA_RIDER) {
                            pick -= FIRST_EXTRA;
                        } else {
                            pick %= BOARDS_EACH;
                        }
                        if (pick == scene->board[i]) {
                            scene->pick[i] = most;
                        }
                    }
                    task = TaskStart(QualityBarsInit, 1, i, 0x5A);
                    if (task != NULL) {
                        TASK_PLAYER(task, 0x52) = i;
                    }
                } else {
                    scene->state[i] = SELECT_MENU;
                    scene->menu[i] = scene->entries - 2;
                    scene->turn[i] = 0;
                    TurnY(&scene->turned[i], 0);
                    ViewGroupSetLights(scene->riders[i].id, 1, usual_light_near, usual_light_far);
                }
            }
            break;
        case SELECT_BOARD:
            if (pads_pressed[i] & BUTTON_B) {
                ChannelPlayFullLowEcho(SOUND_BACK, i);
                scene->state[i] = SELECT_RIDER;
                TaskEndKindId(1, i);
            } else {
                pick = scene->pick[i];
                most = scene->rider[i] == EXTRA_RIDER ? BOARDS_EXTRA : BOARDS_EACH;
                k = 0;
                for (j = 0; j < most; j++) {
                    board = scene->rider[i] * BOARDS_EACH + j;
                    if (saved_game->boards[board] != 0) {
                        owned[k] = board;
                        k++;
                    }
                }
                j = RiderBoardsCount(scene->rider[i]);
                if (pads_pressed[i] & PRESS_RIGHT) {
                    scene->pick[i]++;
                    if (scene->pick[i] > j - 1) {
                        scene->pick[i] = 0;
                    }
                    scene->direction[i] = 0;
                } else if (pads_pressed[i] & PRESS_LEFT) {
                    scene->pick[i]--;
                    if (scene->pick[i] < 0) {
                        scene->pick[i] = j - 1;
                    }
                    scene->direction[i] = 1;
                }
                scene->board[i] = owned[scene->pick[i]];
                if (scene->rider[i] == EXTRA_RIDER) {
                    scene->board[i] -= FIRST_EXTRA;
                } else {
                    scene->board[i] %= BOARDS_EACH;
                }
                if (pick != scene->pick[i]) {
                    scene->state[i] = SELECT_BOARD_COMES;
                    scene->arrived[i] = 0;
                    ChannelPlayFullLowEcho(SOUND_MOVE, i);
                    scene->old_rider[i] = scene->rider[i];
                    scene->old_board[i] = owned[pick];
                    if (scene->rider[i] == EXTRA_RIDER) {
                        scene->old_board[i] -= FIRST_EXTRA;
                    } else {
                        scene->old_board[i] %= BOARDS_EACH;
                    }
                    task = TaskStart(ChoiceOldBoardInit, 2, i, 0x59);
                    if (task != NULL) {
                        TASK_PLAYER(task, 0xA1) = i;
                    }
                } else if (pads_pressed[i] & BUTTON_A) {
                    scene->timer[i] = 0;
                    scene->state[i] = SELECT_BOARD_CHOSEN;
                    ChannelPlayFullLowEcho(SOUND_ACCEPT, i);
                    session->boards[i] = owned[scene->pick[i]];
                    session->board_levels[i] = saved_game->boards[session->boards[i]] - 1;
                }
            }
            break;
        case SELECT_COLOR:
            if (pads_pressed[i] & BUTTON_B) {
                ChannelPlayFullLowEcho(SOUND_BACK, i);
                scene->state[i] = SELECT_MENU;
                scene->menu[i] = scene->entries - 2;
                scene->turn[i] = 0;
                TurnY(&scene->turned[i], 0);
                scene->color[i] = session->colors[i];
                scene->flash[i] = 0;
            } else {
                old_color = scene->color[i];
                if (pads_pressed[i] & PRESS_RIGHT) {
                    scene->color[i] = old_color + 1;
                    scene->direction[i] = 0;
                } else if (pads_pressed[i] & PRESS_LEFT) {
                    scene->color[i] = old_color - 1;
                    scene->direction[i] = 1;
                }
                scene->color[i] &= COLORS - 1;
                if (old_color != scene->color[i]) {
                    scene->state[i] = SELECT_COLOR_COMES;
                    scene->arrived[i] = 0;
                    scene->old_color[i] = old_color;
                    ChannelPlayFullLowEcho(SOUND_MOVE, i);
                    task = TaskStart(ChoiceOldRiderInit, 3, i, 0x59);
                    if (task != NULL) {
                        TASK_PLAYER(task, 0x28) = i;
                    }
                } else if (pads_pressed[i] & BUTTON_A) {
                    scene->state[i] = SELECT_COLOR_CHOSEN;
                    session->colors[i] = scene->color[i];
                    scene->timer[i] = 0;
                    ChannelPlayFullLowEcho(SOUND_ACCEPT, i);
                    SoundOnceFullLowEcho(color_chosen_sounds[scene->color[i]]);
                }
            }
            break;
        case SELECT_COLOR_COMES:
            if (scene->arrived[i] == 2) {
                scene->arrived[i] = 0;
                scene->state[i] = SELECT_COLOR;
            }
            break;
        case SELECT_COLOR_CHOSEN:
            scene->timer[i]++;
            if (scene->timer[i] & 1) {
                ViewGroupSetLights(scene->riders[i].id, 1, flash_light_near, flash_light_far);
            } else {
                ViewGroupSetLights(scene->riders[i].id, 1, usual_light_near, usual_light_far);
            }
            if (scene->timer[i] == 16) {
                scene->timer[i] = 0;
                scene->state[i] = SELECT_MENU;
                scene->menu[i] = scene->entries - 2;
                scene->flash[i] = 0;
                scene->turn[i] = 0;
                TurnY(&scene->turned[i], 0);
            }
            break;
        case SELECT_LEFT:
            left++;
            break;
        case SELECT_DONE:
            if (session->players > 1) {
                scene->state[i] = SELECT_DONE_SHOWN;
            } else {
                scene->state[i] = SELECT_READY;
                ready++;
            }
            break;
        case SELECT_READY:
            if ((pads_pressed[i] & BUTTON_B) && session->players != 1) {
                ChannelPlayFullLowEcho(SOUND_BACK, i);
                scene->state[i] = SELECT_NOT_READY;
            } else {
                ready++;
            }
            break;
        case SELECT_DONE_SHOWN: /* the player's task goes on from these two */
        case SELECT_NOT_READY:
            break;
        }
        if (scene->menu[i] == scene->entries - 1 && scene->state[i] != SELECT_MENU_TURN && scene->state[i] != SELECT_BOARD_CHOSEN) {
            scene->spin[i] = (scene->spin[i] + 0x28) & (WHOLE_TURN - 1);
        } else {
            scene->spin[i] = 0x800;
        }
    }
    if (left == session->players) {
        SongFadeOut(10);
        scene->timer[0] = LEAVE_BACK;
        SceneSetStep(RiderSelectClose);
        ViewFade(NULL, 0xFF, 8);
    } else if (ready == session->players) {
        SongFadeOut(10);
        scene->timer[0] = 0;
        for (i = 0; i < session->players; i++) {
            session->board_levels[i] = saved_game->boards[session->boards[i]] - 1;
        }
        SceneSetStep(RiderSelectClose);
        ViewFade(NULL, 0xFF, 16);
        ChannelPlayFullLowEcho(SOUND_DECIDE, 0);
    }
}

/*
 * @routine 80023C7C RiderSelectClose
 * WHAT IT DOES: Closes the scene once it is dark.
 * HOW: Ends the views of the players there are and gives the files back. The first timer tells whether to go on or back.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectClose(void) {
    RiderSelect *scene;
    s32 i;

    scene = SceneMemory();
    if (ViewFadeLeft(NULL) == 0) {
        ViewRemove(&scene->whole);
        for (i = 0; i < session->players; i++) {
            ViewRemove(&scene->riders[i]);
            ViewRemove(&scene->signs[i]);
            ViewRemove(&scene->grounds[i]);
        }
        scene->files[0] = BlockFree(scene->files[0]);
        scene->files[1] = BlockFree(scene->files[1]);
        if (scene->timer[0] == LEAVE_BACK) {
            SceneEnd(RiderSelectReturnBack);
        } else {
            SceneEnd(RiderSelectReturnOn);
        }
    }
}

/*
 * @routine 80023D74 RiderSelectReturnOn
 * WHAT IT DOES: Tells the scene before that the riders are chosen.
 * HOW: Makes the picture bright again at once; its result is 1.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectReturnOn(void) {
    ViewFade(NULL, 0, 0);
    SceneSetResult(1);
}

/*
 * @routine 80023DA0 RiderSelectReturnBack
 * WHAT IT DOES: Tells the scene before that the player went back.
 * HOW: Makes the picture bright again at once; its result is 0xFF.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectReturnBack(void) {
    ViewFade(NULL, 0, 0);
    SceneSetResult(0xFF);
}

/*
 * @routine 80023DCC RiderBoardsCount
 * WHAT IT DOES: Counts the boards the player has for a rider.
 * HOW: Three belong to each of the first riders, nine to the one who comes later.
 * Entry: the rider. Exit: how many.
 */
s32 RiderBoardsCount(u8 rider) {
    s32 i;
    s32 last;
    s32 count;

    count = 0;
    last = rider == EXTRA_RIDER ? BOARDS_EXTRA : BOARDS_EACH;
    for (i = 0; i < last; i++) {
        count += saved_game->boards[rider * BOARDS_EACH + i] != 0;
    }
    return count;
}
