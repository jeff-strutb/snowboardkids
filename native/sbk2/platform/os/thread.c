/* thread.c: the game's run: its thread, the beat of 60 a second it goes by, the clock, the
 * mixer's tick and the sound's lock (include/machine.h, sbk_os.h).
 *
 * The game runs on one thread of its own (MainThread); the host's own thread keeps
 * the window and the keyboard. The beat, which the console's display gave (a retrace, it is
 * called here), has a thread too: 60 times a second it lets the game's wait for its next tick
 * go. What is seen is drawn by a third, at the rate of the real display (gfx/gfx.c), and the
 * game's time does not depend on it. The mixer is a fourth, woken every tick the sound sets.
 * The clock is the host's, counted in the console counter's ticks; while the window is in the
 * background it stands still, and with it the beat, the game and the mixer.
 *
 * Without a window (--headless) there is no beat's thread and time is not the
 * host's: a retrace comes whenever the game waits for one, the clock moves on by a
 * sixtieth of a second with it, and the game goes on once the mixer has done the
 * ticks it owes. So a scripted run is the same every time, and as fast as it can be. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "host.h"
#include "machine.h"
#include "plat.h"

#define TICKS_HZ ((uint64_t)SBK_TICKS_HZ)
#define RETRACE_HZ 60
#define NS 1000000000ull
#define RETRACES_KEPT 2             /* so many wait for a game that was busy */
#define FOR_EVER 0xFFFFFFFFu

static host_mutex *G;               /* all that follows, and the input */
static host_cond *s_changed;        /* a retrace came, the mixer rests, or something ended */
static host_mutex *s_sound;         /* the sound's state */
static uint64_t s_t0;               /* host ns at tick 0, moved on while paused */
static uint64_t s_stopped;          /* host ns when the clock stopped, while it is stopped */
static _Atomic int s_paused;        /* these three are also read without it */
static _Atomic uint32_t s_frame;    /* retraces so far */
static uint32_t s_seen;             /* the last retrace the game has had */
static _Atomic int s_ending;        /* the run is to end */
static int s_game_over, s_display_over, s_pictures_over;

volatile int sbk_frames_shown = -1;

void sbk_os_init(void)
{
    G = host_mutex_new();
    s_changed = host_cond_new();
    s_sound = host_mutex_new();
    s_t0 = host_ticks_ns();
}

/* ---- the clock ----------------------------------------------------------------- */
uint64_t sbk_count(void)
{
    uint64_t ns;
    if (sbk_config.headless)
        return (uint64_t)s_frame * TICKS_HZ / RETRACE_HZ;
    host_mutex_lock(G);
    ns = (s_paused ? s_stopped : host_ticks_ns()) - s_t0;
    host_mutex_unlock(G);
    return ns / NS * TICKS_HZ + ns % NS * TICKS_HZ / NS;
}

uint32_t sbk_clock(void) { return (uint32_t)sbk_count(); }
uint32_t sbk_frame(void) { return s_frame; }
uint32_t sbk_game_retrace(void) { return s_seen; }

void sbk_os_pause(int on)
{
    host_mutex_lock(G);
    if (on && !s_paused) {
        s_stopped = host_ticks_ns();
        s_paused = 1;
    } else if (!on && s_paused) {
        s_t0 += host_ticks_ns() - s_stopped;
        s_paused = 0;
    }
    host_cond_broadcast(s_changed);
    host_mutex_unlock(G);
}

int sbk_os_paused(void) { return s_paused; }

void sbk_os_lock(void)   { host_mutex_lock(G); }
void sbk_os_unlock(void) { host_mutex_unlock(G); }

/* ---- the sound's lock ---------------------------------------------------------- */
void MachineSoundLock(void)   { host_mutex_lock(s_sound); }
void MachineSoundUnlock(void) { host_mutex_unlock(s_sound); }

/* ---- the display's thread: the retrace ----------------------------------------- */
/* SBK_STATS: once a second of retraces, how they kept time (the worst gap between two), the
 * ticks the game made, the pictures drawn from them and the time that took, and those the
 * screen showed where the renderer is told */
static void stats(void)
{
    static int on = -1;
    static uint64_t t0, last, worst, spent;
    static uint32_t f0, made0, drawn0;
    static int s0;
    uint64_t now;
    if (on < 0)
        on = getenv("SBK_STATS") != NULL;
    if (!on)
        return;
    now = host_ticks_ns();
    if (last && now - last > worst)
        worst = now - last;
    last = now;
    if (t0 && s_frame - f0 >= RETRACE_HZ) {
        int shown = sbk_frames_shown;
        uint32_t made, drawn;
        uint64_t ns, most;
        double s = (now - t0) / 1e9;
        char sh[40] = "";
        if (shown >= 0)
            snprintf(sh, sizeof sh, ", %.1f shown", (shown - s0) / s);
        sbk_gfx_counts(&made, &drawn, &ns, &most);
        fprintf(stderr, "stats: %u retraces in %.3f s, worst gap %.1f ms; a second: %.1f ticks, "
                        "%.1f pictures%s; drawing %.2f ms avg %.1f max\n",
                s_frame - f0, s, worst / 1e6, (made - made0) / s, (drawn - drawn0) / s, sh,
                drawn != drawn0 ? (ns - spent) / 1e6 / (drawn - drawn0) : 0.0, most / 1e6);
        t0 = 0;
    }
    if (!t0) {
        t0 = now;
        f0 = s_frame;
        s0 = sbk_frames_shown;
        worst = 0;
        sbk_gfx_counts(&made0, &drawn0, &spent, &last);
        last = now;
    }
}

static void retrace(void)
{
    host_mutex_lock(G);
    s_frame++;
    if (sbk_config.frames && s_frame >= (uint32_t)sbk_config.frames)
        s_ending = 1;
    host_mutex_unlock(G);
    sbk_gfx_present();
    stats();
    host_mutex_lock(G);
    host_cond_broadcast(s_changed);
    host_mutex_unlock(G);
}

static void *display_main(void *v)
{
    (void)v;
    host_thread_interactive();
    while (!s_ending) {
        uint64_t next = (uint64_t)(s_frame + 1) * TICKS_HZ / RETRACE_HZ, now = sbk_count();
        if (s_paused) {
            host_sleep_ms(10);
            continue;
        }
        if (now > next + TICKS_HZ / 5) {
            /* the host stalled for more than 200 ms: time stood still meanwhile,
               rather than racing to catch up */
            host_mutex_lock(G);
            s_t0 += (now - next) * NS / TICKS_HZ;
            host_mutex_unlock(G);
            continue;
        }
        if (now < next) {
            uint32_t ms = (uint32_t)((next - now) * 1000ull / TICKS_HZ);
            if (ms > 1)
                host_sleep_ms(ms - 1);          /* to within a millisecond, */
            else
                while (sbk_count() < next && !s_paused)     /* then waited out exactly */
                    ;
            continue;
        }
        retrace();
    }
    host_mutex_lock(G);
    s_display_over = 1;
    host_cond_broadcast(s_changed);
    host_mutex_unlock(G);
    return NULL;
}

/* ---- the pictures' thread ------------------------------------------------------------ */
static void *pictures_main(void *v)
{
    (void)v;
    host_thread_interactive();
    while (!s_ending)
        sbk_gfx_picture();
    host_mutex_lock(G);
    s_pictures_over = 1;
    host_cond_broadcast(s_changed);
    host_mutex_unlock(G);
    return NULL;
}

/* ---- the mixer's tick ----------------------------------------------------------- */
static uint64_t s_tick_len, s_tick_t0, s_tick_done;     /* in the clock's ticks */
static void (*s_mixer)(void *);
static int s_mixer_rests;           /* it waits, and no tick is owed */

/* the mixer's period, counted from now */
void sbk_audio_tick(uint32_t usec)
{
    host_mutex_lock(G);
    s_tick_len = (uint64_t)usec * TICKS_HZ / 1000000ull;
    if (!s_tick_len)
        s_tick_len = 1;
    s_tick_t0 = sbk_count();
    s_tick_done = 0;
    host_mutex_unlock(G);
}

/* under G: a tick is owed */
static int tick_owed(void)
{
    return s_tick_len && (sbk_count() - s_tick_t0) / s_tick_len > s_tick_done;
}

/* the mixer's next tick: the one it is owed, at once; if it ran more than two ticks
 * late, the others are gone. Without a window it has them all. At the end of the run
 * it is held here. */
void sbk_audio_wait(void)
{
    host_mutex_lock(G);
    for (;;) {
        uint64_t now = sbk_count();
        uint32_t ms = 10;
        if (!s_ending && tick_owed()) {
            uint64_t owed = (now - s_tick_t0) / s_tick_len;
            if (!sbk_config.headless && owed > s_tick_done + 2)
                s_tick_done = owed - 2;
            s_tick_done++;
            break;
        }
        s_mixer_rests = 1;
        host_cond_broadcast(s_changed);
        if (s_ending || s_paused || sbk_config.headless || !s_tick_len) {
            host_cond_wait(s_changed, G, s_ending ? FOR_EVER : 100);
        } else {
            ms = (uint32_t)((s_tick_t0 + (s_tick_done + 1) * s_tick_len - now) * 1000ull / TICKS_HZ);
            host_mutex_unlock(G);
            host_sleep_ms(ms ? ms : 1);
            host_mutex_lock(G);
        }
    }
    s_mixer_rests = 0;
    host_mutex_unlock(G);
}

static void *mixer_main(void *v)
{
    (void)v;
    host_thread_interactive();
    s_mixer(NULL);
    return NULL;
}

void sbk_audio_start(void (*mixer)(void *))
{
    s_mixer = mixer;
    host_thread_start(mixer_main, NULL);
}

/* ---- the game's thread ---------------------------------------------------------- */
/* SBK_BEAT: a run without a window keeps to so many retraces a second too (60 when it is no
 * number), for games over the network with each other or with one that has a window */
static void beat_time(void)
{
    static uint64_t beat = 1, next;
    uint64_t now;
    if (beat == 1) {
        const char *e = getenv("SBK_BEAT");
        beat = !e ? 0 : NS / (uint64_t)(atoi(e) > 0 ? atoi(e) : RETRACE_HZ);
    }
    if (!beat)
        return;
    now = host_ticks_ns();
    if (next > now)
        host_sleep_ms((uint32_t)((next - now) / 1000000));
    next = next + beat < now ? now : next + beat;
}

/* The game waits for the next retrace, its next tick. Up to two that came while it was busy are
 * waiting for it, more are gone. */
void MachineTickWait(void)
{
    if (sbk_config.headless) {
        int tries;
        beat_time();
        retrace();
        host_mutex_lock(G);
        s_seen = s_frame;
        /* (a mixer that does not come to rest is not waited for beyond a second) */
        for (tries = 0; s_mixer && !s_ending && (tick_owed() || !s_mixer_rests) && tries < 100; tries++)
            host_cond_wait(s_changed, G, 10);
        host_mutex_unlock(G);
        return;
    }
    host_mutex_lock(G);
    if (s_frame - s_seen > RETRACES_KEPT)
        s_seen = s_frame - RETRACES_KEPT;
    while (!s_ending && s_seen == s_frame)
        host_cond_wait(s_changed, G, FOR_EVER);
    if (s_seen != s_frame)
        s_seen++;
    host_mutex_unlock(G);
}

s32 MachineRunEnds(void) { return s_ending; }

s32 MachineTickRate(void)
{
    static int rate;
    if (!rate) {
        const char *e = getenv("SBK2_TICK");
        rate = e && atoi(e) == 30 ? 1 : 2;
    }
    return rate;
}

static void (*s_run)(void);

static void *game_main(void *v)
{
    (void)v;
    host_thread_interactive();
    s_run();
    host_mutex_lock(G);
    s_ending = 1;
    s_game_over = 1;
    host_cond_broadcast(s_changed);
    host_mutex_unlock(G);
    return NULL;
}

/* the game on a thread of its own, the display's and the pictures' */
void sbk_os_start(void (*run)(void))
{
    s_run = run;
    s_t0 = host_ticks_ns();
    if (sbk_config.headless) {
        s_display_over = s_pictures_over = 1;
    } else {
        host_thread_start(display_main, NULL);
        host_thread_start(pictures_main, NULL);
    }
    host_thread_start(game_main, NULL);
}

void sbk_os_end(void)
{
    host_mutex_lock(G);
    s_ending = 1;
    host_cond_broadcast(s_changed);
    host_mutex_unlock(G);
}

int sbk_os_ending(void) { return s_ending; }

int sbk_os_finished(void)
{
    int r;
    host_mutex_lock(G);
    r = s_game_over && s_display_over && s_pictures_over;
    host_mutex_unlock(G);
    return r;
}

int sbk_os_wait(uint32_t timeout_ms)
{
    uint64_t until = host_ticks_ns() + (uint64_t)timeout_ms * 1000000ull;
    int r;
    host_mutex_lock(G);
    while (!(r = s_game_over && s_display_over && s_pictures_over) && (timeout_ms == FOR_EVER || host_ticks_ns() < until))
        host_cond_wait(s_changed, G, timeout_ms == FOR_EVER ? FOR_EVER : 20);
    host_mutex_unlock(G);
    return r;
}
