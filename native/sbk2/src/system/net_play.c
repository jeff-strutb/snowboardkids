/* A race over the network, from the game's side (platform/net/net.h is the other).
 *
 * All machines run the whole race, and it comes out the same everywhere because all of it is
 * whole numbers and all start it from the same state and press the same. So this file does three
 * things: it brings what a race hangs on to the same state (NetRaceEnter), it gives the main
 * loop a tick only when the four pads of that tick are there (NetTickReady), and it has the
 * machines compare a sum of the race now and then (NetTickDone).
 *
 * The players of a race are numbered without gaps, as the game has them; a place in the lobby
 * may be free. What belongs to who sits at this machine (what is drawn and heard, the motor,
 * the touch screen) asks NetMe. */
#include "sbk2.h"
#include "net_race.h"

enum { BUTTON_A = 0x8000, BUTTON_START = 0x1000, CROSS_UP = 0x800, CROSS_DOWN = 0x400, STICK_FAR = 40 };
enum { PAUSE_SHUT = -1, PAUSE_GOES_ON = 0, PAUSE_QUITS = 1 };
enum { PADS = 4, WAIT_MS = 13, CHECK_EVERY = 32 };

extern u16 frame_counter;
extern s32 random_place;
extern s32 random_place_second;
extern u8 pads_connected;
extern u8 pads_present;
extern u8 rumble_present;

static struct {
    s32 on;                 /* the ticks go by the network */
    s32 broken;             /* the race cannot go on: the ticks are our own again, all pads at rest */
    s32 players;
    s32 me;                 /* the player at this machine */
    u8 places[PADS];        /* each player's place in the lobby */
    u8 gone;                /* players who have left, a bit each */
    u8 seeds[2];
    u32 tick;               /* the next to be played */
    u32 put;                /* our pad is put in for so many */
    OSContPad pads[PADS];   /* the tick's pads, by player */
    s32 menu;               /* the line of the pause window under this player's cursor, -1: it is shut */
    u16 held;               /* what he held in the tick before */
    u8 pads_were;           /* pads_present and rumble_present from before */
    u8 rumble_was;
} net;

/*
 * WHAT IT DOES: Tells whether a race over the network is on.
 */
s32 NetRaceOn(void) {
    return net.on;
}

/*
 * WHAT IT DOES: Tells which player sits at this machine: the first one when there is no network.
 */
s32 NetMe(void) {
    return net.on ? net.me : 0;
}

/*
 * WHAT IT DOES: Tells whether a player has left the race.
 */
s32 NetPlayerGone(s32 player) {
    return (net.gone >> player) & 1;
}

/*
 * WHAT IT DOES: Tells whether the race cannot go on.
 */
s32 NetRaceBroken(void) {
    return net.broken;
}

/*
 * WHAT IT DOES: Tells which design a board has in the game over the network: the one it is sold with.
 * HOW: Each of the three kinds has its own; the boards that stand alone have none.
 * Entry: the board. Exit: the design, from 0.
 */
u8 NetBoardDesign(u8 board) {
    return board < 9 ? board / 3 : 0;
}

/*
 * WHAT IT DOES: Goes into step with the others, for the race the host has begun.
 * HOW: Sets the session up as the host's lobby had it, and what a race goes by to the same state: the count of the
 *   steps, the pads and their history. The next tick is the first that goes by the network. It has to be called in the first
 *   tick of a step, so that all have the second one next.
 * Entry: the network's state, with this machine among those who race. Exit: nothing.
 */
void NetRaceEnter(const NetView *view) {
    NetChoice choice;
    NetPad rest;
    s32 delay;
    s32 i;

    memcpy(&choice, view->race_setup, sizeof(choice));
    SessionClear();
    session->mode = PLAY_BATTLE;
    session->course = choice.course;
    session->laps = choice.laps;
    session->no_coins = choice.no_coins;
    session->no_shops = choice.no_shops;
    net.players = 0;
    for (i = 0; i < NET_PLACES; i++) {
        if ((view->started >> i) & 1) {
            if (i == view->me) {
                net.me = net.players;
            }
            net.places[net.players] = i;
            session->riders[net.players] = choice.riders[i];
            session->colors[net.players] = 0;
            session->boards[net.players] = choice.boards[i];
            session->board_levels[net.players] = NetBoardDesign(choice.boards[i]);
            session->wins[net.players] = choice.wins[i];
            net.players++;
        }
    }
    session->players = net.players;
    net.seeds[0] = choice.seeds[0];
    net.seeds[1] = choice.seeds[1];
    net.gone = 0;
    net.tick = 0;
    net.broken = FALSE;
    net.on = TRUE;
    net.menu = PAUSE_SHUT;
    net.held = 0xFFFF;
    net.pads_were = pads_present;
    net.rumble_was = rumble_present;
    rumble_present = 1;
    memset(net.pads, 0, sizeof(net.pads));
    memset(&rest, 0, sizeof(rest));
    delay = NetDelay();
    for (i = 0; i < delay; i++) {
        NetPadPut(i, rest);
    }
    net.put = 0;
    PadsRest();
    pads_present = (1 << net.players) - 1;
    frame_counter = 0;
    NetRaceSeed();
}

/*
 * WHAT IT DOES: Goes out of step again: the ticks are this machine's own.
 * Entry: nothing. Exit: nothing.
 */
void NetRaceExit(void) {
    if (!net.on) {
        return;
    }
    NetRaceOver();
    PauseMenuEnd();
    net.on = FALSE;
    net.broken = FALSE;
    net.gone = 0;
    RumbleStopAll();
    pads_present = net.pads_were;
    rumble_present = net.rumble_was;
    PadsRest();
}

/*
 * WHAT IT DOES: Sets the race's random numbers going, alike at all machines and not alike in every race.
 * Entry: nothing. Exit: nothing.
 */
void NetRaceSeed(void) {
    if (net.on) {
        random_place = (net.seeds[0] + net.tick) & 0xFF;
        random_place_second = (net.seeds[1] + net.tick) & 0xFF;
    }
}

/*
 * WHAT IT DOES: Gives each place in the lobby the races its player has won so far.
 * Entry: where they go, one for each place. Exit: nothing.
 */
void NetRaceWins(u8 *wins) {
    s32 i;

    for (i = 0; i < net.players; i++) {
        wins[net.places[i]] = session->wins[i];
    }
}

/*
 * WHAT IT DOES: Tells what the pause window of this player shows in a race over the network.
 * Entry: nothing. Exit: the line under the cursor, 0 to go on and 1 to quit; -1 while it is shut.
 */
s32 NetPauseLine(void) {
    return net.on && !net.broken ? net.menu : PAUSE_SHUT;
}

/*
 * WHAT IT DOES: Puts the cursor of this player's pause window on a line.
 * Entry: the line, while the window is open. Exit: nothing.
 */
void NetPauseLinePut(s32 line) {
    net.menu = line;
}

/*
 * WHAT IT DOES: Has the host quit the race over the network: everyone goes back to the lobby.
 * HOW: No machine gets another tick (NetTickReady), and each race's scene sees that it is broken off.
 * Entry: nothing. Exit: nothing.
 */
void NetRaceQuit(void) {
    if (net.on && !net.broken) {
        NetRaceStop();
    }
}

/*
 * WHAT IT DOES: Has this machine's player leave the network game in the middle of a race.
 * HOW: The race is broken off here alone. The others go on with his rider in the computer's hands.
 * Entry: nothing. Exit: nothing.
 */
void NetRaceLeave(void) {
    if (net.on && !net.broken) {
        NetLeave();
        net.broken = TRUE;
    }
}

/*
 * WHAT IT DOES: Runs the pause window of the player at this machine.
 * HOW: Only a scripted run has it: else START opens the pause menu (menu/pause_menu.c).
 *   The race does not stand still for it: START opens it here alone, and as long as it is open he presses nothing in the
 *   race. When he quits, his race ends here, and the others go on with his rider in the computer's hands.
 * Entry: his pad; what it holds is taken off. Exit: nothing.
 */
static void PauseRun(OSContPad *pad) {
    u16 held;
    u16 pressed;

    held = pad->button;
    if (pad->stick_y > STICK_FAR) {
        held |= CROSS_UP;
    } else if (pad->stick_y < -STICK_FAR) {
        held |= CROSS_DOWN;
    }
    pressed = held & ~net.held;
    net.held = held;
    if (net.menu == PAUSE_SHUT) {
        pad->button &= ~BUTTON_START;
        if ((pressed & BUTTON_START) && RaceGoes() && MachineControlsShown()) {
            PauseMenuAsk(0);
        } else if ((pressed & BUTTON_START) && RaceGoes()) {
            net.menu = PAUSE_GOES_ON;
            SoundOnceFullLowEcho(0x2B);
        }
    } else if (pressed & (CROSS_UP | CROSS_DOWN)) {
        net.menu = net.menu == PAUSE_GOES_ON ? PAUSE_QUITS : PAUSE_GOES_ON;
        SoundOnceFullLowEcho(0x2B);
    } else if (pressed & (BUTTON_START | BUTTON_A)) {
        if (net.menu == PAUSE_QUITS) {
            SoundOnceFullLowEcho(0x2E);
            NetRaceOver();
            net.broken = TRUE;
        }
        net.menu = PAUSE_SHUT;
    }
    if (net.menu != PAUSE_SHUT || net.broken) {
        memset(pad, 0, sizeof(*pad));
    }
}

/*
 * WHAT IT DOES: Gets the next tick's pads from the network.
 * HOW: Our own pad goes in for a tick some way ahead, once for each tick. When the others' are not there within a beat
 *   the tick is not played yet, and the next beat asks again; a machine that runs ahead of the others leaves a beat out. A
 *   race that cannot go on gets no more pads, and ends itself (RaceSceneRun).
 * Entry: nothing. Exit: not 0 when a tick is to be played now.
 */
s32 NetTickReady(void) {
    OSContPad own[PADS];
    NetPad pads[NET_PLACES];
    NetPad mine;
    NetView view;
    u8 there;
    s32 i;

    if (!net.on || net.broken) {
        return TRUE;
    }
    if (net.put == net.tick) {
        if (NetAhead()) {
            return FALSE;
        }
        MachinePadsRead(own);
        PauseRun(&own[0]);
        if (net.broken) {
            memset(net.pads, 0, sizeof(net.pads));
            return TRUE;
        }
        mine.buttons = own[0].button;
        mine.x = own[0].stick_x;
        mine.y = own[0].stick_y;
        NetPadPut(net.tick + NetDelay(), mine);
        net.put++;
    }
    if (!NetPadsTake(net.tick, pads, &there, WAIT_MS)) {
        NetLook(&view);
        if (view.phase != NET_IN || view.apart) {
            net.broken = TRUE;
            memset(net.pads, 0, sizeof(net.pads));
            return TRUE;
        }
        return FALSE;
    }
    for (i = 0; i < net.players; i++) {
        net.pads[i].button = pads[net.places[i]].buttons;
        net.pads[i].stick_x = pads[net.places[i]].x;
        net.pads[i].stick_y = pads[net.places[i]].y;
        if (!((there >> net.places[i]) & 1)) {
            net.gone |= 1 << i;
        }
    }
    net.tick++;
    return TRUE;
}

/*
 * WHAT IT DOES: Gives the pads of the tick NetTickReady has let go.
 * Entry: where they go. Exit: a bit for each player.
 */
u8 NetPadsRead(OSContPad pads[4]) {
    memcpy(pads, net.pads, sizeof(net.pads));
    return (1 << net.players) - 1;
}

/*
 * WHAT IT DOES: Has the race compared with the others' after a tick.
 * HOW: The sum goes out every 32nd tick; the host looks whether all have the same one (net.c).
 * Entry: nothing. Exit: nothing.
 */
void NetTickDone(void) {
    if (net.on && !net.broken && net.tick != 0 && net.tick % CHECK_EVERY == 0) {
        NetCheck(net.tick, RaceSum(random_place ^ random_place_second << 8 ^ (u32)frame_counter << 16));
    }
}
