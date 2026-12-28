/* main.c: the process. Two things it does:
 *   snowboardkids2 --convert OUT   the conversion (os/pack.c), once, when the game is
 *                       built: the cartridge's data (romdata.bin, os/romdata.c) made
 *                       native and written as the pack
 *                       (--convert-pass2 TMP is its second run)
 *   play                in a release, the pack made first if this is the first launch (setup/setup.c);
 *                       the pack loaded, then the game (MainThread, src/system) on a thread
 *                       of its own; the host's own thread runs the window and the
 *                       keyboard until the window is closed, and then waits for the game
 *                       to come to its end. */
#include <stdarg.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "packrt.h"
#include "host.h"
#include "machine.h"
#include "net.h"
#include "plat.h"
#include "sbk_touch.h"
#include "../render/rdr.h"
#ifdef SBK_FIRST_LAUNCH
#include "setup.h"
#endif

#define END_MS 2000             /* how long the game may take to come to its end */

SbkConfig sbk_config;

void MainThread(void);          /* src/system/main_loop.c */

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
            "usage: snowboardkids2 [--headless] [--frames N] [--script FILE]\n"
            "                     [--shots DIR --shot-at F1,F2,...]\n"
#ifndef SBK_FIRST_LAUNCH
            "       snowboardkids2 --convert OUT   (the cartridge's data, SBK_ROMDATA or romdata.bin, into the game's data)\n"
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

/* whether the game runs on while another window is in front: in a game over the network the others
 * would wait for it. A phone puts the whole program to sleep, there is nothing to run on */
static int goes_on_behind(void)
{
#ifdef SBK_PHONE
    return 0;
#else
    NetView net;
    NetLook(&net);
    return net.phase == NET_IN;
#endif
}

/* ---- what the pause menu asks of the window (its thread) ------------------------------ */
#ifdef SBK_PHONE
s32 MachineWindowKinds(void) { return 0; }
s32 MachineWindowFull(void) { return 1; }
void MachineWindowFullSet(s32 on) { (void)on; }
#else
enum { AS_IT_IS = -1 };
static _Atomic int s_full;              /* the window is full screen, */
static _Atomic int s_full_asked = AS_IT_IS;     /* and is to be */

s32 MachineWindowKinds(void) { return MachineLocalPlayers() > 1; }     /* (SBK_LOCAL_PLAYERS=1: as on a phone) */
s32 MachineWindowFull(void) { return s_full; }

void MachineWindowFullSet(s32 on)
{
    if (sbk_config.headless)
        s_full = on != 0;
    else
        s_full_asked = on != 0;
}

/* the window's thread does it, and keeps how the player left the window for the next time */
static void window_asked(void)
{
    int full = host_window_full(), asked = atomic_exchange(&s_full_asked, AS_IT_IS);
    host_pointer_show(sbk_menu_open());
    if (full != s_full) {
        s_full = full;
        sbk_gfx_full_is(full);
    }
    if (asked != AS_IT_IS)
        host_window_full_set(asked);
}
#endif

void MachineRunEnd(void) { sbk_os_end(); }

/* the window's events until the run ends */
static void window_run(void)
{
    host_event ev;
    while (!sbk_os_finished() && !sbk_os_ending()) {
#ifdef SBK_PHONE
        int unsafe[4];
        host_window_unsafe(unsafe);     /* (the phone may have been turned) */
        sbk_touch_window(unsafe, host_window_dpi());
#else
        window_asked();
#endif
        if (!host_poll_event(&ev, 10))
            continue;
        switch (ev.type) {
        case HOST_EV_CLOSE:
            sbk_os_end();
            break;
        case HOST_EV_FOCUS:             /* in the background: paused, nothing held */
            if (!sbk_scripted() && (ev.down || !goes_on_behind()))      /* (a scripted run goes on there) */
                sbk_os_pause(!ev.down);
            if (!ev.down)
                sbk_input_release();
            break;
        case HOST_EV_KEY:
            sbk_os_lock();
            sbk_input_key(ev.vk, ev.down);
            sbk_os_unlock();
            break;
        case HOST_EV_MOUSE:
            sbk_os_lock();
            if (sbk_menu_open())
                sbk_input_mouse(ev.x, ev.y, ev.down);
            sbk_os_unlock();
            break;
        case HOST_EV_TOUCH:
            sbk_os_lock();
            sbk_touch(ev.vk, ev.down, ev.x, ev.y);
            sbk_os_unlock();
            break;
        }
    }
    sbk_os_end();
    sbk_os_wait(END_MS);
}

#ifdef SBK_PHONE
#define main sbk_main           /* (a phone's system has the program's start for itself: host.h) */
#endif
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
                             AGAIN, "Snowboard Kids 2");
        host_shutdown();
        return 1;
    }
    /* a scripted or headless run is the same every time: it has the default keys, no
       saved games, and new paks that are gone after it, unless a folder is named for them */
    keep = (!sbk_scripted() && !sbk_config.headless) || getenv("SBK_SAVEDIR") || getenv("SBK_HOMEDIR");
    sbk_keys_load(keep ? host_save_dir() : NULL);
    sbk_save_init(keep ? host_save_dir() : NULL);
    sbk_paks_init(keep ? host_save_dir() : NULL);
    sbk_gfx_init(keep ? host_save_dir() : NULL);
    sbk_audio_init();
    if (!sbk_config.headless) {
        if (!host_window_open(640, 360, "Snowboard Kids 2")) {
            fprintf(stderr, "sbk: no window\n");
            host_shutdown();
            return 1;
        }
        rdr_window();
#ifndef SBK_PHONE
        if (sbk_gfx_full())
            host_window_full_set(1);
        s_full = host_window_full();
#endif
    }
    sbk_os_start(MainThread);
    if (sbk_config.headless)
        sbk_os_wait(0xFFFFFFFFu);
    else
        window_run();
    fprintf(stderr, "sbk: %u retraces\n", sbk_frame());
    host_shutdown();
    fflush(NULL);
    /* (the mixer's thread, and a game that did not come to its end, stop here) */
    _Exit(0);
}
