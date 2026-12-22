/* host_ios_pads.m: the iOS host's game controllers, as the Mac's host has them, and the
 * motor in the phone itself. */
#import <Foundation/Foundation.h>
#import <CoreHaptics/CoreHaptics.h>
#import <GameController/GameController.h>

#include "host.h"
#include "host_ios.h"

static host_mutex *s_pads_lock;

/* ---- the motor --------------------------------------------------------------------- */
#define MOTOR_LOOP 30                   /* seconds, the longest event a pattern may have */
typedef struct Motor {
    CHHapticEngine *engine;             /* made when it first runs */
    id<CHHapticAdvancedPatternPlayer> player;   /* one event at full strength, over and over */
    int runs;
} Motor;

static void motor_drop(Motor *m)
{
    if (m->player && m->runs)
        [m->player stopAtTime:CHHapticTimeImmediate error:nil];
    if (m->engine)
        [m->engine stopWithCompletionHandler:nil];
    m->player = nil;
    m->engine = nil;
    m->runs = 0;
}

/* made ready to run, with the engine given (nil: there is none) */
static int motor_make(Motor *m, CHHapticEngine *engine)
{
    NSError *err = nil;
    CHHapticEventParameter *strength, *sharpness;
    CHHapticEvent *ev;
    CHHapticPattern *pat;
    if (!engine || ![engine startAndReturnError:&err])
        return 0;
    m->engine = engine;
    strength = [[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticIntensity value:1.0f];
    /* (not sharp at all: the heavy motor, as the Rumble Pak's one was) */
    sharpness = [[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticSharpness value:0.0f];
    ev = [[CHHapticEvent alloc] initWithEventType:CHHapticEventTypeHapticContinuous
                                       parameters:@[ strength, sharpness ]
                                     relativeTime:0
                                         duration:MOTOR_LOOP];
    pat = [[CHHapticPattern alloc] initWithEvents:@[ ev ] parameters:@[] error:&err];
    m->player = pat ? [engine createAdvancedPlayerWithPattern:pat error:&err] : nil;
    if (!m->player) {
        motor_drop(m);
        return 0;
    }
    m->player.loopEnabled = YES;
    m->player.loopEnd = MOTOR_LOOP;
    return 1;
}

/* on or off. An engine the system has stopped meanwhile is made anew, by the block */
static int motor_set(Motor *m, int on, CHHapticEngine *(^engine)(void))
{
    int r = 1;
    if (on && !m->runs) {
        r = (m->player || motor_make(m, engine())) && [m->player startAtTime:CHHapticTimeImmediate error:nil];
        if (!r) {
            motor_drop(m);
            r = motor_make(m, engine()) && [m->player startAtTime:CHHapticTimeImmediate error:nil];
        }
        m->runs = r;
    } else if (!on && m->runs) {
        if (![m->player stopAtTime:CHHapticTimeImmediate error:nil])
            motor_drop(m);
        m->runs = 0;
    }
    return r;
}

/* ---- game controllers ------------------------------------------------------------- */
/* Any controller iOS knows (Xbox, PlayStation, Switch Pro, those that hold the phone) through
 * GameController.framework, four at most, each in its place in s_pad until it is gone.
 * The list is looked at again at every read. */
typedef struct Pad {
    GCController *c;
    Motor motor;
} Pad;
static Pad s_pad[HOST_PADS];

static void pad_drop(Pad *p)
{
    motor_drop(&p->motor);
    p->c = nil;
}

/* under the lock: the places brought up to date with the controllers there are */
static void pads_look(void)
{
    NSArray<GCController *> *all = GCController.controllers;
    int i;
    for (i = 0; i < HOST_PADS; i++)
        if (s_pad[i].c && (![all containsObject:s_pad[i].c] || !s_pad[i].c.extendedGamepad))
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
        s_pad[i].c = c;
        c.playerIndex = (GCControllerPlayerIndex)i;     /* its light */
        /* (the system would wait for its own gestures on these before it tells of a press) */
        c.extendedGamepad.buttonMenu.preferredSystemGestureState = GCSystemGestureStateDisabled;
        c.extendedGamepad.buttonOptions.preferredSystemGestureState = GCSystemGestureStateDisabled;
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

int host_pad_rumble(int i, int on)
{
    int r = 0;
    if (i < 0 || i >= HOST_PADS)
        return 0;
    @autoreleasepool {
        GCDeviceHaptics *h;
        host_mutex_lock(s_pads_lock);
        h = s_pad[i].c.haptics;
        if (h)
            r = motor_set(&s_pad[i].motor, on, ^{ return [h createEngineWithLocality:GCHapticsLocalityDefault]; });
        host_mutex_unlock(s_pads_lock);
    }
    return r;
}

int host_pad_name(int i, char *name, int size)
{
    int r = 0;
    if (i < 0 || i >= HOST_PADS || size <= 0)
        return 0;
    @autoreleasepool {
        host_mutex_lock(s_pads_lock);
        pads_look();
        if (s_pad[i].c) {
            NSString *s = s_pad[i].c.vendorName;
            const char *u = s.length ? s.UTF8String : NULL;
            snprintf(name, (size_t)size, "%s", u ? u : "Controller");
            r = 1;
        }
        host_mutex_unlock(s_pads_lock);
    }
    return r;
}

/* ---- the phone's own motor ---------------------------------------------------------- */
/* Its engine takes a while to start, which the game must not wait for: a queue of its own
 * does what was asked for last. */
static Motor s_body;                    /* the queue's alone */
static _Atomic int s_body_on;
static dispatch_queue_t s_body_queue;
static int s_body_there;

static void body_set(void)
{
    dispatch_async(s_body_queue, ^{
        motor_set(&s_body, s_body_on, ^{
            CHHapticEngine *e = [[CHHapticEngine alloc] initAndReturnError:nil];
            e.playsHapticsOnly = YES;
            return e;
        });
    });
}

int host_body_rumble(int on)
{
    if (!s_body_there)
        return 0;                       /* (no iPad has one) */
    if (s_body_on != (on != 0)) {
        s_body_on = on != 0;
        body_set();
    }
    return 1;
}

void host_ios_body_rests(void)
{
    if (!s_body_there)
        return;
    s_body_on = 0;
    dispatch_sync(s_body_queue, ^{ motor_drop(&s_body); });
}

/* ---- from start to end ---------------------------------------------------------------- */
void host_ios_pads_open(void)
{
    s_pads_lock = host_mutex_new();
    s_body_queue = dispatch_queue_create("motor", DISPATCH_QUEUE_SERIAL);
    s_body_there = CHHapticEngine.capabilitiesForHardware.supportsHaptics;
}

void host_ios_pads_close(void)
{
    int i;
    @autoreleasepool {
        host_mutex_lock(s_pads_lock);
        for (i = 0; i < HOST_PADS; i++)
            pad_drop(&s_pad[i]);
        host_mutex_unlock(s_pads_lock);
        host_ios_body_rests();
    }
}
