/* What a game over the network goes through: the screen that opens or finds one, the lobby, the
 * host's choice of a course, and the race, after which all are in the lobby again. */
#include "sbk2.h"
#include "net_race.h"

enum { GAME = 0x53424B32, VERSION = 2, PORT = 45682 };  /* "SBK2"; one more whenever a race would no longer come out the same */
enum { SETTLE_STEPS = 10 };     /* steps in which what the lobby had loaded is given back */
enum { SONG_MENU = 2, LAPS_USUAL = 3 };

typedef struct NetFlow {
    NetChoice choice;           /* the host's */
    s32 steps;
} NetFlow;

extern u16 frame_counter;

static NetFlow *flow;           /* the memory of the scene here */

/* whom a player gets who has not chosen yet, if he is free: as in a game on one machine, then the others */
static const u8 riders_offered[NET_RIDERS] = { 0, 2, 5, 1, 4, 3, 6, 7, 8 };

/*
 * WHAT IT DOES: Tells whether a rider is another player's.
 * Entry: the players there, the rider, the place it is asked for. Exit: 1 or 0.
 */
static s32 RiderTaken(u8 there, s32 rider, s32 place) {
    s32 i;

    for (i = 0; i < NET_PLACES; i++) {
        if (i != place && (there & flow->choice.seated) >> i & 1 && flow->choice.riders[i] == rider) {
            return 1;
        }
    }
    return 0;
}

/*
 * WHAT IT DOES: The host's part of the lobby: gives riders out and tells all what is chosen and who is ready.
 * HOW: One who comes gets the first free rider; one who wishes for another gets him if he is free. Runs in each step the
 *   game is no race, also while the host chooses a course.
 * Entry: 1 while he does. Exit: nothing.
 */
static void HostKeep(s32 choosing) {
    NetView net;
    NetWish wish;
    s32 i;
    s32 k;

    NetLook(&net);
    if (!TickWhole() || net.phase != NET_IN || net.me != 0) {
        return;
    }
    for (i = 0; i < NET_PLACES; i++) {
        if (!(net.there >> i & 1)) {
            flow->choice.seated &= ~(1 << i);
            flow->choice.ready &= ~(1 << i);
            flow->choice.wins[i] = 0;
            continue;
        }
        if (!(flow->choice.seated >> i & 1)) {
            for (k = 0; RiderTaken(net.there, riders_offered[k], i); k++) {
            }
            flow->choice.riders[i] = riders_offered[k];
            flow->choice.boards[i] = 0;
            flow->choice.wins[i] = 0;
            flow->choice.seated |= 1 << i;
        }
        memcpy(&wish, net.block[i], sizeof(wish));
        if (wish.told && wish.rider < NET_RIDERS && !RiderTaken(net.there, wish.rider, i)) {
            flow->choice.riders[i] = wish.rider;
        }
        if (wish.told && wish.board < NET_BOARDS) {
            flow->choice.boards[i] = wish.board;
        }
        /* (not before he has what he wished for) */
        if (wish.told && wish.ready && wish.round == (u8)net.round && flow->choice.riders[i] == wish.rider) {
            flow->choice.ready |= 1 << i;
        } else {
            flow->choice.ready &= ~(1 << i);
        }
    }
    flow->choice.choosing = choosing;
    NetSetupSet(&flow->choice, sizeof(flow->choice));
}

/*
 * WHAT IT DOES: Has the host begin the race.
 * HOW: The random numbers start where the count of the steps happens to be.
 * Entry: nothing. Exit: 0 when not all are ready.
 */
s32 NetFlowBegin(void) {
    NetView net;

    NetLook(&net);
    if (!LobbyMayStart(net.there, net.back, flow->choice.ready)) {
        return 0;
    }
    flow->choice.seeds[0] = frame_counter;
    flow->choice.seeds[1] = frame_counter >> 3;
    flow->choice.choosing = 0;
    NetSetupSet(&flow->choice, sizeof(flow->choice));
    return NetStart(net.there);
}

/*
 * WHAT IT DOES: Starts the game over the network.
 * HOW: No saved game is asked for, so every course and every board may be chosen; the title makes a new one again when it comes back.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowInit(void) {
    s32 i;

    flow = SceneGetMemory(sizeof(NetFlow));
    memset(flow, 0, sizeof(NetFlow));
    for (i = 0; i < NET_COURSES; i++) {
        saved_game->battle_courses[i] = 1;
    }
    for (i = 0; i < NET_BOARDS; i++) {
        saved_game->boards[i] = NetBoardDesign(i) + 1;
    }
    flow->choice.laps = session->choose_laps != 0 ? session->chosen_laps : LAPS_USUAL;
    flow->choice.no_coins = session->no_coins;
    flow->choice.no_shops = session->no_shops;
    NetSetUp(GAME, VERSION * 0x100 + MachineTickRate(), PORT);
    SceneRunStep(NetFlowMenu);
}

/*
 * WHAT IT DOES: Shows the screen that opens a game or finds one.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowMenu(void) {
    SongPlay(SONG_MENU);
    SceneStartChild(NetMenuInit, 100);
    SceneSetStep(NetFlowMenuDone);
}

/*
 * WHAT IT DOES: Goes on to the lobby, or back to the title.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowMenuDone(void) {
    s32 result;

    result = SceneTakeResult();
    if (result == NET_WENT_ON) {
        flow->choice.seated = 0;
        HostKeep(0);
        SceneSetStep(NetFlowLobby);
    } else if (result == NET_WENT_BACK) {
        NetLeave();
        SongFadeOut(10);
        SceneEnd(NetFlowLeave);
    }
}

/*
 * WHAT IT DOES: Shows the lobby.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowLobby(void) {
    SongPlay(SONG_MENU);
    SceneStartChild(NetLobbyInit, 100);
    SceneSetStep(NetFlowLobbyDone);
}

/*
 * WHAT IT DOES: Goes on to the race, the choice of a course or that of a board, or back to the first screen, which says why.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowLobbyDone(void) {
    NetView net;
    s32 result;

    HostKeep(0);
    result = SceneTakeResult();
    if (result == NET_TO_RACE) {
        SceneSetStep(NetFlowRaceEnter);
    } else if (result == NET_TO_COURSES) {
        SceneSetStep(NetFlowCourse);
    } else if (result == NET_TO_BOARDS) {
        SceneSetStep(NetFlowBoard);
    } else if (result == NET_WENT_BACK) {
        NetLook(&net);
        if (net.phase == NET_OFF) {
            NetMenuSay(net.why);
        }
        NetLeave();
        SceneSetStep(NetFlowMenu);
    }
}

/*
 * WHAT IT DOES: Has the host choose a course, on the screen of the game for several players.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowCourse(void) {
    session->mode = PLAY_BATTLE;
    session->players = 1;
    session->course = flow->choice.course;
    session->laps = flow->choice.laps;
    SceneStartChild(CourseSelectOpenList, 100);
    SceneSetStep(NetFlowCourseDone);
}

/*
 * WHAT IT DOES: Takes the course over and goes back to the lobby.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowCourseDone(void) {
    s32 result;

    HostKeep(1);
    result = SceneTakeResult();
    if (result == NET_WENT_ON) {
        flow->choice.course = session->course;
        flow->choice.laps = session->laps;
    }
    if (result != 0) {
        SceneSetStep(NetFlowLobby);
    }
}

/*
 * WHAT IT DOES: Has this machine's player choose a board, on the game's own screen for one player.
 * HOW: He is not ready meanwhile, which the lobby has told the others, so no race begins.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowBoard(void) {
    NetView net;
    NetWish wish;

    NetLook(&net);
    memcpy(&wish, net.block[net.me], sizeof(wish));
    session->mode = PLAY_BATTLE;
    session->players = 1;
    session->riders[0] = wish.rider;
    session->colors[0] = 0;
    session->boards[0] = wish.board;
    session->board_levels[0] = NetBoardDesign(wish.board);
    SceneStartChild(BoardSelectInit, 100);
    SceneSetStep(NetFlowBoardDone);
}

/*
 * WHAT IT DOES: Tells the others the board he took and goes back to the lobby.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowBoardDone(void) {
    NetView net;
    NetWish wish;
    s32 result;

    HostKeep(0);
    result = SceneTakeResult();
    if (result == NET_WENT_ON) {
        NetLook(&net);
        memcpy(&wish, net.block[net.me], sizeof(wish));
        wish.board = session->boards[0];
        NetBlockSet(&wish, sizeof(wish));
    }
    if (result != 0) {
        SceneSetStep(NetFlowLobby);
    }
}

/*
 * WHAT IT DOES: Goes into step with the other machines.
 * HOW: In the first tick of a step, so that it is the same one everywhere.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowRaceEnter(void) {
    NetView net;

    if (!TickWhole()) {
        return;
    }
    NetLook(&net);
    if (!net.called) {
        SceneSetStep(NetFlowRaceOver);
        return;
    }
    NetRaceEnter(&net);
    flow->steps = 0;
    SceneSetStep(NetFlowRaceSettle);
}

/*
 * WHAT IT DOES: Lets some steps pass before the race is loaded.
 * HOW: Then nothing is left of the lobby, which was not the same everywhere: a file that is still there would load faster.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowRaceSettle(void) {
    if (TickWhole() && ++flow->steps >= SETTLE_STEPS) {
        SceneStartChild(RaceSceneInit, 100);
        SceneSetStep(NetFlowRaceDone);
    }
}

/*
 * WHAT IT DOES: Leaves the step of the others when the race has ended.
 * HOW: The host keeps who has won how often.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowRaceDone(void) {
    if (SceneTakeResult() == 0) {
        return;
    }
    NetRaceWins(flow->choice.wins);
    NetRaceExit();
    SceneSetStep(NetFlowRaceOver);
}

/*
 * WHAT IT DOES: Goes back to the lobby, or to the first screen when the game is no more.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowRaceOver(void) {
    NetView net;

    ViewFade(NULL, 0, 0);
    NetLook(&net);
    if (net.phase == NET_IN) {
        SceneSetStep(NetFlowLobby);
    } else {
        NetMenuSay(net.why);
        NetLeave();
        SceneSetStep(NetFlowMenu);
    }
}

/*
 * WHAT IT DOES: Leaves the game over the network.
 * HOW: Starts the title again as a scene of its own.
 * Entry: nothing. Exit: nothing.
 */
void NetFlowLeave(void) {
    SceneStart(FrontFlowFromTitle, 200);
}
