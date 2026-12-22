/* sbk_os.h: what the sound asks of the machine besides include/machine.h
 * (platform/os/thread.c): the clock, and the mixer's thread with its tick. */
#ifndef SBK_OS_H
#define SBK_OS_H
#include <stdint.h>

/* the clock: 46,875,000 ticks a second since the start, standing still while the
 * window is in the background */
uint32_t sbk_clock(void);

/* the mixer's own thread, woken every tick of the clock */
void     sbk_audio_tick(uint32_t usec);              /* its period, counted from now */
void     sbk_audio_start(void (*mixer)(void *arg));  /* run it on a thread of its own */
void     sbk_audio_wait(void);                       /* its next tick (it may run two behind) */

#endif
