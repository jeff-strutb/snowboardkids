/* touch.c: the game on a touch screen (sbk_touch.h).
 *
 * Menus: a tap goes to what the game named there in the picture that is on the screen
 * (MachineTapPlace, src/draw/taps.c), a swipe is the cross with the content following the
 * finger, a tap with two fingers is START and the button at the top left B, for the game shows
 * no prompt that could be tapped for it. All of it is played to the pad as
 * presses of six retraces with six between, a quick thumb. A row of a list that is tapped has
 * the cursor at once, which its menu puts there (MachineTapGoes), and then its own button is
 * pressed; in a menu that does not, the cursor is taken there one press at a time.
 *
 * Races: the left thumb has a joystick, which begins wherever the thumb lands on its side and
 * goes along when the thumb leaves its ring. The right one has a green button with an arrow up
 * below: held to crouch and gather strength, let go to jump. In the air the arrow is a hand. Above it are a red button that shoots
 * and a blue one that uses the item. They are signs with what the rider has on them, empty and dim
 * while he has none. Tricks are the joystick's:
 * held over while JUMP is let go it is a flip or a spin, the game's own rule; and with JUMP pressed
 * again in the air it takes hold of the board, which the pad has the C buttons for. The pause and the look back are at the top. The town
 * has the joystick too, and a tap there is A.
 *
 * Everything is measured in points, 163 to an inch as on a phone. The places count from the
 * edges that are free of cameras and rounded corners.
 *
 * The host's thread says where the fingers are and the game's thread names the places and
 * reads the pad, all under sbk_os_lock; the pictures' thread draws from a copy taken under it. */
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "sbk2.h"
#include "machine.h"
#include "host.h"
#include "plat.h"
#include "sbk_touch.h"
#include "touch_art.h"
#include "../gfx/screen.h"
#include "../render/rdr.h"

#define FINGERS 10
#define FAR 80.0f                       /* the stick's range, as si.c has it, and its corners */
#define CORNER 70.0f
enum { PAD_A = 0x8000, PAD_B = 0x4000, PAD_Z = 0x2000, PAD_START = 0x1000, PAD_UP = 0x800, PAD_DOWN = 0x400, PAD_LEFT = 0x200,
       PAD_RIGHT = 0x100, PAD_R = 0x10, PAD_C_UP = 8, PAD_C_DOWN = 4, PAD_C_LEFT = 2, PAD_C_RIGHT = 1 };

/* what a finger does, from where it landed to when it leaves */
enum { NOTHING, STICK, HOLDS, GESTURE };

typedef struct Finger {
    int there, id;
    int does;
    uint16_t holds;                     /* the buttons of HOLDS */
    int grabs;                          /* it came down on JUMP in the air: with the joystick it takes hold of the board */
    float x0, y0;                       /* where it landed, pixels */
    float x, y;                         /* where it is */
    uint32_t since;                     /* the retrace it landed */
} Finger;

#define LEFT_ZONE 0.45f                 /* the left thumb's part of the window */
#define STICK_R 58.0f                   /* how far the joystick goes, points */
#define STICK_DEAD 0.14f
#define GRAB_FROM 0.7f                  /* how far over it takes hold of the board */
#define TAP_NEAR 12.0f                  /* a tap stays within, points */
#define TAP_TIME 15                     /* and is over by, retraces */
#define SWIPE 30.0f
#define PRESS_ON 6                      /* retraces a press is held, and the pause after it */
#define PRESS_OFF 6
#define QUIET 15                        /* ticks without a word until a menu's button goes */
#define ROW_GONE 30                     /* ticks a row may be missing while a tap goes to it */
#define ROW_JUMPS 6                     /* ticks the menu has to put the cursor there itself */
#define ROW_STEPS 40                    /* presses to reach a row at most */
#define NEAR 10.0f                      /* the console's dots a tap may miss by */

/* ---- what the game says, the tick that is made and the one that is shown --------------- */
#define PLACES 64
typedef struct Screen {
    int kind, shows;
    int told;                           /* the game said something in this tick: it does not while it loads */
    int n;
    TapPlace place[PLACES];
} Screen;
static Screen s_made, s_seen;
static int s_rests = QUIET;             /* ticks for which it has said nothing */

/* ---- the fingers (under sbk_os_lock) -------------------------------------------------- */
static Finger s_finger[FINGERS];
static uint16_t s_fresh;                /* buttons whose finger may be gone before the game reads */
static float s_middle[2];               /* the joystick's, pixels */
static int s_fingers;                   /* in this gesture, from the first down to the last up */
static int s_moved;
static uint32_t s_began;
static struct {
    uint16_t buttons;
    int left;                           /* retraces of this press to go, on and then off */
    int row;                            /* being gone to, -1: none */
    int steps, gone, jumps;
    TapPlace place;
} s_play = { 0, 0, -1, 0, 0, 0, { 0, 0, 0, 0, 0, 0, 0, 0, 0 } };
static struct { int weapon, item, count; } s_holds;     /* what the red and the blue button show */
#ifdef SBK_PHONE
static int s_shown = 1;                 /* the screen is what is played on */
#else
static int s_shown;                     /* (elsewhere a script's fingers alone) */
#endif
#define FINGER 50.0f                    /* a menu's line is so high, */
#define ROOM 6.0f                       /* and so far from the edges at least; points */
#define BACK_HIGH 44.0f                 /* the way back, below the upper edge */

static int s_stays;                     /* SBK_TOUCH=1: for a test, whatever else is used */
static int s_w, s_h;                    /* the window */
static int s_unsafe[4];
static float s_dpi;

/* the points the joystick's place and the race's buttons need beside each other */
#define ACROSS (104 + 2 * STICK_R + 12 + 258 + 35)
#define ACROSS_UPRIGHT (24 + 2 * STICK_R + 12 + 164 + 35)

/* the phone is held upright: the buttons stand above the race's panels, not beside them */
static int upright(void) { return s_h > s_w; }

/* pixels to a point; less in a window too narrow for all of them */
static float point(void)
{
    float low = (float)(s_w < s_h ? s_w : s_h), p = s_dpi > 0 ? s_dpi / 163 : low / 430;
    return fminf(fminf(fmaxf(p, low / 900), low / 360), 
                 (float)(s_w - s_unsafe[0] - s_unsafe[2]) / (upright() ? ACROSS_UPRIGHT : ACROSS));
}

/* the round buttons at the top: the pause (or the end of a scene) in the middle, the look back
 * beside it, B at the left. Upright the pause is at the right, for shots and item are in the middle */
enum { TOP_START, TOP_LOOK, TOP_BACK, TOPS };
static const uint16_t k_top[TOPS] = { PAD_START, PAD_R, PAD_B };
#define TOP_R 18.0f

static int top_there(int i)
{
    switch (i) {
    case TOP_START: return s_seen.kind == TOUCH_RACE || s_seen.kind == TOUCH_SCENE;
    case TOP_LOOK: return s_seen.kind == TOUCH_RACE;
    default: return s_seen.kind == TOUCH_MENU && !(s_seen.shows & TOUCH_NO_BACK) && s_rests < QUIET;
    }
}

static void top_place(int i, float *x, float *y)
{
    float p = point();
    if (i == TOP_BACK)
        *x = (float)s_unsafe[0] + 34 * p;
    else if (upright())
        *x = (float)(s_w - s_unsafe[2]) - (i == TOP_LOOK ? 80 : 30) * p;
    else
        *x = (float)s_w / 2 + (i == TOP_LOOK ? 54 * p : 0);
    *y = fmaxf((float)s_unsafe[1], 4 * p) + 20 * p;
}

/* the right thumb's buttons: the middle and the size */
enum { JUMP, SHOOT, ITEM, BUTTONS };
static const uint16_t k_button[BUTTONS] = { PAD_A, PAD_Z, PAD_B };

static void button_place(int i, float *x, float *y, float *r)
{
    /* from the right and the bottom, clear of the progress bar and the coins */
    static const float k_at[BUTTONS][3] = { { 160, 72, 50 }, { 258, 92, 35 }, { 202, 170, 35 } };
    static const float k_upright[BUTTONS][3] = { { 66, 136, 50 }, { 164, 128, 35 }, { 112, 224, 35 } };
    const float *at = upright() ? k_upright[i] : k_at[i];
    float p = point();
    *x = (float)(s_w - s_unsafe[2]) - at[0] * p;
    *y = (float)(s_h - s_unsafe[3]) - at[1] * p;
    *r = at[2] * p;
}

static float zone(void) { return (float)s_unsafe[0] + (float)(s_w - s_unsafe[0] - s_unsafe[2]) * LEFT_ZONE; }

/* the button at a place: the nearest, or nothing far from all */
static int button_at(float x, float y)
{
    float bx, by, r, d, best = 1.45f;
    int i, hit = -1;
    for (i = 0; i < BUTTONS; i++) {
        button_place(i, &bx, &by, &r);
        d = hypotf(x - bx, y - by) / r;
        if (d < best) {
            best = d;
            hit = i;
        }
    }
    return hit;
}

static int does_now(int what)
{
    int i;
    for (i = 0; i < FINGERS; i++)
        if (s_finger[i].there && s_finger[i].does == what)
            return 1;
    return 0;
}

static void press(uint16_t buttons)
{
    s_play.buttons = buttons;
    s_play.left = PRESS_ON + PRESS_OFF;
}

static void finger_lands(Finger *f)
{
    float x = f->x, y = f->y, p = point(), tx, ty;
    int i;
    for (i = 0; i < TOPS; i++) {
        top_place(i, &tx, &ty);
        if (top_there(i) && fabsf(x - tx) <= TOP_R * 1.5f * p && fabsf(y - ty) <= TOP_R * 1.5f * p) {
            if (i == TOP_LOOK) {
                f->does = HOLDS;
                f->holds = k_top[i];
            } else {
                s_play.row = -1;
                press(k_top[i]);
            }
            return;
        }
    }
    switch (s_seen.kind) {
    case TOUCH_RACE:
    case TOUCH_WALK:
        if (x < zone()) {
            if (does_now(STICK))
                return;
            f->does = STICK;
            s_middle[0] = x;
            s_middle[1] = y;
            return;
        }
        if (s_seen.kind == TOUCH_WALK) {
            f->does = GESTURE;
            return;
        }
        i = button_at(x, y);
        if (i >= 0) {
            f->does = HOLDS;
            f->holds = k_button[i];
            f->grabs = i == JUMP && (s_seen.shows & TOUCH_CAN_GRAB);
        }
        s_fresh |= f->holds;
        return;
    default:
        if (!does_now(GESTURE))
            f->does = GESTURE;
    }
}

static void finger_moves(Finger *f, float x, float y)
{
    float p = point(), dx, dy, d;
    f->x = x;
    f->y = y;
    if (hypotf(x - f->x0, y - f->y0) > TAP_NEAR * p)
        s_moved = 1;
    switch (f->does) {
    case STICK:                         /* it goes along with a thumb that leaves its ring */
        dx = x - s_middle[0];
        dy = y - s_middle[1];
        d = hypotf(dx, dy);
        if (d > STICK_R * p) {
            s_middle[0] += dx * (d - STICK_R * p) / d;
            s_middle[1] += dy * (d - STICK_R * p) / d;
        }
        break;
    }
}

/* a tap: what is named there, or nearest within a few dots, for a thumb is wider than a row */
static void tap(float x, float y)
{
    float seen[4], px, py, dx, dy, d, best = NEAR * NEAR + 1;
    int i, hit = -1;
    s_play.row = -1;
    if (s_seen.kind == TOUCH_SCENE || s_seen.kind == TOUCH_WALK) {
        press(PAD_A);
        return;
    }
    if (!s_seen.n) {
        sbk_log("tap where nothing is named\n");
        press(PAD_A | PAD_START);
        return;
    }
    screen_seen(s_w, s_h, seen);
    px = seen[0] + x / (float)s_w * (seen[2] - seen[0]);
    py = seen[1] + y / (float)s_h * (seen[3] - seen[1]);
    for (i = 0; i < s_seen.n; i++) {
        const TapPlace *t = &s_seen.place[i];
        dx = px < t->left ? t->left - px : px > t->right ? px - t->right : 0;
        dy = py < t->top ? t->top - py : py > t->bottom ? py - t->bottom : 0;
        d = dx * dx + dy * dy;
        if (d < best) {
            best = d;
            hit = i;
        }
    }
    sbk_log("tap at %.0f,%.0f: %d of %d places\n", px, py, hit, s_seen.n);
    for (i = 0; i < s_seen.n; i++)
        sbk_log("  %d: %d,%d-%d,%d presses %04X row %d cursor %d\n", i, s_seen.place[i].left, s_seen.place[i].top,
                s_seen.place[i].right, s_seen.place[i].bottom, s_seen.place[i].buttons, s_seen.place[i].row, s_seen.place[i].cursor);
    if (hit < 0)
        return;
    if (s_seen.place[hit].row < 0) {
        press(s_seen.place[hit].buttons);
        return;
    }
    s_play.left = 0;
    s_play.place = s_seen.place[hit];
    s_play.row = s_play.place.row;
    s_play.steps = s_play.gone = s_play.jumps = 0;
}

static void finger_leaves(Finger *f)
{
    float p = point(), dx = f->x - f->x0, dy = f->y - f->y0;
    int quick = sbk_frame() - f->since <= TAP_TIME && hypotf(dx, dy) <= TAP_NEAR * p, i, left = 0;
    f->there = 0;
    if (f->does == STICK && quick && s_seen.kind == TOUCH_WALK)
        tap(f->x, f->y);
    if (f->does == GESTURE && s_fingers == 1) {
        if (quick)
            tap(f->x, f->y);
        else if (s_seen.kind == TOUCH_MENU && hypotf(dx, dy) >= SWIPE * p) {     /* the content follows the finger */
            s_play.row = -1;
            press(fabsf(dx) >= fabsf(dy) ? dx < 0 ? PAD_RIGHT : PAD_LEFT : dy < 0 ? PAD_DOWN : PAD_UP);
        }
    }
    for (i = 0; i < FINGERS; i++)
        left += s_finger[i].there;
    if (f->does == HOLDS)
        s_moved = 1;                    /* (two thumbs that play are no tap) */
    if (!left && s_fingers == 2 && !s_moved && sbk_frame() - s_began <= TAP_TIME + 9) {
        s_play.row = -1;
        press(PAD_START);
    }
}

void sbk_touch(int id, int what, float x, float y)
{
    static int menu_finger = -1;        /* the one that began on the pause menu, */
    static float menu_x, menu_y;        /* where, */
    static int menu_away;               /* and whether it went elsewhere: then it is no tap */
    Finger *f = NULL;
    int i, down = 0;
    if (sbk_menu_open()) {              /* a tap is a click there, and nothing else is anything */
        s_shown = 1;
        if (what == HOST_TOUCH_DOWN) {
            menu_finger = id;
            menu_x = x;
            menu_y = y;
            menu_away = 0;
        } else if (id == menu_finger && what == HOST_TOUCH_MOVED)
            menu_away |= hypotf(x - menu_x, y - menu_y) > 2 * TAP_NEAR * point();
        else if (id == menu_finger) {
            menu_finger = -1;
            if (what == HOST_TOUCH_UP && !menu_away)
                sbk_input_mouse(menu_x, menu_y, 1);
        }
        return;
    }
    for (i = 0; i < FINGERS; i++) {
        if (s_finger[i].there && s_finger[i].id == id)
            f = &s_finger[i];
        down += s_finger[i].there;
    }
    if (what == HOST_TOUCH_UP) {
        if (f)
            finger_leaves(f);
        return;
    }
    if (f) {
        finger_moves(f, x, y);
        return;
    }
    for (i = 0; i < FINGERS && s_finger[i].there; i++)
        ;
    if (i == FINGERS)
        return;
    f = &s_finger[i];
    memset(f, 0, sizeof *f);
    f->there = 1;
    f->id = id;
    f->x = f->x0 = x;
    f->y = f->y0 = y;
    f->since = sbk_frame();
    if (!down) {
        s_fingers = 0;
        s_moved = 0;
        s_began = f->since;
    }
    s_fingers++;
    s_shown = 1;
    finger_lands(f);
}

void sbk_touch_thousandths(int id, int what, float x, float y)
{
    sbk_touch(id, what, x * (float)s_w / 1000, y * (float)s_h / 1000);
}

void sbk_touch_release(void)
{
    memset(s_finger, 0, sizeof s_finger);
    s_fresh = 0;
    s_play.left = 0;
    s_play.row = -1;
}

void sbk_touch_other(void)
{
    if (s_stays)
        return;
    if (s_shown)
        sbk_touch_release();
    s_shown = 0;
}

int sbk_touch_shown(void) { return s_shown; }

/* ---- what the game tells and reads (its thread) --------------------------------------- */
s32 MachineTouchShown(void) { return s_shown; }

s32 MachineTapRoom(s32 *left, s32 *top, s32 *right, s32 *bottom, s32 *corner)
{
    float seen[4], p, one;
    if (!s_shown || s_w <= 0 || s_h <= 0)
        return 0;
    screen_seen(s_w, s_h, seen);
    p = point();
    one = (seen[2] - seen[0]) / (float)s_w;             /* the picture's dots to a pixel */
    *left = (s32)ceilf(seen[0] + ((float)s_unsafe[0] + ROOM * p) * one) - 160;
    *top = (s32)ceilf(seen[1] + ((float)s_unsafe[1] + ROOM * p) * one) - 120;
    *right = (s32)floorf(seen[2] - ((float)s_unsafe[2] + ROOM * p) * one) - 160;
    *bottom = (s32)floorf(seen[3] - ((float)s_unsafe[3] + ROOM * p) * one) - 120;
    *corner = (s32)ceilf(BACK_HIGH * p * one);
    return (s32)(FINGER * p * one + 0.5f);
}

void MachineTouchHolds(s32 weapon, s32 item, s32 count)
{
    sbk_os_lock();
    s_holds.weapon = weapon;
    s_holds.item = item;
    s_holds.count = count;
    sbk_os_unlock();
}

void MachineTouchScreen(s32 kind, s32 shows)
{
    s_made.told = 1;
    s_made.kind = kind;
    s_made.shows = shows;
}

void MachineTapPlace(const TapPlace *place)
{
    s_made.told = 1;
    if (s_made.n < PLACES)
        s_made.place[s_made.n++] = *place;
}

s32 MachineTapGoes(const TapPlace *place)
{
    int goes;
    sbk_os_lock();
    goes = s_play.row >= 0 && s_play.row == place->row && s_play.place.buttons == place->buttons;
    sbk_os_unlock();
    return goes;
}

/* the tick that was made is the one the fingers go by. Those on the glass are let go when the
 * screen becomes another kind, so that a thumb on a menu does not begin to play. While the game says
 * nothing there is a way back only if there was one: none comes up while a race loads or ends */
void sbk_touch_turn(void)
{
    static int back, kind;              /* for the log */
    int i;
    if (!s_made.told && (s_seen.kind != TOUCH_MENU || (s_seen.shows & TOUCH_NO_BACK)))
        s_made.shows = TOUCH_NO_BACK;
    if (s_made.kind != s_seen.kind)
        for (i = 0; i < FINGERS; i++)
            s_finger[i].does = NOTHING;
    s_rests = s_made.told ? 0 : s_rests + (s_rests < QUIET);
    s_seen = s_made;
    memset(&s_made, 0, sizeof s_made);
    if (top_there(TOP_BACK) != back || s_seen.kind != kind) {
        back = top_there(TOP_BACK);
        kind = s_seen.kind;
        sbk_log("touch screen: retrace %u, kind %d, %s\n", (unsigned)sbk_game_retrace(), kind, back ? "back button" : "no back button");
    }
}

/* where the joystick is, -1 to 1 both ways, y downward */
static void stick_now(float *x, float *y)
{
    float r = STICK_R * point(), d;
    int i;
    *x = *y = 0;
    for (i = 0; i < FINGERS; i++)
        if (s_finger[i].there && s_finger[i].does == STICK) {
            *x = (s_finger[i].x - s_middle[0]) / r;
            *y = (s_finger[i].y - s_middle[1]) / r;
            d = hypotf(*x, *y);
            if (d > 1) {
                *x /= d;
                *y /= d;
            }
        }
}

/* the next press on the way to a row: from where the cursor is by now, if the row is still there */
static void row_next(void)
{
    const TapPlace *t = NULL;
    int i;
    for (i = 0; i < s_seen.n && !t; i++)
        if (s_seen.place[i].row == s_play.row && s_seen.place[i].buttons == s_play.place.buttons &&
            s_seen.place[i].back == s_play.place.back)
            t = &s_seen.place[i];
    if (!t && s_play.gone++ < ROW_GONE)
        return;
    if (t && t->cursor != t->row && s_play.jumps < ROW_JUMPS) {
        s_play.jumps++;
        return;
    }
    if (!t || s_play.steps++ >= ROW_STEPS) {
        s_play.row = -1;
        return;
    }
    s_play.gone = 0;
    if (t->cursor == t->row) {
        s_play.row = -1;
        if (t->buttons)
            press(t->buttons);
        return;
    }
    press(t->cursor > t->row ? t->back : t->on);
}

int sbk_touch_read(uint16_t *buttons, int *x, int *y)
{
    float fx, fy, ax, ay, r, t, gate, k;
    int i, grabs = 0;
    *buttons = s_fresh;
    s_fresh = 0;
    *x = *y = 0;
    for (i = 0; i < FINGERS; i++)
        if (s_finger[i].there && s_finger[i].does == HOLDS) {
            *buttons |= s_finger[i].holds;
            grabs |= s_finger[i].grabs;
        }
    stick_now(&fx, &fy);
    r = hypotf(fx, fy);
    if (grabs && (s_seen.shows & TOUCH_CAN_GRAB) && r > GRAB_FROM)      /* the C button of that way */
        *buttons |= fabsf(fx) > fabsf(fy) ? fx < 0 ? PAD_C_LEFT : PAD_C_RIGHT : fy < 0 ? PAD_C_UP : PAD_C_DOWN;
    if (r > STICK_DEAD) {               /* to the console stick's gate, an octagon (si.c: console_stick) */
        ax = fabsf(fx);
        ay = fabsf(fy);
        t = ax >= ay ? ay / ax : ax / ay;
        gate = FAR / (1 + t * (FAR / CORNER - 1)) * sqrtf(1 + t * t);
        k = (r - STICK_DEAD) / (1 - STICK_DEAD) * gate / r;
        *x = (int)lroundf(fx * k);
        *y = (int)lroundf(-fy * k);
    }
    if (s_play.left == 0 && s_play.row >= 0)
        row_next();
    if (s_play.left > 0) {
        if (s_play.left-- > PRESS_OFF)
            *buttons |= s_play.buttons;
    }
    return s_shown;
}

void sbk_touch_window_size(int *w, int *h)
{
    *w = s_w;
    *h = s_h;
}

void sbk_touch_size(int w, int h)
{
    const char *e = getenv("SBK_TOUCH");
    if (e && atoi(e))
        s_stays = s_shown = 1;
    s_w = w;
    s_h = h;
}

void sbk_touch_window(const int unsafe[4], float dpi)
{
    sbk_os_lock();
    memcpy(s_unsafe, unsafe, sizeof s_unsafe);
    s_dpi = dpi;
    sbk_os_unlock();
    screen_hidden(unsafe[1], unsafe[3]);
}

/* ---- the drawing (the pictures' thread) ------------------------------------------------ */
#define HELD 1.08f                      /* a button under a finger is so much larger */

static float s_dx, s_dy;                /* the picture's dots to a pixel */

/* the corners' own colour and alpha over the picture: (0 - 0) * 0 + shade */
static void state_plain(RdrState *st)
{
    int i;
    memset(st, 0, sizeof *st);
    st->cycle = 1;
    for (i = 0; i < 2; i++) {
        st->cc.rgb[i][0] = st->cc.rgb[i][1] = st->cc.rgb[i][2] = RDR_CC_ZERO;
        st->cc.a[i][0] = st->cc.a[i][1] = st->cc.a[i][2] = RDR_CC_ZERO;
        st->cc.rgb[i][3] = st->cc.a[i][3] = RDR_CC_SHADE;
    }
    st->blend_mode = RDR_BLEND_ALPHA;
    st->force_bl = 1;
    st->scissor[2] = (float)s_w * s_dx;
    st->scissor[3] = (float)s_h * s_dy;
}

/* one of the pictures (touch_art.c) about x, y; grow: 1, or how much larger than it was painted for */
static void art(int which, float x, float y, float grow, float a)
{
    static const float k_at[6][2] = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 0 }, { 1, 1 }, { 0, 1 } };
    RdrState st;
    RdrVtx v[6];
    float points[2], p = point(), w, h, off;
    int i, texels[2], tex = touch_art(which, points, texels), plain;
    if (!tex)
        return;
    state_plain(&st);
    for (i = 0; i < 2; i++) {           /* the picture, its alpha times the corners' */
        st.cc.rgb[i][3] = RDR_CC_TEXEL0;
        st.cc.a[i][0] = RDR_CC_TEXEL0;
        st.cc.a[i][2] = RDR_CC_SHADE;
        st.cc.a[i][3] = RDR_CC_ZERO;
    }
    w = points[0] * p * s_dx * grow;    /* in the picture's dots, from one of them on: a texel for each */
    h = points[1] * p * s_dy * grow;
    plain = fabsf(w - (float)texels[0]) < 0.5f && fabsf(h - (float)texels[1]) < 0.5f;
    if (plain) {
        w = (float)texels[0];
        h = (float)texels[1];
    }
    x = roundf(x * s_dx - w / 2);
    y = roundf(y * s_dy - h / 2);
    off = plain ? 0 : -0.5f;            /* (between texels it is their corners that count) */
    st.holes = 1;
    st.filter = plain ? RDR_POINT : RDR_BILINEAR;
    st.tile[0].tex = tex;
    st.tile[0].w = st.tile[0].clamp_w = (int16_t)texels[0];
    st.tile[0].h = st.tile[0].clamp_h = (int16_t)texels[1];
    st.tile[0].clamp_s = st.tile[0].clamp_t = 1;
    st.tile[0].sscale = st.tile[0].tscale = 1;
    memset(v, 0, sizeof v);
    for (i = 0; i < 6; i++) {
        v[i].s = k_at[i][0] * (float)texels[0] + off;
        v[i].t = k_at[i][1] * (float)texels[1] + off;
        v[i].x = x + k_at[i][0] * w;
        v[i].y = y + k_at[i][1] * h;
        v[i].w = 1;
        v[i].r = v[i].g = v[i].b = 1;
        v[i].a = a;
    }
    rdr_triangles(&st, v, 6);
}

void sbk_touch_draw(int w, int h, float fb_w, float fb_h)
{
    static const int k_needs[BUTTONS] = { ~0, TOUCH_HAS_SHOTS, TOUCH_HAS_ITEM };
    float at[BUTTONS][3], tx[TOPS], ty[TOPS], mx, my, p, kx, ky;
    int there[TOPS], i, on, kind, shows, hand;
    uint16_t held = 0;
    int weapon, item, count;
    sbk_os_lock();
    weapon = s_holds.weapon;
    item = s_holds.item;
    count = s_holds.count;
    s_w = w;                            /* (the size the fingers are measured in too) */
    s_h = h;
    on = s_shown;
    kind = s_seen.kind;
    shows = s_seen.shows;
    p = point();
    for (i = 0; i < BUTTONS; i++)
        button_place(i, &at[i][0], &at[i][1], &at[i][2]);
    for (i = 0; i < TOPS; i++) {
        there[i] = top_there(i);
        top_place(i, &tx[i], &ty[i]);
    }
    for (i = 0; i < FINGERS; i++)
        if (s_finger[i].there && s_finger[i].does == HOLDS)
            held |= s_finger[i].holds;
    hand = does_now(STICK);
    mx = hand ? s_middle[0] : (float)s_unsafe[0] + (STICK_R + (upright() ? 24 : 104)) * p;        /* (beside the place) */
    my = hand ? s_middle[1] : (float)(s_h - s_unsafe[3]) - (STICK_R + (upright() ? 78 : 34)) * p;
    stick_now(&kx, &ky);
    sbk_os_unlock();
    if (!on || w <= 0 || h <= 0)
        return;
    s_dx = fb_w / (float)w;
    s_dy = fb_h / (float)h;
    touch_art_turn(p * s_dx);
    for (i = 0; i < TOPS; i++)
        if (there[i])
            art(i == TOP_BACK ? ART_BACK : i == TOP_LOOK ? ART_LOOK : kind == TOUCH_SCENE ? ART_SKIP : ART_PAUSE,
                tx[i], ty[i], held & k_top[i] ? HELD : 1, 1);
    if (kind == TOUCH_RACE || kind == TOUCH_WALK) {
        art(ART_RING, mx, my, 1, hand ? 1 : 0.85f);
        art(hand ? ART_KNOB_HELD : ART_KNOB, mx + kx * STICK_R * p, my + ky * STICK_R * p, 1, 1);
    }
    if (kind != TOUCH_RACE)
        return;
    art(shows & TOUCH_IN_AIR ? ART_HAND : ART_JUMP, at[JUMP][0], at[JUMP][1], held & k_button[JUMP] ? HELD : 1, 1);
    for (i = SHOOT; i <= ITEM; i++) {   /* with what he has on them; faint while he has none */
        int live = (shows & k_needs[i]) != 0, down = (held & k_button[i]) != 0;
        float x = at[i][0], y = at[i][1], grow = down ? HELD : 1;
        art(i == SHOOT ? ART_RED : ART_BLUE, x, y, grow, live || down ? 1 : 0.45f);
        if (live)
            art(ART_GOODS + (i == SHOOT ? weapon : item + 7), x, y, grow, 1);
        if (live && i == SHOOT && count < 10)
            art(ART_DIGITS + count, x + 27 * p * grow, y + 23 * p * grow, grow, 1);
    }
}
