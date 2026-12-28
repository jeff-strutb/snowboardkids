/* host.h: what each operating system supplies under the platform layer (os, gfx,
 * audio, render).
 *
 *   host/posix    time, threads and files (macOS, Linux, iOS, Android)
 *   host/win32    the same on Windows
 *   host/null     no window, no input, no sound (--headless runs, the conversion)
 *   host/macos    a Cocoa window, keyboard and game controllers, Core Audio
 *   host/windows  a Win32 window and keyboard, WASAPI
 *   host/linux    window, keyboard and sound over SDL 3
 *   host/sdl      game controllers through SDL 3 (host/windows, host/linux)
 *   host/ios      the iPhone's and iPad's app: UIKit, fingers, Core Audio
 *   host/apple    game controllers through GameController (host/macos, host/ios)
 *   host/android  a native activity: fingers, keys, game controllers, AAudio
 *   host/net      datagrams on the local network, the same file for all of them; and near.c, the
 *                 links to telephones close by (near.h), whose Bluetooth is host/ios and host/android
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
/* the player's saves and settings: ~/Library/Application Support/Snowboard Kids,
 * $XDG_DATA_HOME/Snowboard Kids (~/.local/share), %APPDATA%\Snowboard Kids; the app's own
 * folder on iOS and Android */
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
    HOST_EV_TOUCH,        /* a finger: vk which one, the same until it is lifted; down: HOST_TOUCH_*;
                             x, y: where, in the window's pixels */
    HOST_EV_BACK,         /* the system's Back (Android) */
    HOST_EV_CLICK         /* the pointer's first button: x, y, in the window's pixels. Only while
                             the pointer is seen (host_window_pointer) */
};
enum { HOST_TOUCH_UP, HOST_TOUCH_DOWN, HOST_TOUCH_MOVED,
       HOST_TOUCH_LOST };     /* the system has taken it for itself: it did nothing */
typedef struct host_event {
    int type;
    int vk, down;
    float x, y;
} host_event;

/* a window that opens at width x height points or up to twice that, and takes any size
 * and shape after: the picture is drawn for the one it has */
int  host_window_open(int width, int height, const char *title);
/* before the window is opened: the size it had when the game was last left, in points
 * (0 x 0: not known), and whether it filled the screen. It opens like that, as far as the
 * screen has room; SBK_FULLSCREEN goes before full */
void host_window_was(int width, int height, int full);
/* the window's size in points and whether it fills the screen; 0 without a window */
int  host_window_state(int *width, int *height, int *full);
/* it is to fill the screen, or not to */
void host_window_full(int on);
/* the pointer is seen over the window, or not, as when it opens */
void host_window_pointer(int on);
void host_window_close(void);
/* the next event, waiting up to wait_ms for one; 1 if *ev was filled */
int  host_poll_event(host_event *ev, uint32_t wait_ms);
void host_message_box(const char *text, const char *caption);
/* what a GPU renderer draws into: the window's HWND on Windows, its CAMetalLayer on
 * macOS and iOS, its SDL_Window on Linux; NULL without a window (Android's comes and goes:
 * host/android/host_android.h) */
void *host_window_handle(void);
/* the window's drawing area in pixels, the layer kept to it on macOS (0 x 0 without a
 * window) */
void host_window_pixels(int *w, int *h);
/* 1 when the window is a screen that is played on with the fingers: how many of its pixels
 * are a point (of which a finger's tip covers some 44), and how many at its left, top, right
 * and bottom are under a camera, a round corner or the system's own marks */
int  host_touch(float *scale, float safe[4]);
/* 0: nothing of the window is on the screen (minimised, or all behind others) */
int  host_window_seen(void);
/* a finished frame of ARGB pixels (0xAARRGGBB), top row first, for the window */
void host_present(const uint32_t *argb, int w, int h);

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
int host_pad_rumble(int i, int on);     /* its motor, held until changed; 1 when it has one. In the
                                           first place without one: the telephone's own */
int host_pad_name(int i, char *buf, int n);     /* its maker's name for it; 0 when there is none */

/* ---- the local network --------------------------------------------------------------- */
/* One place datagrams come to and go from. An address is IPv4, in the machine's own order. */
typedef struct host_addr {
    uint32_t ip;
    uint16_t port;
} host_addr;
typedef struct host_net_address {
    uint32_t ip, mask;
} host_net_address;
/* opens it at a port, or at one of the next when others have it (0: any): the one it got, 0
 * when there is none */
int  host_net_open(int port, int tries);
void host_net_close(void);
void host_net_send(host_addr to, const void *data, int size);      /* it may be lost */
/* the next that has come: its size; 0 when there is none; -1 when the place itself is gone */
int  host_net_receive(host_addr *from, void *data, int size);
void host_net_wait(uint32_t ms);        /* until one comes, here or over a link of near.h, or so long */
/* this machine's own addresses in the networks it is in: how many */
int  host_net_addresses(host_net_address *out, int most);

/* ---- process ------------------------------------------------------------------------- */
void host_init(int argc, char **argv);
void host_shutdown(void);               /* the sound, the motors and the window closed */

#ifdef __cplusplus
}
#endif
#endif
