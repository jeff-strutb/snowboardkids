/* The lobby of the network game: who is in it, each with a place from 1P to 4P, who he rides as and on
 * which board, and the course. There are four cards, one for each place. On his own everybody goes
 * through the riders nobody else has, takes a board on the game's own screen for that, and then says
 * that he is ready. The host chooses the course, on its own screen too, and starts the race once all are ready; anybody may leave.
 *
 * What is shown is what the host has told (NetChoice): he gives out the riders, so that two who
 * want the same one at once do not both get it. */
#include "sbk2.h"
#include "menu.h"
#include "net_race.h"

enum { VIEW = 8, VIEW_BACK = 7, VIEW_BOARDS = 0, VIEW_FRONT = 9 };     /* the last over the boards */
enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000, BUTTON_Z = 0x2000, BUTTON_START = 0x1000, BUTTON_R = 0x10 };
#define PRESS_UP 0x10800        /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define PRESS_RIGHT 0x40100
#define PRESS_LEFT 0x80200
enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

enum { LOBBY_OPEN, LOBBY_ASKS, LOBBY_LEAVES };
enum { ROW_RIDERS, ROW_BOARDS, ROW_BUTTONS };
enum { TURN_COURSE, TURN_READY, TURN_START, TURN_LEAVE, TURNS };    /* the buttons; a guest has the second and the last */
enum { PLAYERS_LEAST = 2 };     /* a race needs somebody to race against */
enum { WISH_WAITS = 45 };       /* steps until a rider the host has not given us is given up */

/* the places, from the middle of the screen */
enum { TITLE_Y = -110 };
enum { CARD_X = -154, CARD_Y = -95, CARD_WIDE = 152, CARD_HIGH = 77, CARD_STEP_X = 156, CARD_STEP_Y = 80 };
enum { HEAD_TWICE = 0x200 };
/* in a card: the box with the rider's head, that with his board, and the arrows at the sides of both */
enum { BOX_Y = 34, BOX_HIGH = 32, RIDER_X = 4, RIDER_WIDE = 58, BOARD_X = 65, BOARD_WIDE = 83, ARROW_IN = 7 };
enum { NAME_X = -150, NAME_Y = 67, LEVEL_X = 66, QUALITY_X = -6, QUALITY_STEP = 53 };
enum { COURSE_X = -150, COURSE_Y = 94, COURSE_WIDE = 104, COURSE_HIGH = 16 };                   /* its sign, half as large as on its screen */
enum { BUTTONS_Y = 94, BUTTON_WIDE = 48, BUTTON_HIGH = 16, AROUND = 4 };
enum { ASK_Y = 2 };
/* for fingers (LayFind): the smallest that is asked for, for the buttons are high enough for smaller ones, as on a tablet; a
 * button and the course's sign with their edges; the cards; how much wider a rider's box is, for its two halves */
enum { ONE = 256, GAP = 8, FINGER_LEAST = 20, OUTER = 2, OUTER_WIDTH = 52, OUTER_HEIGHT = 20, WIDER = 16, ASK_WIDTH = 200 };
enum { SIGN_WIDTH = COURSE_WIDE + 6, SIGN_HEIGHT = COURSE_HIGH + 4, SIGN_UPRIGHT = 98, SIGN_SIDE = 85, SIGN_SIZE = 320 };
enum { CARDS_WIDTH = 308, CARDS_BOTTOM = 62 };
enum { PIECE_ASK = TURNS };     /* the pieces of the menu before it are the buttons (MenuPieceBegin) */
enum { ASK_YES, ASK_NO, ASKS };  /* the answers to whether to leave */
/* pictures of FILE_WINDOW_MARKS */
enum { MARK_LARGE = 0, MARK_SMALL = 8 };
/* pictures of FILE_SHOP_LETTERS: two arrows, SPEED, TURN and JUMP, the stars for them, and the boards' names */
enum { ARROW_LEFT = 0, QUALITY_NAMES = 2, QUALITY_STARS = 12, NAME_KIND = 29, NAME_LEVEL = 36, NAME_LONE = 44, NAME_BOARD = 53 };
enum { LONE = 9, KIND_BOARDS = 3 };             /* the boards from here on stand alone; before them there are three of a kind */
/* the boards' lens is a long one from far off, so that all are seen alike */
#define LENS 12.0f
enum { BOARDS_FAR = 900, DOT = 0xC300, SPIN = 0x50, WHOLE_TURN = 0x2000 };

typedef struct NetLobby {
    View back;
    View view;
    const SpriteSheet *marks;       /* 1P to 4P */
    const SpriteSheet *boxes;
    const SpriteSheet *letters;
    const SpriteSheet *courses;     /* their names */
    const SpriteSheet *heads[NET_RIDERS];
    const SpriteSheet *names;       /* the boards' names and qualities */
    View models;
    View front;
    Model boards[NET_BOARDS];
    Model shown[NET_PLACES];        /* the board in each card, a copy: two may ride on the same */
    s8 shown_board[NET_PLACES];     /* which it is, -1: none */
    Xform lean;                     /* how a board leans */
    u16 spin;                       /* how far our own has turned */
    NetView net;                    /* as it is in this step */
    NetChoice choice;
    s32 state;
    s32 row;
    s32 turn;                       /* the button under the cursor */
    s32 answer;                     /* the one under the cursor when it asks */
    s32 clock;
    s32 wish;                       /* the rider the cursor is on, -1: not known yet */
    s32 wish_age;                   /* steps since it was moved */
    s32 board;                      /* our board, -1: not known yet */
    s32 ready;                      /* 1: we are */
    s32 result;
} NetLobby;

extern s32 pads_pressed[];
extern u16 rider_taken_sounds[];
extern u8 place_of_rider[];
extern u16 course_picture_frames[16];
extern u16 special_board_name_widths[];
extern u16 special_board_name_shifts[];

static const char *const rider_names[NET_RIDERS] = {
    "Slash", "Nancy", "Jam", "Linda", "Tommy", "Wendy", "Damien", "Penguin", "Mr.Dog"
};
/* (as the game's own pictures have them) */
static const char *const board_names[NET_BOARDS] = {
    "BALANCE 1", "BALANCE 2", "BALANCE 3", "TRICK 1", "TRICK 2", "TRICK 3", "SPEED 1", "SPEED 2", "SPEED 3",
    "STAR", "FEATHER", "ICE", "CHARM", "POVERTY", "RICH", "NINJA", "HIGH-TECH", "DRAGON"
};
static u8 back_from_boards;     /* 1: the lobby was left for the choice of a board */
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
 * WHAT IT DOES: Tells whether a place is ready, as far as is known here: our own at once, the others as the host says.
 */
static s32 PlaceReady(const NetLobby *lobby, s32 place) {
    if (place == lobby->net.me) {
        return lobby->ready;
    }
    return lobby->net.there >> place & lobby->choice.ready >> place & 1;
}

/*
 * WHAT IT DOES: Tells on which board a place rides, in the same way.
 */
static s32 PlaceBoard(const NetLobby *lobby, s32 place) {
    return place == lobby->net.me && lobby->board >= 0 ? lobby->board : lobby->choice.boards[place];
}

/*
 * WHAT IT DOES: Tells whether the host may start now.
 */
static s32 LobbyCanStart(const NetLobby *lobby) {
    return lobby->ready && LobbyMayStart(lobby->net.there, lobby->net.back, lobby->choice.ready);
}

/*
 * WHAT IT DOES: Loads the boards and opens the view that shows them.
 * HOW: Their view sees them from far off through a long lens: DOT is what one of the screen's dots is there.
 * Entry: the lobby's memory. Exit: its models.
 */
static void BoardsLoad(NetLobby *lobby) {
    Xform eye;
    Xform tip;
    Xform lean;
    Model *model;
    s32 i;

    MenuViewFullScreen(&lobby->models, VIEW_BOARDS, 12, 0);
    ViewSetLens(&lobby->models, LENS, 4.0f / 3.0f, 500.0f, 3000.0f);
    XformOrbit(&eye, 0, 0, BOARDS_FAR << 16, 0, 0, 0);
    ViewGroupSetCamera(lobby->models.group, &eye);
    lobby->lean = identity_matrix;
    tip = identity_matrix;
    lean = identity_matrix;
    TurnYX(&tip, 0x1000, 0x800);
    TurnZ(&lean, 0x1980);
    XformJoin(&tip, &lean, &lobby->lean);
    memset(lobby->shown_board, -1, sizeof(lobby->shown_board));
    for (i = 0; i < NET_BOARDS; i++) {
        model = &lobby->boards[i];
        model->lists = BoardListsFind(i);
        model->shapes = BoardModelLoad(i);
        model->pictures = BoardPicturesLoad(i);
        model->paint = i < LONE ? BoardPaintLoad(NetBoardDesign(i)) : NULL;
        memset(model->light, 0xFF, sizeof(model->light));
        memset(model->shade, 0x80, sizeof(model->shade));
    }
}

/* Where a finger chooses the buttons are larger and stand elsewhere: on the side one below the other left of the cards, which
 * move to the right for them; upright beside each other below the course's sign. Then the riders' boxes are wider too. */
static struct {
    u8 on;
    u8 upright;
    s16 shift;                  /* how far the cards are to the right */
    s16 rider_width, board_x, board_width;
    s16 size;                   /* the buttons, 256: as they are; the first one's upper left, and the way to the next */
    s16 x, y, step_x, step_y;
    s16 sign_size, sign_x, sign_y;
    s16 ask_size;
} lay;

static s32 Least(s32 a, s32 b) {
    return a < b ? a : b;
}

/*
 * WHAT IT DOES: Finds out how the lobby is laid out: as written above, or, without fingers or room, as ever.
 * Entry: how many of READY, START and LEAVE there are. Exit: nothing.
 */
static void LayFind(s32 count) {
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 corner;
    s32 finger = MachineTapRoom(&left, &top, &right, &bottom, &corner);
    s32 wide = right - left;
    s32 size;
    s32 width;

    memset(&lay, 0, sizeof(lay));
    lay.rider_width = RIDER_WIDE;
    lay.board_x = BOARD_X;
    lay.board_width = BOARD_WIDE;
    if (finger < FINGER_LEAST) {
        return;
    }
    if (bottom - top > wide) {
        size = Least(Least(finger * ONE / OUTER_HEIGHT, 2 * ONE), (wide - (count - 1) * GAP) * ONE / (count * OUTER_WIDTH));
        lay.sign_size = Least(2 * ONE, wide * ONE / SIGN_WIDTH);
        lay.sign_x = -(SIGN_WIDTH * lay.sign_size / ONE) / 2;
        lay.sign_y = SIGN_UPRIGHT;
        lay.y = lay.sign_y + SIGN_HEIGHT * lay.sign_size / ONE + GAP;
        if (size < ONE || lay.y + OUTER_HEIGHT * size / ONE > bottom) {
            return;
        }
        lay.step_x = OUTER_WIDTH * size / ONE + GAP;
        lay.x = -(count * lay.step_x - GAP) / 2;
        lay.upright = 1;
        lay.rider_width += WIDER;
        lay.board_x += WIDER;
        lay.board_width -= WIDER;
    } else {
        lay.y = top + corner + GAP;
        lay.step_y = (CARDS_BOTTOM - lay.y) / count;
        size = Least(Least(ONE * 8 / 5, (wide - CARDS_WIDTH - GAP) * ONE / OUTER_WIDTH), (lay.step_y - GAP) * ONE / OUTER_HEIGHT);
        if (size < ONE) {
            return;
        }
        width = OUTER_WIDTH * size / ONE;
        lay.step_y = Least(lay.step_y, OUTER_HEIGHT * size / ONE + 2 * GAP);
        lay.x = left + (wide - width - GAP - CARDS_WIDTH) / 2;
        lay.shift = lay.x + width + GAP + CARDS_WIDTH / 2;
        lay.sign_size = SIGN_SIZE;
        lay.sign_x = lay.shift - CARDS_WIDTH / 2;
        lay.sign_y = SIGN_SIDE;
    }
    lay.size = size;
    lay.ask_size = Least(ONE * 3 / 2, wide * ONE / ASK_WIDTH);
    lay.on = 1;
}

/*
 * WHAT IT DOES: Leaves the lobby's screen.
 * Entry: its memory, what the scene before is told. Exit: nothing.
 */
static void LobbyGo(NetLobby *lobby, s32 result) {
    lobby->result = result;
    lobby->state = LOBBY_LEAVES;
    ViewFade(NULL, 0xFF, result == NET_TO_RACE ? 14 : 8);
    if (result != NET_TO_COURSES && result != NET_TO_BOARDS) {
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
    lobby->board = -1;
    if (back_from_boards) {
        back_from_boards = 0;
        lobby->row = ROW_BUTTONS;
        lobby->turn = TURN_READY;
    }
    ViewFade(NULL, 0xFF, 0);
    MenuViewFullScreen(&lobby->back, VIEW_BACK, 1, 1);
    MenuViewFullScreen(&lobby->view, VIEW, 10, 1);
    BoardsLoad(lobby);
    MenuViewFullScreen(&lobby->front, VIEW_FRONT, 20, 1);
    lobby->marks = LoadPacked(FILE_WINDOW_MARKS);
    lobby->boxes = LoadPacked(FILE_OPTIONS_SHEET);
    lobby->letters = LettersLoad(1);
    lobby->courses = LoadPacked(FILE_COURSE_PICTURES);
    lobby->names = LoadPacked(FILE_SHOP_LETTERS);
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
    if (!lobby->ready) {
        return "Press Ready when you are";
    }
    if (LobbyHosts(lobby)) {
        return LobbyCanStart(lobby) ? "Ready to race!" : "Waiting for the others";
    }
    return lobby->choice.choosing ? "The host picks a course" : "Waiting for the host";
}

/*
 * WHAT IT DOES: Draws a box of a card, in which something can be chosen when the card is our own.
 * HOW: Our rider's has an arrow at each side, and a finger on a half of it puts the cursor on it and presses that way. Our
 *   board's has one arrow, for it leads to another screen: a finger on it does.
 * Entry: the lobby, the place, the row it is, its left upper corner and its width. Exit: nothing.
 */
static void ChoiceBoxDraw(NetLobby *lobby, s32 place, s32 row, s32 x, s32 y, s32 wide) {
    s32 open;
    s32 above;
    s32 i;
    u32 edge;

    above = lay.upright ? 10 : 0;       /* (a finger is higher than the box) */
    open = place == lobby->net.me && lobby->state == LOBBY_OPEN;
    edge = 0x204060;
    if (open && lobby->row == row) {
        edge = lobby->clock & 8 ? 0xFFFFFF : 0xFFC020;
    }
    PanelFill(x, y, wide, BOX_HIGH, edge, VIEW, 2);
    PanelFill(x + 2, y + 2, wide - 4, BOX_HIGH - 4, 0x5C9CE0, VIEW, 3);
    if (!open) {
        return;
    }
    if (row == ROW_BOARDS) {
        PanelPictureSized(lobby->names, ARROW_LEFT + 1, x + wide - ARROW_IN, y + BOX_HIGH / 2, 0x100, 0xFF, VIEW_FRONT, 0);
        if (TapRow(VIEW, x, y - above, wide, BOX_HIGH + 2 * above, row, lobby->row, BUTTON_A)) {
            lobby->row = row;
        }
        return;
    }
    for (i = 0; i < 2; i++) {
        PanelPictureSized(lobby->names, ARROW_LEFT + i, i == 0 ? x + ARROW_IN : x + wide - ARROW_IN, y + BOX_HIGH / 2, 0x100, 0xFF, VIEW_FRONT, 0);
        if (TapRow(VIEW, x + i * wide / 2, y - above, wide / 2, BOX_HIGH + 2 * above, row, lobby->row, i == 0 ? PRESS_LEFT & 0xFFFF : PRESS_RIGHT & 0xFFFF)) {
            lobby->row = row;
        }
    }
}

/*
 * WHAT IT DOES: Shows the board of a place in its card.
 * HOW: Our own turns, the others lie still.
 * Entry: the lobby, the place, the middle of the box. Exit: nothing.
 */
static void BoardDrawIn(NetLobby *lobby, s32 place, s32 x, s32 y) {
    Model *model;
    Xform turn;
    s32 board;

    board = PlaceBoard(lobby, place);
    model = &lobby->shown[place];
    if (board != lobby->shown_board[place]) {
        *model = lobby->boards[board];
        lobby->shown_board[place] = board;
        DrawCut(model);
    }
    turn = identity_matrix;
    TurnY(&turn, place == lobby->net.me ? lobby->spin : 0);
    XformJoin(&lobby->lean, &turn, &model->at);
    model->at.t.x = x * DOT;
    model->at.t.y = -y * DOT;
    model->at.t.z = 0;
    LitSingleShow(VIEW_BOARDS, model);
}

/*
 * WHAT IT DOES: Draws a player's card: his mark, the names of his rider and his machine, his rider's head, his board, how often he
 *   has won and whether he is ready.
 * HOW: Its edge has the colour of his place. A free place is dark.
 */
static void CardDraw(NetLobby *lobby, s32 place) {
    char text[16];
    s32 rider;
    s32 there;
    s32 x;
    s32 y;

    x = CARD_X + (place & 1) * CARD_STEP_X + lay.shift;
    y = CARD_Y + (place >> 1) * CARD_STEP_Y;
    there = lobby->net.there >> place & 1;
    PanelFill(x, y, CARD_WIDE, CARD_HIGH, there ? place_colours[place] : place_darks[place], VIEW, 0);
    PanelFill(x + 2, y + 2, CARD_WIDE - 4, CARD_HIGH - 4, there ? place_darks[place] : 0x101828, VIEW, 1);
    PanelPicture(lobby->marks, MARK_LARGE + place, x + 2, y + 2, 0, there ? 0xFF : 0x60, VIEW, 2);
    if (!there) {
        PanelWriteSmall("OPEN", x + CARD_WIDE / 2 - 16, y + CARD_HIGH / 2 - 4, 8, 0, VIEW, 2);
        lobby->shown_board[place] = -1;
        return;
    }
    PanelWriteSmall(lobby->net.name[place], x + 38, y + 21, 9, 0, VIEW, 2);
    if (PlaceReady(lobby, place)) {
        PanelFill(x + 102, y + 4, 46, 12, 0xFFFFFF, VIEW, 3);
        PanelFill(x + 103, y + 5, 44, 10, 0x009030, VIEW, 4);
        PanelWriteSmall("READY", x + 105, y + 6, 5, 0, VIEW, 5);
    }
    if (!(lobby->choice.seated >> place & 1)) {
        return;
    }
    rider = place == lobby->net.me && lobby->wish >= 0 ? lobby->wish : lobby->choice.riders[place];
    PanelWrite(lobby->letters, rider_names[rider], x + 38, y + 4, 64, 0, 5, VIEW, 2);
    if (lobby->choice.wins[place] != 0) {
        sprintf(text, "%d", lobby->choice.wins[place]);
        PanelPictureSized(lobby->names, QUALITY_STARS + 4, x + 128, y + 25, 0x80, 0xFF, VIEW, 2);
        PanelWriteSmall(text, x + 134, y + 21, 2, 0, VIEW, 2);
    }
    ChoiceBoxDraw(lobby, place, ROW_RIDERS, x + RIDER_X, y + BOX_Y, lay.rider_width);
    PanelPictureSized(lobby->heads[rider], 0, x + RIDER_X + lay.rider_width / 2, y + BOX_Y + BOX_HIGH / 2, HEAD_TWICE, 0xFF, VIEW, 4);
    ChoiceBoxDraw(lobby, place, ROW_BOARDS, x + lay.board_x, y + BOX_Y, lay.board_width);
    BoardDrawIn(lobby, place, x + lay.board_x + lay.board_width / 2, y + BOX_Y + BOX_HIGH / 2);
    PanelWriteSmall(board_names[PlaceBoard(lobby, place)], x + BOARD_X + 2, y + BOX_Y + BOX_HIGH + 1, 9, 2, VIEW, 2);
}

/*
 * WHAT IT DOES: Wishes for a rider.
 */
static void WishPut(NetLobby *lobby, s32 rider) {
    if (rider != lobby->wish) {
        lobby->wish = rider;
        lobby->wish_age = 0;
        lobby->ready = 0;
        ChannelPlayFullLowEcho(rider_taken_sounds[place_of_rider[rider]], 8);
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    }
}

/*
 * WHAT IT DOES: Draws the name of our board and how good it is, with the shop's pictures.
 */
static void BoardTellDraw(const NetLobby *lobby) {
    s32 board;
    s32 name_x;
    s32 i;

    board = lobby->board;
    name_x = NAME_X + lay.shift;
    if (board < 0) {
        return;
    }
    if (board < LONE) {
        PanelPicture(lobby->names, NAME_KIND + board / KIND_BOARDS, name_x, NAME_Y, 0, 0xFF, VIEW, 2);
        PanelPicture(lobby->names, NAME_LEVEL + board % KIND_BOARDS, name_x + LEVEL_X, NAME_Y, 0, 0xFF, VIEW, 2);
    } else {
        PanelPicture(lobby->names, NAME_LONE + board - LONE, name_x - special_board_name_shifts[board - LONE], NAME_Y, 0, 0xFF, VIEW, 2);
        PanelPicture(lobby->names, NAME_BOARD, name_x + special_board_name_widths[board - LONE] + 4, NAME_Y, 0, 0xFF, VIEW, 2);
    }
    for (i = 0; i < BOARD_QUALITIES; i++) {
        PanelPicture(lobby->names, QUALITY_NAMES + i, lay.shift + QUALITY_X + i * QUALITY_STEP, NAME_Y + 4, 0, 0xFF, VIEW, 2);
        PanelPicture(lobby->names, QUALITY_STARS + (BoardQuality(board, i) - 1) / 2, lay.shift + QUALITY_X + 33 + i * QUALITY_STEP, NAME_Y, 0, 0xFF, VIEW, 2);
    }
}

/*
 * WHAT IT DOES: Draws the course's name on the blue of its sign, which is the host's button to choose another.
 */
static void CourseDraw(const NetLobby *lobby) {
    char text[16];
    s32 frame;
    s32 upper;
    s32 lower;
    s32 top;
    u32 edge;

    edge = 0x7B5A20;
    if (LobbyHosts(lobby) && lobby->state == LOBBY_OPEN && lobby->row == ROW_BUTTONS && lobby->turn == TURN_COURSE && (lobby->clock & 8)) {
        edge = 0xFFFFFF;
    }
    if (lay.on) {
        MenuPieceBegin(TURN_COURSE, COURSE_X - 3, COURSE_Y - 2, lay.sign_size, lay.sign_x, lay.sign_y);
    }
    PanelFill(COURSE_X - 3, COURSE_Y - 2, COURSE_WIDE + 6, COURSE_HIGH + 4, edge, VIEW, 0);
    PanelFill(COURSE_X - 1, COURSE_Y, COURSE_WIDE + 2, COURSE_HIGH, 0x0083FF, VIEW, 1);
    frame = course_picture_frames[lobby->choice.course];
    upper = lobby->courses->pictures[frame].height / 2;
    lower = lobby->courses->pictures[frame + 1].height / 2;
    top = COURSE_Y + (COURSE_HIGH - upper - lower) / 2;
    PanelPictureSized(lobby->courses, frame, COURSE_X + COURSE_WIDE / 2, top + upper / 2, 0x80, 0xFF, VIEW, 2);
    PanelPictureSized(lobby->courses, frame + 1, COURSE_X + COURSE_WIDE / 2, top + upper + lower / 2, 0x80, 0xFF, VIEW, 2);
    if (LobbyHosts(lobby) && lobby->state == LOBBY_OPEN) {
        TapButton(VIEW, COURSE_X - 6, COURSE_Y - 8, COURSE_WIDE + 12, COURSE_HIGH + 14, BUTTON_R);
    }
    MenuRoomEnd();
    sprintf(text, lobby->choice.laps == 1 ? "TRACK %d LAP" : "TRACK %d LAPS", lobby->choice.laps);
    if (lay.upright) {
        PanelWriteSmall(text, -(s32)strlen(text) * 4, lay.sign_y - 11, 16, 2, VIEW, 2);
    } else if (lay.on) {
        PanelWriteSmall(text, lay.sign_x + SIGN_WIDTH * lay.sign_size / ONE + GAP, lay.sign_y + 9, 16, 2, VIEW, 2);
    } else {
        PanelWriteSmall(text, COURSE_X, COURSE_Y - 10, 16, 2, VIEW, 2);
    }
}

/*
 * WHAT IT DOES: Tells whether this machine's player has a button: a guest neither chooses the course nor starts.
 */
static s32 TurnThere(const NetLobby *lobby, s32 turn) {
    return LobbyHosts(lobby) || turn == TURN_READY || turn == TURN_LEAVE;
}

/*
 * WHAT IT DOES: Draws the buttons beside the course: ready, start and leave.
 * HOW: A finger presses what the pad has for each: Z, START and B. The first is green while we are ready.
 */
static void ButtonsDraw(const NetLobby *lobby) {
    static const char *const words[TURNS] = { NULL, "Ready", "Start", "Leave" };
    static const u16 presses[TURNS] = { 0, BUTTON_Z, BUTTON_START, BUTTON_B };
    static const s16 places[TURNS] = { 0, -26, 38, 102 };
    s32 before = 0;
    s32 i;
    s32 x;
    u8 glow;
    u8 palette;

    for (i = TURN_READY; i < TURNS; i++) {
        if (!TurnThere(lobby, i)) {
            continue;
        }
        x = places[i];
        if (lay.on) {
            MenuPieceBegin(i, x - OUTER, BUTTONS_Y - OUTER, lay.size, lay.x + before * lay.step_x, lay.y + before * lay.step_y);
            before++;
        }
        glow = lobby->state == LOBBY_OPEN && lobby->row == ROW_BUTTONS && i == lobby->turn ? PanelGlow(lobby->clock) : 0;
        palette = i == TURN_START ? 1 : 4;
        if (i == TURN_READY) {
            PanelFill(x - 2, BUTTONS_Y - 2, BUTTON_WIDE + 4, BUTTON_HIGH + 4, lobby->ready ? 0x00C040 : lobby->clock & 16 ? 0xFFFFFF : 0x0083FF, VIEW, 0);
        }
        if (i == TURN_START && !LobbyCanStart(lobby)) {
            /* not yet: flat and dull */
            PanelFill(x, BUTTONS_Y, BUTTON_WIDE, BUTTON_HIGH, glow != 0 ? 0x8098B8 : 0x506888, VIEW, 0);
            PanelFill(x + 1, BUTTONS_Y + 1, BUTTON_WIDE - 2, BUTTON_HIGH - 2, 0x283C58, VIEW, 1);
            PanelWriteSmall("START", x + 4, BUTTONS_Y + 4, 5, 0, VIEW, 2);
        } else {
            PanelBox(lobby->boxes, lobby->letters, 1, x, BUTTONS_Y, palette, words[i], glow, VIEW, 1);
        }
        if (lobby->state == LOBBY_OPEN) {
            if (lay.on) {
                TapButton(VIEW, x - AROUND, BUTTONS_Y - AROUND, BUTTON_WIDE + 2 * AROUND, BUTTON_HIGH + 2 * AROUND, presses[i]);
            } else {
                TapButton(VIEW, x - 8, BUTTONS_Y - AROUND, BUTTON_WIDE + 16, BUTTON_HIGH + 2 * AROUND + 4, presses[i]);
            }
        }
        MenuRoomEnd();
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
    if (lay.on) {
        MenuPieceBegin(PIECE_ASK, 0, -6, lay.ask_size, 0, -6);
    }
    PanelFill(-100, -48, 200, 84, 0xFFFFFF, VIEW_FRONT, 2);
    PanelFill(-98, -46, 196, 80, 0x002A62, VIEW_FRONT, 3);
    PanelWriteMiddle(lobby->letters, ask, 0, -40, 0, 5, VIEW_FRONT, 4);
    for (i = 0; i < ASKS; i++) {
        x = i * 80 - 40 - BUTTON_WIDE / 2;
        if (TapColumn(VIEW_FRONT, x - 12, ASK_Y - 10, BUTTON_WIDE + 24, BUTTON_HIGH + 20, i, lobby->answer, BUTTON_A)) {
            lobby->answer = i;
        }
        PanelBox(lobby->boxes, lobby->letters, 1, x, ASK_Y, 4, words[i], i == lobby->answer ? PanelGlow(lobby->clock) : 0, VIEW_FRONT, 4);
    }
    MenuRoomEnd();
}

/*
 * WHAT IT DOES: Draws the lobby in a tick.
 */
static void LobbyDraw(NetLobby *lobby) {
    s32 i;

    MachineTouchScreen(TOUCH_MENU, lobby->state == LOBBY_LEAVES ? TOUCH_NO_BACK : 0);
    MachineKeysBack();
    LayFind(LobbyHosts(lobby) ? 3 : 2);
    PanelWriteMiddle(lobby->letters, LobbyTitle(lobby), lay.shift, TITLE_Y, 0, 5, VIEW, 2);
    lobby->spin = (lobby->spin + TickPart(SPIN)) & (WHOLE_TURN - 1);
    for (i = 0; i < NET_PLACES; i++) {
        CardDraw(lobby, i);
    }
    BoardTellDraw(lobby);
    CourseDraw(lobby);
    ButtonsDraw(lobby);
    if (lobby->state == LOBBY_ASKS) {
        AskDraw(lobby);
    }
}

/*
 * WHAT IT DOES: Tells whether the host may start: two are there, all are back from the last race and all are ready.
 * Entry: who is there, who is back, who is ready: a bit for each place. Exit: 1 or 0.
 */
s32 LobbyMayStart(u8 there, u8 back, u8 ready) {
    return (there & (there - 1)) != 0 && back == there && (there & ~ready) == 0;
}

/*
 * WHAT IT DOES: Goes on to the next rider nobody else has, and wishes for him.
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
 * WHAT IT DOES: Tells the others whom we would like to be, on which board, and whether we are ready.
 * HOW: At first what the host gave us, or what we said before, as when the host comes back from the choice of a course.
 *   When he has given somebody else the one we wished for we stay who we are.
 */
static void WishTell(NetLobby *lobby) {
    NetWish wish;
    s32 mine;

    if (!(lobby->choice.seated >> lobby->net.me & 1)) {
        return;
    }
    mine = lobby->choice.riders[lobby->net.me];
    if (lobby->board < 0) {
        memcpy(&wish, lobby->net.block[lobby->net.me], sizeof(wish));
        lobby->board = wish.told ? wish.board : lobby->choice.boards[lobby->net.me];
        lobby->ready = wish.told && wish.ready && wish.round == (u8)lobby->net.round;
    }
    lobby->wish_age++;
    if (lobby->wish < 0 || (lobby->wish != mine && lobby->wish_age > WISH_WAITS)) {
        lobby->ready = lobby->ready && lobby->wish < 0;
        lobby->wish = mine;
    }
    wish.told = 1;
    wish.rider = lobby->wish;
    wish.board = lobby->board;
    wish.ready = lobby->ready;
    wish.round = lobby->net.round;
    NetBlockSet(&wish, sizeof(wish));
}

/*
 * WHAT IT DOES: Goes to the screen where a board is chosen.
 * HOW: The others are told first that we are not ready, so that no race begins meanwhile.
 */
static void BoardsOpen(NetLobby *lobby) {
    if (lobby->board >= 0) {
        lobby->ready = 0;
        WishTell(lobby);
        ChannelPlayFullLowEcho(SOUND_ACCEPT, 0);
        back_from_boards = 1;
        LobbyGo(lobby, NET_TO_BOARDS);
    }
}

/*
 * WHAT IT DOES: Says that we are ready, or that we are not. The host's cursor goes on to Start then.
 */
static void ReadyPut(NetLobby *lobby, s32 ready) {
    if (lobby->board >= 0) {
        lobby->ready = ready;
        if (ready && LobbyHosts(lobby) && lobby->row == ROW_BUTTONS) {
            lobby->turn = TURN_START;
        }
        ChannelPlayFullLowEcho(ready ? SOUND_ACCEPT : SOUND_BACK, 0);
    }
}

/*
 * WHAT IT DOES: Does what a button of the lobby says.
 * HOW: Whoever starts without having said that he is ready says so with that. One who is alone leaves at once; else it asks first.
 */
static void TurnTake(NetLobby *lobby, s32 turn) {
    switch (turn) {
    case TURN_COURSE:
        ChannelPlayFullLowEcho(SOUND_ACCEPT, 0);
        LobbyGo(lobby, NET_TO_COURSES);
        break;
    case TURN_READY:
        ReadyPut(lobby, !lobby->ready);
        break;
    case TURN_START:
        if (!lobby->ready) {
            ReadyPut(lobby, 1);
        } else if (LobbyCanStart(lobby) && NetFlowBegin()) {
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
 * HOW: Up and down lead from the rider to the board, the buttons and back, and left and right change the rider. A goes on
 *   from him to the board, opens the screen of the boards there, and from that the cursor comes back to READY; a finger does not need the buttons, so there the cursor stays off them. START, Z, R and B are the
 *   buttons themselves; but on the buttons START takes the one under the cursor. For a guest START is READY.
 */
static void LobbyPress(NetLobby *lobby) {
    s32 pressed;
    s32 way;
    s32 turn;
    s32 last;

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
    if (!TurnThere(lobby, lobby->turn)) {
        lobby->turn = TURN_READY;
    }
    last = MachineTouchShown() ? ROW_BOARDS : ROW_BUTTONS;
    if (lobby->row > last) {
        lobby->row = ROW_RIDERS;
    }
    way = pressed & PRESS_RIGHT ? 1 : -1;
    if (pressed & BUTTON_B) {
        TurnTake(lobby, TURN_LEAVE);
    } else if (lobby->row == ROW_BUTTONS && (pressed & (BUTTON_A | BUTTON_START))) {
        TurnTake(lobby, lobby->turn);
    } else if (pressed & BUTTON_START) {
        TurnTake(lobby, LobbyHosts(lobby) ? TURN_START : TURN_READY);
    } else if (pressed & BUTTON_Z) {
        TurnTake(lobby, TURN_READY);
    } else if (LobbyHosts(lobby) && (pressed & BUTTON_R)) {
        TurnTake(lobby, TURN_COURSE);
    } else if ((pressed & BUTTON_A) && lobby->row == ROW_BOARDS) {
        BoardsOpen(lobby);
    } else if ((pressed & (PRESS_DOWN | BUTTON_A)) && lobby->row < last) {
        lobby->row++;
        lobby->turn = TURN_READY;
        ChannelPlayFullLowEcho(pressed & BUTTON_A ? SOUND_ACCEPT : SOUND_MOVE, 0);
    } else if ((pressed & PRESS_UP) && lobby->row > ROW_RIDERS) {
        lobby->row--;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    } else if (pressed & (PRESS_LEFT | PRESS_RIGHT)) {
        if (lobby->row == ROW_RIDERS) {
            WishMove(lobby, way);
        } else if (lobby->row == ROW_BUTTONS) {
            for (turn = lobby->turn + way; turn >= 0 && turn < TURNS && !TurnThere(lobby, turn); turn += way) {
            }
            if (turn >= 0 && turn < TURNS) {
                lobby->turn = turn;
                ChannelPlayFullLowEcho(SOUND_MOVE, 0);
            }
        }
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
    ViewRemove(&lobby->front);
    ViewRemove(&lobby->models);
    ViewRemove(&lobby->view);
    ViewRemove(&lobby->back);
    lobby->marks = BlockFree(lobby->marks);
    lobby->boxes = BlockFree(lobby->boxes);
    lobby->letters = BlockFree(lobby->letters);
    lobby->courses = BlockFree(lobby->courses);
    lobby->names = BlockFree(lobby->names);
    for (i = 0; i < NET_BOARDS; i++) {
        lobby->boards[i].shapes = BlockFree(lobby->boards[i].shapes);
        lobby->boards[i].pictures = BlockFree(lobby->boards[i].pictures);
        lobby->boards[i].paint = BlockFree(lobby->boards[i].paint);
    }
    for (i = 0; i < NET_RIDERS; i++) {
        lobby->heads[i] = BlockFree(lobby->heads[i]);
    }
    if (lobby->result == NET_TO_RACE) {
        SceneEnd(NetLobbyTellRace);
    } else if (lobby->result == NET_TO_COURSES) {
        SceneEnd(NetLobbyTellCourses);
    } else if (lobby->result == NET_TO_BOARDS) {
        SceneEnd(NetLobbyTellBoards);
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
 * WHAT IT DOES: Tells the scene before that this player wants to choose a board.
 */
void NetLobbyTellBoards(void) {
    SceneSetResult(NET_TO_BOARDS);
}

/*
 * WHAT IT DOES: Tells the scene before that the game was left, by us or by itself.
 */
void NetLobbyTellBack(void) {
    SceneSetResult(NET_WENT_BACK);
}
