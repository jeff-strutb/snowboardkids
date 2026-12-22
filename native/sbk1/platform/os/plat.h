/* plat.h: the platform layer's internals (platform/os, gfx, audio).
 *
 * What the game asks of the machine (include/machine.h, sbk_os.h) is done here on
 * the host. The game runs on a thread of its own; the display's thread lets its wait
 * for the retrace go 60 times a second; a third draws the pictures, as many as the
 * window's display shows; the mixer has a fourth. The host's own thread keeps the
 * window and the keyboard. */
#ifndef SBK_PLAT_H
#define SBK_PLAT_H
#include <stddef.h>
#include <stdint.h>
#include "sbk_os.h"

/* ---- the run ---------------------------------------------------------------- */
typedef struct SbkConfig {
    int  headless;          /* no window; the retraces come as fast as the game takes them */
    int  frames;            /* stop after this many retraces (0: never) */
    const char *script;     /* scripted controllers (os/si.c) */
    const char *shot_dir;   /* save frames as PNGs here: */
    const char *shot_at;    /* ... at these retraces (a comma list) */
} SbkConfig;
extern SbkConfig sbk_config;

void sbk_log(const char *fmt, ...);

/* ---- the run and the clock (os/thread.c) ------------------------------------ */
#define SBK_TICKS_HZ 46875000u              /* the clock's ticks a second, the console counter's */
uint64_t sbk_count(void);                   /* the clock: ticks since the start; it stands still
                                               while the window is in the background */
uint32_t sbk_frame(void);                   /* retraces so far */
uint32_t sbk_game_retrace(void);            /* the last one the game has had */
void sbk_os_init(void);                     /* the locks; before anything else here */
void sbk_os_start(void (*run)(void));       /* run it (GameRun) on the game's thread */
void sbk_os_pause(int on);                  /* time stands still */
int  sbk_os_paused(void);
void sbk_os_end(void);                      /* ask the game to come to its end */
int  sbk_os_ending(void);                   /* it was asked to */
int  sbk_os_finished(void);                 /* the game and the display have ended */
int  sbk_os_wait(uint32_t timeout_ms);      /* wait for that (0xFFFFFFFF: for ever); 1 when they have */
void sbk_os_lock(void);                     /* the input's lock: the host's thread sets the keys */
void sbk_os_unlock(void);                   /* the game's thread reads */
extern volatile int sbk_frames_shown;       /* frames the screen showed, counted by a renderer that
                                               is told (render/metal); -1 by one that is not */

/* ---- the window (os/main.c) -------------------------------------------------- */
/* The host's own thread has it: what the game's asks for is done there at the next chance. */
int  sbk_window_full(void);                 /* it fills the screen, or is about to */
void sbk_window_full_set(int on);
void sbk_window_pointer(int on);            /* the pointer is seen over it */

/* ---- the controllers (os/si.c) ---------------------------------------------- */
void sbk_script_load(const char *path);     /* the controllers from a script from here on */
int  sbk_scripted(void);
void sbk_keys_load(const char *dir);        /* the keys, and keys.cfg in that folder over them (NULL: none) */
void sbk_input_key(int vk, int down);       /* a key (a Win32 virtual key) went down or up */
void sbk_input_release(void);               /* nothing held any more, the motors stopped */

/* ---- the local network (os/net.c) --------------------------------------------- */
int  sbk_net_on(void);                      /* others play with this one: the game cannot stand still */
void sbk_net_end(void);                     /* the run ends: they are told */

/* ---- the Controller Paks (os/io.c) ------------------------------------------- */
void sbk_paks_init(const char *dir);        /* where their files are; NULL: kept in memory only */

/* ---- the picture (gfx/gfx.c) ---------------------------------------------- */
void sbk_gfx_init(const char *dir);         /* display.cfg in that folder (NULL: none) */
void sbk_gfx_present(void);                 /* a retrace without a window: a picture if one is asked for */
void sbk_gfx_picture(void);                 /* with one: the next picture for it, when it takes one */
/* so far: the game's frames, the pictures, the time their drawing took and the most one took
 * since this was last asked */
void sbk_gfx_counts(uint32_t *frames, uint32_t *pictures, uint64_t *ns, uint64_t *most);
/* how long after its tick what the pictures show was, ms: all of them together, and the most
 * since this was last asked */
void sbk_gfx_delay(double *all, double *most);
/* the window's size (points; 0 x 0: not known) and whether it fills the screen, as display.cfg
 * has them, and a new state of it written there; nothing where the game keeps no settings */
void sbk_gfx_window(int *w, int *h, int *full);
void sbk_gfx_window_keep(int w, int h, int full);
int  sbk_gfx_fps(void);                     /* the pictures a second are shown (MachineFps) */
void sbk_gfx_fps_set(int on);               /* and kept in display.cfg */
void sbk_gfx_size(int *w, int *h);          /* the pictures' window, pixels */
void sbk_gfx_lock(void);                    /* the renderer: one frame or present at a time */
void sbk_gfx_unlock(void);

/* ---- audio out (audio/out.c) ------------------------------------------------ */
void sbk_audio_init(void);
/* the output's low-pass cut, Hz (0: none past the resampler's own; audio/out.c) */
void sbk_audio_lowpass(int hz);
/* what the mixer made: stereo floats (-1..1), interleaved, at the rate it mixes at */
void sbk_audio_buffer(const float *lr, int frames, int rate);
#endif
