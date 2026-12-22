/* host_android.h: what the Vulkan renderer asks of the Android host. The window comes and goes
 * with the app: it may be used only while it is held, and the system waits, though not for
 * long, until it is let go. */
#ifndef HOST_ANDROID_H
#define HOST_ANDROID_H
struct ANativeWindow;

/* the window there is, held from now on; NULL when there is none. serial: another number for
 * each window, never 0 */
struct ANativeWindow *host_android_hold(unsigned *serial);
void host_android_let_go(void);
/* the window there is now, by its number: 0 for none */
unsigned host_android_window(void);
/* the game cannot go on: told to the player, and it ends */
void host_android_fail(const char *text);
#endif
