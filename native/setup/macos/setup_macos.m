/* setup_macos.m: the first launch's window on the Mac (AppKit); the work is setup.c.
 *
 *   1 the player's ROM, checked by MD5 as it is chosen
 *   2 the data made from it, with progress
 *   3 ready: the ROM can be put away; Play
 *
 * After an update there is only 2, and the game starts by itself. The game's own window comes after this one, in the
 * same run of the program: as the host does (host_macos.m), this drains Cocoa's queue itself and never runs [NSApp run].
 * SBK_SNAPSHOT=DIR writes each page to DIR as a PNG, and starts by itself with a good ROM. */
#import <Cocoa/Cocoa.h>
#include <pthread.h>
#include "host.h"
#include "setup.h"

const char *setup_beside(void) { return NULL; }     /* (in the app it would break its signature) */
const char *setup_home(void) { return setup_old_dir(); }

/* The folder the app is in. An app that was downloaded and not yet moved is run by the system from a copy somewhere
 * else, which cannot be written and is not where the player has it */
const char *setup_saves_beside(void)
{
    static char dir[2048];
    if (!dir[0]) {
        @autoreleasepool {
            NSString *app = NSBundle.mainBundle.bundlePath;
            if ([app.pathExtension isEqualToString:@"app"] && ![app containsString:@"/AppTranslocation/"])
                snprintf(dir, sizeof dir, "%s", app.stringByDeletingLastPathComponent.fileSystemRepresentation);
        }
    }
    return dir[0] ? dir : NULL;
}

#define WIDTH 620
#define PAGE_WIDTH (WIDTH - 56)

static NSString *g_rom;
static int g_ok, g_checking;
static volatile int g_cancel;

static NSTextField *label(NSString *s, CGFloat size, BOOL bold)
{
    NSTextField *t = [NSTextField wrappingLabelWithString:s];
    t.font = bold ? [NSFont boldSystemFontOfSize:size] : [NSFont systemFontOfSize:size];
    t.selectable = YES;
    t.preferredMaxLayoutWidth = PAGE_WIDTH;
    return t;
}

static NSTextField *mono(NSString *s)
{
    NSTextField *t = [NSTextField wrappingLabelWithString:s];
    t.font = [NSFont monospacedSystemFontOfSize:11 weight:NSFontWeightRegular];
    t.textColor = NSColor.secondaryLabelColor;
    t.selectable = YES;
    t.preferredMaxLayoutWidth = PAGE_WIDTH;
    return t;
}

static NSStackView *stack(NSUserInterfaceLayoutOrientation way, NSArray<NSView *> *views, CGFloat spacing)
{
    NSStackView *s = [NSStackView stackViewWithViews:views];
    s.orientation = way;
    if (way == NSUserInterfaceLayoutOrientationVertical)
        s.alignment = NSLayoutAttributeLeading;
    s.spacing = spacing;
    return s;
}
#define COLUMN NSUserInterfaceLayoutOrientationVertical
#define ROW NSUserInterfaceLayoutOrientationHorizontal

@interface SbkSetup : NSObject <NSApplicationDelegate, NSWindowDelegate>
@property (strong) NSWindow *window;
@property (strong) NSTextField *line, *status;
@property (strong) NSButton *go;
@property (strong) NSProgressIndicator *bar;
@property int why, result;                      /* result: -1 while it is open */
@property BOOL working, leaving;
- (void)done:(int)ok error:(NSString *)err;
@end

static void progress(void *ctx, double f, const char *s)
{
    SbkSetup *me = (__bridge SbkSetup *)ctx;
    NSString *said = s ? @(s) : nil;
    dispatch_async(dispatch_get_main_queue(), ^{
        me.bar.doubleValue = f;
        if (said && !g_cancel)
            me.status.stringValue = said;
    });
}

static void *work_main(void *arg)
{
    SbkSetup *me = (__bridge_transfer SbkSetup *)arg;
    char err[1024] = "", *rom;
    int ok;
    @autoreleasepool {
        rom = g_rom ? strdup(g_rom.fileSystemRepresentation) : NULL;
        ok = setup_work(me.why, rom, progress, (__bridge void *)me, &g_cancel, err, sizeof err);
        free(rom);
        NSString *said = @(err);
        dispatch_async(dispatch_get_main_queue(), ^{ [me done:ok error:said]; });
    }
    return NULL;
}

@implementation SbkSetup

/* Quit, or the window closed: a setup under way is stopped first, and cleans up after itself */
- (void)leave
{
    if (self.working) {
        self.leaving = YES;
        [self stop:nil];
    } else {
        self.result = 0;
    }
}
- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)app { [self leave]; return NSTerminateCancel; }
- (BOOL)windowShouldClose:(NSWindow *)w { [self leave]; return NO; }

- (NSButton *)button:(NSString *)t action:(SEL)a first:(BOOL)first
{
    NSButton *b = [NSButton buttonWithTitle:t target:self action:a];
    if (first)
        b.keyEquivalent = @"\r";
    return b;
}

- (void)page:(NSArray<NSView *> *)rows buttons:(NSArray<NSButton *> *)buttons
{
    NSView *root = [NSView new], *content = stack(COLUMN, rows, 14), *bb = stack(ROW, buttons, 8);
    content.translatesAutoresizingMaskIntoConstraints = NO;
    bb.translatesAutoresizingMaskIntoConstraints = NO;
    [root addSubview:content];
    [root addSubview:bb];
    [NSLayoutConstraint activateConstraints:@[
        [content.topAnchor constraintEqualToAnchor:root.topAnchor constant:24],
        [content.leadingAnchor constraintEqualToAnchor:root.leadingAnchor constant:28],
        [content.trailingAnchor constraintEqualToAnchor:root.trailingAnchor constant:-28],
        [bb.trailingAnchor constraintEqualToAnchor:root.trailingAnchor constant:-20],
        [bb.bottomAnchor constraintEqualToAnchor:root.bottomAnchor constant:-20],
        [content.bottomAnchor constraintLessThanOrEqualToAnchor:bb.topAnchor constant:-16],
    ]];
    self.window.contentView = root;
    [self snapshot];
}

- (void)snapshot
{
    static int n;
    NSString *dir = NSProcessInfo.processInfo.environment[@"SBK_SNAPSHOT"];
    int k = ++n;
    if (!dir)
        return;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 200 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        NSView *v = self.window.contentView;
        NSBitmapImageRep *rep = [v bitmapImageRepForCachingDisplayInRect:v.bounds];
        [v.effectiveAppearance performAsCurrentDrawingAppearance:^{
            [NSGraphicsContext saveGraphicsState];
            NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
            [NSColor.windowBackgroundColor setFill];
            NSRectFill(v.bounds);
            [NSGraphicsContext restoreGraphicsState];
        }];
        [v cacheDisplayInRect:v.bounds toBitmapImageRep:rep];
        [[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}]
            writeToFile:[dir stringByAppendingPathComponent:[NSString stringWithFormat:@"page%02d.png", k]] atomically:YES];
    });
}

/* ---- 1: the ROM ---- */
- (void)ask
{
    NSButton *b = [self button:@"Choose..." action:@selector(choose:) first:NO];
    NSTextField *title = [NSTextField labelWithString:@SETUP_ROM_TITLE];
    title.font = [NSFont boldSystemFontOfSize:13];
    self.line = mono(@"No file chosen");
    self.go = [self button:@"Set Up" action:@selector(setUp:) first:YES];
    [self page:@[ label(@SETUP_ASK_TITLE, 20, YES), label(@SETUP_ASK_TEXT, 13, NO),
                  stack(COLUMN, @[ stack(ROW, @[ title, b ], 8), mono(@"Expected MD5     " SETUP_ROM_MD5), self.line ], 4) ]
       buttons:@[ [self button:@"Quit" action:@selector(quit:) first:NO], self.go ]];
    if (g_rom)
        [self check:g_rom];
    [self ready];
}

- (void)ready { self.go.enabled = g_ok && !g_checking; }

- (void)choose:(NSButton *)b
{
    NSOpenPanel *p = [NSOpenPanel openPanel];
    p.message = @SETUP_ROM_TITLE;
    [p beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse r) {
        if (r == NSModalResponseOK)
            [self check:p.URL.path];
    }];
}

- (void)check:(NSString *)path
{
    NSString *name = path.lastPathComponent;
    g_rom = path;
    g_ok = 0;
    g_checking++;
    self.line.stringValue = [NSString stringWithFormat:@"%@: checking...", name];
    self.line.textColor = NSColor.secondaryLabelColor;
    [self ready];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        setup_check c;
        setup_check_rom(path.fileSystemRepresentation, &c);
        NSString *said = [NSString stringWithFormat:@"Your file's MD5  %s  %@\n%@\n%s", c.md5, c.ok ? @"✓ matches" : @"✗ does not match", name, c.note];
        int ok = c.ok;
        dispatch_async(dispatch_get_main_queue(), ^{
            g_checking--;
            if ([g_rom isEqualToString:path]) {             /* (else another was chosen since) */
                self.line.stringValue = said;
                self.line.textColor = ok ? NSColor.systemGreenColor : NSColor.systemRedColor;
                g_ok = ok;
            }
            [self ready];
            [self snapshot];
            if (getenv("SBK_SNAPSHOT") && self.go.enabled)
                [self setUp:nil];
        });
    });
}

/* ---- 2: the data ---- */
- (void)setUp:(id)s { self.why = SETUP_ASK; [self work]; }

- (void)work
{
    NSButton *stop = [self button:@"Cancel" action:@selector(stop:) first:NO];
    pthread_attr_t a;
    pthread_t t;
    self.bar = [NSProgressIndicator new];
    self.bar.indeterminate = NO;
    self.bar.minValue = 0;
    self.bar.maxValue = 1;
    [self.bar.widthAnchor constraintEqualToConstant:PAGE_WIDTH].active = YES;
    self.status = label(@"Starting", 13, NO);
    [self page:@[ label(self.why == SETUP_ASK ? @SETUP_WORK_TITLE : @SETUP_AGAIN_TITLE, 20, YES), self.bar, self.status ]
       buttons:self.why == SETUP_ASK ? @[ stop ] : @[]];
    g_cancel = 0;
    self.working = YES;
    pthread_attr_init(&a);
    pthread_attr_setstacksize(&a, SETUP_STACK);
    pthread_attr_setdetachstate(&a, PTHREAD_CREATE_DETACHED);
    pthread_create(&t, &a, work_main, (__bridge_retained void *)self);
    pthread_attr_destroy(&a);
}

- (void)stop:(NSButton *)b
{
    g_cancel = 1;
    b.enabled = NO;
    self.status.stringValue = @"Stopping...";
}

/* ---- 3: the result ---- */
- (void)done:(int)ok error:(NSString *)err
{
    self.working = NO;
    if (self.leaving) {
        self.result = 0;
    } else if (ok && self.why != SETUP_ASK) {
        self.result = 1;
    } else if (ok) {
        [self page:@[ label(@SETUP_DONE_TITLE, 20, YES), label(@SETUP_DONE_TEXT, 13, YES),
                      label(@"Updates of the game do not need it either. The game's data is in your Library:", 13, NO),
                      mono(@(setup_data_dir())), label(@"Your saves and settings are in this folder:", 13, NO), mono(@(host_save_dir())),
                      label(@SETUP_KEYS, 13, NO) ]
           buttons:@[ [self button:@"Quit" action:@selector(quit:) first:NO], [self button:@"Play" action:@selector(play:) first:YES] ]];
    } else if (g_cancel) {
        [self ask];
    } else {
        NSTextField *t = label(err, 13, NO);
        t.textColor = NSColor.systemRedColor;
        [self page:@[ label(@SETUP_FAIL_TITLE, 20, YES), t ]
           buttons:@[ [self button:@"Quit" action:@selector(quit:) first:NO],
                      [self button:self.why == SETUP_ASK ? @"Back" : @"Choose ROM" action:@selector(back:) first:YES] ]];
    }
}

- (void)back:(id)s { [self ask]; }
- (void)play:(id)s { self.result = 1; }
- (void)quit:(id)s { [self leave]; }
@end

int host_setup(int why)
{
    int result;
    @autoreleasepool {
        SbkSetup *me = [SbkSetup new];
        NSMenu *bar = [NSMenu new], *app = [NSMenu new];
        NSMenuItem *item = [NSMenuItem new];
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:getenv("SBK_NOACTIVATE") ? NSApplicationActivationPolicyProhibited : NSApplicationActivationPolicyRegular];
        NSApp.delegate = me;
        [app addItemWithTitle:@"Quit " SETUP_PRODUCT action:@selector(terminate:) keyEquivalent:@"q"];
        item.submenu = app;
        [bar addItem:item];
        NSApp.mainMenu = bar;
        [NSApp finishLaunching];
        me.result = -1;
        me.why = why;
        me.window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, WIDTH, 460)
                                                styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable
                                                  backing:NSBackingStoreBuffered defer:NO];
        me.window.releasedWhenClosed = NO;
        me.window.title = @SETUP_PRODUCT;
        me.window.delegate = me;
        if (setup_given)
            g_rom = @(setup_given);
        if (why != SETUP_ASK)
            [me work];
        else
            [me ask];
        [me.window center];
        if (getenv("SBK_NOACTIVATE")) {
            [me.window orderBack:nil];
        } else {
            [me.window makeKeyAndOrderFront:nil];
            [NSApp activateIgnoringOtherApps:YES];
        }
        while (me.result < 0) {
            @autoreleasepool {
                NSEvent *e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:0.25]
                                                   inMode:NSDefaultRunLoopMode dequeue:YES];
                if (e)
                    [NSApp sendEvent:e];
                [NSApp updateWindows];
            }
        }
        result = me.result;
        me.window.delegate = nil;
        [me.window orderOut:nil];
        [me.window close];
        NSApp.delegate = nil;                   /* (host_init sets the game's own, and its menu) */
    }
    return result;
}
