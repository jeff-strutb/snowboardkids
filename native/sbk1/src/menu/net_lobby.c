/* The lobby of a game over the local network: a card for each of the four players with his rider
 * and his board, how good the board of this machine's player is, and a row with the course, READY, START
 * and LEAVE. All of it is drawn from what the host says (MachineNetLobby), so everyone sees the same.
 *
 * On his own card a player goes through the riders, no two can have the same, and from it to the
 * game's own board menu; then he says that he is ready. Whoever changes something is not ready any
 * more. The host chooses the course, on the game's own screen for that, and starts the race once
 * all are ready. */
#include "menu.h"

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define PRESS_RIGHT 0x40100
#define PRESS_LEFT 0x80200
#define BTN_A 0x8000
#define BTN_B 0x4000
#define BTN_START 0x1000

#define SND_CHOOSE 1
#define SND_OK 0x18
#define SND_MOVE 0x19
#define VOLUME 50

#define BLACK 255
#define FADE_STEP 36
#define FULL 0x20
#define BRIGHT 0x100
#define DIM 0x70
#define PLACE_EMPTY 0x50        /* how bright a panel is that nobody has */

#define SLOT_MODELS 12
#define SLOT_DESIGNS 13
#define SLOT_ICONS 31
#define SLOT_SPRITES 33
#define SLOT_COURSES 36
#define SLOT_BOARDS 37
#define SLOT_WINDOW 41

/* the sprites of the screen where the riders are chosen (rider_choice.c) */
#define SPRITE_STAR 37
#define SPRITE_FACE 0x37
#define SPRITE_FACE_SMILE 0x3D
#define SPRITE_FACE_TAKEN 0x41  /* these in the icons */
#define SPRITE_NOBODY 0x90
#define SPRITE_NAME 0x91
#define SPRITE_COURSE_LIT 0x12  /* the course menu's cursor, and its plates with the names */
#define SPRITE_FIRST_COURSE 0x1C
/* the board menu's plates with names */
#define SPRITE_KIND 0x14
#define SPRITE_OWN_BOARD 0x18
#define SPRITE_LEVEL 0x1C
#define SPRITE_SPECIAL 0x1F
/* and the frames of its windows */
#define FRAME_PLAYER 0x22
#define FRAME_TOP 0x23
#define FRAME_TOP_RIGHT 0x24
#define FRAME_LEFT 0x25
#define FRAME_RIGHT 0x26
#define FRAME_BOTTOM_LEFT 0x27
#define FRAME_BOTTOM 0x28
#define FRAME_BOTTOM_RIGHT 0x29
#define KINDS 3
#define LEVEL_BOARDS 9          /* three kinds, each in three levels; then come the special ones, */
#define COMMON_BOARDS 12        /* and the hidden rider's */

#define TITLE_Y (-104)
#define MARKS_Y 64
#define TRACK_Y 75
#define BUTTONS_Y 85
#define COURSE_X (-140)
#define COURSE_WIDTH 116
#define READY_X (-16)
#define START_X 38
#define LEAVE_X 92
#define BUTTON_WIDTH 48

/* a card, and on it the rider's box and the board's */
#define CARD_WIDTH 136
#define CARD_HEIGHT 72
#define BOX_Y 31
#define BOX_HEIGHT 28
#define RIDER_X 4
#define RIDER_WIDTH 44
#define BOARD_X 50
#define BOARD_WIDTH 82
#define PLATES_Y 59

/* for fingers (LayFind) */
#define ONE 256
#define GAP 8
#define FINGER_LEAST 20         /* the buttons are high enough for smaller ones, as on a tablet */
#define OUTER_WIDTH 56          /* a button with its edge, which is OUTER outside of it */
#define OUTER_HEIGHT 24
#define OUTER 4
#define SIGN_WIDTH COURSE_WIDTH
#define SIGN_HEIGHT 16
#define SIGN_UPRIGHT 90
#define SIGN_SIDE 77
#define SIGN_SIZE 384
#define CARDS_WIDTH 280
#define CARDS_BOTTOM 60
#define WIDER 18                /* how much a rider's box is, for its two halves */
#define ASK_WIDTH 272

/* the boards are seen from far off by a narrow angle, so that all are seen alike */
#define ANGLE 20
#define AWAY (1900 << 16)
#define UNITS_X 0x2D0D0         /* what a point of the screen is there, 16.16 */
#define UNITS_Y 0x2EEE0
#define TURN_MASK 0xFFF
#define SPIN 0x40               /* what the player's own turns in a 30th of a second */

enum { ON_RIDER, ON_BOARD, ON_BUTTONS };
enum { BUTTON_COURSE, BUTTON_READY, BUTTON_START, BUTTON_LEAVE, BUTTONS };
#define TAP_BUTTONS 4           /* the taps' numbers: the rider's box's two halves, the board's, the buttons */

static struct {
    u8 row;                     /* ON_RIDER.. */
    u8 button;
    u8 asks;                    /* 1 while it asks whether to leave */
    u8 answer;                  /* 0 yes, 1 no */
    u8 goes;                    /* where to, NET_GOES_ */
    s16 ticks;
    s32 takes;                  /* what a tap presses: 0 while it fades */
    s16 held;                   /* how long left or right has been, in ticks */
    u8 told[NET_PLAYERS];       /* 1: his being ready was heard */
    u16 turn;                   /* how far the player's own board has turned */
    Xform slant;                /* as all of them lie */
    NetLobby lobby;             /* as it is in this tick */
} net_lobby;

extern u8 net_own_rider;
extern u16 rider_row[6];        /* the riders in the order of rider_voices */
extern s16 rider_voices[6];     /* what each says when chosen */
extern u8 board_marks[24];      /* three marks, 1 to 3, for each of the three kinds */
extern u8 draw_wait_length;
extern s16 screen_dark;
extern u8 screen_fades_white;
extern s32 scene_signal;
extern u8 frames_free;
extern u8 drawing_off;
extern s32 buttons_held[4];
extern s32 buttons_pressed[4];
extern MenuTask *current_task;

static u8 back_from_boards;     /* 1: the lobby was left for the board menu */

static const s16 card_x[NET_PLAYERS] = { -140, 4, -140, 4 };
static const s16 card_y[NET_PLAYERS] = { -86, -86, -12, -12 };
static const u8 card_colours[NET_PLAYERS] = { 2, 6, 7, 8 };    /* as the windows of the board menu have */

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
    s16 ask_size, ask_pitch;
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
    lay.rider_width = RIDER_WIDTH;
    lay.board_x = BOARD_X;
    lay.board_width = BOARD_WIDTH;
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
    lay.ask_pitch = finger * ONE / lay.ask_size;
    lay.on = 1;
}

/*
 * WHAT IT DOES: Moves what is drawn between the two to the right, for the buttons.
 * HOW: It is drawn where it always was: what a draw itself puts beyond the console's screen the drawer takes for something
 *   that slides out.
 */
static void ShiftBegin(void) {
    if (lay.shift != 0) {
        MenuPieceBegin(-CARDS_WIDTH / 2, 0, ONE, lay.shift - CARDS_WIDTH / 2, 0);
    }
}

static void ShiftEnd(void) {
    if (lay.shift != 0) {
        MenuPieceEnd();
    }
}

static const NetPlayer *Me(void) {
    return &net_lobby.lobby.player[net_lobby.lobby.me];
}

/*
 * WHAT IT DOES: Whether another player has a rider.
 */
static s32 IsTaken(s32 rider) {
    s32 i;

    for (i = 0; i < NET_PLAYERS; i++) {
        if (i != net_lobby.lobby.me && net_lobby.lobby.player[i].there && net_lobby.lobby.player[i].character == rider) {
            return TRUE;
        }
    }
    return FALSE;
}

/*
 * WHAT IT DOES: Takes a rider, a board, or being ready, for the player of this machine.
 */
static void Choose(s32 rider, s32 board, s32 ready) {
    net_own_rider = rider;
    MachineNetChoose(rider, board, ready);
}

/*
 * WHAT IT DOES: Draws a small arrow, with a dark edge.
 * Entry: its point, the row it is in the middle of, 1 to the right or -1 to the left. Exit: nothing.
 */
static void ArrowDraw(s32 x, s32 y, s32 way) {
    s32 i;

    for (i = 0; i < 6; i++) {
        BoxFill(x - i * way, y - i - 1, 1, i * 2 + 3, 0, 0, 0);
        if (i != 0) {
            BoxFill(x - i * way, y - i, 1, i * 2 + 1, 255, 200, 0);
        }
    }
}

/*
 * WHAT IT DOES: Frames the box the cursor is on, of the player's own card.
 */
static void BoxFrame(s32 row, s32 x, s32 y, s32 width) {
    s32 blue = net_lobby.ticks % TICKS(20) < TICKS(10) ? 0 : 200;

    if (net_lobby.row == row) {
        BoxFill(x, y, width, 2, 255, 220, blue);
        BoxFill(x, y + BOX_HEIGHT - 2, width, 2, 255, 220, blue);
        BoxFill(x, y, 2, BOX_HEIGHT, 255, 220, blue);
        BoxFill(x + width - 2, y, 2, BOX_HEIGHT, 255, 220, blue);
    }
}

/*
 * WHAT IT DOES: Shows on the player's own card what can be chosen there, and tells what a tap on it does.
 * HOW: The rider has an arrow at each side, and a tap on a half of his box goes on that way. The board has one, for it
 *   leads to another screen, and so does a tap on it. The press waits until the cursor is there, so a tap tells
 *   a way as long as it is not.
 */
static void OwnCardDraw(s32 x, s32 y, s32 takes) {
    s32 middle = y + BOX_HEIGHT / 2;
    s32 above = lay.upright ? 14 : 0;           /* (a finger is higher than the box) */
    s32 height = BOX_HEIGHT + (lay.upright ? 12 + above : 0);
    s32 i;

    for (i = 0; i < 3; i++) {
        if (net_lobby.asks == 0 && takes != 0 && MachineTapGoes(i)) {
            net_lobby.row = i < 2 ? ON_RIDER : ON_BOARD;
        }
    }
    BoxFrame(ON_RIDER, x + RIDER_X, y, lay.rider_width);
    BoxFrame(ON_BOARD, x + lay.board_x, y, lay.board_width);
    ArrowDraw(x + RIDER_X + 2, middle, -1);
    ArrowDraw(x + RIDER_X + lay.rider_width - 3, middle, 1);
    ArrowDraw(x + lay.board_x + lay.board_width - 4, middle, 1);
    if (net_lobby.asks == 0) {
        MachineTap(0, net_lobby.row == ON_RIDER ? 0 : 0x0800, takes != 0 ? 0x0200 : 0, x, y - above, RIDER_X + lay.rider_width / 2, height);
        MachineTap(1, net_lobby.row == ON_RIDER ? 0 : 0x0800, takes != 0 ? 0x0100 : 0, x + RIDER_X + lay.rider_width / 2, y - above, lay.rider_width / 2, height);
        MachineTap(2, net_lobby.row == ON_BOARD ? 0 : 0x0400, takes, x + lay.board_x, y - above, lay.board_width, BOX_HEIGHT + 12 + above);
    }
}

/*
 * WHAT IT DOES: Draws the grounds of the cards and of the boxes on them, behind the boards themselves.
 */
static void GroundsDraw(void *unused) {
    s32 x;
    s32 y;
    s32 i;

    ShiftBegin();
    for (i = 0; i < NET_PLAYERS; i++) {
        x = card_x[i];
        y = card_y[i];
        BoxFill(x + 1, y + 1, CARD_WIDTH - 2, CARD_HEIGHT - 2, 0, 0, 0);
        if (net_lobby.lobby.player[i].there) {
            BoxFill(x + RIDER_X, y + BOX_Y, lay.rider_width, BOX_HEIGHT, 90, 130, 200);
            BoxFill(x + lay.board_x, y + BOX_Y, lay.board_width, BOX_HEIGHT, 90, 130, 200);
        }
    }
    ShiftEnd();
}

/*
 * WHAT IT DOES: Draws every player's board in its box: this player's turns, the others lie still.
 */
static void BoardsDraw(void *unused) {
    const NetPlayer *player;
    Xform turn;
    Xform at;
    Mtx *matrix;
    s32 i;

    if (net_lobby.asks != 0) {
        return;
    }
    for (i = 0; i < NET_PLAYERS; i++) {
        player = &net_lobby.lobby.player[i];
        if (!player->there) {
            continue;
        }
        TurnY(&turn, i == net_lobby.lobby.me ? net_lobby.turn : 0);
        turn.x = 0;
        turn.y = 0;
        turn.z = 0;
        XformJoin(&net_lobby.slant, &turn, &at);
        at.x = (card_x[i] + lay.shift + lay.board_x + lay.board_width / 2) * UNITS_X;
        at.y = -(card_y[i] + BOX_Y + BOX_HEIGHT / 2) * UNITS_Y;
        at.z = 0;
        matrix = MatrixMake(&at);
        if (matrix != NULL) {
            BoardDraw(matrix, player->board, NetBoardDesign(player->board));
        }
    }
}

/*
 * WHAT IT DOES: Draws a board's name: the board menu's plates, side by side.
 * Entry: the right end of the line, its top, the board. Exit: nothing.
 */
static void BoardNameDraw(s32 right, s32 y, s32 board) {
    const SpriteSheet *sheet = MemoryAddress(loaded_blocks[SLOT_BOARDS]);

    if (board >= COMMON_BOARDS) {
        SheetSpriteDraw(right - 56, y, sheet, SPRITE_OWN_BOARD + board - COMMON_BOARDS, FULL, FULL, 0, 0);
    } else if (board >= LEVEL_BOARDS) {
        SheetSpriteDraw(right - 48, y, sheet, SPRITE_SPECIAL + board - LEVEL_BOARDS, FULL, FULL, 0, 0);
    } else {
        SheetSpriteDraw(right - 104, y, sheet, SPRITE_KIND + board % KINDS, FULL, FULL, 0, 0);
        SheetSpriteDraw(right - 48, y, sheet, SPRITE_LEVEL + board / KINDS, FULL, FULL, 0, 0);
    }
}

/*
 * WHAT IT DOES: Draws the frame of a card: that of the board menu's windows, in the player's colour, with his number.
 */
static void CardFrame(s32 number, s32 bright) {
    const SpriteSheet *sheet = MemoryAddress(loaded_blocks[SLOT_BOARDS]);
    s32 x = card_x[number];
    s32 y = card_y[number];
    s32 bottom = y + CARD_HEIGHT - 16;
    char text[8];
    s32 i;

#define PIECE(at_x, at_y, sprite) SheetSpriteDrawLit(at_x, at_y, sheet, sprite, FULL, FULL, 0, bright, card_colours[number])
    PIECE(x, y, FRAME_PLAYER);
    for (i = 0; i < 3; i++) {
        PIECE(x + 56 + i * 16, y, FRAME_TOP);
    }
    PIECE(x + 104, y, FRAME_TOP_RIGHT);
    for (i = 16; i < CARD_HEIGHT - 16; i += 16) {
        PIECE(x, y + i, FRAME_LEFT);
        PIECE(x + 120, y + i, FRAME_RIGHT);
    }
    PIECE(x, bottom, FRAME_BOTTOM_LEFT);
    for (i = 0; i < 6; i++) {
        PIECE(x + 16 + i * 16, bottom, FRAME_BOTTOM);
    }
    PIECE(x + 112, bottom, FRAME_BOTTOM_RIGHT);
#undef PIECE
    sprintf(text, "%d", number + 1);
    AsciiTextDraw(x + 52, y + 2, (const u8 *)text, 0, bright);
}

/*
 * WHAT IT DOES: Draws a player's card: his rider, the machine he plays on, his board's name, and READY
 *   once he is. An empty place is dim.
 * Entry: the player, what a tap presses. Exit: nothing.
 */
static void CardDraw(s32 number, s32 takes) {
    const SpriteSheet *icons = MemoryAddress(loaded_blocks[SLOT_ICONS]);
    const NetPlayer *player = &net_lobby.lobby.player[number];
    s32 x = card_x[number];
    s32 y = card_y[number];
    const char *who;
    s32 rider;

    CardFrame(number, player->there ? BRIGHT : PLACE_EMPTY);
    if (!player->there) {
        SheetSpriteDrawLit(x + 4, y + 24, icons, SPRITE_NOBODY, FULL, FULL, 0, DIM, 0);
        return;
    }
    rider = player->character;
    who = number == net_lobby.lobby.me ? "YOU" : NetMachineName(player->machine);
    AsciiTextDraw(x + 128 - (s32)strlen(who) * 8, y + 2, (const u8 *)who, 0, BRIGHT);
    SheetSpriteDraw(x + 6, y + 14, icons, SPRITE_NAME + rider, FULL, FULL, 0, 0);
    if (player->ready) {
        BoxFill(x + 83, y + 17, 48, 11, 255, 255, 255);
        BoxFill(x + 84, y + 18, 46, 9, 0, 150, 50);
        AsciiTextDraw(x + 87, y + 18, (const u8 *)"READY", 0, BRIGHT);
        SheetSpriteDrawFull(x + RIDER_X + (lay.rider_width - RIDER_WIDTH) / 2 + 6, y + BOX_Y, icons, SPRITE_FACE_TAKEN + rider, 0, BRIGHT);
    } else {
        SheetSpriteDrawFull(x + RIDER_X + (lay.rider_width - RIDER_WIDTH) / 2 + 6, y + BOX_Y, MemoryAddress(loaded_blocks[SLOT_SPRITES]),
                            rider + (net_lobby.ticks % TICKS(20) < TICKS(11) ? SPRITE_FACE : SPRITE_FACE_SMILE), 0, BRIGHT);
    }
    BoardNameDraw(x + BOARD_X + BOARD_WIDTH, y + PLATES_Y, player->board);
    if (number == net_lobby.lobby.me) {
        OwnCardDraw(x, y + BOX_Y, takes);
    }
}

/*
 * WHAT IT DOES: Draws how good this player's board is, as the board menu tells it: a special one is not told.
 */
static void MarksDraw(void) {
    static const char *const names[3] = { "SPEED", "CORNER", "TRICK" };
    static const s16 xs[3] = { -136, -48, 50 };
    s32 board = Me()->board;
    s32 x;
    s32 i;
    s32 k;

    for (i = 0; i < 3; i++) {
        AsciiTextDraw(xs[i], MARKS_Y, (const u8 *)names[i], 0, BRIGHT);
        x = xs[i] + (s32)strlen(names[i]) * 8 + 3;
        if (board >= LEVEL_BOARDS && board < COMMON_BOARDS) {
            AsciiTextDraw(x, MARKS_Y, (const u8 *)"?", 0, BRIGHT);
        } else {
            for (k = 0; k < board_marks[board % KINDS * 3 + i]; k++) {
                SheetSpriteDraw(x + k * 12, MARKS_Y - 2, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_STAR, FULL, FULL, 0, 0);
            }
        }
    }
}

/*
 * WHAT IT DOES: What the line at the top says.
 */
static const char *LineText(void) {
    s32 host = net_lobby.lobby.me == 0;

    if (net_lobby.lobby.players < 2) {
        return "WAITING FOR PLAYERS";
    }
    if (!Me()->ready) {
        return "PRESS READY WHEN YOU ARE";
    }
    if (host) {
        return MachineNetReady() == NET_READY ? "EVERYONE IS READY" : "WAITING FOR THE OTHERS";
    }
    return net_lobby.lobby.choosing ? "THE HOST PICKS A COURSE" : "WAITING FOR THE HOST";
}

/*
 * WHAT IT DOES: Draws one of the buttons with words.
 * Entry: its x, its word, whether the cursor is on it, whether it can be taken.
 */
static void ButtonDraw(s32 x, const char *text, s32 on, s32 can) {
    s32 bright = on ? BRIGHT : DIM;

    NetWindowDraw(x, BUTTONS_Y, BUTTON_WIDTH, 16, SLOT_WINDOW, bright);
    NetTextMiddle(x + BUTTON_WIDTH / 2, BUTTONS_Y, text, 1, can ? bright : 0x40, on ? NET_COLOUR_ON : NET_COLOUR_OFF);
}

/*
 * WHAT IT DOES: Whether this machine's player has a button: a guest neither chooses the course nor starts.
 */
static s32 HasButton(s32 button) {
    return net_lobby.lobby.me == 0 || button == BUTTON_READY || button == BUTTON_LEAVE;
}

/*
 * WHAT IT DOES: Puts a button where it is for fingers, with its place to tap.
 * Entry: the button, its x. Exit: nothing; ButtonPlaceEnd ends it.
 */
static void ButtonPlaceBegin(s32 button, s32 x) {
    s32 before = 0;
    s32 i;

    if (!lay.on) {
        return;
    }
    if (button == BUTTON_COURSE) {
        MenuPieceBegin(x, BUTTONS_Y, lay.sign_size, lay.sign_x, lay.sign_y);
        return;
    }
    for (i = BUTTON_READY; i < button; i++) {
        before += HasButton(i);
    }
    MenuPieceBegin(x - OUTER, BUTTONS_Y - OUTER, lay.size, lay.x + before * lay.step_x, lay.y + before * lay.step_y);
}

static void ButtonPlaceEnd(void) {
    if (lay.on) {
        MenuPieceEnd();
    }
}

/*
 * WHAT IT DOES: Draws the course, and the buttons this player has.
 * HOW: The course is one of the plates of the course menu, by its place in that menu's list. READY has
 *   a green edge while he is.
 */
static void ButtonsDraw(s32 takes) {
    const SpriteSheet *sheet = MemoryAddress(loaded_blocks[SLOT_COURSES]);
    static const s16 xs[BUTTONS] = { COURSE_X, READY_X, START_X, LEAVE_X };
    static const char *const words[BUTTONS] = { NULL, "READY", "START", "LEAVE" };
    char text[20];
    s32 on;
    s32 i;

    for (i = 0; i < BUTTONS; i++) {
        if (HasButton(i) && net_lobby.asks == 0 && takes != 0 && MachineTapGoes(TAP_BUTTONS + i)) {
            net_lobby.row = ON_BUTTONS;
            net_lobby.button = i;
        }
    }
    on = net_lobby.row == ON_BUTTONS ? net_lobby.button : -1;
    for (i = 0; i < 8 && course_lists[3][i] != net_lobby.lobby.course; i++) {
    }
    ButtonPlaceBegin(BUTTON_COURSE, COURSE_X);
    if (on == BUTTON_COURSE) {
        SheetSpriteDrawLit(COURSE_X, BUTTONS_Y, sheet, SPRITE_COURSE_LIT, FULL, FULL, 0, BRIGHT, 0);
    }
    SheetSpriteDraw(COURSE_X, BUTTONS_Y, sheet, i == 0 ? SPRITE_FIRST_COURSE : i + SPRITE_COURSE_LIT, FULL, FULL, 0, 0);
    ButtonPlaceEnd();
    for (i = BUTTON_READY; i < BUTTONS; i++) {
        if (HasButton(i)) {
            ButtonPlaceBegin(i, xs[i]);
            ButtonDraw(xs[i], words[i], on == i, i != BUTTON_START || MachineNetReady() == NET_READY);
            ButtonPlaceEnd();
        }
    }
    if (Me()->ready) {
        ButtonPlaceBegin(BUTTON_READY, READY_X);
        BoxFill(READY_X, BUTTONS_Y, BUTTON_WIDTH, 2, 0, 230, 70);
        BoxFill(READY_X, BUTTONS_Y + 14, BUTTON_WIDTH, 2, 0, 230, 70);
        BoxFill(READY_X, BUTTONS_Y, 2, 16, 0, 230, 70);
        BoxFill(READY_X + BUTTON_WIDTH - 2, BUTTONS_Y, 2, 16, 0, 230, 70);
        ButtonPlaceEnd();
    }
    sprintf(text, "TRACK %d LAPS", net_lobby.lobby.laps);
    if (net_lobby.lobby.laps == 1) {
        text[11] = 0;
    }
    if (lay.upright) {
        AsciiTextDraw(-(s32)strlen(text) * 4, TRACK_Y + 2, (const u8 *)text, 0, BRIGHT);
    } else if (lay.on) {
        MenuPieceBegin(COURSE_X, TRACK_Y, ONE, lay.sign_x + SIGN_WIDTH * lay.sign_size / ONE + GAP, lay.sign_y + GAP);
        AsciiTextDraw(COURSE_X, TRACK_Y, (const u8 *)text, 0, BRIGHT);
        MenuPieceEnd();
    } else {
        AsciiTextDraw(COURSE_X, TRACK_Y, (const u8 *)text, 0, BRIGHT);
    }
    if (net_lobby.asks != 0) {
        return;
    }
    for (i = 0; i < BUTTONS; i++) {
        if (HasButton(i)) {
            ButtonPlaceBegin(i, xs[i]);
            if (lay.on) {
                MachineTap(TAP_BUTTONS + i, on == i ? 0 : 0x0400, takes, xs[i] - 6, BUTTONS_Y - 6, (i == BUTTON_COURSE ? COURSE_WIDTH : BUTTON_WIDTH) + 12, i == BUTTON_COURSE ? 26 : 28);
            } else {
                MachineTap(TAP_BUTTONS + i, on == i ? 0 : 0x0400, takes, xs[i] - 2, BUTTONS_Y - 6, (i == BUTTON_COURSE ? COURSE_WIDTH : BUTTON_WIDTH) + 4, 30);
            }
            ButtonPlaceEnd();
        }
    }
    MachineTapBack(takes != 0);
}

/*
 * WHAT IT DOES: Draws the question whether to leave.
 */
static void QuestionDraw(s32 takes) {
    static const char *const answers[2] = { "YES", "NO" };
    s32 pitch = lay.on && lay.ask_pitch > 20 ? lay.ask_pitch : 20;
    s32 height = (40 + 2 * pitch + 15) & ~15;
    s32 i;

    if (lay.on) {
        MenuPieceBegin(-ASK_WIDTH / 2, height / 2 - 40, lay.ask_size, -(ASK_WIDTH / 2 * lay.ask_size / ONE), 0);
    }
    NetWindowDraw(-128, -40, 256, height, SLOT_WINDOW, BRIGHT);
    NetTextMiddle(0, -34, "LEAVE THE GAME", 0, BRIGHT, NET_COLOUR_ON);
    if (net_lobby.lobby.me == 0) {
        NetLineMiddle(0, -14, "IT ENDS FOR ALL PLAYERS", 0, BRIGHT);
    }
    for (i = 0; i < 2; i++) {
        NetTextMiddle(0, i * pitch + (pitch - 20) / 2, answers[i], 1, i == net_lobby.answer ? BRIGHT : DIM, NET_COLOUR_ON);
    }
    net_lobby.answer = TapRows(2, net_lobby.answer, -64, -2, pitch, 128, takes);
    if (lay.on) {
        MenuPieceEnd();
    }
    MachineTapBack(takes != 0);
}

static void NetLobbyDraw(void *unused) {
    s32 takes = net_lobby.takes;
    s32 i;

    ShiftBegin();
    for (i = 0; i < NET_PLAYERS; i++) {
        CardDraw(i, takes);
    }
    NetTextMiddle(0, TITLE_Y, LineText(), 1, BRIGHT, NET_COLOUR_ON);
    MarksDraw();
    ShiftEnd();
    ButtonsDraw(takes);
    if (net_lobby.asks != 0) {
        QuestionDraw(takes);
    }
}

static void NetLobbyUpdate(Object *o) {
    s32 ready;
    s32 i;

    net_lobby.ticks = (net_lobby.ticks + 1) % TICKS(160);
    net_lobby.takes = current_task->fade == 0 ? TAP_TAKES : 0;
    for (i = 0; i < NET_PLAYERS; i++) {
        ready = net_lobby.lobby.player[i].there && net_lobby.lobby.player[i].ready;
        if (ready && !net_lobby.told[i] && i != net_lobby.lobby.me) {
            SoundPlay(SND_OK, VOLUME);
        }
        net_lobby.told[i] = ready;
    }
    LayFind(net_lobby.lobby.me == 0 ? 3 : 2);
    net_lobby.turn += TickStep(SPIN);
    net_lobby.turn &= TURN_MASK;
    DrawQueueAdd(&back_draw_list, GroundsDraw, NULL);
    DrawQueueAdd(scene_draw_lists, BoardsDraw, NULL);
    DrawQueueAdd(&front_draw_list, NetLobbyDraw, NULL);
}

static void NetLobbyInit(Object *o) {
    ObjectSetUpdate(o, NetLobbyUpdate);
}

/*
 * WHAT IT DOES: Sets the lobby up.
 * Entry: nothing. Exit: nothing; the next tick runs NetLobbyRun.
 */
void NetLobbySetup(void) {
    Xform tip;
    Xform lean;

    SongPlay(1);
    ViewsReset();
    ViewOpenWithAngle(0, 160, 120, 288, 208, 320, 240, 1.3333334f, ANGLE, 4000);
    cameras[0].update = OrbitViewRun;
    memset(&cameras[0].eye, 0, sizeof(cameras[0].eye));
    cameras[0].pitch = 0;
    cameras[0].yaw = 0;
    cameras[0].nearer = AWAY;
    draw_wait_length = 0;
    FileLoad(FILE_MENU_WINDOWS, SLOT_SPRITES);
    FileLoad(FILE_PANEL_SPRITES, SLOT_ICONS);
    FileLoad(FILE_BIG_LETTERS, 34);
    FileLoad(FILE_NARROW_LETTERS, 35);
    FileLoad(FILE_MAIN_MENU_SPRITES, SLOT_COURSES);
    FileLoad(FILE_BOARD_MENU_SPRITES, SLOT_BOARDS);
    FileLoad(FILE_BOARD_MODELS, SLOT_MODELS);
    FileLoad(FILE_BOARD_DESIGNS, SLOT_DESIGNS);
    FileLoad(FILE_MESSAGE_WINDOW, SLOT_WINDOW);
    FileLoad(FILE_MENU_BACKGROUND, 38);
    ObjectListInit(0);
    ObjectMake(MenuBackgroundInit, 0, 94);
    ObjectMake(NetLobbyInit, 0, 100);
    current_task->fade = BLACK;
    screen_dark = BLACK;
    screen_fades_white = 0;
    scene_signal = 0;
    memset(&net_lobby, 0, sizeof(net_lobby));
    net_lobby.button = BUTTON_READY;
    if (back_from_boards) {
        back_from_boards = 0;
        net_lobby.row = ON_BUTTONS;
    }
    TurnYX(&tip, 0x400, 0x280);
    TurnZ(&lean, 0xE00);
    tip.x = tip.y = tip.z = 0;
    lean.x = lean.y = lean.z = 0;
    XformJoin(&tip, &lean, &net_lobby.slant);
    MachineNetLobby(&net_lobby.lobby);
    TaskSetStep(NetLobbyRun, 0);
    ObjectsRun();
}

static s32 Pressed(s32 buttons) {
    return (buttons_pressed[0] & buttons) != 0;
}

static void Go(s32 where) {
    net_lobby.goes = where;
    if (where != NET_GOES_TO_BOARDS) {
        SongStop(8);
    }
    TaskSetStep(NetLobbyLeave, 0);
}

/*
 * WHAT IT DOES: Leaves, but asks first when others are there.
 */
static void Ask(void) {
    SoundPlay(SND_CHOOSE, VOLUME);
    if (net_lobby.lobby.players < 2) {
        MachineNetLeave();
        Go(NET_GOES_OUT);
        return;
    }
    net_lobby.asks = 1;
    net_lobby.answer = 0;
}

/*
 * WHAT IT DOES: Which way left or right goes in this tick; held they repeat, as on the game's own screens.
 * Entry: nothing. Exit: -1, 0 or 1.
 */
static s32 StepNow(void) {
    s32 step = 0;

    if (!(buttons_held[0] & (PRESS_LEFT | PRESS_RIGHT))) {
        net_lobby.held = 0;
    } else {
        if (Pressed(PRESS_LEFT | PRESS_RIGHT) || HELD_REPEATS(net_lobby.held, 11, 4)) {
            step = (buttons_held[0] & PRESS_LEFT) ? -1 : 1;
        }
        net_lobby.held = net_lobby.held < TICKS(1000) ? net_lobby.held + 1 : TICKS(12);
    }
    return step;
}

/*
 * WHAT IT DOES: Goes on to the next rider nobody else has.
 * HOW: The hidden one has only his own three boards, and nobody else has those: the kind stays.
 */
static void RiderNext(s32 step) {
    s32 rider = Me()->character;
    s32 board = Me()->board;

    do {
        rider = (rider + step + NET_RIDERS) % NET_RIDERS;
    } while (IsTaken(rider));
    if (rider != Me()->character) {
        SoundPlay(SND_MOVE, VOLUME);
        Choose(rider, MachineNetBoard(rider, board), 0);
    }
}

/*
 * WHAT IT DOES: Goes to the board menu.
 * HOW: The others are told first that this player is not ready, so that no race begins meanwhile.
 */
static void BoardsOpen(void) {
    SoundPlay(SND_OK, VOLUME);
    Choose(Me()->character, Me()->board, 0);
    back_from_boards = 1;
    Go(NET_GOES_TO_BOARDS);
}

/*
 * WHAT IT DOES: Says that this player is ready, which his rider confirms, or that he is not.
 * HOW: The host's cursor goes on to START then.
 */
static void ReadyTurn(void) {
    s32 rider = Me()->character;
    s32 i;

    if (Me()->ready) {
        SoundPlay(SND_CHOOSE, VOLUME);
        Choose(rider, Me()->board, 0);
        return;
    }
    for (i = 0; i < NET_RIDERS && rider_row[i] != rider; i++) {
    }
    SoundPlay(rider_voices[i < NET_RIDERS ? i : 0], VOLUME);
    Choose(rider, Me()->board, 1);
    if (net_lobby.lobby.me == 0) {
        net_lobby.row = ON_BUTTONS;
        net_lobby.button = BUTTON_START;
    }
}

/*
 * WHAT IT DOES: Starts the race, if all are ready; whoever has not said that he is says so with this.
 */
static void Start(void) {
    if (!Me()->ready) {
        ReadyTurn();
    } else {
        SoundPlay(MachineNetStart() ? SND_OK : SND_CHOOSE, VOLUME);
    }
}

/*
 * WHAT IT DOES: Runs the row of buttons.
 */
static void ButtonsRun(void) {
    s32 step = Pressed(PRESS_LEFT) ? -1 : Pressed(PRESS_RIGHT) ? 1 : 0;
    s32 button;

    if (!HasButton(net_lobby.button)) {
        net_lobby.button = BUTTON_READY;
    }
    if (step != 0) {
        for (button = net_lobby.button + step; button >= 0 && button < BUTTONS && !HasButton(button); button += step) {
        }
        if (button >= 0 && button < BUTTONS) {
            net_lobby.button = button;
            SoundPlay(SND_MOVE, VOLUME);
        }
    }
    if (Pressed(BTN_A | BTN_START)) {
        switch (net_lobby.button) {
        case BUTTON_COURSE:
            SoundPlay(SND_OK, VOLUME);
            MachineNetSet(net_lobby.lobby.course, net_lobby.lobby.laps, net_lobby.lobby.boxes_off, net_lobby.lobby.coins_off, 1);
            Go(NET_GOES_TO_COURSES);
            break;
        case BUTTON_READY:
            ReadyTurn();
            break;
        case BUTTON_START:
            Start();
            break;
        case BUTTON_LEAVE:
            Ask();
            break;
        }
    }
}

/*
 * WHAT IT DOES: Runs the player's own card: left and right change the rider, A goes on to the board and there opens its menu.
 */
static void CardRun(void) {
    s32 step = StepNow();

    if (step != 0 && net_lobby.row == ON_RIDER) {
        RiderNext(step);
    } else if (Pressed(BTN_A)) {
        if (net_lobby.row == ON_BOARD) {
            BoardsOpen();
        } else {
            SoundPlay(SND_OK, VOLUME);
            net_lobby.row = ON_BOARD;
        }
    } else if (Pressed(BTN_START)) {
        if (net_lobby.lobby.me == 0) {
            Start();
        } else {
            ReadyTurn();
        }
    }
}

/*
 * WHAT IT DOES: Runs the question whether to leave.
 */
static void QuestionRun(void) {
    s32 old = net_lobby.answer;

    if (Pressed(PRESS_UP)) {
        net_lobby.answer = 0;
    } else if (Pressed(PRESS_DOWN)) {
        net_lobby.answer = 1;
    }
    if (old != net_lobby.answer) {
        SoundPlay(SND_MOVE, VOLUME);
    }
    if (Pressed(BTN_B)) {
        SoundPlay(SND_CHOOSE, VOLUME);
        net_lobby.asks = 0;
    } else if (Pressed(BTN_A | BTN_START)) {
        SoundPlay(SND_OK, VOLUME);
        net_lobby.asks = 0;
        if (net_lobby.answer == 0) {
            MachineNetLeave();
            Go(NET_GOES_OUT);
        }
    }
}

/*
 * WHAT IT DOES: Runs the lobby.
 * HOW: The race begins for everyone when the host's start comes, whatever he is doing here.
 *   Up and down go between the rider, the board and the buttons. B asks whether to leave,
 *   wherever the cursor is; one who is alone just leaves.
 * Entry: nothing. Exit: nothing.
 */
void NetLobbyRun(void) {
    s32 state = MachineNetState();

    MachineKeysBack();
    if (state != NET_OFF) {
        MachineNetLobby(&net_lobby.lobby);
    }
    if (state == NET_RACE) {
        Go(NET_GOES_TO_RACE);
    } else if (state != NET_LOBBY) {
        Go(NET_GOES_OUT);
    } else if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 0);
    } else if (net_lobby.asks != 0) {
        QuestionRun();
    } else if (Pressed(BTN_B)) {
        Ask();
    } else if (net_lobby.row != ON_BUTTONS && Pressed(PRESS_DOWN)) {
        SoundPlay(SND_MOVE, VOLUME);
        net_lobby.row++;
        net_lobby.button = BUTTON_READY;
    } else if (net_lobby.row != ON_RIDER && Pressed(PRESS_UP)) {
        SoundPlay(SND_MOVE, VOLUME);
        net_lobby.row--;
    } else if (net_lobby.row != ON_BUTTONS) {
        CardRun();
    } else {
        ButtonsRun();
    }
    view_now = &cameras[0];
    view_now->update();
    ObjectsRun();
}

/*
 * WHAT IT DOES: Leaves the lobby: fades out, frees its files and wakes the flow.
 * Entry: nothing. Exit: nothing; scene_signal says where to.
 */
void NetLobbyLeave(void) {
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
        scene_signal = net_lobby.goes;
        TaskResume(2);
        TaskEnd(4);
    }
}
