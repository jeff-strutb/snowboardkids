/* host_android.c: the Android host: an activity (java/, over SDL 3's), its window, touches, keys,
 * the phone's motor and sound out. SDL is linked statically into the game's one library.
 * host/posix under it supplies time, threads and files, host/sdl the game controllers.
 *
 * Three threads meet here:
 *   the activity's   calls the Java_... routines below: the window comes, changes its size or
 *                    goes, the program is seen or not, used or not
 *   SDL's            the program's own main thread (sbk_main): it keeps the window as host.h
 *                    means it and takes the events, those of SDL (keys, touches) and those the
 *                    activity's thread left in the queue
 *   the pictures'    draws on the window there is (render/vulkan)
 *
 * The system takes the window away as soon as the activity's thread has answered. So that thread
 * itself waits for the picture being drawn (sbk_phone_rests) and has the renderer let go of it.
 * While the program is not seen SDL's thread sleeps in SDL's queue, and the sound device is
 * closed for that time (SDL_HINT_ANDROID_BLOCK_ON_PAUSE, its default).
 *
 *   keys      SDL's scan codes to Win32 virtual keys, as on Linux; Back is Escape's key
 *   sound     SDL's audio stream: AAudio, 32-bit float; silent while another program has asked
 *             for the sound (a call)
 *   stderr    goes to the system's log, tag snowboardkids2 */
#include <SDL3/SDL.h>
#include <SDL3/SDL_main.h>
#include <android/log.h>
#include <android/native_window_jni.h>
#include <jni.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include "host.h"
#include "near_android.h"
#include "sdl_pads.h"
#include "../../os/packrt.h"
#include "../../render/rdr.h"

#define APP_NAME "Snowboard Kids 2"
#define LOG_TAG  "snowboardkids2"
#define JAVA(name) JNIEXPORT void JNICALL Java_com_strutb_snowboardkids2_GameActivity_##name

static jclass s_class;                  /* GameActivity, */
static jmethodID s_rumble, s_over;      /* and what is called there */
static char s_files[1024];              /* the program's own folder */

static pthread_mutex_t s_lock = PTHREAD_MUTEX_INITIALIZER;     /* the queue and the window */

/* ---- the event queue: host_poll_event drains it ---------------------------------- */
#define QMAX 256
static host_event s_q[QMAX];
static int s_qh, s_qt;
static atomic_int s_taken = 1;          /* all of it is, and what was taken has been dealt with */

static void qpush(int type, int vk, int down, float x, float y)
{
    int n;
    pthread_mutex_lock(&s_lock);
    s_taken = 0;
    n = (s_qt + 1) % QMAX;
    if (n != s_qh) {
        s_q[s_qt].type = type;
        s_q[s_qt].vk = vk;
        s_q[s_qt].down = down;
        s_q[s_qt].x = x;
        s_q[s_qt].y = y;
        s_qt = n;
    }
    pthread_mutex_unlock(&s_lock);
}

static int qpop(host_event *ev)
{
    int there;
    pthread_mutex_lock(&s_lock);
    there = s_qh != s_qt;
    if (there) {
        *ev = s_q[s_qh];
        s_qh = (s_qh + 1) % QMAX;
    } else {
        s_taken = 1;
    }
    pthread_mutex_unlock(&s_lock);
    return there;
}

/* The activity's thread, before the program is put to rest: SDL's thread knows of all that was
 * queued, first of all that the program is not used any more, for it sleeps after this. (It is
 * not waited for long: at the start it does not look yet) */
static void queue_taken(void)
{
    int i;
    for (i = 0; !s_taken && i < 100; i++)
        host_sleep_ms(2);
}

/* SDL's thread, which may wait for an event of SDL's, looks at the queue */
static void wake(void)
{
    SDL_Event e;
    SDL_zero(e);
    e.type = SDL_EVENT_USER;
    SDL_PushEvent(&e);
}

/* ---- the program's start --------------------------------------------------------- */
/* what the program writes to stderr, a line at a time, into the system's log */
static void *log_main(void *v)
{
    FILE *f = fdopen((int)(intptr_t)v, "r");
    char line[1024];
    while (f && fgets(line, sizeof line, f)) {
        line[strcspn(line, "\n")] = 0;
        __android_log_write(ANDROID_LOG_INFO, LOG_TAG, line);
    }
    return NULL;
}

JAVA(begin)(JNIEnv *env, jclass cls, jstring files)
{
    const char *s;
    int p[2];
    if (s_class)
        return;
    s_class = (jclass)(*env)->NewGlobalRef(env, cls);
    s_rumble = (*env)->GetStaticMethodID(env, cls, "rumble", "(Z)Z");
    s_over = (*env)->GetStaticMethodID(env, cls, "over", "()V");
    s = (*env)->GetStringUTFChars(env, files, NULL);
    snprintf(s_files, sizeof s_files, "%s", s ? s : ".");
    if (s)
        (*env)->ReleaseStringUTFChars(env, files, s);
    if (pipe(p) == 0) {
        setvbuf(stderr, NULL, _IOLBF, 0);
        dup2(p[1], STDERR_FILENO);
        close(p[1]);
        host_thread_start(log_main, (void *)(intptr_t)p[0]);
    }
}

JAVA(near)(JNIEnv *env, jclass cls, jobject activity)
{
    (void)cls;
    near_android_start(env, activity);
}

JAVA(setting)(JNIEnv *env, jclass cls, jstring name, jstring value)
{
    const char *n = (*env)->GetStringUTFChars(env, name, NULL), *v = (*env)->GetStringUTFChars(env, value, NULL);
    (void)cls;
    if (n && v)
        setenv(n, v, 1);
    if (n)
        (*env)->ReleaseStringUTFChars(env, name, n);
    if (v)
        (*env)->ReleaseStringUTFChars(env, value, v);
}

/* SDL's thread: the program. Its arguments last as long as it does */
JAVA(play)(JNIEnv *env, jclass cls, jobjectArray given)
{
    int n = (*env)->GetArrayLength(env, given), i;
    char **argv = (char **)calloc((size_t)n + 2, sizeof *argv);
    (void)cls;
    argv[0] = (char *)LOG_TAG;
    for (i = 0; i < n; i++) {
        jstring j = (jstring)(*env)->GetObjectArrayElement(env, given, i);
        const char *s = (*env)->GetStringUTFChars(env, j, NULL);
        argv[i + 1] = strdup(s ? s : "");
        if (s)
            (*env)->ReleaseStringUTFChars(env, j, s);
        (*env)->DeleteLocalRef(env, j);
    }
    SDL_SetMainReady();
    _Exit(sbk_main(n + 1, argv));
}

const char *host_save_dir(void)
{
    const char *e = getenv("SBK_SAVEDIR");
    return e && e[0] ? e : s_files;
}

const char *host_resource_dir(void)
{
    const char *e = getenv("SBK_RESDIR");
    return e ? e : s_files;
}

/* (SDL looks for a name without a folder among the package's assets) */
uint8_t *host_asset_read(const char *name, size_t *n)
{
    SDL_IOStream *f = SDL_IOFromFile(name, "rb");
    Sint64 len = f ? SDL_GetIOSize(f) : 0;
    uint8_t *p = len > 0 ? (uint8_t *)malloc((size_t)len) : NULL;
    *n = p ? SDL_ReadIO(f, p, (size_t)len) : 0;
    if (f)
        SDL_CloseIO(f);
    if (p && *n != (size_t)len) {
        free(p);
        p = NULL;
    }
    return p;
}

void host_init(int argc, char **argv)
{
    (void)argc;
    (void)argv;
    SDL_SetHint(SDL_HINT_TOUCH_MOUSE_EVENTS, "0");
    SDL_SetHint(SDL_HINT_MOUSE_TOUCH_EVENTS, "0");
    SDL_SetHint(SDL_HINT_ANDROID_TRAP_BACK_BUTTON, "1");
    SDL_SetHint(SDL_HINT_AUDIO_DEVICE_STREAM_ROLE, "Game");
    if (!SDL_Init(SDL_INIT_VIDEO))
        fprintf(stderr, "host: SDL: %s\n", SDL_GetError());
    sdl_pads_init(0);
}

/* ---- the window ------------------------------------------------------------------ */
static SDL_Window *s_win;               /* SDL's, for its events (SDL's thread alone) */
static ANativeWindow *s_native;         /* the system's, while there is one: under s_lock */
static int s_native_w, s_native_h;
static atomic_int s_open;               /* host_window_open was called: the renderer is told of windows */
static atomic_int s_on, s_there;        /* the activity is on the screen; there is a window */
static atomic_int s_edge[4];
static _Atomic float s_dpi;

/* The activity's thread: a window, or an old one in another size; NULL: it goes, once this returns */
JAVA(window)(JNIEnv *env, jclass cls, jobject surface, jint w, jint h)
{
    ANativeWindow *now = surface ? ANativeWindow_fromSurface(env, surface) : NULL, *was;
    int same;
    (void)cls;
    pthread_mutex_lock(&s_lock);
    was = s_native;
    same = now == was;
    if (same) {
        s_native_w = w;
        s_native_h = h;
    }
    pthread_mutex_unlock(&s_lock);
    if (!same) {
        s_there = 0;
        if (s_open) {
            queue_taken();
            sbk_phone_rests();
        }
        rdr_window_gone();
        pthread_mutex_lock(&s_lock);
        s_native = now;
        s_native_w = now ? w : 0;
        s_native_h = now ? h : 0;
        pthread_mutex_unlock(&s_lock);
        if (now && s_open)
            rdr_window();
        s_there = now != NULL;
    }
    /* (one of the two that is not kept: the old one, or the same one's second hold) */
    if (was)
        ANativeWindow_release(was);
}

/* The activity's thread: on the screen, or not. By the return nothing is being drawn */
JAVA(seen)(JNIEnv *env, jclass cls, jboolean on)
{
    (void)env;
    (void)cls;
    s_on = on != 0;
    if (!on && s_open) {
        queue_taken();
        sbk_phone_rests();
    }
}

JAVA(focus)(JNIEnv *env, jclass cls, jboolean on)
{
    static int was = -1;
    (void)env;
    (void)cls;
    if (was == (on != 0))
        return;
    was = on != 0;
    qpush(HOST_EV_FOCUS, 0, was, 0, 0);
    wake();
}

JAVA(edges)(JNIEnv *env, jclass cls, jint left, jint top, jint right, jint bottom, jfloat dpi)
{
    (void)env;
    (void)cls;
    s_edge[0] = left;
    s_edge[1] = top;
    s_edge[2] = right;
    s_edge[3] = bottom;
    s_dpi = dpi;
}

/* the system's Back, a gesture or a button: Escape's key, pressed and let go */
JAVA(back)(JNIEnv *env, jclass cls)
{
    (void)env;
    (void)cls;
    qpush(HOST_EV_KEY, 0x1B, 1, 0, 0);
    qpush(HOST_EV_KEY, 0x1B, 0, 0, 0);
    wake();
}

/* The renderer's thread: nothing can be shown. SDL's says so, and the game ends
 * (host_poll_event). */
static _Atomic(const char *) s_failed;
void host_android_fail(const char *text)
{
    s_failed = text;
    wake();
}

int host_window_open(int width, int height, const char *title)
{
    if (s_win)
        return 1;
    /* (the size is the screen's, whatever is asked for) */
    s_win = SDL_CreateWindow(title ? title : APP_NAME, width, height,
                             SDL_WINDOW_RESIZABLE | SDL_WINDOW_HIGH_PIXEL_DENSITY);
    if (!s_win) {
        fprintf(stderr, "host: window: %s\n", SDL_GetError());
        return 0;
    }
    s_open = 1;
    return 1;
}

void host_window_close(void)
{
    if (s_win) {
        SDL_DestroyWindow(s_win);
        s_win = NULL;
    }
}

/* the ANativeWindow there is now, or NULL */
void *host_window_handle(void)
{
    ANativeWindow *w;
    pthread_mutex_lock(&s_lock);
    w = s_native;
    pthread_mutex_unlock(&s_lock);
    return w;
}

void host_window_pixels(int *w, int *h)
{
    pthread_mutex_lock(&s_lock);
    *w = s_native_w;
    *h = s_native_h;
    pthread_mutex_unlock(&s_lock);
}

int host_window_seen(void) { return s_on && s_there; }

void host_window_unsafe(int edges[4])
{
    int i;
    for (i = 0; i < 4; i++)
        edges[i] = s_edge[i];
}

float host_window_dpi(void) { return s_dpi; }

/* a frame of ARGB pixels (0xAARRGGBB, top row first) onto the window, as large as its shape
 * lets it be (only for a renderer that does not reach the window by itself) */
void host_present(const uint32_t *argb, int w, int h)
{
    ANativeWindow *win = (ANativeWindow *)host_window_handle();
    ANativeWindow_Buffer b;
    int x, y, ww, wh, dw, dh;
    if (!win || !argb || w <= 0 || h <= 0)
        return;
    host_window_pixels(&ww, &wh);
    ANativeWindow_setBuffersGeometry(win, ww, wh, WINDOW_FORMAT_RGBX_8888);
    if (ANativeWindow_lock(win, &b, NULL) != 0)
        return;
    dw = b.width;
    dh = b.width * h / w;
    if (dh > b.height) {
        dh = b.height;
        dw = b.height * w / h;
    }
    for (y = 0; y < b.height; y++) {
        uint32_t *to = (uint32_t *)b.bits + (size_t)y * (size_t)b.stride;
        int fy = y - (b.height - dh) / 2;
        memset(to, 0, (size_t)b.width * 4);
        for (x = 0; fy >= 0 && fy < dh && x < dw; x++) {
            uint32_t p = argb[(size_t)(fy * h / dh) * (size_t)w + (size_t)(x * w / dw)];
            to[(b.width - dw) / 2 + x] = (p & 0xFF00FF00u) | (p >> 16 & 0xFF) | (p & 0xFF) << 16;
        }
    }
    ANativeWindow_unlockAndPost(win);
}

/* ---- keys: SDL scan code (the key's place, whatever the layout) -> Win32 virtual key -- */
static int vk_of(SDL_Scancode sc)
{
    static const struct { uint16_t sc; uint8_t vk; } k_keys[] = {
        { SDL_SCANCODE_ESCAPE, 0x1B }, { SDL_SCANCODE_AC_BACK, 0x1B }, { SDL_SCANCODE_RETURN, 0x0D },
        { SDL_SCANCODE_KP_ENTER, 0x0D }, { SDL_SCANCODE_SPACE, 0x20 }, { SDL_SCANCODE_TAB, 0x09 },
        { SDL_SCANCODE_BACKSPACE, 0x08 }, { SDL_SCANCODE_LEFT, 0x25 }, { SDL_SCANCODE_RIGHT, 0x27 },
        { SDL_SCANCODE_UP, 0x26 }, { SDL_SCANCODE_DOWN, 0x28 },
        { SDL_SCANCODE_LSHIFT, 0x10 }, { SDL_SCANCODE_RSHIFT, 0x10 }, { SDL_SCANCODE_LCTRL, 0x11 },
        { SDL_SCANCODE_RCTRL, 0x11 }, { SDL_SCANCODE_LALT, 0x12 }, { SDL_SCANCODE_RALT, 0x12 },
        { SDL_SCANCODE_0, '0' }, { SDL_SCANCODE_KP_0, 0x60 },
        { SDL_SCANCODE_GRAVE, 0xC0 }, { SDL_SCANCODE_MINUS, 0xBD }, { SDL_SCANCODE_EQUALS, 0xBB },
        { SDL_SCANCODE_LEFTBRACKET, 0xDB }, { SDL_SCANCODE_RIGHTBRACKET, 0xDD },
        { SDL_SCANCODE_BACKSLASH, 0xDC }, { SDL_SCANCODE_SEMICOLON, 0xBA },
        { SDL_SCANCODE_APOSTROPHE, 0xDE }, { SDL_SCANCODE_COMMA, 0xBC }, { SDL_SCANCODE_PERIOD, 0xBE },
        { SDL_SCANCODE_SLASH, 0xBF },
        { SDL_SCANCODE_HOME, 0x24 }, { SDL_SCANCODE_PAGEUP, 0x21 }, { SDL_SCANCODE_END, 0x23 },
        { SDL_SCANCODE_PAGEDOWN, 0x22 }, { SDL_SCANCODE_INSERT, 0x2D }, { SDL_SCANCODE_DELETE, 0x2E },
        { SDL_SCANCODE_KP_PERIOD, 0x6E }, { SDL_SCANCODE_KP_MULTIPLY, 0x6A }, { SDL_SCANCODE_KP_PLUS, 0x6B },
        { SDL_SCANCODE_KP_MINUS, 0x6D }, { SDL_SCANCODE_KP_DIVIDE, 0x6F },
    };
    size_t i;
    /* (in both, the letters, the digits from 1 and the function keys follow one another) */
    if (sc >= SDL_SCANCODE_A && sc <= SDL_SCANCODE_Z)
        return 'A' + (int)(sc - SDL_SCANCODE_A);
    if (sc >= SDL_SCANCODE_1 && sc <= SDL_SCANCODE_9)
        return '1' + (int)(sc - SDL_SCANCODE_1);
    if (sc >= SDL_SCANCODE_KP_1 && sc <= SDL_SCANCODE_KP_9)
        return 0x61 + (int)(sc - SDL_SCANCODE_KP_1);
    if (sc >= SDL_SCANCODE_F1 && sc <= SDL_SCANCODE_F12)
        return 0x70 + (int)(sc - SDL_SCANCODE_F1);
    for (i = 0; i < sizeof k_keys / sizeof k_keys[0]; i++)
        if (k_keys[i].sc == sc)
            return k_keys[i].vk;
    return 0;
}

/* ---- the events ------------------------------------------------------------------- */
static void translate(const SDL_Event *ev)
{
    int vk, w, h, what;
    switch (ev->type) {
    case SDL_EVENT_KEY_DOWN:
    case SDL_EVENT_KEY_UP:
        vk = vk_of(ev->key.scancode);
        if (vk && !ev->key.repeat)
            qpush(HOST_EV_KEY, vk, ev->key.down, 0, 0);
        break;
    case SDL_EVENT_FINGER_DOWN:
    case SDL_EVENT_FINGER_MOTION:
    case SDL_EVENT_FINGER_UP:
    case SDL_EVENT_FINGER_CANCELED:
        what = ev->type == SDL_EVENT_FINGER_DOWN ? HOST_TOUCH_DOWN
               : ev->type == SDL_EVENT_FINGER_MOTION ? HOST_TOUCH_MOVED : HOST_TOUCH_UP;
        host_window_pixels(&w, &h);
        /* (SDL has them from 0 to 1, the first pixel to the last) */
        /* (a pen is no finger, and has its own number) */
        qpush(HOST_EV_TOUCH, (int)ev->tfinger.fingerID + (ev->tfinger.touchID == SDL_PEN_TOUCHID ? 1000 : 0), what, ev->tfinger.x * (float)(w - 1),
              ev->tfinger.y * (float)(h - 1));
        break;
    case SDL_EVENT_QUIT:
        qpush(HOST_EV_CLOSE, 0, 0, 0, 0);
        break;
    default:
        break;
    }
}

int host_poll_event(host_event *ev, uint32_t wait_ms)
{
    SDL_Event e;
    const char *why;
    while (SDL_PollEvent(&e))
        translate(&e);
    if (qpop(ev))
        return 1;
    if ((why = atomic_exchange(&s_failed, NULL)) != NULL) {
        host_message_box(why, NULL);
        ev->type = HOST_EV_CLOSE;
        return 1;
    }
    if (wait_ms && SDL_WaitEventTimeout(&e, wait_ms == 0xFFFFFFFFu ? -1 : (Sint32)wait_ms))
        translate(&e);
    return qpop(ev);
}

void host_message_box(const char *text, const char *caption)
{
    fprintf(stderr, "%s: %s\n", caption ? caption : APP_NAME, text ? text : "");
    SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, caption ? caption : APP_NAME, text ? text : "", s_win);
}

/* ---- the phone's motor -------------------------------------------------------------- */
int host_body_rumble(int on)
{
    static atomic_int was, there = 1;
    JNIEnv *env;
    if (was == (on != 0) || !s_class)
        return there;
    was = on != 0;
    env = (JNIEnv *)SDL_GetAndroidJNIEnv();
    if (env)
        there = (*env)->CallStaticBooleanMethod(env, s_class, s_rumble, (jboolean)(on != 0));
    return there;
}

/* ---- sound out: an SDL audio stream pulling the platform's mixer ------------------- */
static SDL_AudioStream *s_out;
static host_audio_fn s_afn;
static void *s_auser;
static atomic_int s_quiet;

JAVA(quiet)(JNIEnv *env, jclass cls, jboolean on)
{
    (void)env;
    (void)cls;
    s_quiet = on != 0;
}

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
        s_afn(buf, frames, s_auser);
        if (s_quiet)                    /* (the game's sound goes on, unheard) */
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
    fprintf(stderr, "host: sound: %s\n", SDL_GetCurrentAudioDriver());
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
int host_pad_name(int i, char *name, int size) { return sdl_pads_name(i, name, size); }

/* ---- the end ------------------------------------------------------------------------ */
void host_shutdown(void)
{
    JNIEnv *env = (JNIEnv *)SDL_GetAndroidJNIEnv();
    host_body_rumble(0);
    host_audio_close();
    sdl_pads_quit();
    if (env && s_class)                 /* the activity goes with the program, and is not started again */
        (*env)->CallStaticVoidMethod(env, s_class, s_over);
}
