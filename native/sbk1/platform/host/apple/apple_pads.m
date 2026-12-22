/* apple_pads.m: the game controllers on macOS and iOS (host.h).
 *
 * Any controller the system knows (Xbox, PlayStation, MFi, Switch Pro) through
 * GameController.framework, four at most, each in its place in s_pad until it is gone.
 * The list is looked at again at every read. On an iPhone the first place, while it has none,
 * has the telephone's own motor: that is the player with the pad on the screen.
 *
 * Compiled without ARC, and right with it: what is kept beyond a call is retained by hand. */
#import <CoreHaptics/CoreHaptics.h>
#import <GameController/GameController.h>
#include <TargetConditionals.h>
#include <stdio.h>
#include <string.h>
#include "host.h"
#include "apple_pads.h"

#if __has_feature(objc_arc)
#define KEEP(o) (o)
#define DROP(o) ((void)(o))
#else
#define KEEP(o) [(o) retain]
#define DROP(o) [(o) release]
#endif

static host_mutex *s_pads_lock;

typedef struct Pad {
    GCController *c;
    CHHapticEngine *engine;             /* the motor's, made when it first runs */
    id<CHHapticPatternPlayer> motor;    /* one event at full strength with no end */
    int runs;
} Pad;
static Pad s_pad[HOST_PADS];

/* the motor there is for a place: its game controller's, or the telephone's: 1 when there is one */
static int motor_there(const Pad *p)
{
    if (p->c)
        return p->c.haptics != nil;
#if TARGET_OS_IOS
    return p == &s_pad[0] && [CHHapticEngine capabilitiesForHardware].supportsHaptics;
#else
    return 0;
#endif
}

static CHHapticEngine *motor_engine(const Pad *p)      /* (the caller's to release) */
{
    if (p->c)
        return KEEP([p->c.haptics createEngineWithLocality:GCHapticsLocalityDefault]);
#if TARGET_OS_IOS
    return [[CHHapticEngine alloc] initAndReturnError:nil];
#else
    return nil;
#endif
}

static void motor_drop(Pad *p)
{
    if (p->motor && p->runs)
        [p->motor stopAtTime:CHHapticTimeImmediate error:nil];
    if (p->engine)
        [p->engine stopWithCompletionHandler:nil];
    DROP(p->motor);
    DROP(p->engine);
    p->motor = nil;
    p->engine = nil;
    p->runs = 0;
}

static void pad_drop(Pad *p)
{
    motor_drop(p);
    DROP(p->c);
    p->c = nil;
}

void apple_pads_open(void) { s_pads_lock = host_mutex_new(); }

void apple_pads_close(void)
{
    int i;
    @autoreleasepool {
        host_mutex_lock(s_pads_lock);
        for (i = 0; i < HOST_PADS; i++)
            pad_drop(&s_pad[i]);
        host_mutex_unlock(s_pads_lock);
    }
}

/* under the lock: the places brought up to date with the controllers there are */
static void pads_look(void)
{
    NSArray<GCController *> *all = GCController.controllers;
    int i;
    for (i = 0; i < HOST_PADS; i++)
        if (s_pad[i].c && ![all containsObject:s_pad[i].c])
            pad_drop(&s_pad[i]);
    for (GCController *c in all) {
        if (!c.extendedGamepad)
            continue;
        for (i = 0; i < HOST_PADS && s_pad[i].c != c; i++)
            ;
        if (i < HOST_PADS)
            continue;
        for (i = 0; i < HOST_PADS && s_pad[i].c; i++)
            ;
        if (i == HOST_PADS)
            break;
        motor_drop(&s_pad[i]);                          /* (the telephone's, if it was that) */
        s_pad[i].c = KEEP(c);
        c.playerIndex = (GCControllerPlayerIndex)i;     /* its light */
    }
}

int host_pad_there(int i)
{
    int r;
    if (i < 0 || i >= HOST_PADS)
        return 0;
    @autoreleasepool {
        host_mutex_lock(s_pads_lock);
        pads_look();
        r = s_pad[i].c != nil;
        host_mutex_unlock(s_pads_lock);
    }
    return r;
}

int host_pad_read(int i, host_pad *o)
{
    memset(o, 0, sizeof *o);
    if (i < 0 || i >= HOST_PADS)
        return 0;
    @autoreleasepool {
        GCExtendedGamepad *g;
        unsigned b = 0;
        host_mutex_lock(s_pads_lock);
        pads_look();
        g = s_pad[i].c.extendedGamepad;
        host_mutex_unlock(s_pads_lock);
        if (!g)
            return 0;
        o->x = g.leftThumbstick.xAxis.value;
        o->y = -g.leftThumbstick.yAxis.value;
        o->rx = g.rightThumbstick.xAxis.value;
        o->ry = -g.rightThumbstick.yAxis.value;
        if (g.buttonA.pressed) b |= 1u << 0;
        if (g.buttonB.pressed) b |= 1u << 1;
        if (g.buttonX.pressed) b |= 1u << 2;
        if (g.buttonY.pressed) b |= 1u << 3;
        if (g.leftShoulder.pressed) b |= 1u << 4;
        if (g.rightShoulder.pressed) b |= 1u << 5;
        if (g.buttonOptions.pressed) b |= 1u << 6;
        if (g.buttonMenu.pressed) b |= 1u << 7;
        if (g.leftThumbstickButton.pressed) b |= 1u << 8;
        if (g.rightThumbstickButton.pressed) b |= 1u << 9;
        if (g.leftTrigger.value > 0.5f) b |= 1u << 10;
        if (g.rightTrigger.value > 0.5f) b |= 1u << 11;
        if (g.dpad.up.pressed) b |= 1u << 12;
        if (g.dpad.right.pressed) b |= 1u << 13;
        if (g.dpad.down.pressed) b |= 1u << 14;
        if (g.dpad.left.pressed) b |= 1u << 15;
        o->buttons = b;
        return 1;
    }
}

int host_pad_name(int i, char *buf, int n)
{
    int r = 0;
    if (i < 0 || i >= HOST_PADS || n <= 0)
        return 0;
    @autoreleasepool {
        host_mutex_lock(s_pads_lock);
        pads_look();
        if (s_pad[i].c) {
            const char *s = [s_pad[i].c.vendorName UTF8String];
            snprintf(buf, (size_t)n, "%s", s && *s ? s : "Controller");
            r = 1;
        }
        host_mutex_unlock(s_pads_lock);
    }
    return r;
}

/* under the lock: the pad's motor made ready to run */
static int motor_make(Pad *p)
{
    NSError *err = nil;
    CHHapticEventParameter *strength, *dull;
    CHHapticEvent *ev;
    CHHapticPattern *pat;
    if (p->motor)
        return 1;
    p->engine = motor_engine(p);
    if (!p->engine || ![p->engine startAndReturnError:&err]) {
        DROP(p->engine);
        p->engine = nil;
        return 0;
    }
    strength = [[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticIntensity value:1.0f];
    dull = [[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticSharpness value:0.0f];   /* the heavy motor's */
    ev = [[CHHapticEvent alloc] initWithEventType:CHHapticEventTypeHapticContinuous
                                       parameters:@[ strength, dull ]
                                     relativeTime:0
                                         duration:p->c ? GCHapticDurationInfinite : 30];     /* (an iPhone's longest) */
    pat = [[CHHapticPattern alloc] initWithEvents:@[ ev ] parameters:@[] error:&err];
    p->motor = pat ? KEEP([p->engine createPlayerWithPattern:pat error:&err]) : nil;
    DROP(pat);
    DROP(ev);
    DROP(strength);
    DROP(dull);
    if (!p->motor)
        motor_drop(p);
    return p->motor != nil;
}

int host_pad_rumble(int i, int on)
{
    Pad *p;
    int r = 0;
    if (i < 0 || i >= HOST_PADS)
        return 0;
    p = &s_pad[i];
    @autoreleasepool {
        host_mutex_lock(s_pads_lock);
        if (motor_there(p)) {
            r = 1;
            if (on && !p->runs) {
                /* (an engine the system has stopped meanwhile is made anew) */
                r = motor_make(p) && [p->motor startAtTime:CHHapticTimeImmediate error:nil];
                if (!r) {
                    motor_drop(p);
                    r = motor_make(p) && [p->motor startAtTime:CHHapticTimeImmediate error:nil];
                }
                p->runs = r;
            } else if (!on && p->runs) {
                if (![p->motor stopAtTime:CHHapticTimeImmediate error:nil])
                    motor_drop(p);
                p->runs = 0;
            }
        }
        host_mutex_unlock(s_pads_lock);
    }
    return r;
}
