/* host_ios.m: the iPhone's and iPad's host: an app with one view, a Metal layer as large as
 * the screen, on which the fingers play (os/touch.c); Core Audio out; a keyboard, when there
 * is one. host/apple has the game controllers, host/posix time, threads and files.
 *
 * UIKit has the main thread. The program (os/main.c, its main built as sbk_main) runs on a
 * thread of its own, which is what the host's thread is elsewhere: it starts when the view has
 * its size and takes the events the app puts in the queue. An app is not left by itself: it
 * goes to the background, where the game stands still and draws nothing, and may be ended
 * there without a word. What was saved is on the disk by then.
 *
 * The options after the app's name go to the program, for checks (simctl launch). */
#import <AudioToolbox/AudioToolbox.h>
#import <AVFoundation/AVFoundation.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#import <UIKit/UIKit.h>

#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "host.h"
#include "../apple/apple_pads.h"

#define APP_NAME "Snowboard Kids"
#define STACK (16u << 20)

int sbk_main(int argc, char **argv);    /* os/main.c */

static int s_argc;
static char **s_argv;

/* ---- the queue the app fills and host_poll_event empties --------------------------- */
#define QMAX 512
static host_event s_q[QMAX];
static int s_qh, s_qt;
static pthread_mutex_t s_qm = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t s_qc = PTHREAD_COND_INITIALIZER;

static void qpush(int type, int vk, int down, float x, float y)
{
    int n;
    pthread_mutex_lock(&s_qm);
    n = (s_qt + 1) % QMAX;
    if (n != s_qh) {
        s_q[s_qt] = (host_event){ type, vk, down, x, y };
        s_qt = n;
    }
    pthread_cond_signal(&s_qc);
    pthread_mutex_unlock(&s_qm);
}

int host_poll_event(host_event *ev, uint32_t wait_ms)
{
    int got = 0;
    pthread_mutex_lock(&s_qm);
    if (s_qh == s_qt && wait_ms) {
        struct timespec ts = { wait_ms / 1000, (long)(wait_ms % 1000) * 1000000L };
        if (wait_ms == 0xFFFFFFFFu)
            pthread_cond_wait(&s_qc, &s_qm);
        else
            pthread_cond_timedwait_relative_np(&s_qc, &s_qm, &ts);
    }
    if (s_qh != s_qt) {
        *ev = s_q[s_qh];
        s_qh = (s_qh + 1) % QMAX;
        got = 1;
    }
    pthread_mutex_unlock(&s_qm);
    return got;
}

/* ---- the view ------------------------------------------------------------------------ */
static CAMetalLayer *s_layer;
/* noted by the main thread, read by the others */
static _Atomic uint64_t s_pixels;       /* the layer's width << 32 | height, pixels */
static _Atomic int s_front;             /* the app is in front: it may draw */
static _Atomic float s_scale = 1;       /* pixels to a point */
static _Atomic float s_safe[4];         /* pixels: left, top, right, bottom */

@interface SbkView : UIView
@end

/* USB's key numbers (UIKeyboardHIDUsage) to Win32 virtual keys */
static int vk_of(long k)
{
    static const uint8_t from_return[] = {      /* 40: Return on */
        0x0D, 0x1B, 0x08, 0x09, 0x20, 0xBD, 0xBB, 0xDB, 0xDD, 0xDC, 0, 0xBA, 0xDE, 0xC0, 0xBC, 0xBE, 0xBF };
    static const uint8_t from_insert[] = {      /* 73: Insert on */
        0x2D, 0x24, 0x21, 0x2E, 0x23, 0x22, 0x27, 0x25, 0x28, 0x26, 0, 0x6F, 0x6A, 0x6D, 0x6B, 0x0D };
    if (k >= 4 && k <= 29)
        return 'A' + (int)(k - 4);
    if (k >= 30 && k <= 38)
        return '1' + (int)(k - 30);
    if (k == 39)
        return '0';
    if (k >= 40 && k < 40 + (long)sizeof from_return)
        return from_return[k - 40];
    if (k >= 58 && k <= 69)
        return 0x70 + (int)(k - 58);
    if (k >= 73 && k < 73 + (long)sizeof from_insert)
        return from_insert[k - 73];
    if (k >= 89 && k <= 97)
        return 0x61 + (int)(k - 89);
    switch (k) {
    case 98: return 0x60;
    case 99: return 0x6E;
    case 224: case 228: return 0x11;
    case 225: case 229: return 0x10;
    case 226: case 230: return 0x12;
    }
    return 0;
}

@implementation SbkView
+ (Class)layerClass { return [CAMetalLayer class]; }
- (BOOL)canBecomeFirstResponder { return YES; }

- (void)touches:(NSSet<UITouch *> *)touches are:(int)what
{
    CGFloat sc = self.layer.contentsScale;
    for (UITouch *t in touches) {
        CGPoint p = [t locationInView:self];
        /* (a touch is the same object from when it lands until it is lifted) */
        qpush(HOST_EV_TOUCH, (int)((uintptr_t)t >> 4 & 0x7FFFFFFF), what, (float)(p.x * sc), (float)(p.y * sc));
    }
}
- (void)touchesBegan:(NSSet<UITouch *> *)t withEvent:(UIEvent *)e { [self touches:t are:HOST_TOUCH_DOWN]; }
- (void)touchesMoved:(NSSet<UITouch *> *)t withEvent:(UIEvent *)e { [self touches:t are:HOST_TOUCH_MOVED]; }
- (void)touchesEnded:(NSSet<UITouch *> *)t withEvent:(UIEvent *)e { [self touches:t are:HOST_TOUCH_UP]; }
- (void)touchesCancelled:(NSSet<UITouch *> *)t withEvent:(UIEvent *)e { [self touches:t are:HOST_TOUCH_LOST]; }

/* the keys that are the game's; the rest stay the system's */
- (NSSet<UIPress *> *)keys:(NSSet<UIPress *> *)presses are:(int)down
{
    NSMutableSet<UIPress *> *rest = [NSMutableSet set];
    for (UIPress *p in presses) {
        int vk = p.key ? vk_of((long)p.key.keyCode) : 0;
        if (vk)
            qpush(HOST_EV_KEY, vk, down, 0, 0);
        else
            [rest addObject:p];
    }
    return rest;
}
- (void)pressesBegan:(NSSet<UIPress *> *)p withEvent:(UIPressesEvent *)e
{
    NSSet *r = [self keys:p are:1];
    if (r.count)
        [super pressesBegan:r withEvent:e];
}
- (void)pressesEnded:(NSSet<UIPress *> *)p withEvent:(UIPressesEvent *)e
{
    NSSet *r = [self keys:p are:0];
    if (r.count)
        [super pressesEnded:r withEvent:e];
}
- (void)pressesCancelled:(NSSet<UIPress *> *)p withEvent:(UIPressesEvent *)e
{
    NSSet *r = [self keys:p are:0];
    if (r.count)
        [super pressesCancelled:r withEvent:e];
}
@end

static void *program(void *v)
{
    (void)v;
    @autoreleasepool {
        pthread_setname_np("program");
        exit(sbk_main(s_argc, s_argv));
    }
    return NULL;
}

@interface SbkController : UIViewController
@end

@implementation SbkController {
    CADisplayLink *_link;
    BOOL _started;
}
- (void)loadView
{
    SbkView *v = [[SbkView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    v.multipleTouchEnabled = YES;
    v.backgroundColor = UIColor.blackColor;
    self.view = v;
    s_layer = (CAMetalLayer *)v.layer;
    s_layer.pixelFormat = MTLPixelFormatBGRA8Unorm;
    s_layer.framebufferOnly = YES;
    s_layer.opaque = YES;
    s_layer.magnificationFilter = kCAFilterNearest;
}

- (void)viewDidLayoutSubviews
{
    UIScreen *screen = self.view.window.screen ?: UIScreen.mainScreen;
    CGFloat sc = screen.nativeScale;
    CGSize b = self.view.bounds.size;
    UIEdgeInsets in = self.view.safeAreaInsets;
    [super viewDidLayoutSubviews];
    s_layer.contentsScale = sc;
    atomic_store(&s_scale, (float)sc);
    atomic_store(&s_safe[0], (float)(in.left * sc));
    atomic_store(&s_safe[1], (float)(in.top * sc));
    atomic_store(&s_safe[2], (float)(in.right * sc));
    atomic_store(&s_safe[3], (float)(in.bottom * sc));
    atomic_store(&s_pixels, (uint64_t)(uint32_t)floor(b.width * sc + 0.5) << 32 | (uint32_t)floor(b.height * sc + 0.5));
    if (!_started && self.view.window && b.width >= 1 && b.height >= 1) {
        pthread_t t;
        pthread_attr_t a;
        _started = YES;
        /* a display that can show more than 60 pictures a second does so only while one of
         * these asks for them (and Info.plist does); the pictures' thread keeps its own time */
        _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
        if (@available(iOS 15, *)) {
            float most = (float)screen.maximumFramesPerSecond;
            _link.preferredFrameRateRange = CAFrameRateRangeMake(most < 60 ? most : 60, most, most);
        }
        [_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
        pthread_attr_init(&a);
        pthread_attr_setstacksize(&a, STACK);
        pthread_attr_setdetachstate(&a, PTHREAD_CREATE_DETACHED);
        pthread_attr_set_qos_class_np(&a, QOS_CLASS_USER_INTERACTIVE, 0);
        pthread_create(&t, &a, program, NULL);
        pthread_attr_destroy(&a);
    }
}

- (void)tick:(CADisplayLink *)link { (void)link; }
- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    [self.view becomeFirstResponder];
}
- (void)rests:(BOOL)on { _link.paused = on; }
- (BOOL)prefersStatusBarHidden { return YES; }
- (BOOL)prefersHomeIndicatorAutoHidden { return NO; }      /* (deferred, it takes two swipes) */
- (UIRectEdge)preferredScreenEdgesDeferringSystemGestures { return UIRectEdgeAll; }
- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    return UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad ? UIInterfaceOrientationMaskAll
                                                                                : UIInterfaceOrientationMaskAllButUpsideDown;
}
@end

/* ---- the app ------------------------------------------------------------------------- */
static void sound_runs(int on);

@interface SbkScene : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation SbkScene
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)options
{
    if (![scene isKindOfClass:[UIWindowScene class]])
        return;
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    self.window.rootViewController = [SbkController new];
    [self.window makeKeyAndVisible];
}
/* seen but not in front (a call, the system's own panels over it): the game stands still */
- (void)sceneWillResignActive:(UIScene *)scene { qpush(HOST_EV_FOCUS, 0, 0, 0, 0); }
- (void)sceneDidBecomeActive:(UIScene *)scene
{
    atomic_store(&s_front, 1);
    UIApplication.sharedApplication.idleTimerDisabled = YES;    /* (a game controller touches no screen) */
    [(SbkController *)self.window.rootViewController rests:NO];
    sound_runs(1);
    qpush(HOST_EV_FOCUS, 0, 1, 0, 0);
}
- (void)sceneWillEnterForeground:(UIScene *)scene { atomic_store(&s_front, 1); }
- (void)sceneDidEnterBackground:(UIScene *)scene
{
    atomic_store(&s_front, 0);          /* (there the GPU is not to be used) */
    [(SbkController *)self.window.rootViewController rests:YES];
    sound_runs(0);
}
@end

@interface SbkApp : UIResponder <UIApplicationDelegate>
@end

@implementation SbkApp
- (UISceneConfiguration *)application:(UIApplication *)app
    configurationForConnectingSceneSession:(UISceneSession *)session
                                   options:(UISceneConnectionOptions *)options
{
    UISceneConfiguration *c = [[UISceneConfiguration alloc] initWithName:nil sessionRole:session.role];
    c.delegateClass = [SbkScene class];
    return c;
}
@end

int host_ios_main(int argc, char **argv);
int host_ios_main(int argc, char **argv)
{
    s_argc = argc;
    s_argv = argv;
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([SbkApp class]));
    }
}

/* ---- process ---------------------------------------------------------------------------- */
void host_init(int argc, char **argv)
{
    (void)argc;
    (void)argv;
    apple_pads_open();
}

void host_shutdown(void)
{
    host_audio_close();
    apple_pads_close();
}

const char *host_save_dir(void)
{
    static char dir[1024];
    const char *e = getenv("SBK_SAVEDIR");
    if (!dir[0]) {
        @autoreleasepool {
            NSString *base = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject;
            if (e)
                snprintf(dir, sizeof dir, "%s", e);
            else
                snprintf(dir, sizeof dir, "%s/%s", base.fileSystemRepresentation, APP_NAME);
            if (!e)
                host_mkdir(base.fileSystemRepresentation);
        }
        host_mkdir(dir);
    }
    return dir;
}

const char *host_resource_dir(void)
{
    static char res[1024];
    if (!res[0])
        @autoreleasepool {
            snprintf(res, sizeof res, "%s", NSBundle.mainBundle.resourcePath.fileSystemRepresentation);
        }
    return res;
}

void host_message_box(const char *text, const char *caption)
{
    NSString *t = [NSString stringWithUTF8String:text ? text : ""], *c = [NSString stringWithUTF8String:caption ? caption : APP_NAME];
    dispatch_semaphore_t read = dispatch_semaphore_create(0);
    dispatch_async(dispatch_get_main_queue(), ^{
        UIAlertController *a = [UIAlertController alertControllerWithTitle:c message:t preferredStyle:UIAlertControllerStyleAlert];
        UIViewController *root = nil;
        for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
            if ([s.delegate isKindOfClass:[SbkScene class]])
                root = ((SbkScene *)s.delegate).window.rootViewController;
        [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction *o) { (void)o; dispatch_semaphore_signal(read); }]];
        if (root)
            [root presentViewController:a animated:YES completion:nil];
        else
            dispatch_semaphore_signal(read);
    });
    dispatch_semaphore_wait(read, DISPATCH_TIME_FOREVER);
}

/* ---- the window: the screen ---------------------------------------------------------------- */
int host_window_open(int width, int height, const char *title)
{
    (void)width;
    (void)height;
    (void)title;
    return s_layer != nil;
}
void host_window_close(void) {}
void host_window_was(int width, int height, int full) { (void)width; (void)height; (void)full; }
int host_window_state(int *width, int *height, int *full)       /* (nothing of it is the player's to set) */
{
    *width = *height = *full = 0;
    return 0;
}
void host_window_full(int on) { (void)on; }
void host_window_pointer(int on) { (void)on; }
void *host_window_handle(void) { return (__bridge void *)s_layer; }
int host_window_seen(void) { return atomic_load(&s_front); }

/* (called by the pictures' thread, which takes the drawables, before each) */
void host_window_pixels(int *w, int *h)
{
    uint64_t px = atomic_load(&s_pixels);
    CGSize want = CGSizeMake((double)(px >> 32), (double)(uint32_t)px);
    if (want.width >= 1 && want.height >= 1 && !CGSizeEqualToSize(s_layer.drawableSize, want))
        s_layer.drawableSize = want;
    *w = (int)(px >> 32);
    *h = (int)(uint32_t)px;
}

int host_touch(float *scale, float safe[4])
{
    int i;
    *scale = atomic_load(&s_scale);
    for (i = 0; i < 4; i++)
        safe[i] = atomic_load(&s_safe[i]);
    return 1;
}

void host_present(const uint32_t *argb, int w, int h) { (void)argb; (void)w; (void)h; }     /* (Metal shows its own) */

/* ---- sound out: an output unit that takes what the mixer made -------------------------------- */
static AudioComponentInstance s_unit;
static host_audio_fn s_afn;
static void *s_auser;
static int s_arate;
static pthread_mutex_t s_am = PTHREAD_MUTEX_INITIALIZER;       /* the unit: the app's thread and the program's */

static OSStatus render(void *ref, AudioUnitRenderActionFlags *flags, const AudioTimeStamp *ts, UInt32 bus, UInt32 frames,
                       AudioBufferList *io)
{
    (void)ref; (void)flags; (void)ts; (void)bus;
    s_afn((float *)io->mBuffers[0].mData, (int)frames, s_auser);
    return noErr;
}

/* under s_am */
static int unit_make(void)
{
    AudioComponentDescription desc = { kAudioUnitType_Output, kAudioUnitSubType_RemoteIO, kAudioUnitManufacturer_Apple, 0, 0 };
    AudioStreamBasicDescription fmt = { s_arate, kAudioFormatLinearPCM, kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
                                        8, 1, 8, 2, 32, 0 };
    AURenderCallbackStruct cb = { render, NULL };
    AVAudioSession *session = AVAudioSession.sharedInstance;
    AudioComponent comp = AudioComponentFindNext(NULL, &desc);
    [session setCategory:AVAudioSessionCategoryPlayback error:nil];
    [session setPreferredSampleRate:s_arate error:nil];
    [session setPreferredIOBufferDuration:0.010 error:nil];
    [session setActive:YES error:nil];
    if (!comp || AudioComponentInstanceNew(comp, &s_unit) != noErr)
        return 0;
    if (AudioUnitSetProperty(s_unit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &fmt, sizeof fmt) != noErr ||
        AudioUnitSetProperty(s_unit, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &cb, sizeof cb) != noErr ||
        AudioUnitInitialize(s_unit) != noErr || AudioOutputUnitStart(s_unit) != noErr) {
        AudioComponentInstanceDispose(s_unit);
        s_unit = NULL;
        return 0;
    }
    return 1;
}

static void unit_drop(void)
{
    if (s_unit) {
        AudioOutputUnitStop(s_unit);
        AudioUnitUninitialize(s_unit);
        AudioComponentInstanceDispose(s_unit);
        s_unit = NULL;
    }
}

/* the app comes to the front or leaves it, or something else had the sound meanwhile */
static void sound_runs(int on)
{
    pthread_mutex_lock(&s_am);
    if (s_unit && on) {
        [AVAudioSession.sharedInstance setActive:YES error:nil];
        AudioOutputUnitStart(s_unit);
    } else if (s_unit) {
        AudioOutputUnitStop(s_unit);
    }
    pthread_mutex_unlock(&s_am);
}

int host_audio_open(int rate, host_audio_fn fn, void *user)
{
    static int told;
    int r;
    pthread_mutex_lock(&s_am);
    s_afn = fn;
    s_auser = user;
    s_arate = rate;
    r = s_unit != NULL || unit_make();
    if (!told) {
        NSNotificationCenter *nc = NSNotificationCenter.defaultCenter;
        told = 1;
        /* a call or an alarm took the sound: it goes on after it */
        [nc addObserverForName:AVAudioSessionInterruptionNotification object:nil queue:NSOperationQueue.mainQueue
                    usingBlock:^(NSNotification *n) {
                        if ([n.userInfo[AVAudioSessionInterruptionTypeKey] unsignedIntegerValue] == AVAudioSessionInterruptionTypeEnded)
                            sound_runs(1);
                    }];
        /* the system's sound was started anew: everything of it is made again */
        [nc addObserverForName:AVAudioSessionMediaServicesWereResetNotification object:nil queue:NSOperationQueue.mainQueue
                    usingBlock:^(NSNotification *n) {
                        (void)n;
                        pthread_mutex_lock(&s_am);
                        unit_drop();
                        unit_make();
                        pthread_mutex_unlock(&s_am);
                    }];
    }
    pthread_mutex_unlock(&s_am);
    return r;
}

void host_audio_close(void)
{
    pthread_mutex_lock(&s_am);
    unit_drop();
    pthread_mutex_unlock(&s_am);
}
