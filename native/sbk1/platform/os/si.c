/* si.c: the four controllers (include/machine.h), from the keyboard and the game
 * controllers, or from a script.
 *
 * Who plays what: every game controller is a player, in the order they were connected
 * (host_pad_read's places: one keeps its place until it is pulled). The keyboard is
 * player 1 too, and with its second set of keys player 2 while there is no second game
 * controller. So there are always two players; a third and a fourth come with their
 * game controllers, at any time.
 *
 * A script (--script FILE) takes the place of all of them. A line is
 *
 *     [pN] RETRACE BUTTONS [X Y]
 *
 * from that retrace on (60 a second, from the start of the run) player N, 1 when it is
 * left out, holds these buttons and has the stick there, until his next line. BUTTONS
 * are names joined by +, as in A+START, or - for none: A B Z START L R CU CD CL CR (the
 * C buttons) DU DD DL DR (the cross). OUT pulls his controller until his next line. X
 * and Y are the stick, -80 to 80, right and up positive, 0 when left out. Other lines:
 *
 *     pads N       N controllers are plugged in (else as many as the script speaks of)
 *     frames N     the run ends after N retraces (--frames goes before it)
 *     # ...        a comment, also after a line
 *
 * and for the pause menu (controls.c), which looks at the keys, the game controllers and the
 * pointer themselves, each in the order of its retraces:
 *
 *     key RETRACE NAME             the key, as keys.cfg calls it, is pressed
 *     controller RETRACE N [NAME]  player N's game controller comes, of that name, or goes
 *     button RETRACE N NAME        and that button of it is pressed
 *     click RETRACE X Y            the pointer is clicked there, 0 to 1 across and down the window
 *
 * and for the pad on a screen that is touched (touch.c), which makes the screen one:
 *
 *     touch RETRACE FINGER down|move|up [X Y]     where, 0 to 1 across and down the window
 *
 * With any of these START in a race opens the pause menu, as it does for a player. A script
 * that has only the console's pads gets the cartridge's own pause, as its recordings had it.
 *
 * A scripted run's Controller Paks are empty ones in memory (main.c). */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "host.h"
#include "machine.h"
#include "plat.h"
#include "sbk_keys.h"
#include "controls.h"
#include "touch.h"

#define PADS 4
#define NO_CONTROLLER 8             /* the error the console's library gives for an empty port */

typedef struct State {              /* what a player holds */
    uint16_t buttons;
    int x, y;                       /* the stick, the console's range */
} State;

/* ---- the inputs -------------------------------------------------------------------- */
#define N -1
const SbkInput sbk_inputs[SBK_INPUTS] = {
    /*                          player 1's keys                      player 2's                        game controller */
    { "A",          0x8000, { { 'X', 0 },                      { 'K', SBK_NUM(0) } },             { SBK_PAD_A, N } },
    { "B",          0x4000, { { 'Z', 0 },                      { 'J', SBK_KEY_NUMPOINT } },       { SBK_PAD_X, SBK_PAD_B } },
    { "Z",          0x2000, { { SBK_KEY_SPACE, 'C' },          { 'L', SBK_KEY_NUMPLUS } },        { SBK_PAD_LT, SBK_PAD_RT } },
    { "START",      0x1000, { { SBK_KEY_RETURN, 0 },           { 'P', SBK_KEY_NUMTIMES } },       { SBK_PAD_MENU, N } },
    { "L",          0x0020, { { 'Q', 0 },                      { 'Y', SBK_KEY_NUMSLASH } },       { SBK_PAD_LB, N } },
    { "R",          0x0010, { { 'E', 0 },                      { SBK_KEY_SEMICOLON, SBK_KEY_NUMMINUS } }, { SBK_PAD_RB, N } },
    { "CU",         0x0008, { { 'W', 0 },                      { 'I', SBK_NUM(9) } },             { SBK_PAD_Y, N } },
    { "CD",         0x0004, { { 'S', 0 },                      { 'M', SBK_NUM(3) } },             { N, N } },
    { "CL",         0x0002, { { 'A', 0 },                      { 'U', SBK_NUM(7) } },             { N, N } },
    { "CR",         0x0001, { { 'D', 0 },                      { 'O', SBK_NUM(1) } },             { N, N } },
    { "DU",         0x0800, { { 0, 0 },                        { 0, 0 } },                        { SBK_PAD_UP, N } },
    { "DD",         0x0400, { { 0, 0 },                        { 0, 0 } },                        { SBK_PAD_DOWN, N } },
    { "DL",         0x0200, { { 0, 0 },                        { 0, 0 } },                        { SBK_PAD_LEFT, N } },
    { "DR",         0x0100, { { 0, 0 },                        { 0, 0 } },                        { SBK_PAD_RIGHT, N } },
    { "STICKUP",    0,      { { SBK_KEY_UP, 0 },               { 'T', SBK_NUM(8) } },             { N, N } },
    { "STICKDOWN",  0,      { { SBK_KEY_DOWN, 0 },             { 'G', SBK_NUM(5) } },             { N, N } },
    { "STICKLEFT",  0,      { { SBK_KEY_LEFT, 0 },             { 'F', SBK_NUM(4) } },             { N, N } },
    { "STICKRIGHT", 0,      { { SBK_KEY_RIGHT, 0 },            { 'H', SBK_NUM(6) } },             { N, N } },
};
#undef N

static const struct { const char *name; uint8_t vk; } k_keys[] = {
    { "BACKSPACE", SBK_KEY_BACKSPACE }, { "TAB", SBK_KEY_TAB }, { "RETURN", SBK_KEY_RETURN }, { "SHIFT", SBK_KEY_SHIFT },
    { "CTRL", SBK_KEY_CTRL }, { "ALT", SBK_KEY_ALT }, { "ESCAPE", SBK_KEY_ESCAPE }, { "SPACE", SBK_KEY_SPACE },
    { "PAGEUP", SBK_KEY_PAGEUP }, { "PAGEDOWN", SBK_KEY_PAGEDOWN }, { "END", SBK_KEY_END }, { "HOME", SBK_KEY_HOME },
    { "LEFT", SBK_KEY_LEFT }, { "UP", SBK_KEY_UP }, { "RIGHT", SBK_KEY_RIGHT }, { "DOWN", SBK_KEY_DOWN },
    { "INSERT", SBK_KEY_INSERT }, { "DELETE", SBK_KEY_DELETE }, { "NUM*", SBK_KEY_NUMTIMES }, { "NUM+", SBK_KEY_NUMPLUS },
    { "NUM-", SBK_KEY_NUMMINUS }, { "NUM.", SBK_KEY_NUMPOINT }, { "NUM/", SBK_KEY_NUMSLASH }, { ";", SBK_KEY_SEMICOLON },
    { "=", SBK_KEY_EQUALS }, { ",", SBK_KEY_COMMA }, { "-", SBK_KEY_MINUS }, { ".", SBK_KEY_POINT }, { "/", SBK_KEY_SLASH },
    { "`", SBK_KEY_GRAVE }, { "[", SBK_KEY_LBRACKET }, { "\\", SBK_KEY_BACKSLASH }, { "]", SBK_KEY_RBRACKET },
    { "'", SBK_KEY_QUOTE },
};
static const char *const k_pads[SBK_PAD_BUTTONS] = {
    "A", "B", "X", "Y", "LB", "RB", "VIEW", "MENU", "L3", "R3", "LT", "RT", "UP", "RIGHT", "DOWN", "LEFT",
};

static int s_key[SBK_KEY_PLAYERS][SBK_INPUTS][2], s_button[PADS][SBK_INPUTS][2];   /* as keys.cfg has them */
static char s_keys_path[1100];      /* keys.cfg; none when nothing is kept */
#define KEY_HELD 1
#define KEY_FRESH 2                 /* pressed since the game last read: a tap that is over by then counts too */
static uint8_t s_vk[256];           /* the keys */
static int s_script_on;             /* a script has the controllers */

/* ---- keys.cfg ---------------------------------------------------------------------- */
void sbk_key_name(int vk, char *out, size_t n)
{
    size_t i;
    if ((vk >= '0' && vk <= '9') || (vk >= 'A' && vk <= 'Z')) {
        snprintf(out, n, "%c", vk);
        return;
    }
    if (vk >= SBK_KEY_NUM0 && vk < SBK_KEY_NUM0 + 10) {
        snprintf(out, n, "NUM%d", vk - SBK_KEY_NUM0);
        return;
    }
    if (vk >= SBK_KEY_F1 && vk < SBK_KEY_F1 + 12) {
        snprintf(out, n, "F%d", vk - SBK_KEY_F1 + 1);
        return;
    }
    for (i = 0; i < sizeof k_keys / sizeof k_keys[0]; i++)
        if (k_keys[i].vk == vk) {
            snprintf(out, n, "%s", k_keys[i].name);
            return;
        }
    snprintf(out, n, "NONE");
}

/* the key or button of that name; none is 0 for a key and -1 for a button; -2 for a name
 * that is not one */
static int name_key(const char *s)
{
    char name[16];
    int vk;
    if (!strcmp(s, "NONE"))
        return 0;
    for (vk = 1; vk < 256; vk++) {
        sbk_key_name(vk, name, sizeof name);
        if (strcmp(name, "NONE") && !strcmp(name, s))
            return vk;
    }
    return -2;
}

static int name_button(const char *s)
{
    int i;
    if (!strcmp(s, "NONE"))
        return -1;
    for (i = 0; i < SBK_PAD_BUTTONS; i++)
        if (!strcmp(k_pads[i], s))
            return i;
    return -2;
}

static void upper(char *s)
{
    for (; *s; s++)
        if (*s >= 'a' && *s <= 'z')
            *s = (char)(*s - 'a' + 'A');
}

static void keys_write(void)
{
    FILE *f = s_keys_path[0] ? fopen(s_keys_path, "w") : NULL;
    char a[16], b[16];
    int set, in;
    if (!f)
        return;
    fprintf(f, "# Snowboard Kids: the keys and the game controllers' buttons that are the N64 pad's.\n"
               "# KEYS1 is player 1's keys, KEYS2 player 2's while there is no second game controller,\n"
               "# PAD1 to PAD4 the buttons of each player's (PAD alone: of all four). Each line names an\n"
               "# input and one or two keys or buttons for it. A game controller's left stick is always\n"
               "# the stick and its right stick the C buttons. The pause menu (Escape, or View on a game\n"
               "# controller) sets them too. Escape is that menu's own. Delete this file to have the\n"
               "# defaults again.\n"
               "# Keys: letters, digits, NUM0 to NUM9, F1 to F12, NONE");
    for (in = 0; in < (int)(sizeof k_keys / sizeof k_keys[0]); in++)
        fprintf(f, "%s%s", in % 12 ? " " : "\n#   ", k_keys[in].name);
    fprintf(f, "\n# Buttons:");
    for (in = 0; in < SBK_PAD_BUTTONS; in++)
        fprintf(f, " %s", k_pads[in]);
    fprintf(f, "\n");
    for (set = 0; set < 2; set++) {
        fprintf(f, "\n");
        for (in = 0; in < SBK_INPUTS; in++) {
            sbk_key_name(s_key[set][in][0], a, sizeof a);
            sbk_key_name(s_key[set][in][1], b, sizeof b);
            fprintf(f, "KEYS%d %-10s %s%s%s\n", set + 1, sbk_inputs[in].name, a, s_key[set][in][1] ? " " : "",
                    s_key[set][in][1] ? b : "");
        }
    }
    for (set = 0; set < PADS; set++) {
        fprintf(f, "\n");
        for (in = 0; in < SBK_INPUTS; in++) {
            const int *b = s_button[set][in];
            fprintf(f, "PAD%d  %-10s %s%s%s\n", set + 1, sbk_inputs[in].name, b[0] < 0 ? "NONE" : k_pads[b[0]],
                    b[1] < 0 ? "" : " ", b[1] < 0 ? "" : k_pads[b[1]]);
        }
    }
    fclose(f);
}

static void defaults(int player)
{
    int in, n;
    for (in = 0; in < SBK_INPUTS; in++)
        for (n = 0; n < 2; n++) {
            if (player < SBK_KEY_PLAYERS)
                s_key[player][in][n] = sbk_inputs[in].key[player][n];
            s_button[player][in][n] = sbk_inputs[in].pad[n];
        }
}

/* taken out of an input's two, and another put there; none goes last */
static void bind_change(int two[2], int code, int other, int none)
{
    if (two[0] == code)
        two[0] = other;
    else if (two[1] == code)
        two[1] = other;
    if (two[0] == none) {
        two[0] = two[1];
        two[1] = none;
    }
}

/* Escape is the pause menu's: a keys.cfg from before that gave it to START, which has Return
 * then, unless that is another's */
static void menu_key_free(void)
{
    int set, in;
    for (set = 0; set < SBK_KEY_PLAYERS; set++)
        for (in = 0; in < SBK_INPUTS; in++) {
            bind_change(s_key[set][in], SBK_KEY_ESCAPE, 0, 0);
            bind_change(s_key[set][in], SBK_KEY_ESCAPE, 0, 0);
        }
    if (!s_key[0][SBK_IN_START][0] && sbk_key_free(SBK_KEY_RETURN))
        s_key[0][SBK_IN_START][0] = SBK_KEY_RETURN;
}

/* the defaults, and over them keys.cfg in the folder dir (NULL: the defaults alone) */
void sbk_keys_load(const char *dir)
{
    char line[256], kind[16], name[16], a[16], b[16];
    FILE *f;
    int in, n, set, last, v[2];
    memset(s_vk, 0, sizeof s_vk);
    for (set = 0; set < PADS; set++)
        defaults(set);
    if (!dir)
        return;
    snprintf(s_keys_path, sizeof s_keys_path, "%s/keys.cfg", dir);
    if (!(f = fopen(s_keys_path, "r"))) {
        keys_write();
        return;
    }
    while (fgets(line, sizeof line, f)) {
        if (line[0] == '#')
            continue;
        upper(line);
        strcpy(b, "NONE");
        n = sscanf(line, "%15s %15s %15s %15s", kind, name, a, b);
        if (n < 3)
            continue;
        for (in = 0; in < SBK_INPUTS && strcmp(name, sbk_inputs[in].name); in++)
            ;
        if (!strcmp(kind, "KEYS1") || !strcmp(kind, "KEYS2")) {
            set = last = kind[4] - '1';
            v[0] = name_key(a);
            v[1] = name_key(b);
        } else if (!strcmp(kind, "PAD") || (!strncmp(kind, "PAD", 3) && kind[3] >= '1' && kind[3] < '1' + PADS && !kind[4])) {
            set = kind[3] ? kind[3] - '1' : 0;
            last = kind[3] ? set : PADS - 1;
            v[0] = name_button(a);
            v[1] = name_button(b);
        } else {
            set = last = -1;
            v[0] = v[1] = -2;
        }
        if (in == SBK_INPUTS || set < 0 || v[0] == -2 || v[1] == -2) {
            line[strcspn(line, "\r\n")] = 0;
            fprintf(stderr, "sbk: %s: not understood: %s\n", s_keys_path, line);
            continue;
        }
        for (; set <= last; set++)
            for (n = 0; n < 2; n++)
                if (kind[0] == 'P')
                    s_button[set][in][n] = v[n];
                else
                    s_key[set][in][n] = v[n];
    }
    fclose(f);
    menu_key_free();
}

int sbk_bind(int player, int in, int kind, int n)
{
    if (kind == SBK_BIND_KEY)
        return player < SBK_KEY_PLAYERS ? s_key[player][in][n] : 0;
    return s_button[player][in][n];
}

static int *bound(int player, int in, int kind) { return kind == SBK_BIND_KEY ? s_key[player][in] : s_button[player][in]; }

/* without these nobody comes through the menus */
static int needed(int in) { return in == SBK_IN_A || in == SBK_IN_B || in == SBK_IN_START; }

int sbk_bind_set(int player, int in, int kind, int code)
{
    int none = kind == SBK_BIND_KEY ? 0 : -1, *mine, *has = NULL, i, set, old;
    if (kind == SBK_BIND_KEY && player >= SBK_KEY_PLAYERS)
        return 0;
    mine = bound(player, in, kind);
    old = mine[0] == code ? mine[1] : mine[0];
    /* (one keyboard: a key is one player's) */
    for (set = kind == SBK_BIND_KEY ? 0 : player; set < (kind == SBK_BIND_KEY ? SBK_KEY_PLAYERS : player + 1); set++)
        for (i = 0; i < SBK_INPUTS; i++) {
            int *two = bound(set, i, kind);
            if (two == mine || (two[0] != code && two[1] != code))
                continue;
            if (old == none && needed(i) && (two[0] == none || two[1] == none))
                return 0;
            has = two;
        }
    if (has)
        bind_change(has, code, old, none);
    mine[0] = code;
    mine[1] = none;
    keys_write();
    return 1;
}

void sbk_bind_stick(int player, int in)
{
    s_button[player][in][0] = s_button[player][in][1] = -1;
    keys_write();
}

void sbk_bind_defaults(int player)
{
    int in, n, k;
    defaults(player);
    /* the other player's keys that are this one's again */
    if (player < SBK_KEY_PLAYERS)
        for (in = 0; in < SBK_INPUTS; in++)
            for (n = 0; n < 2; n++)
                for (k = 0; k < SBK_INPUTS && s_key[player][in][n]; k++)
                    bind_change(s_key[1 - player][k], s_key[player][in][n], 0, 0);
    keys_write();
}

int sbk_button_free(int player, int button)
{
    int in;
    for (in = 0; in < SBK_INPUTS; in++)
        if (s_button[player][in][0] == button || s_button[player][in][1] == button)
            return 0;
    return 1;
}

int sbk_key_free(int vk)
{
    int set, in;
    for (set = 0; set < SBK_KEY_PLAYERS; set++)
        for (in = 0; in < SBK_INPUTS; in++)
            if (s_key[set][in][0] == vk || s_key[set][in][1] == vk)
                return 0;
    return 1;
}

/* ---- the keyboard ------------------------------------------------------------------ */
/* the keys that went down and were not asked for yet (sbk_key_pop); the oldest go when they
 * are many */
#define DOWNS 16
static uint8_t s_down[DOWNS];
static unsigned s_downs, s_downs_seen;

static void key_down(int vk)
{
    s_down[s_downs++ % DOWNS] = (uint8_t)vk;
    if (s_downs - s_downs_seen > DOWNS)
        s_downs_seen = s_downs - DOWNS;
}

void sbk_input_key(int vk, int down)
{
    if (vk <= 0 || vk > 255)
        return;
    /* (Alt+Tab and the like are the system's) */
    if (down && !(s_vk[vk] & KEY_HELD) && !s_script_on && !(s_vk[SBK_KEY_ALT] & KEY_HELD) && !(s_vk[SBK_KEY_CTRL] & KEY_HELD))
        key_down(vk);
    if (!down)
        s_vk[vk] &= (uint8_t)~KEY_HELD;
    else if (!(s_vk[vk] & KEY_HELD))
        s_vk[vk] = KEY_HELD | KEY_FRESH;
}

/* the stick from four ways: full tilt, at the corners of the console stick's gate */
static void stick_from_ways(State *s, int up, int down, int left, int right)
{
    int x = right - left, y = up - down, far = x && y ? 70 : 80;
    if (x || y) {
        s->x = x * far;
        s->y = y * far;
    }
}

static State keyboard(int set)
{
    State s = { 0, 0, 0 };
    int in, held[SBK_INPUTS];
    for (in = 0; in < SBK_INPUTS; in++) {
        held[in] = (s_key[set][in][0] && s_vk[s_key[set][in][0]]) || (s_key[set][in][1] && s_vk[s_key[set][in][1]]);
        if (held[in])
            s.buttons |= sbk_inputs[in].button;
    }
    stick_from_ways(&s, held[SBK_IN_STICK_UP], held[SBK_IN_STICK_DOWN], held[SBK_IN_STICK_LEFT], held[SBK_IN_STICK_RIGHT]);
    return s;
}

/* ---- the game controllers ---------------------------------------------------------- */
/* a round stick (-1 to 1) as the console's: past a small dead zone, the travel stretched
 * to the whole range and to its gate, an octagon that lies 80 out at the four ways and at
 * 70, 70 between them (a round stick's corners would else only reach 57) */
static void console_stick(float fx, float fy, State *s)
{
    const float dead = 0.12f;
    float r = sqrtf(fx * fx + fy * fy), ax = fabsf(fx), ay = fabsf(fy), t, gate, k;
    if (r <= dead)
        return;
    /* the gate's edge in this eighth runs from (80, 0) to (70, 70), x = 80 - y / 7 (or
       mirrored); the stick's direction y = t x meets it 80 / (1 + t / 7) along x */
    t = ax >= ay ? ay / ax : ax / ay;
    gate = 80.0f / (1.0f + t / 7.0f) * sqrtf(1.0f + t * t);
    k = (r > 1 ? 1 : (r - dead) / (1 - dead)) * gate / r;
    s->x = (int)lroundf(fx * k);
    s->y = (int)lroundf(fy * k);
}

static State controller(int player, const host_pad *p)
{
    State s = { 0, 0, 0 };
    int in, k, held[SBK_INPUTS];
    console_stick(p->x, -p->y, &s);
    if (p->ry < -0.5f) s.buttons |= sbk_inputs[SBK_IN_C_UP].button;
    if (p->ry > 0.5f)  s.buttons |= sbk_inputs[SBK_IN_C_DOWN].button;
    if (p->rx < -0.5f) s.buttons |= sbk_inputs[SBK_IN_C_LEFT].button;
    if (p->rx > 0.5f)  s.buttons |= sbk_inputs[SBK_IN_C_RIGHT].button;
    for (in = 0; in < SBK_INPUTS; in++) {
        held[in] = 0;
        for (k = 0; k < 2; k++)
            if (s_button[player][in][k] >= 0 && p->buttons >> s_button[player][in][k] & 1)
                held[in] = 1;
        if (held[in])
            s.buttons |= sbk_inputs[in].button;
    }
    stick_from_ways(&s, held[SBK_IN_STICK_UP], held[SBK_IN_STICK_DOWN], held[SBK_IN_STICK_LEFT], held[SBK_IN_STICK_RIGHT]);
    return s;
}

/* ---- the script -------------------------------------------------------------------- */
typedef struct Event {
    uint32_t retrace;
    uint16_t buttons;
    int8_t x, y;
    uint8_t out;                    /* the controller is pulled */
} Event;
static Event *s_event[PADS];
static int s_events[PADS];
static int s_script_pads;

/* what a script does with keys, game controllers and the pointer, for the pause menu */
typedef struct Press {
    uint32_t retrace;
    int player, code;               /* -1 a key; the key or button; PRESS_COMES, PRESS_GOES, PRESS_POINTS */
    float x, y;                     /* where the pointer is */
    char name[32];
} Press;
enum { PRESS_COMES = 1000, PRESS_GOES, PRESS_POINTS };
#define PRESS_LASTS 4               /* retraces a button is held */
static Press *s_press;
static int s_presses, s_pressed;    /* how many there are; and that were done */
static struct { int there; char name[32]; unsigned buttons; uint32_t until; } s_acted[PADS];

/* and with the fingers */
typedef struct Touch {
    uint32_t retrace;
    int finger, what;               /* HOST_TOUCH_* */
    float x, y;
} Touch;
static Touch *s_touch;
static int s_touches, s_touched;    /* how many there are; and that were done */

int sbk_scripted(void) { return s_script_on; }

static void script_wrong(const char *path, int line, const char *what)
{
    fprintf(stderr, "sbk: %s, line %d: %s\n", path, line, what);
    exit(1);
}

static int stick_number(const char *s)
{
    int v = atoi(s);
    return v < -80 ? -80 : v > 80 ? 80 : v;
}

void sbk_script_load(const char *path)
{
    FILE *f = fopen(path, "r");
    char line[256];
    int at = 0;
    if (!f) {
        fprintf(stderr, "sbk: no script %s\n", path);
        exit(1);
    }
    s_script_on = 1;
    while (fgets(line, sizeof line, f)) {
        char *w[6], *c, *next;
        int n = 0, first = 0, player = 0, in;
        Event e;
        at++;
        line[strcspn(line, "#\r\n")] = 0;
        for (c = strtok(line, " \t"); c && n < 6; c = strtok(NULL, " \t"))
            w[n++] = c;
        if (n == 0)
            continue;
        if (!strcmp(w[0], "frames") && n == 2) {
            if (!sbk_config.frames)
                sbk_config.frames = atoi(w[1]);
            continue;
        }
        if (!strcmp(w[0], "pads") && n == 2) {
            s_script_pads = atoi(w[1]);
            if (s_script_pads < 0 || s_script_pads > PADS)
                script_wrong(path, at, "there are 0 to 4 pads");
            continue;
        }
        if (!strcmp(w[0], "key") || !strcmp(w[0], "button") || !strcmp(w[0], "controller") || !strcmp(w[0], "click")) {
            Press p;
            memset(&p, 0, sizeof p);
            p.player = -1;
            if (n < 3)
                script_wrong(path, at, "something is missing");
            p.retrace = (uint32_t)strtoul(w[1], NULL, 10);
            if (w[0][0] == 'c' && w[0][1] == 'l') {
                if (n != 4)
                    script_wrong(path, at, "a click's line is click RETRACE X Y");
                p.x = (float)atof(w[2]);
                p.y = (float)atof(w[3]);
            } else if (w[0][0] != 'k') {
                p.player = atoi(w[2]) - 1;
                if (p.player < 0 || p.player >= PADS)
                    script_wrong(path, at, "there are 4 players");
            }
            if (w[0][0] == 'c' && w[0][1] == 'l') {
                p.code = PRESS_POINTS;
            } else if (w[0][0] == 'c') {
                p.code = n > 3 ? PRESS_COMES : PRESS_GOES;
                for (in = 3; in < n; in++)
                    snprintf(p.name + strlen(p.name), sizeof p.name - strlen(p.name), "%s%s", in > 3 ? " " : "", w[in]);
            } else {
                char *name = w[n - 1];
                upper(name);
                p.code = w[0][0] == 'k' ? name_key(name) : name_button(name);
                if (p.code < 0)
                    script_wrong(path, at, "there is no such key or button");
            }
            if (s_presses && s_press[s_presses - 1].retrace > p.retrace)
                script_wrong(path, at, "these lines go from one retrace to a later one");
            s_press = (Press *)realloc(s_press, (size_t)(s_presses + 1) * sizeof(Press));
            if (!s_press)
                script_wrong(path, at, "no memory");
            s_press[s_presses++] = p;
            continue;
        }
        if (!strcmp(w[0], "touch")) {
            Touch t;
            memset(&t, 0, sizeof t);
            t.what = n < 4 ? -1 : !strcmp(w[3], "down") ? HOST_TOUCH_DOWN : !strcmp(w[3], "move") ? HOST_TOUCH_MOVED
                     : !strcmp(w[3], "up") ? HOST_TOUCH_UP : -1;
            if (t.what < 0 || (t.what != HOST_TOUCH_UP && n != 6))
                script_wrong(path, at, "a finger's line is touch RETRACE FINGER down|move|up [X Y]");
            t.retrace = (uint32_t)strtoul(w[1], NULL, 10);
            t.finger = atoi(w[2]);
            if (n == 6) {
                t.x = (float)atof(w[4]);
                t.y = (float)atof(w[5]);
            }
            if (s_touches && s_touch[s_touches - 1].retrace > t.retrace)
                script_wrong(path, at, "the fingers' lines go from one retrace to a later one");
            s_touch = (Touch *)realloc(s_touch, (size_t)(s_touches + 1) * sizeof(Touch));
            if (!s_touch)
                script_wrong(path, at, "no memory");
            s_touch[s_touches++] = t;
            sbk_touch_script();
            continue;
        }
        if ((w[0][0] == 'p' || w[0][0] == 'P') && w[0][1] >= '1' && w[0][1] < '1' + PADS && !w[0][2]) {
            player = w[0][1] - '1';
            first = 1;
        }
        if (n - first != 2 && n - first != 4)
            script_wrong(path, at, "a line is [pN] RETRACE BUTTONS [X Y]");
        memset(&e, 0, sizeof e);
        e.retrace = (uint32_t)strtoul(w[first], &c, 10);
        if (*c)
            script_wrong(path, at, "the retrace is not a number");
        upper(w[first + 1]);
        for (c = w[first + 1]; c && strcmp(c, "-"); c = next) {
            if ((next = strchr(c, '+')) != NULL)
                *next++ = 0;
            if (!strcmp(c, "OUT")) {
                e.out = 1;
                continue;
            }
            for (in = 0; in < SBK_INPUTS && (!sbk_inputs[in].button || strcmp(c, sbk_inputs[in].name)); in++)
                ;
            if (in == SBK_INPUTS)
                script_wrong(path, at, "there is no such button");
            e.buttons |= sbk_inputs[in].button;
        }
        if (n - first == 4) {
            e.x = (int8_t)stick_number(w[first + 2]);
            e.y = (int8_t)stick_number(w[first + 3]);
        }
        if (s_events[player] && s_event[player][s_events[player] - 1].retrace > e.retrace)
            script_wrong(path, at, "a player's lines go from one retrace to a later one");
        s_event[player] = (Event *)realloc(s_event[player], (size_t)(s_events[player] + 1) * sizeof(Event));
        if (!s_event[player])
            script_wrong(path, at, "no memory");
        s_event[player][s_events[player]++] = e;
    }
    fclose(f);
    if (s_script_pads == 0) {
        s_script_pads = s_touches > 0;
        for (at = 0; at < PADS; at++)
            if (s_events[at])
                s_script_pads = at + 1;
    }
}

/* a player's line at this retrace, NULL before his first */
static const Event *script_now(int player)
{
    static int at[PADS];            /* the line he was at when he was last asked for */
    uint32_t now = sbk_frame();
    if (!s_events[player] || s_event[player][0].retrace > now)
        return NULL;
    while (at[player] + 1 < s_events[player] && s_event[player][at[player] + 1].retrace <= now)
        at[player]++;
    return &s_event[player][at[player]];
}

/* the script's presses up to now */
static void presses_do(void)
{
    uint32_t now = sbk_frame();
    int i;
    for (i = 0; i < PADS; i++)
        if (s_acted[i].buttons && s_acted[i].until <= now)
            s_acted[i].buttons = 0;
    for (; s_pressed < s_presses && s_press[s_pressed].retrace <= now; s_pressed++) {
        const Press *p = &s_press[s_pressed];
        if (p->code == PRESS_POINTS) {
            int w, h;
            sbk_gfx_size(&w, &h);
            sbk_touch_click(p->x * (float)w, p->y * (float)h);
        } else if (p->player < 0) {
            key_down(p->code);
        } else if (p->code >= PRESS_COMES) {
            s_acted[p->player].there = p->code == PRESS_COMES;
            memcpy(s_acted[p->player].name, p->name, sizeof p->name);
        } else {
            s_acted[p->player].buttons |= 1u << p->code;
            s_acted[p->player].until = now + PRESS_LASTS;
        }
    }
}

static void touches_do(void)
{
    int w, h;
    sbk_gfx_size(&w, &h);
    for (; s_touched < s_touches && s_touch[s_touched].retrace <= sbk_frame(); s_touched++) {
        const Touch *t = &s_touch[s_touched];
        sbk_touch_finger(t->finger, t->what, t->x * (float)w, t->y * (float)h);
    }
}

/* ---- for the pause menu (controls.h) ------------------------------------------------ */
int sbk_devices(void) { return !s_script_on || s_presses > 0 || s_touches > 0; }

int sbk_key_pop(void)
{
    int vk = 0;
    if (s_script_on)
        presses_do();
    sbk_os_lock();
    if (s_downs_seen != s_downs)
        vk = s_down[s_downs_seen++ % DOWNS];
    sbk_os_unlock();
    return vk;
}

int sbk_controller(int player, unsigned *buttons, int *stick)
{
    const float far = 0.6f;
    host_pad p;
    *buttons = 0;
    *stick = 0;
    if (s_script_on) {
        presses_do();
        *buttons = s_acted[player].buttons;
        return s_acted[player].there;
    }
    if (!host_pad_read(player, &p))
        return 0;
    *buttons = p.buttons;
    if (p.y < -far) *buttons |= 1u << SBK_PAD_UP;
    if (p.y > far)  *buttons |= 1u << SBK_PAD_DOWN;
    if (p.x < -far) *buttons |= 1u << SBK_PAD_LEFT;
    if (p.x > far)  *buttons |= 1u << SBK_PAD_RIGHT;
    if (*buttons != p.buttons)
        *stick = SBK_LEFT_STICK;
    else if (fabsf(p.rx) > far || fabsf(p.ry) > far)
        *stick = SBK_RIGHT_STICK;
    return 1;
}

int sbk_controller_name(int player, char *out, size_t n)
{
    if (!s_script_on)
        return host_pad_name(player, out, (int)n);
    presses_do();
    if (s_acted[player].there)
        snprintf(out, n, "%s", s_acted[player].name);
    return s_acted[player].there;
}

/* Escape and Backspace as the way back (MachineKeysBack): told in each tick of such a screen */
#define BACK_LASTS 4                /* retraces after which a screen that says nothing is no longer there */
#define BACK_PRESS 6                /* retraces the press lasts */
static uint32_t s_back_told, s_back_until;
static int s_back_there;

void MachineKeysBack(void)
{
    s_back_told = sbk_frame();
    s_back_there = 1;
}

int sbk_key_back(int vk)
{
    int in, n;
    if (!s_back_there || sbk_frame() - s_back_told > BACK_LASTS || (vk != SBK_KEY_ESCAPE && vk != SBK_KEY_BACKSPACE))
        return 0;
    for (in = 0; in < SBK_INPUTS; in++)     /* (a key the player has for something is that) */
        for (n = 0; n < 2; n++)
            if (s_key[0][in][n] == vk)
                return 0;
    s_back_until = sbk_frame() + BACK_PRESS;
    return 1;
}

static uint16_t s_quiet[PADS];      /* the buttons kept from the game */

void sbk_input_quiet(void) { memset(s_quiet, 0xFF, sizeof s_quiet); }

/* ---- what the game asks ------------------------------------------------------------ */
u8 MachinePadsPresent(void)
{
    u8 there = 0;
    int i;
    if (s_script_on) {
        for (i = 0; i < s_script_pads; i++) {
            const Event *e = script_now(i);
            if (!e || !e->out)
                there |= (u8)(1 << i);
        }
        return there;
    }
    for (i = 0; i < PADS; i++)
        if (i < (sbk_touch_there() ? 1 : 2) || host_pad_there(i))      /* (the keyboard's two, or the fingers' one) */
            there |= (u8)(1 << i);
    return there;
}

void MachinePadsRead(OSContPad pads[4])
{
    u8 there = MachinePadsPresent();
    State keys[SBK_KEY_PLAYERS], fingers = { 0, 0, 0 };
    int i;
    memset(pads, 0, PADS * sizeof pads[0]);
    sbk_os_lock();
    for (i = 0; i < SBK_KEY_PLAYERS; i++)
        keys[i] = keyboard(i);
    for (i = 0; i < 256; i++)
        s_vk[i] &= (uint8_t)~KEY_FRESH;     /* (read) */
    sbk_os_unlock();
    if (sbk_touch_there()) {
        float x, y;
        if (s_script_on)
            touches_do();
        sbk_touch_read(&fingers.buttons, &x, &y);
        console_stick(x, -y, &fingers);
    }
    for (i = 0; i < PADS; i++) {
        State s = { 0, 0, 0 };
        if (!(there >> i & 1)) {
            pads[i].errno_ = NO_CONTROLLER;
            continue;
        }
        if (s_script_on) {
            const Event *e = script_now(i);
            if (e) {
                s.buttons = e->buttons;
                s.x = e->x;
                s.y = e->y;
            }
        } else {
            host_pad hp;
            int got = host_pad_read(i, &hp);
            if (got)
                s = controller(i, &hp);
            if (i == 0 || (i == 1 && !got)) {
                State k = keys[i];
                s.buttons |= k.buttons;
                if (k.x || k.y) {
                    s.x = k.x;
                    s.y = k.y;
                }
            }
        }
        if (i == 0) {
            s.buttons |= fingers.buttons;
            if (fingers.x || fingers.y) {
                s.x = fingers.x;
                s.y = fingers.y;
            }
        }
        if (i == 0 && sbk_frame() < s_back_until)
            s.buttons |= 0x4000;        /* B */
        s_quiet[i] &= s.buttons;
        pads[i].button = s.buttons & (uint16_t)~s_quiet[i];
        pads[i].stick_x = (s8)s.x;
        pads[i].stick_y = (s8)s.y;
    }
}

/* ---- the motors --------------------------------------------------------------------- */
static uint8_t s_motor[PADS];       /* it runs, as far as was asked */

s32 MachineRumblePresent(s32 pad) { return pad >= 0 && pad < PADS && (MachinePadsPresent() >> pad & 1); }

void MachineRumbleSet(s32 pad, s32 on)
{
    if (pad < 0 || pad >= PADS || s_script_on)
        return;
    sbk_os_lock();
    on = on != 0 && !sbk_os_paused();   /* (the game may still finish a frame then) */
    if (s_motor[pad] != on) {
        s_motor[pad] = (uint8_t)on;
        host_pad_rumble(pad, on);
    }
    sbk_os_unlock();
}

/* the window is not in front any more: its key-ups go elsewhere, and the game that would
 * stop the motors stands still */
void sbk_input_release(void)
{
    int i;
    sbk_os_lock();
    memset(s_vk, 0, sizeof s_vk);
    sbk_os_unlock();
    sbk_touch_release();
    for (i = 0; i < PADS; i++)
        MachineRumbleSet(i, 0);
}
