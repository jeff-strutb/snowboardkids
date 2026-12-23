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
 * A script can also say what the devices do, for a check of what is between them and the
 * game. Then the run is as a player's: with keys.cfg, the pause menu and the notes
 * about controllers, which are left out of other scripted runs. Its lines are
 *
 *     key RETRACE KEYS             the keyboard's keys that are held, as keys.cfg names them
 *     devN RETRACE BUTTONS [X Y]   game controller N: its own buttons (A B X Y LB RB VIEW
 *                                  MENU L3 R3 LT RT UP RIGHT DOWN LEFT) and left stick; it
 *                                  is there from its first line on, OUT pulls it
 *     nameN TEXT                   its maker's name for it, _ for a space
 *     touch RETRACE FINGER X Y     a finger, 0 to 9, is put down or moves; X and Y in thousandths
 *                                  of the window. Then - for X and Y: it is lifted
 *
 *     mouse RETRACE X Y [-]        the mouse, in thousandths too; it is clicked there unless a - follows
 *
 * Escape and a game controller's View button are the pause menu's (src/menu/pause_menu.c) and
 * can be nothing else. The menu goes by keys and buttons of its own (menu_held), whatever the
 * players have chosen, so that nobody can lock himself out of it.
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
#include "sbk_touch.h"
#include "../gfx/screen.h"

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
    { "START",      0x1000, { { SBK_KEY_RETURN, 0 },            { 'P', SBK_KEY_NUMTIMES } },    { SBK_PAD_MENU, N } },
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

/* as keys.cfg has them: the two keyboard players' keys, each player's controller's buttons.
 * They, the keys held and the wait below are under sbk_os_lock */
static int s_key[2][SBK_INPUTS][2], s_button[PADS][SBK_INPUTS][2];
static char s_keys_path[1100];      /* where they are kept; "" for nowhere */
#define KEY_HELD 1
#define KEY_FRESH 2                 /* pressed since the game last read: a tap that is over by then counts too */
static uint8_t s_vk[256];           /* the keys */

/* ---- keys.cfg ---------------------------------------------------------------------- */
static void key_name(int vk, char *out, size_t n)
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

/* keys.cfg has a name for it: another could not be kept */
static int key_known(int vk)
{
    char name[16];
    key_name(vk, name, sizeof name);
    return strcmp(name, "NONE") != 0;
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
        key_name(vk, name, sizeof name);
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
    fprintf(f, "# Snowboard Kids 2: the keys and the game controllers' buttons that are the N64 pad's.\n"
               "# KEYS1 is player 1's keys, KEYS2 player 2's while there is no second game controller,\n"
               "# PAD1 to PAD4 the buttons of each player's game controller (PAD: of all four). Each line\n"
               "# names an input and one or two keys or buttons for it. A game controller's left stick is\n"
               "# always the stick and its right stick the C buttons. The game's pause menu changes these\n"
               "# too. ESCAPE and VIEW open it and can be nothing else. Delete this file to have the\n"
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
            key_name(s_key[set][in][0], a, sizeof a);
            key_name(s_key[set][in][1], b, sizeof b);
            fprintf(f, "KEYS%d %-10s %s%s%s\n", set + 1, sbk_inputs[in].name, a, s_key[set][in][1] ? " " : "",
                    s_key[set][in][1] ? b : "");
        }
    }
    for (set = 0; set < PADS; set++) {
        fprintf(f, "\n");
        for (in = 0; in < SBK_INPUTS; in++) {
            const int *b2 = s_button[set][in];
            fprintf(f, "PAD%d  %-10s %s%s%s\n", set + 1, sbk_inputs[in].name, b2[0] < 0 ? "NONE" : k_pads[b2[0]],
                    b2[1] < 0 ? "" : " ", b2[1] < 0 ? "" : k_pads[b2[1]]);
        }
    }
    fclose(f);
}

static void keys_default(int player)
{
    int in, n;
    for (in = 0; in < SBK_INPUTS; in++)
        for (n = 0; n < 2; n++) {
            if (player < 2)
                s_key[player][in][n] = sbk_inputs[in].key[player][n];
            s_button[player][in][n] = sbk_inputs[in].pad[n];
        }
}

/* the defaults, and over them keys.cfg in the folder dir (NULL: the defaults alone) */
void sbk_keys_load(const char *dir)
{
    char line[256], kind[16], name[16], a[16], b[16];
    FILE *f;
    int in, n, set, v[2];
    memset(s_vk, 0, sizeof s_vk);
    for (n = 0; n < PADS; n++)
        keys_default(n);
    s_keys_path[0] = 0;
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
            set = kind[4] - '1';
            v[0] = name_key(a);
            v[1] = name_key(b);
        } else if (!strncmp(kind, "PAD", 3) && (!kind[3] || (kind[3] >= '1' && kind[3] < '1' + PADS && !kind[4]))) {
            set = kind[3] ? 2 + kind[3] - '1' : 2 + PADS;       /* (the last: all of them) */
            v[0] = name_button(a);
            v[1] = name_button(b);
        } else {
            set = -1;
            v[0] = v[1] = -2;
        }
        if (in == SBK_INPUTS || set < 0 || v[0] == -2 || v[1] == -2) {
            line[strcspn(line, "\r\n")] = 0;
            fprintf(stderr, "sbk: %s: not understood: %s\n", s_keys_path, line);
            continue;
        }
        for (n = 0; n < 2; n++)     /* (a file from before the pause menu may have its two) */
            if (set < 2 ? v[n] == SBK_KEY_ESCAPE : v[n] == SBK_PAD_VIEW)
                v[n] = set < 2 ? 0 : -1;
        if (v[0] == (set < 2 ? 0 : -1)) {
            v[0] = v[1];
            v[1] = set < 2 ? 0 : -1;
        }
        for (n = 0; n < 2; n++)
            if (set < 2)
                s_key[set][in][n] = v[n];
            else if (set < 2 + PADS)
                s_button[set - 2][in][n] = v[n];
            else
                s_button[0][in][n] = s_button[1][in][n] = s_button[2][in][n] = s_button[3][in][n] = v[n];
    }
    fclose(f);
}

/* ---- choosing them in the game (src/menu/pause_menu.c) ------------------------------ */
enum { KEY, BUTTON };               /* the two kinds of code */
static int s_wait_player, s_wait_input = -1;    /* whose input waits for its new key or button */
static int s_wait_hold;             /* what ended the wait may still be held */
static int s_wait_keys;             /* a key will do, not only a button */
static int s_wait_refused;          /* the last one pressed could not be taken */
static unsigned s_wait_was;         /* the buttons that were held already */
static int s_last_pad;              /* player 1 used his controller last, not the keys */

static int *codes(int player, int kind, int in) { return kind == KEY ? s_key[player][in] : s_button[player][in]; }

/* without these nobody comes through the menus */
static int needed(int in) { return in == SBK_IN_A || in == SBK_IN_B || in == SBK_IN_START; }

/* the input takes this key or button, alone. Another input that had it gets in exchange what
 * this one had; the two players at the keyboard share its keys, so there it may be the other's. 0:
 * that would leave a needed one with nothing, so it is not done */
static int bind(int player, int kind, int in, int code)
{
    int none = kind == KEY ? 0 : -1, *mine = codes(player, kind, in), *his;
    int first = kind == KEY ? 0 : player, last = kind == KEY ? 1 : player;
    int old = mine[0] != code ? mine[0] : mine[1], give = old, o, k, p;
    for (p = first; p <= last; p++)
        for (o = 0; o < SBK_INPUTS; o++) {  /* (keys.cfg may give one key to several inputs, or twice to one) */
            his = codes(p, kind, o);
            if (his == mine || (his[0] != code && his[1] != code))
                continue;
            if (give != none)
                give = none;                /* the first has what this one had */
            else if (needed(o) && (his[0] == code || his[0] == none) && (his[1] == code || his[1] == none))
                return 0;
        }
    for (p = first; p <= last; p++)
        for (o = 0; o < SBK_INPUTS; o++) {
            his = codes(p, kind, o);
            for (k = 0; k < 2 && his != mine; k++)
                if (his[k] == code) {
                    his[k] = old;
                    old = none;
                }
            if (his[0] == none) {
                his[0] = his[1];
                his[1] = none;
            }
        }
    mine[0] = code;
    mine[1] = none;
    keys_write();
    return 1;
}

/* a player's defaults again. The other at the keyboard gives back the keys that are among them,
 * for his own defaults */
static void player_default(int player)
{
    int in, o, n, k, *his;
    keys_default(player);
    for (o = 0; o < SBK_INPUTS && player < 2; o++) {
        his = s_key[1 - player][o];
        for (n = 0; n < 2; n++)
            for (in = 0; in < SBK_INPUTS; in++)
                for (k = 0; k < 2; k++)
                    if (his[n] && his[n] == s_key[player][in][k])
                        his[n] = sbk_inputs[o].key[1 - player][n];
        if (!his[0]) {
            his[0] = his[1];
            his[1] = 0;
        }
    }
}

/* a key or button was pressed while one was waited for */
static uint16_t s_touch_was;            /* what the fingers held when the game last read */
static void wait_take(int kind, int code)
{
    s_wait_refused = !bind(s_wait_player, kind, s_wait_input, code);
    if (!s_wait_refused)
        s_wait_input = -1;
}

/* ---- the pause menu's own ----------------------------------------------------------- */
static _Atomic int s_menu_on;           /* it is open: the pads are at rest */
static int s_menu_asked;                /* Escape or View was pressed for it */
static uint32_t s_menu_held;            /* what is pressed in it, MENU_ (include/machine.h) */
static uint32_t s_menu_read;            /* the retrace the devices were last read in */
static uint8_t s_quiet_vk[256];         /* what shut it is nothing in the game until it is let go */
static unsigned s_quiet_pad[PADS], s_pad_was[PADS];
static struct { float x, y; int moved, clicked; } s_mouse;      /* the window's pixels */

#define PAD_BIT(b) (1u << (b))
static const struct { uint8_t vk; uint8_t menu; } k_menu_keys[] = {
    { SBK_KEY_UP, MENU_UP }, { SBK_KEY_DOWN, MENU_DOWN }, { SBK_KEY_LEFT, MENU_LEFT }, { SBK_KEY_RIGHT, MENU_RIGHT },
    { SBK_KEY_RETURN, MENU_CHOOSE }, { SBK_KEY_SPACE, MENU_CHOOSE }, { SBK_KEY_BACKSPACE, MENU_BACK },
    { SBK_KEY_ESCAPE, MENU_BACK }, { SBK_KEY_TAB, MENU_NEXT },
};
static const struct { uint8_t button; uint8_t menu; } k_menu_buttons[] = {
    { SBK_PAD_UP, MENU_UP }, { SBK_PAD_DOWN, MENU_DOWN }, { SBK_PAD_LEFT, MENU_LEFT }, { SBK_PAD_RIGHT, MENU_RIGHT },
    { SBK_PAD_A, MENU_CHOOSE }, { SBK_PAD_B, MENU_BACK }, { SBK_PAD_VIEW, MENU_BACK }, { SBK_PAD_MENU, MENU_BACK },
    { SBK_PAD_LB, MENU_BEFORE }, { SBK_PAD_RB, MENU_NEXT },
};

/* the keys held in it. A player's own for jump and item, with which he goes through the game's menus,
 * choose and go back here too, unless they are one of the menu's for something else */
static uint32_t menu_keys(void)
{
    static const struct { uint8_t in, menu; } own[] = { { SBK_IN_A, MENU_CHOOSE }, { SBK_IN_B, MENU_BACK } };
    uint32_t held = 0;
    size_t i, k;
    int set, n, vk;
    for (i = 0; i < sizeof k_menu_keys / sizeof k_menu_keys[0]; i++)
        if (s_vk[k_menu_keys[i].vk])
            held |= k_menu_keys[i].menu;
    for (set = 0; set < 2; set++)
        for (i = 0; i < 2; i++)
            for (n = 0; n < 2; n++) {
                vk = s_key[set][own[i].in][n];
                for (k = 0; k < sizeof k_menu_keys / sizeof k_menu_keys[0] && k_menu_keys[k].vk != vk; k++)
                    ;
                if (vk && s_vk[vk] && k == sizeof k_menu_keys / sizeof k_menu_keys[0])
                    held |= own[i].menu;
            }
    return held;
}

static uint32_t menu_buttons(const host_pad *p)
{
    uint32_t held = 0;
    size_t i;
    for (i = 0; i < sizeof k_menu_buttons / sizeof k_menu_buttons[0]; i++)
        if (p->buttons & PAD_BIT(k_menu_buttons[i].button))
            held |= k_menu_buttons[i].menu;
    if (p->y < -0.6f) held |= MENU_UP;
    if (p->y > 0.6f)  held |= MENU_DOWN;
    if (p->x < -0.6f) held |= MENU_LEFT;
    if (p->x > 0.6f)  held |= MENU_RIGHT;
    return held;
}

void sbk_input_mouse(float x, float y, int clicked)
{
    s_mouse.x = x;
    s_mouse.y = y;
    s_mouse.moved = 1;
    s_mouse.clicked |= clicked;
}

int sbk_menu_open(void) { return s_menu_on; }

/* ---- the keyboard ------------------------------------------------------------------ */
#define BACK_LASTS 4                    /* retraces after which a screen that says nothing is no longer there */
static uint32_t s_back_told;
static int s_back_there;

void MachineKeysBack(void)
{
    sbk_os_lock();
    s_back_told = sbk_frame();
    s_back_there = 1;
    sbk_os_unlock();
}

/* Escape and Backspace are the way back on the screen that is on */
static int keys_back(void) { return s_back_there && sbk_frame() - s_back_told <= BACK_LASTS; }

void sbk_input_key(int vk, int down)
{
    if (vk <= 0 || vk > 255)
        return;
    if (down && !(s_vk[vk] & KEY_HELD)) {
        if (s_wait_input < 0) {
            if (vk == SBK_KEY_ESCAPE && !s_menu_on && !keys_back())
                s_menu_asked = 1;
        } else if (vk == SBK_KEY_ESCAPE)
            s_wait_input = -1;      /* as it was */
        else if (s_wait_keys && key_known(vk))
            wait_take(KEY, vk);
    }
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

static int key_down(int vk) { return vk && s_vk[vk] && !s_quiet_vk[vk]; }

static State keyboard(int set)
{
    State s = { 0, 0, 0 };
    int in, used = 0, held[SBK_INPUTS];
    for (in = 0; in < SBK_INPUTS; in++) {
        held[in] = key_down(s_key[set][in][0]) || key_down(s_key[set][in][1]);
        if (held[in])
            s.buttons |= sbk_inputs[in].button;
        if (s_key[set][in][0] == SBK_KEY_BACKSPACE || s_key[set][in][1] == SBK_KEY_BACKSPACE)
            used = 1;               /* (a key the player has for something is that) */
    }
    if (set == 0 && keys_back() && (key_down(SBK_KEY_ESCAPE) || (!used && key_down(SBK_KEY_BACKSPACE))))
        s.buttons |= sbk_inputs[SBK_IN_B].button;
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
static int s_script_on, s_script_pads;

typedef struct Device {             /* a game controller of the script's */
    uint32_t retrace;
    host_pad state;
    int out;
} Device;
typedef struct Keys {
    uint32_t retrace;
    uint8_t vk[4];                  /* the keys held */
} Keys;
typedef struct Tap {
    uint32_t retrace;
    int finger, up;
    float x, y;                     /* thousandths of the window */
} Tap;
static int s_devices_on;            /* the script says what the devices do */
static Tap *s_tap;
static int s_taps;
static Tap *s_point;                /* the mouse's; up: it only moves there */
static int s_points;
static Device *s_device[PADS];
static int s_devices[PADS];
static Keys *s_keys;
static int s_keys_n;
static char s_device_name[PADS][48];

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

/* a line that says what a device does; 0 for another line */
static int script_device(const char *path, int at, char **w, int n)
{
    int key = !strcmp(w[0], "key"), i = -1, code;
    char *c, *next;
    if (!strcmp(w[0], "touch")) {
        Tap t;
        if ((n != 4 || strcmp(w[3], "-")) && n != 5)
            script_wrong(path, at, "a line is touch RETRACE FINGER X Y or touch RETRACE FINGER -");
        t.retrace = (uint32_t)strtoul(w[1], NULL, 10);
        t.finger = atoi(w[2]);
        t.up = n == 4;
        t.x = t.up ? 0 : (float)atof(w[3]);
        t.y = t.up ? 0 : (float)atof(w[4]);
        s_tap = (Tap *)realloc(s_tap, (size_t)(s_taps + 1) * sizeof *s_tap);
        if (!s_tap)
            script_wrong(path, at, "no memory");
        s_tap[s_taps++] = t;
        s_devices_on = 1;
        return 1;
    }
    if (!strcmp(w[0], "mouse")) {
        Tap t;
        if (n != 4 && (n != 5 || strcmp(w[4], "-")))
            script_wrong(path, at, "a line is mouse RETRACE X Y [-]");
        t.retrace = (uint32_t)strtoul(w[1], NULL, 10);
        t.finger = 0;
        t.up = n == 5;
        t.x = (float)atof(w[2]);
        t.y = (float)atof(w[3]);
        s_point = (Tap *)realloc(s_point, (size_t)(s_points + 1) * sizeof *s_point);
        if (!s_point)
            script_wrong(path, at, "no memory");
        s_point[s_points++] = t;
        s_devices_on = 1;
        return 1;
    }
    if (n >= 2 && !strncmp(w[0], "name", 4) && w[0][4] >= '1' && w[0][4] < '1' + PADS && !w[0][5]) {
        for (c = w[1]; *c; c++)
            if (*c == '_')
                *c = ' ';
        snprintf(s_device_name[w[0][4] - '1'], sizeof s_device_name[0], "%s", w[1]);
        return 1;
    }
    if (!strncmp(w[0], "dev", 3) && w[0][3] >= '1' && w[0][3] < '1' + PADS && !w[0][4])
        i = w[0][3] - '1';
    if (!key && i < 0)
        return 0;
    if (n != 3 && (key || n != 5))
        script_wrong(path, at, "a line is key RETRACE KEYS or devN RETRACE BUTTONS [X Y]");
    s_devices_on = 1;
    upper(w[2]);
    if (key) {
        Keys k;
        int held = 0;
        memset(&k, 0, sizeof k);
        k.retrace = (uint32_t)strtoul(w[1], NULL, 10);
        for (c = w[2]; c && strcmp(c, "-"); c = next) {
            if ((next = strchr(c, '+')) != NULL)
                *next++ = 0;
            if ((code = name_key(c)) <= 0 || held == 4)
                script_wrong(path, at, "there is no such key, or they are more than four");
            k.vk[held++] = (uint8_t)code;
        }
        s_keys = (Keys *)realloc(s_keys, (size_t)(s_keys_n + 1) * sizeof *s_keys);
        if (!s_keys)
            script_wrong(path, at, "no memory");
        s_keys[s_keys_n++] = k;
    } else {
        Device d;
        memset(&d, 0, sizeof d);
        d.retrace = (uint32_t)strtoul(w[1], NULL, 10);
        for (c = w[2]; c && strcmp(c, "-"); c = next) {
            if ((next = strchr(c, '+')) != NULL)
                *next++ = 0;
            if (!strcmp(c, "OUT"))
                d.out = 1;
            else if ((code = name_button(c)) >= 0)
                d.state.buttons |= 1u << code;
            else
                script_wrong(path, at, "there is no such button");
        }
        if (n == 5) {
            d.state.x = stick_number(w[3]) / 80.0f;
            d.state.y = -stick_number(w[4]) / 80.0f;
        }
        s_device[i] = (Device *)realloc(s_device[i], (size_t)(s_devices[i] + 1) * sizeof(Device));
        if (!s_device[i])
            script_wrong(path, at, "no memory");
        s_device[i][s_devices[i]++] = d;
    }
    return 1;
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
        if (script_device(path, at, w, n))
            continue;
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
    if (s_script_pads == 0)
        for (at = 0; at < PADS; at++)
            if (s_events[at])
                s_script_pads = at + 1;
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

/* ---- the devices, the host's or the script's ---------------------------------------- */
static int device_read(int i, host_pad *o)
{
    int k;
    if (!s_devices_on)
        return host_pad_read(i, o);
    memset(o, 0, sizeof *o);
    for (k = s_devices[i] - 1; k >= 0 && s_device[i][k].retrace > sbk_frame(); k--)
        ;
    if (k < 0 || s_device[i][k].out)
        return 0;
    *o = s_device[i][k].state;
    return 1;
}

static int device_there(int i)
{
    host_pad o;
    return s_devices_on ? device_read(i, &o) : host_pad_there(i);
}

/* under the lock: the script's keys go down and up */
static void script_keys(void)
{
    static int at;
    int k, now, vk;
    for (; at < s_keys_n && s_keys[at].retrace <= sbk_frame(); at++)
        for (now = 0; now < 2; now++)       /* those let go first */
            for (k = 0; k < 4; k++) {
                vk = now ? s_keys[at].vk[k] : at ? s_keys[at - 1].vk[k] : 0;
                if (vk && (now ? !(s_vk[vk] & KEY_HELD) : !memchr(s_keys[at].vk, vk, 4)))
                    sbk_input_key(vk, now);
            }
}

/* under the lock: the script's fingers and its mouse */
static void script_taps(void)
{
    static int at, mouse;
    int w, h;
    static uint16_t down;
    int bit;
    for (; at < s_taps && s_tap[at].retrace <= sbk_frame(); at++) {
        bit = 1 << (s_tap[at].finger & 15);
        sbk_touch_thousandths(s_tap[at].finger, s_tap[at].up ? HOST_TOUCH_UP : down & bit ? HOST_TOUCH_MOVED : HOST_TOUCH_DOWN,
                              s_tap[at].x, s_tap[at].y);
        down = (uint16_t)(s_tap[at].up ? down & ~bit : down | bit);
    }
    for (; mouse < s_points && s_point[mouse].retrace <= sbk_frame(); mouse++) {
        sbk_touch_window_size(&w, &h);
        sbk_input_mouse(s_point[mouse].x * (float)w / 1000, s_point[mouse].y * (float)h / 1000, !s_point[mouse].up);
    }
}

/* ---- what the game asks ------------------------------------------------------------ */
u8 MachinePadsPresent(void)
{
    u8 there = 0;
    int i;
    if (s_script_on && !s_devices_on) {
        for (i = 0; i < s_script_pads; i++) {
            const Event *e = script_now(i);
            if (!e || !e->out)
                there |= (u8)(1 << i);
        }
        return there;
    }
    for (i = 0; i < PADS; i++)
        if (i < 2 || device_there(i))
            there |= (u8)(1 << i);
    return there;
}

/* under the lock: the players from their devices. While a new key or button is waited for,
 * and until what ended the wait is let go, nobody presses anything */
static void devices_read(State s[PADS])
{
    host_pad hp[PADS];
    int got[PADS], i, up = 1, touched, x, y;
    unsigned fresh, pressed;
    uint16_t buttons;
    uint32_t menu = 0;
    s_menu_read = sbk_frame() + 1;
    if (s_devices_on) {
        script_keys();
        script_taps();
    }
    for (i = 0; i < PADS; i++) {
        got[i] = device_read(i, &hp[i]);
        pressed = got[i] ? hp[i].buttons & ~s_pad_was[i] : 0;
        s_pad_was[i] = got[i] ? hp[i].buttons : 0;
        if ((pressed & PAD_BIT(SBK_PAD_VIEW)) && s_wait_input >= 0)
            s_wait_input = -1;      /* as it was */
        else if ((pressed & PAD_BIT(SBK_PAD_VIEW)) && !s_menu_on)
            s_menu_asked = 1;
        if (got[i]) {
            unsigned all = hp[i].buttons;
            menu |= menu_buttons(&hp[i]);
            s_quiet_pad[i] &= all;
            hp[i].buttons &= ~s_quiet_pad[i];
            s[i] = controller(i, &hp[i]);
            hp[i].buttons = all;
            if (all)
                up = 0;
            if (i == 0 && s_menu_on && menu) {
                s_last_pad = 1;
                sbk_touch_other();
            }
            if (i == 0 && (s[i].buttons || abs(s[i].x) > 40 || abs(s[i].y) > 40)) {
                s_last_pad = 1;
                sbk_touch_other();
            }
        }
        if (i == 0 || (i == 1 && !got[i])) {
            State k = keyboard(i);
            s[i].buttons |= k.buttons;
            if (k.x || k.y) {
                s[i].x = k.x;
                s[i].y = k.y;
            }
            if (i == 0 && (k.buttons || k.x || k.y)) {
                s_last_pad = 0;
                sbk_touch_other();
            }
        }
    }
    if (s_menu_on && menu_keys()) {
        menu |= menu_keys();
        s_last_pad = 0;
        sbk_touch_other();
    }
    sbk_touch_turn();
    touched = sbk_touch_read(&buttons, &x, &y);
    if (touched) {                  /* the screen is player 1's */
        s[0].buttons |= buttons;
        if (x || y) {
            s[0].x = x;
            s[0].y = y;
        }
        if (buttons) {
            up = 0;
            if (!s_touch_was && s_wait_input >= 0)
                s_wait_input = -1;  /* (no key and no button comes from there: as it was) */
        }
        s_touch_was = buttons;
    }
    if (!got[0])
        s_last_pad = 0;
    if (s_wait_input >= 0) {
        fresh = got[s_wait_player] ? hp[s_wait_player].buttons & ~s_wait_was & ~PAD_BIT(SBK_PAD_VIEW) : 0;
        s_wait_was &= hp[s_wait_player].buttons;        /* (one let go may be pressed again) */
        for (i = 0; i < SBK_PAD_BUTTONS && !(fresh >> i & 1); i++)
            ;
        if (i < SBK_PAD_BUTTONS) {
            s_wait_was |= 1u << i;
            wait_take(BUTTON, i);
        }
    }
    for (i = 0; i < 256; i++)
        if (s_vk[i]) {
            up = 0;
            s_vk[i] &= (uint8_t)~KEY_FRESH;     /* (read) */
        } else
            s_quiet_vk[i] = 0;
    s_menu_held = s_menu_on ? menu : 0;
    if (s_wait_input < 0 && !s_wait_hold && !s_menu_on)
        return;
    memset(s, 0, PADS * sizeof s[0]);
    if (s_wait_input >= 0 || s_wait_hold)
        s_menu_held = 0;
    if (s_wait_input < 0 && up)
        s_wait_hold = 0;
}

void MachinePadsRead(OSContPad pads[4])
{
    State s[PADS];
    u8 there;
    int i;
    memset(s, 0, sizeof s);
    if (s_script_on && !s_devices_on) {
        for (i = 0; i < PADS; i++) {
            const Event *e = script_now(i);
            if (e) {
                s[i].buttons = e->buttons;
                s[i].x = e->x;
                s[i].y = e->y;
            }
        }
        sbk_touch_turn();           /* (nobody touches: for the log) */
    } else {
        sbk_os_lock();
        devices_read(s);
        sbk_os_unlock();
    }
    there = MachinePadsPresent();
    memset(pads, 0, PADS * sizeof pads[0]);
    for (i = 0; i < PADS; i++) {
        if (!(there >> i & 1)) {
            pads[i].errno_ = NO_CONTROLLER;
            continue;
        }
        pads[i].button = s[i].buttons;
        pads[i].stick_x = (s8)s[i].x;
        pads[i].stick_y = (s8)s[i].y;
    }
}

/* ---- the players' own controls ------------------------------------------------------ */
s32 MachineControlsShown(void) { return !s_script_on || s_devices_on; }

/* (SBK_LOCAL_PLAYERS=1: as on a phone, to try it elsewhere) */
s32 MachineLocalPlayers(void)
{
#ifdef SBK_PHONE
    return 1;
#else
    const char *e = getenv("SBK_LOCAL_PLAYERS");
    return e && atoi(e) == 1 ? 1 : PADS;
#endif
}

s32 MachinePadName(s32 pad, char *name, s32 size)
{
    if (pad == 0 && sbk_touch_shown()) {
        snprintf(name, (size_t)size, "Touch screen");
        return 1;
    }
    return MachineControllerName(pad, name, size);
}

s32 MachineControllerName(s32 pad, char *name, s32 size)
{
    if (!device_there(pad))
        return 0;
    if (!s_devices_on)
        return host_pad_name(pad, name, size);
    snprintf(name, (size_t)size, "%s", s_device_name[pad][0] ? s_device_name[pad] : "Controller");
    return 1;
}

void MachineControlKeys(s32 player, s32 input, char *text, s32 size)
{
    char a[16], b[16];
    if (player > 1) {
        *text = 0;
        return;
    }
    sbk_os_lock();
    key_name(s_key[player][input][0], a, sizeof a);
    key_name(s_key[player][input][1], b, sizeof b);
    if (!s_key[player][input][0])
        strcpy(a, "-");
    snprintf(text, (size_t)size, "%s%s%s", a, s_key[player][input][1] ? " " : "", s_key[player][input][1] ? b : "");
    sbk_os_unlock();
}

void MachineControlButtons(s32 player, s32 input, char *text, s32 size)
{
    const int *b = s_button[player][input];
    sbk_os_lock();
    snprintf(text, (size_t)size, "%s%s%s", b[0] < 0 ? "-" : k_pads[b[0]], b[1] < 0 ? "" : " ", b[1] < 0 ? "" : k_pads[b[1]]);
    sbk_os_unlock();
}

void MachineControlsReset(s32 player)
{
    sbk_os_lock();
    player_default(player);
    keys_write();
    sbk_os_unlock();
}

void MachineControlWait(s32 player, s32 input)
{
    host_pad hp;
    device_read(player, &hp);
    sbk_os_lock();
    s_wait_player = player;
    s_wait_input = input;
    s_wait_keys = player == 0 || (player == 1 && !device_there(1));
    s_wait_was = hp.buttons;
    s_touch_was = 0xFFFF;                   /* (the finger that asked for this is still down) */
    s_wait_hold = 1;
    s_wait_refused = 0;
    sbk_os_unlock();
}

s32 MachineControlWaiting(void)
{
    s32 r;
    sbk_os_lock();
    r = s_wait_input < 0 ? CONTROL_SET : s_wait_refused ? CONTROL_REFUSED : CONTROL_WAITING;
    sbk_os_unlock();
    return r;
}

void MachineControlCancel(void)
{
    sbk_os_lock();
    s_wait_input = -1;
    sbk_os_unlock();
}

s32 MachineControlDevice(s32 player)
{
    s32 pad = device_there(player);
    if (player == 0 && MachineLocalPlayers() == 1)      /* a phone: whatever was used last */
        return pad ? CONTROL_BY_PAD : sbk_touch_shown() ? CONTROL_BY_NONE : CONTROL_BY_KEYS;
    if (player == 0)
        return pad && s_last_pad ? CONTROL_BY_PAD : !sbk_touch_shown() ? CONTROL_BY_KEYS : pad ? CONTROL_BY_PAD : CONTROL_BY_NONE;
    return pad ? CONTROL_BY_PAD : player == 1 ? CONTROL_BY_KEYS : CONTROL_BY_NONE;
}

/* ---- the pause menu's keys, buttons and mouse --------------------------------------- */
s32 MachineMenuAsked(void)
{
    s32 r;
    sbk_os_lock();
    r = s_menu_asked;
    s_menu_asked = 0;
    sbk_os_unlock();
    return r && MachineControlsShown();
}

void MachineMenuOpen(s32 on)
{
    size_t i;
    int k;
    sbk_os_lock();
    if (on)
        sbk_touch_release();
    for (i = 0; i < sizeof k_menu_keys / sizeof k_menu_keys[0] && !on; i++)     /* (not the ways: a rider may steer already) */
        if (k_menu_keys[i].menu & (MENU_CHOOSE | MENU_BACK))
            s_quiet_vk[k_menu_keys[i].vk] = s_vk[k_menu_keys[i].vk] != 0;
    for (k = 0; k < PADS && !on; k++)
        s_quiet_pad[k] = s_pad_was[k] & (PAD_BIT(SBK_PAD_A) | PAD_BIT(SBK_PAD_B) | PAD_BIT(SBK_PAD_MENU) | PAD_BIT(SBK_PAD_VIEW));
    s_menu_on = on;
    s_menu_held = on ? ~0u : 0;     /* (until the devices are read again: what opened it is no press in it) */
    s_menu_asked = 0;
    s_wait_input = -1;
    memset(&s_mouse, 0, sizeof s_mouse);
    sbk_os_unlock();
}

u32 MachineMenuRead(void)
{
    State s[PADS];
    u32 r;
    sbk_os_lock();
    if (s_menu_read != sbk_frame() + 1) {   /* (else the game has read them in this tick, over a network) */
        memset(s, 0, sizeof s);
        devices_read(s);
    }
    r = s_menu_held;
    sbk_os_unlock();
    return r;
}

s32 MachineMenuPoint(s32 *x, s32 *y)
{
    float seen[4];
    int w, h, r = MENU_POINT_NONE;
    sbk_os_lock();
    sbk_touch_window_size(&w, &h);
    if (s_mouse.moved && w > 0 && h > 0) {
        screen_seen(w, h, seen);
        *x = (s32)floorf(seen[0] + s_mouse.x / (float)w * (seen[2] - seen[0]));
        *y = (s32)floorf(seen[1] + s_mouse.y / (float)h * (seen[3] - seen[1]));
        r = s_mouse.clicked ? MENU_POINT_CLICK : MENU_POINT_MOVED;
    }
    s_mouse.moved = s_mouse.clicked = 0;
    sbk_os_unlock();
    return r;
}

s32 MachineControlPrompt(u16 button, char *name, s32 size)
{
    int in, code, pad;
    if (!MachineControlsShown())
        return PROMPT_NONE;
    for (in = 0; in < SBK_INPUTS && sbk_inputs[in].button != button; in++)
        ;
    if (in == SBK_INPUTS || sbk_touch_shown())  /* (the screen's buttons have the console's names) */
        return PROMPT_NONE;
    sbk_os_lock();
    pad = s_last_pad;
    code = pad ? s_button[0][in][0] : s_key[0][in][0];
    if (pad && code >= 0)
        snprintf(name, (size_t)size, "%s", k_pads[code]);
    else if (!pad && code)
        key_name(code, name, (size_t)size);
    else
        pad = PROMPT_NONE;
    sbk_os_unlock();
    return pad == PROMPT_NONE ? PROMPT_NONE : pad ? PROMPT_BUTTON : PROMPT_KEY;
}

/* ---- the motors --------------------------------------------------------------------- */
static uint8_t s_motor[PADS];       /* it runs, as far as was asked */

/* (every player's, there or not: a controller may come later) */
s32 MachineRumblePresent(s32 pad)
{
    if (s_script_on && !s_devices_on)
        return pad >= 0 && pad < PADS && (MachinePadsPresent() >> pad & 1);
    return pad >= 0 && pad < PADS;
}

void MachineRumbleSet(s32 pad, s32 on)
{
    if (pad < 0 || pad >= PADS || (s_script_on && !s_devices_on))
        return;
    sbk_os_lock();
    on = on != 0 && !sbk_os_paused();   /* (the game may still finish a frame then) */
    if (s_motor[pad] != on) {
        s_motor[pad] = (uint8_t)on;
        if (s_devices_on)
            sbk_log("motor %d %s at %u\n", (int)pad + 1, on ? "on" : "off", sbk_frame());
        else {
            host_pad_rumble(pad, on);
#ifdef SBK_PHONE
            if (pad == 0)           /* (it stops whoever plays now) */
                host_body_rumble(on && sbk_touch_shown());
#endif
        }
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
    memset(s_quiet_vk, 0, sizeof s_quiet_vk);
    sbk_touch_release();
    sbk_os_unlock();
    for (i = 0; i < PADS; i++)
        MachineRumbleSet(i, 0);
}
