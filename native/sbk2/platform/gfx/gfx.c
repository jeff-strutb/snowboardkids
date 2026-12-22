/* gfx.c: the lists the game makes, kept (frames.c), and the pictures drawn from them
 * (drawer.c): in a window one each time the display takes one, on a thread of their own;
 * without one, those that are asked for as a picture file or a hash.
 *
 * The game makes a list a tick, 60 a second by its own clock; the display shows as many
 * pictures as it does. So a picture is not a tick: it is the game at a moment of its clock,
 * between two ticks most of the time, and what moves is drawn where it is then. That moment is
 * as long ago as it takes for the tick after it to be there already: the time between two ticks
 * and what the game needs for one. It goes on evenly with the display, whatever the rates are.
 *
 * Neither thread waits for the other. The game puts each list in a place no picture is being
 * drawn from, and there are more places than can be in use; the lock is held only to choose one.
 *
 * Settings: display.cfg in the save folder, or the environment, which goes before it:
 *   tween 0      SBK_TWEEN=0      each tick shown as it is, nothing between
 *   fullscreen 1 SBK_FULLSCREEN=1 the window opens full screen; it is kept as the player left it
 *   fps 1                         the pictures a second are shown (the pause menu's FPS counter)
 * For checks without a window: SBK_SIZE=1920x1080 (pixels) or SBK_SCALE=3 (times 320 by 240),
 * SBK_SIZE_AT=900:640x480 (another size from that retrace on, as if the window had changed),
 * SBK_TWEEN=1 with SBK_TWEEN_K=0.5 (pictures that far from the tick before to the last). */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "plat.h"
#include "machine.h"
#include "drawer.h"
#include "sbk_touch.h"
#include "frames.h"
#include "screen.h"
#include "host.h"
#include "../render/rdr.h"
#include "../render/png.h"

static host_mutex *s_gfx;           /* the renderer, while it draws and while it is read back */
static host_mutex *s_places;        /* which list is where, and who draws from it */

#define KEPT 8                      /* places: for the lists pictures are made of, those the display is
                                       behind, and the next one's */
static Frame s_kept[KEPT];
static Frame *s_last;               /* the newest */
static uint32_t s_serial;
static int s_tween = -1;            /* 1: pictures between the ticks; -1: where there is a window */

static FrameCut *s_cut;             /* the owners that jumped in the running tick (the game's thread) */
static uint32_t s_cuts, s_cuts_n;

/* counted for SBK_STATS */
static uint32_t s_pictures;
static uint64_t s_draw_ns, s_draw_most;

/* SBK_FRAMEHASH=FILE: each retrace, the picture shown as a hash of its pixels (a line of
 * "frame hash"), so that two builds that draw the same write the same file */
static const char *s_hash;

/* display.cfg: lines of a name and a number */
static char s_settings[1100];       /* its path; "" for nowhere */
static _Atomic int s_set_tween = 1, s_set_full, s_set_fps;

static void settings_write(void)
{
    FILE *f = s_settings[0] ? fopen(s_settings, "w") : NULL;
    if (!f)
        return;
    fprintf(f, "# tween 1: moves at the display's rate; tween 0: each of the game's ticks as it is\n"
               "tween %d\n"
               "# fullscreen 1: the game opens on the whole screen\n"
               "fullscreen %d\n"
               "# fps 1: the pictures a second are shown\n"
               "fps %d\n", s_set_tween, s_set_full, s_set_fps);
    fclose(f);
}

static void settings_read(const char *dir)
{
    char line[256], name[16];
    int v;
    FILE *f;
    if (!dir)
        return;
    snprintf(s_settings, sizeof s_settings, "%s/display.cfg", dir);
    if (!(f = fopen(s_settings, "r"))) {
        settings_write();
        return;
    }
    while (fgets(line, sizeof line, f)) {
        if (line[0] == '#' || sscanf(line, "%15s %d", name, &v) != 2)
            continue;
        if (!strcmp(name, "tween"))
            s_tween = s_set_tween = v != 0;
        else if (!strcmp(name, "fullscreen"))
            s_set_full = v != 0;
        else if (!strcmp(name, "fps"))
            s_set_fps = v != 0;
        else
            fprintf(stderr, "sbk: %s: not understood: %s", s_settings, line);
    }
    fclose(f);
}

int sbk_gfx_full(void) { return s_set_full; }

void sbk_gfx_full_is(int on)
{
    if (s_set_full != on && !getenv("SBK_FULLSCREEN")) {
        s_set_full = on;
        settings_write();
    }
}

s32 MachineFpsShown(void) { return s_set_fps; }

void MachineFpsShow(s32 on)
{
    s_set_fps = on != 0;
    settings_write();
}

/* counted over half a second and more, on the game's thread */
s32 MachineFps(void)
{
    static uint64_t since;
    static uint32_t before;
    static s32 fps;
    uint64_t now = host_ticks_ns();
    uint32_t pictures;
    host_mutex_lock(s_places);
    pictures = s_pictures;
    host_mutex_unlock(s_places);
    if (now - since >= 500000000ull) {
        fps = now - since > 2000000000ull ? 0 : (s32)((pictures - before) * 1000000000.0 / (double)(now - since) + 0.5);
        since = now;
        before = pictures;
    }
    return fps;
}

/* the pictures' size without a window */
static void size_asked(int *w, int *h)
{
    const char *e = getenv("SBK_SIZE_AT");
    unsigned at;
    double k;
    if (e && sscanf(e, "%u:%dx%d", &at, w, h) == 3 && sbk_frame() >= at && *w > 0 && *h > 0 && *w <= 16384 && *h <= 16384)
        return;
    e = getenv("SBK_SIZE");
    if (e && sscanf(e, "%dx%d", w, h) == 2 && *w > 0 && *h > 0 && *w <= 16384 && *h <= 16384)
        return;
    e = getenv("SBK_SCALE");
    k = e ? atof(e) : 1;
    k = !(k >= 0.25) ? 0.25 : k > 16 ? 16 : k;
    *w = (int)(SCREEN_W * k + 0.5);
    *h = (int)(SCREEN_H * k + 0.5);
}

void sbk_gfx_init(const char *dir)
{
    const char *e;
    s_gfx = host_mutex_new();
    s_places = host_mutex_new();
    s_hash = getenv("SBK_FRAMEHASH");
    if (s_hash && !*s_hash)
        s_hash = NULL;
    settings_read(dir);
    if ((e = getenv("SBK_TWEEN")) != NULL && *e)
        s_tween = atoi(e) != 0;
    if (s_tween < 0)
        s_tween = !sbk_config.headless;
    if (sbk_config.headless) {
        int w, h;
        size_asked(&w, &h);
        screen_window(w, h);
        sbk_touch_size(w, h);
        if ((e = getenv("SBK_UNSAFE")) != NULL) {       /* a phone's edges, for a test: left,top,right,bottom */
            int at[4] = { 0, 0, 0, 0 };
            sscanf(e, "%d,%d,%d,%d", &at[0], &at[1], &at[2], &at[3]);
            sbk_touch_window(at, 0);
        }
    }
}

void sbk_gfx_lock(void)   { host_mutex_lock(s_gfx); }
void sbk_gfx_unlock(void) { host_mutex_unlock(s_gfx); }

static void frame_hash(uint32_t frame, const uint32_t *px, int w, int h)
{
    static FILE *out;
    uint64_t hv = 14695981039346656037ull;
    const uint8_t *b = (const uint8_t *)px;
    size_t i, n = (size_t)w * (size_t)h * 4;
    if (!out && !(out = fopen(s_hash, "w")))
        return;
    for (i = 0; i < n; i++)
        hv = (hv ^ b[i]) * 1099511628211ull;
    fprintf(out, "%u %016llx\n", (unsigned)frame, (unsigned long long)hv);
    fflush(out);
}

/* ---- the game's side ------------------------------------------------------------------ */
void DrawCutRange(const void *start, size_t size)
{
    if (!start || !size)
        return;
    if (s_cuts == s_cuts_n) {
        s_cuts_n = s_cuts_n ? s_cuts_n * 2 : 64;
        s_cut = (FrameCut *)realloc(s_cut, s_cuts_n * sizeof *s_cut);
        if (!s_cut) {
            fprintf(stderr, "gfx: out of memory\n");
            exit(1);
        }
    }
    s_cut[s_cuts].start = (const uint8_t *)start;
    s_cut[s_cuts++].size = size;
}

void DrawCut(const void *owner)
{
    DrawCutRange(owner, 1);
}

/* The place for a new list: the oldest that no picture is drawn from and none will be. (Two
 * are drawn from at most, and with the newest that leaves some.) It is nobody's from here on. */
static Frame *frame_place(void)
{
    Frame *f = NULL;
    int i;
    host_mutex_lock(s_places);
    for (i = 0; i < KEPT; i++) {
        Frame *c = &s_kept[i];
        if (!c->users && (!f || c->serial < f->serial))
            f = c;
    }
    f->serial = 0;
    host_mutex_unlock(s_places);
    return f;
}

/* The game's thread. The list and what it points at that is not the pack's are copied: it
 * may be written over after this. */
void MachineFrameDraw(const Gfx *list)
{
    if (!sbk_config.headless || sbk_config.shot_dir || s_hash) {    /* (else nothing would show it) */
        Frame *f = frame_place();
        f->beat = sbk_game_retrace();
        screen_ticks_own(f->seen);
        frame_keep(f, list, s_tween ? s_last : NULL, s_cut, s_cuts);
        host_mutex_lock(s_places);
        f->made = sbk_count();
        f->serial = ++s_serial;
        s_last = f;
        host_mutex_unlock(s_places);
    }
    s_cuts = 0;
    if (sbk_config.headless && getenv("SBK_SIZE_AT")) {
        int w, h;
        size_asked(&w, &h);
        screen_window(w, h);
        sbk_os_lock();
        sbk_touch_size(w, h);
        sbk_os_unlock();
    }
    screen_tick();
}

/* ---- the pictures ---------------------------------------------------------------------- */
/* under s_places: the list of that serial, NULL when it is gone */
static Frame *frame_of(uint32_t serial)
{
    int i;
    for (i = 0; i < KEPT && serial; i++)
        if (s_kept[i].serial == serial)
            return &s_kept[i];
    return NULL;
}

/* under s_places: f, and the one before it if the picture is k of the way from it, are held until
 * picture_draw is done with them. Two of different windows are not blended: the newer is shown */
static Frame *pair_hold(Frame *f, float *k)
{
    Frame *older = *k < 1 ? frame_of(f->serial - 1) : NULL;
    if (older && memcmp(older->seen, f->seen, sizeof f->seen))
        older = NULL;
    if (!older)
        *k = 1;
    else
        older->users++;
    f->users++;
    return older;
}

/* f drawn, k of the way from older, and both let go */
static void picture_draw(Frame *f, Frame *older, float k, int w, int h)
{
    uint64_t t = host_ticks_ns();
    sbk_draw_frame(f, older, k, w, h);
    t = host_ticks_ns() - t;
    host_mutex_lock(s_places);
    f->users--;
    if (older)
        older->users--;
    s_pictures++;
    s_draw_ns += t;
    if (t > s_draw_most)
        s_draw_most = t;
    host_mutex_unlock(s_places);
}

/* whether a picture of this retrace is asked for: --shots DIR --shot-at F1,F2,... */
static int shot_wanted(uint32_t frame)
{
    const char *p = sbk_config.shot_dir ? sbk_config.shot_at : NULL;
    while (p && *p) {
        if ((uint32_t)strtoul(p, NULL, 10) == frame)
            return 1;
        p = strchr(p, ',');
        if (p)
            p++;
    }
    return 0;
}

/* under the renderer's lock: the last picture as a hash, a file, or to a window the renderer
 * does not reach by itself */
static void picture_out(uint32_t frame, int shot, int show)
{
    int w, h;
    const uint32_t *px;
    if (!shot && !show && !s_hash)
        return;
    px = rdr_frame_pixels(&w, &h);
    if (!px || w <= 0)
        return;
    if (s_hash)
        frame_hash(frame, px, w, h);
    if (shot) {
        char path[1024];
        snprintf(path, sizeof path, "%s/frame%05u.png", sbk_config.shot_dir, (unsigned)frame);
        if (!png_write(path, (const uint8_t *)px, w, h, w * 4, PNG_BGRA))
            fprintf(stderr, "gfx: cannot write %s\n", path);
    }
    if (show)
        host_present(px, w, h);
}

/* A run without a window, on the game's thread at each retrace: the newest list, when a picture
 * of it is asked for. (Each is drawn at most once: a hash is wanted at every retrace.) */
void sbk_gfx_present(void)
{
    static uint32_t drawn;
    uint32_t frame = sbk_frame();
    int shot = shot_wanted(frame);
    if (!sbk_config.headless || (!shot && !s_hash) || !s_last)
        return;
    sbk_gfx_lock();
    if (sbk_draw_start()) {
        if (s_last->serial != drawn) {
            const char *e = getenv("SBK_TWEEN_K");
            float k = !s_tween ? 1 : e ? (float)atof(e) : 0.5f;
            Frame *f = s_last, *older;
            int w, h;
            size_asked(&w, &h);
            host_mutex_lock(s_places);
            older = pair_hold(f, &k);
            host_mutex_unlock(s_places);
            picture_draw(f, older, k, w, h);
            drawn = f->serial;
        }
        picture_out(frame, shot, 0);
    }
    sbk_gfx_unlock();
}

/* ---- the moment a picture shows ----------------------------------------------------------- */
#define GAP_MOST 6                  /* retraces between two lists that are still blended */

/* The display's pictures come evenly; the thread that makes them is woken a little early or
 * late. So the time of a picture is counted on from the last by the display's period, which
 * follows what is measured. On a display with no fixed rate it follows that. */
static double picture_time(void)
{
    static double at, period, last;
    double now = (double)sbk_count() * 60.0 / SBK_TICKS_HZ, step = now - last, off;   /* in retraces */
    if (step <= 0)                  /* (the game is paused) */
        return at;
    last = now;
    if (period <= 0)
        period = 1;
    if (step > 0.02 && step < 3)
        period += (step - period) * (fabs(step - period) < period * 0.3 ? 0.05 : 0.2);
    at += period;
    off = now - at;
    if (fabs(off) > 1.5)
        at = now;
    else
        at += off * 0.1;
    return at;
}

/* under s_places: which list a picture at time t (retraces) is of, and how far from the one
 * before; NULL: none yet */
static Frame *frame_at(double t, float *k)
{
    static double behind;           /* how long ago the moment shown is */
    static double late;             /* how long after its retrace a list is there */
    static double period = 1;       /* retraces from one list to the next */
    static double t_last;
    static uint32_t seen;
    Frame *f = s_last, *g;
    double want, x, share;
    int i;
    *k = 1;
    if (!f)
        return NULL;
    if (f->serial != seen) {
        double l = (double)f->made * 60.0 / SBK_TICKS_HZ - f->beat;
        g = frame_of(f->serial - 1);
        if (g && f->beat - g->beat <= GAP_MOST)
            period += ((double)(f->beat - g->beat) - period) * (f->beat - g->beat > period ? 0.5 : 0.25);
        late = l > late ? l : late + (l - late) * 0.02;
        if (late > 3) late = 3;
        if (late < 0) late = 0;
        seen = f->serial;
    }
    if (!s_tween)
        return f;
    /* It is moved gently, as a clock that runs a little slow or fast for a while. When lists come
     * more seldom than before (a scene of 30 ticks) that is soon, or the next is not there yet */
    want = period + late + 0.15;
    share = t - t_last;
    t_last = t;
    share *= want > behind ? 0.15 : 0.04;
    if (behind <= 0 || fabs(want - behind) > 4)
        behind = want;
    else if (share > 0)
        behind += (want - behind) * (share < 1 ? share : 1);
    x = t - behind;
    /* the first list that is not before x, and the one before it */
    g = NULL;
    for (i = 0; i < KEPT; i++) {
        Frame *c = &s_kept[i];
        if (c->serial && (double)c->beat >= x && (!g || c->serial < g->serial))
            g = c;
    }
    if (!g)
        return f;                   /* (the game is late: its last) */
    f = frame_of(g->serial - 1);
    if (!f)
        return g;
    if (g->beat - f->beat > GAP_MOST)
        return x < g->beat ? f : g;
    if (g->beat > f->beat)
        *k = (float)((x - f->beat) / (double)(g->beat - f->beat));
    if (*k <= 0) {                  /* (it is that one) */
        *k = 1;
        return f;
    }
    if (*k > 1)
        *k = 1;
    return g;
}

static int shown_w, shown_h;        /* the window's size at the last picture */

/* The pictures' thread: one for the window, when it takes one. */
static void picture_next(void)
{
    static uint32_t shot_done, shown;
    uint32_t newest, frame;
    int w = 0, h = 0, shot = 0, there;
    float k = 1;
    double t;
    Frame *f, *older = NULL;
    host_mutex_lock(s_places);
    newest = s_last ? s_last->serial : 0;
    host_mutex_unlock(s_places);
    if (!newest) {                  /* before the first list: the window's shape for it */
        host_window_pixels(&w, &h);
        screen_window(w, h);
        host_sleep_ms(2);
        return;
    }
    sbk_gfx_lock();
    there = sbk_draw_start();
    sbk_gfx_unlock();
    if (!there || !host_window_seen()) {    /* nothing of it is on the screen */
        host_sleep_ms(10);
        return;
    }
    if (sbk_os_paused() || (!s_tween && newest == shown)) {    /* the same picture, until the window changes */
        host_window_pixels(&w, &h);
        if (w == shown_w && h == shown_h) {
            host_sleep_ms(sbk_os_paused() ? 10 : 1);
            return;
        }
    }
    if (rdr_presents()) {
        if (!rdr_wait(&w, &h)) {
            host_sleep_ms(5);
            return;
        }
    } else {                        /* (the host shows pixels: they are the window's all the same) */
        host_sleep_ms(8);
        host_window_pixels(&w, &h);
        if (w <= 0 || h <= 0)
            return;
    }
    screen_window(w, h);
    t = picture_time();
    host_mutex_lock(s_places);
    f = frame_at(t, &k);
    if (f)
        older = pair_hold(f, &k);
    host_mutex_unlock(s_places);
    if (!f)
        return;
    shown = f->serial;
    shown_w = w;
    shown_h = h;
    sbk_gfx_lock();
    picture_draw(f, older, k, w, h);
    for (frame = shot_done + 1; sbk_config.shot_dir && frame <= sbk_frame(); frame++)
        shot |= shot_wanted(frame) ? (int)frame : 0;
    shot_done = sbk_frame();
    picture_out(shot ? (uint32_t)shot : sbk_frame(), shot != 0, !rdr_presents());
    sbk_gfx_unlock();
}

#ifdef SBK_PHONE
static _Atomic int s_at_picture;    /* the pictures' thread is somewhere in picture_next */

void sbk_gfx_picture(void)
{
    s_at_picture = 1;
    if (host_window_seen())         /* (asked after that is set: sbk_phone_rests counts on it) */
        picture_next();
    s_at_picture = 0;
    if (!host_window_seen())
        host_sleep_ms(10);
}

void sbk_phone_rests(void)
{
    while (s_at_picture)
        host_sleep_ms(1);
    shown_w = shown_h = 0;          /* a new window has nothing on it, though its size be the same */
}
#else
void sbk_gfx_picture(void) { picture_next(); }
#endif

void sbk_gfx_counts(uint32_t *frames, uint32_t *pictures, uint64_t *ns, uint64_t *most)
{
    host_mutex_lock(s_places);
    *frames = s_serial;
    *pictures = s_pictures;
    *ns = s_draw_ns;
    *most = s_draw_most;
    s_draw_most = 0;
    host_mutex_unlock(s_places);
}
