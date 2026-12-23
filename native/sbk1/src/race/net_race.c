/* A race over the local network. Every machine runs all of it for itself and shows its own
 * player's view, over the whole screen; the machines are kept in step by running a tick only
 * once all the controllers for it are there (MachineNetRaceTick, include/machine.h). So
 * everything the race goes by has to be the same on all of them: it begins from the same
 * state (NetRaceBegin), and what is another on each, whose view it is and what is heard, may
 * only be looked at by what draws, sounds and shakes.
 *
 * It cannot be paused. START opens the pause menu for him alone who pressed it, from which he
 * can leave; his rider rides on meanwhile. (In a script of the console's pads it is a window of
 * this file's.) The rider of one who has left is ridden by the
 * computer from the same tick on everywhere. The host can quit the race too, and then all are
 * in the lobby again. */
#include "sbk.h"

#define START 0x1000
#define UP 0x10800
#define DOWN 0x20400
#define FINISHED 0x40
#define TILTED 26

#define PLAIN 26                /* the colours of the window's lines */
#define CHOSEN 27
#define WINDOW_WORD 87          /* the pause's heading and its first two lines */
#define WINDOW_LINES 88
#define GO_ON 0
#define LEAVE 1

#define SAY_AFTER 60            /* retraces a race stands still before it is said why */

u8 net_race;                    /* 1 while such a race goes on */
u8 net_rider;                   /* the player of this machine */
static u8 net_gone;             /* who has left it, by bits */
static u8 net_view;             /* the view shown: the first until each has his own */
static u8 net_over;             /* 1 nothing comes any more, 2 and it is on its way out */
static u8 net_window;           /* the window is open */
static u8 net_choice;
static s32 net_held;            /* what was held when it was last looked at */
static s32 net_waits;           /* retraces the race has stood still */
static u8 own_boxes_off;        /* this machine's settings, for after it */
static u8 own_coins_off;
static u8 own_rumble_pads;

extern s16 frame_counter;
extern u16 random_place;
extern u16 random_course_place;
extern u8 menu_mode;
extern s16 course;
extern s16 lap_count;
extern u8 player_count;
extern u8 skill_game;
extern u8 skill_course_menu;
extern u8 course_boxes_off;
extern u8 course_coins_off;
extern u8 rumble_pads;
extern u8 rumble_on;
extern u8 drawing_off;
extern s16 screen_dark;
extern u8 screen_fades_white;
extern s32 scene_signal;
extern s32 buttons_held[];
extern s32 buttons_held_before[];
extern s32 buttons_pressed[];
extern s32 buttons_repeating[];
extern u8 buttons_held_time[];
extern s8 pad_stick_x[];
extern s8 pad_stick_y[];
extern OSContPad controllers_pads[];
extern GameTask *current_task;

/*
 * WHAT IT DOES: Whether what belongs to a player is seen and heard here.
 * Entry: his number. Exit: 1, in a network race for the player of this machine alone.
 */
s32 ShownHere(s32 player) {
    return net_race == 0 || player == net_view;
}

/*
 * WHAT IT DOES: The rider the panel, the fingers' buttons and the first pad are for.
 * Entry: nothing. Exit: the rider: the first, in a network race this machine's.
 */
Player *RiderHere(void) {
    return &riders[net_race != 0 ? net_rider : 0];
}

/*
 * WHAT IT DOES: Whether a player has left a network race.
 */
s32 PlayerIsGone(s32 player) {
    return net_race != 0 && ((net_gone >> player) & 1) != 0;
}

/*
 * WHAT IT DOES: Whether his window is open, over the race that goes on.
 */
s32 NetWindowOpen(void) {
    return net_race != 0 && net_window != 0;
}

/*
 * WHAT IT DOES: Opens a view over the whole screen for each player, and shows this
 *   machine's.
 * HOW: All are open everywhere, for the race looks at what is in sight of any (in_sight.c).
 * Entry: nothing. Exit: nothing.
 */
void NetViewsOpen(void) {
    s32 i;

    net_view = net_rider;
    for (i = 0; i < player_count; i++) {
        if (course != 6) {
            ViewOpen(i, 160, 120, 288, 208, 320, 240, 1.3333334f);
        } else {
            ViewOpenNear(i, 160, 120, 288, 208, 320, 240, 1.3333334f);
        }
        views[i].visible = i == net_view;
        cameras[i].shown = 1;
    }
}

/*
 * WHAT IT DOES: The painting a board has over the network.
 * HOW: Each of the first nine has another; the special ones and the hidden rider's have one alone.
 * Entry: the board. Exit: the design.
 */
u8 NetBoardDesign(s32 board) {
    return board < 9 ? board : 0;
}

/*
 * WHAT IT DOES: Begins the race all have been told of; a step of the menus' flow.
 * HOW: Whatever a machine has been through before, from here on it is as the others are: the
 *   riders cleared but for what the lobby says, chance and the counters from their start, no
 *   button held. The next tick is the race's first.
 * Entry: nothing. Exit: nothing.
 */
void NetRaceBegin(void) {
    NetLobby lobby;
    s32 i;

    TickSet(60);
    if (tick_hz != 60) {
        return;
    }
    if (MachineNetState() != NET_RACE) {
        TaskSetStep(NetFlowAfterRace, 0);
        return;
    }
    MachineNetLobby(&lobby);
    own_boxes_off = course_boxes_off;
    own_coins_off = course_coins_off;
    own_rumble_pads = rumble_pads;
    memset(riders, 0, sizeof(riders));
    for (i = 0; i < 4; i++) {
        if (i < lobby.players) {
            riders[i].chosen_character = lobby.player[i].character;
            riders[i].chosen_board = lobby.player[i].board;
            riders[i].chosen_design = NetBoardDesign(lobby.player[i].board);
            riders[i].races_won = lobby.player[i].wins;
        }
        buttons_held[i] = 0;
        buttons_held_before[i] = 0;
        buttons_pressed[i] = 0;
        buttons_repeating[i] = 0;
        buttons_held_time[i] = 0;
        pad_stick_x[i] = 0;
        pad_stick_y[i] = 0;
    }
    menu_mode = 0;
    skill_game = 0;
    skill_course_menu = 0;
    player_count = lobby.players;
    course = lobby.course;
    lap_count = lobby.laps;
    course_boxes_off = lobby.boxes_off;
    course_coins_off = lobby.coins_off;
    rumble_pads = 1;
    scene_signal = 0;
    screen_fades_white = 0;
    RandomRestart();
    tick_half = 0;
    net_race = 1;
    net_rider = lobby.me;
    net_view = 0;
    net_over = 0;
    net_gone = 0;
    net_window = 0;
    net_choice = GO_ON;
    net_held = ~0;
    net_waits = 0;
    MachineNetRaceBegin();
    TaskSetStep(RaceInit, 0);
    TaskSetStep(NetRaceWatch, 1);
}

/*
 * WHAT IT DOES: A sum of what the race is at, to tell whether two machines are at the same.
 */
static u32 RaceSum(void) {
    const Player *p;
    u32 sum = 2166136261u;
    s32 i;

#define ADD(value) sum = (sum ^ (u32)(value)) * 16777619u
    for (i = 0; i < 4; i++) {
        p = &riders[i];
        ADD(p->pos.x);
        ADD(p->pos.y);
        ADD(p->pos.z);
        ADD(p->speed.x);
        ADD(p->speed.z);
        ADD(p->flags);
        ADD(p->state);
        ADD(p->coins);
        ADD(p->item);
        ADD(p->shot);
        ADD(p->shot_count);
        ADD(p->place);
    }
    ADD(random_place);
    ADD(random_course_place);
    ADD(frame_counter);
#undef ADD
    return sum;
}

/*
 * WHAT IT DOES: Has the host quit the race: everyone goes back to the lobby.
 * HOW: A tick soon to come is the last on every machine (NetRaceTick); there the race darkens (NetRaceWatch).
 * Entry: nothing. Exit: nothing.
 */
void NetRaceQuit(void) {
    if (net_race != 0 && net_over == 0) {
        MachineNetRaceQuit();
    }
}

/*
 * WHAT IT DOES: Works this player's own window, and takes from his controller what is not
 *   the race's.
 * Entry: his controller. Exit: it, without START, and at rest while the window is open.
 */
static void WindowRun(OSContPad *mine) {
    s32 held = mine->button;
    s32 pressed;

    if (mine->stick_y > TILTED) {
        held |= UP & ~0xFFFF;
    }
    if (mine->stick_y < -TILTED) {
        held |= DOWN & ~0xFFFF;
    }
    pressed = held & ~net_held;
    net_held = held;
    /* (before the race and at its results START is nothing) */
    if (net_window == 0) {
        if ((pressed & START) && !(scene_signal & 3) && MachinePauseThere()) {
            MachinePauseOpen(0);
        } else if ((pressed & START) && !(scene_signal & 3)) {
            net_window = 1;
            net_choice = GO_ON;
            SoundPlay(1, 50);
        }
    } else if (scene_signal & 2) {
        net_window = 0;
    } else {
        if ((pressed & UP) && net_choice != GO_ON) {
            net_choice = GO_ON;
            SoundPlay(1, 50);
        }
        if ((pressed & DOWN) && net_choice != LEAVE) {
            net_choice = LEAVE;
            SoundPlay(1, 50);
        }
        if (pressed & START) {
            net_window = 0;
            SoundPlay(1, 50);
            if (net_choice == LEAVE) {
                MachineNetLeave();
            }
        }
    }
    mine->button &= ~START;
    if (net_window != 0 || ControlsPageOpen()) {
        mine->button = 0;
        mine->stick_x = 0;
        mine->stick_y = 0;
    }
}

/*
 * WHAT IT DOES: Gets the controllers for the coming tick of a network race.
 * HOW: What was just read of the first is this player's and is sent; what comes back takes
 *   the place of all four. Who is gone is ridden by the computer, in this tick on every
 *   machine. When nothing will come any more the race runs on by itself for the moment it
 *   takes to leave it.
 * Entry: nothing. Exit: 0 when they are not all there: the tick is not to be run.
 */
s32 NetRaceTick(void) {
    OSContPad mine;
    s32 gone;
    s32 i;

    if (net_race == 0) {
        return 1;
    }
    if (net_over == 0) {
        gone = 0;
        mine = controllers_pads[0];
        WindowRun(&mine);
        switch (MachineNetRaceTick(&mine, controllers_pads, RaceSum(), &gone)) {
        case NET_TICK_WAITS:
            net_waits++;
            if (net_waits > SAY_AFTER) {
                NoticeDraw("Waiting for the others");
            }
            return 0;
        case NET_TICK_STOPS:
            net_over = 1;
            break;
        }
        net_waits = 0;
        net_gone = gone;
        for (i = 0; i < player_count; i++) {
            if ((gone >> i) & 1) {
                riders[i].by_computer = 1;
            }
        }
    }
    if (net_over != 0) {
        for (i = 0; i < 4; i++) {
            controllers_pads[i].button = 0;
            controllers_pads[i].stick_x = 0;
            controllers_pads[i].stick_y = 0;
        }
    }
    return 1;
}

/*
 * WHAT IT DOES: Draws the window: the pause's heading and its first two lines.
 */
void NetRaceWindowDraw(void *unused) {
    s32 pitch = MachineTouched() ? 14 : 10; /* (room for a finger) */
    s32 i;

    SpriteDraw(-20, -16, MemoryAddress(loaded_blocks[31]), WINDOW_WORD);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(-28, i * pitch, MemoryAddress(loaded_blocks[31]), WINDOW_LINES + i, i == net_choice ? CHOSEN : PLAIN);
    }
    TapRows(2, net_choice, -40, 4 - pitch / 2, pitch, 80, START);
}

/*
 * WHAT IT DOES: Darkens the race that is left, and leaves it.
 */
static void NetRaceDarken(void) {
    RaceFrameOutside();
    screen_dark += TickStep(24);
    if (screen_dark >= 0xFF) {
        screen_dark = 0xFF;
        drawing_off = 1;
        TaskSetStep(RaceEnd, 0);
    }
}

/*
 * WHAT IT DOES: The second step of the race's task: the window, and the way out when the
 *   others are gone.
 * Entry: nothing. Exit: nothing.
 */
void NetRaceWatch(void) {
    if (NetWindowOpen() && net_over == 0) {
        MachineScene(SCENE_PAUSED);
        DrawQueueAdd(&front_draw_list, NetRaceWindowDraw, NULL);
    }
    if (net_over == 1) {
        net_over = 2;
        net_window = 0;
        rumble_on = 0;
        if (current_task->step[0] == RaceInit) {
            TaskSetStep(RaceEnd, 0);        /* (there is nothing to be seen yet) */
        } else if (current_task->step[0] != RaceEnd) {
            screen_fades_white = 0;
            SongStop(20);
            TaskSetStep(NetRaceDarken, 0);
        }
    }
}

/*
 * WHAT IT DOES: Gives this machine its own settings back after a network race, and shuts its pause menu.
 */
static void OwnSettings(void) {
    MachinePauseShut();
    net_race = 0;
    net_window = 0;
    course_boxes_off = own_boxes_off;
    course_coins_off = own_coins_off;
    rumble_pads = own_rumble_pads;
}

/*
 * WHAT IT DOES: Leaves a game over the network at once, wherever it is (ReturnToTitle).
 * Entry: nothing. Exit: nothing.
 */
void NetRaceDrop(void) {
    if (MachineNetState() != NET_OFF) {
        MachineNetLeave();
    }
    if (net_race != 0) {
        OwnSettings();
    }
}

/*
 * WHAT IT DOES: Ends a network race once its memory is free (RaceEnd).
 * HOW: The host counts who won.
 * Entry: nothing. Exit: nothing.
 */
void NetRaceEnd(void) {
    s32 winner = -1;
    s32 i;

    if (net_over == 0) {
        for (i = 0; i < player_count; i++) {
            if (riders[i].place == 0 && !PlayerIsGone(i)) {
                winner = i;
            }
        }
    }
    MachineNetRaceEnd(winner);
    OwnSettings();
    TaskClearStep(1);
    TaskSetStep(NetFlowAfterRace, 0);
}
