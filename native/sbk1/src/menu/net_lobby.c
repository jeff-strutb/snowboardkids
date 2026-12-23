/* The lobby of a game over the local network: the four players' panels as on the screen where
 * the riders are chosen, the row of faces, and a row with the course, START and LEAVE. All of
 * it is drawn from what the host says (MachineNetLobby), so everyone sees the same.
 *
 * A player's cursor on the faces is his rider: no two can have the same. A takes him, and
 * that is being ready; B gives him back. The host chooses the course, on the game's own
 * screen for that, and starts the race once all are ready. */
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

#define SLOT_ICONS 31
#define SLOT_SPRITES 33
#define SLOT_COURSES 36
#define SLOT_WINDOW 41

/* the sprites of the screen where the riders are chosen (rider_choice.c) */
#define SPRITE_PANEL_RIGHT 12
#define SPRITE_MARK 13
#define SPRITE_PANEL_LEFT 35
#define SPRITE_PANEL_MIDDLE 36
#define SPRITE_STAR 37
#define SPRITE_HALF_STAR 38
#define SPRITE_FACE 0x37
#define SPRITE_FACE_SMILE 0x3D
#define SPRITE_FACE_TAKEN 0x41  /* these in the icons */
#define SPRITE_NOBODY 0x90
#define SPRITE_NAME 0x91
#define SPRITE_COURSE_LIT 0x12  /* the course menu's cursor, and its plates with the names */
#define SPRITE_FIRST_COURSE 0x1C
#define HIDDEN_RIDER 5

#define FACES_X (-96)
#define FACES_Y 25
#define HANDS_Y (FACES_Y - 8)
#define LINE_Y 60
#define BUTTONS_Y 78
#define COURSE_X (-140)
#define COURSE_WIDTH 116
#define START_X (-8)
#define LEAVE_X 72
#define BUTTON_WIDTH 64
#define MARK_X 56
#define MARK_Y 24
#define MARK_TIME TICKS(6)      /* it comes down on the panel from so far off */

enum { ON_FACES, ON_BUTTONS };
enum { BUTTON_COURSE, BUTTON_START, BUTTON_LEAVE };

static struct {
    u8 row;                     /* ON_FACES or ON_BUTTONS */
    u8 button;
    u8 asks;                    /* 1 while it asks whether to leave */
    u8 answer;                  /* 0 yes, 1 no */
    u8 goes;                    /* where to, NET_GOES_ */
    s16 ticks;
    s32 takes;                  /* what a tap presses: 0 while it fades */
    s16 held;                   /* how long left or right has been, in ticks */
    s16 mark[NET_PLAYERS];      /* ticks a player has been ready */
    NetLobby lobby;             /* as it is in this tick */
} net_lobby;

extern u8 net_own_rider;
extern u16 rider_row[6];        /* the riders in the order of rider_voices */
extern s16 rider_voices[6];     /* what each says when chosen */
extern u8 rider_gifts[][3];     /* each rider's three gifts, in half stars */
extern u16 rider_ages[];
extern u16 rider_hand_sprites[4][4];
extern u8 draw_wait_length;
extern s16 screen_dark;
extern u8 screen_fades_white;
extern s32 scene_signal;
extern u8 frames_free;
extern u8 drawing_off;
extern s32 buttons_held[4];
extern s32 buttons_pressed[4];
extern MenuTask *current_task;

static const s16 panel_x[NET_PLAYERS] = { -136, -136, 4, 4 };
static const s16 panel_y[NET_PLAYERS] = { -104, -44, -104, -44 };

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
 * WHAT IT DOES: Draws a gift as stars, two half ones to a star.
 */
static void StarsDraw(s32 x, s32 y, s32 halves) {
    const SpriteSheet *sheet = MemoryAddress(loaded_blocks[SLOT_SPRITES]);

    for (; halves >= 2; halves -= 2) {
        SheetSpriteDraw(x, y, sheet, SPRITE_STAR, FULL, FULL, 0, 0);
        x += 12;
    }
    if (halves != 0) {
        SheetSpriteDraw(x, y, sheet, SPRITE_HALF_STAR, FULL, FULL, 0, 0);
    }
}

/*
 * WHAT IT DOES: Draws a player's panel: his rider with his ways, the machine he plays on, and
 *   the mark once he is ready. An empty place is dim.
 * Entry: the player. Exit: nothing.
 */
static void PanelDraw(s32 number) {
    const SpriteSheet *sheet = MemoryAddress(loaded_blocks[SLOT_SPRITES]);
    const SpriteSheet *icons = MemoryAddress(loaded_blocks[SLOT_ICONS]);
    const NetPlayer *player = &net_lobby.lobby.player[number];
    s32 x = panel_x[number];
    s32 y = panel_y[number];
    s32 bright = player->there ? BRIGHT : PLACE_EMPTY;
    const char *who;
    char text[8];
    s32 size;
    s32 rider;

    SheetSpriteDrawLit(x, y, sheet, SPRITE_PANEL_LEFT, FULL, FULL, 0, bright, number + 1);
    SheetSpriteDrawLit(x + 64, y, sheet, SPRITE_PANEL_MIDDLE, FULL, FULL, 0, bright, number + 1);
    SheetSpriteDrawLit(x + 128, y, sheet, SPRITE_PANEL_RIGHT, FULL, FULL, 0, bright, number + 1);
    sprintf(text, "%d", number + 1);
    AsciiTextDraw(x + 50, y + 2, (const u8 *)text, 0, bright);
    if (!player->there) {
        SheetSpriteDrawLit(x + 2, y + 20, icons, SPRITE_NOBODY, FULL, FULL, 0, 0xF0, 0);
        return;
    }
    rider = player->character;
    who = number == net_lobby.lobby.me ? "YOU" : NetMachineName(player->machine);
    AsciiTextDraw(x + 128 - (s32)strlen(who) * 8, y + 2, (const u8 *)who, 0, BRIGHT);
    if (player->ready) {
        SheetSpriteDrawFull(x + 6, y + 13, icons, SPRITE_FACE_TAKEN + rider, 0, BRIGHT);
    } else {
        SheetSpriteDrawFull(x + 6, y + 13, sheet, rider + (net_lobby.ticks % TICKS(20) < TICKS(11) ? SPRITE_FACE : SPRITE_FACE_SMILE), 0, BRIGHT);
    }
    SheetSpriteDraw(x + 2, y + 40, icons, SPRITE_NAME + rider, FULL, FULL, 0, 0);
    if (rider == HIDDEN_RIDER) {
        sprintf(text, "??");
    } else {
        sprintf(text, "%d", rider_ages[rider]);
    }
    AsciiTextDraw(x + 112, y + 13, (const u8 *)text, 0, BRIGHT);
    StarsDraw(x + 93, y + 22, rider_gifts[rider][0]);
    StarsDraw(x + 93, y + 34, rider_gifts[rider][1]);
    StarsDraw(x + 93, y + 46, rider_gifts[rider][2]);
    if (net_lobby.mark[number] != 0) {
        size = FULL + (MARK_TIME - net_lobby.mark[number]) * FULL / MARK_TIME;
        SheetSpriteDraw(x + MARK_X - (size - FULL), y + MARK_Y - (size - FULL) / 2, sheet, SPRITE_MARK, size, size, 0, 0);
    }
}

/*
 * WHAT IT DOES: Draws the row of faces with every player's hand on his, and tells what of it
 *   can be tapped.
 * HOW: A rider who is taken cannot be. While this player is ready a tap on another first
 *   gives his own back (B), and then that one is his.
 */
static void FacesDraw(s32 takes) {
    const NetPlayer *player;
    s32 own = Me()->character;
    s32 taken;
    s32 way;
    s32 i;

    for (i = 0; i < NET_RIDERS; i++) {
        taken = FALSE;
        for (player = net_lobby.lobby.player; player < &net_lobby.lobby.player[NET_PLAYERS]; player++) {
            if (player->there && player->ready && player->character == i) {
                taken = TRUE;
            }
        }
        if (taken) {
            SheetSpriteDrawFull(FACES_X + i * 32, FACES_Y, MemoryAddress(loaded_blocks[SLOT_ICONS]), SPRITE_FACE_TAKEN + i, 0, DIM);
        } else {
            SheetSpriteDrawFull(FACES_X + i * 32, FACES_Y, MemoryAddress(loaded_blocks[SLOT_SPRITES]),
                                i + (net_lobby.ticks % TICKS(20) < TICKS(10) ? SPRITE_FACE : SPRITE_FACE_SMILE), 0, BRIGHT);
        }
        if (net_lobby.asks == 0 && !IsTaken(i)) {
            if (takes != 0 && i != own && !Me()->ready && MachineTapGoes(i)) {     /* (he is chosen at once) */
                net_lobby.row = ON_FACES;
                if (net_own_rider != i) {
                    net_own_rider = i;
                    MachineNetChoose(i, NET_BOARD, 0);
                }
            }
            way = 0;
            if (net_lobby.row != ON_FACES) {
                way = 0x0800;
            } else if (Me()->ready) {
                way = i != own ? BTN_B : 0;
            } else if (i != own) {
                way = i < own ? 0x0200 : 0x0100;
            }
            MachineTap(i, way, Me()->ready && i == own ? 0 : takes, FACES_X + i * 32, HANDS_Y, 32, 48);
        }
    }
    for (i = 0; i < NET_PLAYERS; i++) {
        player = &net_lobby.lobby.player[i];
        if (player->there) {
            way = net_lobby.ticks % TICKS(32);
            way = way < TICKS(16) ? way : TICKS(32) - way;
            SheetSpriteDrawLit(FACES_X + player->character * 32, HANDS_Y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), rider_hand_sprites[i][0], FULL, FULL, 0,
                               player->ready ? BRIGHT : BRIGHT - way * 9 * 30 / tick_hz, 0);
        }
    }
}

/*
 * WHAT IT DOES: What the line over the buttons says.
 */
static const char *LineText(void) {
    s32 host = net_lobby.lobby.me == 0;

    if (net_lobby.lobby.players < 2) {
        return "WAITING FOR PLAYERS TO JOIN";
    }
    if (!Me()->ready) {
        return "CHOOSE YOUR RIDER";
    }
    if (host) {
        return MachineNetReady() == NET_READY ? "EVERYONE IS READY" : "WAITING FOR THE OTHERS";
    }
    return net_lobby.lobby.choosing ? "THE HOST IS CHOOSING THE COURSE" : "WAITING FOR THE HOST TO START";
}

/*
 * WHAT IT DOES: Draws one of the two buttons with words.
 * Entry: its x, its word, whether the cursor is on it, whether it can be taken.
 */
static void ButtonDraw(s32 x, const char *text, s32 on, s32 can) {
    s32 bright = on ? BRIGHT : DIM;

    NetWindowDraw(x, BUTTONS_Y, BUTTON_WIDTH, 16, SLOT_WINDOW, bright);
    NetTextMiddle(x + BUTTON_WIDTH / 2, BUTTONS_Y, text, 1, can ? bright : 0x40, on ? NET_COLOUR_ON : NET_COLOUR_OFF);
}

/*
 * WHAT IT DOES: Draws the course, and the buttons this player has.
 * HOW: The course is one of the plates of the course menu, by its place in that menu's list.
 */
static void ButtonsDraw(s32 takes) {
    const SpriteSheet *sheet = MemoryAddress(loaded_blocks[SLOT_COURSES]);
    static const s16 xs[3] = { COURSE_X, START_X, LEAVE_X };
    static const s16 widths[3] = { COURSE_WIDTH, BUTTON_WIDTH, BUTTON_WIDTH };
    s32 host = net_lobby.lobby.me == 0;
    s32 on;
    s32 i;

    for (i = host ? BUTTON_COURSE : BUTTON_LEAVE; i <= BUTTON_LEAVE; i++) {
        if (net_lobby.asks == 0 && takes != 0 && MachineTapGoes(NET_RIDERS + i)) {
            net_lobby.row = ON_BUTTONS;
            net_lobby.button = i;
        }
    }
    on = net_lobby.row == ON_BUTTONS ? net_lobby.button : -1;
    for (i = 0; i < 8 && course_lists[3][i] != net_lobby.lobby.course; i++) {
    }
    if (on == BUTTON_COURSE) {
        SheetSpriteDrawLit(COURSE_X, BUTTONS_Y, sheet, SPRITE_COURSE_LIT, FULL, FULL, 0, BRIGHT, 0);
    }
    SheetSpriteDraw(COURSE_X, BUTTONS_Y, sheet, i == 0 ? SPRITE_FIRST_COURSE : i + SPRITE_COURSE_LIT, FULL, FULL, 0, 0);
    if (host) {
        ButtonDraw(START_X, "START", on == BUTTON_START, MachineNetReady() == NET_READY);
    }
    ButtonDraw(LEAVE_X, "LEAVE", on == BUTTON_LEAVE, TRUE);
    NetLineMiddle(0, LINE_Y, LineText(), 0, BRIGHT);
    if (net_lobby.asks != 0) {
        return;
    }
    for (i = host ? BUTTON_COURSE : BUTTON_LEAVE; i <= BUTTON_LEAVE; i++) {
        MachineTap(NET_RIDERS + i, net_lobby.row != ON_BUTTONS ? 0x0400 : i < on ? 0x0200 : i > on ? 0x0100 : 0, takes, xs[i] - 4, BUTTONS_Y - 6, widths[i] + 8, 32);
    }
    MachineTapBack(takes != 0);
}

/*
 * WHAT IT DOES: Draws the question whether to leave.
 */
static void QuestionDraw(s32 takes) {
    static const char *const answers[2] = { "YES", "NO" };
    s32 i;

    NetWindowDraw(-128, -40, 256, 80, SLOT_WINDOW, BRIGHT);
    NetTextMiddle(0, -34, "LEAVE THE GAME", 0, BRIGHT, NET_COLOUR_ON);
    if (net_lobby.lobby.me == 0) {
        NetLineMiddle(0, -14, "IT ENDS FOR ALL PLAYERS", 0, BRIGHT);
    }
    for (i = 0; i < 2; i++) {
        NetTextMiddle(0, i * 20, answers[i], 1, i == net_lobby.answer ? BRIGHT : DIM, NET_COLOUR_ON);
    }
    net_lobby.answer = TapRows(2, net_lobby.answer, -64, -2, 20, 128, takes);
    MachineTapBack(takes != 0);
}

static void NetLobbyDraw(void *unused) {
    s32 takes = net_lobby.takes;
    s32 i;

    for (i = 0; i < NET_PLAYERS; i++) {
        PanelDraw(i);
    }
    FacesDraw(takes);
    ButtonsDraw(takes);
    if (net_lobby.asks != 0) {
        QuestionDraw(takes);
    }
}

static void NetLobbyUpdate(Object *o) {
    s32 i;

    net_lobby.ticks = (net_lobby.ticks + 1) % TICKS(160);
    net_lobby.takes = current_task->fade == 0 ? TAP_TAKES : 0;
    for (i = 0; i < NET_PLAYERS; i++) {
        if (!net_lobby.lobby.player[i].there || !net_lobby.lobby.player[i].ready) {
            net_lobby.mark[i] = 0;
        } else if (net_lobby.mark[i] < MARK_TIME) {
            net_lobby.mark[i]++;
            if (net_lobby.mark[i] == MARK_TIME && i != net_lobby.lobby.me) {
                SoundPlay(SND_OK, VOLUME);
            }
        }
    }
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
    SongPlay(1);
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    FileLoad(FILE_MENU_WINDOWS, SLOT_SPRITES);
    FileLoad(FILE_PANEL_SPRITES, SLOT_ICONS);
    FileLoad(FILE_BIG_LETTERS, 34);
    FileLoad(FILE_NARROW_LETTERS, 35);
    FileLoad(FILE_MAIN_MENU_SPRITES, SLOT_COURSES);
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
    net_lobby.button = BUTTON_LEAVE;
    MachineNetLobby(&net_lobby.lobby);
    TaskSetStep(NetLobbyRun, 0);
    ObjectsRun();
}

static s32 Pressed(s32 buttons) {
    return (buttons_pressed[0] & buttons) != 0;
}

static void Go(s32 where) {
    net_lobby.goes = where;
    SongStop(8);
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
 * WHAT IT DOES: Runs the choosing of the rider.
 * HOW: Left and right go to the next one nobody else has; held they repeat, as on the
 *   game's own screen. Once he is taken he has to be given back first.
 */
static void FacesRun(void) {
    s32 rider = Me()->character;
    s32 step = 0;
    s32 i;

    if (!(buttons_held[0] & (PRESS_LEFT | PRESS_RIGHT))) {
        net_lobby.held = 0;
    } else {
        if (Pressed(PRESS_LEFT | PRESS_RIGHT) || HELD_REPEATS(net_lobby.held, 11, 4)) {
            step = (buttons_held[0] & PRESS_LEFT) ? -1 : 1;
        }
        net_lobby.held = net_lobby.held < TICKS(1000) ? net_lobby.held + 1 : TICKS(12);
    }
    if (Me()->ready) {
        return;
    }
    if (step != 0) {
        rider += step;
        while (rider >= 0 && rider < NET_RIDERS && IsTaken(rider)) {
            rider += step;
        }
        if (rider >= 0 && rider < NET_RIDERS) {
            SoundPlay(SND_MOVE, VOLUME);
            net_own_rider = rider;
            MachineNetChoose(rider, NET_BOARD, 0);
        }
        return;
    }
    if (Pressed(BTN_A | BTN_START)) {
        for (i = 0; i < NET_RIDERS && rider_row[i] != rider; i++) {
        }
        SoundPlay(rider_voices[i < NET_RIDERS ? i : 0], VOLUME);
        net_own_rider = rider;
        MachineNetChoose(rider, NET_BOARD, 1);
        /* (what comes next is there: for the host the start, for the others nothing) */
        if (net_lobby.lobby.me == 0) {
            net_lobby.row = ON_BUTTONS;
            net_lobby.button = BUTTON_START;
        }
    }
}

/*
 * WHAT IT DOES: Starts the race, if all are ready.
 */
static void Start(void) {
    SoundPlay(MachineNetStart() ? SND_OK : SND_CHOOSE, VOLUME);
}

/*
 * WHAT IT DOES: Runs the row of buttons. A guest has LEAVE alone.
 */
static void ButtonsRun(void) {
    s32 host = net_lobby.lobby.me == 0;
    s32 old = net_lobby.button;

    if (!host) {
        net_lobby.button = BUTTON_LEAVE;
    } else if (Pressed(PRESS_LEFT) && net_lobby.button > BUTTON_COURSE) {
        net_lobby.button--;
    } else if (Pressed(PRESS_RIGHT) && net_lobby.button < BUTTON_LEAVE) {
        net_lobby.button++;
    }
    if (old != net_lobby.button) {
        SoundPlay(SND_MOVE, VOLUME);
    }
    if (Pressed(BTN_A | BTN_START)) {
        switch (net_lobby.button) {
        case BUTTON_COURSE:
            SoundPlay(SND_OK, VOLUME);
            MachineNetSet(net_lobby.lobby.course, net_lobby.lobby.laps, net_lobby.lobby.boxes_off, net_lobby.lobby.coins_off, 1);
            Go(NET_GOES_TO_COURSES);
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
 *   Up and down go between the faces and the buttons. B gives the rider back, and without
 *   one asks whether to leave, wherever the cursor is; one who is alone just leaves.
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
        if (Me()->ready) {
            SoundPlay(SND_CHOOSE, VOLUME);
            net_lobby.row = ON_FACES;
            MachineNetChoose(Me()->character, NET_BOARD, 0);
        } else {
            Ask();
        }
    } else if (net_lobby.row == ON_FACES && Pressed(PRESS_DOWN)) {
        SoundPlay(SND_MOVE, VOLUME);
        net_lobby.row = ON_BUTTONS;
        net_lobby.button = net_lobby.lobby.me == 0 ? BUTTON_COURSE : BUTTON_LEAVE;
    } else if (net_lobby.row == ON_BUTTONS && Pressed(PRESS_UP)) {
        SoundPlay(SND_MOVE, VOLUME);
        net_lobby.row = ON_FACES;
    } else if (net_lobby.row == ON_FACES) {
        FacesRun();
    } else {
        ButtonsRun();
    }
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
