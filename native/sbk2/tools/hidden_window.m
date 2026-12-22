/* hidden_window.m: the Mac program with its window made but never shown, for a test of the
 * window's own path without anything on the screen. The window says it is seen, so pictures
 * are drawn; after 6 seconds it is made smaller, after 14 closed. With Apple's checker for
 * calls that belong on the main thread:
 *
 *   clang -dynamiclib native/sbk2/tools/hidden_window.m -framework Cocoa -o build/native/sbk2/hidden_window.dylib
 *   SBK_SAVEDIR=$(mktemp -d) SBK_NOACTIVATE=1 SBK_NOSOUND=1 SBK_STATS=1 \
 *   DYLD_INSERT_LIBRARIES=build/native/sbk2/hidden_window.dylib:$(xcode-select -p)/usr/lib/libMainThreadChecker.dylib \
 *   build/native/sbk2/macos-metal/snowboardkids2
 */
#import <Cocoa/Cocoa.h>
#import <objc/runtime.h>
static void none1(id s, SEL c, id a) {}
static void none2(id s, SEL c, NSInteger a, NSInteger b) {}
static BOOL policy(id s, SEL c, NSInteger p) { return YES; }
static NSWindowOcclusionState seen(id s, SEL c) { return NSWindowOcclusionStateVisible; }
static void put(Class k, SEL s, IMP f) { class_replaceMethod(k, s, f, method_getTypeEncoding(class_getInstanceMethod(k, s))); }
__attribute__((constructor)) static void hide(void) {
    Class w = [NSWindow class];
    put(w, @selector(orderFront:), (IMP)none1); put(w, @selector(orderBack:), (IMP)none1); put(w, @selector(makeKeyAndOrderFront:), (IMP)none1);
    put(w, @selector(orderFrontRegardless), (IMP)none1); put(w, @selector(toggleFullScreen:), (IMP)none1); put(w, @selector(orderWindow:relativeTo:), (IMP)none2);
    put(w, @selector(occlusionState), (IMP)seen);
    put([NSApplication class], @selector(activateIgnoringOtherApps:), (IMP)none1); put([NSApplication class], @selector(setActivationPolicy:), (IMP)policy);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 6 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ NSWindow *n = [NSApp windows].firstObject; fprintf(stderr, "hidden: visible %d, now smaller\n", n.visible); [n setContentSize:NSMakeSize(500, 300)]; });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 14 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ fprintf(stderr, "hidden: closing\n"); [[NSApp windows].firstObject performClose:nil]; });
}
