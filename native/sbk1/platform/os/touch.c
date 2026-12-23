/* touch.c: the game played on a screen that is touched (host/ios, host/android).
 *
 * It is played as Top Gear Rally Remastered is on a telephone. In the menus the picture itself
 * is what is touched. Each
 * menu says every tick what it has to tap and where (MachineTap, machine.h): at a tap on a line
 * the menu puts its own cursor there at once (MachineTapGoes), and a press takes it, so the menu
 * does all it does for a pad. (One that does not do so is walked there, a press at a time.) A swipe is one move, the picture following the finger: to the left
 * is the way right, upward the way down. Where there is nothing to choose a tap goes on. An arrow in the upper left corner is the way back, B, where a menu
 * has one. A tap with two fingers is START anywhere, in a race one beside its buttons.
 *
 * While somebody rides there are controls over the picture. The stick is under the left
 * thumb: it is where the finger lands, and follows one that goes farther than its full tilt,
 * so that the thumb never runs out of room. Under the right one are the jump (A): the rider
 * crouches while it is held and jumps when it is let go; the red button, which fires what
 * comes from the red shop (Z); and the blue one, for what comes from the blue shop (B). Those
 * two show what he holds, as the panel's windows do, and are faint while there is nothing to
 * use. A finger that is pulled off the jump, or that swipes beside the buttons,
 * holds the C button of that way: those take hold of the board in the air. Two bars at the top
 * are the pause.
 *
 * All that is drawn goes away when a game controller or a key is used, and comes back with
 * the next touch. It is drawn over the finished picture with the renderer's own triangles
 * (rdr.h), so it is the same with every renderer.
 *
 * Places and sizes are in units: a point of the screen, on one whose short side has 390 of
 * them; on a larger screen a unit is up to half as large again.
 *
 * For checks anywhere: SBK_TOUCH=1, or a script with touch lines (si.c); SBK_SAFE="59 0 59 21"
 * is then what is under a camera, in units: left, top, right, bottom. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "host.h"
#include "machine.h"
#include "plat.h"
#include "sbk_keys.h"
#include "touch.h"
#include "touch_art.h"
#include "sbk.h"
#include "../gfx/drawer.h"
#include "../render/rdr.h"

#define SHORT 390.0f            /* the short side the sizes are made for */
#define TILT 50.0f              /* how far the finger goes to the stick's full tilt */
#define BASE 62.0f              /* the stick's ring */
#define REACH 1.3f              /* a button is hit this many times its size around */
#define PULLED 64.0f            /* the jump has been pulled off so far from its middle, */
#define PULLED_ON 36.0f         /* by a finger that went so far for it */
#define PULL 16.0f              /* a swipe beside the buttons has a way after so far */
#define SCENE_LASTS 12          /* retraces after which a race that says nothing is over */
#define FINGERS 10

#define TAP_LASTS 15            /* a tap is no longer than so many retraces, */
#define TAP_MOVES 12.0f         /* and moves no farther */
#define SWIPE 30.0f             /* a swipe goes at least so far */
#define NEAR 8.0f               /* a tap beside a line is still its: the game's pixels */
#define TAPS 24                 /* what a menu may have to tap */
#define TAPS_LAST 8             /* retraces a menu that says nothing more is still there */
#define PRESSED 6               /* ticks a press lasts, and those before the next one: a quick thumb */
#define TWO_LAST 24             /* a tap with two fingers may take a little longer */
#define STEPS 28                /* the most moves to a line */
#define JUMPS 6                 /* ticks the menu has to put its cursor on the line by itself */
#define WAITS 40                /* ticks a line may be gone while the cursor is on its way, */
#define READY_WAITS 120         /* and may not be ready to be taken: pictures slide in first */
#define QUEUE 8

#define FINGER 50.0f            /* a menu's line is so high, */
#define ROOM 6.0f               /* and so far from the edges at least */
#define BACK_AT 34.0f           /* the way back, from the corner */
#define BACK_R 20.0f

#define A 0x8000
#define B 0x4000
#define Z 0x2000
#define START 0x1000
#define GO_UP 0x0800
#define GO_DOWN 0x0400
#define GO_LEFT 0x0200
#define GO_RIGHT 0x0100
#define CU 0x0008
#define CD 0x0004
#define CL 0x0002
#define CR 0x0001

typedef struct Button { uint16_t button; float x, y, r; } Button;
#define BUTTONS 4
typedef struct Pad {            /* what is over the picture, in units */
    float k;                    /* pixels to a unit */
    float ox, oy;               /* the picture's corner in the window, pixels */
    float w, h;                 /* the picture */
    float sx, sy;               /* where the stick is drawn at rest */
    float edge[4];              /* what is free of cameras: left, top, right, bottom */
    Button b[BUTTONS];
    int n, rides;
} Pad;

enum { NOTHING, STICK, BUTTON, WAY, MENU };       /* (of a menu there is one finger) */
typedef struct Finger {
    int on, id, role;
    float x, y;                 /* units */
    float x0, y0;               /* where it landed */
    float cx, cy;               /* the stick's middle, or where a swipe began */
    uint32_t at;                /* the retrace it landed */
    uint16_t button;
} Finger;

typedef struct Tap {
    int id;
    uint16_t way, press;        /* the next move to it, 0 when the cursor is there; what takes it */
    float x, y, w, h;           /* on the game's screen */
} Tap;

extern u8 player_count;         /* the game's: how many play */
extern u8 net_race;             /* and whether over the network, each with a whole screen */

/* all under the input's lock (sbk_os_lock) */
static Finger s_finger[FINGERS];
static uint16_t s_fresh;        /* pressed since the game last read: a short tap counts too */
static int s_shown = 1, s_script;
static int s_scene;
static uint32_t s_scene_at;
static int s_red, s_blue;       /* what these buttons use: its picture in the panel's sheet, 0 nothing */
static int s_air;               /* he is in the air */
static int s_pic[4];            /* the last picture's size, and its window's */
#define PAGE_LASTS 4            /* retraces after which a pause menu that asks no more is shut */
static int s_page;              /* the pause menu is open, */
static uint32_t s_page_at;      /* as it was here */
static int s_points;            /* and something on it was tapped or clicked, there */
static float s_point[2];

static Tap s_new[TAPS], s_tap[TAPS];    /* told in this tick; and what there is */
static int s_news, s_taps, s_new_back, s_back;
static uint32_t s_taps_at, s_back_at;
static struct { int fingers, spoilt; uint32_t at; } s_hand;     /* from the first finger down to the last one up */

static struct {
    uint16_t queue[QUEUE], now; /* presses to come, and the one that is made */
    int queued, on, off;        /* ticks it is still down, and up */
    int seeks, id, steps, waits, jumps;     /* the line the cursor is on its way to */
    int back;                   /* B waits until the menu heeds it */
    uint16_t press;
} s_play;
static uint16_t s_out;          /* what the game was given last */

/* ---- the screen ------------------------------------------------------------------------ */
/* 1 when it is touched: pixels to a unit, and what is under a camera, pixels */
static int screen(int w, int h, float *k, float safe[4])
{
    static int asked = -1;
    static float in[4];
    float points = 1, side = (float)(w < h ? w : h);
    int i;
    if (asked < 0) {
        const char *e = getenv("SBK_TOUCH"), *s = getenv("SBK_SAFE");
        if (s && sscanf(s, "%f %f %f %f", &in[0], &in[1], &in[2], &in[3]) != 4)
            memset(in, 0, sizeof in);
        asked = e && atoi(e);
    }
    memset(safe, 0, 4 * sizeof safe[0]);
    if (host_touch(&points, safe)) {
        float large = side / (points > 0 ? points : 1) / SHORT;
        *k = points * (large < 0.8f ? 0.8f : large > 1.5f ? 1.5f : large);
        return 1;
    }
    *k = side / SHORT;
    if (!asked && !s_script)
        return 0;
    for (i = 0; i < 4; i++)
        safe[i] = in[i] * *k;
    return 1;
}

int sbk_touch_there(void)
{
    float k, safe[4];
    return screen(1, 1, &k, safe);
}

int sbk_touch_shown(void) { return s_shown && sbk_touch_there(); }
s32 MachineTouched(void) { return sbk_touch_shown(); }
s32 MachineOnePlayer(void) { return sbk_touch_there(); }     /* (whatever is plugged into it) */
s32 MachineTapRoom(s32 *left, s32 *top, s32 *right, s32 *bottom, s32 *corner)
{
    float seen[4], safe[4], k, one;
    int w = s_pic[0], h = s_pic[1];
    if (!sbk_touch_shown() || !gx_fills || w <= 0 || h <= 0 || !screen(s_pic[2], s_pic[3], &k, safe) || k <= 0)
        return 0;
    sbk_picture_seen(w, h, seen);
    one = (seen[2] - seen[0]) / (float)w;           /* the game's pixels to one of the window */
    *left = (s32)ceilf(seen[0] + (safe[0] + ROOM * k) * one) - 160;
    *top = (s32)ceilf(seen[1] + (safe[1] + ROOM * k) * one) - 120;
    *right = (s32)floorf(seen[2] - (safe[2] + ROOM * k) * one) - 160;
    *bottom = (s32)floorf(seen[3] - (safe[3] + ROOM * k) * one) - 120;
    *corner = (s32)ceilf((BACK_AT + BACK_R) * k * one);
    return (s32)(FINGER * k * one + 0.5f);
}
void sbk_touch_hide(void) { s_shown = 0; }
void sbk_touch_script(void) { s_script = 1; }

void sbk_touch_safe(int w, int h, float safe[4])
{
    float k;
    if (!screen(w, h, &k, safe))
        memset(safe, 0, 4 * sizeof safe[0]);
}

void MachineScene(s32 scene)
{
    sbk_os_lock();
    s_scene = scene;
    s_scene_at = sbk_frame();
    sbk_os_unlock();
}

void MachineHolds(s32 red, s32 blue, s32 air)
{
    s_air = air;
    s_red = red;
    s_blue = blue;
}

static int scene_now(void)
{
    return s_scene != SCENE_MENU && sbk_frame() - s_scene_at < SCENE_LASTS ? s_scene : SCENE_MENU;
}

static int page_now(void) { return s_page && sbk_frame() - s_page_at < PAGE_LASTS; }

/* the controls are there: somebody rides, and no window with something to tap is open */
static int rides_now(void) { return scene_now() == SCENE_RIDES && !s_taps && !page_now(); }

/* the arrow back is there: in menus only, never in a race, whatever asks for it */
static int back_now(void) { return s_back && scene_now() == SCENE_MENU && !page_now(); }

/* ---- what the menus have to tap ------------------------------------------------------------ */
void MachineTap(s32 id, s32 way, s32 press, s32 x, s32 y, s32 w, s32 h)
{
    Tap *t;
    if (!sbk_touch_there())
        return;
    MenuZoomPlace(&x, &y, &w, &h);      /* (it is where its line is drawn) */
    sbk_os_lock();
    if (s_news < TAPS) {
        t = &s_new[s_news++];
        t->id = id;
        t->way = (uint16_t)way;
        t->press = (uint16_t)press;
        t->x = (float)x;
        t->y = (float)y;
        t->w = (float)w;
        t->h = (float)h;
    }
    sbk_os_unlock();
}

s32 MachineTapGoes(s32 id)
{
    int goes;
    if (!sbk_touch_there())
        return 0;
    sbk_os_lock();
    goes = s_play.seeks && s_play.id == id;
    sbk_os_unlock();
    return goes;
}

void MachineTapBack(s32 ready)
{
    sbk_os_lock();
    s_new_back = ready ? 2 : 1;
    sbk_os_unlock();
}

/* a tick is over: what it told is what there is */
static void taps_turn(void)
{
    uint32_t t = sbk_frame();
    if (s_news) {
        memcpy(s_tap, s_new, (size_t)s_news * sizeof s_new[0]);
        s_taps = s_news;
        s_taps_at = t;
    } else if (t - s_taps_at > TAPS_LAST) {
        s_taps = 0;
    }
    if (s_new_back) {
        s_back = s_new_back;
        s_back_at = t;
    } else if (t - s_back_at > TAPS_LAST) {
        s_back = 0;
    }
    s_news = s_new_back = 0;
}

static void press_later(uint16_t b)
{
    if (s_play.queued < QUEUE)
        s_play.queue[s_play.queued++] = b;
}

/* the presses of this tick */
static uint16_t play(void)
{
    int i;
    if (s_play.on > 0) {
        if (--s_play.on == 0)
            s_play.off = PRESSED;
        return s_play.now;
    }
    if (s_play.off > 0) {
        s_play.off--;
        return 0;
    }
    s_play.now = 0;
    if (s_play.queued) {
        s_play.now = s_play.queue[0];
        memmove(s_play.queue, s_play.queue + 1, (size_t)--s_play.queued * sizeof s_play.queue[0]);
    } else if (s_play.back) {
        if (s_back == 2)
            s_play.now = B;
        if (s_play.now || !s_back || ++s_play.waits > READY_WAITS)
            s_play.back = 0;
    } else if (s_play.seeks) {
        for (i = 0; i < s_taps && s_tap[i].id != s_play.id; i++)
            ;
        if (i == s_taps) {              /* (the menu moves) */
            if (++s_play.waits > WAITS)
                s_play.seeks = 0;
        } else if (!s_tap[i].press) {   /* (it can not be taken yet) */
            if (++s_play.waits > READY_WAITS)
                s_play.seeks = 0;
        } else if (s_tap[i].way) {
            if (s_play.jumps < JUMPS)
                s_play.jumps++;
            else if (++s_play.steps > STEPS)
                s_play.seeks = 0;
            else
                s_play.now = s_tap[i].way;
        } else {
            s_play.now = s_tap[i].press;
            s_play.seeks = 0;
        }
    }
    if (s_play.now)
        s_play.on = PRESSED - 1;
    return s_play.now;
}

/* a place of the picture, 0 to 1 across and down, on the game's screen from its middle */
static void on_screen(float x, float y, float *gx, float *gy)
{
    float seen[4] = { 0, 0, 320, 240 };
    if (gx_fills)
        sbk_picture_seen(s_pic[0], s_pic[1], seen);
    *gx = seen[0] + x * (seen[2] - seen[0]) - 160;
    *gy = seen[1] + y * (seen[3] - seen[1]) - 120;
}

static void tapped(const Pad *p, float x, float y)
{
    const Tap *best = NULL;
    float least = 1e9f, gx, gy;
    int i;
    s_play.seeks = s_play.back = 0;
    on_screen(x / p->w, y / p->h, &gx, &gy);
    if (page_now()) {
        s_points = 1;
        s_point[0] = gx;
        s_point[1] = gy;
        return;
    }
    if (back_now() && hypotf(x - (p->edge[0] + BACK_AT), y - (p->edge[1] + BACK_AT)) < BACK_R * 1.6f) {
        s_play.back = 1;
        s_play.waits = 0;
        return;
    }
    if (!s_taps) {                      /* nothing to choose: go on */
        press_later(scene_now() == SCENE_RACE ? A : A | START);
        return;
    }
    for (i = 0; i < s_taps; i++) {      /* the smallest it is in; else the nearest */
        const Tap *t = &s_tap[i];
        float dx = fmaxf(fmaxf(t->x - gx, gx - (t->x + t->w)), 0), dy = fmaxf(fmaxf(t->y - gy, gy - (t->y + t->h)), 0);
        float d = hypotf(dx, dy), worth = d > 0 ? 1e6f + d : t->w * t->h;
        if (d <= NEAR && worth < least) {
            least = worth;
            best = t;
        }
    }
    if (best) {
        s_play.seeks = 1;
        s_play.id = best->id;
        s_play.steps = s_play.waits = s_play.jumps = 0;
    }
}

/* ---- the controls over a race --------------------------------------------------------------- */
static void button(Pad *p, uint16_t b, float x, float y, float r)
{
    Button *n = &p->b[p->n++];
    n->button = b;
    n->x = x;
    n->y = y;
    n->r = r;
}

/* where everything is, for the last picture; 0 before the first and where nothing is touched */
static int pad_make(Pad *p)
{
    float safe[4], x, y;
    int w = s_pic[0], h = s_pic[1], upright = h > w, i;
    memset(p, 0, sizeof *p);
    if (w <= 0 || h <= 0 || !screen(s_pic[2], s_pic[3], &p->k, safe) || p->k <= 0)
        return 0;
    p->ox = (float)(s_pic[2] - w) / 2;
    p->oy = (float)(s_pic[3] - h) / 2;
    p->w = (float)w / p->k;
    p->h = (float)h / p->k;
    for (i = 0; i < 4; i++) {           /* (bars beside the picture may hold the camera already) */
        float d = fmaxf(0, safe[i] - (i & 1 ? p->oy : p->ox)) / p->k;
        p->edge[i] = i < 2 ? d : (i == 2 ? p->w : p->h) - d;
    }
    p->rides = rides_now();
    if (!p->rides)
        return 1;
    /* the jump leaves room for the course's line at the right edge, and the stick for the
     * place at the lower left; the other two lie round the jump, under the thumb */
    x = p->edge[2] - (upright ? 72 : 114);              /* (upright, the line ends above them) */
    y = fminf(p->edge[3] - 76, p->h * 0.83f - 56);      /* (above the money and the time) */
    button(p, A, x, y, 50);
    button(p, B, x - (upright ? 46 : 42), y - (upright ? 92 : 98), 35);
    button(p, Z, x - 98, y - (upright ? -6 : 18), 35);
    /* at the middle of the top, or beside one player's two windows, which are there */
    button(p, START, p->w / 2 + (player_count == 1 || net_race ? fminf(p->h * 0.15f, p->w * 0.1125f) + 30 : 0), fmaxf(p->edge[1], 6) + 24, 20);
    p->sx = p->edge[0] + (upright ? 88 : 112);
    p->sy = p->edge[3] - 128;
    return 1;
}

/* how far from a button a point is, 1 at its edge */
static float off(const Button *b, float x, float y)
{
    return hypotf(x - b->x, y - b->y) / b->r;
}

/* the button there, the one whose middle is nearest by its size; NULL for none */
static const Button *button_at(const Pad *p, float x, float y)
{
    const Button *found = NULL;
    float reach = REACH;
    int i;
    for (i = 0; i < p->n; i++) {
        float d = off(&p->b[i], x, y);
        if (d < (p->b[i].button == START ? reach * 1.3f : reach)) {
            reach = d;
            found = &p->b[i];
        }
    }
    return found;
}

/* ---- the fingers ------------------------------------------------------------------------- */
static int has(int role)
{
    int i, n = 0;
    for (i = 0; i < FINGERS; i++)
        n += s_finger[i].on && s_finger[i].role == role;
    return n;
}

static int fingers(void)
{
    int i, n = 0;
    for (i = 0; i < FINGERS; i++)
        n += s_finger[i].on;
    return n;
}

static void finger_lands(Finger *f, const Pad *p)
{
    const Button *b;
    int was = s_shown;
    if (fingers() == 1) {
        s_hand.fingers = s_hand.spoilt = 0;
        s_hand.at = sbk_frame();
    }
    s_hand.fingers++;
    f->role = NOTHING;
    f->button = 0;
    f->x0 = f->x;
    f->y0 = f->y;
    f->cx = f->x;
    f->cy = f->y;
    f->at = sbk_frame();
    s_shown = 1;
    if (!p->rides) {
        if (!has(MENU))
            f->role = MENU;
    } else if (!was) {
        return;                 /* (it only brings the controls back) */
    } else if ((b = button_at(p, f->x, f->y)) != NULL) {
        f->role = BUTTON;
        s_hand.spoilt = 1;
        f->button = b->button;
        s_fresh |= f->button;
    } else if (f->x < p->w * 0.45f) {
        if (!has(STICK))
            f->role = STICK;
    } else {
        f->role = WAY;
    }
}

static void finger_moves(Finger *f, const Pad *p)
{
    float dx = f->x - f->cx, dy = f->y - f->cy, d = hypotf(dx, dy);
    int i;
    if (hypotf(f->x - f->x0, f->y - f->y0) > TAP_MOVES)
        s_hand.spoilt = 1;
    if (f->role == STICK && d > TILT) {         /* the stick comes along */
        f->cx = f->x - dx / d * TILT;
        f->cy = f->y - dy / d * TILT;
    } else if (f->role == BUTTON && f->button == A) {
        for (i = 0; i < p->n; i++)
            if (p->b[i].button == A && hypotf(f->x - p->b[i].x, f->y - p->b[i].y) > PULLED && hypotf(f->x - f->x0, f->y - f->y0) > PULLED_ON) {
                f->role = WAY;                  /* the jump is let go, and the board taken hold of */
                f->cx = p->b[i].x;
                f->cy = p->b[i].y;
            }
        dx = f->x - f->cx;
        dy = f->y - f->cy;
        d = hypotf(dx, dy);
    }
    if (f->role == WAY)
        f->button = d < PULL ? 0 : fabsf(dx) > fabsf(dy) ? (dx < 0 ? CL : CR) : dy < 0 ? CU : CD;
}

static void finger_leaves(Finger *f, const Pad *p)
{
    float dx = f->x - f->x0, dy = f->y - f->y0, d = hypotf(dx, dy);
    int quick = sbk_frame() - f->at <= TAP_LASTS;
    f->on = 0;
    if (s_hand.fingers == 2 && !fingers() && !s_hand.spoilt && sbk_frame() - s_hand.at <= TWO_LAST) {
        s_play.seeks = 0;
        press_later(START);
    }
    if (f->role != MENU || p->rides || s_hand.fingers != 1)
        return;
    if (d >= SWIPE) {
        s_play.seeks = s_play.back = 0;
        press_later(fabsf(dx) > fabsf(dy) ? (dx < 0 ? GO_RIGHT : GO_LEFT) : dy < 0 ? GO_DOWN : GO_UP);
    } else if (d <= TAP_MOVES && quick) {
        tapped(p, f->x, f->y);
    }
}

void sbk_touch_finger(int id, int what, float x, float y)
{
    Finger *f = NULL;
    Pad p;
    int i, lands;
    sbk_os_lock();
    for (i = 0; i < FINGERS; i++)
        if (s_finger[i].on && s_finger[i].id == id)
            f = &s_finger[i];
    if (!pad_make(&p)) {
        if (f && (what == HOST_TOUCH_UP || what == HOST_TOUCH_LOST))
            f->on = 0;
    } else if (f && what == HOST_TOUCH_UP) {
        finger_leaves(f, &p);
    } else if (what == HOST_TOUCH_LOST) {
        s_hand.spoilt = 1;
        if (f)
            f->on = 0;
    } else if (what != HOST_TOUCH_UP) {
        if (!f && what == HOST_TOUCH_DOWN)
            for (i = 0; i < FINGERS && !f; i++)
                if (!s_finger[i].on)
                    f = &s_finger[i];
        if (f) {
            lands = !f->on || what == HOST_TOUCH_DOWN;
            f->on = 1;
            f->id = id;
            f->x = (x - p.ox) / p.k;
            f->y = (y - p.oy) / p.k;
            if (lands)
                finger_lands(f, &p);
            else
                finger_moves(f, &p);
        }
    }
    sbk_os_unlock();
}

void sbk_touch_back(void)
{
    sbk_os_lock();
    s_play.seeks = s_play.back = 0;
    if (back_now()) {
        s_play.back = 1;
        s_play.waits = 0;
    } else {
        press_later(scene_now() == SCENE_MENU ? B : START);
    }
    sbk_os_unlock();
}

void sbk_touch_release(void)
{
    sbk_os_lock();
    memset(s_finger, 0, sizeof s_finger);
    memset(&s_play, 0, sizeof s_play);
    s_fresh = 0;
    sbk_os_unlock();
}

/* what is held; the stick's place, -1..1. Nothing is once nobody rides any more */
static uint16_t held(float *x, float *y)
{
    uint16_t b = 0;
    int i;
    *x = *y = 0;
    if (!rides_now()) {
        s_fresh = 0;
        return 0;
    }
    for (i = 0; i < FINGERS; i++) {
        const Finger *f = &s_finger[i];
        if (!f->on)
            continue;
        if (f->role == BUTTON || f->role == WAY)
            b |= f->button;
        if (f->role == STICK) {
            *x = (f->x - f->cx) / TILT;
            *y = (f->y - f->cy) / TILT;
        }
    }
    return b | s_fresh;
}

void sbk_touch_read(uint16_t *buttons, float *x, float *y)
{
    sbk_os_lock();
    taps_turn();
    *buttons = s_out = held(x, y) | play();
    s_fresh = 0;
    sbk_os_unlock();
}

void sbk_touch_click(float x, float y)
{
    sbk_os_lock();
    if (page_now() && s_pic[0] > 0 && s_pic[1] > 0) {
        s_points = 1;
        on_screen((x - (float)(s_pic[2] - s_pic[0]) / 2) / (float)s_pic[0], (y - (float)(s_pic[3] - s_pic[1]) / 2) / (float)s_pic[1],
                  &s_point[0], &s_point[1]);
    }
    sbk_os_unlock();
}

int sbk_touch_point(float *x, float *y)
{
    int points;
    sbk_os_lock();
    points = s_points;
    s_points = 0;
    *x = s_point[0];
    *y = s_point[1];
    sbk_os_unlock();
    return points;
}

unsigned sbk_touch_page(int asks)
{
    unsigned r = 0;
    uint16_t b;
    sbk_os_lock();
    if (!page_now())
        s_points = 0;           /* (it was opened just now) */
    s_page = 1;
    s_page_at = sbk_frame();
    b = s_out;
    sbk_os_unlock();
    if (asks)
        return b & B ? 1u << SBK_PAD_VIEW : 0;
    if (b & A)        r |= 1u << SBK_PAD_A;
    else if (b & START) r |= 1u << SBK_PAD_MENU;
    if (b & B)        r |= 1u << SBK_PAD_B;
    if (b & GO_UP)    r |= 1u << SBK_PAD_UP;
    if (b & GO_DOWN)  r |= 1u << SBK_PAD_DOWN;
    if (b & GO_LEFT)  r |= 1u << SBK_PAD_LEFT;
    if (b & GO_RIGHT) r |= 1u << SBK_PAD_RIGHT;
    return r;
}

/* ---- drawn ------------------------------------------------------------------------- */
/* (the pictures' thread alone) */
#define ROOM 3072
static RdrVtx s_v[ROOM];
static int s_n;
static RdrState s_st;
static float s_tx, s_ty;        /* the picture's own pixels to a unit */

static float s_rgba[4];

static void put_out(void)
{
    if (s_n)
        rdr_triangles(&s_st, s_v, s_n);
    s_n = 0;
}

static void corner(float x, float y)
{
    RdrVtx *v = &s_v[s_n++];
    memset(v, 0, sizeof *v);
    v->x = x * s_tx;
    v->y = y * s_ty;
    v->w = 1;
    v->r = s_rgba[0];
    v->g = s_rgba[1];
    v->b = s_rgba[2];
    v->a = s_rgba[3];
}

static void triangle(float x0, float y0, float x1, float y1, float x2, float y2)
{
    if (s_n + 3 > ROOM)
        put_out();
    corner(x0, y0);
    corner(x1, y1);
    corner(x2, y2);
}

static void box(float x0, float y0, float x1, float y1)
{
    triangle(x0, y0, x1, y0, x1, y1);
    triangle(x0, y0, x1, y1, x0, y1);
}

/* one of the pictures (touch_art.c) about x, y; grow: 1, or how much larger than it was painted for */
static void art(int which, float x, float y, float grow, float alpha)
{
    RdrState before = s_st;
    float units[2], wide, high, off;
    int i, texels[2], tex = touch_art(which, units, texels), plain;
    if (!tex)
        return;
    wide = units[0] * s_tx * grow;
    high = units[1] * s_ty * grow;
    plain = fabsf(wide - (float)texels[0]) < 0.5f && fabsf(high - (float)texels[1]) < 0.5f;
    if (plain) {                        /* a pixel for a pixel */
        wide = (float)texels[0];
        high = (float)texels[1];
    }
    x = floorf(x * s_tx - wide / 2 + 0.5f);
    y = floorf(y * s_ty - high / 2 + 0.5f);
    off = plain ? 0 : -0.5f;            /* (between texels, a texel's middle is at its number) */
    put_out();
    s_st.cc.rgb[0][0] = s_st.cc.a[0][0] = RDR_CC_TEXEL0;
    s_st.cc.rgb[0][2] = s_st.cc.a[0][2] = RDR_CC_SHADE;
    s_st.cc.rgb[0][3] = s_st.cc.a[0][3] = RDR_CC_ZERO;
    s_st.filter = plain ? RDR_POINT : RDR_BILINEAR;
    s_st.tile[0].tex = tex;
    s_st.tile[0].w = s_st.tile[0].clamp_w = (int16_t)texels[0];
    s_st.tile[0].h = s_st.tile[0].clamp_h = (int16_t)texels[1];
    s_st.tile[0].sscale = s_st.tile[0].tscale = 1;
    s_st.tile[0].clamp_s = s_st.tile[0].clamp_t = 1;
    s_rgba[0] = s_rgba[1] = s_rgba[2] = 1;
    s_rgba[3] = alpha;
    box(x / s_tx, y / s_ty, (x + wide) / s_tx, (y + high) / s_ty);
    for (i = 0; i < s_n; i++) {
        s_v[i].s = (s_v[i].x - x) / wide * (float)texels[0] + off;
        s_v[i].t = (s_v[i].y - y) / high * (float)texels[1] + off;
    }
    put_out();
    s_st = before;
}

#define HELD 1.08f              /* a button under a finger is so much larger */

static void button_draw(const Button *b, int down, uint16_t way)
{
    static const signed char to[4][2] = { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } };
    float x = b->x, y = b->y, grow = down ? HELD : 1;
    int i, what;
    if (b->button == START) {
        art(ART_PAUSE, x, y, grow, 1);
    } else if (b->button != A) {        /* with what is held on it; faint while there is nothing */
        what = b->button == Z ? s_red : s_blue;
        art(b->button == Z ? ART_RED : ART_BLUE, x, y, grow, what || down ? 1 : 0.45f);
        if (what)
            art(ART_GOODS + what, x, y, grow, 1);
    } else {                            /* in the air it takes hold of the board, four ways */
        art(s_air || way ? ART_HAND : ART_JUMP, x, y, down || way ? HELD : 1, 1);
        for (i = 0; i < 4 && (s_air || way); i++)
            art(ART_WAY + i, x + to[i][0] * (b->r + 11), y + to[i][1] * (b->r + 11), way == (CU >> i) ? 1.5f : 1, 1);
    }
}

static void ride_draw(const Pad *p, const Finger *stick, uint16_t down, float x, float y)
{
    float cx = stick ? stick->cx : p->sx, cy = stick ? stick->cy : p->sy;
    int i;
    art(ART_RING, cx, cy, 1, stick ? 1 : 0.85f);
    art(ART_KNOB, cx + x * TILT, cy + y * TILT, 1, 1);
    for (i = 0; i < p->n; i++)
        button_draw(&p->b[i], (down & p->b[i].button) != 0, down & (CU | CD | CL | CR));
}

void sbk_touch_draw(float fb_w, float fb_h, int w, int h, int ww, int wh)
{
    Pad p;
    Finger stick;
    uint16_t down = 0;
    float x = 0, y = 0;
    int i, there, back, sticks = 0;
    sbk_os_lock();
    s_pic[0] = w;
    s_pic[1] = h;
    s_pic[2] = ww > w ? ww : w;
    s_pic[3] = wh > h ? wh : h;
    there = s_shown && pad_make(&p);
    back = back_now();
    if (there && p.rides) {
        down = held(&x, &y);
        for (i = 0; i < FINGERS; i++)
            if (s_finger[i].on && s_finger[i].role == STICK) {
                sticks = 1;
                stick = s_finger[i];
            }
    }
    sbk_os_unlock();
    if (!there)
        return;
    touch_art_turn(fb_w / p.w);
    if (!p.rides && !back)
        return;
    memset(&s_st, 0, sizeof s_st);
    s_st.cycle = 1;
    for (i = 0; i < 3; i++)
        s_st.cc.rgb[0][i] = s_st.cc.a[0][i] = RDR_CC_ZERO;
    s_st.cc.rgb[0][3] = s_st.cc.a[0][3] = RDR_CC_SHADE;
    s_st.blend_mode = RDR_BLEND_ALPHA;
    s_st.scissor[2] = fb_w;
    s_st.scissor[3] = fb_h;
    s_tx = fb_w / p.w;
    s_ty = fb_h / p.h;
    s_n = 0;
    if (p.rides)
        ride_draw(&p, sticks ? &stick : NULL, down, x, y);
    else
        art(ART_BACK, p.edge[0] + BACK_AT, p.edge[1] + BACK_AT, 1, 1);
    put_out();
}
