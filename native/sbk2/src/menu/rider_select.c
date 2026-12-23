/* Choosing a rider, a board and its colour: up to four players at once, each in a
 * part of the screen of his own. */
#include "sbk2.h"
#include "menu.h"
#include "net_race.h"

enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000 };
#define PRESS_RIGHT 0x40100 /* the pad or the stick */
#define PRESS_LEFT 0x80200

#define WHOLE_TURN 0x2000
#define SPIN 0x28          /* how far a board does */
#define SPIN_START 0x800
#define MENU_STEP 0x200     /* how far the menu's wheel turns in a step */
#define BOARDS_EACH 3       /* boards that belong to each of the first riders */
#define BOARDS_EXTRA 9      /* and to the one who comes later */
#define EXTRA_RIDER 3
#define FIRST_EXTRA 9
#define COLORS 4
#define LEAVE_BACK 99
#define BORDER 16           /* between the parts of a split screen and its edges */
#define SCREEN_RIGHT 319
#define SCREEN_BOTTOM 239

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

/* lights for a player's view, and the shade that goes with each */
extern LightSource chosen_light_near[1]; /* the rider is being chosen */
extern u8 chosen_light_far[];
extern LightSource usual_light_near[1]; /* as usual */
extern u8 usual_light_far[];
extern LightSource flash_light_near[1]; /* for the flash */
extern u8 flash_light_far[];
extern s32 pads_pressed[]; /* the buttons pressed since the last step, by pad */
extern u16 rider_chosen_sounds[]; /* what each rider says when he is chosen */
extern u16 color_chosen_sounds[]; /* the sound of each colour */

/*
 * WHAT IT DOES: Lets a player's models be seen up to the screen's edges that his part lies at.
 * HOW: Without the border there the part grows only by what the window shows more than the console, and at 4 by 3 the
 *   models stand where they did.
 * Entry: the view, placed. Exit: its edges.
 */
static void SelectViewReachEdges(View *view) {
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;

    left = view->own_left <= BORDER ? view->own_left : 0;
    top = view->own_top <= BORDER ? view->own_top : 0;
    right = view->own_right >= SCREEN_RIGHT - BORDER ? SCREEN_RIGHT - view->own_right : 0;
    bottom = view->own_bottom >= SCREEN_BOTTOM - BORDER ? SCREEN_BOTTOM - view->own_bottom : 0;
    ViewSetPlace(view, view->x, view->y, view->left - left, view->top - top, view->right + right, view->bottom + bottom);
}

/*
 * WHAT IT DOES: Keeps a player's signs and panels with his models in a window of any shape.
 * HOW: A view with depth stands in the middle of what it covers of the window; the flat ones are moved as far, their
 *   edges stay.
 * Entry: the scene's memory. Exit: the views, moved_x, moved_y.
 */
static void SelectViewsFollow(RiderSelect *scene) {
    const View *rider;
    View *view;
    s32 more_x;
    s32 more_y;
    s32 i;
    s32 which;

    for (i = 0; i < session->players; i++) {
        rider = &scene->riders[i];
        more_x = rider->center_x - rider->own_center_x - scene->moved_x[i];
        more_y = rider->center_y - rider->own_center_y - scene->moved_y[i];
        if (more_x == 0 && more_y == 0) {
            continue;
        }
        scene->moved_x[i] += more_x;
        scene->moved_y[i] += more_y;
        for (which = 0; which < 2; which++) {
            view = which == 0 ? &scene->signs[i] : &scene->grounds[i];
            ViewSetPlace(view, view->x + more_x, view->y + more_y, view->left - more_x, view->top - more_y,
                         view->right - more_x, view->bottom - more_y);
        }
    }
}

/*
 * WHAT IT DOES: Puts a player on the board he has.
 * HOW: Finds the rider it belongs to and which of his it is.
 * Entry: the scene's memory, the player. Exit: the player's rider and board.
 */
static void SelectOwnBoard(RiderSelect *scene, s32 player) {
    if (session->boards[player] < FIRST_EXTRA) {
        scene->rider[player] = session->boards[player] / BOARDS_EACH;
        scene->board[player] = session->boards[player] % BOARDS_EACH;
    } else {
        scene->rider[player] = EXTRA_RIDER;
        scene->board[player] = session->boards[player] - FIRST_EXTRA;
    }
}

/*
 * WHAT IT DOES: Sets a player's menu back to its middle entry.
 * Entry: the scene's memory, the player. Exit: the player's menu and where his models stand.
 */
static void SelectMenuReset(RiderSelect *scene, s32 player) {
    scene->state[player] = SELECT_MENU;
    scene->menu[player] = scene->entries - 2;
    scene->turn[player] = 0;
    TurnY(&scene->turned[player], 0);
}

/*
 * WHAT IT DOES: Puts the first player's menu on an entry that was tapped, with no turn of the wheel.
 * HOW: The colours stand a quarter turn to one side of the middle entry, the riders to the other, as the turn leaves them.
 * Entry: the scene's memory, the entry. Exit: the menu and where his models stand.
 */
void RiderSelectMenuPut(RiderSelect *scene, s32 entry) {
    if (scene->state[0] != SELECT_MENU || scene->menu[0] == entry) {
        return;
    }
    scene->menu[0] = entry;
    scene->turn[0] = entry == scene->entries - 1 ? 0x1800 : entry == scene->entries - 2 ? 0 : 0x800;
    TurnY(&scene->turned[0], scene->turn[0]);
}

/*
 * WHAT IT DOES: Tells which board of a rider's it is.
 * Entry: the rider, the board. Exit: its number among the rider's.
 */
static u8 BoardWithin(u8 rider, u8 board) {
    return rider == EXTRA_RIDER ? board - FIRST_EXTRA : board % BOARDS_EACH;
}

/*
 * WHAT IT DOES: Lists the boards the player has for a rider.
 * Entry: the rider, room for nine. Exit: how many; the list.
 */
static s32 RiderBoardsList(u8 rider, u8 *owned) {
    s32 board;
    s32 most;
    s32 count;
    s32 i;

    most = rider == EXTRA_RIDER ? BOARDS_EXTRA : BOARDS_EACH;
    count = 0;
    for (i = 0; i < most; i++) {
        board = rider * BOARDS_EACH + i;
        if (saved_game->boards[board] != 0) {
            owned[count] = board;
            count++;
        }
    }
    return count;
}

/*
 * WHAT IT DOES: Shows the bars with the qualities of a player's board.
 * Entry: the player. Exit: nothing.
 */
static void QualityBarsShow(s32 player) {
    QualityBars *bars;

    bars = TaskStart(QualityBarsInit, 1, player, 0x5A);
    if (bars != NULL) {
        bars->player = player;
    }
}

/*
 * WHAT IT DOES: Has a player's board slide out.
 * Entry: the player. Exit: nothing.
 */
static void OldBoardShow(s32 player) {
    ShownBoard *board;

    board = TaskStart(ChoiceOldBoardInit, 2, player, 0x59);
    if (board != NULL) {
        board->player = player;
    }
}

/*
 * @routine 800226F0 RiderSelectInit
 * WHAT IT DOES: Opens the choice of a rider.
 * HOW: Splits the screen for the players, stands the camera further off the fewer they are, and finds rider and board from the board each had last. Six tasks for every player and seven for all draw it.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectInit(void) {
    Xform place;
    RiderSelect *scene;
    ShownRider *rider;
    ShownBoard *board;
    EntryList *entries;
    QualityMarks *marks;
    QualityNumbers *numbers;
    HelpWindow *window;
    s32 i;

    scene = SceneGetMemory(sizeof(RiderSelect));
    scene->board_only = 0;
    SceneMakeTasks(0x30, 8, 4, 8, 0, 0, 0, 0);
    if (session->mode == 0) {
        scene->entries = 2;
    } else {
        scene->entries = 3;
    }
    for (i = 0; i < MENU_PLAYERS; i++) {
        scene->state[i] = SELECT_MENU;
        scene->pick[i] = 0;
        scene->timer[i] = 0;
        scene->spin[i] = SPIN_START;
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
        ViewGroupSetCamera(scene->riders[i].group, &place);
    }
    scene->files[0] = LoadPacked(FILE_SHOP_LETTERS);
    scene->files[1] = LoadPacked(FILE_CHOICE_BACKGROUND);
    scene->has_extra = 0;
    if (RiderBoardsCount(EXTRA_RIDER) != 0) {
        scene->has_extra = 1;
    }
    for (i = 0; i < session->players; i++) {
        SelectOwnBoard(scene, i);
        scene->old_rider[i] = scene->rider[i];
        scene->old_board[i] = scene->board[i];
        scene->old_color[i] = scene->color[i] = session->colors[i];
        rider = TaskStart(ChoiceRiderInit, 0, 0, 0x5A);
        rider->player = i;
        board = TaskStart(ChoiceBoardInit, 0, 0, 0x5A);
        board->player = i;
        entries = TaskStart(ChoiceEntriesInit, 0, 0, 0x5A);
        entries->player = i;
        marks = TaskStart(QualityMarksInit, 0, 0, 0x5A);
        marks->player = i;
        numbers = TaskStart(QualityNumbersInit, 0, 0, 0x5A);
        numbers->player = i;
        window = TaskStart(DropWindowInit, 0, 0, 0x5A);
        window->player = i;
    }
    TaskStart(QualityNamesInit, 0, 0, 0x5A);
    TaskStart(BoardArrowsInit, 0, 0, 0x5A);
    TaskStart(ColorArrowsInit, 0, 0, 0x5A);
    TaskStart(WindowMarksInit, 0, 0, 0x5A);
    TaskStart(BoardKindNamesInit, 0, 0, 0x5A);
    TaskStart(BoardNamesInit, 0, 0, 0x5A);
    TaskStart(ChoiceBackgroundInit, 0, 0, 0x5A);
    ViewPlaceAll();
    for (i = 0; i < session->players; i++) {
        SelectViewReachEdges(&scene->riders[i]);
    }
    ViewPlaceAll();
    SelectViewsFollow(scene);
    SceneSetStep(RiderSelectWaitLoad);
}

/*
 * WHAT IT DOES: Opens the screen for the choice of a board alone, for one player.
 * HOW: Its wheel stands at the boards already, as if that entry had been taken; whoever takes a board, or goes back from
 *   their kinds, leaves the screen.
 * Entry: nothing. Exit: nothing; the result is 1 with the board in the session, or 0xFF.
 */
void BoardSelectInit(void) {
    RiderSelect *scene;
    NetView net;

    NetLook(&net);
    RiderSelectInit();
    scene = SceneMemory();
    scene->board_only = net.me + 1;
    RiderSelectMenuPut(scene, scene->entries - 1);
    scene->state[0] = SELECT_RIDER;
    ViewGroupSetLights(scene->riders[0].group, 1, chosen_light_near, chosen_light_far);
}

/*
 * WHAT IT DOES: Leaves the choice of a board alone, with the song going on.
 */
static void BoardSelectEnd(RiderSelect *scene, s32 back) {
    scene->timer[0] = back ? LEAVE_BACK : 0;
    SceneSetStep(RiderSelectClose);
    ViewFade(NULL, 0xFF, 8);
}

/*
 * @routine 80022C80 RiderSelectWaitLoad
 * WHAT IT DOES: Waits until everything is loaded, then lets the picture come up.
 * HOW: At least three steps, and no loading left in hand.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectWaitLoad(void) {
    RiderSelect *scene;

    scene = SceneMemory();
    SelectViewsFollow(scene);
    if (!TickWhole()) {
        return;
    }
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
 * HOW: Makes a task for each and lets them choose from the next step on.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectWaitFade(void) {
    s32 i;

    SelectViewsFollow(SceneMemory());
    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
        for (i = 0; i < session->players; i++) {
            if (!((RiderSelect *)SceneMemory())->board_only) {
                QualityBarsShow(i);
            }
        }
        SceneSetStep(RiderSelectUpdate);
    }
}

/*
 * WHAT IT DOES: Turns every player's menu and board in each tick.
 * HOW: The wheel goes by what the step has set, until it stands at an entry, which ends its state. The board turns
 *   round and round while its entry is pointed at.
 * Entry: the scene's memory. Exit: nothing.
 */
static void RiderSelectTurn(RiderSelect *scene) {
    s32 i;

    for (i = 0; i < scene->turning; i++) {
        if (scene->step[i] != 0) {
            scene->turn[i] = (scene->turn[i] + TickPart(scene->step[i])) & (WHOLE_TURN - 1);
            if (TickLast() && (scene->turn[i] == 0x1800 || scene->turn[i] == 0x800 || scene->turn[i] == 0)) {
                scene->state[i] = SELECT_MENU;
            }
            TurnY(&scene->turned[i], scene->turn[i]);
        }
        if (scene->menu[i] == scene->entries - 1 && scene->state[i] != SELECT_MENU_TURN && scene->state[i] != SELECT_BOARD_CHOSEN) {
            scene->spin[i] = (scene->spin[i] + TickPart(SPIN)) & (WHOLE_TURN - 1);
        } else {
            scene->spin[i] = SPIN_START;
        }
    }
}

/*
 * @routine 80022D74 RiderSelectUpdate
 * WHAT IT DOES: Runs every player's choice.
 * HOW: Each has a state of his own: the menu on its wheel, the rider and then one of the boards the player owns, the colour, and being ready. All of that goes by whole steps; the wheel and the boards turn in every tick. The scene ends when all are ready, or when one of them leaves the menu, which takes the others along.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectUpdate(void) {
    u8 owned[9];
    RiderSelect *scene;
    ShownRider *rider;
    s32 i;
    s32 j;
    s32 count;
    s32 ready;
    s32 left;
    s32 entry;
    s32 old;
    s32 old_color;
    u8 pick;

    scene = SceneMemory();
    if (scene->board_only) {
        MachineKeysBack();
    }
    SelectViewsFollow(scene);
    if (!TickWhole()) {
        RiderSelectTurn(scene);
        return;
    }
    ready = 0;
    left = 0;
    for (i = 0; i < session->players; i++) {
        entry = scene->menu[i];
        scene->step[i] = 0;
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
            }
            break;
        case SELECT_MENU_TURN:
            if (scene->menu[i] == scene->entries - 1) {
                scene->step[i] = -MENU_STEP;
            } else if (scene->menu[i] == scene->entries - 3) {
                scene->step[i] = MENU_STEP;
            } else {
                scene->step[i] = scene->old_menu[i] != scene->entries - 1 ? -MENU_STEP : MENU_STEP;
            }
            break;
        case SELECT_MENU_CHOSEN:
            scene->timer[i]++;
            if (scene->timer[i] == 16) {
                scene->state[i] = SELECT_RIDER;
                scene->timer[i] = 0;
                if (scene->menu[i] == scene->entries - 1) {
                    ViewGroupSetLights(scene->riders[i].group, 1, chosen_light_near, chosen_light_far);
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
            if ((pads_pressed[i] & BUTTON_B) && scene->board_only) {
                ChannelPlayFullLowEcho(SOUND_BACK, i);
                BoardSelectEnd(scene, 1);
                return;
            }
            if (pads_pressed[i] & BUTTON_B) {
                ChannelPlayFullLowEcho(SOUND_BACK, i);
                QualityBarsShow(i);
                SelectMenuReset(scene, i);
                ViewGroupSetLights(scene->riders[i].group, 1, usual_light_near, usual_light_far);
                SelectOwnBoard(scene, i);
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
                        for (j = 0; j < BOARDS_EXTRA; j++) {
                            if (saved_game->boards[j + FIRST_EXTRA] != 0) {
                                scene->board[i] = j;
                                break;
                            }
                        }
                    } else {
                        scene->board[i] = 0;
                    }
                    OldBoardShow(i);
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
                    count = RiderBoardsList(scene->rider[i], owned);
                    for (j = 0; j < count; j++) {
                        if (BoardWithin(scene->rider[i], owned[j]) == scene->board[i]) {
                            scene->pick[i] = j;
                        }
                    }
                    QualityBarsShow(i);
                } else if (scene->board_only) {
                    BoardSelectEnd(scene, 0);
                    return;
                } else {
                    SelectMenuReset(scene, i);
                    ViewGroupSetLights(scene->riders[i].group, 1, usual_light_near, usual_light_far);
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
                count = RiderBoardsList(scene->rider[i], owned);
                if (pads_pressed[i] & PRESS_RIGHT) {
                    scene->pick[i]++;
                    if (scene->pick[i] > count - 1) {
                        scene->pick[i] = 0;
                    }
                    scene->direction[i] = 0;
                } else if (pads_pressed[i] & PRESS_LEFT) {
                    scene->pick[i]--;
                    if (scene->pick[i] < 0) {
                        scene->pick[i] = count - 1;
                    }
                    scene->direction[i] = 1;
                }
                scene->board[i] = BoardWithin(scene->rider[i], owned[scene->pick[i]]);
                if (pick != scene->pick[i]) {
                    scene->state[i] = SELECT_BOARD_COMES;
                    scene->arrived[i] = 0;
                    ChannelPlayFullLowEcho(SOUND_MOVE, i);
                    scene->old_rider[i] = scene->rider[i];
                    scene->old_board[i] = BoardWithin(scene->rider[i], owned[pick]);
                    OldBoardShow(i);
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
                SelectMenuReset(scene, i);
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
                    rider = TaskStart(ChoiceOldRiderInit, 3, i, 0x59);
                    if (rider != NULL) {
                        rider->player = i;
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
                ViewGroupSetLights(scene->riders[i].group, 1, flash_light_near, flash_light_far);
            } else {
                ViewGroupSetLights(scene->riders[i].group, 1, usual_light_near, usual_light_far);
            }
            if (scene->timer[i] == 16) {
                scene->timer[i] = 0;
                scene->flash[i] = 0;
                SelectMenuReset(scene, i);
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
        if (scene->state[i] == SELECT_LEFT && left == 0) {
            break; /* he left just now and takes the others along */
        }
    }
    scene->turning = i;
    RiderSelectTurn(scene);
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
    SelectViewsFollow(scene);
    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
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
