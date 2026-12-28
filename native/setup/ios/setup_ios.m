/* setup_ios.m: the first launch's screens on the iPhone and iPad (UIKit), over the game's own; the work is setup.c.
 *
 *   1 the player's ROM, chosen in the system's file browser (Files, iCloud Drive), checked by MD5
 *   2 the data made from it, with progress
 *   3 ready: the ROM can be put away; Play
 *
 * After an update there is only 2, and the game starts by itself. The game's thread waits in host_setup
 * meanwhile; where that is the system's own (Snowboard Kids 2), it goes on with the system's events there. The file browser
 * gives a copy, in the app's temporary folder: it is deleted when the data is made. The data is in the
 * app's Application Support, left out of the device's backups, which the saves beside it are in. */
#import <UIKit/UIKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include "host.h"
#include "setup.h"

const char *setup_beside(void) { return NULL; }
const char *setup_home(void) { return host_save_dir(); }

@interface SbkSetupController : UIViewController <UIDocumentPickerDelegate>
@property int why;
@property (copy) void (^over)(int ok);
- (void)done:(int)ok error:(NSString *)err;
- (NSString *)rom;
- (void)give:(NSString *)path;
@end

static volatile int g_cancel;

static void progress(void *ctx, double f, const char *s);

static void *work_main(void *arg)
{
    SbkSetupController *me = (__bridge_transfer SbkSetupController *)arg;
    @autoreleasepool {
        char err[1024] = "", *rom = me.rom ? strdup(me.rom.fileSystemRepresentation) : NULL;
        int ok = setup_work(me.why, rom, progress, (__bridge void *)me, &g_cancel, err, sizeof err);
        free(rom);
        NSString *said = @(err);
        dispatch_async(dispatch_get_main_queue(), ^{ [me done:ok error:said]; });
    }
    return NULL;
}

@implementation SbkSetupController {
    UIStackView *_page;
    UILabel *_line, *_status;
    UIProgressView *_bar;
    UIButton *_go, *_stop;
    NSURL *_file;
    int _ok, _asked;
}

static void progress(void *ctx, double f, const char *s)
{
    SbkSetupController *me = (__bridge SbkSetupController *)ctx;
    NSString *said = s ? @(s) : nil;
    dispatch_async(dispatch_get_main_queue(), ^{
        [me->_bar setProgress:(float)f animated:NO];
        if (said && !g_cancel)
            me->_status.text = said;
    });
}

- (NSString *)rom { return _file.path; }

/* one named beforehand (setup.h) */
- (void)give:(NSString *)path { _file = [NSURL fileURLWithPath:path]; }

- (void)viewDidLoad
{
    UIScrollView *scroll = [UIScrollView new];
    UILayoutGuide *safe, *in;
    [super viewDidLoad];
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    _page = [UIStackView new];
    _page.axis = UILayoutConstraintAxisVertical;
    _page.spacing = 12;
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    _page.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:scroll];
    [scroll addSubview:_page];
    safe = self.view.safeAreaLayoutGuide;
    in = scroll.contentLayoutGuide;
    NSLayoutConstraint *wide = [_page.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor constant:-48];
    wide.priority = 999;        /* (a tablet's page is no wider than a page) */
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:safe.topAnchor], [scroll.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor], [scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],
        [_page.topAnchor constraintEqualToAnchor:in.topAnchor constant:24], [_page.bottomAnchor constraintEqualToAnchor:in.bottomAnchor constant:-24],
        [_page.centerXAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.centerXAnchor],
        [in.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor],
        wide, [_page.widthAnchor constraintLessThanOrEqualToAnchor:scroll.frameLayoutGuide.widthAnchor constant:-48], [_page.widthAnchor constraintLessThanOrEqualToConstant:620],
    ]];
    if (self.why == SETUP_ASK)
        [self ask];
    else
        [self work];
}

- (UILabel *)label:(NSString *)s style:(UIFontTextStyle)style bold:(BOOL)bold
{
    UILabel *t = [UILabel new];
    UIFont *f = [UIFont preferredFontForTextStyle:style];
    t.font = bold ? [UIFont boldSystemFontOfSize:f.pointSize] : f;
    t.numberOfLines = 0;
    t.text = s;
    [_page addArrangedSubview:t];
    return t;
}

- (UILabel *)mono:(NSString *)s
{
    UILabel *t = [self label:s style:UIFontTextStyleCaption1 bold:NO];
    t.font = [UIFont monospacedSystemFontOfSize:t.font.pointSize weight:UIFontWeightRegular];
    t.textColor = UIColor.secondaryLabelColor;
    return t;
}

- (UIButton *)button:(NSString *)s main:(BOOL)main action:(SEL)a
{
    UIButtonConfiguration *c = main ? [UIButtonConfiguration filledButtonConfiguration] : [UIButtonConfiguration grayButtonConfiguration];
    UIButton *b;
    c.title = s;
    b = [UIButton buttonWithConfiguration:c primaryAction:nil];
    [b addTarget:self action:a forControlEvents:UIControlEventPrimaryActionTriggered];
    return b;
}

/* a button of the page's own, at its right */
- (UIButton *)last:(NSString *)s main:(BOOL)main action:(SEL)a
{
    UIButton *b = [self button:s main:main action:a];
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[ [UIView new], b ]];
    [_page addArrangedSubview:row];
    return b;
}

- (void)clear
{
    for (UIView *v in _page.arrangedSubviews)
        [v removeFromSuperview];
    _line = _status = nil;
    _bar = nil;
    _go = _stop = nil;
}

/* ---- 1: the ROM ---- */
- (void)ask
{
    UILabel *t;
    UIButton *b;
    UIStackView *row;
    self.why = SETUP_ASK;
    [self clear];
    [self label:@SETUP_ASK_TITLE style:UIFontTextStyleTitle1 bold:YES];
    [self label:@SETUP_ASK_TEXT style:UIFontTextStyleBody bold:NO];
    t = [self label:@SETUP_ROM_TITLE style:UIFontTextStyleBody bold:YES];
    b = [self button:@"Choose..." main:NO action:@selector(choose:)];
    [b setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [b setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [t removeFromSuperview];
    row = [[UIStackView alloc] initWithArrangedSubviews:@[ t, b ]];
    row.spacing = 8;
    row.alignment = UIStackViewAlignmentCenter;
    [_page addArrangedSubview:row];
    [self mono:@"Expected MD5\n" SETUP_ROM_MD5];
    _line = [self mono:@"No file chosen"];
    _go = [self last:@"Set Up" main:YES action:@selector(setUp)];
    if (_file)
        [self check:_file];
    [self ready];
}

- (void)ready { _go.enabled = _ok; }

- (void)choose:(UIButton *)b
{
    UIDocumentPickerViewController *p = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[ UTTypeItem ] asCopy:YES];
    p.delegate = self;
    [self presentViewController:p animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)p didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls
{
    (void)p;
    if (urls.count)
        [self check:urls[0]];
}

- (void)check:(NSURL *)file
{
    int asked = ++_asked;
    _file = file;
    _ok = 0;
    _line.text = [NSString stringWithFormat:@"%@: checking...", file.lastPathComponent];
    _line.textColor = UIColor.secondaryLabelColor;
    [self ready];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        setup_check c;
        setup_check_rom(file.path.fileSystemRepresentation, &c);
        NSString *said = [NSString stringWithFormat:@"Your file's MD5\n%s\n%@\n%@\n%s", c.md5,
                                                    c.ok ? @"✓ matches" : @"✗ does not match", file.lastPathComponent, c.note];
        int ok = c.ok;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self->_asked != asked)           /* (another was chosen since) */
                return;
            self->_ok = ok;
            self->_line.text = said;
            self->_line.textColor = ok ? UIColor.systemGreenColor : UIColor.systemRedColor;
            [self ready];
            if (getenv("SBK_SNAPSHOT") && self->_go.enabled)    /* (a scripted run) */
                [self setUp];
        });
    });
}

/* ---- 2: the data ---- */
- (void)setUp { [self work]; }

- (void)work
{
    pthread_attr_t a;
    pthread_t t;
    [self clear];
    [self label:self.why == SETUP_ASK ? @SETUP_WORK_TITLE : @SETUP_AGAIN_TITLE style:UIFontTextStyleTitle1 bold:YES];
    _bar = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    [_page addArrangedSubview:_bar];
    _status = [self label:@"Starting" style:UIFontTextStyleBody bold:NO];
    [self label:@"Keep the app open until this is done." style:UIFontTextStyleBody bold:NO];
    if (self.why == SETUP_ASK)
        _stop = [self last:@"Cancel" main:NO action:@selector(stop)];
    g_cancel = 0;
    pthread_attr_init(&a);
    pthread_attr_setstacksize(&a, SETUP_STACK);
    pthread_attr_setdetachstate(&a, PTHREAD_CREATE_DETACHED);
    pthread_create(&t, &a, work_main, (__bridge_retained void *)self);
    pthread_attr_destroy(&a);
}

- (void)stop
{
    g_cancel = 1;
    _stop.enabled = NO;
    _status.text = @"Stopping...";
}

/* ---- 3: the result ---- */
- (void)done:(int)ok error:(NSString *)err
{
    if (!ok && g_cancel) {
        [self ask];
        return;
    }
    if (!ok) {
        [self clear];
        [self label:@SETUP_FAIL_TITLE style:UIFontTextStyleTitle1 bold:YES];
        [self label:err style:UIFontTextStyleBody bold:NO].textColor = UIColor.systemRedColor;
        [self last:self.why == SETUP_ASK ? @"Back" : @"Choose ROM" main:YES action:@selector(ask)];
        return;
    }
    [[NSURL fileURLWithPath:@(setup_data_dir())] setResourceValue:@YES forKey:NSURLIsExcludedFromBackupKey error:NULL];
    if (_file && [_file.path.stringByStandardizingPath hasPrefix:NSTemporaryDirectory().stringByStandardizingPath])     /* (the browser's copy) */
        [NSFileManager.defaultManager removeItemAtURL:_file error:NULL];
    if (self.why != SETUP_ASK) {
        self.over(1);
        return;
    }
    [self clear];
    [self label:@SETUP_DONE_TITLE style:UIFontTextStyleTitle1 bold:YES];
    [self label:@SETUP_DONE_TEXT style:UIFontTextStyleBody bold:YES];
    [self label:@SETUP_PHONE_TEXT style:UIFontTextStyleBody bold:NO];
    [self last:@"Play" main:YES action:@selector(play)];
}

- (void)play { self.over(1); }
- (BOOL)prefersStatusBarHidden { return YES; }
@end

static UIViewController *top(void)
{
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
        if ([s isKindOfClass:[UIWindowScene class]])
            for (UIWindow *w in ((UIWindowScene *)s).windows)
                if (w.rootViewController)
                    return w.rootViewController;
    return nil;
}

static void show(int why, void (^over)(int ok))
{
    UIViewController *under = top();
    SbkSetupController *c = [SbkSetupController new];
    if (!under) {
        over(0);
        return;
    }
    c.why = why;
    c.modalPresentationStyle = UIModalPresentationFullScreen;
    if (setup_given)
        [c give:@(setup_given)];
    c.over = ^(int ok) {
        [under dismissViewControllerAnimated:NO completion:^{
            [under.view becomeFirstResponder];          /* (the keyboard is the game's again) */
            over(ok);
        }];
    };
    [under presentViewController:c animated:NO completion:nil];
}

int host_setup(int why)
{
    dispatch_semaphore_t over = dispatch_semaphore_create(0);
    __block int result = -1;
    if (NSThread.isMainThread) {
        show(why, ^(int ok) { result = ok; });
        while (result < 0)
            @autoreleasepool {
                [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.25]];
            }
        return result;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        show(why, ^(int ok) {
            result = ok;
            dispatch_semaphore_signal(over);
        });
    });
    dispatch_semaphore_wait(over, DISPATCH_TIME_FOREVER);
    return result;
}
