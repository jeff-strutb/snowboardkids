/* Play over the local network: the way through its screens, and the first of them, where a
 * game is hosted or looked for and joined (include/machine.h). The second is the lobby,
 * net_lobby.c; the race is race/net_race.c's. */
#include "menu.h"

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define BTN_A 0x8000
#define BTN_B 0x4000
#define BTN_START 0x1000

#define SND_CHOOSE 1
#define SND_OK 0x18
#define SND_MOVE 0x19
#define VOLUME 50

#define BLACK 255
#define FADE_STEP 36
#define BRIGHT 0x100
#define DIM 0x70
#define FULL 0x20

#define SLOT_ICONS 31
#define SLOT_WINDOW 41
#define SPRITE_FACE 0x41        /* one for each rider, in the icons */

#define ROWS 3
#define ROW_X (-88)
#define ROW_Y (-32)
#define ROW_PITCH 32
#define ROW_WIDTH 176

#define SHOWN 3                 /* games at a time */
#define GAME_X (-120)
#define GAME_Y (-58)
#define GAME_PITCH 44
#define GAME_WIDTH 240
#define BACK_Y 78

enum { HOST_ROW, SEARCH_ROW, TITLE_ROW };
enum { PART_CHOOSE, PART_HOST, PART_SEARCH, PART_JOIN, PART_SAY };

static struct {
    u8 part;
    u8 why;                     /* what PART_SAY says */
    u8 moved;                   /* the cursor was moved since the search began */
    s32 row;                    /* the cursor's; the row after the games is the way back */
    s32 first;                  /* the first game shown */
    s32 count;
    u32 on;                     /* the game the cursor is on */
    s32 ticks;
    s32 takes;                  /* what a tap presses: 0 while it fades */
    NetGame games[NET_GAMES];
} net_menu;

u8 net_own_rider;               /* the one chosen here last */

extern u8 draw_wait_length;
extern s16 screen_dark;
extern u8 screen_fades_white;
extern s32 scene_signal;        /* what a screen left */
extern u8 menu_mode;
extern s16 course;
extern u8 player_count;
extern u8 skill_game;
extern u8 skill_course_menu;
extern u8 extra_courses;
extern u8 replay_on;
extern u8 course_boxes_off;
extern u8 course_coins_off;
extern u8 frames_free;
extern u8 drawing_off;
extern s32 buttons_pressed[4];
extern MenuTask *current_task;

u8 net_board_choice;

static const char *const machine_names[NET_MACHINES] = { "MAC", "WINDOWS", "LINUX", "IPHONE", "ANDROID" };

/*
 * WHAT IT DOES: A kind of machine's name.
 */
const char *NetMachineName(s32 machine) {
    return machine_names[machine];
}

/* ---- the way through the screens ------------------------------------------------------- */

/*
 * WHAT IT DOES: Begins play over the network, from the title.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowBegin(void) {
    menu_mode = 0;
    skill_game = 0;
    skill_course_menu = 0;
    replay_on = 0;
    course = 0;
    net_own_rider = 0;
    TaskSetStep(NetFlowMenu, 0);
}

/*
 * WHAT IT DOES: Starts the screen where a game is hosted or joined.
 */
void NetFlowMenu(void) {
    TaskSetStep(NetFlowAfterMenu, 0);
    TaskStart(4, NetMenuSetup, 100);
    TaskPause(2);
}

/*
 * WHAT IT DOES: Goes on to the lobby, or back to the title.
 * HOW: To the title itself, not to the demo before it, where the other menus' way out leads.
 */
void NetFlowAfterMenu(void) {
    if (MachineNetState() == NET_LOBBY || MachineNetState() == NET_RACE) {
        TaskSetStep(NetFlowLobby, 0);
    } else {
        MachineNetLeave();
        SongStop(0);
        TaskStart(3, TitleAgain, 100);
        TaskEnd(2);
    }
}

/*
 * WHAT IT DOES: Starts the lobby.
 */
void NetFlowLobby(void) {
    TaskSetStep(NetFlowAfterLobby, 0);
    TaskStart(4, NetLobbySetup, 100);
    TaskPause(2);
}

/*
 * WHAT IT DOES: Goes on from the lobby: to the race, to the host's choice of the course, to this
 *   player's choice of a board, or out of it.
 */
void NetFlowAfterLobby(void) {
    NetLobby lobby;

    if (scene_signal == NET_GOES_TO_RACE) {
        TaskSetStep(NetRaceBegin, 0);
    } else if (scene_signal == NET_GOES_TO_COURSES) {
        /* the game's own screen for a race of several; all the courses are open */
        MachineNetLobby(&lobby);
        course = lobby.course;
        scene_signal = 0;
        menu_mode = 0;
        player_count = 2;
        extra_courses = 3;
        TaskSetStep(NetFlowAfterCourse, 0);
        TaskStart(4, CourseSelectSetup, 100);
        TaskPause(2);
    } else if (scene_signal == NET_GOES_TO_BOARDS) {
        /* the game's own screen for one player; he is not ready meanwhile, so no race begins */
        MachineNetLobby(&lobby);
        riders[0].chosen_character = lobby.player[lobby.me].character;
        riders[0].chosen_board = lobby.player[lobby.me].board;
        scene_signal = 0;
        menu_mode = 0;
        player_count = 1;
        board_menu.way_back = 0;
        net_board_choice = 1;
        TaskSetStep(NetFlowAfterBoard, 0);
        TaskStart(4, BoardSelectSetup, 100);
        TaskPause(2);
    } else {
        TaskSetStep(NetFlowMenu, 0);
    }
}

/*
 * WHAT IT DOES: Tells the others the course that was chosen, and goes back to the lobby.
 * HOW: The way back from that screen leaves the course as it was.
 */
void NetFlowAfterCourse(void) {
    NetLobby lobby;

    if (scene_signal == 1 || course < 0) {
        MachineNetLobby(&lobby);
        course = lobby.course;
    }
    MachineNetSet(course, course_info[course].laps, course_boxes_off, course_coins_off, 0);
    TaskSetStep(NetFlowAfterRace, 0);
}

/*
 * WHAT IT DOES: Tells the others the board this player has taken, and goes back to the lobby.
 * HOW: The way back from that screen leaves the board as it was.
 */
void NetFlowAfterBoard(void) {
    net_board_choice = 0;
    if (scene_signal != 1) {
        MachineNetChoose(riders[0].chosen_character, riders[0].chosen_board, 0);
    }
    TaskSetStep(NetFlowAfterRace, 0);
}

/*
 * WHAT IT DOES: Goes back to the lobby after a race, or where there is none any more to the
 *   screen before it, which says why.
 */
void NetFlowAfterRace(void) {
    if (MachineNetState() == NET_OFF) {
        TaskSetStep(NetFlowMenu, 0);
    } else {
        TaskSetStep(NetFlowLobby, 0);
    }
}

/* ---- the screen ------------------------------------------------------------------------- */

/*
 * WHAT IT DOES: Draws one of the rows of words, bright when the cursor is on it.
 */
static void RowDraw(s32 y, const char *text, s32 on) {
    s32 bright = on ? BRIGHT : DIM;

    NetWindowDraw(ROW_X, y, ROW_WIDTH, 16, SLOT_WINDOW, bright);
    NetTextMiddle(0, y, text, 1, bright, on ? NET_COLOUR_ON : NET_COLOUR_OFF);
}

/*
 * WHAT IT DOES: Draws one of the games found: the host's rider and machine, how many are
 *   there and its address.
 */
static void GameDraw(s32 y, const NetGame *game, s32 on) {
    s32 bright = on ? BRIGHT : DIM;
    const char *state = "JOIN";
    char text[32];

    if (game->other) {
        state = "OTHER VERSION";
    } else if (game->racing) {
        state = "RACING";
    } else if (game->players >= NET_PLAYERS) {
        state = "FULL";
    }
    NetWindowDraw(GAME_X, y, GAME_WIDTH, 32, SLOT_WINDOW, bright);
    SheetSpriteDrawFull(GAME_X + 2, y, MemoryAddress(loaded_blocks[SLOT_ICONS]), SPRITE_FACE + game->character, 0, bright);
    sprintf(text, "%s GAME", NetMachineName(game->machine));
    NetTextDraw(GAME_X + 44, y, text, 1, bright, on ? NET_COLOUR_ON : NET_COLOUR_OFF);
    sprintf(text, "%d/%d  %s", game->players, NET_PLAYERS, game->place);
    AsciiTextDraw(GAME_X + 44, y + 21, (const u8 *)text, 0, bright);
    NetTextDraw(GAME_X + GAME_WIDTH - 4 - (s32)strlen(state) * 8, y, state, 1, bright, on ? NET_COLOUR_ON : NET_COLOUR_OFF);
}

/*
 * WHAT IT DOES: What is said when a game has ended or could not be joined.
 */
static const char *const *WhyLines(s32 why) {
    static const char *const lines[NET_WHYS][2] = {
        { "", "" },
        { "THERE IS NO", "NETWORK" },
        { "THE HOST DOES", "NOT ANSWER" },
        { "THE GAME", "IS FULL" },
        { "A RACE IS", "GOING ON" },
        { "THE HOST HAS", "OTHER VERSION" },
        { "THE HOST", "HAS LEFT" },
        { "CONNECTION", "LOST" },
        { "THE GAMES", "DID NOT MATCH" },
    };

    return lines[why];
}

/*
 * WHAT IT DOES: Puts the cursor on the game that was tapped, or on the way back, at once.
 */
static void SearchTapped(s32 takes) {
    s32 i;

    if (takes == 0) {
        return;
    }
    for (i = 0; i < net_menu.count; i++) {
        if (MachineTapGoes(i)) {
            net_menu.row = i;
            net_menu.on = net_menu.games[i].number;
            net_menu.moved = 1;
        }
    }
    if (MachineTapGoes(NET_GAMES)) {
        net_menu.row = net_menu.count;
        net_menu.moved = 1;
    }
}

/*
 * WHAT IT DOES: Draws the screen, and tells what there is to tap.
 */
static void NetMenuDraw(void *unused) {
    static const char *const rows[ROWS] = { "HOST A GAME", "SEARCH FOR A GAME", "RETURN TO TITLE" };
    const char *const *lines;
    char text[24];
    s32 takes = net_menu.takes;
    s32 near = MachineNetNear();
    s32 i;
    s32 y;

    NetTextMiddle(0, -98, "NETWORK", 0, BRIGHT, NET_COLOUR_HEADING);
    switch (net_menu.part) {
    case PART_CHOOSE:
    case PART_HOST:
        for (i = 0; i < ROWS; i++) {
            RowDraw(ROW_Y + i * ROW_PITCH, rows[i], i == net_menu.row);
        }
        NetLineMiddle(0, -64, "PLAY WITH UP TO FOUR", 0, BRIGHT);
        NetLineMiddle(0, -52, near != NET_NEAR_NONE ? "OVER WIFI OR BLUETOOTH" : "ON THE SAME LOCAL NETWORK", 0, BRIGHT);
        if (net_menu.part == PART_CHOOSE) {
            net_menu.row = TapRows(ROWS, net_menu.row, ROW_X - 4, ROW_Y - 8, ROW_PITCH, ROW_WIDTH + 8, takes);
        }
        MachineTapBack(takes != 0);
        break;
    case PART_SEARCH:
        sprintf(text, "SEARCHING%.*s", net_menu.ticks / TICKS(10) % 4, "...");
        AsciiTextDraw(-44, -78, (const u8 *)text, 0, BRIGHT);
        if (net_menu.count == 0) {
            NetLineMiddle(0, -20, "NO GAME FOUND YET", 0, BRIGHT);
            NetLineMiddle(0, -4, near != NET_NEAR_NONE ? "SOMEBODY CLOSE BY" : "SOMEBODY ON THIS NETWORK", 0, BRIGHT);
            NetLineMiddle(0, 8, "HAS TO HOST ONE", 0, BRIGHT);
            if (near == NET_NEAR_OFF) {
                NetLineMiddle(0, 32, "BLUETOOTH IS OFF", 0, BRIGHT);
            } else if (near == NET_NEAR_DENIED) {
                NetLineMiddle(0, 32, "BLUETOOTH IS NOT ALLOWED", 0, BRIGHT);
            }
        }
        SearchTapped(takes);
        for (i = net_menu.first; i < net_menu.count && i < net_menu.first + SHOWN; i++) {
            y = GAME_Y + (i - net_menu.first) * GAME_PITCH;
            GameDraw(y, &net_menu.games[i], i == net_menu.row);
            MachineTap(i, i < net_menu.row ? 0x0800 : i > net_menu.row ? 0x0400 : 0, takes, GAME_X - 4, y - 6, GAME_WIDTH + 8, GAME_PITCH);
        }
        RowDraw(BACK_Y, "BACK", net_menu.row == net_menu.count);
        MachineTap(NET_GAMES, net_menu.row < net_menu.count ? 0x0400 : 0, takes, ROW_X - 4, BACK_Y - 6, ROW_WIDTH + 8, 28);
        MachineTapBack(takes != 0);
        break;
    case PART_JOIN:
        NetWindowDraw(-72, -16, 144, 32, SLOT_WINDOW, BRIGHT);
        NetTextMiddle(0, -8, "JOINING", 0, BRIGHT, NET_COLOUR_HEADING);
        MachineTapBack(1);
        break;
    case PART_SAY:
        lines = WhyLines(net_menu.why);
        NetWindowDraw(-112, -40, 224, 80, SLOT_WINDOW, BRIGHT);
        NetTextMiddle(0, -32, lines[0], 0, BRIGHT, NET_COLOUR_ON);
        NetTextMiddle(0, -12, lines[1], 0, BRIGHT, NET_COLOUR_ON);
        NetTextMiddle(0, 18, "OK", 1, net_menu.ticks / TICKS(8) % 2 ? DIM : BRIGHT, NET_COLOUR_ON);
        TapScreen(takes);
        break;
    }
}

static void NetMenuUpdate(Object *o) {
    net_menu.ticks++;
    net_menu.takes = current_task->fade == 0 ? TAP_TAKES : 0;
    DrawQueueAdd(&front_draw_list, NetMenuDraw, NULL);
}

static void NetMenuInit(Object *o) {
    ObjectSetUpdate(o, NetMenuUpdate);
}

static void PartBegin(s32 part) {
    net_menu.part = part;
    net_menu.ticks = 0;
}

/*
 * WHAT IT DOES: Sets the screen up.
 * HOW: Where a game has just ended it says so first.
 * Entry: nothing. Exit: nothing; the next tick runs NetMenuRun.
 */
void NetMenuSetup(void) {
    SongPlay(7);
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    FileLoad(FILE_PANEL_SPRITES, SLOT_ICONS);
    FileLoad(FILE_BIG_LETTERS, 34);
    FileLoad(FILE_NARROW_LETTERS, 35);
    FileLoad(FILE_MESSAGE_WINDOW, SLOT_WINDOW);
    FileLoad(FILE_MENU_BACKGROUND, 38);
    ObjectListInit(0);
    ObjectMake(MenuBackgroundInit, 0, 94);
    ObjectMake(NetMenuInit, 0, 100);
    current_task->fade = BLACK;
    screen_dark = BLACK;
    screen_fades_white = 0;
    scene_signal = 0;
    memset(&net_menu, 0, sizeof(net_menu));
    net_menu.why = MachineNetWhy();
    PartBegin(net_menu.why != NET_WHY_NONE ? PART_SAY : PART_CHOOSE);
    TaskSetStep(NetMenuRun, 0);
    ObjectsRun();
}

static s32 Pressed(s32 buttons) {
    return (buttons_pressed[0] & buttons) != 0;
}

/*
 * WHAT IT DOES: Moves the cursor up or down by one.
 * Entry: the last row. Exit: nothing.
 */
static void RowMove(s32 last) {
    s32 old = net_menu.row;

    if (Pressed(PRESS_UP) && net_menu.row > 0) {
        net_menu.row--;
    } else if (Pressed(PRESS_DOWN) && net_menu.row < last) {
        net_menu.row++;
    }
    if (old != net_menu.row) {
        SoundPlay(SND_MOVE, VOLUME);
        net_menu.moved = 1;
    }
}

static void Leave(void) {
    SongStop(8);
    TaskSetStep(NetMenuLeave, 0);
}

/*
 * WHAT IT DOES: Looks what games there are now, and keeps the cursor on its own.
 * HOW: While it was not moved it goes to the first one that is found.
 */
static void GamesLook(void) {
    s32 back = net_menu.row >= net_menu.count;
    s32 i;

    net_menu.count = MachineNetGames(net_menu.games, NET_GAMES);
    if (back) {
        net_menu.row = net_menu.moved ? net_menu.count : 0;
    } else {
        for (i = 0; i < net_menu.count; i++) {
            if (net_menu.games[i].number == net_menu.on) {
                net_menu.row = i;
                break;
            }
        }
    }
    if (net_menu.row > net_menu.count) {
        net_menu.row = net_menu.count;
    }
}

/*
 * WHAT IT DOES: Runs the choosing among the games found.
 */
static void SearchRun(void) {
    const NetGame *game;

    GamesLook();
    RowMove(net_menu.count);
    if (net_menu.row < net_menu.count) {
        net_menu.on = net_menu.games[net_menu.row].number;
        if (net_menu.first > net_menu.row) {
            net_menu.first = net_menu.row;
        }
        if (net_menu.first < net_menu.row - (SHOWN - 1)) {
            net_menu.first = net_menu.row - (SHOWN - 1);
        }
    }
    if (net_menu.first > net_menu.count - SHOWN) {
        net_menu.first = net_menu.count > SHOWN ? net_menu.count - SHOWN : 0;
    }
    if (Pressed(BTN_B) || (Pressed(BTN_A | BTN_START) && net_menu.row == net_menu.count)) {
        SoundPlay(SND_CHOOSE, VOLUME);
        MachineNetLeave();
        net_menu.row = SEARCH_ROW;
        PartBegin(PART_CHOOSE);
    } else if (Pressed(BTN_A | BTN_START)) {
        game = &net_menu.games[net_menu.row];
        SoundPlay(SND_OK, VOLUME);
        MachineNetJoin(game->number, net_own_rider, NET_BOARD);
        PartBegin(PART_JOIN);
    }
}

/*
 * WHAT IT DOES: Runs the screen.
 * HOW: A search or a try to join that came to its end is said in PART_SAY. The lobby follows
 *   as soon as there is one. Every part has a way back, and none of them waits for the network.
 * Entry: nothing. Exit: nothing.
 */
void NetMenuRun(void) {
    s32 state;
    s32 why;

    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 0);
        ObjectsRun();
        return;
    }
    MachineKeysBack();
    state = MachineNetState();
    if (net_menu.part != PART_SAY && net_menu.part != PART_CHOOSE) {
        if (state == NET_LOBBY || state == NET_RACE) {
            Leave();
            ObjectsRun();
            return;
        }
        if (state == NET_OFF) {
            why = MachineNetWhy();
            if (why != NET_WHY_NONE) {
                net_menu.why = why;
                PartBegin(PART_SAY);
            }
        }
    }
    switch (net_menu.part) {
    case PART_CHOOSE:
        RowMove(ROWS - 1);
        if (Pressed(BTN_B)) {
            SoundPlay(SND_CHOOSE, VOLUME);
            Leave();
        } else if (Pressed(BTN_A | BTN_START)) {
            SoundPlay(SND_OK, VOLUME);
            switch (net_menu.row) {
            case HOST_ROW:
                MachineNetHost(net_own_rider, NET_BOARD);
                MachineNetSet(course, course_info[course].laps, course_boxes_off, course_coins_off, 0);
                PartBegin(PART_HOST);
                break;
            case SEARCH_ROW:
                MachineNetSearch();
                net_menu.row = 0;
                net_menu.first = 0;
                net_menu.count = 0;
                net_menu.moved = 0;
                PartBegin(PART_SEARCH);
                break;
            case TITLE_ROW:
                Leave();
                break;
            }
        }
        break;
    case PART_SEARCH:
        SearchRun();
        break;
    case PART_HOST:
    case PART_JOIN:
        if (Pressed(BTN_B)) {
            SoundPlay(SND_CHOOSE, VOLUME);
            MachineNetLeave();
            net_menu.row = net_menu.part == PART_HOST ? HOST_ROW : SEARCH_ROW;
            PartBegin(PART_CHOOSE);
        }
        break;
    case PART_SAY:
        if (Pressed(BTN_A | BTN_B | BTN_START)) {
            SoundPlay(SND_OK, VOLUME);
            net_menu.row = 0;
            PartBegin(PART_CHOOSE);
        }
        break;
    }
    ObjectsRun();
}

/*
 * WHAT IT DOES: Leaves the screen: fades out, frees its files and wakes the flow.
 * Entry: nothing. Exit: nothing.
 */
void NetMenuLeave(void) {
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
