/* The lobby of the network game: who is in it, each with a place from 1P to 4P, who he rides as, and
 * the course. Everybody chooses his rider from the row of heads, nobody one that is taken; the
 * host chooses the course and starts the race, and anybody may leave.
 *
 * What is shown is what the host has told (NetChoice): he gives out the riders, so that two who
 * want the same one at once do not both get it. */
#include "sbk2.h"
#include "menu.h"
#include "net_race.h"

enum { VIEW = 8, VIEW_BACK = 7 };
enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000, BUTTON_START = 0x1000, BUTTON_R = 0x10 };
#define PRESS_UP 0x10800        /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define PRESS_RIGHT 0x40100
#define PRESS_LEFT 0x80200
enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

enum { LOBBY_OPEN, LOBBY_ASKS, LOBBY_LEAVES };
enum { ROW_RIDERS, ROW_BUTTONS };
enum { TURN_COURSE, TURN_START, TURN_LEAVE, TURNS };    /* the buttons; a guest has the last alone */
enum { PLAYERS_LEAST = 2 };     /* a race needs somebody to race against */
enum { WISH_WAITS = 45 };       /* steps until a rider the host has not given us is given up */

/* the places, from the middle of the screen */
enum { TITLE_Y = -110 };
enum { CARD_X = -150, CARD_Y = -88, CARD_WIDE = 146, CARD_HIGH = 42, CARD_STEP_X = 154, CARD_STEP_Y = 47 };
enum { HEAD_STEP = 33, HEADS_Y = 26, HEADS_X = -HEAD_STEP * (NET_RIDERS - 1) / 2, CELL = 30, HEAD_TWICE = 0x200 };
enum { COURSE_Y = 62, COURSE_WIDE = 208, COURSE_HIGH = 24 };
enum { BUTTONS_Y = 94, BUTTON_WIDE = 48, BUTTON_STEP = 64, BUTTON_HIGH = 16, AROUND = 5 };
enum { ASK_Y = 2 };
enum { ASK_YES, ASK_NO, ASKS };  /* the answers to whether to leave */
/* pictures of FILE_WINDOW_MARKS */
enum { MARK_LARGE = 0, MARK_SMALL = 8 };

typedef struct NetLobby {
    View back;
    View view;
    const SpriteSheet *marks;       /* 1P to 4P */
    const SpriteSheet *boxes;
    const SpriteSheet *letters;
    const SpriteSheet *courses;     /* their names */
    const SpriteSheet *heads[NET_RIDERS];
    NetView net;                    /* as it is in this step */
    NetChoice choice;
    s32 state;
    s32 row;
    s32 turn;                       /* the button under the cursor */
    s32 answer;                     /* the one under the cursor when it asks */
    s32 clock;
    s32 wish;                       /* the rider the cursor is on, -1: not known yet */
    s32 wish_age;                   /* steps since it was moved */
    s32 result;
} NetLobby;

extern s32 pads_pressed[];
extern u16 rider_taken_sounds[];
extern u8 place_of_rider[];
extern u16 course_picture_frames[16];

static const char *const rider_names[NET_RIDERS] = {
    "Slash", "Nancy", "Jam", "Linda", "Tommy", "Wendy", "Damien", "Penguin", "Mr.Dog"
};
/* the colours of the places, as their marks have them, and the same darker */
static const u32 place_colours[NET_PLACES] = { 0x0083FF, 0xFF52B4, 0x008300, 0x9C52DE };
static const u32 place_darks[NET_PLACES] = { 0x002A62, 0x5A1840, 0x003000, 0x331A55 };

/*
 * WHAT IT DOES: Tells whether this machine is the host.
 */
static s32 LobbyHosts(const NetLobby *lobby) {
    return lobby->net.me == 0;
}

/*
 * WHAT IT DOES: Tells whose a rider is.
 * Entry: the lobby, the rider. Exit: the place, -1 when he is free.
 */
static s32 RiderHolder(const NetLobby *lobby, s32 rider) {
    s32 i;

    for (i = 0; i < NET_PLACES; i++) {
        if ((lobby->net.there >> i & 1) && (lobby->choice.seated >> i & 1) && lobby->choice.riders[i] == rider) {
            return i;
        }
    }
    return -1;
}

/*
 * WHAT IT DOES: Counts the players in the lobby.
 */
static s32 PlayersThere(const NetLobby *lobby) {
    s32 count;
    s32 i;

    count = 0;
    for (i = 0; i < NET_PLACES; i++) {
        count += lobby->net.there >> i & 1;
    }
    return count;
}

/*
 * WHAT IT DOES: Leaves the lobby's screen.
 * Entry: its memory, what the scene before is told. Exit: nothing.
 */
static void LobbyGo(NetLobby *lobby, s32 result) {
    lobby->result = result;
    lobby->state = LOBBY_LEAVES;
    ViewFade(NULL, 0xFF, result == NET_TO_RACE ? 14 : 8);
    if (result != NET_TO_COURSES) {
        SongFadeOut(10);
    }
    SceneSetStep(NetLobbyClose);
}

/*
 * WHAT IT DOES: Opens the lobby.
 * HOW: The background is that of the screen on which boards are chosen.
 * Entry: nothing. Exit: nothing.
 */
void NetLobbyInit(void) {
    NetLobby *lobby;
    s32 i;

    lobby = SceneGetMemory(sizeof(NetLobby));
    memset(lobby, 0, sizeof(NetLobby));
    OverlayEnter(OVERLAY_RIDER_CHOICE);
    SceneMakeTasks(4, 0, 0, 0, 0, 0, 0, 0);
    lobby->wish = -1;
    ViewFade(NULL, 0xFF, 0);
    MenuViewFullScreen(&lobby->back, VIEW_BACK, 1, 1);
    MenuViewFullScreen(&lobby->view, VIEW, 10, 1);
    lobby->marks = LoadPacked(FILE_WINDOW_MARKS);
    lobby->boxes = LoadPacked(FILE_OPTIONS_SHEET);
    lobby->letters = LettersLoad(1);
    lobby->courses = LoadPacked(FILE_COURSE_PICTURES);
    for (i = 0; i < NET_RIDERS; i++) {
        lobby->heads[i] = TaskFileLoad(i);
    }
    TaskStart(ChoiceBackgroundInit, 0, 0, 0x5A);
    SceneSetStep(NetLobbyComeUp);
}

/*
 * WHAT IT DOES: Lets the lobby come up when its pictures are there.
 * Entry: nothing. Exit: nothing.
 */
void NetLobbyComeUp(void) {
    NetLobby *lobby;

    lobby = SceneMemory();
    if (TickWhole()) {
        lobby->clock++;
        if (lobby->clock >= 4 && RomLoadsLeft() == 0) {
            ViewFade(NULL, 0, 10);
            SceneRunStep(NetLobbyRun);
        }
    }
}

/*
 * WHAT IT DOES: Says what is being waited for.
 */
static const char *LobbyTitle(const NetLobby *lobby) {
    if (lobby->net.racing != 0) {
        return "A race is on";
    }
    if (lobby->net.back != lobby->net.there) {
        return "Waiting for the others";
    }
    if (PlayersThere(lobby) < PLAYERS_LEAST) {
        return "Waiting for players";
    }
    if (LobbyHosts(lobby)) {
        return "Ready to race!";
    }
    return lobby->choice.choosing ? "The host picks a course" : "Waiting for the host";
}

/*
 * WHAT IT DOES: Draws a player's card: his mark, his rider's head and name, his machine's name and how often he has won.
 * HOW: Its edge has the colour of his place, and that of our own glows. A free place is dark.
 */
static void CardDraw(const NetLobby *lobby, s32 place) {
    char text[16];
    s32 rider;
    s32 there;
    s32 x;
    s32 y;
    u32 edge;
    u8 bright;

    x = CARD_X + (place & 1) * CARD_STEP_X;
    y = CARD_Y + (place >> 1) * CARD_STEP_Y;
    there = lobby->net.there >> place & 1;
    edge = there ? place_colours[place] : place_darks[place];
    if (there && place == lobby->net.me && (lobby->clock & 16)) {
        edge = 0xFFFFFF;
    }
    bright = there ? 0xFF : 0x60;
    PanelFill(x, y, CARD_WIDE, CARD_HIGH, edge, VIEW, 0);
    PanelFill(x + 2, y + 2, CARD_WIDE - 4, CARD_HIGH - 4, there ? place_darks[place] : 0x101828, VIEW, 1);
    PanelPicture(lobby->marks, MARK_LARGE + place, x + 5, y + 5, 0, bright, VIEW, 2);
    if (!there) {
        PanelWriteSmall("OPEN", x + 76, y + 17, 8, 0, VIEW, 2);
        return;
    }
    if (lobby->choice.seated >> place & 1) {
        rider = lobby->choice.riders[place];
        PanelPictureSized(lobby->heads[rider], 0, x + 56, y + 21, HEAD_TWICE, 0xFF, VIEW, 2);
        PanelWrite(lobby->letters, rider_names[rider], x + 76, y + 4, 68, 0, 5, VIEW, 2);
        if (lobby->choice.wins[place] != 0) {
            sprintf(text, "WINS %d", lobby->choice.wins[place]);
            PanelWriteSmall(text, x + 76, y + 31, 8, 2, VIEW, 2);
        }
    }
    PanelWriteSmall(lobby->net.name[place], x + 76, y + 21, 8, 0, VIEW, 2);
}

/*
 * WHAT IT DOES: Puts our cursor on a rider and wishes for him.
 */
static void WishPut(NetLobby *lobby, s32 rider) {
    if (rider != lobby->wish) {
        lobby->wish = rider;
        lobby->wish_age = 0;
        ChannelPlayFullLowEcho(rider_taken_sounds[place_of_rider[rider]], 8);
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    }
}

/*
 * WHAT IT DOES: Draws the row of heads to choose from.
 * HOW: One that is taken has the colour and the mark of who has him; the others can be tapped. Ours glows under the cursor.
 */
static void HeadsDraw(NetLobby *lobby) {
    s32 holder;
    s32 rider;
    s32 at;
    s32 x;
    u32 edge;

    for (at = 0; at < NET_RIDERS; at++) {
        rider = at;
        x = HEADS_X + at * HEAD_STEP;
        holder = RiderHolder(lobby, rider);
        edge = holder >= 0 ? place_colours[holder] : 0x204060;
        if (rider == lobby->wish && lobby->row == ROW_RIDERS && lobby->state == LOBBY_OPEN && (lobby->clock & 8)) {
            edge = 0xFFFFFF;
        }
        PanelFill(x - CELL / 2, HEADS_Y - CELL / 2, CELL, CELL, edge, VIEW, 0);
        PanelFill(x - CELL / 2 + 2, HEADS_Y - CELL / 2 + 2, CELL - 4, CELL - 4, holder >= 0 ? place_darks[holder] : 0x5C9CE0, VIEW, 1);
        PanelPictureSized(lobby->heads[rider], 0, x, HEADS_Y, HEAD_TWICE * 7 / 8, holder >= 0 && holder != lobby->net.me ? 0x70 : 0xFF, VIEW, 2);
        if (holder >= 0) {
            PanelPicture(lobby->marks, MARK_SMALL + holder, x - 8, HEADS_Y + 10, 0, 0xFF, VIEW, 3);
        }
        if (lobby->state == LOBBY_OPEN && lobby->row == ROW_RIDERS && (holder < 0 || holder == lobby->net.me)) {
            if (TapColumn(VIEW, x - HEAD_STEP / 2, HEADS_Y - 18, HEAD_STEP, 40, at, lobby->wish, 0)) {
                WishPut(lobby, rider);
            }
        }
    }
}

/*
 * WHAT IT DOES: Draws the course's name on the blue of its sign.
 */
static void CourseDraw(const NetLobby *lobby) {
    char text[16];
    s32 frame;
    s32 x;

    x = -COURSE_WIDE / 2;
    PanelFill(x - 6, COURSE_Y - 4, COURSE_WIDE + 12, COURSE_HIGH + 6, 0x7B5A20, VIEW, 0);
    PanelFill(x - 3, COURSE_Y - 1, COURSE_WIDE + 6, COURSE_HIGH, 0x0083FF, VIEW, 1);
    frame = course_picture_frames[lobby->choice.course];
    PanelPicture(lobby->courses, frame, x, COURSE_Y - 1, 0, 0xFF, VIEW, 2);
    PanelPicture(lobby->courses, frame + 1, x, COURSE_Y + 15, 0, 0xFF, VIEW, 2);
    sprintf(text, "%d", lobby->choice.laps);
    PanelWriteSmall("LAPS", x + COURSE_WIDE + 10, COURSE_Y, 4, 2, VIEW, 2);
    PanelWriteSmall(text, x + COURSE_WIDE + 22, COURSE_Y + 11, 2, 0, VIEW, 2);
    if (LobbyHosts(lobby) && lobby->state == LOBBY_OPEN) {
        TapButton(VIEW, x - 6, COURSE_Y - 6, COURSE_WIDE + 12, COURSE_HIGH + 8, BUTTON_R);
    }
}

/*
 * WHAT IT DOES: Draws the buttons: the course, the start and the way out for the host, the last alone for a guest.
 * HOW: A finger presses what the pad has for each: R, START and B.
 */
static void ButtonsDraw(const NetLobby *lobby) {
    static const char *const words[TURNS] = { "Track", "Start", "Leave" };
    static const u16 presses[TURNS] = { BUTTON_R, BUTTON_START, BUTTON_B };
    s32 first;
    s32 i;
    s32 x;
    u8 glow;
    u8 palette;

    first = LobbyHosts(lobby) ? TURN_COURSE : TURN_LEAVE;
    for (i = first; i < TURNS; i++) {
        x = first == TURN_LEAVE ? -BUTTON_WIDE / 2 : (i - 1) * BUTTON_STEP - BUTTON_WIDE / 2;
        glow = lobby->state == LOBBY_OPEN && lobby->row == ROW_BUTTONS && i == lobby->turn ? PanelGlow(lobby->clock) : 0;
        palette = i == TURN_START && !LobbyMayStart(lobby->net.there, lobby->net.back, lobby->choice.seated) ? 3 : 4;
        PanelBox(lobby->boxes, lobby->letters, 1, x, BUTTONS_Y, palette, words[i], glow, VIEW, 1);
        if (lobby->state == LOBBY_OPEN) {
            TapButton(VIEW, x - AROUND, BUTTONS_Y - AROUND, BUTTON_WIDE + 2 * AROUND, BUTTON_HIGH + 2 * AROUND, presses[i]);
        }
    }
}

/*
 * WHAT IT DOES: Draws the question whether to leave.
 */
static void AskDraw(NetLobby *lobby) {
    static const char *const words[ASKS] = { "Yes", "No" };
    const char *ask;
    s32 i;
    s32 x;

    ask = LobbyHosts(lobby) ? "Close the game?" : "Leave the game?";
    PanelFill(-100, -48, 200, 84, 0xFFFFFF, VIEW, 4);
    PanelFill(-98, -46, 196, 80, 0x002A62, VIEW, 5);
    PanelWriteMiddle(lobby->letters, ask, 0, -40, 0, 5, VIEW, 6);
    for (i = 0; i < ASKS; i++) {
        x = i * 80 - 40 - BUTTON_WIDE / 2;
        if (TapColumn(VIEW, x - 12, ASK_Y - 10, BUTTON_WIDE + 24, BUTTON_HIGH + 20, i, lobby->answer, BUTTON_A)) {
            lobby->answer = i;
        }
        PanelBox(lobby->boxes, lobby->letters, 1, x, ASK_Y, 4, words[i], i == lobby->answer ? PanelGlow(lobby->clock) : 0, VIEW, 6);
    }
}

/*
 * WHAT IT DOES: Draws the lobby in a tick.
 */
static void LobbyDraw(NetLobby *lobby) {
    s32 i;

    MachineTouchScreen(TOUCH_MENU, lobby->state == LOBBY_LEAVES ? TOUCH_NO_BACK : 0);
    MachineKeysBack();
    PanelWriteMiddle(lobby->letters, LobbyTitle(lobby), 0, TITLE_Y, 0, 5, VIEW, 2);
    for (i = 0; i < NET_PLACES; i++) {
        CardDraw(lobby, i);
    }
    HeadsDraw(lobby);
    CourseDraw(lobby);
    ButtonsDraw(lobby);
    if (lobby->state == LOBBY_ASKS) {
        AskDraw(lobby);
    }
}

/*
 * WHAT IT DOES: Tells whether the host may start: two are there, each has a rider, and all are back from the last race.
 * Entry: who is there, who is back, whose rider is told: a bit for each place. Exit: 1 or 0.
 */
s32 LobbyMayStart(u8 there, u8 back, u8 seated) {
    return (there & (there - 1)) != 0 && back == there && (there & ~seated) == 0;
}

/*
 * WHAT IT DOES: Moves our cursor to the next rider nobody else has, and wishes for him.
 */
static void WishMove(NetLobby *lobby, s32 way) {
    s32 holder;
    s32 rider;

    if (lobby->wish < 0) {
        return;
    }
    rider = lobby->wish;
    do {
        rider = (rider + way + NET_RIDERS) % NET_RIDERS;
        holder = RiderHolder(lobby, rider);
    } while (holder >= 0 && holder != lobby->net.me);
    WishPut(lobby, rider);
}

/*
 * WHAT IT DOES: Tells the others whom we would like to be.
 * HOW: At first what the host gave us. When he has given somebody else the one we wished for we stay who we are.
 */
static void WishTell(NetLobby *lobby) {
    NetWish wish;
    s32 mine;

    if (!(lobby->choice.seated >> lobby->net.me & 1)) {
        return;
    }
    mine = lobby->choice.riders[lobby->net.me];
    lobby->wish_age++;
    if (lobby->wish < 0 || (lobby->wish != mine && lobby->wish_age > WISH_WAITS)) {
        lobby->wish = mine;
    }
    wish.told = 1;
    wish.rider = lobby->wish;
    NetBlockSet(&wish, sizeof(wish));
}

/*
 * WHAT IT DOES: Does what a button of the lobby says.
 * HOW: One who is alone leaves at once; else it asks first.
 */
static void TurnTake(NetLobby *lobby, s32 turn) {
    switch (turn) {
    case TURN_COURSE:
        ChannelPlayFullLowEcho(SOUND_ACCEPT, 0);
        LobbyGo(lobby, NET_TO_COURSES);
        break;
    case TURN_START:
        if (LobbyMayStart(lobby->net.there, lobby->net.back, lobby->choice.seated) && NetFlowBegin()) {
            ChannelPlayFullLowEcho(SOUND_DECIDE, 0);
        } else {
            SoundOnceFullLowEcho(SOUND_BACK);
        }
        break;
    case TURN_LEAVE:
        SoundOnceFullLowEcho(SOUND_BACK);
        if (PlayersThere(lobby) < 2) {
            LobbyGo(lobby, NET_WENT_BACK);
        } else {
            lobby->state = LOBBY_ASKS;
            lobby->answer = ASK_YES;
        }
        break;
    }
}

/*
 * WHAT IT DOES: Goes by the pad for a step.
 * HOW: Up and down lead from the heads to the buttons and back; a finger does not need that, so there the cursor stays
 *   on the heads. START, R and B are the buttons themselves; but on the buttons START takes the one under the cursor.
 */
static void LobbyPress(NetLobby *lobby) {
    s32 pressed;
    s32 first;

    pressed = pads_pressed[0];
    if (lobby->state == LOBBY_ASKS) {
        if (pressed & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            lobby->state = LOBBY_OPEN;
        } else if (pressed & (BUTTON_A | BUTTON_START)) {
            ChannelPlayFullLowEcho(SOUND_ACCEPT, 0);
            if (lobby->answer == ASK_YES) {
                LobbyGo(lobby, NET_WENT_BACK);
            } else {
                lobby->state = LOBBY_OPEN;
            }
        } else if (pressed & (lobby->answer == ASK_YES ? PRESS_RIGHT : PRESS_LEFT)) {
            lobby->answer = !lobby->answer;
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
        }
        return;
    }
    first = LobbyHosts(lobby) ? TURN_COURSE : TURN_LEAVE;
    if (lobby->turn < first) {
        lobby->turn = first;
    }
    if (MachineTouchShown()) {
        lobby->row = ROW_RIDERS;
    }
    if (pressed & BUTTON_B) {
        TurnTake(lobby, TURN_LEAVE);
    } else if (lobby->row == ROW_BUTTONS && (pressed & (BUTTON_A | BUTTON_START))) {
        TurnTake(lobby, lobby->turn);
    } else if (LobbyHosts(lobby) && (pressed & BUTTON_START)) {
        TurnTake(lobby, TURN_START);
    } else if (LobbyHosts(lobby) && (pressed & BUTTON_R)) {
        TurnTake(lobby, TURN_COURSE);
    } else if ((pressed & (PRESS_UP | PRESS_DOWN)) && !MachineTouchShown()) {
        lobby->row = lobby->row == ROW_RIDERS ? ROW_BUTTONS : ROW_RIDERS;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    } else if (lobby->row == ROW_RIDERS && (pressed & (PRESS_LEFT | PRESS_RIGHT))) {
        WishMove(lobby, pressed & PRESS_RIGHT ? 1 : -1);
    } else if (lobby->row == ROW_BUTTONS && (pressed & PRESS_RIGHT) && lobby->turn < TURN_LEAVE) {
        lobby->turn++;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    } else if (lobby->row == ROW_BUTTONS && (pressed & PRESS_LEFT) && lobby->turn > first) {
        lobby->turn--;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    }
}

/*
 * WHAT IT DOES: Runs the lobby.
 * HOW: The network goes before the pad: a race that has begun is gone to, a game that is no more is left.
 * Entry: nothing. Exit: nothing.
 */
void NetLobbyRun(void) {
    NetLobby *lobby;
    NetView net;

    lobby = SceneMemory();
    if (TickWhole()) {
        lobby->clock++;
        NetLook(&net);
        if (net.phase != NET_IN) {
            LobbyGo(lobby, NET_WENT_BACK);
        } else {
            lobby->net = net;
            memcpy(&lobby->choice, net.setup, sizeof(NetChoice));
            if (net.called) {
                LobbyGo(lobby, NET_TO_RACE);
            } else {
                WishTell(lobby);
                LobbyPress(lobby);
            }
        }
    }
    LobbyDraw(lobby);
}

/*
 * WHAT IT DOES: Closes the lobby's screen once it is dark.
 * Entry: nothing. Exit: nothing.
 */
void NetLobbyClose(void) {
    NetLobby *lobby;
    s32 i;

    lobby = SceneMemory();
    if (!TickWhole() || ViewFadeLeft(NULL) != 0) {
        LobbyDraw(lobby);
        return;
    }
    ViewRemove(&lobby->view);
    ViewRemove(&lobby->back);
    lobby->marks = BlockFree(lobby->marks);
    lobby->boxes = BlockFree(lobby->boxes);
    lobby->letters = BlockFree(lobby->letters);
    lobby->courses = BlockFree(lobby->courses);
    for (i = 0; i < NET_RIDERS; i++) {
        lobby->heads[i] = BlockFree(lobby->heads[i]);
    }
    if (lobby->result == NET_TO_RACE) {
        SceneEnd(NetLobbyTellRace);
    } else if (lobby->result == NET_TO_COURSES) {
        SceneEnd(NetLobbyTellCourses);
    } else {
        SceneEnd(NetLobbyTellBack);
    }
}

/*
 * WHAT IT DOES: Tells the scene before that the race has been called.
 */
void NetLobbyTellRace(void) {
    SceneSetResult(NET_TO_RACE);
}

/*
 * WHAT IT DOES: Tells the scene before that the host wants to choose a course.
 */
void NetLobbyTellCourses(void) {
    SceneSetResult(NET_TO_COURSES);
}

/*
 * WHAT IT DOES: Tells the scene before that the game was left, by us or by itself.
 */
void NetLobbyTellBack(void) {
    SceneSetResult(NET_WENT_BACK);
}
