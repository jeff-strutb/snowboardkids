/* controls.c: the pause menu, and the lines that say whose game controller is whose
 * (include/machine.h; the game draws both, src/draw/controls_page.c).
 *
 * The menu lies over the game, which stands still under it (a race over the network goes on).
 * START in a race opens it (race_run.c, net_race.c); Escape, or View on any game controller
 * that has nothing else there, opens it anywhere; and the same shuts it. It is laid out as
 * that of Snowboard Kids 2: the players at the top, of whom one is shown; what he does in the
 * game, each with the key or the button he has for it on what he plays with; and the buttons:
 * go on, in a race that one again (not over the network) or out of it (who is not the host leaves
 * the network game instead), his controls as they were at
 * first, the whole screen or a window, the pictures a second, the title, and the end. Those that
 * give up what is played ask first.
 *
 * It is worked with keys and buttons of its own, never those it sets, so whatever was set it can
 * be put right again: the arrows, Return and Escape; the cross or left stick, the lowest and
 * the right of the four face buttons, and the shoulders for the player; and the pointer or a
 * finger. A control that is chosen waits for a key or a button. One that had that for another
 * gets the other's in exchange. A stick does what it does whatever is set, and pushed over it
 * takes a button away again. Escape or View leaves the control as it was.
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

#define SOUND_OPENS 1
#define SOUND_TAKES 0x18
#define SOUND_MOVES 0x19
#define VOLUME 50

/* what a player does, in the order it is shown: six on the left, six on the right. (The rest of
 * the console pad's inputs do nothing while one rides; keys.cfg has them all) */
#define DEEDS 12
static const struct { u8 in; const char *name, *help; } k_deeds[DEEDS] = {
    { SBK_IN_STICK_LEFT, "TURN LEFT", "STEER, OR SPIN AS YOU JUMP" },
    { SBK_IN_STICK_RIGHT, "TURN RIGHT", "STEER, OR SPIN AS YOU JUMP" },
    { SBK_IN_STICK_DOWN, "SHARP TURN", "HOLD IT TO TURN SHARPER" },
    { SBK_IN_STICK_UP, "FLIP", "HOLD IT AS YOU JUMP" },
    { SBK_IN_A, "JUMP", "HOLD TO CROUCH, LET GO TO JUMP" },
    { SBK_IN_START, "PAUSE", "OPEN THIS MENU IN A RACE" },
    { SBK_IN_Z, "SHOOT", "FIRE WHAT YOU ARE ARMED WITH" },
    { SBK_IN_B, "USE ITEM", "USE THE ITEM YOU CARRY" },
    { SBK_IN_C_UP, "GRAB UP", "HOLD THE BOARD IN THE AIR" },
    { SBK_IN_C_DOWN, "GRAB DOWN", "HOLD THE BOARD IN THE AIR" },
    { SBK_IN_C_LEFT, "GRAB LEFT", "HOLD THE BOARD IN THE AIR" },
    { SBK_IN_C_RIGHT, "GRAB RIGHT", "HOLD THE BOARD IN THE AIR" },
};
enum { DO_RESUME, DO_RESTART, DO_LEAVE, DO_DEFAULTS, DO_SCREEN, DO_FPS, DO_TITLE, DO_QUIT, BUTTONS };

/* a place of the cursor: a player, a control, a button; and what it does not go to */
#define AT_NONE (-1)
#define AT_PLAYER 0
#define AT_DEED 10
#define AT_BUTTON 30

enum { ACT_NONE, ACT_UP, ACT_DOWN, ACT_LEFT, ACT_RIGHT, ACT_OK, ACT_BACK, ACT_SHUT, ACT_BEFORE, ACT_AFTER };

static ControlsLine s_line[PADS + 1];
static int s_lines;
static PauseItem s_item[PAUSE_ITEMS];
static int s_id[PAUSE_ITEMS], s_items;
static char s_hint[CONTROLS_TEXT];
static int s_open, s_opens = -1;    /* it is open; the player whose START opens it next */
static int s_player, s_at;
static int s_title;                 /* the game is at its title; */
static int s_race;                  /* what can be done with its race, PAUSE_MAY_ */
static int s_goes;                  /* where the game is to go, PAUSE_TO_TITLE.. */
static int s_sure;                  /* the way out under the cursor has asked whether he is sure */
static int s_asks, s_asks_from;     /* the next key or button is the control's; once these are let go */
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
        snprintf(text, sizeof text, "%s: PAUSE MENU", button_name(0, SBK_PAD_VIEW));
    else if (sbk_touch_there())
        return;
    else
        snprintf(text, sizeof text, "ESC: PAUSE MENU");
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
    int pad = s_pad_last, in, n, code, stick;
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
        pad = sbk_controller(0, &held, &stick);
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

/* ---- what is on the menu --------------------------------------------------------------- */
static int pad_there(int player)
{
    unsigned held;
    int stick;
    return sbk_controller(player, &held, &stick);
}

/* he plays with a game controller: the first with what he used last, the second when he has one */
static int plays_pad(int player)
{
    if (player >= SBK_KEY_PLAYERS || sbk_touch_there())
        return 1;
    if (!pad_there(player))
        return 0;
    return player || s_pad_last;
}

static int plays(int player) { return pad_there(player) || (player < SBK_KEY_PLAYERS && !sbk_touch_there()); }

static void bound_name(int player, int in, char *out, size_t n)
{
    int pad = plays_pad(player), one = sbk_bind(player, in, pad ? SBK_BIND_PAD : SBK_BIND_KEY, 0);
    int two = sbk_bind(player, in, pad ? SBK_BIND_PAD : SBK_BIND_KEY, 1);
    char a[16], b[16];
    if (pad && one < 0) {
        snprintf(out, n, "%s", in >= SBK_IN_STICK_UP ? "L STICK" : in >= SBK_IN_C_UP && in <= SBK_IN_C_RIGHT ? "R STICK" : "-");
        return;
    }
    if (pad) {
        snprintf(a, sizeof a, "%s", button_name(player, one));
        snprintf(b, sizeof b, "%s", two < 0 ? "" : button_name(player, two));
    } else {
        key_name(one, a, sizeof a);
        key_name(two, b, sizeof b);
        if (!two)
            b[0] = 0;
    }
    /* (the second where there is room) */
    snprintf(out, n, "%s%s%s", a, b[0] && strlen(a) + strlen(b) < 7 ? "/" : "", strlen(a) + strlen(b) < 7 ? b : "");
}

static PauseItem *item(int id, int kind, int x, int y, int w, int h, const char *name)
{
    PauseItem *i = &s_item[s_items];
    memset(i, 0, sizeof *i);
    s_id[s_items++] = id;
    i->kind = (u8)kind;
    i->number = (u8)s_player;
    i->chosen = id != AT_NONE && s_at == id;
    i->x = (s16)x;
    i->y = (s16)y;
    i->w = (s16)w;
    i->h = (s16)h;
    snprintf(i->name, sizeof i->name, "%s", name);
    return i;
}

/* On a telephone without a game controller there is nothing to set but what fingers can reach:
 * its buttons one below the other, large enough for them */
static int fingers_only(void)
{
    int i;
    if (!sbk_touch_there())
        return 0;
    for (i = 0; i < PADS; i++)
        if (pad_there(i))
            return 0;
    return 1;
}

static int players(void) { return MachineOnePlayer() ? 1 : PADS; }

static int button_there(int i, int few, int phone)
{
    switch (i) {
    case DO_RESTART: return s_race & PAUSE_MAY_RESTART;
    case DO_LEAVE: return s_race & (PAUSE_MAY_LEAVE | PAUSE_MAY_LEAVE_GAME);
    case DO_DEFAULTS: return !few;
    case DO_SCREEN: case DO_QUIT: return !phone;
    case DO_TITLE: return !s_title;
    }
    return 1;
}

/* the heading with what he plays with, the players, his controls in two columns, the buttons.
 * In a race there are more of these, and all of it stands closer together */
static void items_make(void)
{
    static const char *const names[BUTTONS] = { "RESUME", "RESTART RACE", "QUIT RACE", "DEFAULT CONTROLS", "FULL SCREEN", "FPS COUNTER", "QUIT TO TITLE", "QUIT GAME" };
    int i, n = 0, count = 0, few = fingers_only(), phone = MachineOnePlayer(), down, pitch, close, step;
    s32 l, t, r, b, corner;
    PauseItem *it;
    for (i = 0; i < BUTTONS; i++)
        count += button_there(i, few, phone) != 0;
    down = count <= 4 ? 8 : 0;          /* (a row fewer) */
    close = count > 6;
    pitch = close ? 16 : 17;
    step = MachineTapRoom(&l, &t, &r, &b, &corner);     /* (a finger's height upright, where there is room) */
    if (step < (count > 3 ? 30 : 38))
        step = count > 3 ? 30 : 38;
    s_items = 0;
    it = item(AT_NONE, PAUSE_HEADING, few ? 0 : -70, few ? -84 : -102 + down, 0, 0, "");
    if (!few) {
        if (plays_pad(s_player))
            pad_name(s_player, it->name, sizeof it->name);
        if (!it->name[0])
            snprintf(it->name, sizeof it->name, "%s", without(s_player));
        for (i = 0; i < players(); i++) {
            it = item(AT_PLAYER + i, PAUSE_PLAYER, 7 + i * 34, -103 + down, 32, 32, "");
            it->number = (u8)i;
            it->on = i == s_player;
        }
        for (i = 0; i < DEEDS; i++) {
            it = item(AT_DEED + i, PAUSE_CONTROL, i < DEEDS / 2 ? -141 : 4, (close ? -67 : -62) + down + i % (DEEDS / 2) * pitch, 137, close ? 14 : 15, k_deeds[i].name);
            it->on = s_asks && it->chosen;
            it->faint = !plays(s_player);
            if (it->on)
                snprintf(it->value, sizeof it->value, "...");
            else
                bound_name(s_player, k_deeds[i].in, it->value, sizeof it->value);
        }
    }
    for (i = 0; i < BUTTONS; i++) {
        if (!button_there(i, few, phone))
            continue;
        if (few && count > 3)
            it = item(AT_BUTTON + i, PAUSE_BUTTON, -84, -56 + n * step, 168, step - 5, names[i]);
        else if (few)
            it = item(AT_BUTTON + i, PAUSE_BUTTON, -84, -38 + n * step, 168, step - 10, names[i]);
        else
            it = item(AT_BUTTON + i, PAUSE_BUTTON, n % 2 ? 4 : -141, (close ? 31 : 42) + down + n / 2 * pitch, 137, close ? 15 : 16, names[i]);
        n++;
        if (i == DO_LEAVE && s_race & PAUSE_MAY_LEAVE_GAME)
            snprintf(it->name, sizeof it->name, "LEAVE GAME");
        if (it->chosen && s_sure)
            snprintf(it->name, sizeof it->name, "ARE YOU SURE");
        else if (i == DO_SCREEN && sbk_window_full())
            snprintf(it->name, sizeof it->name, "WINDOWED");
        else if (i == DO_FPS)
            snprintf(it->value, sizeof it->value, "%s", sbk_gfx_fps() ? "ON" : "OFF");
    }
}

/* the line at the bottom: what the control under the cursor does, or what is awaited */
static void hint_make(void)
{
    const char *what = "KEY", *leave = s_by_pad ? button_name(s_player, SBK_PAD_VIEW) : sbk_touch_shown() ? "TAP" : "ESC";
    s_hint[0] = 0;
    if (s_at < AT_BUTTON && !plays(s_player)) {
        snprintf(s_hint, sizeof s_hint, "CONNECT A CONTROLLER");
    } else if (s_asks) {
        if (sbk_touch_there() || s_player >= SBK_KEY_PLAYERS || (s_player && pad_there(s_player)))
            what = "BUTTON";
        else if (pad_there(s_player))
            what = "KEY OR BUTTON";
        snprintf(s_hint, sizeof s_hint, "PRESS A %s - %s TO CANCEL", what, leave);
    } else if (s_at >= AT_DEED && s_at < AT_BUTTON) {
        snprintf(s_hint, sizeof s_hint, "%s", k_deeds[s_at - AT_DEED].help);
    }
}

s32 MachinePauseItems(const PauseItem **items, const char **hint)
{
    *items = s_item;
    *hint = s_hint;
    return s_open ? s_items : 0;
}

s32 MachinePauseThere(void) { return sbk_devices(); }

void MachinePauseOpen(s32 player) { s_opens = player; }

/* ---- the menu ------------------------------------------------------------------------ */
static void sound(int number) { SoundPlay((s16)number, VOLUME); }

static void shut(void)
{
    s_open = 0;
    s_asks = 0;
    sbk_input_quiet();
    sbk_window_pointer(0);
}

void MachinePauseShut(void)
{
    s_opens = -1;
    if (s_open)
        shut();
}

static int place_of(int id)
{
    int i;
    for (i = 0; i < s_items && s_id[i] != id; i++)
        ;
    return i < s_items ? i : -1;
}

/* the cursor on that place; on a player it shows his controls */
static void go(int id)
{
    if (id != s_at)
        s_sure = 0;
    s_at = id;
    if (id < AT_DEED)
        s_player = id - AT_PLAYER;
}

/* the next place that way, and past the last one the first */
static void move(int act)
{
    const PauseItem *from, *to;
    int i, at = place_of(s_at), best = -1, across = act == ACT_LEFT || act == ACT_RIGHT, way = act == ACT_UP || act == ACT_LEFT ? -1 : 1;
    int least = 0;
    if (at < 0) {
        go(AT_BUTTON + DO_RESUME);
        return;
    }
    from = &s_item[at];
    for (i = 0; i < s_items; i++) {
        int dx, dy, far, worth;
        to = &s_item[i];
        dx = 2 * to->x + to->w - 2 * from->x - from->w;
        dy = to->y - from->y;
        if (i == at || s_id[i] == AT_NONE || (across ? dy != 0 : dy == 0))
            continue;
        far = (across ? dx : dy) * way;
        worth = (far > 0 ? far : far + 10000) * 1000 + (across ? 0 : dx < 0 ? -dx : dx);
        if (best < 0 || worth < least) {
            least = worth;
            best = i;
        }
    }
    if (best < 0)
        return;
    sound(SOUND_MOVES);
    /* (to the players from below: to the one that is shown) */
    go(!across && s_id[best] < AT_DEED ? AT_PLAYER + s_player : s_id[best]);
}

static void take(void)
{
    if (s_at < AT_DEED)
        return;
    if (s_at < AT_BUTTON) {
        if (!plays(s_player))
            return;
        s_asks = s_asks_from = 1;
        sound(SOUND_TAKES);
        return;
    }
    if ((s_at == AT_BUTTON + DO_RESTART || s_at == AT_BUTTON + DO_LEAVE || s_at == AT_BUTTON + DO_TITLE || s_at == AT_BUTTON + DO_QUIT) &&
        !s_sure) {
        s_sure = 1;
        sound(SOUND_TAKES);
        return;
    }
    sound(s_at == AT_BUTTON + DO_RESUME ? SOUND_OPENS : SOUND_TAKES);
    switch (s_at - AT_BUTTON) {
    case DO_RESUME:
        shut();
        break;
    case DO_DEFAULTS:
        sbk_bind_defaults(s_player);
        break;
    case DO_SCREEN:
        sbk_window_full_set(!sbk_window_full());
        break;
    case DO_FPS:
        sbk_gfx_fps_set(!sbk_gfx_fps());
        break;
    case DO_RESTART:
    case DO_LEAVE:
    case DO_TITLE:
        s_goes = s_at == AT_BUTTON + DO_TITLE ? PAUSE_TO_TITLE : s_at == AT_BUTTON + DO_LEAVE ? PAUSE_RACE_LEAVE : PAUSE_RACE_AGAIN;
        shut();
        break;
    case DO_QUIT:
        shut();
        sbk_os_end();
        break;
    }
}

static void act(int what)
{
    int i;
    switch (what) {
    case ACT_UP:
    case ACT_DOWN:
    case ACT_LEFT:
    case ACT_RIGHT:
        move(what);
        break;
    case ACT_BEFORE:
    case ACT_AFTER:
        if (fingers_only() || players() == 1)
            break;
        i = (s_player + (what == ACT_BEFORE ? PADS - 1 : 1)) % PADS;
        if (s_at < AT_DEED)
            s_at = AT_PLAYER + i;
        s_player = i;
        sound(SOUND_MOVES);
        break;
    case ACT_OK:
        take();
        break;
    case ACT_BACK:
        if (s_sure) {
            sound(SOUND_OPENS);
            s_sure = 0;
            break;
        }
        /* fallthrough */
    case ACT_SHUT:
        sound(SOUND_OPENS);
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
    case SBK_KEY_BACKSPACE: case SBK_KEY_ESCAPE: return ACT_BACK;
    case SBK_KEY_PAGEUP: return ACT_BEFORE;
    case SBK_KEY_PAGEDOWN: return ACT_AFTER;
    }
    return ACT_NONE;
}

static int pad_act(unsigned pressed)
{
    static const struct { int button, act; } k_acts[] = {
        { SBK_PAD_UP, ACT_UP }, { SBK_PAD_DOWN, ACT_DOWN }, { SBK_PAD_LEFT, ACT_LEFT }, { SBK_PAD_RIGHT, ACT_RIGHT },
        { SBK_PAD_A, ACT_OK }, { SBK_PAD_B, ACT_BACK }, { SBK_PAD_VIEW, ACT_SHUT }, { SBK_PAD_MENU, ACT_SHUT },
        { SBK_PAD_LB, ACT_BEFORE }, { SBK_PAD_RB, ACT_AFTER },
    };
    size_t i;
    for (i = 0; i < sizeof k_acts / sizeof k_acts[0]; i++)
        if (pressed >> k_acts[i].button & 1)
            return k_acts[i].act;
    return ACT_NONE;
}

/* what is under a tap or the pointer: the cursor goes there, and it is taken */
static void point(float x, float y)
{
    int i;
    if (s_asks) {
        s_asks = 0;
        return;
    }
    for (i = 0; i < s_items; i++) {
        const PauseItem *it = &s_item[i];
        if (x < it->x || x >= it->x + it->w || y < it->y - 1 || y >= it->y + it->h + 1)
            continue;
        if (s_id[i] == AT_NONE)
            continue;
        if (s_id[i] < AT_DEED)
            sound(SOUND_MOVES);
        go(s_id[i]);
        take();
        return;
    }
}

/* the awaited key or button */
static void ask(int vk, const unsigned held[PADS], const unsigned pressed[PADS], const int stick[PADS])
{
    int i, in = k_deeds[s_at - AT_DEED].in, all = 0;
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
    if (s_asks_from) {                  /* what chose the control is let go first */
        s_asks_from = all;
        return;
    }
    if (vk && s_player < SBK_KEY_PLAYERS && !(s_player && pad_there(s_player)))
        s_asks = !sbk_bind_set(s_player, in, SBK_BIND_KEY, vk);
    if (stick[s_player]) {              /* the stick that does this one: that is enough */
        if (stick[s_player] == SBK_LEFT_STICK ? in >= SBK_IN_STICK_UP : in >= SBK_IN_C_UP && in <= SBK_IN_C_RIGHT) {
            sbk_bind_stick(s_player, in);
            s_asks = 0;
        }
    } else {
        for (i = 0; i < SBK_PAD_BUTTONS && s_asks; i++)
            if (pressed[s_player] >> i & 1)
                s_asks = !sbk_bind_set(s_player, in, SBK_BIND_PAD, i);
    }
    if (!s_asks)
        sound(SOUND_TAKES);
}

s32 MachinePauseRun(s32 at_title, s32 race)
{
    const unsigned ways = 1u << SBK_PAD_UP | 1u << SBK_PAD_DOWN | 1u << SBK_PAD_LEFT | 1u << SBK_PAD_RIGHT;
    unsigned held[PADS], pressed[PADS], all = 0;
    uint32_t t = sbk_frame();
    int i, vk, was = s_open, stick[PADS];
    float x, y;
    s_title = at_title;
    s_race = race;
    for (i = 0; i < PADS; i++) {
        sbk_controller(i, &held[i], &stick[i]);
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
    if (!was) {
        if (s_opens >= 0) {             /* (START: his game controller's, or a key) */
            s_open = 1;
            s_player = s_opens < players() ? s_opens : 0;
            s_by_pad = plays_pad(s_player);
        }
        for (i = 0; i < PADS && !s_open; i++)
            if (pressed[i] >> SBK_PAD_VIEW & 1 && sbk_button_free(i, SBK_PAD_VIEW)) {
                s_open = s_by_pad = 1;
                s_player = i < players() ? i : 0;
            }
        for (; vk; vk = sbk_key_pop())
            if (!s_open && !sbk_key_back(vk) && vk == SBK_KEY_ESCAPE) {
                s_open = 1;
                s_by_pad = s_player = 0;
            }
        s_opens = -1;
        if (!s_open) {
            news_lines();
            return PAUSE_SHUT;
        }
        s_lines = 0;
        s_at = AT_BUTTON + DO_RESUME;
        s_asks = s_sure = 0;
        s_repeat = t + REPEAT_AFTER;
        sbk_touch_page(0);
        sbk_window_pointer(1);
        sound(SOUND_OPENS);
    } else {
        s_opens = -1;
        for (i = 0; i < PADS; i++)
            if (pressed[i])
                s_by_pad = 1;
        if (vk)
            s_by_pad = 0;
        if (s_asks) {
            ask(vk, held, pressed, stick);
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
        if (s_open && sbk_touch_point(&x, &y))
            point(x, y);
    }
    if (s_goes) {
        i = s_goes;
        s_goes = 0;
        return i;
    }
    if (!s_open)
        return PAUSE_SHUT;
    items_make();
    if (place_of(s_at) < 0) {           /* (it went with a game controller) */
        s_at = AT_BUTTON + DO_RESUME;
        s_asks = s_sure = 0;
        items_make();
    }
    hint_make();
    return PAUSE_OPEN;
}
