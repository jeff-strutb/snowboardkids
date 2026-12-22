/* The Controls page of the options: which keys and which buttons of a game controller are the
 * console pad's, for each player. The cartridge has no such page; platform/os/si.c keeps what
 * is chosen. It is drawn in the small letters, a row for each input. */
#include "sbk2.h"
#include "menu.h"

enum { ROW_DEFAULTS = CONTROLS, ROW_BACK, ROWS };
enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_BACK = 0x2E };
enum { VIEW = 8, LAYER = 1, LETTER = 8, PADS = 4, KEY_PLAYERS = 2 };
enum { LINE = 40 };
enum { TAP_A = 0x8000, TAP_LEFT = 0x200, TAP_RIGHT = 0x100 };
enum { PLAYER_WIDTH = 72, PLAYER_HEIGHT = 16, LAST_ROWS_WIDTH = 120 };    /* what is tapped: a half of the player's line, a row below */

#define PRESSED_A 0x8000
#define PRESSED_B 0x4000
#define PRESSED_UP 0x10800     /* the cross or the stick */
#define PRESSED_DOWN 0x20400
#define PRESSED_LEFT 0x80200
#define PRESSED_RIGHT 0x40100

/* the places, from the middle of the view */
enum { TITLE_Y = -111, PLAYER_Y = -92, NAME_Y = -82, FIRST_Y = -70, DEFAULTS_Y = 80, BACK_Y = 89, HELP_Y = 102 };
enum { INPUT_X = -148, KEYS_X = -52, BUTTONS_X = 76 };

/* a letter of the game's own, as a text has them */
#define BIG(c) (0x0A + (c) - 'A')
#define SMALL(c) (0x802E + (c) - 'a')

extern u8 pads_connected;           /* the ports with a controller, a bit each */
extern s32 pads_pressed[];
extern s32 pads_repeated[];         /* pressed, again and again while held */

const u16 controls_word[] = { BIG('C'), SMALL('o'), SMALL('n'), SMALL('t'), SMALL('r'), SMALL('o'), SMALL('l'), SMALL('s'), TEXT_END };

/* the inputs as machine.h numbers them, and what they do */
static const struct {
    const char *name;
    const char *does;
} inputs[CONTROLS] = {
    { "A", "JUMP, CHOOSE" },
    { "B", "USE AN ITEM, GO BACK" },
    { "Z", "SHOOT" },
    { "START", "PAUSE" },
    { "L", "" },
    { "R", "LOOK BACK" },
    { "C UP", "TRICKS IN THE AIR" },
    { "C DOWN", "TRICKS IN THE AIR" },
    { "C LEFT", "TRICKS IN THE AIR" },
    { "C RIGHT", "TRICKS IN THE AIR" },
    { "CROSS UP", "MENUS" },
    { "CROSS DOWN", "MENUS" },
    { "CROSS LEFT", "MENUS" },
    { "CROSS RIGHT", "MENUS" },
    { "STICK UP", "STEER, MENUS" },
    { "STICK DOWN", "STEER, MENUS" },
    { "STICK LEFT", "STEER, MENUS" },
    { "STICK RIGHT", "STEER, MENUS" },
};

static struct {
    s32 row;
    s32 player;
    s32 clock;          /* the chosen row blinks by it, in steps */
} page;

/*
 * WHAT IT DOES: Writes a line of the small letters in the middle of the page.
 */
static void WriteMiddle(s32 y, u16 palette, const char *text) {
    SmallLettersShow(-(s32)strlen(text) * LETTER / 2, y, palette, text, VIEW, LAYER);
}

/*
 * WHAT IT DOES: Tells whether a player has a row of his own to choose: the first two always, for they have keys. On a phone there is only one.
 */
static s32 PlayerThere(s32 player) {
    return player < MachineLocalPlayers() && (player < KEY_PLAYERS || ((pads_connected >> player) & 1));
}

/*
 * WHAT IT DOES: Opens the page.
 * Entry: nothing. Exit: the first player's first input is chosen.
 */
void ControlsOpen(void) {
    page.row = 0;
    page.player = 0;
    page.clock = 0;
}

/*
 * WHAT IT DOES: Draws the page.
 * HOW: The chosen row blinks between white and its own colour; the one that waits for a key stands still.
 */
static void ControlsDraw(const SpriteSheet *letters, s32 waiting) {
    char line[LINE];
    char name[LINE];
    const char *help;
    s32 i;
    s32 y;
    u16 palette;

    LettersWritePlain(letters, controls_word, -38, TITLE_Y, 0, 5, VIEW, LAYER);
    sprintf(line, MachineLocalPlayers() == 1 ? "PLAYER %d" : "< PLAYER %d >", (int)page.player + 1);
    WriteMiddle(PLAYER_Y, 2, line);
    if (MachinePadName(page.player, name, 37)) {
        for (i = 0; name[i] != 0; i++) {
            if (name[i] >= 'a' && name[i] <= 'z') {
                name[i] -= 'a' - 'A';
            } else if (name[i] < ' ' || name[i] > '_') {
                name[i] = ' ';
            }
        }
        WriteMiddle(NAME_Y, 0, name);
    } else {
        WriteMiddle(NAME_Y, 0, page.player < KEY_PLAYERS ? "KEYBOARD" : "NO CONTROLLER");
    }
    for (i = 0; i < CONTROLS; i++) {
        y = FIRST_Y + i * LETTER;
        palette = i == page.row && (waiting || (page.clock & 8) == 0) ? 2 : 0;
        SmallLettersShow(INPUT_X, y, palette, inputs[i].name, VIEW, LAYER);
        if (i == page.row && waiting) {
            SmallLettersShow(KEYS_X, y, palette, "...", VIEW, LAYER);
            continue;
        }
        MachineControlKeys(page.player, i, line, LINE);
        SmallLettersShow(KEYS_X, y, palette, line, VIEW, LAYER);
        MachineControlButtons(page.player, i, line, LINE);
        SmallLettersShow(BUTTONS_X, y, palette, line, VIEW, LAYER);
    }
    WriteMiddle(DEFAULTS_Y, page.row == ROW_DEFAULTS && (page.clock & 8) == 0 ? 2 : 0, "DEFAULTS");
    WriteMiddle(BACK_Y, page.row == ROW_BACK && (page.clock & 8) == 0 ? 2 : 0, "BACK");
    if (waiting == CONTROL_REFUSED) {
        help = "A, B AND START EACH NEED ONE";
    } else if (waiting) {
        help = page.player < KEY_PLAYERS ? "PRESS A KEY OR A BUTTON" : "PRESS A BUTTON";
    } else if (page.row < CONTROLS) {
        help = inputs[page.row].does;
    } else {
        help = page.row == ROW_DEFAULTS ? "THIS PLAYER'S AS THEY WERE" : "";
    }
    WriteMiddle(HELP_Y, 3, help);
    if (!waiting) {
        TapButton(VIEW, -PLAYER_WIDTH, PLAYER_Y - 4, PLAYER_WIDTH, PLAYER_HEIGHT, TAP_LEFT);
        TapButton(VIEW, 0, PLAYER_Y - 4, PLAYER_WIDTH, PLAYER_HEIGHT, TAP_RIGHT);
        for (i = 0; i < CONTROLS; i++) {
            TapRow(VIEW, INPUT_X, FIRST_Y + i * LETTER, -2 * INPUT_X, LETTER, i, page.row, TAP_A);
        }
        TapRow(VIEW, -LAST_ROWS_WIDTH / 2, DEFAULTS_Y, LAST_ROWS_WIDTH, LETTER, ROW_DEFAULTS, page.row, TAP_A);
        TapRow(VIEW, -LAST_ROWS_WIDTH / 2, BACK_Y, LAST_ROWS_WIDTH, 2 * LETTER, ROW_BACK, page.row, TAP_A);
    }
}

/*
 * WHAT IT DOES: Runs the page for a tick.
 * HOW: Up and down choose a row, left and right the player. A on an input waits for the key or button that is to be it.
 *   What is pressed is read on whole steps, as in every menu; it is drawn in every tick.
 * Entry: the game's letters. Exit: not 0 when the player goes back to the options.
 */
s32 ControlsRun(const SpriteSheet *letters) {
    s32 pressed;
    s32 moved;
    s32 waiting;

    waiting = MachineControlWaiting();
    if (!PlayerThere(page.player) && !waiting) {
        page.player = 0;
    }
    if (TickWhole()) {
        page.clock++;
        pressed = pads_pressed[0];
        moved = pads_repeated[0];
        if (waiting) {
            /* the pads are at rest */
        } else if (moved & (PRESSED_UP | PRESSED_DOWN)) {
            page.row = (page.row + (moved & PRESSED_UP ? ROWS - 1 : 1)) % ROWS;
            page.clock = 0;
            SoundOnceFullLowEcho(SOUND_MOVE);
        } else if (pressed & (PRESSED_LEFT | PRESSED_RIGHT)) {
            do {
                page.player = (page.player + (pressed & PRESSED_LEFT ? PADS - 1 : 1)) % PADS;
            } while (!PlayerThere(page.player));
            SoundOnceFullLowEcho(SOUND_MOVE);
        } else if ((pressed & PRESSED_B) || ((pressed & PRESSED_A) && page.row == ROW_BACK)) {
            SoundOnceFullLowEcho(SOUND_BACK);
            return TRUE;
        } else if (pressed & PRESSED_A) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            if (page.row == ROW_DEFAULTS) {
                MachineControlsReset(page.player);
            } else {
                MachineControlWait(page.player, page.row);
                waiting = CONTROL_WAITING;
            }
        }
    }
    ControlsDraw(letters, waiting);
    return FALSE;
}
