/* host_linux.c: the Linux host: a window, the keyboard, the game controllers and sound out
 * over SDL 3 (linked statically; X11, Wayland, PipeWire, PulseAudio and ALSA are each
 * loaded at run time when the machine has them). host/posix under it supplies time,
 * threads and files.
 *
 * The game has a thread of its own and the main thread keeps the window: host_poll_event
 * pumps SDL's queue. Frames are drawn by the Vulkan renderer on a surface SDL makes for the
 * window (host_linux_vk_surface; the build says so with -DHOST_LINUX_VULKAN), or arrive as
 * ARGB pixels through host_present.
 *
 *   keys      SDL's scan codes (the key's place, whatever the layout) to Win32 virtual keys
 *   sound     SDL's audio stream: PipeWire, PulseAudio or ALSA, 32-bit float
 *   pads      every game controller SDL knows, the Steam Deck's own among them
 *             (host/sdl/sdl_pads.c)
 *   F11, Alt+Enter   full screen
 *
 * icon.png beside the executable is the window's icon when it is there.
 *
 * What the game and the platform report goes to stderr, or to the file SBK_LOGFILE names,
 * with where a crash was. SIGTERM, SIGINT and SIGHUP end the game as closing its window
 * does. */
#define _GNU_SOURCE
#include <SDL3/SDL.h>
#include <SDL3/SDL_vulkan.h>
#include <dlfcn.h>
#include <execinfo.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/utsname.h>
#include <unistd.h>

#include "host.h"
#include "sdl_pads.h"

#define APP_NAME "Snowboard Kids"
#define APP_ID "snowboard-kids"        /* the window's class, for a .desktop file's StartupWMClass */

/* ---- process -------------------------------------------------------------------- */
/* every folder of p made, as mkdir -p */
static void mkdirs(const char *p)
{
    char b[1024];
    char *s;
    snprintf(b, sizeof b, "%s", p);
    for (s = b + 1; *s; s++)
        if (*s == '/') {
            *s = 0;
            host_mkdir(b);
            *s = '/';
        }
    host_mkdir(b);
}

static const char *exe_dir(void)
{
    static char here[1024];
    ssize_t k;
    char *s;
    if (here[0])
        return here;
    k = readlink("/proc/self/exe", here, sizeof here - 1);
    if (k <= 0) {
        strcpy(here, ".");
        return here;
    }
    here[k] = 0;
    if ((s = strrchr(here, '/')) != NULL)
        *s = 0;
    return here;
}

#ifdef SBK_FIRST_LAUNCH                  /* (a release's saves are with the game, setup/saves.c; here is where they were before) */
#define host_save_dir host_old_save_dir
#endif
const char *host_save_dir(void)
{
    static char dir[1024];
    const char *e;
    if (dir[0])
        return dir;
    if ((e = getenv("SBK_SAVEDIR")) && e[0])
        snprintf(dir, sizeof dir, "%s", e);
    else if ((e = getenv("XDG_DATA_HOME")) && e[0] == '/')
        snprintf(dir, sizeof dir, "%s/%s", e, APP_NAME);
    else if ((e = getenv("HOME")) && e[0])
        snprintf(dir, sizeof dir, "%s/.local/share/%s", e, APP_NAME);
    else
        snprintf(dir, sizeof dir, "%s/save", exe_dir());
    mkdirs(dir);
    return dir;
}
#undef host_save_dir

const char *host_resource_dir(void)
{
    const char *e = getenv("SBK_RESDIR");
    return e ? e : exe_dir();
}

/* the line of a system file that starts with name, from its value on ("" without one) */
static void line_of(const char *path, const char *name, char *out, size_t size)
{
    char line[256], *v;
    FILE *f = fopen(path, "r");
    out[0] = 0;
    while (f && fgets(line, sizeof line, f))
        if (!strncmp(line, name, strlen(name)) && (v = strpbrk(line, ":=")) != NULL) {
            v += strspn(v, ":= \t\"");
            v[strcspn(v, "\"\n")] = 0;
            snprintf(out, size, "%s", v);
            break;
        }
    if (f)
        fclose(f);
}

/* SBK_LOGFILE=FILE: the log, with what this machine is; else it is stderr */
static void log_open(void)
{
    const char *e = getenv("SBK_LOGFILE"), *desk = getenv("XDG_CURRENT_DESKTOP"), *kind = getenv("XDG_SESSION_TYPE");
    char cpu[128], name[128];
    struct utsname u;
    if (!e || !e[0] || !strcmp(e, "0"))
        return;
    if (!freopen(e, "w", stderr)) {
        fprintf(stdout, "host: no log at %s\n", e);
        return;
    }
    setvbuf(stderr, NULL, _IONBF, 0);
    line_of("/proc/cpuinfo", "model name", cpu, sizeof cpu);
    line_of("/etc/os-release", "PRETTY_NAME", name, sizeof name);
    memset(&u, 0, sizeof u);
    uname(&u);
    fprintf(stderr, "host: %s, %ld logical processors, %s, %s %s, desktop %s (%s)\n", cpu, sysconf(_SC_NPROCESSORS_ONLN),
            name, u.sysname, u.release, desk ? desk : "?", kind ? kind : "?");
}

/* A crash: what it was and where, in the log, before the system deals with it. A place is an
 * offset into the module it is in; the game's own is what addr2line takes with the
 * executable. (backtrace reads the tables every module has for unwinding.) */
static void crash_log(int sig, siginfo_t *si, void *context)
{
    static volatile sig_atomic_t once;
    void *at[48];
    int i, n;
    (void)context;
    if (once++)
        return;                         /* (the action is the system's again: SA_RESETHAND) */
    fprintf(stderr, "host: crash: %s, thread %ld; places from each module's start\n", strsignal(sig), (long)gettid());
    if (sig == SIGSEGV || sig == SIGBUS)
        fprintf(stderr, "  at address %p\n", si->si_addr);
    n = backtrace(at, sizeof at / sizeof at[0]);
    for (i = 0; i < n; i++) {
        Dl_info d;
        const char *name;
        if (!dladdr(at[i], &d) || !d.dli_fname) {
            fprintf(stderr, "  %p\n", at[i]);
            continue;
        }
        name = strrchr(d.dli_fname, '/') ? strrchr(d.dli_fname, '/') + 1 : d.dli_fname;
        fprintf(stderr, "  %s+0x%lx%s%s\n", name, (unsigned long)((char *)at[i] - (char *)d.dli_fbase),
                d.dli_sname ? " " : "", d.dli_sname ? d.dli_sname : "");
    }
    fflush(stderr);
    raise(sig);
}

static volatile sig_atomic_t s_asked;   /* a signal asked the game to end */
static void on_end(int sig)
{
    (void)sig;
    s_asked = 1;
}

/* a second signal of the kind has the system's own effect: the end at once */
static void signals(int headless)
{
    static const int k_crash[] = { SIGSEGV, SIGBUS, SIGILL, SIGFPE, SIGABRT }, k_end[] = { SIGTERM, SIGINT, SIGHUP };
    struct sigaction a;
    void *first[1];
    size_t i;
    backtrace(first, 1);                /* (it loads a library the first time) */
    memset(&a, 0, sizeof a);
    sigemptyset(&a.sa_mask);
    a.sa_sigaction = crash_log;
    a.sa_flags = SA_SIGINFO | SA_RESETHAND | SA_NODEFER;
    for (i = 0; i < sizeof k_crash / sizeof k_crash[0]; i++)
        sigaction(k_crash[i], &a, NULL);
    if (headless)
        return;
    a.sa_handler = on_end;
    a.sa_flags = SA_RESETHAND | SA_RESTART;
    for (i = 0; i < sizeof k_end / sizeof k_end[0]; i++)
        sigaction(k_end[i], &a, NULL);
}

void host_init(int argc, char **argv)
{
    int i, headless = 0;
    for (i = 1; i < argc; i++)
        headless |= !strcmp(argv[i], "--headless");
    log_open();
    signals(headless);
    if (headless)                       /* no window, no sound, no controllers: nothing of SDL's */
        return;
    SDL_SetHint(SDL_HINT_NO_SIGNAL_HANDLERS, "1");
    SDL_SetAppMetadata(APP_NAME, NULL, APP_ID);
    if (!SDL_Init(SDL_INIT_VIDEO))
        fprintf(stderr, "host: SDL: %s\n", SDL_GetError());
    sdl_pads_init(0);
}

/* ---- keys: SDL scan code -> Win32 virtual key --------------------------------------- */
static const struct { uint16_t sc; uint8_t vk; } k_keys[] = {
    { SDL_SCANCODE_ESCAPE, 0x1B }, { SDL_SCANCODE_RETURN, 0x0D }, { SDL_SCANCODE_KP_ENTER, 0x0D },
    { SDL_SCANCODE_SPACE, 0x20 }, { SDL_SCANCODE_TAB, 0x09 }, { SDL_SCANCODE_BACKSPACE, 0x08 },
    { SDL_SCANCODE_LEFT, 0x25 }, { SDL_SCANCODE_RIGHT, 0x27 }, { SDL_SCANCODE_UP, 0x26 },
    { SDL_SCANCODE_DOWN, 0x28 },
    { SDL_SCANCODE_LSHIFT, 0x10 }, { SDL_SCANCODE_RSHIFT, 0x10 }, { SDL_SCANCODE_LCTRL, 0x11 },
    { SDL_SCANCODE_RCTRL, 0x11 }, { SDL_SCANCODE_LALT, 0x12 }, { SDL_SCANCODE_RALT, 0x12 },
    { SDL_SCANCODE_A, 'A' }, { SDL_SCANCODE_B, 'B' }, { SDL_SCANCODE_C, 'C' }, { SDL_SCANCODE_D, 'D' },
    { SDL_SCANCODE_E, 'E' }, { SDL_SCANCODE_F, 'F' }, { SDL_SCANCODE_G, 'G' }, { SDL_SCANCODE_H, 'H' },
    { SDL_SCANCODE_I, 'I' }, { SDL_SCANCODE_J, 'J' }, { SDL_SCANCODE_K, 'K' }, { SDL_SCANCODE_L, 'L' },
    { SDL_SCANCODE_M, 'M' }, { SDL_SCANCODE_N, 'N' }, { SDL_SCANCODE_O, 'O' }, { SDL_SCANCODE_P, 'P' },
    { SDL_SCANCODE_Q, 'Q' }, { SDL_SCANCODE_R, 'R' }, { SDL_SCANCODE_S, 'S' }, { SDL_SCANCODE_T, 'T' },
    { SDL_SCANCODE_U, 'U' }, { SDL_SCANCODE_V, 'V' }, { SDL_SCANCODE_W, 'W' }, { SDL_SCANCODE_X, 'X' },
    { SDL_SCANCODE_Y, 'Y' }, { SDL_SCANCODE_Z, 'Z' },
    { SDL_SCANCODE_1, '1' }, { SDL_SCANCODE_2, '2' }, { SDL_SCANCODE_3, '3' }, { SDL_SCANCODE_4, '4' },
    { SDL_SCANCODE_5, '5' }, { SDL_SCANCODE_6, '6' }, { SDL_SCANCODE_7, '7' }, { SDL_SCANCODE_8, '8' },
    { SDL_SCANCODE_9, '9' }, { SDL_SCANCODE_0, '0' },
    { SDL_SCANCODE_F1, 0x70 }, { SDL_SCANCODE_F2, 0x71 }, { SDL_SCANCODE_F3, 0x72 },
    { SDL_SCANCODE_F4, 0x73 }, { SDL_SCANCODE_F5, 0x74 }, { SDL_SCANCODE_F6, 0x75 },
    { SDL_SCANCODE_F7, 0x76 }, { SDL_SCANCODE_F8, 0x77 }, { SDL_SCANCODE_F9, 0x78 },
    { SDL_SCANCODE_F10, 0x79 }, { SDL_SCANCODE_F11, 0x7A }, { SDL_SCANCODE_F12, 0x7B },
    { SDL_SCANCODE_GRAVE, 0xC0 }, { SDL_SCANCODE_MINUS, 0xBD }, { SDL_SCANCODE_EQUALS, 0xBB },
    { SDL_SCANCODE_LEFTBRACKET, 0xDB }, { SDL_SCANCODE_RIGHTBRACKET, 0xDD },
    { SDL_SCANCODE_BACKSLASH, 0xDC }, { SDL_SCANCODE_SEMICOLON, 0xBA },
    { SDL_SCANCODE_APOSTROPHE, 0xDE }, { SDL_SCANCODE_COMMA, 0xBC }, { SDL_SCANCODE_PERIOD, 0xBE },
    { SDL_SCANCODE_SLASH, 0xBF },
    { SDL_SCANCODE_HOME, 0x24 }, { SDL_SCANCODE_PAGEUP, 0x21 }, { SDL_SCANCODE_END, 0x23 },
    { SDL_SCANCODE_PAGEDOWN, 0x22 }, { SDL_SCANCODE_INSERT, 0x2D }, { SDL_SCANCODE_DELETE, 0x2E },
    { SDL_SCANCODE_KP_0, 0x60 }, { SDL_SCANCODE_KP_1, 0x61 }, { SDL_SCANCODE_KP_2, 0x62 },
    { SDL_SCANCODE_KP_3, 0x63 }, { SDL_SCANCODE_KP_4, 0x64 }, { SDL_SCANCODE_KP_5, 0x65 },
    { SDL_SCANCODE_KP_6, 0x66 }, { SDL_SCANCODE_KP_7, 0x67 }, { SDL_SCANCODE_KP_8, 0x68 },
    { SDL_SCANCODE_KP_9, 0x69 }, { SDL_SCANCODE_KP_PERIOD, 0x6E }, { SDL_SCANCODE_KP_MULTIPLY, 0x6A },
    { SDL_SCANCODE_KP_PLUS, 0x6B }, { SDL_SCANCODE_KP_MINUS, 0x6D }, { SDL_SCANCODE_KP_DIVIDE, 0x6F },
};

/* ---- the event queue the host fills and host_poll_event drains ------------------- */
#define QMAX 256
static host_event s_q[QMAX];
static int s_qh, s_qt;
static uint8_t s_down[SDL_SCANCODE_COUNT];   /* held */

static void qpush(int type, int vk, int down)
{
    int n = (s_qt + 1) % QMAX;
    if (n != s_qh) {
        s_q[s_qt].type = type;
        s_q[s_qt].vk = vk;
        s_q[s_qt].down = down;
        s_qt = n;
    }
}

static void key_event(SDL_Scancode sc, int down)
{
    size_t i;
    if ((unsigned)sc >= SDL_SCANCODE_COUNT || s_down[sc] == down)
        return;                       /* (auto-repeat) */
    s_down[sc] = (uint8_t)down;
    for (i = 0; i < sizeof k_keys / sizeof k_keys[0]; i++)
        if (k_keys[i].sc == sc) {
            qpush(HOST_EV_KEY, k_keys[i].vk, down);
            return;
        }
}

/* ---- the window ----------------------------------------------------------------- */
static SDL_Window *s_win;

static int env_is_1(const char *name)
{
    const char *e = getenv(name);
    return e && e[0] == '1';
}

static int s_was_w, s_was_h, s_was_full;

void host_window_was(int width, int height, int full)
{
    s_was_w = width;
    s_was_h = height;
    s_was_full = full;
}

static int s_pointer;                  /* the pointer is seen */

void host_window_full(int on)
{
    if (s_win)
        SDL_SetWindowFullscreen(s_win, on != 0);
}

void host_window_pointer(int on)
{
    s_pointer = on;
    if (on)
        SDL_ShowCursor();
    else
        SDL_HideCursor();
}

int host_window_state(int *width, int *height, int *full)
{
    if (!s_win || !SDL_GetWindowSize(s_win, width, height))
        return 0;
    *full = (SDL_GetWindowFlags(s_win) & SDL_WINDOW_FULLSCREEN) != 0;
    return 1;
}

/* the rate of the display the window is on (0: not known), kept by the main thread for the
 * renderer's */
static volatile float s_refresh;
static void refresh_look(void)
{
    const SDL_DisplayMode *m = SDL_GetCurrentDisplayMode(SDL_GetDisplayForWindow(s_win));
    s_refresh = m ? m->refresh_rate : 0;
}
float host_linux_refresh(void) { return s_refresh; }

/* The renderer's thread: nothing can be shown (any more). The main thread says so, and the
 * game ends (host_poll_event). */
static const char *volatile s_failed;
void host_linux_fail(const char *text)
{
    SDL_Event e;
    s_failed = text;
    SDL_zero(e);
    e.type = SDL_EVENT_USER;            /* (it may be waiting for one) */
    SDL_PushEvent(&e);
}

int host_window_open(int width, int height, const char *title)
{
    const char *whole = getenv("SBK_FULLSCREEN");
    SDL_WindowFlags f = SDL_WINDOW_RESIZABLE | SDL_WINDOW_HIGH_PIXEL_DENSITY;
    SDL_Rect room;
    SDL_Surface *icon;
    char png[1100];
    float k = 2;
    if (s_win)
        return 1;
    if (!SDL_WasInit(SDL_INIT_VIDEO)) {
        host_message_box("Snowboard Kids found no desktop to open its window on (neither Wayland nor X11).", NULL);
        return 0;
    }
#ifdef HOST_LINUX_VULKAN
    f |= SDL_WINDOW_VULKAN;
    if (!SDL_Vulkan_LoadLibrary(NULL)) {
        fprintf(stderr, "host: %s\n", SDL_GetError());
        host_message_box(dlopen("libvulkan.so.1", RTLD_LAZY) /* (without a driver it can show nothing) */
                         ? "Snowboard Kids needs a graphics driver with Vulkan."
                         : "Snowboard Kids needs Vulkan: its library, libvulkan.so.1, is not on this system. "
                         "It comes with the graphics driver, or as the package libvulkan1 or vulkan-loader.", NULL);
        return 0;
    }
#endif
    if (whole && *whole ? whole[0] == '1' : s_was_full)
        f |= SDL_WINDOW_FULLSCREEN;
    if (env_is_1("SBK_NOACTIVATE"))
        SDL_SetHint(SDL_HINT_WINDOW_ACTIVATE_WHEN_SHOWN, "0");
    /* twice the size, or as large as the screen has room for below a title bar */
    if (SDL_GetDisplayUsableBounds(SDL_GetPrimaryDisplay(), &room) && room.h > 100 && room.w > 100) {
        if (k * height > room.h - 40)
            k = (float)(room.h - 40) / height;
        if (k * width > room.w)
            k = (float)room.w / width;
    } else {
        room.w = room.h = 16384;
    }
    width = (int)(width * k);
    height = (int)(height * k);
    if (s_was_w > 0 && s_was_h > 0) {
        width = s_was_w < room.w ? s_was_w : room.w;
        height = s_was_h < room.h - 40 ? s_was_h : room.h - 40;
    }
    s_win = SDL_CreateWindow(title ? title : APP_NAME, width, height, f);
    if (!s_win) {
        char why[400];
        snprintf(why, sizeof why, "Snowboard Kids could not open its window: %s", SDL_GetError());
        host_message_box(why, NULL);
        return 0;
    }
    SDL_SetWindowMinimumSize(s_win, 64, 64);          /* (any shape: the picture fills it) */
    snprintf(png, sizeof png, "%s/icon.png", host_resource_dir());
    if ((icon = SDL_LoadPNG(png)) != NULL) {
        SDL_SetWindowIcon(s_win, icon);
        SDL_DestroySurface(icon);
    }
    SDL_HideCursor();                  /* the game has no use for it but in its pause menu */
    if (!env_is_1("SBK_NOACTIVATE"))
        SDL_RaiseWindow(s_win);
    refresh_look();
    return 1;
}

void host_window_close(void)
{
    if (s_win) {
        SDL_DestroyWindow(s_win);
        s_win = NULL;
    }
}

/* the SDL_Window: what host_linux_vk_surface takes */
void *host_window_handle(void) { return s_win; }

void host_window_pixels(int *w, int *h)
{
    *w = *h = 0;
    if (s_win && !SDL_GetWindowSizeInPixels(s_win, w, h))
        *w = *h = 0;
}

int host_touch(float *scale, float safe[4]) { (void)scale; (void)safe; return 0; }

int host_window_seen(void)
{
    return s_win && !(SDL_GetWindowFlags(s_win) & (SDL_WINDOW_MINIMIZED | SDL_WINDOW_HIDDEN | SDL_WINDOW_OCCLUDED));
}

/* the instance extensions a Vulkan surface on the window needs; 0 without SDL's
 * Vulkan (no loader on the machine) */
int host_linux_vk_extensions(const char *const **names, uint32_t *n)
{
    static int loaded;
    Uint32 k = 0;
    const char *const *v;
    if (!loaded)                       /* (a Vulkan window has loaded it already) */
        loaded = SDL_Vulkan_LoadLibrary(NULL) ? 1 : -1;
    v = loaded > 0 ? SDL_Vulkan_GetInstanceExtensions(&k) : NULL;
    *names = v;
    *n = v ? k : 0;
    return v != NULL;
}

/* a VkSurfaceKHR for window (host_window_handle) made in instance (a VkInstance),
 * into *surface; 1 when made */
int host_linux_vk_surface(void *window, void *instance, void *surface)
{
    if (!window || !instance)
        return 0;
    if (!SDL_Vulkan_CreateSurface((SDL_Window *)window, (VkInstance)instance, NULL, (VkSurfaceKHR *)surface)) {
        fprintf(stderr, "host: vulkan surface: %s\n", SDL_GetError());
        return 0;
    }
    return 1;
}

/* a frame of ARGB pixels (0xAARRGGBB, top row first) onto the window, as large as its
 * shape lets it be */
void host_present(const uint32_t *argb, int w, int h)
{
    SDL_Surface *dst, *src;
    SDL_Rect r;
    if (!s_win || !argb || w <= 0 || h <= 0 || !(dst = SDL_GetWindowSurface(s_win)))
        return;
    src = SDL_CreateSurfaceFrom(w, h, SDL_PIXELFORMAT_XRGB8888, (void *)argb, w * 4);
    if (!src)
        return;
    r.w = dst->w;
    r.h = dst->w * h / w;
    if (r.h > dst->h) {
        r.h = dst->h;
        r.w = dst->h * w / h;
    }
    r.x = (dst->w - r.w) / 2;
    r.y = (dst->h - r.h) / 2;
    SDL_FillSurfaceRect(dst, NULL, 0);
    SDL_BlitSurfaceScaled(src, NULL, dst, &r, SDL_SCALEMODE_NEAREST);
    SDL_DestroySurface(src);
    SDL_UpdateWindowSurface(s_win);
}

static void translate(const SDL_Event *ev)
{
    switch (ev->type) {
    case SDL_EVENT_KEY_DOWN:
        if (ev->key.scancode == SDL_SCANCODE_F11 ||
            (ev->key.scancode == SDL_SCANCODE_RETURN && (ev->key.mod & SDL_KMOD_ALT))) {
            if (!ev->key.repeat)       /* full screen: not the game's key */
                SDL_SetWindowFullscreen(s_win, !(SDL_GetWindowFlags(s_win) & SDL_WINDOW_FULLSCREEN));
            return;
        }
        key_event(ev->key.scancode, 1);
        break;
    case SDL_EVENT_KEY_UP:
        key_event(ev->key.scancode, 0);
        break;
    case SDL_EVENT_MOUSE_BUTTON_DOWN:
        if (s_pointer && ev->button.button == SDL_BUTTON_LEFT) {
            int at = s_qt;
            float k = SDL_GetWindowPixelDensity(s_win);
            qpush(HOST_EV_CLICK, 0, 1);
            if (s_qt != at) {
                s_q[at].x = ev->button.x * (k > 0 ? k : 1);
                s_q[at].y = ev->button.y * (k > 0 ? k : 1);
            }
        }
        break;
    case SDL_EVENT_WINDOW_FOCUS_GAINED:
        qpush(HOST_EV_FOCUS, 0, 1);
        break;
    case SDL_EVENT_WINDOW_FOCUS_LOST:
        /* keys held when the focus leaves go up elsewhere */
        memset(s_down, 0, sizeof s_down);
        qpush(HOST_EV_FOCUS, 0, 0);
        break;
    case SDL_EVENT_WINDOW_CLOSE_REQUESTED:
    case SDL_EVENT_QUIT:
        qpush(HOST_EV_CLOSE, 0, 0);
        break;
    case SDL_EVENT_WINDOW_DISPLAY_CHANGED:
    case SDL_EVENT_DISPLAY_CURRENT_MODE_CHANGED:
        refresh_look();
        break;
    default:
        break;
    }
}

int host_poll_event(host_event *ev, uint32_t wait_ms)
{
    SDL_Event e;
    int first = 1;
    while (s_qh == s_qt) {
        int got;
        if (s_failed) {
            host_message_box(s_failed, NULL);
            s_failed = NULL;
            s_asked = 1;
        }
        if (s_asked) {
            s_asked = 0;
            qpush(HOST_EV_CLOSE, 0, 0);
            break;
        }
        if (first && wait_ms)
            got = SDL_WaitEventTimeout(&e, wait_ms == 0xFFFFFFFFu ? -1 : (Sint32)wait_ms);
        else
            got = SDL_PollEvent(&e);
        first = 0;
        if (!got)
            break;
        translate(&e);
    }
    if (s_qh == s_qt)
        return 0;
    *ev = s_q[s_qh];
    s_qh = (s_qh + 1) % QMAX;
    return 1;
}

void host_message_box(const char *text, const char *caption)
{
    fprintf(stderr, "%s: %s\n", caption ? caption : APP_NAME, text ? text : "");
    if (!SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, caption ? caption : APP_NAME, text ? text : "", s_win))
        fprintf(stderr, "host: message: %s\n", SDL_GetError());
}

/* ---- sound out: an SDL audio stream pulling the platform's mixer ------------------- */
static SDL_AudioStream *s_out;
static host_audio_fn s_afn;
static void *s_auser;

static void SDLCALL pull(void *user, SDL_AudioStream *st, int want, int total)
{
    float buf[2 * 1024];
    (void)user;
    (void)total;
    while (want > 0) {
        int frames = want / 8;
        if (frames > 1024)
            frames = 1024;
        if (frames <= 0)
            frames = 1;
        if (s_afn)
            s_afn(buf, frames, s_auser);
        else
            memset(buf, 0, (size_t)frames * 8);
        SDL_PutAudioStreamData(st, buf, frames * 8);
        want -= frames * 8;
    }
}

int host_audio_open(int rate, host_audio_fn fn, void *user)
{
    SDL_AudioSpec spec;
    if (s_out)
        return 1;
    if (!SDL_InitSubSystem(SDL_INIT_AUDIO)) {
        fprintf(stderr, "host: audio: %s\n", SDL_GetError());
        return 0;
    }
    spec.format = SDL_AUDIO_F32;
    spec.channels = 2;
    spec.freq = rate;
    s_afn = fn;
    s_auser = user;
    SDL_SetHint(SDL_HINT_AUDIO_DEVICE_SAMPLE_FRAMES, "512");
    s_out = SDL_OpenAudioDeviceStream(SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK, &spec, pull, NULL);
    if (!s_out) {
        fprintf(stderr, "host: audio: %s\n", SDL_GetError());
        return 0;
    }
    SDL_ResumeAudioStreamDevice(s_out);
    return 1;
}

void host_audio_close(void)
{
    if (s_out) {
        SDL_DestroyAudioStream(s_out);
        s_out = NULL;
    }
}

/* ---- game controllers: SDL's gamepads (host/sdl/sdl_pads.c) ------------------------ */
int host_pad_there(int i) { return sdl_pads_there(i); }
int host_pad_read(int i, host_pad *o) { return sdl_pads_read(i, o); }
int host_pad_rumble(int i, int on) { return sdl_pads_rumble(i, on); }
int host_pad_name(int i, char *buf, int n) { return sdl_pads_name(i, buf, n); }

/* ---- the end ------------------------------------------------------------------------ */
void host_shutdown(void)
{
    host_audio_close();
    sdl_pads_quit();
    host_window_close();
    SDL_Quit();
}
