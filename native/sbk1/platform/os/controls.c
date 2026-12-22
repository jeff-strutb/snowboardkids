/* controls.c: the controls page, and the lines that say whose game controller is whose
 * (include/machine.h; the game draws both, src/draw/controls_page.c).
 *
 * The page lies over the game, which stands still under it. Tab opens it, or View on any
 * game controller (unless keys.cfg gives them to an input), and the same shuts it. It lists
 * a player's inputs, each with its keys and its game controller's buttons. It is worked with
 * keys and buttons of its own, never those it sets, so whatever was set it can be put right
 * again: the arrows, Return and Backspace; the cross or left stick, the lowest and the right
 * of the four face buttons. An input that had the key or button pressed for another gets the
 * other's in exchange. Escape or View leaves an input as it was.
 *
 * The lines come up at the top left for three seconds when a game controller comes or goes.
 * Those that are there in the first two seconds are no news. */
#include <stdio.h>
#include <string.h>
#include "sbk.h"
#include "plat.h"
#include "controls.h"
#include "touch.h"

#define PADS 4
#define SETTLES 120             /* retraces */
#define LINES_LAST 180
#define LOOKS_EVERY 15
#define REPEAT_AFTER 24
#define REPEAT_EVERY 5

enum { ROW_PLAYER, ROW_INPUTS, ROW_DEFAULTS = ROW_INPUTS + SBK_INPUTS, ROW_BACK, ROWS };
enum { ACT_NONE, ACT_UP, ACT_DOWN, ACT_LEFT, ACT_RIGHT, ACT_OK, ACT_BACK, ACT_SHUT };

/* what an input does in the game */
static const char *const k_does[SBK_INPUTS] = {
    "A: JUMP", "B: ITEM", "Z: SHOOT", "START", "L", "R", "C: GRAB UP", "C: GRAB DN", "C: GRAB LT", "C: GRAB RT",
    "D-PAD UP", "D-PAD DOWN", "D-PAD LEFT", "D-PAD RIGHT", "STICK UP", "STICK DOWN", "STEER LEFT", "STEER RIGHT",
};

static ControlsLine s_line[ROWS + 4];
static int s_lines;
static int s_open, s_player, s_row, s_column;       /* the column: 0 keys, 1 buttons */
static int s_asks, s_asks_from;     /* the next key or button is the row's; once these are let go */
static int s_by_pad;                /* a game controller was used last */
static int s_pad_last = -1;         /* player 1 used his game controller last, not his keys; -1: nothing yet */
static unsigned s_held[PADS];
static uint32_t s_repeat;           /* when a way held counts again */

/* ---- names ------------------------------------------------------------------------- */
/* a game controller's name in capitals, as many of its words as n has room for; "" when
 * there is none */
static void pad_name(int player, char *out, size_t n)
{
    char name[64], *c;
    out[0] = 0;
    if (!sbk_controller_name(player, name, sizeof name))
        return;
    if (strlen(name) >= n) {
        name[n - 1 + (name[n - 1] == ' ')] = 0;
        if ((c = strrchr(name, ' ')) != NULL && c != name)
            *c = 0;
    }
    snprintf(out, n, "%s", name);
    for (c = out; *c; c++) {
        if (*c >= 'a' && *c <= 'z')
            *c = (char)(*c - 'a' + 'A');
        else if (*c < ' ' || *c > '_')
            *c = ' ';
    }
}

/* what a player without a game controller has */
static const char *without(int player)
{
    if (sbk_touch_there())
        return player == 0 ? "TOUCH" : "NO CONTROLLER";
    return player < SBK_KEY_PLAYERS ? "KEYBOARD" : "NO CONTROLLER";
}

/* how its buttons are marked: 0 as an Xbox pad's, 1 a PlayStation's, 2 a Nintendo's */
static int pad_marks(int player)
{
    static const char *const sony[] = { "DUALSENSE", "DUALSHOCK", "PS3", "PS4", "PS5", "PLAYSTATION" };
    static const char *const nintendo[] = { "NINTENDO", "SWITCH", "PRO CONTROLLER", "JOY-CON" };
    char name[64];
    size_t i;
    pad_name(player, name, sizeof name);
    for (i = 0; i < sizeof sony / sizeof sony[0]; i++)
        if (strstr(name, sony[i]))
            return 1;
    for (i = 0; i < sizeof nintendo / sizeof nintendo[0]; i++)
        if (strstr(name, nintendo[i]))
            return 2;
    return 0;
}

static const char *button_name(int player, int button)
{
    static const char *const k_marks[3][SBK_PAD_BUTTONS] = {
        { "A", "B", "X", "Y", "LB", "RB", "VIEW", "MENU", "L3", "R3", "LT", "RT", "UP", "RIGHT", "DOWN", "LEFT" },
        { "CROSS", "CIRCLE", "SQUARE", "TRIANGLE", "L1", "R1", "CREATE", "OPTIONS", "L3", "R3", "L2", "R2", "UP", "RIGHT", "DOWN", "LEFT" },
        { "B", "A", "Y", "X", "L", "R", "MINUS", "PLUS", "L3", "R3", "ZL", "ZR", "UP", "RIGHT", "DOWN", "LEFT" },
    };
    return button < 0 ? "-" : k_marks[pad_marks(player)][button];
}

static void key_name(int vk, char *out, size_t n)
{
    static const char *const k_short[][2] = {
        { "BACKSPACE", "BKSP" }, { "RETURN", "ENTER" }, { "ESCAPE", "ESC" }, { "PAGEUP", "PGUP" }, { "PAGEDOWN", "PGDN" },
        { "INSERT", "INS" }, { "DELETE", "DEL" },
    };
    size_t i;
    if (!vk) {
        snprintf(out, n, "-");
        return;
    }
    sbk_key_name(vk, out, n);
    for (i = 0; i < sizeof k_short / sizeof k_short[0]; i++)
        if (!strcmp(out, k_short[i][0]))
            snprintf(out, n, "%s", k_short[i][1]);
}

/* ---- the lines ---------------------------------------------------------------------- */
static void line(int x, int y, int look, const char *text)
{
    ControlsLine *l;
    if (s_lines == (int)(sizeof s_line / sizeof s_line[0]))
        return;
    l = &s_line[s_lines++];
    l->x = (s16)x;
    l->y = (s16)y;
    l->look = (u8)look;
    snprintf((char *)l->text, sizeof l->text, "%s", text);
}

/* one text put on another from that column on */
static void put(char *text, size_t n, size_t at, const char *s)
{
    size_t len = strlen(text);
    while (len < at && len + 1 < n)
        text[len++] = ' ';
    text[len] = 0;
    if (at < n)
        snprintf(text + at, n - at, "%s", s);
}

static void page_lines(void)
{
    char text[CONTROLS_TEXT], a[16], b[16], cell[40];
    int in, y;
    s_lines = 0;
    line(-32, -100, CONTROLS_TITLE, "CONTROLS");
    pad_name(s_player, cell, 20);
    snprintf(text, sizeof text, "< PLAYER %d >  %s", s_player + 1,
             cell[0] ? cell : without(s_player));
    line(-140, -89, s_row == ROW_PLAYER ? CONTROLS_CHOSEN : CONTROLS_PLAIN, text);
    for (in = 0; in < SBK_INPUTS; in++) {
        int row = ROW_INPUTS + in, on = s_row == row;
        y = -78 + in * 8;
        text[0] = 0;
        put(text, sizeof text, 0, k_does[in]);
        if (s_player >= SBK_KEY_PLAYERS) {
            snprintf(cell, sizeof cell, "-");
        } else if (on && s_asks && !s_column) {
            snprintf(cell, sizeof cell, "PRESS KEY");
        } else {
            int second = sbk_bind(s_player, in, SBK_BIND_KEY, 1);
            key_name(sbk_bind(s_player, in, SBK_BIND_KEY, 0), a, sizeof a);
            key_name(second, b, sizeof b);
            snprintf(cell, sizeof cell, "%s%s%s", a, second ? " " : "", second ? b : "");
        }
        put(text, sizeof text, 12, on && !s_column ? ">" : " ");
        put(text, sizeof text, 13, cell);
        if (on && s_asks && s_column) {
            snprintf(cell, sizeof cell, "PRESS");
        } else {
            int one = sbk_bind(s_player, in, SBK_BIND_PAD, 0), second = sbk_bind(s_player, in, SBK_BIND_PAD, 1);
            /* (the sticks do theirs whatever is set) */
            snprintf(cell, sizeof cell, "%s%s%s", one >= 0 ? button_name(s_player, one) : in >= SBK_IN_STICK_UP ? "L STICK"
                     : in >= SBK_IN_C_UP && in <= SBK_IN_C_RIGHT ? "R STICK" : "-",
                     second >= 0 ? " " : "", second >= 0 ? button_name(s_player, second) : "");
        }
        put(text, sizeof text, 24, on && s_column ? ">" : " ");
        put(text, sizeof text, 25, cell);
        line(-140, y, on ? CONTROLS_CHOSEN : CONTROLS_PLAIN, text);
    }
    line(-140, 69, s_row == ROW_DEFAULTS ? CONTROLS_CHOSEN : CONTROLS_PLAIN, "DEFAULTS");
    line(-140, 77, s_row == ROW_BACK ? CONTROLS_CHOSEN : CONTROLS_PLAIN, "BACK TO THE GAME");
    if (sbk_touch_shown() && !s_asks) {
        for (in = 0; in < ROWS; in++)
            MachineTap(in, in < s_row ? 0x0800 : in > s_row ? 0x0400 : 0, 0x8000, -140,
                       in == ROW_PLAYER ? -89 : in == ROW_DEFAULTS ? 69 : in == ROW_BACK ? 77 : -78 + (in - ROW_INPUTS) * 8, 280, 8);
        MachineTapBack(1);
    }
    if (s_asks)
        snprintf(text, sizeof text, "%s: AS IT WAS", s_by_pad ? button_name(s_player, SBK_PAD_VIEW) : "ESC");
    else if (sbk_touch_shown())
        snprintf(text, sizeof text, "TAP: CHANGE   SWIPE: MOVE");
    else if (s_by_pad)
        snprintf(text, sizeof text, "%s: CHANGE   %s: BACK", button_name(s_player, SBK_PAD_A), button_name(s_player, SBK_PAD_B));
    else
        snprintf(text, sizeof text, "ENTER: CHANGE   BACKSPACE: BACK");
    line(-140, 90, CONTROLS_TITLE, text);
}

/* the lines about the game controllers, looked at four times a second */
static void news_lines(void)
{
    static char shown[PADS][27];
    static int looked, any;
    static uint32_t next, until;
    char now[PADS][27], text[CONTROLS_TEXT];
    uint32_t t = sbk_frame();
    int i, last = 0;
    if (!looked || t >= next) {
        next = t + LOOKS_EVERY;
        for (i = 0; i < PADS; i++) {
            memset(now[i], 0, sizeof now[i]);
            pad_name(i, now[i], sizeof now[i]);
        }
        if (looked && memcmp(now, shown, sizeof now) && t >= SETTLES) {
            until = t + LINES_LAST;
            any = 1;
        }
        looked = 1;
        memcpy(shown, now, sizeof shown);
    }
    s_lines = 0;
    if (!any || t >= until) {
        any = 0;
        return;
    }
    for (i = 0; i < PADS; i++)
        if (shown[i][0])
            last = i;
    for (i = 0; i <= last; i++) {
        snprintf(text, sizeof text, "PLAYER %d: %s", i + 1,
                 shown[i][0] ? shown[i] : without(i));
        line(-136, -100 + i * 8, CONTROLS_PLAIN, text);
    }
    if (shown[0][0] && sbk_button_free(0, SBK_PAD_VIEW))
        snprintf(text, sizeof text, "%s: CONTROLS", button_name(0, SBK_PAD_VIEW));
    else if (sbk_touch_there())
        return;
    else
        snprintf(text, sizeof text, "TAB: CONTROLS");
    line(-136, -100 + i * 8, CONTROLS_TITLE, text);
}

s32 MachineControlsLines(const ControlsLine **lines)
{
    *lines = s_line;
    return s_lines;
}

s32 MachineButtonName(s32 button, char *name, s32 size, s32 brief)
{
    unsigned held;
    int pad = s_pad_last, in, n, code;
    if (sbk_touch_shown()) {
        const char *is = button == 0x8000 ? "JUMP" : button == 0x4000 ? "BLUE" : button == 0x2000 ? "RED"
                         : button == 0x000F ? "SWIPE" : NULL;
        if (!is)
            return BUTTON_AS_IT_IS;
        snprintf(name, (size_t)size, "%s", is);
        return BUTTON_IS_PADS;
    }
    if (!sbk_devices())
        return BUTTON_AS_IT_IS;
    if (pad < 0)
        pad = sbk_controller(0, &held);
    if (button == 0x000F) {
        if (pad) {
            snprintf(name, (size_t)size, "R STICK");
            return BUTTON_IS_PADS;
        }
        name[0] = 0;
        for (in = SBK_IN_C_UP; in <= SBK_IN_C_RIGHT; in++) {
            n = (int)strlen(name);
            if (n && n < size - 1)
                name[n++] = ' ';
            key_name(sbk_bind(0, in, SBK_BIND_KEY, 0), name + n, (size_t)(size - n));
        }
        return BUTTON_IS_KEY;
    }
    for (in = 0; in < SBK_INPUTS && sbk_inputs[in].button != button; in++)
        ;
    if (in == SBK_INPUTS)
        return BUTTON_AS_IT_IS;
    code = sbk_bind(0, in, pad ? SBK_BIND_PAD : SBK_BIND_KEY, 0);
    if (pad && brief && pad_marks(0) == 1 && (code == SBK_PAD_A || code == SBK_PAD_B))
        snprintf(name, (size_t)size, "%s", code == SBK_PAD_A ? "X" : "O");
    else if (pad)
        snprintf(name, (size_t)size, "%s", button_name(0, code));
    else
        key_name(code, name, (size_t)size);
    return pad ? BUTTON_IS_PADS : BUTTON_IS_KEY;
}

/* ---- the page ------------------------------------------------------------------------ */
static void shut(void)
{
    s_open = 0;
    s_asks = 0;
    s_lines = 0;
    sbk_input_quiet();
}

static void act(int what)
{
    int columns = s_player < SBK_KEY_PLAYERS ? 2 : 1;
    switch (what) {
    case ACT_UP:
        s_row = (s_row + ROWS - 1) % ROWS;
        break;
    case ACT_DOWN:
        s_row = (s_row + 1) % ROWS;
        break;
    case ACT_LEFT:
    case ACT_RIGHT:
        if (s_row == ROW_PLAYER) {
            s_player = (s_player + (what == ACT_LEFT ? PADS - 1 : 1)) % PADS;
            if (s_player >= SBK_KEY_PLAYERS)
                s_column = 1;
        } else if (columns == 2) {
            s_column ^= 1;
        }
        break;
    case ACT_OK:
        if (s_row == ROW_PLAYER) {
            act(ACT_RIGHT);
        } else if (s_row == ROW_DEFAULTS) {
            sbk_bind_defaults(s_player);
        } else if (s_row == ROW_BACK) {
            shut();
        } else {
            s_asks = s_asks_from = 1;
        }
        break;
    case ACT_BACK:
    case ACT_SHUT:
        shut();
        break;
    }
}

static int key_act(int vk)
{
    switch (vk) {
    case SBK_KEY_UP: return ACT_UP;
    case SBK_KEY_DOWN: return ACT_DOWN;
    case SBK_KEY_LEFT: return ACT_LEFT;
    case SBK_KEY_RIGHT: return ACT_RIGHT;
    case SBK_KEY_RETURN: case SBK_KEY_SPACE: return ACT_OK;
    case SBK_KEY_BACKSPACE: return ACT_BACK;
    case SBK_KEY_ESCAPE: case SBK_KEY_TAB: return ACT_SHUT;
    }
    return ACT_NONE;
}

static int pad_act(unsigned pressed)
{
    static const struct { int button, act; } k_acts[] = {
        { SBK_PAD_UP, ACT_UP }, { SBK_PAD_DOWN, ACT_DOWN }, { SBK_PAD_LEFT, ACT_LEFT }, { SBK_PAD_RIGHT, ACT_RIGHT },
        { SBK_PAD_A, ACT_OK }, { SBK_PAD_B, ACT_BACK }, { SBK_PAD_VIEW, ACT_SHUT }, { SBK_PAD_MENU, ACT_SHUT },
    };
    size_t i;
    for (i = 0; i < sizeof k_acts / sizeof k_acts[0]; i++)
        if (pressed >> k_acts[i].button & 1)
            return k_acts[i].act;
    return ACT_NONE;
}

/* the awaited key or button */
static void ask(int vk, const unsigned held[PADS], const unsigned pressed[PADS])
{
    int i, all = 0;
    for (i = 0; i < PADS; i++) {
        all |= held[i] != 0;
        if (pressed[i] >> SBK_PAD_VIEW & 1) {
            s_asks = 0;
            return;
        }
    }
    if (vk == SBK_KEY_ESCAPE) {
        s_asks = 0;
        return;
    }
    if (s_asks_from) {                  /* what chose the row is let go first */
        s_asks_from = all;
        return;
    }
    if (!s_column) {
        if (vk && vk != SBK_KEY_TAB) {
            s_asks = !sbk_bind_set(s_player, s_row - ROW_INPUTS, SBK_BIND_KEY, vk);
        }
        return;
    }
    for (i = 0; i < SBK_PAD_BUTTONS; i++)
        if (pressed[s_player] >> i & 1) {
            s_asks = !sbk_bind_set(s_player, s_row - ROW_INPUTS, SBK_BIND_PAD, i);
            return;
        }
}

s32 MachineControlsRun(void)
{
    const unsigned ways = 1u << SBK_PAD_UP | 1u << SBK_PAD_DOWN | 1u << SBK_PAD_LEFT | 1u << SBK_PAD_RIGHT;
    unsigned held[PADS], pressed[PADS], all = 0;
    uint32_t t = sbk_frame();
    int i, vk, first = s_open;
    for (i = 0; i < PADS; i++) {
        sbk_controller(i, &held[i]);
        if (held[i] & ~s_held[i] && i == 0)
            sbk_touch_hide();
        if (i == 0 && s_open)
            held[i] |= sbk_touch_page(s_asks);
        pressed[i] = held[i] & ~s_held[i];
        s_held[i] = held[i];
        all |= held[i] & ways;
    }
    vk = sbk_key_pop();
    if (vk)
        sbk_touch_hide();
    if (pressed[0])
        s_pad_last = 1;
    else if (vk)
        s_pad_last = 0;
    if (!s_open) {
        for (i = 0; i < PADS && !s_open; i++)
            if (pressed[i] >> SBK_PAD_VIEW & 1 && sbk_button_free(i, SBK_PAD_VIEW)) {
                s_open = s_by_pad = 1;
                s_player = i;
            }
        for (; vk && !s_open; vk = s_open ? vk : sbk_key_pop())
            if (vk == SBK_KEY_TAB && sbk_key_free(SBK_KEY_TAB)) {
                s_open = 1;
                s_by_pad = s_player = 0;
            }
        if (!s_open) {
            news_lines();
            return 0;
        }
        s_row = ROW_INPUTS;
        s_column = s_by_pad;
        s_asks = 0;
    }
    if (first) {
        for (i = 0; i < PADS; i++)
            if (pressed[i])
                s_by_pad = 1;
        if (vk)
            s_by_pad = 0;
        if (s_asks) {
            ask(vk, held, pressed);
        } else {
            for (i = 0; i < PADS && s_open && !s_asks; i++)
                if (pressed[i])
                    act(pad_act(pressed[i]));
            if (vk && s_open && !s_asks)
                act(key_act(vk));
            for (i = 0, vk = 0; i < PADS; i++)
                vk |= (int)(pressed[i] & ways);
            if (vk || !all) {
                s_repeat = t + REPEAT_AFTER;
            } else if (t >= s_repeat && s_open && !s_asks) {
                s_repeat = t + REPEAT_EVERY;
                act(pad_act(all));
            }
        }
    }
    if (s_open)
        page_lines();
    return s_open;
}
