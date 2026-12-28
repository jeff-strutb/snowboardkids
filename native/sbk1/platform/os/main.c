/* main.c: the process. Two things it does:
 *   snowboardkids --convert OUT   the conversion (os/pack.c), once, when the game is
 *                       built: the cartridge's data (romdata.bin, os/romdata.c) made
 *                       native and written as the pack
 *                       (--convert-pass2 TMP is its second run)
 *   play                in a release, the pack made first if this is the first launch (setup/setup.c);
 *                       the pack loaded, then the game (GameRun, src/system) on a thread
 *                       of its own; the host's own thread runs the window and the
 *                       keyboard until the window is closed, and then waits for the game
 *                       to come to its end. */
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "packrt.h"
#include "host.h"
#include "plat.h"
#include "touch.h"
#include "../render/rdr.h"
#ifdef SBK_FIRST_LAUNCH
#include "setup.h"
#endif

#define END_MS 2000             /* how long the game may take to come to its end */

SbkConfig sbk_config;

void GameRun(void);             /* src/system/main_thread.c */

void sbk_log(const char *fmt, ...)
{
    va_list ap;
    if (!getenv("SBK_LOG"))
        return;
    va_start(ap, fmt);
    vfprintf(stderr, fmt, ap);
    va_end(ap);
}

static void usage(void)
{
    fprintf(stderr,
            "usage: snowboardkids [--headless] [--frames N] [--script FILE]\n"
            "                     [--shots DIR --shot-at F1,F2,...]\n"
#ifndef SBK_FIRST_LAUNCH
            "       snowboardkids --convert OUT   (the cartridge's data, SBK_ROMDATA or romdata.bin, into the game's data)\n"
#else
            "                     [--rom FILE [--go]]\n"
            "  --go        sets up without a window, on the first launch\n"
#endif
            "  --headless  no window, no sound out, as fast as it can\n"
            "  --frames    end after N retraces, 60 a second\n"
            "  --script    the controllers from a file (its form: os/si.c)\n"
            "  --shots     save the frames shown at the retraces --shot-at names as PNGs\n");
    exit(2);
}

/* The window opens as it was left, and what is made of it is kept once it has been so for a
 * second (one being drawn larger, or on its way to the full screen, goes through many sizes),
 * or when the run ends. The size kept is the one it has beside the full screen. */
#define STEADY_NS 1000000000ull
static int s_kept[3];                   /* width, height, whether it fills the screen */

static void window_was(void)
{
    const char *e = getenv("SBK_FULLSCREEN");
    sbk_gfx_window(&s_kept[0], &s_kept[1], &s_kept[2]);
    host_window_was(s_kept[0], s_kept[1], s_kept[2]);
    if (e && *e)                        /* (asked for this once) */
        s_kept[2] = e[0] == '1';
}

static void window_watch(int last)
{
    static int seen[3];
    static uint64_t since;
    int now[3];
    uint64_t t = host_ticks_ns();
    if (!host_window_state(&now[0], &now[1], &now[2]))
        return;
    if (!since) {                       /* as it opened: that is no change */
        since = t;
        memcpy(seen, now, sizeof seen);
        if (!now[2]) {
            s_kept[0] = now[0];
            s_kept[1] = now[1];
        }
        return;
    }
    if (now[2]) {
        now[0] = s_kept[0];
        now[1] = s_kept[1];
    }
    if (memcmp(seen, now, sizeof seen)) {
        memcpy(seen, now, sizeof seen);
        since = t;
    }
    if (!memcmp(s_kept, now, sizeof now) || (!last && t - since < STEADY_NS))
        return;
    memcpy(s_kept, now, sizeof now);
    sbk_gfx_window_keep(now[0], now[1], now[2]);
}

/* what the pause menu asks of the window; -1: nothing */
static volatile int s_full, s_full_asked = -1, s_pointer_asked = -1;
static volatile uint64_t s_full_at;     /* when it was asked: the system takes its time over it */

int sbk_window_full(void) { return s_full; }

void sbk_window_full_set(int on)
{
    s_full_at = host_ticks_ns();
    s_full = on;
    s_full_asked = on;
}

void sbk_window_pointer(int on) { s_pointer_asked = on; }

static void window_asked(void)
{
    int w, h, full, on = s_full_asked;
    if (on >= 0) {
        s_full_asked = -1;
        host_window_full(on);
    } else if (host_ticks_ns() - s_full_at > 2 * STEADY_NS && host_window_state(&w, &h, &full)) {
        s_full = full;
    }
    on = s_pointer_asked;
    if (on >= 0) {
        s_pointer_asked = -1;
        host_window_pointer(on);
    }
}

/* the window's events until the run ends */
static void window_run(void)
{
    host_event ev;
    float scale, safe[4];
    while (!sbk_os_finished() && !sbk_os_ending()) {
        window_watch(0);
        window_asked();
        if (!host_poll_event(&ev, 10))
            continue;
        switch (ev.type) {
        case HOST_EV_CLOSE:
            sbk_os_end();
            break;
        case HOST_EV_FOCUS:             /* in the background: paused, nothing held */
            /* (a scripted run goes on there, and one with others in it, but for a telephone's,
               which may not draw there) */
            if (!sbk_scripted())
                sbk_os_pause(!ev.down && (host_touch(&scale, safe) || !sbk_net_on()));
            if (!ev.down)
                sbk_input_release();
            break;
        case HOST_EV_TOUCH:
            sbk_touch_finger(ev.vk, ev.down, ev.x, ev.y);
            break;
        case HOST_EV_CLICK:
            sbk_touch_click(ev.x, ev.y);
            break;
        case HOST_EV_BACK:
            sbk_touch_back();
            break;
        case HOST_EV_KEY:
            sbk_os_lock();
            sbk_input_key(ev.vk, ev.down);
            sbk_os_unlock();
            break;
        }
    }
    window_watch(1);
    sbk_os_end();
    sbk_os_wait(END_MS);
}

/* (iOS and Android start their apps themselves, and this on a thread: link.sh, -Dmain) */
int main(int argc, char **argv);
int main(int argc, char **argv)
{
    int i, keep;
#ifndef SBK_FIRST_LAUNCH
    const char *convert = NULL;
    int pass2 = 0;
#endif
    for (i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--headless")) sbk_config.headless = 1;
        else if (!strcmp(argv[i], "--frames") && i + 1 < argc) sbk_config.frames = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--script") && i + 1 < argc) sbk_config.script = argv[++i];
        else if (!strcmp(argv[i], "--shots") && i + 1 < argc) sbk_config.shot_dir = argv[++i];
        else if (!strcmp(argv[i], "--shot-at") && i + 1 < argc) sbk_config.shot_at = argv[++i];
#ifndef SBK_FIRST_LAUNCH
        else if (!strcmp(argv[i], "--convert") && i + 1 < argc) convert = argv[++i];
        else if (!strcmp(argv[i], "--convert-pass2") && i + 1 < argc) { convert = argv[++i]; pass2 = 1; }
#else
        else if (!strcmp(argv[i], "--rom") && i + 1 < argc) setup_given = argv[++i];
        else if (!strcmp(argv[i], "--go")) setup_go = 1;
#endif
        else usage();
    }
#ifndef SBK_FIRST_LAUNCH
    if (convert)                        /* no window, no host: the data only */
        return sbk_convert(convert, pass2);
#else                                   /* a release: the data is made the first time, from the player's ROM */
    if (!getenv(SBK_PACK_ENV) && !setup_first_launch())
        return setup_go;                    /* (the player has left; or --go could not set it up) */
#endif
    sbk_os_init();
    host_init(argc, argv);
    if (sbk_config.script)
        sbk_script_load(sbk_config.script);
    if (!sbk_pack_load()) {
#ifdef SBK_FIRST_LAUNCH
        setup_forget();
#define AGAIN "Start the game again: it will be made anew."
#else
#define AGAIN "Build the game again."
#endif
        if (!sbk_config.headless)
            host_message_box("The game's data (" SBK_PACK_NAME ") is missing or damaged. "
                             AGAIN, "Snowboard Kids");
        host_shutdown();
        return 1;
    }
    /* a scripted or headless run is the same every time: it has the default keys and new
       paks that are gone after it, unless a folder is named for them */
    keep = (!sbk_scripted() && !sbk_config.headless) || getenv("SBK_SAVEDIR") || getenv("SBK_HOMEDIR");
    sbk_keys_load(keep ? host_save_dir() : NULL);
    sbk_paks_init(keep ? host_save_dir() : NULL);
    sbk_gfx_init(keep ? host_save_dir() : NULL);
    sbk_audio_init();
    if (!sbk_config.headless) {
        window_was();
        if (!host_window_open(640, 360, sbk_scripted() ? "Snowboard Kids (scripted test)" : "Snowboard Kids")) {
            fprintf(stderr, "sbk: no window\n");
            host_shutdown();
            return 1;
        }
        rdr_window();
    }
    sbk_os_start(GameRun);
    if (sbk_config.headless)
        sbk_os_wait(0xFFFFFFFFu);
    else
        window_run();
    sbk_net_end();
    fprintf(stderr, "sbk: %u retraces\n", sbk_frame());
    host_shutdown();
    fflush(NULL);
    /* (the mixer's thread, and a game that did not come to its end, stop here) */
    _Exit(0);
}
