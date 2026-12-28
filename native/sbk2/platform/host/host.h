/* host.h: what each operating system supplies under the platform layer (os, gfx,
 * audio, render).
 *
 *   host/posix    time, threads and files (macOS, Linux)
 *   host/win32    the same on Windows
 *   host/null     no window, no input, no sound (--headless runs, the conversion)
 *   host/macos    a Cocoa window, keyboard and game controllers, Core Audio
 *   host/windows  a Win32 window and keyboard, WASAPI
 *   host/linux    window, keyboard and sound over SDL 3
 *   host/ios      a UIKit view, touches, game controllers, the phone's motor, Core Audio
 *   host/android  an activity, touches and sound; game controllers as host/sdl
 *   host/sdl      game controllers through SDL 3 (host/windows, host/linux, host/android)
 *
 * Environment, for all of them:
 *   SBK_SAVEDIR     the save folder
 *   SBK_RESDIR      the folder of the program's own files
 *   SBK_FULLSCREEN  1: the window opens full screen
 *   SBK_NOACTIVATE  1: the window opens without taking the focus */
#ifndef SBK_HOST_H
#define SBK_HOST_H

#include <stdint.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/* ---- time ----------------------------------------------------------------------- */
uint64_t host_ticks_ns(void);                 /* monotonic, arbitrary origin */
void     host_sleep_ms(uint32_t ms);

/* ---- threads and synchronisation ------------------------------------------------ */
typedef struct host_mutex  host_mutex;        /* recursive */
typedef struct host_cond   host_cond;
typedef struct host_thread host_thread;

host_mutex  *host_mutex_new(void);
void         host_mutex_lock(host_mutex *m);
void         host_mutex_unlock(host_mutex *m);
host_cond   *host_cond_new(void);
/* 0 when signalled, 1 on timeout; timeout_ms 0xFFFFFFFF waits for ever */
int          host_cond_wait(host_cond *c, host_mutex *m, uint32_t timeout_ms);
void         host_cond_broadcast(host_cond *c);
host_thread *host_thread_start(void *(*fn)(void *), void *arg);
/* the calling thread keeps time for the game (paces frames, feeds the sound): ask the
 * system to wake it on time */
void         host_thread_interactive(void);

/* ---- files ----------------------------------------------------------------------- */
int         host_mkdir(const char *path);     /* nonzero when it is there */
/* from takes to's name, replacing a file there (as POSIX rename does; the Windows C
 * runtime's rename will not): nonzero when done */
int         host_rename(const char *from, const char *to);
/* the player's saves and settings: ~/Library/Application Support/Snowboard Kids 2,
 * $XDG_DATA_HOME/Snowboard Kids 2 (~/.local/share), %APPDATA%\Snowboard Kids 2 */
const char *host_save_dir(void);
/* a release on a computer has them beside the game (setup/saves.c), and this is the folder named above */
const char *host_old_save_dir(void);
/* where the program's own files are: a macOS app's Resources, else the executable's
 * folder */
const char *host_resource_dir(void);

/* ---- window and keyboard ---------------------------------------------------------- */
enum {
    HOST_EV_NONE,
    HOST_EV_KEY,          /* vk (a Win32 virtual key), down */
    HOST_EV_FOCUS,        /* down: 1 gained, 0 lost */
    HOST_EV_CLOSE,        /* the window is to be closed, or the program to quit */
    HOST_EV_MOUSE,        /* the pointer moved in the window or, down, its first button was pressed there:
                             x, y where, in the window's pixels */
    HOST_EV_TOUCH         /* a finger (host/ios, host/android): vk which one, any number that stays its
                             own while it is down; down as below; x, y where, in the window's pixels */
};
enum { HOST_TOUCH_UP, HOST_TOUCH_DOWN, HOST_TOUCH_MOVED };
typedef struct host_event {
    int type;
    int vk, down;
    float x, y;
} host_event;

/* a window that opens at width x height points or up to twice that, and takes any size
 * and shape after: the picture is drawn for the one it has */
int  host_window_open(int width, int height, const char *title);
void host_window_close(void);
/* the next event, waiting up to wait_ms for one; 1 if *ev was filled */
int  host_poll_event(host_event *ev, uint32_t wait_ms);
void host_message_box(const char *text, const char *caption);
/* what a GPU renderer draws into: the window's HWND on Windows, its CAMetalLayer on
 * macOS and iOS, its SDL_Window on Linux, its ANativeWindow on Android; NULL without a window */
void *host_window_handle(void);
/* the window's drawing area in pixels, the layer kept to it on macOS (0 x 0 without a
 * window) */
void host_window_pixels(int *w, int *h);
/* 0: nothing of the window is on the screen (minimised, or all behind others) */
int  host_window_seen(void);
#ifndef SBK_PHONE
/* the whole screen or a window; the player may change it by himself too (F11, the window's own
 * button). Both on the thread that keeps the window, and the first may lag behind the second */
int  host_window_full(void);
void host_window_full_set(int on);
/* the mouse's pointer over the window: hidden until this is asked for (the same thread) */
void host_pointer_show(int on);
#endif
/* a finished frame of ARGB pixels (0xAARRGGBB), top row first, for the window */
void host_present(const uint32_t *argb, int w, int h);

/* ---- phones and tablets (host/ios, host/android; the others have no touch screen, and
 * platform/os/touch.c does without these there) ------------------------------------------ */
/* Built with SBK_PHONE. The program's main is sbk_main there, which the host calls once its
 * window can be opened, on the thread that is to keep the window: the one that calls
 * host_poll_event from then on.
 *
 * Into the background: HOST_EV_FOCUS 0, and before the system is told that the program is
 * ready for it, host_window_seen says 0 and sbk_phone_rests() has returned: then no picture
 * is being drawn and none will be. Back: host_window_seen 1 and HOST_EV_FOCUS 1. A window
 * that the system took away meanwhile and gives back is told to the renderer by
 * rdr_window_gone() and rdr_window(). */
#ifdef SBK_PHONE
int  sbk_main(int argc, char **argv);   /* platform/os/main.c */
void sbk_phone_rests(void);             /* platform/gfx/gfx.c: returns when no picture is being drawn */
#endif
/* how much of the window's edges, in pixels, is under a camera, a rounded corner or the
 * system's own bars: left, top, right, bottom. The picture goes there, no button does */
void host_window_unsafe(int edges[4]);
/* the window's pixels to an inch, for buttons of a finger's size (0: not known) */
float host_window_dpi(void);
/* the phone's own motor, held until changed; 1 when it has one */
int  host_body_rumble(int on);

/* ---- sound out --------------------------------------------------------------------- */
/* the callback fills frames of interleaved stereo float */
typedef void (*host_audio_fn)(float *lr, int frames, void *user);
int  host_audio_open(int rate, host_audio_fn fn, void *user);
void host_audio_close(void);

/* ---- game controllers --------------------------------------------------------------- */
/* Up to four, in the order they were connected: each keeps its place until it is pulled,
 * and one that comes takes the first free place.
 *   x, y     left stick, -1..1, y positive downward
 *   rx, ry   right stick, likewise
 *   buttons  0 A  1 B  2 X  3 Y  4 LB  5 RB  6 view  7 menu  8 L3  9 R3
 *            10 LT  11 RT (past half)  12-15 d-pad up/right/down/left
 * The buttons are named by where they are on an Xbox pad: A is the lowest of the four. */
#define HOST_PADS 4
typedef struct host_pad {
    float    x, y;
    float    rx, ry;
    unsigned buttons;
} host_pad;
int host_pad_there(int i);              /* 1 while the i-th place has one */
int host_pad_read(int i, host_pad *p);  /* the same; its state, at rest when there is none */
int host_pad_rumble(int i, int on);     /* its motor, held until changed; 1 when it has one */
int host_pad_name(int i, char *name, int size);     /* its maker's name for it; 0 when there is none */

/* ---- process ------------------------------------------------------------------------- */
void host_init(int argc, char **argv);
void host_shutdown(void);               /* the sound, the motors and the window closed */

#ifdef __cplusplus
}
#endif
#endif
