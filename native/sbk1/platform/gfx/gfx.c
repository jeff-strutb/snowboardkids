/* gfx.c: the game's frames kept as it makes them (frames.c), and the pictures drawn from them
 * (drawer.c): in a window one each time the display takes one, on a thread of their own;
 * without one, those that are asked for as a picture file or a hash.
 *
 * The game makes 30 or 60 frames a second by its own clock, the display shows as many pictures
 * as it does. So a picture is not a frame: it is the game at a moment of its clock, between two
 * frames most of the time, and what moves is drawn where it is then. That moment is as long ago
 * as it takes for the frame after it to be there already: the time between two frames and what
 * the game needs to make one. It goes on evenly with the display, whatever the rates are. A
 * display that takes just one picture for each frame shows the frames themselves, at once.
 *
 * Settings: display.cfg in the save folder, or the environment, which goes before it:
 *   original 1   SBK_ORIGINAL=1   the console's picture, 4 to 3 with its border, in any window
 *   tween 0      SBK_TWEEN=0      each of the game's frames shown as it is, nothing between
 *   fps 1                           the pictures drawn a second are told (the pause menu's)
 *   window 1280 720, fullscreen 0   as the window was last (written by the game)
 * For checks without a window: SBK_SIZE=1920x1080 (pixels) or SBK_SCALE=3 (times 320 by 240),
 * SBK_TWEEN=1 with SBK_TWEEN_K=0.5 (pictures that far from the frame before to the last).
 * For checks of the pace: SBK_DISPLAY=60 (a display of that rate), SBK_PACELOG=FILE. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "plat.h"
#include "machine.h"
#include "tick.h"
#include "drawer.h"
#include "frames.h"
#include "host.h"
#include "../render/rdr.h"
#include "../render/rdr_batch.h"
#include "../render/png.h"

int gx_fills = 1;

static host_mutex *s_gfx;           /* the drawer and the renderer: held while a picture is drawn */
static host_mutex *s_ring;          /* the frames below, held for moments only: the game never waits for a
                                       drawing (it takes s_gfx, always before this, only when no picture
                                       was made of the last KEPT frames) */

#define GAP_MOST 6                  /* retraces between two frames that are still blended */
#define KEPT 8                      /* frames kept: the two a picture is made of, and those the display is behind */
static Frame s_kept[KEPT];
static Frame *s_last;               /* the newest */
static uint32_t s_serial;
static uint32_t s_low;              /* a picture is being drawn of frames from this one on; 0: none is */
static int s_tween = -1;            /* 1: pictures between the frames; -1: where there is a window */
static volatile int s_win_w, s_win_h;  /* the pictures' size, pixels */

/* counted for SBK_STATS */
static uint32_t s_pictures;
static uint64_t s_draw_ns, s_draw_most;

/* SBK_FRAMEHASH=FILE: each retrace, the frame shown as a hash of its pixels (a line of
 * "frame hash"), so that two builds that draw the same write the same file */
static const char *s_hash;

static char s_path[1100];           /* display.cfg; empty: no settings are kept */
static int s_was_w, s_was_h, s_was_full;    /* the window as it has it */
static int s_fps;                   /* the pictures a second are shown */
static host_mutex *s_file;          /* display.cfg while it is written: two threads do */

/* display.cfg: lines of a name and a number, the window's of two */
static void settings_read(const char *dir)
{
    char line[256], name[16];
    int v, h, n;
    FILE *f;
    if (!dir)
        return;
    snprintf(s_path, sizeof s_path, "%s/display.cfg", dir);
    if (!(f = fopen(s_path, "r"))) {
        if ((f = fopen(s_path, "w")) != NULL) {
            fputs("# original 1: the console's picture, 4 to 3 and with its border, in any window\n"
                  "# original 0: the picture fills the window\n"
                  "original 0\n"
                  "# tween 1: moves at the display's rate; tween 0: each of the game's frames as it is\n"
                  "tween 1\n", f);
            fclose(f);
        }
        return;
    }
    while (fgets(line, sizeof line, f)) {
        h = 0;
        if (line[0] == '#' || (n = sscanf(line, "%15s %d %d", name, &v, &h)) < 2)
            continue;
        if (!strcmp(name, "original"))
            gx_fills = !v;
        else if (!strcmp(name, "tween"))
            s_tween = v != 0;
        else if (!strcmp(name, "fullscreen"))
            s_was_full = v != 0;
        else if (!strcmp(name, "fps"))
            s_fps = v != 0;
        else if (!strcmp(name, "window") && n == 3) {
            if (v >= 64 && h >= 64 && v <= 16384 && h <= 16384) {
                s_was_w = v;
                s_was_h = h;
            }
        } else
            fprintf(stderr, "sbk: %s: not understood: %s", s_path, line);
    }
    fclose(f);
}

/* a scripted or headless run is the same every time: it takes no window from the last one
 * and leaves none to the next */
static int window_kept(void) { return s_path[0] && !sbk_scripted() && !sbk_config.headless; }

void sbk_gfx_window(int *w, int *h, int *full)
{
    int kept = window_kept();
    *w = kept ? s_was_w : 0;
    *h = kept ? s_was_h : 0;
    *full = kept && s_was_full;
}

/* what the game itself sets written anew; what else display.cfg says stays */
static void settings_write(void)
{
    static const char *const own[] = { "window ", "fullscreen ", "fps ", "# window", "# fps" };
    char text[8192], *line, *end;
    size_t n = 0, i;
    FILE *f;
    if (!s_path[0])
        return;
    if ((f = fopen(s_path, "r")) != NULL) {
        n = fread(text, 1, sizeof text - 1, f);
        fclose(f);
    }
    if (n == sizeof text - 1)                       /* (not a file of ours) */
        return;
    text[n] = 0;
    if (!(f = fopen(s_path, "w")))
        return;
    for (line = text; *line; line = end) {
        end = strchr(line, '\n');
        end = end ? end + 1 : line + strlen(line);
        for (i = 0; i < sizeof own / sizeof own[0] && strncmp(line, own[i], strlen(own[i])); i++)
            ;
        if (i == sizeof own / sizeof own[0]) {
            fwrite(line, 1, (size_t)(end - line), f);
            if (end[-1] != '\n')
                fputc('\n', f);
        }
    }
    fputs("# window: its width and height when it was last open; fullscreen 1: it filled the screen\n", f);
    if (s_was_w > 0 && s_was_h > 0)
        fprintf(f, "window %d %d\n", s_was_w, s_was_h);
    fprintf(f, "fullscreen %d\n", s_was_full);
    fprintf(f, "# fps 1: the pictures drawn a second are shown\nfps %d\n", s_fps);
    fclose(f);
}

void sbk_gfx_window_keep(int w, int h, int full)
{
    if (!window_kept())
        return;
    host_mutex_lock(s_file);
    s_was_w = w;
    s_was_h = h;
    s_was_full = full;
    settings_write();
    host_mutex_unlock(s_file);
}

int sbk_gfx_fps(void) { return s_fps; }

void sbk_gfx_fps_set(int on)
{
    host_mutex_lock(s_file);
    s_fps = on;
    settings_write();
    host_mutex_unlock(s_file);
}

/* counted over half a second at a time */
s32 MachineFps(void)
{
    static uint64_t since;
    static uint32_t before;
    static int fps;
    uint64_t now = sbk_count();
    uint32_t pictures;
    if (!s_fps)
        return -1;
    host_mutex_lock(s_ring);
    pictures = s_pictures;
    host_mutex_unlock(s_ring);
    if (now - since >= SBK_TICKS_HZ / 2) {
        if (now - since < 2 * (uint64_t)SBK_TICKS_HZ)      /* (else it was not shown until now) */
            fps = (int)(((uint64_t)(pictures - before) * SBK_TICKS_HZ + (now - since) / 2) / (now - since));
        since = now;
        before = pictures;
    }
    return fps;
}

/* the pictures' size without a window */
static void size_asked(int *w, int *h)
{
    const char *e = getenv("SBK_SIZE");
    if (e && sscanf(e, "%dx%d", w, h) == 2 && *w > 0 && *h > 0 && *w <= 16384 && *h <= 16384)
        return;
    rdr_target_size(0, 0, FRAME_W, FRAME_H, w, h);
}

void sbk_gfx_init(const char *dir)
{
    const char *e;
    int w, h;
    s_gfx = host_mutex_new();
    s_ring = host_mutex_new();
    s_file = host_mutex_new();
    s_hash = getenv("SBK_FRAMEHASH");
    if (s_hash && !*s_hash)
        s_hash = NULL;
    settings_read(dir);
    if ((e = getenv("SBK_ORIGINAL")) != NULL && *e)
        gx_fills = !atoi(e);
    if ((e = getenv("SBK_TWEEN")) != NULL && *e)
        s_tween = atoi(e) != 0;
    if (s_tween < 0)
        s_tween = !sbk_config.headless;
    size_asked(&w, &h);
    s_win_w = w;
    s_win_h = h;
}

void sbk_gfx_size(int *w, int *h)
{
    *w = s_win_w;
    *h = s_win_h;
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
static Frame *frame_oldest(void)
{
    Frame *f = NULL;
    int i;
    for (i = 0; i < KEPT; i++) {
        if (!s_kept[i].serial)
            return &s_kept[i];
        if (!f || s_kept[i].serial < f->serial)
            f = &s_kept[i];
    }
    return f;
}

/* The place for a new frame: the oldest's. One that no picture was made of still hands on
 * what its list sets. */
static Frame *frame_place(void)
{
    Frame *f;
    int free;
    host_mutex_lock(s_ring);
    f = frame_oldest();
    free = !f->serial || (f->has_state && (!s_low || f->serial < s_low));
    if (free)
        f->serial = 0;
    host_mutex_unlock(s_ring);
    if (free)
        return f;
    sbk_gfx_lock();                             /* (no picture is being drawn now) */
    host_mutex_lock(s_ring);
    f = frame_oldest();
    if (f->serial)
        sbk_frame_skip(f);
    f->serial = 0;
    host_mutex_unlock(s_ring);
    sbk_gfx_unlock();
    return f;
}

/* How long the frame begun at that retrace stays the last: a tick (tick.h), or more while the
 * game draws only some of its ticks: then as long as the two before it did. */
static uint32_t frame_lasts(uint32_t retrace)
{
    static uint32_t last, gap;
    static s32 hz;
    uint32_t tick = (uint32_t)(60 / tick_hz), now = retrace - last, lasts = tick;
    if (hz == tick_hz && now == gap && now > tick && now <= GAP_MOST)
        lasts = now;
    hz = tick_hz;
    gap = now;
    last = retrace;
    return lasts;
}

/* The game's thread. The list and what it points at that is not the pack's are copied: it
 * may be written over after this. */
void MachineFrameDraw(const Gfx *list)
{
    Frame *f;
    if (sbk_config.headless && !sbk_config.shot_dir && !s_hash)
        return;                                 /* (nothing would show it) */
    f = frame_place();
    f->retrace = sbk_game_retrace();
    f->lasts = frame_lasts(f->retrace);
    frame_keep(f, list, s_tween ? s_last : NULL);
    host_mutex_lock(s_ring);
    f->has_state = 0;
    f->made = sbk_count();
    f->serial = ++s_serial;
    s_last = f;
    host_mutex_unlock(s_ring);
}

void MachinePictureEdges(s32 *left, s32 *top, s32 *right, s32 *bottom)
{
    float seen[4] = { 0, 0, FRAME_W, FRAME_H };
    if (gx_fills)
        sbk_picture_seen(s_win_w, s_win_h, seen);
    *left = (s32)floorf(seen[0]);
    *top = (s32)floorf(seen[1]);
    *right = (s32)ceilf(seen[2]);
    *bottom = (s32)ceilf(seen[3]);
}

void MachineViewOpens(f32 *across, f32 *down)
{
    float seen[4];
    *across = *down = 1;
    if (!gx_fills)
        return;
    sbk_picture_seen(s_win_w, s_win_h, seen);
    *across = (seen[2] - seen[0]) / SHOWN_W;
    *down = (seen[3] - seen[1]) / SHOWN_H;
}

/* ---- the pictures ---------------------------------------------------------------------- */
/* under s_ring: the frame of that serial, NULL when it is gone */
static Frame *frame_of(uint32_t serial)
{
    int i;
    for (i = 0; i < KEPT && serial; i++)
        if (s_kept[i].serial == serial)
            return &s_kept[i];
    return NULL;
}

/* under s_ring: the first frame before f that no picture was made of, NULL when there is none */
static Frame *frame_passed(const Frame *f)
{
    Frame *first = NULL;
    int i;
    for (i = 0; i < KEPT; i++) {
        Frame *g = &s_kept[i];
        if (g->serial && g->serial < f->serial && !g->has_state && (!first || g->serial < first->serial))
            first = g;
    }
    return first;
}

/* under s_ring: a picture of f is to be drawn: it, the one before and those passed stay */
static void frames_hold(const Frame *f)
{
    const Frame *g = frame_passed(f);
    s_low = f->serial > 1 ? f->serial - 1 : 1;
    if (g && g->serial < s_low)
        s_low = g->serial;
}

/* under s_gfx: f drawn, k of the way from the one before it; it is held (frames_hold) */
static void picture_draw(Frame *f, float k, int w, int h)
{
    uint64_t t = host_ticks_ns();
    Frame *older, *g;
    if (!sbk_draw_start())
        return;
    host_mutex_lock(s_ring);
    older = k < 1 ? frame_of(f->serial - 1) : NULL;
    host_mutex_unlock(s_ring);
    for (;;) {
        host_mutex_lock(s_ring);
        g = frame_passed(f);
        host_mutex_unlock(s_ring);
        if (!g)
            break;
        sbk_frame_skip(g);
    }
    sbk_draw_frame(f, older, k, w, h);
    t = host_ticks_ns() - t;
    host_mutex_lock(s_ring);
    s_low = 0;
    s_pictures++;
    s_draw_ns += t;
    if (t > s_draw_most)
        s_draw_most = t;
    host_mutex_unlock(s_ring);
}

/* whether a picture of this frame is asked for: --shots DIR --shot-at F1,F2,... */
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

/* under s_gfx: the last picture as a hash, a file, or to a window the renderer does not
 * reach by itself */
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

/* A run without a window, at each retrace: the newest frame, when a picture of it is asked
 * for. (Each is drawn at most once: a hash is wanted at every retrace.) */
void sbk_gfx_present(void)
{
    static uint32_t drawn;
    uint32_t frame = sbk_frame();
    int shot = shot_wanted(frame);
    if (!sbk_config.headless || (!shot && !s_hash))
        return;
    sbk_gfx_lock();
    if (s_last && s_last->serial != drawn) {
        const char *e = getenv("SBK_TWEEN_K");
        int w, h;
        size_asked(&w, &h);
        frames_hold(s_last);
        picture_draw(s_last, !s_tween || s_last->cut ? 1 : e ? (float)atof(e) : 0.5f, w, h);
        drawn = s_last->serial;
    }
    if (s_last)                                 /* (none before the first is finished) */
        picture_out(frame, shot, 0);
    sbk_gfx_unlock();
}

/* ---- the moment a picture shows ----------------------------------------------------------- */
#define SPARE 0.15                  /* retraces a frame may come later than any did of late */

/* counted for SBK_STATS: how long after its tick the game is seen, in retraces */
static double s_delay, s_delay_most;

/* the clock, in retraces */
static double now_retraces(void) { return (double)sbk_count() * 60.0 / SBK_TICKS_HZ; }

/* The display's pictures come evenly; the thread that makes them is woken a little early or
 * late. So the time of a picture is counted on from the last by the display's period, which
 * follows what is measured. On a display with no fixed rate it follows that.
 * every: the display's period, retraces */
static double picture_time(double *every)
{
    static double at, period, last;
    double now = now_retraces(), step = now - last, off;
    *every = period > 0 ? period : 1;
    if (step <= 0)                  /* (the game is paused) */
        return at;
    last = now;
    if (period <= 0)
        period = 1;
    if (step < 3)                   /* (all of them: two at once follow one that was late) */
        period += (step - period) * 0.05;
    at += period;
    off = now - at;
    if (fabs(off) > 1.5)
        at = now;
    else
        at += off * 0.1;
    *every = period;
    return at;
}

/* Under s_ring, where the display takes one picture for each frame: the frame after the
 * one shown last, as it is. When it is not there yet the last stays. When more are waiting
 * than needed, one is left out now and then: after a second, or sooner when there are several,
 * as after a change from 30 ticks to 60. first: pictures were blended until now */
static Frame *frame_next(uint32_t last, int first)
{
    static int spare;
    Frame *f = frame_of(last + 1), *newest = s_last;
    uint32_t waiting = f ? newest->serial - f->serial : 0;
    if (first)
        spare = 0;
    if (!f || waiting > 4) {
        spare = 0;
        return newest;
    }
    if (f == newest || now_retraces() - (double)newest->made * 60.0 / SBK_TICKS_HZ < 0.1) {
        spare = 0;
        return f;
    }
    if (++spare < (waiting > 1 ? 6 : 60))
        return f;
    spare = 0;
    return frame_of(last + 2);
}

/* Under s_ring: which frame a picture at time t (retraces) is of, and how far from the one
 * before; every: the display's period; NULL: none yet.
 *
 * A frame is there some time after its retrace. From then on the picture goes from the one
 * before to it, for as long as it lasts, and is there when the next comes. So nothing jumps
 * when the frames get longer or shorter: at 30 ticks a second that takes two retraces, at 60
 * one. */
static Frame *frame_at(double t, double every, float *k)
{
    static double late;             /* how long after its retrace a frame is there */
    static double before;           /* the last x */
    static uint32_t seen, last, whole, lasts;     /* whole: the last frame shown as it is, one to a picture */
    static int even;                /* over 0: one picture for each frame */
    Frame *f = s_last, *g;
    double x, ratio;
    int i;
    *k = 1;
    if (!f)
        return NULL;
    if (f->serial != seen) {
        double l = (double)f->made * 60.0 / SBK_TICKS_HZ - f->retrace;
        late += (l - late) * (l > late ? 0.25 : 0.02);        /* (one that comes late alone holds up nothing) */
        if (late > 3) late = 3;
        if (late < 0) late = 0;
        seen = f->serial;
    }
    if (!s_tween)
        return f;
    ratio = every / f->lasts;
    if (f->lasts != lasts)          /* the rate of the ticks changed: at once */
        even = fabs(ratio - 1) < 0.045 ? 10 : -30;
    else if (fabs(ratio - 1) < 0.03)
        even = even < 0 ? even + 1 : 10;
    else if (fabs(ratio - 1) > 0.06)
        even = even > 0 ? even - 1 : -30;
    lasts = f->lasts;
    if (even > 0) {
        f = frame_next(last ? last : f->serial - 1, whole != last);
        last = whole = f->serial;
        return f;
    }
    x = t - late - SPARE;
    if (x < before && x > before - 3)
        x = before;                 /* (never back) */
    before = x;
    /* the last frame that is not after x */
    g = NULL;
    for (i = 0; i < KEPT; i++) {
        Frame *c = &s_kept[i];
        if (c->serial && (double)c->retrace <= x && (!g || c->serial > g->serial))
            g = c;
    }
    if (!g)                         /* (none is: the oldest there is) */
        for (i = 0; i < KEPT; i++)
            if (s_kept[i].serial && (!g || s_kept[i].serial < g->serial))
                g = &s_kept[i];
    if (g->serial <= whole && frame_of(whole))      /* (it was shown whole already) */
        return frame_of(whole);
    last = g->serial;
    f = frame_of(g->serial - 1);
    if (!f || g->cut || g->retrace - f->retrace > GAP_MOST)
        return g;
    *k = (float)((x - g->retrace) / g->lasts);
    if (*k < 0.75f)                 /* (not yet shown nearly as it is) */
        last = f->serial;
    if (*k <= 0) {                  /* (it is the one before) */
        *k = 1;
        return f;
    }
    if (*k > 1)
        *k = 1;
    return g;
}

/* under s_ring: a picture of f goes to the display: what it shows of the game is that old */
static void delay_count(const Frame *f, float k)
{
    static FILE *log;
    static int on = -1;
    const Frame *g = k < 1 ? frame_of(f->serial - 1) : NULL;
    double at = g ? g->retrace + (double)(f->retrace - g->retrace) * k : f->retrace, d = now_retraces() - at;
    if (on < 0) {                   /* SBK_PACELOG=FILE: each picture: the time, the moment it shows (retraces) */
        const char *e = getenv("SBK_PACELOG");
        on = e && *e && (log = fopen(e, "w")) != NULL;
    }
    if (on)
        fprintf(log, "%.3f %.3f\n", now_retraces(), at);
    s_delay += d;
    if (d > s_delay_most)
        s_delay_most = d;
}

/* SBK_DISPLAY=60: as if the display took that many pictures a second (for checks) */
static void display_wait(void)
{
    static double hz = -1;
    static uint64_t next;
    uint64_t now = host_ticks_ns();
    if (hz < 0)
        hz = getenv("SBK_DISPLAY") ? atof(getenv("SBK_DISPLAY")) : 0;
    if (hz <= 0)
        return;
    if (!next || now > next + 100000000ull)
        next = now;
    while ((now = host_ticks_ns()) < next)
        if (next - now > 300000ull)     /* (a thread that waits busily loses its place in the system) */
            host_sleep_ms(1);
    next += (uint64_t)(1e9 / hz);
}

/* The pictures' thread: one for the window, when it takes one. */
void sbk_gfx_picture(void)
{
    static uint32_t shot_done, shown;
    static int shown_w, shown_h;
    uint32_t frame;
    int w = 0, h = 0, shot = 0, here, same, presents;
    float k;
    double t, every;
    Frame *f;
    sbk_gfx_lock();
    here = sbk_draw_start();
    host_mutex_lock(s_ring);
    here = here && s_last != NULL;
    same = here && s_last->serial == shown;
    host_mutex_unlock(s_ring);
    sbk_gfx_unlock();
    if (!here) {
        host_sleep_ms(2);
        return;
    }
    if (!host_window_seen()) {      /* nothing of it is on the screen */
        host_sleep_ms(10);
        return;
    }
    if (sbk_os_paused() || (!s_tween && same)) {    /* the same picture, until the window changes */
        host_window_pixels(&w, &h);
        if (w == shown_w && h == shown_h) {
            host_sleep_ms(sbk_os_paused() ? 10 : 1);
            return;
        }
    }
    presents = rdr_presents() && (host_window_handle() != NULL || !getenv("SBK_DISPLAY"));
    display_wait();
    if (presents) {
        if (!rdr_wait(&w, &h)) {
            shown_w = shown_h = 0;      /* (when there is one again it shows nothing yet) */
            host_sleep_ms(5);
            return;
        }
    } else {
        if (!getenv("SBK_DISPLAY"))
            host_sleep_ms(8);
        size_asked(&w, &h);
    }
    t = picture_time(&every);
    s_win_w = w;
    s_win_h = h;
    sbk_gfx_lock();
    host_mutex_lock(s_ring);
    f = frame_at(t, every, &k);
    if (f) {
        delay_count(f, k);
        frames_hold(f);
        shown = f->serial;
    }
    host_mutex_unlock(s_ring);
    if (f) {
        picture_draw(f, k, w, h);
        for (frame = shot_done + 1; sbk_config.shot_dir && frame <= sbk_frame(); frame++)
            shot |= shot_wanted(frame) ? (int)frame : 0;
        shot_done = sbk_frame();
        picture_out(shot ? (uint32_t)shot : sbk_frame(), shot != 0, !presents && host_window_handle() != NULL);
        shown_w = w;
        shown_h = h;
    }
    sbk_gfx_unlock();
}

void sbk_gfx_delay(double *all, double *most)
{
    host_mutex_lock(s_ring);
    *all = s_delay * 1000 / 60;
    *most = s_delay_most * 1000 / 60;
    s_delay_most = 0;
    host_mutex_unlock(s_ring);
}

void sbk_gfx_counts(uint32_t *frames, uint32_t *pictures, uint64_t *ns, uint64_t *most)
{
    host_mutex_lock(s_ring);
    *frames = s_serial;
    *pictures = s_pictures;
    *ns = s_draw_ns;
    *most = s_draw_most;
    s_draw_most = 0;
    host_mutex_unlock(s_ring);
}
