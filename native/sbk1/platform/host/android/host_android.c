/* host_android.c: the Android app: a native activity. Java is Bluetooth alone (near_android.c). Fingers, keys
 * and game controllers, sound through AAudio, the window the Vulkan renderer draws on.
 * host/posix has time, threads and files.
 *
 * Android has the app's main thread. It calls the functions ANativeActivity_onCreate names,
 * and what comes in between (input, a tick four times a second, a wish of the game's) comes
 * through its looper. All that is asked of Java is asked there. The program (os/main.c, its
 * main built as sbk_main) runs on a thread of its own, which starts with the first window and
 * takes the events from a queue. An app is not left by itself: it goes to the background,
 * where the game stands still, and may be ended there without a word; what was saved is on
 * the disk by then. When the program ends, so does the process.
 *
 * For checks, a debuggable package takes the program's options and environment from the
 * intent that starts it, parted by |: am start ... --es args "--script|FILE" --es env "A=1|B=2" */
#define _GNU_SOURCE
#include <aaudio/AAudio.h>
#include <android/asset_manager.h>
#include <android/configuration.h>
#include <android/input.h>
#include <android/keycodes.h>
#include <android/log.h>
#include <android/looper.h>
#include <android/native_activity.h>
#include <android/native_window.h>
#include <dlfcn.h>
#include <jni.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/eventfd.h>
#include <sys/timerfd.h>
#include <time.h>
#include <unistd.h>

#include "host.h"
#include "host_android.h"
#include "near_android.h"
#include "../../os/packrt.h"

#define TAG "snowboardkids"
#define STACK (16u << 20)
#define TICK_MS 250
#define LET_GO_MS 2000                  /* how long a window that goes is waited for */

int sbk_main(int argc, char **argv);    /* os/main.c */

static ANativeActivity *s_act;
static pthread_mutex_t s_m = PTHREAD_MUTEX_INITIALIZER;     /* all that both sides see */
static pthread_cond_t s_c;
static int s_wake = -1, s_timer = -1;
static atomic_int s_over;               /* the program has come to its end */

static void wake(void)
{
    uint64_t one = 1;
    if (s_wake >= 0 && write(s_wake, &one, sizeof one) < 0) { /* (it is awake) */ }
}

/* s_m held: 0 when the time is up */
static int wait_until(const struct timespec *t) { return pthread_cond_timedwait(&s_c, &s_m, t) == 0; }

static struct timespec later(int ms)
{
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    t.tv_nsec += (long)(ms % 1000) * 1000000L;
    t.tv_sec += ms / 1000 + t.tv_nsec / 1000000000L;
    t.tv_nsec %= 1000000000L;
    return t;
}

/* ---- the queue the app fills and host_poll_event empties ------------------------------- */
#define QMAX 512
static host_event s_q[QMAX];
static int s_qh, s_qt;

static void qpush(int type, int vk, int down, float x, float y)
{
    int n;
    pthread_mutex_lock(&s_m);
    n = (s_qt + 1) % QMAX;
    if (n != s_qh) {
        s_q[s_qt] = (host_event){ type, vk, down, x, y };
        s_qt = n;
    }
    pthread_cond_broadcast(&s_c);
    pthread_mutex_unlock(&s_m);
}

int host_poll_event(host_event *ev, uint32_t wait_ms)
{
    struct timespec t = later((int)(wait_ms > 1000 ? 1000 : wait_ms));
    int got = 0;
    pthread_mutex_lock(&s_m);
    while (s_qh == s_qt && wait_ms && wait_until(&t))
        ;
    if (s_qh != s_qt) {
        *ev = s_q[s_qh];
        s_qh = (s_qh + 1) % QMAX;
        got = 1;
    }
    pthread_mutex_unlock(&s_m);
    return got;
}

/* ---- Java, on the app's main thread ------------------------------------------------------ */
static JNIEnv *J;

static int thrown(void)
{
    if (!(*J)->ExceptionCheck(J))
        return 0;
    (*J)->ExceptionClear(J);
    return 1;
}

static jmethodID method(jobject o, const char *name, const char *sig)
{
    jclass c;
    jmethodID m;
    if (!o)
        return NULL;
    c = (*J)->GetObjectClass(J, o);
    m = (*J)->GetMethodID(J, c, name, sig);
    (*J)->DeleteLocalRef(J, c);
    return thrown() ? NULL : m;
}

/* a method called: what it gives, NULL or 0 when there is no such thing or it failed */
static jobject obj(jobject o, const char *name, const char *sig, ...)
{
    jmethodID m = method(o, name, sig);
    jobject r = NULL;
    va_list a;
    if (!m)
        return NULL;
    va_start(a, sig);
    r = (*J)->CallObjectMethodV(J, o, m, a);
    va_end(a);
    return thrown() ? NULL : r;
}

static int num(jobject o, const char *name, const char *sig, ...)
{
    jmethodID m = method(o, name, sig);
    int r;
    va_list a;
    if (!m)
        return 0;
    va_start(a, sig);
    if (strchr(sig, ')')[1] == 'Z')
        r = (*J)->CallBooleanMethodV(J, o, m, a);
    else
        r = (*J)->CallIntMethodV(J, o, m, a);
    va_end(a);
    return thrown() ? 0 : r;
}

static void run(jobject o, const char *name, const char *sig, ...)
{
    jmethodID m = method(o, name, sig);
    va_list a;
    if (!m)
        return;
    va_start(a, sig);
    (*J)->CallVoidMethodV(J, o, m, a);
    va_end(a);
    thrown();
}

static jclass class_of(const char *name)
{
    jclass c = (*J)->FindClass(J, name);
    return thrown() ? NULL : c;
}

static jobject class_obj(const char *cls, const char *name, const char *sig, ...)
{
    jclass c = class_of(cls);
    jmethodID m = c ? (*J)->GetStaticMethodID(J, c, name, sig) : NULL;
    jobject r;
    va_list a;
    if (thrown() || !m)
        return NULL;
    va_start(a, sig);
    r = (*J)->CallStaticObjectMethodV(J, c, m, a);
    va_end(a);
    return thrown() ? NULL : r;
}

static void string_of(jobject s, char *out, size_t n)
{
    const char *c = s ? (*J)->GetStringUTFChars(J, (jstring)s, NULL) : NULL;
    snprintf(out, n, "%s", c ? c : "");
    if (c)
        (*J)->ReleaseStringUTFChars(J, (jstring)s, c);
    thrown();
}

static int s_frames;
static void frame_push(void) { s_frames = (*J)->PushLocalFrame(J, 64) == 0; thrown(); }
static void frame_pop(void) { if (s_frames) (*J)->PopLocalFrame(J, NULL); }

/* ---- game controllers ---------------------------------------------------------------------- */
typedef struct Pad {
    int on, dev;
    unsigned buttons;
    float x, y, rx, ry, lt, rt, hx, hy;
    char name[64];
    jobject motor;                      /* its Vibrator; the main thread's alone */
    int has_motor, wanted, runs;
} Pad;
static Pad s_pad[HOST_PADS];
static struct { jobject motor; int has, wanted, runs; } s_phone;    /* the telephone's own */

static int pad_of(int dev)
{
    int i;
    for (i = 0; i < HOST_PADS; i++)
        if (s_pad[i].on && s_pad[i].dev == dev)
            return i;
    return -1;
}

/* a device that has come, or has been heard of first by a button; s_m not held */
static int pad_add(int dev, jobject d)
{
    char name[64];
    jobject motor;
    int i, has;
    if (pad_of(dev) >= 0)
        return pad_of(dev);
    for (i = 0; i < HOST_PADS && s_pad[i].on; i++)
        ;
    if (i == HOST_PADS)
        return -1;
    if (!d)
        d = class_obj("android/view/InputDevice", "getDevice", "(I)Landroid/view/InputDevice;", dev);
    if (!d)
        return -1;
    string_of(obj(d, "getName", "()Ljava/lang/String;"), name, sizeof name);
    motor = obj(d, "getVibrator", "()Landroid/os/Vibrator;");
    has = num(motor, "hasVibrator", "()Z");
    pthread_mutex_lock(&s_m);
    memset(&s_pad[i], 0, sizeof s_pad[i]);
    s_pad[i].dev = dev;
    s_pad[i].has_motor = has;
    s_pad[i].motor = has ? (*J)->NewGlobalRef(J, motor) : NULL;
    snprintf(s_pad[i].name, sizeof s_pad[i].name, "%s", name);
    s_pad[i].on = 1;
    pthread_mutex_unlock(&s_m);
    fprintf(stderr, "host: controller %d: %s\n", i + 1, name);
    return i;
}

#define GAMEPAD(s) (((s) & AINPUT_SOURCE_GAMEPAD) == AINPUT_SOURCE_GAMEPAD)
#define JOYSTICK(s) (((s) & AINPUT_SOURCE_JOYSTICK) == AINPUT_SOURCE_JOYSTICK)

/* what is connected, looked at once a second */
static void pads_look(void)
{
    jintArray ids = (jintArray)class_obj("android/view/InputDevice", "getDeviceIds", "()[I");
    jint id[64];
    int n = ids ? (*J)->GetArrayLength(J, ids) : 0, i, k;
    if (!ids)
        return;
    n = n > 64 ? 64 : n;
    (*J)->GetIntArrayRegion(J, ids, 0, n, id);
    if (thrown())
        return;
    for (k = 0; k < HOST_PADS; k++) {
        for (i = 0; i < n && !(s_pad[k].on && id[i] == s_pad[k].dev); i++)
            ;
        if (s_pad[k].on && i == n) {
            jobject motor = s_pad[k].motor;
            pthread_mutex_lock(&s_m);
            memset(&s_pad[k], 0, sizeof s_pad[k]);
            pthread_mutex_unlock(&s_m);
            if (motor)
                (*J)->DeleteGlobalRef(J, motor);
        }
    }
    for (i = 0; i < n; i++) {
        jobject d;
        int src;
        if (pad_of(id[i]) >= 0)
            continue;
        d = class_obj("android/view/InputDevice", "getDevice", "(I)Landroid/view/InputDevice;", id[i]);
        src = num(d, "getSources", "()I");
        if (GAMEPAD(src) && JOYSTICK(src) && !num(d, "isVirtual", "()Z"))
            pad_add(id[i], d);
        if (d)
            (*J)->DeleteLocalRef(J, d);
    }
}

static void motor_set(jobject motor, int on)
{
    if (on) {                           /* (nothing, then ten seconds of it, over and over) */
        jlong times[2] = { 0, 10000 };
        jlongArray t = (*J)->NewLongArray(J, 2);
        jobject e;
        if (thrown() || !t)
            return;
        (*J)->SetLongArrayRegion(J, t, 0, 2, times);
        e = class_obj("android/os/VibrationEffect", "createWaveform", "([JI)Landroid/os/VibrationEffect;", t, 0);
        if (e)
            run(motor, "vibrate", "(Landroid/os/VibrationEffect;)V", e);
    } else {
        run(motor, "cancel", "()V");
    }
}

static int s_active = 1;                /* in front, and has the focus */
static void motors_run(void)
{
    int i, want;
    for (i = 0; i < HOST_PADS; i++)
        if (s_pad[i].motor && (want = s_pad[i].wanted && s_active) != s_pad[i].runs)
            motor_set(s_pad[i].motor, s_pad[i].runs = want);
    if (s_phone.motor && (want = s_phone.wanted && s_active) != s_phone.runs)
        motor_set(s_phone.motor, s_phone.runs = want);
}

int host_pad_there(int i) { return i >= 0 && i < HOST_PADS && s_pad[i].on; }

int host_pad_read(int i, host_pad *p)
{
    const Pad *d;
    memset(p, 0, sizeof *p);
    if (!host_pad_there(i))
        return 0;
    pthread_mutex_lock(&s_m);
    d = &s_pad[i];
    p->x = d->x;
    p->y = d->y;
    p->rx = d->rx;
    p->ry = d->ry;
    p->buttons = d->buttons | (d->lt > 0.5f ? 1u << 10 : 0) | (d->rt > 0.5f ? 1u << 11 : 0) | (d->hy < -0.5f ? 1u << 12 : 0)
                 | (d->hx > 0.5f ? 1u << 13 : 0) | (d->hy > 0.5f ? 1u << 14 : 0) | (d->hx < -0.5f ? 1u << 15 : 0);
    pthread_mutex_unlock(&s_m);
    return 1;
}

int host_pad_rumble(int i, int on)
{
    int has, turns;
    if (i < 0 || i >= HOST_PADS)
        return 0;
    on = on != 0;
    pthread_mutex_lock(&s_m);
    if (s_pad[i].on || i > 0) {
        has = s_pad[i].has_motor;
        turns = has && s_pad[i].wanted != on;
        s_pad[i].wanted = has && on;
        if (i == 0 && s_phone.wanted) {
            s_phone.wanted = 0;
            turns = 1;
        }
    } else {
        has = s_phone.has;
        turns = has && s_phone.wanted != on;
        s_phone.wanted = has && on;
    }
    pthread_mutex_unlock(&s_m);
    if (turns)
        wake();
    return has;
}

int host_pad_name(int i, char *buf, int n)
{
    if (!host_pad_there(i))
        return 0;
    pthread_mutex_lock(&s_m);
    snprintf(buf, (size_t)n, "%s", s_pad[i].name);
    pthread_mutex_unlock(&s_m);
    return 1;
}

static int pad_bit(int key)
{
    switch (key) {
    case AKEYCODE_BUTTON_A: return 0;
    case AKEYCODE_BUTTON_B: return 1;
    case AKEYCODE_BUTTON_X: return 2;
    case AKEYCODE_BUTTON_Y: return 3;
    case AKEYCODE_BUTTON_L1: return 4;
    case AKEYCODE_BUTTON_R1: return 5;
    case AKEYCODE_BACK: case AKEYCODE_BUTTON_SELECT: return 6;
    case AKEYCODE_MENU: case AKEYCODE_BUTTON_START: return 7;
    case AKEYCODE_BUTTON_THUMBL: return 8;
    case AKEYCODE_BUTTON_THUMBR: return 9;
    case AKEYCODE_BUTTON_L2: return 10;
    case AKEYCODE_BUTTON_R2: return 11;
    case AKEYCODE_DPAD_UP: return 12;
    case AKEYCODE_DPAD_RIGHT: return 13;
    case AKEYCODE_DPAD_DOWN: return 14;
    case AKEYCODE_DPAD_LEFT: return 15;
    }
    return -1;
}

/* ---- keys and fingers ---------------------------------------------------------------------- */
/* Android's key to a Win32 virtual key */
static int vk_of(int k)
{
    static const struct { short key; unsigned char vk; } more[] = {
        { AKEYCODE_ESCAPE, 0x1B }, { AKEYCODE_ENTER, 0x0D }, { AKEYCODE_NUMPAD_ENTER, 0x0D }, { AKEYCODE_SPACE, 0x20 },
        { AKEYCODE_TAB, 0x09 }, { AKEYCODE_DEL, 0x08 }, { AKEYCODE_DPAD_LEFT, 0x25 }, { AKEYCODE_DPAD_UP, 0x26 },
        { AKEYCODE_DPAD_RIGHT, 0x27 }, { AKEYCODE_DPAD_DOWN, 0x28 }, { AKEYCODE_SHIFT_LEFT, 0x10 },
        { AKEYCODE_SHIFT_RIGHT, 0x10 }, { AKEYCODE_CTRL_LEFT, 0x11 }, { AKEYCODE_CTRL_RIGHT, 0x11 },
        { AKEYCODE_ALT_LEFT, 0x12 }, { AKEYCODE_ALT_RIGHT, 0x12 }, { AKEYCODE_MOVE_HOME, 0x24 }, { AKEYCODE_MOVE_END, 0x23 },
        { AKEYCODE_PAGE_UP, 0x21 }, { AKEYCODE_PAGE_DOWN, 0x22 }, { AKEYCODE_INSERT, 0x2D }, { AKEYCODE_FORWARD_DEL, 0x2E },
        { AKEYCODE_GRAVE, 0xC0 }, { AKEYCODE_MINUS, 0xBD }, { AKEYCODE_EQUALS, 0xBB }, { AKEYCODE_LEFT_BRACKET, 0xDB },
        { AKEYCODE_RIGHT_BRACKET, 0xDD }, { AKEYCODE_BACKSLASH, 0xDC }, { AKEYCODE_SEMICOLON, 0xBA },
        { AKEYCODE_APOSTROPHE, 0xDE }, { AKEYCODE_COMMA, 0xBC }, { AKEYCODE_PERIOD, 0xBE }, { AKEYCODE_SLASH, 0xBF },
        { AKEYCODE_NUMPAD_DIVIDE, 0x6F }, { AKEYCODE_NUMPAD_MULTIPLY, 0x6A }, { AKEYCODE_NUMPAD_SUBTRACT, 0x6D },
        { AKEYCODE_NUMPAD_ADD, 0x6B }, { AKEYCODE_NUMPAD_DOT, 0x6E } };
    size_t i;
    if (k >= AKEYCODE_A && k <= AKEYCODE_Z)
        return 'A' + k - AKEYCODE_A;
    if (k >= AKEYCODE_0 && k <= AKEYCODE_9)
        return '0' + k - AKEYCODE_0;
    if (k >= AKEYCODE_F1 && k <= AKEYCODE_F12)
        return 0x70 + k - AKEYCODE_F1;
    if (k >= AKEYCODE_NUMPAD_0 && k <= AKEYCODE_NUMPAD_9)
        return 0x60 + k - AKEYCODE_NUMPAD_0;
    for (i = 0; i < sizeof more / sizeof more[0]; i++)
        if (more[i].key == k)
            return more[i].vk;
    return 0;
}

static int on_key(const AInputEvent *e)
{
    int key = AKeyEvent_getKeyCode(e), down = AKeyEvent_getAction(e) == AKEY_EVENT_ACTION_DOWN, dev = AInputEvent_getDeviceId(e);
    int bit = pad_bit(key), i = pad_of(dev);
    if (AKeyEvent_getAction(e) > AKEY_EVENT_ACTION_UP)
        return 0;
    if (i < 0 && bit >= 0 && GAMEPAD(AInputEvent_getSource(e)))
        i = pad_add(dev, NULL);
    if (i >= 0 && bit >= 0) {
        pthread_mutex_lock(&s_m);
        if (down)
            s_pad[i].buttons |= 1u << bit;
        else
            s_pad[i].buttons &= ~(1u << bit);
        pthread_mutex_unlock(&s_m);
        return 1;
    }
    if (key == AKEYCODE_BACK) {
        if (!down && !(AKeyEvent_getFlags(e) & AKEY_EVENT_FLAG_CANCELED))
            qpush(HOST_EV_BACK, 0, 0, 0, 0);
        return 1;
    }
    if (!vk_of(key))
        return 0;                       /* (the volume's keys among them: the system's) */
    if (AKeyEvent_getRepeatCount(e) == 0)
        qpush(HOST_EV_KEY, vk_of(key), down, 0, 0);
    return 1;
}

static float axis(const AInputEvent *e, int a) { return AMotionEvent_getAxisValue(e, a, 0); }

static int on_motion(const AInputEvent *e)
{
    int src = AInputEvent_getSource(e), act = AMotionEvent_getAction(e), kind = act & AMOTION_EVENT_ACTION_MASK, i;
    size_t which = (size_t)(act & AMOTION_EVENT_ACTION_POINTER_INDEX_MASK) >> AMOTION_EVENT_ACTION_POINTER_INDEX_SHIFT;
    size_t k, n = AMotionEvent_getPointerCount(e);
    if (JOYSTICK(src)) {
        if ((i = pad_of(AInputEvent_getDeviceId(e))) < 0 && (i = pad_add(AInputEvent_getDeviceId(e), NULL)) < 0)
            return 0;
        pthread_mutex_lock(&s_m);
        s_pad[i].x = axis(e, AMOTION_EVENT_AXIS_X);
        s_pad[i].y = axis(e, AMOTION_EVENT_AXIS_Y);
        s_pad[i].rx = axis(e, AMOTION_EVENT_AXIS_Z);
        s_pad[i].ry = axis(e, AMOTION_EVENT_AXIS_RZ);
        s_pad[i].hx = axis(e, AMOTION_EVENT_AXIS_HAT_X);
        s_pad[i].hy = axis(e, AMOTION_EVENT_AXIS_HAT_Y);
        /* (a controller has its triggers on one pair of axes or the other) */
        s_pad[i].lt = axis(e, AMOTION_EVENT_AXIS_LTRIGGER) + axis(e, AMOTION_EVENT_AXIS_BRAKE);
        s_pad[i].rt = axis(e, AMOTION_EVENT_AXIS_RTRIGGER) + axis(e, AMOTION_EVENT_AXIS_GAS);
        pthread_mutex_unlock(&s_m);
        return 1;
    }
    if (!(src & AINPUT_SOURCE_CLASS_POINTER))
        return 0;
    switch (kind) {
    case AMOTION_EVENT_ACTION_DOWN:
    case AMOTION_EVENT_ACTION_POINTER_DOWN:
        qpush(HOST_EV_TOUCH, AMotionEvent_getPointerId(e, which), HOST_TOUCH_DOWN, AMotionEvent_getX(e, which), AMotionEvent_getY(e, which));
        return 1;
    case AMOTION_EVENT_ACTION_UP:
    case AMOTION_EVENT_ACTION_POINTER_UP:
        qpush(HOST_EV_TOUCH, AMotionEvent_getPointerId(e, which),
              AMotionEvent_getFlags(e) & AKEY_EVENT_FLAG_CANCELED ? HOST_TOUCH_LOST : HOST_TOUCH_UP,
              AMotionEvent_getX(e, which), AMotionEvent_getY(e, which));
        return 1;
    case AMOTION_EVENT_ACTION_MOVE:
    case AMOTION_EVENT_ACTION_CANCEL:
        for (k = 0; k < n; k++)
            qpush(HOST_EV_TOUCH, AMotionEvent_getPointerId(e, k), kind == AMOTION_EVENT_ACTION_MOVE ? HOST_TOUCH_MOVED : HOST_TOUCH_LOST,
                  AMotionEvent_getX(e, k), AMotionEvent_getY(e, k));
        return 1;
    }
    return 0;
}

static int input_comes(int fd, int events, void *data)
{
    AInputQueue *q = (AInputQueue *)data;
    AInputEvent *e;
    (void)fd;
    (void)events;
    while (AInputQueue_getEvent(q, &e) >= 0) {
        int done;
        if (AInputQueue_preDispatchEvent(q, e))
            continue;
        frame_push();
        done = AInputEvent_getType(e) == AINPUT_EVENT_TYPE_KEY ? on_key(e)
               : AInputEvent_getType(e) == AINPUT_EVENT_TYPE_MOTION ? on_motion(e) : 0;
        frame_pop();
        AInputQueue_finishEvent(q, e, done);
    }
    return 1;
}

/* ---- the window ----------------------------------------------------------------------------- */
static ANativeWindow *s_win;
static unsigned s_serial, s_held;       /* the number of the last window; of the one the renderer holds */
static _Atomic float s_scale = 2;       /* pixels to a point */
static float s_safe[4];

ANativeWindow *host_android_hold(unsigned *serial)
{
    ANativeWindow *w;
    pthread_mutex_lock(&s_m);
    w = s_win;
    s_held = *serial = w ? s_serial : 0;
    pthread_mutex_unlock(&s_m);
    return w;
}

void host_android_let_go(void)
{
    pthread_mutex_lock(&s_m);
    s_held = 0;
    pthread_cond_broadcast(&s_c);
    pthread_mutex_unlock(&s_m);
}

unsigned host_android_window(void)
{
    unsigned n;
    pthread_mutex_lock(&s_m);
    n = s_win ? s_serial : 0;
    pthread_mutex_unlock(&s_m);
    return n;
}

int host_window_open(int width, int height, const char *title)
{
    (void)width; (void)height; (void)title;
    return 1;
}
void host_window_was(int width, int height, int full) { (void)width; (void)height; (void)full; }
int  host_window_state(int *width, int *height, int *full) { (void)width; (void)height; (void)full; return 0; }
void host_window_full(int on) { (void)on; }
void host_window_pointer(int on) { (void)on; }
void host_window_close(void) { }
void *host_window_handle(void) { return s_act; }        /* (the renderer asks for the window itself) */
void host_present(const uint32_t *argb, int w, int h) { (void)argb; (void)w; (void)h; }

void host_window_pixels(int *w, int *h)
{
    pthread_mutex_lock(&s_m);
    *w = s_win ? ANativeWindow_getWidth(s_win) : 0;
    *h = s_win ? ANativeWindow_getHeight(s_win) : 0;
    pthread_mutex_unlock(&s_m);
}

/* (one that has gone and is still held is one to look after) */
int host_window_seen(void)
{
    int r;
    pthread_mutex_lock(&s_m);
    r = s_win != NULL || s_held != 0;
    pthread_mutex_unlock(&s_m);
    return r;
}

int host_touch(float *scale, float safe[4])
{
    *scale = atomic_load(&s_scale);
    pthread_mutex_lock(&s_m);
    memcpy(safe, s_safe, sizeof s_safe);
    pthread_mutex_unlock(&s_m);
    return 1;
}

static jobject decor(void)
{
    return obj(obj(s_act->clazz, "getWindow", "()Landroid/view/Window;"), "getDecorView", "()Landroid/view/View;");
}

static void scale_read(void)
{
    AConfiguration *c = AConfiguration_new();
    int d;
    AConfiguration_fromAssetManager(c, s_act->assetManager);
    d = AConfiguration_getDensity(c);
    atomic_store(&s_scale, d > 0 && d < ACONFIGURATION_DENSITY_ANY ? (float)d / 160 : 2);
    AConfiguration_delete(c);
}

/* what of it is under a camera */
static void safe_read(void)
{
    jobject cut = obj(obj(decor(), "getRootWindowInsets", "()Landroid/view/WindowInsets;"), "getDisplayCutout", "()Landroid/view/DisplayCutout;");
    float s[4] = { 0, 0, 0, 0 };
    if (cut) {
        s[0] = (float)num(cut, "getSafeInsetLeft", "()I");
        s[1] = (float)num(cut, "getSafeInsetTop", "()I");
        s[2] = (float)num(cut, "getSafeInsetRight", "()I");
        s[3] = (float)num(cut, "getSafeInsetBottom", "()I");
    }
    pthread_mutex_lock(&s_m);
    memcpy(s_safe, s, sizeof s);
    pthread_mutex_unlock(&s_m);
}

/* nothing of the system over the picture; its bars come for a moment when they are pulled in */
static void immersive(void)
{
    jobject w = obj(s_act->clazz, "getWindow", "()Landroid/view/Window;"), d = decor();
    if (s_act->sdkVersion >= 30) {
        jobject c;
        jclass t = class_of("android/view/WindowInsets$Type");
        jmethodID bars = t ? (*J)->GetStaticMethodID(J, t, "systemBars", "()I") : NULL;
        run(w, "setDecorFitsSystemWindows", "(Z)V", JNI_FALSE);
        c = obj(w, "getInsetsController", "()Landroid/view/WindowInsetsController;");
        if (!thrown() && c && bars) {
            int which = (*J)->CallStaticIntMethod(J, t, bars);
            thrown();
            run(c, "setSystemBarsBehavior", "(I)V", 2);
            run(c, "hide", "(I)V", which);
        }
    } else {                            /* sticky, no navigation, full screen, laid out as if they were gone */
        run(d, "setSystemUiVisibility", "(I)V", 0x1000 | 0x2 | 0x4 | 0x100 | 0x200 | 0x400);
    }
}

/* as many pictures a second as the display can show at this size */
static void fastest(void)
{
    jobject w = obj(s_act->clazz, "getWindow", "()Landroid/view/Window;"), a = obj(w, "getAttributes", "()Landroid/view/WindowManager$LayoutParams;");
    jobject disp = obj(obj(s_act->clazz, "getWindowManager", "()Landroid/view/WindowManager;"), "getDefaultDisplay", "()Landroid/view/Display;");
    jobject now = obj(disp, "getMode", "()Landroid/view/Display$Mode;");
    jobjectArray all = (jobjectArray)obj(disp, "getSupportedModes", "()[Landroid/view/Display$Mode;");
    int i, n = all ? (*J)->GetArrayLength(J, all) : 0, best = 0;
    float most = 0;
    for (i = 0; i < n && now; i++) {
        jobject m = (*J)->GetObjectArrayElement(J, all, i);
        jmethodID rate = method(m, "getRefreshRate", "()F");
        float hz = rate ? (*J)->CallFloatMethod(J, m, rate) : 0;
        thrown();
        if (hz > most && num(m, "getPhysicalWidth", "()I") == num(now, "getPhysicalWidth", "()I")) {
            most = hz;
            best = num(m, "getModeId", "()I");
        }
    }
    if (best && a) {
        jclass c = (*J)->GetObjectClass(J, a);
        jfieldID f = (*J)->GetFieldID(J, c, "preferredDisplayModeId", "I");
        if (!thrown() && f) {
            (*J)->SetIntField(J, a, f, best);
            run(w, "setAttributes", "(Landroid/view/WindowManager$LayoutParams;)V", a);
        }
        fprintf(stderr, "host: the display shows up to %.0f pictures a second\n", (double)most);
    }
}

/* ---- a message ------------------------------------------------------------------------------- */
static struct { char text[512], caption[64]; int asked, done; jobject box; } s_say;

/* (the caller waits until it was read) */
void host_message_box(const char *text, const char *caption)
{
    fprintf(stderr, "%s: %s\n", caption, text);
    pthread_mutex_lock(&s_m);
    snprintf(s_say.text, sizeof s_say.text, "%s", text);
    snprintf(s_say.caption, sizeof s_say.caption, "%s", caption);
    s_say.done = 0;
    s_say.asked = 1;
    pthread_mutex_unlock(&s_m);
    wake();
    pthread_mutex_lock(&s_m);
    while (!s_say.done)
        pthread_cond_wait(&s_c, &s_m);
    pthread_mutex_unlock(&s_m);
}

void host_android_fail(const char *text)
{
    static atomic_int once;
    if (!atomic_exchange(&once, 1)) {
        host_message_box(text, "Snowboard Kids");
        qpush(HOST_EV_CLOSE, 0, 0, 0, 0);
    }
}

static void say_done(void)
{
    if (s_say.box)
        (*J)->DeleteGlobalRef(J, s_say.box);
    s_say.box = NULL;
    pthread_mutex_lock(&s_m);
    s_say.done = 1;
    pthread_cond_broadcast(&s_c);
    pthread_mutex_unlock(&s_m);
}

static void say_run(void)
{
    char text[512], caption[64];
    int asked;
    pthread_mutex_lock(&s_m);
    asked = s_say.asked;
    s_say.asked = 0;
    snprintf(text, sizeof text, "%s", s_say.text);
    snprintf(caption, sizeof caption, "%s", s_say.caption);
    pthread_mutex_unlock(&s_m);
    if (asked) {
#define CS "Ljava/lang/CharSequence;"
#define AB "Landroid/app/AlertDialog$Builder;"
        jclass c = class_of("android/app/AlertDialog$Builder");
        jmethodID m = c ? (*J)->GetMethodID(J, c, "<init>", "(Landroid/content/Context;)V") : NULL;
        jobject b = m ? (*J)->NewObject(J, c, m, s_act->clazz) : NULL, box;
        if (thrown())
            b = NULL;
        obj(b, "setTitle", "(" CS ")" AB, (*J)->NewStringUTF(J, caption));
        obj(b, "setMessage", "(" CS ")" AB, (*J)->NewStringUTF(J, text));
        obj(b, "setCancelable", "(Z)" AB, JNI_FALSE);
        obj(b, "setPositiveButton", "(" CS "Landroid/content/DialogInterface$OnClickListener;)" AB, (*J)->NewStringUTF(J, "OK"), NULL);
        box = obj(b, "show", "()Landroid/app/AlertDialog;");
        s_say.box = box ? (*J)->NewGlobalRef(J, box) : NULL;
        if (!s_say.box)
            say_done();
    } else if (s_say.box && !num(s_say.box, "isShowing", "()Z")) {
        say_done();
    }
}

/* ---- sound out ---------------------------------------------------------------------------------- */
static struct {
    AAudioStream *st;
    host_audio_fn fn;
    void *user;
    int rate, asked, runs;
    atomic_int broken;
} s_snd;

static aaudio_data_callback_result_t sound_fill(AAudioStream *st, void *user, void *out, int32_t frames)
{
    (void)st;
    (void)user;
    s_snd.fn((float *)out, frames, s_snd.user);
    return AAUDIO_CALLBACK_RESULT_CONTINUE;
}

/* the headphones were pulled, or the like: the main thread opens it again */
static void sound_broke(AAudioStream *st, void *user, aaudio_result_t why)
{
    (void)st;
    (void)user;
    fprintf(stderr, "host: sound: %s\n", AAudio_convertResultToText(why));
    atomic_store(&s_snd.broken, 1);
    wake();
}

static int sound_start(void)
{
    AAudioStreamBuilder *b;
    aaudio_result_t r = AAudio_createStreamBuilder(&b);
    if (r != AAUDIO_OK)
        return 0;
    AAudioStreamBuilder_setFormat(b, AAUDIO_FORMAT_PCM_FLOAT);
    AAudioStreamBuilder_setChannelCount(b, 2);
    AAudioStreamBuilder_setSampleRate(b, s_snd.rate);
    AAudioStreamBuilder_setUsage(b, AAUDIO_USAGE_GAME);
    AAudioStreamBuilder_setPerformanceMode(b, AAUDIO_PERFORMANCE_MODE_LOW_LATENCY);
    AAudioStreamBuilder_setDataCallback(b, sound_fill, NULL);
    AAudioStreamBuilder_setErrorCallback(b, sound_broke, NULL);
    r = AAudioStreamBuilder_openStream(b, &s_snd.st);
    AAudioStreamBuilder_delete(b);
    if (r == AAUDIO_OK) {
        int burst = AAudioStream_getFramesPerBurst(s_snd.st), room = s_snd.rate / 50;
        room = (room + burst - 1) / burst * burst;
        AAudioStream_setBufferSizeInFrames(s_snd.st, room < 2 * burst ? 2 * burst : room);     /* a 50th of a second */
        r = AAudioStream_requestStart(s_snd.st);
    }
    if (r != AAUDIO_OK) {
        fprintf(stderr, "host: no sound: %s\n", AAudio_convertResultToText(r));
        if (s_snd.st)
            AAudioStream_close(s_snd.st);
        s_snd.st = NULL;
        return 0;
    }
    s_snd.runs = 1;
    return 1;
}

/* (s_m guards the stream against the game's end) */
static void sound_look(void)
{
    pthread_mutex_lock(&s_m);
    if (s_snd.asked) {
        if (atomic_exchange(&s_snd.broken, 0)) {
            AAudioStream *st = s_snd.st;
            s_snd.st = NULL;
            pthread_mutex_unlock(&s_m);
            if (st)
                AAudioStream_close(st);
            pthread_mutex_lock(&s_m);
            if (!sound_start())
                atomic_store(&s_snd.broken, 1);     /* (at the next tick again) */
        }
        if (s_snd.st && s_snd.runs != s_active) {
            s_snd.runs = s_active;
            if (s_active)
                AAudioStream_requestStart(s_snd.st);
            else
                AAudioStream_requestPause(s_snd.st);
        }
    }
    pthread_mutex_unlock(&s_m);
}

int host_audio_open(int rate, host_audio_fn fn, void *user)
{
    int r;
    pthread_mutex_lock(&s_m);
    s_snd.fn = fn;
    s_snd.user = user;
    s_snd.rate = rate;
    r = sound_start();
    s_snd.asked = r;
    pthread_mutex_unlock(&s_m);
    return r;
}

void host_audio_close(void)
{
    AAudioStream *st;
    pthread_mutex_lock(&s_m);
    st = s_snd.st;
    s_snd.st = NULL;
    s_snd.asked = 0;
    pthread_mutex_unlock(&s_m);
    if (st)
        AAudioStream_close(st);
}

/* ---- process ---------------------------------------------------------------------------------- */
static char s_dir[1024];
static int s_argc = 1;
static char *s_argv[64] = { (char *)"snowboardkids" };

void host_init(int argc, char **argv) { (void)argc; (void)argv; }

void host_shutdown(void)
{
    int i;
    host_audio_close();
    for (i = 0; i < HOST_PADS; i++)
        host_pad_rumble(i, 0);
    fflush(NULL);
}

const char *host_save_dir(void)
{
    const char *e = getenv("SBK_SAVEDIR");
    if (e && e[0]) {
        host_mkdir(e);
        return e;
    }
    host_mkdir(s_dir);
    return s_dir;
}

const char *host_resource_dir(void)
{
    const char *e = getenv("SBK_RESDIR");
    return e ? e : s_dir;
}

uint8_t *host_asset_read(const char *name, size_t *n)
{
    AAsset *a = AAssetManager_open(s_act->assetManager, name, AASSET_MODE_STREAMING);
    off64_t len = a ? AAsset_getLength64(a) : 0;
    uint8_t *p = len > 0 ? (uint8_t *)malloc((size_t)len) : NULL;
    size_t got = 0;
    int k;
    while (p && got < (size_t)len && (k = AAsset_read(a, p + got, (size_t)len - got)) > 0)
        got += (size_t)k;
    if (a)
        AAsset_close(a);
    if (p && got != (size_t)len) {
        free(p);
        p = NULL;
    }
    *n = got;
    return p;
}

/* what the program says on stderr and stdout is in the system's log */
static void *log_main(void *arg)
{
    FILE *f = fdopen((int)(intptr_t)arg, "r");
    char line[1024];
    while (f && fgets(line, sizeof line, f)) {
        line[strcspn(line, "\n")] = 0;
        __android_log_write(ANDROID_LOG_INFO, TAG, line);
    }
    return NULL;
}

static void log_open(void)
{
    int p[2];
    if (pipe(p) != 0)
        return;
    dup2(p[1], STDOUT_FILENO);
    dup2(p[1], STDERR_FILENO);
    close(p[1]);
    setvbuf(stdout, NULL, _IOLBF, 0);
    setvbuf(stderr, NULL, _IOLBF, 0);
    host_thread_start(log_main, (void *)(intptr_t)p[0]);
}

static void *program(void *arg)
{
    int r;
    (void)arg;
    pthread_setname_np(pthread_self(), "program");
    r = sbk_main(s_argc, s_argv);
    fprintf(stderr, "host: the program has ended: %d\n", r);
    fflush(NULL);
    pthread_mutex_lock(&s_m);
    atomic_store(&s_over, 1);
    pthread_cond_broadcast(&s_c);
    pthread_mutex_unlock(&s_m);
    ANativeActivity_finish(s_act);
    return NULL;
}

static void program_start(void)
{
    static int once;
    pthread_attr_t a;
    pthread_t t;
    if (once++)
        return;
    pthread_attr_init(&a);
    pthread_attr_setstacksize(&a, STACK);
    pthread_attr_setdetachstate(&a, PTHREAD_CREATE_DETACHED);
    if (pthread_create(&t, &a, program, NULL) != 0)
        _Exit(1);
}

/* a text of the intent's, of a package made for checks */
static char *extra(const char *name)
{
    static const int DEBUGGABLE = 2;
    jobject info = obj(s_act->clazz, "getApplicationInfo", "()Landroid/content/pm/ApplicationInfo;"), s;
    jfieldID f;
    jclass c;
    char text[2048];
    if (!info)
        return NULL;
    c = (*J)->GetObjectClass(J, info);
    f = (*J)->GetFieldID(J, c, "flags", "I");
    if (thrown() || !f || !((*J)->GetIntField(J, info, f) & DEBUGGABLE))
        return NULL;
    s = obj(obj(s_act->clazz, "getIntent", "()Landroid/content/Intent;"), "getStringExtra", "(Ljava/lang/String;)Ljava/lang/String;",
            (*J)->NewStringUTF(J, name));
    string_of(s, text, sizeof text);
    return text[0] ? strdup(text) : NULL;
}

static void options_read(void)
{
    char *s = extra("env"), *p, *v;
    for (p = s ? strtok(s, "|") : NULL; p; p = strtok(NULL, "|"))
        if ((v = strchr(p, '=')) != NULL) {
            *v = 0;
            setenv(p, v + 1, 1);
        }
    s = extra("args");
    for (p = s ? strtok(s, "|") : NULL; p && s_argc < 63; p = strtok(NULL, "|"))
        s_argv[s_argc++] = p;
}

/* ---- the activity -------------------------------------------------------------------------------- */
static int s_resumed, s_focus, s_told = 1;

static void active_look(void)
{
    s_active = s_resumed && s_focus;
    motors_run();
    sound_look();
    if (s_active != s_told) {
        s_told = s_active;
        qpush(HOST_EV_FOCUS, 0, s_active, 0, 0);
    }
}

static void timer_set(int on)
{
    struct itimerspec t;
    memset(&t, 0, sizeof t);
    if (on) {
        t.it_interval.tv_nsec = TICK_MS * 1000000L;
        t.it_value.tv_nsec = 1000000L;
    }
    timerfd_settime(s_timer, 0, &t, NULL);
}

static int ticks(int fd, int events, void *data)
{
    static unsigned n;
    uint64_t c;
    (void)events;
    (void)data;
    if (read(fd, &c, sizeof c) < 0)
        return 1;
    frame_push();
    if (n++ % (1000 / TICK_MS) == 0) {
        pads_look();
        safe_read();
    }
    say_run();
    sound_look();
    frame_pop();
    return 1;
}

static int wishes(int fd, int events, void *data)
{
    uint64_t c;
    (void)events;
    (void)data;
    if (read(fd, &c, sizeof c) < 0)
        return 1;
    frame_push();
    motors_run();
    say_run();
    sound_look();
    frame_pop();
    return 1;
}

static void on_resume(ANativeActivity *a)
{
    (void)a;
    s_resumed = 1;
    timer_set(1);
    frame_push();
    active_look();
    frame_pop();
}

static void on_pause(ANativeActivity *a)
{
    (void)a;
    s_resumed = 0;
    timer_set(0);
    frame_push();
    active_look();
    frame_pop();
}

static void on_focus(ANativeActivity *a, int on)
{
    (void)a;
    s_focus = on;
    frame_push();
    if (on) {
        immersive();
        safe_read();
    }
    active_look();
    frame_pop();
}

static void on_window(ANativeActivity *a, ANativeWindow *w)
{
    int32_t (*rate)(ANativeWindow *, float, int8_t);
    (void)a;
    ANativeWindow_acquire(w);
    pthread_mutex_lock(&s_m);
    s_win = w;
    s_serial++;
    pthread_cond_broadcast(&s_c);
    pthread_mutex_unlock(&s_m);
    *(void **)&rate = dlsym(RTLD_DEFAULT, "ANativeWindow_setFrameRate");
    if (rate)
        rate(w, 0, 0);                  /* (no rate of its own: the display's) */
    frame_push();
    safe_read();
    frame_pop();
    program_start();
}

static void on_window_gone(ANativeActivity *a, ANativeWindow *w)
{
    struct timespec t = later(LET_GO_MS);
    (void)a;
    pthread_mutex_lock(&s_m);
    s_win = NULL;
    while (s_held && !atomic_load(&s_over) && wait_until(&t))
        ;
    if (s_held && !atomic_load(&s_over))
        fprintf(stderr, "host: the window was not let go in time\n");
    pthread_mutex_unlock(&s_m);
    ANativeWindow_release(w);
}

static void on_queue(ANativeActivity *a, AInputQueue *q)
{
    (void)a;
    AInputQueue_attachLooper(q, ALooper_forThread(), ALOOPER_POLL_CALLBACK, input_comes, q);
}

static void on_queue_gone(ANativeActivity *a, AInputQueue *q)
{
    (void)a;
    AInputQueue_detachLooper(q);
}

static void on_configuration(ANativeActivity *a)
{
    (void)a;
    scale_read();
    frame_push();
    safe_read();
    frame_pop();
}

static void on_destroy(ANativeActivity *a)
{
    (void)a;
    fflush(NULL);
    _Exit(0);                           /* (the next start is a new process) */
}

__attribute__((visibility("default"))) void ANativeActivity_onCreate(ANativeActivity *a, void *saved, size_t size)
{
    pthread_condattr_t ca;
    ALooper *l = ALooper_forThread();
    jobject motor;
    (void)saved;
    (void)size;
    s_act = a;
    J = a->env;
    pthread_condattr_init(&ca);
    pthread_condattr_setclock(&ca, CLOCK_MONOTONIC);
    pthread_cond_init(&s_c, &ca);
    log_open();
    snprintf(s_dir, sizeof s_dir, "%s", a->internalDataPath);
    a->callbacks->onResume = on_resume;
    a->callbacks->onPause = on_pause;
    a->callbacks->onWindowFocusChanged = on_focus;
    a->callbacks->onNativeWindowCreated = on_window;
    a->callbacks->onNativeWindowDestroyed = on_window_gone;
    a->callbacks->onInputQueueCreated = on_queue;
    a->callbacks->onInputQueueDestroyed = on_queue_gone;
    a->callbacks->onConfigurationChanged = on_configuration;
    a->callbacks->onDestroy = on_destroy;
    s_wake = eventfd(0, EFD_NONBLOCK | EFD_CLOEXEC);
    s_timer = timerfd_create(CLOCK_MONOTONIC, TFD_NONBLOCK | TFD_CLOEXEC);
    ALooper_addFd(l, s_wake, ALOOPER_POLL_CALLBACK, ALOOPER_EVENT_INPUT, wishes, NULL);
    ALooper_addFd(l, s_timer, ALOOPER_POLL_CALLBACK, ALOOPER_EVENT_INPUT, ticks, NULL);
    ANativeActivity_setWindowFlags(a, 0x80, 0);         /* the screen stays on */
    scale_read();
    frame_push();
    options_read();
    near_android_start(J, a->clazz);
    immersive();
    fastest();
    motor = obj(a->clazz, "getSystemService", "(Ljava/lang/String;)Ljava/lang/Object;", (*J)->NewStringUTF(J, "vibrator"));
    if (num(motor, "hasVibrator", "()Z")) {
        s_phone.motor = (*J)->NewGlobalRef(J, motor);
        s_phone.has = 1;
    }
    frame_pop();
}
