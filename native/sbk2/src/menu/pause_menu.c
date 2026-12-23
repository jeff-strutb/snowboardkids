/* The pause menu, which the cartridge has not: what each control is for every player, the window, and
 * the ways out. Escape or a controller's View button opens it on any screen, START in a race, and the
 * options' row for the controls.
 *
 * The game stands still under it: the main loop runs no tick, and the picture is the last one again,
 * darker (PictureBuildPaused). Only a game over the network goes on, for the others do not wait; there
 * the menu is drawn over what happens, and this player presses nothing.
 *
 * It is made of the options' boxes and letters. What can be chosen is a list of rectangles, for
 * the cursor, the mouse and a finger alike. */
#include "sbk2.h"
#include "menu.h"
#include "net.h"

enum { VIEW = PAUSE_VIEW, VIEW_LAST = 0xFF, PLAYERS = 4, LETTER = 8, LINE = 48 };
enum { LAYER_DARK = 0, LAYER_CELLS = 2, LAYER_WORDS = 3, LAYER_BOXES = 4 };
enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };
enum { REPEAT_AFTER = 20, REPEAT_EVERY = 6 };       /* beats, 60 a second */
enum { DARK = 0xA0 };                               /* how much of the game is taken away, of 0xFF */

/* what can be chosen: the players, the controls, the buttons */
enum { ROWS = 13, ROWS_LEFT = 7 };
enum { ITEM_PLAYER = 0, ITEM_ROW = ITEM_PLAYER + PLAYERS, ITEM_RESUME = ITEM_ROW + ROWS, ITEM_RESTART, ITEM_LEAVE, ITEM_DEFAULTS,
       ITEM_FULL, ITEM_FPS, ITEM_TITLE, ITEM_QUIT, ITEMS, ITEM_NONE = -1 };

/* the places, from the middle of the view */
enum { TITLE_X = -79, TITLE_Y = -112, PLAYER_X = 10, PLAYER_Y = -114, PLAYER_STEP = 36, PLAYER_WIDE = 32, PLAYER_HIGH = 32 };
enum { DEVICE_Y = -91, DEVICE_MOST = 19 };
enum { COLUMN_X = -154, COLUMN_STEP = 158, COLUMN_WIDE = 150 };
enum { ROW_Y = -75, ROW_STEP = 16, ROW_HIGH = 15, CELL_WIDE = 60, CELL_LETTERS = 7 };
enum { BUTTON_Y = 43, BUTTON_STEP = 18, BUTTON_HIGH = 16, HELP_Y = 101 };
/* with more buttons, as in a race, all stands closer together */
enum { BUTTONS_USUAL = 6, CLOSE_ROW_Y = -78, CLOSE_ROW_STEP = 15, CLOSE_BUTTON_Y = 30, CLOSE_BUTTON_STEP = 17 };
enum { TALL_Y = -40, TALL_STEP = 20, TALL_AROUND = 2 };     /* the buttons alone, on a phone without a controller: drawn larger */
enum { MIDDLE_X = 160, MIDDLE_Y = 120 };

/* pictures of FILE_WINDOW_MARKS and FILE_OPTIONS_SHEET, and the boxes' palettes */
enum { MARK_LARGE = 0, BOX_LONG = 0, SNOWMAN = 2 };
enum { BOX_OWN = 0, BOX_ORANGE = 1, BOX_RED = 2, BOX_BLUE = 3 };
enum { TEXT_PLAIN = 0, TEXT_LIT = 2, TEXT_HELP = 3, NAME_PLAIN = 0, NAME_LIT = 2 };       /* and the letters', small and large */

typedef struct Place {
    s32 x;
    s32 y;
    s32 width;
    s32 height;
} Place;

extern Gfx draw_list_start[];
extern Gfx draw_list_fade[];

static struct {
    s32 wanted;             /* it is to open when the step is over */
    s32 open;
    s32 live;               /* the game goes on under it */
    s32 left;               /* the player leaves the game for the title */
    s32 player;             /* whose controls are shown */
    s32 item;               /* what the cursor is on */
    s32 asks;               /* the way out that has asked whether he is sure */
    s32 clock;              /* beats since the cursor moved */
    s32 time;               /* beats a way is held */
    u32 held;
    View view;
} menu;

/* what the players do, in the order it is shown, and which of the console's inputs does it */
static const struct {
    const char *name;
    const char *help;
    s32 input;
} rows[ROWS] = {
    { "Turn Left", "STEER, OR SPIN AS YOU JUMP", CONTROL_STICK_LEFT },
    { "Turn Right", "STEER, OR SPIN AS YOU JUMP", CONTROL_STICK_RIGHT },
    { "Lean Ahead", "LEAN, OR FLIP AS YOU JUMP", CONTROL_STICK_UP },
    { "Lean Back", "LEAN, OR FLIP AS YOU JUMP", CONTROL_STICK_DOWN },
    { "Jump", "HOLD TO CROUCH, LET GO TO JUMP", CONTROL_A },
    { "Shoot", "FIRE WHAT YOU ARE ARMED WITH", CONTROL_Z },
    { "Use Item", "USE THE ITEM YOU CARRY", CONTROL_B },
    { "Grab Up", "HOLD THE BOARD IN THE AIR", CONTROL_C_UP },
    { "Grab Down", "HOLD THE BOARD IN THE AIR", CONTROL_C_DOWN },
    { "Grab Left", "HOLD THE BOARD IN THE AIR", CONTROL_C_LEFT },
    { "Grab Right", "HOLD THE BOARD IN THE AIR", CONTROL_C_RIGHT },
    { "Look Back", "HOLD TO SEE WHO IS BEHIND YOU", CONTROL_R },
    { "Pause", "OPEN THIS MENU IN A RACE", CONTROL_START }
};

/* the players' colours, as their marks have them, and the same darker */
static const u32 player_colours[PLAYERS] = { 0x0083FF, 0xFF52B4, 0x00A300, 0x9C52DE };
static const u32 player_darks[PLAYERS] = { 0x002A62, 0x5A1840, 0x003000, 0x331A55 };

/*
 * WHAT IT DOES: Tells whether the controls are shown: always on a computer, on a phone while it has a controller.
 */
static s32 ControlsThere(void) {
    return MachineWindowKinds() || MachineControlDevice(0) == CONTROL_BY_PAD;
}

/*
 * WHAT IT DOES: Tells whether something can be chosen now.
 */
static s32 ItemThere(s32 item) {
    if (item < ITEM_ROW) {
        return ControlsThere() && item < MachineLocalPlayers();
    }
    switch (item) {
    case ITEM_RESUME:
    case ITEM_FPS:
        return TRUE;
    case ITEM_FULL:
    case ITEM_QUIT:
        return MachineWindowKinds();
    case ITEM_TITLE:
        return !FrontTitleShown();
    case ITEM_RESTART:
        return RaceMayLeave() && !NetRaceOn();
    case ITEM_LEAVE:
        return RaceMayLeave();
    default:
        return ControlsThere();
    }
}

/*
 * WHAT IT DOES: Tells how many buttons come before one.
 */
static s32 ButtonsBefore(s32 item) {
    s32 number;
    s32 i;

    number = 0;
    for (i = ITEM_RESUME; i < item; i++) {
        number += ItemThere(i);
    }
    return number;
}

/*
 * WHAT IT DOES: Tells where something that can be chosen lies.
 * HOW: The buttons stand in two columns below the controls, or one below the other when there are none. Those that are
 *   not there leave no gap.
 * Entry: the item. Exit: its rectangle.
 */
static Place ItemPlace(s32 item) {
    Place place;
    s32 number;
    s32 close;

    if (item < ITEM_ROW) {
        place.x = PLAYER_X + item * PLAYER_STEP;
        place.y = PLAYER_Y;
        place.width = PLAYER_WIDE;
        place.height = PLAYER_HIGH;
        return place;
    }
    close = ButtonsBefore(ITEMS) > BUTTONS_USUAL;
    place.width = COLUMN_WIDE;
    if (item < ITEM_RESUME) {
        number = item - ITEM_ROW;
        place.x = COLUMN_X + number / ROWS_LEFT * COLUMN_STEP;
        place.y = close ? CLOSE_ROW_Y + number % ROWS_LEFT * CLOSE_ROW_STEP : ROW_Y + number % ROWS_LEFT * ROW_STEP;
        place.height = close ? ROW_HIGH - 1 : ROW_HIGH;
        return place;
    }
    number = ButtonsBefore(item);
    place.height = BUTTON_HIGH;
    if (ControlsThere()) {
        place.x = COLUMN_X + (number & 1) * COLUMN_STEP;
        place.y = close ? CLOSE_BUTTON_Y + number / 2 * CLOSE_BUTTON_STEP : BUTTON_Y + number / 2 * BUTTON_STEP;
    } else {
        place.x = -COLUMN_WIDE / 2;
        place.y = TALL_Y + number * TALL_STEP;
    }
    return place;
}

/*
 * WHAT IT DOES: Finds what lies at a place.
 * Entry: the place in the window's dots. Exit: the item, or ITEM_NONE.
 */
static s32 ItemAt(s32 x, s32 y) {
    Place place;
    s32 around;
    s32 i;

    x -= MIDDLE_X;
    y -= MIDDLE_Y;
    around = ControlsThere() ? 0 : TALL_AROUND;
    for (i = 0; i < ITEMS; i++) {
        if (ItemThere(i)) {
            place = ItemPlace(i);
            place.y -= around;
            place.height += 2 * around;
            if (around != 0) {
                MenuRoomBegin(MENU_PAUSE);
                MenuRoomPlace(&place.x, &place.y, &place.width, &place.height);
                MenuRoomEnd();
            }
            if (x >= place.x && x < place.x + place.width && y >= place.y && y < place.y + place.height) {
                return i;
            }
        }
    }
    return ITEM_NONE;
}

/*
 * WHAT IT DOES: Finds the next thing in a direction.
 * HOW: The nearest one that way, where what lies aside counts as farther. Past the last one up or down it goes on at the
 *   other end.
 * Entry: the way in x and y, each -1, 0 or 1. Exit: the item, the same one when there is no other.
 */
static s32 ItemNext(s32 way_x, s32 way_y) {
    Place from;
    Place to;
    s32 along;
    s32 aside;
    s32 far;
    s32 best;
    s32 nearest;
    s32 around;
    s32 i;

    from = ItemPlace(menu.item);
    best = menu.item;
    for (around = 0; around < 2 && best == menu.item; around++) {
        nearest = 0x7FFFFFFF;
        for (i = 0; i < ITEMS; i++) {
            if (i == menu.item || !ItemThere(i)) {
                continue;
            }
            to = ItemPlace(i);
            along = (to.x - from.x) * way_x + (to.y - from.y) * way_y;
            aside = way_x != 0 ? to.y - from.y : (to.x + to.width / 2) - (from.x + from.width / 2);
            aside = aside < 0 ? -aside : aside;
            if (around != 0) {
                along += 0x1000;        /* from the other end */
            }
            if (along <= 0 || (way_x != 0 && (around != 0 || aside > ROW_STEP))) {
                continue;
            }
            far = along * 2 + aside;
            if (far < nearest) {
                nearest = far;
                best = i;
            }
        }
    }
    return best;
}

/*
 * WHAT IT DOES: Takes the cursor somewhere.
 * HOW: On a player's mark his controls are shown at once.
 */
static void ItemGo(s32 item) {
    if (item == menu.item) {
        return;
    }
    menu.item = item;
    menu.asks = ITEM_NONE;
    menu.clock = 0;
    if (item < ITEM_ROW) {
        menu.player = item;
    }
    SoundOnceFullLowEcho(SOUND_MOVE);
}

/*
 * WHAT IT DOES: Has the menu opened when this step is over.
 * Entry: the player who asks. Exit: nothing.
 */
void PauseMenuAsk(s32 player) {
    menu.wanted = TRUE;
    menu.player = player;
}

/*
 * WHAT IT DOES: Tells whether the menu is open.
 */
s32 PauseMenuShown(void) {
    return menu.open;
}

/*
 * WHAT IT DOES: Tells whether the menu is open and the game stands still.
 */
s32 PauseMenuHolds(void) {
    return menu.open && !menu.live;
}

/*
 * WHAT IT DOES: Opens the menu.
 * HOW: What is held now is not taken for a choice. The sounds that go on would do so as long as nobody tells them to stop.
 */
static void MenuOpen(void) {
    NetView net;

    NetLook(&net);
    menu.open = TRUE;
    menu.live = net.phase != NET_OFF;
    menu.left = FALSE;
    menu.asks = ITEM_NONE;
    menu.clock = 0;
    menu.time = 0;
    menu.held = ~0u;
    menu.player = menu.player < MachineLocalPlayers() ? menu.player : 0;
    menu.item = ITEM_RESUME;
    MachineMenuOpen(TRUE);
    ViewAdd(&menu.view, NULL, VIEW, VIEW_LAST, 0);
    ViewSetPlace(&menu.view, 0, 0, -MIDDLE_X, -MIDDLE_Y, MIDDLE_X - 1, MIDDLE_Y - 1);
    if (!menu.live) {
        MusicStopSounds(0);
        RumbleStopAll();
    }
    SoundOnceFullLowEcho(SOUND_MOVE);
}

/*
 * WHAT IT DOES: Shuts the menu.
 */
static void MenuShut(void) {
    menu.open = FALSE;
    ViewRemove(&menu.view);
    MachineMenuOpen(FALSE);
}

/*
 * WHAT IT DOES: Shuts the menu at the end of a race over the network, or the lobby would be hidden behind it.
 * Entry: nothing. Exit: nothing.
 */
void PauseMenuEnd(void) {
    menu.wanted = FALSE;
    if (menu.open) {
        MenuShut();
    }
}

/*
 * WHAT IT DOES: Opens the menu if somebody has asked for it.
 * HOW: After the last tick of a step, so that the game goes on with a whole one. Not before the game has its memory.
 * Entry: nothing. Exit: nothing.
 */
void PauseMenuLook(void) {
    if (MachineMenuAsked()) {
        PauseMenuAsk(0);
    }
    if (menu.wanted && !menu.open && TickLast() && session != NULL && SmallLettersThere()) {
        MenuOpen();
    }
    if (menu.wanted && menu.open) {
        menu.wanted = FALSE;
    }
}

/*
 * WHAT IT DOES: Tells whether the player has left the game for the title, once.
 */
s32 PauseMenuLeft(void) {
    s32 left;

    left = menu.left;
    menu.left = FALSE;
    return left;
}

/*
 * WHAT IT DOES: Tells whether a player's controls can be changed: he needs something to press.
 */
static s32 PlayerPlays(s32 player) {
    return MachineControlDevice(player) != CONTROL_BY_NONE;
}

/*
 * WHAT IT DOES: Does what the cursor is on.
 * HOW: What gives up the race or the game asks first.
 */
static void ItemChoose(void) {
    s32 item;

    item = menu.item;
    if ((item == ITEM_RESTART || item == ITEM_LEAVE || item == ITEM_TITLE || item == ITEM_QUIT) && menu.asks != item) {
        menu.asks = item;
        menu.clock = 0;
        SoundOnceFullLowEcho(SOUND_ACCEPT);
        return;
    }
    if (item >= ITEM_ROW && item < ITEM_RESUME && !PlayerPlays(menu.player)) {
        SoundOnceFullLowEcho(SOUND_BACK);
        return;
    }
    SoundOnceFullLowEcho(item == ITEM_RESUME ? SOUND_BACK : item == menu.asks ? SOUND_DECIDE : SOUND_ACCEPT);
    switch (item) {
    case ITEM_RESUME:
        MenuShut();
        break;
    case ITEM_RESTART:
    case ITEM_LEAVE:
        MenuShut();
        RaceLeave(item == ITEM_RESTART);
        break;
    case ITEM_DEFAULTS:
        MachineControlsReset(menu.player);
        break;
    case ITEM_FULL:
        MachineWindowFullSet(!MachineWindowFull());
        break;
    case ITEM_FPS:
        MachineFpsShow(!MachineFpsShown());
        break;
    case ITEM_TITLE:
        MenuShut();
        menu.left = TRUE;
        break;
    case ITEM_QUIT:
        MachineRunEnd();
        break;
    default:
        if (item >= ITEM_ROW) {
            MachineControlWait(menu.player, rows[item - ITEM_ROW].input);
        }
        break;
    }
}

/*
 * WHAT IT DOES: Goes by what is pressed, by the mouse and by a finger.
 * HOW: A way that is held goes on by itself. While a control waits for its key only a click counts: it stays as it was.
 */
static void MenuInput(void) {
    u32 held;
    u32 pressed;
    s32 point;
    s32 item;
    s32 player;
    s32 x;
    s32 y;

    held = MachineMenuRead();
    pressed = held & ~menu.held;
    menu.time = (held & (MENU_UP | MENU_DOWN)) != 0 && held == menu.held ? menu.time + 1 : 0;
    if (menu.time >= REPEAT_AFTER) {
        menu.time -= REPEAT_EVERY;
        pressed |= held & (MENU_UP | MENU_DOWN);
    }
    menu.held = held;
    point = MachineMenuPoint(&x, &y);
    if (MachineControlWaiting() != CONTROL_SET) {
        if (point == MENU_POINT_CLICK) {
            MachineControlCancel();
        }
        return;
    }
    if (point != MENU_POINT_NONE) {
        item = ItemAt(x, y);
        /* the marks are not chosen by passing over them */
        if (item != ITEM_NONE && (item >= ITEM_ROW || point == MENU_POINT_CLICK)) {
            ItemGo(item);
            if (point == MENU_POINT_CLICK && item >= ITEM_ROW) {
                ItemChoose();
                return;
            }
        }
    }
    if (!ItemThere(menu.item)) {        /* a controller was pulled out */
        menu.item = ITEM_RESUME;
    }
    if (pressed & (MENU_BEFORE | MENU_NEXT)) {
        if (ItemThere(ITEM_PLAYER + 1)) {
            player = (menu.player + (pressed & MENU_BEFORE ? PLAYERS - 1 : 1)) % PLAYERS;
            if (menu.item < ITEM_ROW) {
                menu.item = player;
            }
            menu.player = player;
            SoundOnceFullLowEcho(SOUND_MOVE);
        }
    } else if (pressed & MENU_BACK) {
        SoundOnceFullLowEcho(SOUND_BACK);
        if (menu.asks != ITEM_NONE) {
            menu.asks = ITEM_NONE;
        } else {
            MenuShut();
        }
    } else if (pressed & MENU_CHOOSE) {
        ItemChoose();
    } else if (pressed & (MENU_UP | MENU_DOWN)) {
        item = ItemNext(0, pressed & MENU_UP ? -1 : 1);
        /* the players' marks lie in a row of their own: the one that is shown */
        ItemGo(item < ITEM_ROW ? menu.player : item);
    } else if (pressed & (MENU_LEFT | MENU_RIGHT)) {
        ItemGo(ItemNext(pressed & MENU_LEFT ? -1 : 1, 0));
    }
}

/*
 * WHAT IT DOES: Blurs the game behind the menu and lays the dark over it, so that nothing in it is taken for the menu's.
 */
static void DarkDraw(void *unused) {
    gxBlur(draw_list_end++);
    gSPDisplayList(draw_list_end++, draw_list_fade);
    gDPSetPrimColor(draw_list_end++, 0, 0, 0, 0, 0x18, DARK);
    gSPTextureRectangle(draw_list_end++, clip_edges.left << 2, clip_edges.top << 2, clip_edges.right << 2, clip_edges.bottom << 2, 0, 0, 0,
                        0x400, 0x400);
    gSPDisplayList(draw_list_end++, draw_list_start);
    drawn_last = -1;
}

/*
 * WHAT IT DOES: Finds the name of what a player presses for something.
 * HOW: On a controller the sticks do what no button was chosen for. When two names do not fit the first is shown.
 * Entry: the player, the control, where the name goes. Exit: nothing.
 */
static void ControlName(s32 player, s32 input, char *name) {
    char *space;

    if (MachineControlDevice(player) == CONTROL_BY_KEYS) {
        MachineControlKeys(player, input, name, LINE);
    } else {
        MachineControlButtons(player, input, name, LINE);
        if (strcmp(name, "-") == 0) {
            if (input >= CONTROL_STICK_UP) {
                strcpy(name, "L STICK");
            } else if (input >= CONTROL_C_UP && input <= CONTROL_C_RIGHT) {
                strcpy(name, "R STICK");
            }
        }
    }
    space = strchr(name, ' ');
    if (strlen(name) > CELL_LETTERS && space != NULL) {
        *space = 0;
    }
    if (strcmp(name, "BACKSPACE") == 0) {
        strcpy(name, "BACKSPC");
    } else if (strcmp(name, "PAGEDOWN") == 0) {
        strcpy(name, "PAGE DN");
    }
}

/*
 * WHAT IT DOES: Writes in a cell, more or less bright.
 */
static void CellWrite(const char *name, s32 x, s32 y, u16 palette, u16 bright) {
    Label *label;
    char *copy;

    label = NodeAllocAny(sizeof(Label));
    copy = NodeAllocAny(CELL_LETTERS + 1);
    if (label != NULL && copy != NULL) {
        strcpy(copy, name);
        label->x = x;
        label->y = y;
        label->palette = palette;
        label->bright = bright;
        label->text = copy;
        DrawAdd(VIEW, LAYER_WORDS + 1, SmallLettersDrawDark, label);
    }
}

/*
 * WHAT IT DOES: Draws a control: its name and, in a cell of the player's colour, what he presses for it.
 */
static void RowDraw(const SpriteSheet *letters, s32 row, s32 waiting) {
    char name[LINE];
    Place place;
    s32 chosen;
    s32 cell;

    place = ItemPlace(ITEM_ROW + row);
    chosen = menu.item == ITEM_ROW + row;
    cell = place.x + place.width - CELL_WIDE;
    PanelWrite(letters, rows[row].name, place.x, place.y + 2, place.width - CELL_WIDE, chosen ? PanelGlow(menu.clock / 2) : 0,
               chosen ? NAME_LIT : NAME_PLAIN, VIEW, LAYER_WORDS);
    PanelFill(cell + 1, place.y + 1, CELL_WIDE - 2, place.height - 2, player_darks[menu.player], VIEW, LAYER_CELLS + 1);
    PanelFill(cell, place.y, CELL_WIDE, place.height, chosen ? 0xFFFFFF : player_colours[menu.player], VIEW, LAYER_CELLS);
    if (chosen && waiting) {
        strcpy(name, menu.clock & 16 ? "" : "...");
    } else {
        ControlName(menu.player, rows[row].input, name);
    }
    name[CELL_LETTERS] = 0;
    CellWrite(name, cell + (CELL_WIDE - (s32)strlen(name) * LETTER) / 2, place.y + 4, chosen ? TEXT_LIT : TEXT_PLAIN,
              PlayerPlays(menu.player) ? 0xFF : 0x70);
}

/*
 * WHAT IT DOES: Draws a button: the options' long box, made as wide as a column, with a word in it.
 */
static void ButtonDraw(const SpriteSheet *boxes, const SpriteSheet *letters, s32 item) {
    static const char *const words[ITEMS - ITEM_RESUME] = {
        "Resume", "Restart Race", "Quit Race", "Default Controls", "Full Screen", "FPS Counter", "Quit to Title", "Quit Game"
    };
    const char *word;
    ScaledSprite *box;
    Place place;
    s32 chosen;
    s32 middle;

    place = ItemPlace(item);
    chosen = menu.item == item;
    word = words[item - ITEM_RESUME];
    if (item == ITEM_FULL && MachineWindowFull()) {
        word = "Windowed";
    } else if (item == ITEM_LEAVE && item != menu.asks && NetRaceOn() && NetMe() != 0) {
        word = "Leave Game";
    } else if (item == menu.asks) {
        word = "Are You Sure?";
    }
    box = NodeAllocAny(sizeof(ScaledSprite));
    if (box != NULL) {
        memset(box, 0, sizeof(ScaledSprite));
        box->x = place.x + place.width / 2;
        box->y = place.y + place.height / 2;
        box->sheet = boxes;
        box->frame = BOX_LONG;
        box->scale_x = 0x400 * boxes->pictures[BOX_LONG].width / place.width;
        box->scale_y = 0x400;
        box->bright = chosen ? 0xFF : 0xA8;
        box->palette = item == menu.asks ? BOX_RED : item == ITEM_FPS && MachineFpsShown() ? BOX_BLUE : BOX_ORANGE;
        box->alpha = 0xFF;
        DrawAdd(VIEW, LAYER_BOXES, SheetSpriteDrawScaledLit, box);
    }
    middle = place.x + place.width / 2;
    if (item == ITEM_FPS) {
        middle -= 14;
        PanelWriteSmall(MachineFpsShown() ? "ON" : "OFF", place.x + place.width - 32, place.y + 4, 3, TEXT_PLAIN, VIEW, LAYER_BOXES + 1);
    }
    PanelWriteMiddle(letters, word, middle, place.y + 2, chosen ? PanelGlow(menu.clock / 2) : 0, 5, VIEW, LAYER_BOXES + 1);
}

/*
 * WHAT IT DOES: Draws the players' marks and what the shown one plays with.
 */
static void PlayersDraw(const SpriteSheet *marks) {
    char name[LINE];
    char *space;
    Place place;
    s32 wide;
    s32 i;

    for (i = 0; i < PLAYERS; i++) {
        if (!ItemThere(ITEM_PLAYER + i)) {
            continue;
        }
        place = ItemPlace(ITEM_PLAYER + i);
        if (i == menu.player) {
            PanelFill(place.x - 1, place.y - 1, place.width + 2, place.height + 2, menu.item == i ? 0xFFFFFF : player_colours[i], VIEW,
                      LAYER_CELLS);
        }
        PanelPicture(marks, MARK_LARGE + i, place.x + (place.width - marks->pictures[MARK_LARGE + i].width) / 2,
                     place.y + (place.height - marks->pictures[MARK_LARGE + i].height) / 2, 0,
                     i == menu.player ? 0xFF : 0x60, VIEW, LAYER_WORDS);
    }
    switch (MachineControlDevice(menu.player)) {
    case CONTROL_BY_KEYS:
        strcpy(name, "KEYBOARD");
        break;
    case CONTROL_BY_PAD:
        MachineControllerName(menu.player, name, LINE);
        break;
    default:
        strcpy(name, "NO CONTROLLER");
        break;
    }
    for (wide = strlen(name); wide > DEVICE_MOST; wide--) {     /* a long name ends with a whole word */
        space = strrchr(name, ' ');
        if (space != NULL) {
            *space = 0;
            wide = strlen(name) + 1;
        }
    }
    PanelWriteSmall(name, TITLE_X - wide * LETTER / 2, DEVICE_Y, DEVICE_MOST, TEXT_PLAIN, VIEW, LAYER_WORDS);
}

/*
 * WHAT IT DOES: Finds the line at the bottom.
 */
static const char *HelpLine(s32 waiting) {
    if (waiting == CONTROL_REFUSED) {
        return "JUMP, USE ITEM AND PAUSE NEED ONE EACH";
    }
    if (waiting == CONTROL_WAITING) {
        return MachineControlDevice(menu.player) == CONTROL_BY_KEYS ? "PRESS A KEY - ESCAPE TO KEEP IT" : "PRESS A BUTTON - VIEW TO KEEP IT";
    }
    if (menu.item >= ITEM_ROW && menu.item < ITEM_RESUME) {
        return PlayerPlays(menu.player) ? rows[menu.item - ITEM_ROW].help : "CONNECT A CONTROLLER TO CHANGE IT";
    }
    if (NetRaceOn() && NetMe() == 0 && menu.item == ITEM_LEAVE) {
        return "EVERYONE GOES BACK TO THE LOBBY";
    }
    if (menu.live) {
        return "THE OTHERS PLAY ON";
    }
    return "";
}

/*
 * WHAT IT DOES: Draws the menu.
 * HOW: The files of its pictures are always there, so nobody has to hold them.
 */
static void MenuDraw(void) {
    const SpriteSheet *letters;
    const SpriteSheet *boxes;
    s32 waiting;
    s32 middle;
    s32 wide;
    s32 i;

    letters = FileRecord(FILE_SMALL_LETTERS);
    boxes = FileRecord(FILE_OPTIONS_SHEET);
    waiting = MachineControlWaiting();
    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    DrawAdd(VIEW, LAYER_DARK, DarkDraw, NULL);
    middle = ControlsThere() ? TITLE_X : 0;
    wide = PanelTextWide("PAUSED");
    PanelWriteMiddle(letters, "PAUSED", middle, TITLE_Y, 0, 0, VIEW, LAYER_WORDS);
    PanelPictureSized(boxes, SNOWMAN, middle - wide / 2 - 16, TITLE_Y + 8, 0x80, 0xFF, VIEW, LAYER_WORDS);
    PanelPictureSized(boxes, SNOWMAN, middle + wide / 2 + 16, TITLE_Y + 8, 0x80, 0xFF, VIEW, LAYER_WORDS);
    if (ControlsThere()) {
        PlayersDraw(FileRecord(FILE_WINDOW_MARKS));
        for (i = 0; i < ROWS; i++) {
            RowDraw(letters, i, waiting);
        }
    }
    if (!ControlsThere()) {
        MenuRoomBegin(MENU_PAUSE);
    }
    for (i = ITEM_RESUME; i < ITEMS; i++) {
        if (ItemThere(i)) {
            ButtonDraw(boxes, letters, i);
        }
    }
    MenuRoomEnd();
    PanelWriteSmallMiddle(HelpLine(waiting), HELP_Y, waiting == CONTROL_REFUSED ? TEXT_LIT : TEXT_HELP, VIEW, LAYER_WORDS);
}

/*
 * WHAT IT DOES: Runs the menu for a beat, 60 a second, if it is open.
 * Entry: nothing. Exit: nothing; it is on its view's list.
 */
void PauseMenuRun(void) {
    if (!menu.open) {
        return;
    }
    menu.clock++;
    MenuInput();
    if (menu.open) {
        MenuDraw();
    }
}
