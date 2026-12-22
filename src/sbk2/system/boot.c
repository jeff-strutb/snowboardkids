/* The start of the program: the first thread, and the idle thread it becomes. */
#include "sbk2.h"

enum { THREAD_IDLE = 1, THREAD_MAIN = 2 };
enum { PRIORITY_IDLE = 0, PRIORITY_MAIN = 2 };

extern OSThread idle_thread; /* the idle thread */
extern OSThread main_thread; /* the main thread; the idle thread's stack ends here */
extern u8 pads_port_events[];     /* the end of the main thread's stack */

void osInitialize(void);
void MainThread(void *arg);
void BootIdleThread(void *arg);

/*
 * @routine 80055FB0 BootStart
 * WHAT IT DOES: Starts the game.
 * HOW: Has the library set up and starts the idle thread, which does the rest.
 * Entry: nothing. Exit: nothing.
 */
void BootStart(void) {
    osInitialize();
    osCreateThread(&idle_thread, THREAD_IDLE, BootIdleThread, NULL, &main_thread, PRIORITY_MAIN);
    osStartThread(&idle_thread);
}

/*
 * @routine 8005600C BootIdleThread
 * WHAT IT DOES: Starts the main thread, then idles for ever.
 * HOW: Gives its own priority up, so that it only runs when nothing else does.
 * Entry: what it was started with. Exit: never.
 */
void BootIdleThread(void *arg) {
    osCreateThread(&main_thread, THREAD_MAIN, MainThread, arg, pads_port_events, PRIORITY_MAIN);
    osStartThread(&main_thread);
    osSetThreadPri(NULL, PRIORITY_IDLE);
    while (1) {
    }
}
