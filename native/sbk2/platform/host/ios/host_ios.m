/* host_ios.m: the iOS host (iPhone and iPad): the program's start, its window, touches, a
 * hardware keyboard, and the way into the background and back. The sound is in
 * host_ios_sound.m, game controllers and the phone's motor in host_ios_pads.m.
 *
 * UIKit has the main thread and its run loop for itself; the game's own loop (sbk_main) wants
 * that thread too. It is started from a timer of that run loop once the window is there, and
 * each host_poll_event runs the loop again for a while, as the Mac's host drains Cocoa's
 * queue. (Not from a block of the main queue: one that has not returned holds the others up.)
 *
 * The window's view has a Metal layer, which the renderer draws into at the display's own
 * pixels. The pictures' thread never calls UIKit: the window's size, its edges and whether it
 * is seen are noted here whenever they change.
 *
 * The system takes the window away and gives another one as it likes (UIScene); the game
 * goes on over that. */
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Metal/Metal.h>

#include <stdatomic.h>
#include <sys/utsname.h>

#include "host.h"
#include "rdr.h"
#include "host_ios.h"

#define APP_NAME "Snowboard Kids 2"

static int s_argc;
static char **s_argv;

/* ---- the event queue the host fills and host_poll_event drains ------------------- */
/* (the main thread's alone) */
#define QMAX 512
static host_event s_q[QMAX];
static int s_qh, s_qt;

static void qpush(int type, int vk, int down, float x, float y)
{
    int n = (s_qt + 1) % QMAX, last = (s_qt + QMAX - 1) % QMAX, room = (s_qh + QMAX - n) % QMAX;
    if (type == HOST_EV_TOUCH && down == HOST_TOUCH_MOVED) {
        /* a finger that goes on moving: where it is now, alone */
        if (s_qh != s_qt && s_q[last].type == type && s_q[last].vk == vk && s_q[last].down == down) {
            s_q[last].x = x;
            s_q[last].y = y;
            return;
        }
        if (room < QMAX / 4)        /* (what is left is for what is pressed and let go) */
            return;
    }
    if (!room)
        return;
    s_q[s_qt].type = type;
    s_q[s_qt].vk = vk;
    s_q[s_qt].down = down;
    s_q[s_qt].x = x;
    s_q[s_qt].y = y;
    s_qt = n;
}

/* ---- keys: the keyboard's usage code -> Win32 virtual key -------------------------- */
static const struct { uint8_t hid, vk; } k_keys[] = {
    { 0x29, 0x1B }, { 0x28, 0x0D }, { 0x58, 0x0D }, { 0x2C, 0x20 },
    { 0x2B, 0x09 }, { 0x2A, 0x08 },
    { 0x50, 0x25 }, { 0x4F, 0x27 }, { 0x52, 0x26 }, { 0x51, 0x28 },
    { 0xE1, 0x10 }, { 0xE5, 0x10 }, { 0xE0, 0x11 }, { 0xE4, 0x11 },
    { 0xE2, 0x12 }, { 0xE6, 0x12 },
    { 0x04, 'A' }, { 0x05, 'B' }, { 0x06, 'C' }, { 0x07, 'D' },
    { 0x08, 'E' }, { 0x09, 'F' }, { 0x0A, 'G' }, { 0x0B, 'H' },
    { 0x0C, 'I' }, { 0x0D, 'J' }, { 0x0E, 'K' }, { 0x0F, 'L' },
    { 0x10, 'M' }, { 0x11, 'N' }, { 0x12, 'O' }, { 0x13, 'P' },
    { 0x14, 'Q' }, { 0x15, 'R' }, { 0x16, 'S' }, { 0x17, 'T' },
    { 0x18, 'U' }, { 0x19, 'V' }, { 0x1A, 'W' }, { 0x1B, 'X' },
    { 0x1C, 'Y' }, { 0x1D, 'Z' },
    { 0x1E, '1' }, { 0x1F, '2' }, { 0x20, '3' }, { 0x21, '4' },
    { 0x22, '5' }, { 0x23, '6' }, { 0x24, '7' }, { 0x25, '8' },
    { 0x26, '9' }, { 0x27, '0' },
    { 0x3A, 0x70 }, { 0x3B, 0x71 }, { 0x3C, 0x72 }, { 0x3D, 0x73 },
    { 0x3E, 0x74 }, { 0x3F, 0x75 }, { 0x40, 0x76 }, { 0x41, 0x77 },
    { 0x42, 0x78 }, { 0x43, 0x79 }, { 0x44, 0x7A }, { 0x45, 0x7B },
    { 0x35, 0xC0 }, { 0x2D, 0xBD }, { 0x2E, 0xBB }, { 0x2F, 0xDB },
    { 0x30, 0xDD }, { 0x31, 0xDC }, { 0x33, 0xBA }, { 0x34, 0xDE },
    { 0x36, 0xBC }, { 0x37, 0xBE }, { 0x38, 0xBF },
    { 0x4A, 0x24 }, { 0x4B, 0x21 }, { 0x4D, 0x23 }, { 0x4E, 0x22 },
    { 0x49, 0x2D }, { 0x4C, 0x2E },
    { 0x62, 0x60 }, { 0x59, 0x61 }, { 0x5A, 0x62 }, { 0x5B, 0x63 },
    { 0x5C, 0x64 }, { 0x5D, 0x65 }, { 0x5E, 0x66 }, { 0x5F, 0x67 },
    { 0x60, 0x68 }, { 0x61, 0x69 }, { 0x63, 0x6E }, { 0x55, 0x6A },
    { 0x57, 0x6B }, { 0x56, 0x6D }, { 0x54, 0x6F },
};
static uint8_t s_down[256];             /* by usage code: held */

/* 1 when the key is one of these */
static int key_event(long hid, int down)
{
    size_t i;
    for (i = 0; i < sizeof k_keys / sizeof k_keys[0]; i++)
        if (k_keys[i].hid == hid) {
            if (s_down[hid] != down)
                qpush(HOST_EV_KEY, k_keys[i].vk, down, 0, 0);
            s_down[hid] = (uint8_t)down;
            return 1;
        }
    return 0;
}

/* ---- the window ----------------------------------------------------------------- */
@interface SbkView : UIView
@end
@interface SbkViewController : UIViewController
@end

static UIWindow *s_win;
static SbkView *s_view;
static int s_opened;                    /* host_window_open was called: the game draws into it */
static int s_front = 1;                 /* the last HOST_EV_FOCUS (the game begins as if it had one) */

/* What the other threads ask of the window. UIKit answers the main thread alone, which notes
 * it here whenever it changes. */
static _Atomic uint64_t s_pixels;       /* the view's width in pixels << 32 | its height */
static _Atomic int s_seen;              /* the program is on the screen */
static _Atomic int s_unsafe[4];         /* left, top, right, bottom, pixels */
static _Atomic float s_dpi;
static host_mutex *s_lock;              /* s_layer: the pictures' thread sets its size */
static CAMetalLayer *s_layer;

/* the pixels to an inch. The system does not say, but the screens are of few kinds */
static float screen_dpi(UIScreen *screen)
{
    CGSize n = screen.nativeBounds.size;
    CGFloat most = MAX(n.width, n.height);
    const char *model = getenv("SIMULATOR_MODEL_IDENTIFIER");
    struct utsname u;
    if (screen != UIScreen.mainScreen)
        return 0;                       /* a monitor's, or a television's: of any size */
    if (UIDevice.currentDevice.userInterfaceIdiom != UIUserInterfaceIdiomPad)
        return screen.scale < 2.5 ? 326 : most < 2000 ? 401 : 460;
    if (!model)
        model = uname(&u) == 0 ? u.machine : "";
    /* the small ones (the older of them have as many pixels as the large ones had) */
    if (most == 2266 || !strcmp(model, "iPad11,1") || !strcmp(model, "iPad11,2"))
        return 326;
    return 264;
}

static void window_note(void)
{
    UIScreen *screen = s_win.windowScene.screen;
    UIEdgeInsets e;
    CGSize b;
    CGFloat sc;
    if (!s_view || !screen) {
        atomic_store(&s_pixels, 0);
        return;
    }
    sc = screen.nativeScale;
    b = s_view.bounds.size;
    if (s_view.contentScaleFactor != sc)
        s_view.contentScaleFactor = sc;
    e = s_view.safeAreaInsets;
    if (@available(iOS 26.0, *)) {      /* (it knows the corners too, and a window's own buttons) */
        UIEdgeInsets c = [s_view edgeInsetsForLayoutRegion:
            [UIViewLayoutRegion safeAreaLayoutRegionWithCornerAdaptation:UIViewLayoutRegionAdaptivityAxisHorizontal]];
        e = UIEdgeInsetsMake(MAX(e.top, c.top), MAX(e.left, c.left), MAX(e.bottom, c.bottom), MAX(e.right, c.right));
    }
    atomic_store(&s_unsafe[0], (int)ceil(e.left * sc));
    atomic_store(&s_unsafe[1], (int)ceil(e.top * sc));
    atomic_store(&s_unsafe[2], (int)ceil(e.right * sc));
    atomic_store(&s_unsafe[3], (int)ceil(e.bottom * sc));
    atomic_store(&s_dpi, screen_dpi(screen));
    atomic_store(&s_pixels, (uint64_t)(uint32_t)floor(b.width * sc + 0.5) << 32 |
                                (uint32_t)floor(b.height * sc + 0.5));
}

/* ---- touches ---------------------------------------------------------------------- */
/* a finger's number is its place here, for as long as it is down */
#define FINGERS 16
static const void *s_finger[FINGERS];

static void touches_note(NSSet<UITouch *> *touches, int what)
{
    CGFloat sc = s_view.contentScaleFactor;
    for (UITouch *t in touches) {
        const void *key = (__bridge const void *)t;
        CGPoint p = [t locationInView:s_view];
        int i, room = -1;
        for (i = 0; i < FINGERS && s_finger[i] != key; i++)
            if (!s_finger[i] && room < 0)
                room = i;
        if (i == FINGERS) {
            if (what != HOST_TOUCH_DOWN || room < 0)
                continue;
            i = room;
            s_finger[i] = key;
        }
        if (what == HOST_TOUCH_UP)
            s_finger[i] = NULL;
        qpush(HOST_EV_TOUCH, i, what, (float)(p.x * sc), (float)(p.y * sc));
    }
}

/* the fingers and keys that are down go up elsewhere, or not at all */
static void held_drop(void)
{
    int i;
    for (i = 0; i < FINGERS; i++)
        if (s_finger[i]) {
            s_finger[i] = NULL;
            qpush(HOST_EV_TOUCH, i, HOST_TOUCH_UP, 0, 0);
        }
    memset(s_down, 0, sizeof s_down);
}

/* the presses the game has no use for are the system's */
static NSSet<UIPress *> *keys_note(NSSet<UIPress *> *presses, int down)
{
    NSMutableSet<UIPress *> *rest = [NSMutableSet set];
    for (UIPress *p in presses)
        if (!p.key || (down && (p.key.modifierFlags & UIKeyModifierCommand)) || !key_event(p.key.keyCode, down))
            [rest addObject:p];
    return rest;
}

@implementation SbkView
+ (Class)layerClass { return [CAMetalLayer class]; }
- (BOOL)canBecomeFirstResponder { return YES; }
- (void)layoutSubviews
{
    [super layoutSubviews];
    window_note();
}
- (void)safeAreaInsetsDidChange
{
    [super safeAreaInsetsDidChange];
    window_note();
}
- (void)didMoveToWindow
{
    [super didMoveToWindow];
    window_note();
}
/* (three fingers at once are a player's, not an edit to be undone) */
- (UIEditingInteractionConfiguration)editingInteractionConfiguration { return UIEditingInteractionConfigurationNone; }

- (void)touchesBegan:(NSSet<UITouch *> *)t withEvent:(UIEvent *)ev { (void)ev; touches_note(t, HOST_TOUCH_DOWN); }
- (void)touchesMoved:(NSSet<UITouch *> *)t withEvent:(UIEvent *)ev { (void)ev; touches_note(t, HOST_TOUCH_MOVED); }
- (void)touchesEnded:(NSSet<UITouch *> *)t withEvent:(UIEvent *)ev { (void)ev; touches_note(t, HOST_TOUCH_UP); }
- (void)touchesCancelled:(NSSet<UITouch *> *)t withEvent:(UIEvent *)ev { (void)ev; touches_note(t, HOST_TOUCH_UP); }

- (void)pressesBegan:(NSSet<UIPress *> *)p withEvent:(UIPressesEvent *)ev
{
    p = keys_note(p, 1);
    if (p.count)
        [super pressesBegan:p withEvent:ev];
}
- (void)pressesEnded:(NSSet<UIPress *> *)p withEvent:(UIPressesEvent *)ev
{
    p = keys_note(p, 0);
    if (p.count)
        [super pressesEnded:p withEvent:ev];
}
- (void)pressesCancelled:(NSSet<UIPress *> *)p withEvent:(UIPressesEvent *)ev
{
    p = keys_note(p, 0);
    if (p.count)
        [super pressesCancelled:p withEvent:ev];
}
@end

@implementation SbkViewController
- (void)loadView
{
    SbkView *v = [[SbkView alloc] initWithFrame:CGRectMake(0, 0, 640, 360)];    /* (the window sets its size) */
    CAMetalLayer *l = (CAMetalLayer *)v.layer;
    CGColorSpaceRef rgb = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    v.multipleTouchEnabled = YES;
    v.backgroundColor = UIColor.blackColor;
    v.opaque = YES;
    l.pixelFormat = MTLPixelFormatBGRA8Unorm;
    l.framebufferOnly = YES;
    l.colorspace = rgb;
    CGColorSpaceRelease(rgb);
    self.view = v;
}
- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    [self.view becomeFirstResponder];       /* the keyboard's keys come to it */
    /* the system watches the edges for its gestures, and would hold back what is touched there
       until it knows: the game has buttons there */
    for (UIGestureRecognizer *g in self.view.window.gestureRecognizers) {
        g.delaysTouchesBegan = NO;
        g.delaysTouchesEnded = NO;
    }
}
- (UIInterfaceOrientationMask)supportedInterfaceOrientations { return UIInterfaceOrientationMaskLandscape; }
- (BOOL)prefersStatusBarHidden { return YES; }
/* The bar at the bottom is dimmed, and a gesture from an edge has to be made twice. (Were it
 * hidden altogether, the first would do.) */
- (BOOL)prefersHomeIndicatorAutoHidden { return NO; }
- (UIRectEdge)preferredScreenEdgesDeferringSystemGestures { return UIRectEdgeAll; }
@end

/* ---- the display's rate ------------------------------------------------------------ */
/* A display that goes faster than 60 does so only for a program that asks for it, through a
 * display link; the pictures themselves come from the pictures' thread, one for each drawable
 * the layer gives back. */
@interface SbkRate : NSObject
@end
@implementation SbkRate
- (void)beat:(CADisplayLink *)link { (void)link; }
@end
static CADisplayLink *s_link;

static void rate_ask(int on)
{
    NSInteger most = s_win.windowScene.screen.maximumFramesPerSecond;
    if (s_link && (!on || most <= 60)) {
        [s_link invalidate];
        s_link = nil;
    }
    if (on && most > 60 && !s_link) {
        s_link = [CADisplayLink displayLinkWithTarget:[SbkRate new] selector:@selector(beat:)];
        s_link.preferredFrameRateRange = CAFrameRateRangeMake(80, (float)most, (float)most);
        [s_link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    }
}

/* ---- in front, behind, in the background -------------------------------------------- */
static void front(int on)
{
    if (!on)
        held_drop();
    if (on != s_front)
        qpush(HOST_EV_FOCUS, 0, on, 0, 0);
    s_front = on;
    /* (a cutscene is watched without a touch, and a controller is none either) */
    UIApplication.sharedApplication.idleTimerDisabled = on != 0;
    rate_ask(on);
}

/* Returns when nothing is being drawn any more: a program that uses the GPU in the background
 * is ended by the system. */
static void background(void)
{
    front(0);
    if (!atomic_exchange(&s_seen, 0))
        return;
    if (s_opened) {
        sbk_phone_rests();
        rdr_metal_rests();
    }
    host_ios_sound_shown(0);
    host_ios_body_rests();
}

static void foreground(void)
{
    window_note();
    atomic_store(&s_seen, 1);
    host_ios_sound_shown(1);
}

static void window_make(UIWindowScene *scene)
{
    s_win = [[UIWindow alloc] initWithWindowScene:scene];
    s_win.backgroundColor = UIColor.blackColor;
    s_win.rootViewController = [SbkViewController new];
    s_view = (SbkView *)s_win.rootViewController.view;
    host_mutex_lock(s_lock);
    s_layer = (CAMetalLayer *)s_view.layer;
    host_mutex_unlock(s_lock);
    [s_win makeKeyAndVisible];
    window_note();
    if (s_opened)
        rdr_window();                   /* the one the game had is gone */
}

static void window_drop(void)
{
    if (!s_win)
        return;
    background();
    if (s_opened)
        rdr_window_gone();
    host_mutex_lock(s_lock);
    s_layer = nil;
    host_mutex_unlock(s_lock);
    s_win.hidden = YES;
    s_win = nil;
    s_view = nil;
    window_note();
}

/* ---- the program ------------------------------------------------------------------- */
@interface SbkScene : UIResponder <UIWindowSceneDelegate>
@end
@interface SbkApp : UIResponder <UIApplicationDelegate>
@end

@implementation SbkApp
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)o
{
    (void)app;
    (void)o;
    return YES;
}
- (UISceneConfiguration *)application:(UIApplication *)app
    configurationForConnectingSceneSession:(UISceneSession *)session
                                   options:(UISceneConnectionOptions *)o
{
    UISceneConfiguration *c = [[UISceneConfiguration alloc] initWithName:nil sessionRole:session.role];
    (void)app;
    (void)o;
    if ([session.role isEqualToString:UIWindowSceneSessionRoleApplication])
        c.delegateClass = [SbkScene class];
    return c;
}
/* the game's own loop: it returns when the program is to end, which a phone's is not asked to */
- (void)play { exit(sbk_main(s_argc, s_argv)); }
@end

@implementation SbkScene
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)o
{
    (void)session;
    (void)o;
    if ([scene isKindOfClass:[UIWindowScene class]] && !s_win)
        window_make((UIWindowScene *)scene);
}
- (void)sceneDidDisconnect:(UIScene *)scene
{
    if (s_win && (UIScene *)s_win.windowScene == scene)
        window_drop();
}
- (void)sceneWillEnterForeground:(UIScene *)scene
{
    static int begun;
    (void)scene;
    foreground();
    if (!begun) {
        begun = 1;
        [(SbkApp *)UIApplication.sharedApplication.delegate performSelector:@selector(play) withObject:nil afterDelay:0];
    }
}
- (void)sceneDidEnterBackground:(UIScene *)scene { (void)scene; background(); }
- (void)sceneDidBecomeActive:(UIScene *)scene { (void)scene; front(1); }
- (void)sceneWillResignActive:(UIScene *)scene { (void)scene; front(0); }
@end

int main(int argc, char **argv)
{
    s_argc = argc;
    s_argv = argv;
    s_lock = host_mutex_new();
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([SbkApp class]));
    }
}

/* ---- what host.h asks for ------------------------------------------------------------ */
void host_init(int argc, char **argv)
{
    (void)argc;
    (void)argv;
    host_ios_pads_open();
}

void host_shutdown(void)
{
    host_audio_close();
    host_ios_pads_close();
    host_window_close();
}

const char *host_save_dir(void)
{
    static char dir[1024];
    const char *e = getenv("SBK_SAVEDIR");
    if (!dir[0]) {
        @autoreleasepool {
            /* the program's own folder, which stays when it is replaced by a newer one. The
               system does not make it */
            NSString *base = [NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory,
                                                                 NSUserDomainMask, YES) firstObject];
            if (e)
                snprintf(dir, sizeof dir, "%s", e);
            else
                snprintf(dir, sizeof dir, "%s/%s", base ? [base fileSystemRepresentation] : ".", APP_NAME);
            if (!e && base)
                host_mkdir([base fileSystemRepresentation]);
        }
        host_mkdir(dir);
    }
    return dir;
}

const char *host_resource_dir(void)
{
    static char res[1024];
    const char *e = getenv("SBK_RESDIR");
    if (e)
        return e;
    if (!res[0]) {
        @autoreleasepool {
            NSString *r = [[NSBundle mainBundle] resourcePath];
            snprintf(res, sizeof res, "%s", r ? [r fileSystemRepresentation] : ".");
        }
    }
    return res;
}

/* the window is there before the game is; its size is the system's */
int host_window_open(int width, int height, const char *title)
{
    (void)width;
    (void)height;
    (void)title;
    if (!s_win)
        return 0;
    s_opened = 1;
    return 1;
}

void host_window_close(void)
{
    atomic_store(&s_seen, 0);       /* (the run is over: nothing is drawn, nothing is to be waited for) */
    s_opened = 0;
}

void *host_window_handle(void)
{
    void *l;
    host_mutex_lock(s_lock);
    l = (__bridge void *)s_layer;
    host_mutex_unlock(s_lock);
    return l;
}

/* The layer's drawable is kept at the view's size in pixels, so a renderer draws one pixel per
 * pixel of the display. It is set here, by the thread that takes the drawables. */
void host_window_pixels(int *w, int *h)
{
    uint64_t px = atomic_load(&s_pixels);
    CGSize want = CGSizeMake((double)(px >> 32), (double)(uint32_t)px);
    host_mutex_lock(s_lock);
    if (s_layer && want.width >= 1 && want.height >= 1 && !CGSizeEqualToSize(s_layer.drawableSize, want))
        s_layer.drawableSize = want;
    host_mutex_unlock(s_lock);
    *w = (int)(px >> 32);
    *h = (int)(uint32_t)px;
}

int host_window_seen(void) { return atomic_load(&s_seen); }

void host_window_unsafe(int edges[4])
{
    int i;
    for (i = 0; i < 4; i++)
        edges[i] = atomic_load(&s_unsafe[i]);
}

float host_window_dpi(void) { return atomic_load(&s_dpi); }

/* a frame of ARGB pixels (0xAARRGGBB, top row first) onto the window, from the pictures' thread */
void host_present(const uint32_t *argb, int w, int h)
{
    @autoreleasepool {
        CGColorSpaceRef rgb;
        CGDataProviderRef dp;
        CGImageRef img;
        NSData *d;
        if (!argb || !atomic_load(&s_seen))
            return;
        d = [NSData dataWithBytes:argb length:(NSUInteger)w * (NSUInteger)h * 4];
        dp = CGDataProviderCreateWithCFData((__bridge CFDataRef)d);
        rgb = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        img = CGImageCreate((size_t)w, (size_t)h, 8, 32, (size_t)w * 4, rgb,
                            kCGBitmapByteOrder32Little | (CGBitmapInfo)kCGImageAlphaNoneSkipFirst,
                            dp, NULL, false, kCGRenderingIntentDefault);
        CGColorSpaceRelease(rgb);
        CGDataProviderRelease(dp);
        dispatch_async(dispatch_get_main_queue(), ^{
            [CATransaction begin];
            [CATransaction setDisableActions:YES];
            s_view.layer.contents = (__bridge id)img;
            [CATransaction commit];
            CGImageRelease(img);
        });
    }
}

int host_poll_event(host_event *ev, uint32_t wait_ms)
{
    @autoreleasepool {
        CFTimeInterval left = wait_ms == 0xFFFFFFFFu ? 1e9 : wait_ms / 1000.0;
        host_ios_sound_step();
        while (s_qh == s_qt) {
            if (CFRunLoopRunInMode(kCFRunLoopDefaultMode, left, true) != kCFRunLoopRunHandledSource)
                break;                  /* nothing more is there, or the time is over */
            if (wait_ms != 0xFFFFFFFFu)
                left = 0;               /* the rest of what is queued, no more waiting */
        }
    }
    if (s_qh == s_qt)
        return 0;
    *ev = s_q[s_qh];
    s_qh = (s_qh + 1) % QMAX;
    return 1;
}

/* waits until it is read, as the others do */
void host_message_box(const char *text, const char *caption)
{
    __block int read = 0;
    @autoreleasepool {
        UIAlertController *a =
            [UIAlertController alertControllerWithTitle:[NSString stringWithUTF8String:caption ? caption : APP_NAME]
                                                message:[NSString stringWithUTF8String:text ? text : ""]
                                         preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction *x) { (void)x; read = 1; }]];
        if (!s_win)
            return;
        [s_win.rootViewController presentViewController:a animated:NO completion:nil];
    }
    while (!read && s_win)
        @autoreleasepool {
            CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.1, true);
        }
}
