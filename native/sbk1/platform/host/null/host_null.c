/* host_null.c: a host with no window, no input and no sound.
 *
 * The game runs exactly as it would on screen; nothing is shown and no key is ever
 * pressed except what a script gives. For --headless runs and for the conversion.
 *
 * SBK_SAVEDIR is the save folder (default: save, in the folder it is run from),
 * SBK_RESDIR the game's data (default: that folder). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "host.h"

void host_init(int argc, char **argv) { (void)argc; (void)argv; }
void host_shutdown(void) {}

const char *host_resource_dir(void)
{
    const char *e = getenv("SBK_RESDIR");
    return e ? e : ".";
}

const char *host_save_dir(void)
{
    const char *e = getenv("SBK_SAVEDIR");
    if (!e)
        e = "save";
    host_mkdir(e);
    return e;
}

void host_window_was(int width, int height, int full)
{
    (void)width;
    (void)height;
    (void)full;
}

int host_window_state(int *width, int *height, int *full)
{
    *width = *height = *full = 0;
    return 0;
}

void host_window_full(int on) { (void)on; }
void host_window_pointer(int on) { (void)on; }

int host_window_open(int width, int height, const char *title)
{
    (void)width;
    (void)height;
    (void)title;
    return 1;
}

void host_window_close(void) {}
void *host_window_handle(void) { return NULL; }
void host_window_pixels(int *w, int *h) { *w = *h = 0; }
int host_touch(float *scale, float safe[4]) { (void)scale; (void)safe; return 0; }
int host_window_seen(void) { return 1; }       /* (so that the pace of the pictures can be checked) */

#ifdef __linux__
/* (host/linux's: no window, so no Vulkan surface; the renderer draws offscreen) */
int host_linux_vk_extensions(const char *const **names, uint32_t *n)
{
    *names = NULL;
    *n = 0;
    return 0;
}

int host_linux_vk_surface(void *window, void *instance, void *surface)
{
    (void)window;
    (void)instance;
    (void)surface;
    return 0;
}
#endif

void host_present(const uint32_t *argb, int w, int h)
{
    (void)argb;
    (void)w;
    (void)h;
}

int host_poll_event(host_event *ev, uint32_t wait_ms)
{
    (void)ev;
    host_sleep_ms(wait_ms == 0xFFFFFFFFu ? 1000 : wait_ms);
    return 0;
}

void host_message_box(const char *text, const char *caption)
{
    fprintf(stderr, "%s: %s\n", caption ? caption : "Snowboard Kids", text ? text : "");
}

int host_audio_open(int rate, host_audio_fn fn, void *user)
{
    (void)rate;
    (void)fn;
    (void)user;
    return 0;
}

void host_audio_close(void) {}

int host_pad_there(int i) { (void)i; return 0; }

int host_pad_read(int i, host_pad *p)
{
    (void)i;
    memset(p, 0, sizeof *p);
    return 0;
}

int host_pad_rumble(int i, int on) { (void)i; (void)on; return 0; }
int host_pad_name(int i, char *buf, int n) { (void)i; (void)buf; (void)n; return 0; }
