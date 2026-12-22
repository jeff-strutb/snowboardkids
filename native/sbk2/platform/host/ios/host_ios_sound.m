/* host_ios_sound.m: the iOS host's sound: an output unit that pulls the platform's mixer,
 * within the audio session the system lends the program.
 *
 * The session is taken away for a call, an alarm or Siri, and while the program is in the
 * background; the unit is lost when the system's own sound service starts anew. The game
 * is not told: whenever the sound is not heard although it should be, host_ios_sound_step
 * tries to have it back, and until then takes what the game plays and throws it away, for it
 * would else pile up and be heard late.
 *
 * All of this is on the main thread, but for the unit's callback. */
#import <AVFAudio/AVFAudio.h>
#import <AudioToolbox/AudioToolbox.h>

#include "host.h"
#include "host_ios.h"

#define RETRY_NS 1000000000ull          /* between two tries for the session */
#define FRAMES_MOST 4096                /* what the system may ask for at once (with the screen off) */

static host_audio_fn s_afn;             /* NULL: no sound is open */
static void *s_auser;
static int s_rate;
static AudioComponentInstance s_unit;
static int s_plays;                     /* the unit runs */
static int s_shown = 1;                 /* the program is on the screen */
static int s_taken;                     /* the session is another's until we are told */
static uint64_t s_next_try;
static uint64_t s_thrown;               /* up to when what was not heard has been thrown away */
static NSMutableArray *s_watch;

static OSStatus render(void *ref, AudioUnitRenderActionFlags *flags, const AudioTimeStamp *ts,
                       UInt32 bus, UInt32 frames, AudioBufferList *io)
{
    (void)ref; (void)flags; (void)ts; (void)bus;
    s_afn((float *)io->mBuffers[0].mData, (int)frames, s_auser);
    return noErr;
}

static void unit_drop(void)
{
    if (s_unit) {
        AudioOutputUnitStop(s_unit);
        AudioUnitUninitialize(s_unit);
        AudioComponentInstanceDispose(s_unit);
        s_unit = NULL;
    }
    s_plays = 0;
}

static int unit_make(void)
{
    AudioComponentDescription desc = { kAudioUnitType_Output, kAudioUnitSubType_RemoteIO,
                                       kAudioUnitManufacturer_Apple, 0, 0 };
    AudioStreamBasicDescription fmt;
    AURenderCallbackStruct cb = { render, NULL };
    AudioComponent comp;
    UInt32 most = FRAMES_MOST;
    if (s_unit)
        return 1;
    comp = AudioComponentFindNext(NULL, &desc);
    if (!comp || AudioComponentInstanceNew(comp, &s_unit) != noErr) {
        s_unit = NULL;
        return 0;
    }
    memset(&fmt, 0, sizeof fmt);
    fmt.mSampleRate = s_rate;           /* (the unit makes the device's of it, also when that changes) */
    fmt.mFormatID = kAudioFormatLinearPCM;
    fmt.mFormatFlags = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked;
    fmt.mFramesPerPacket = 1;
    fmt.mChannelsPerFrame = 2;
    fmt.mBitsPerChannel = 32;
    fmt.mBytesPerFrame = 8;
    fmt.mBytesPerPacket = 8;
    if (AudioUnitSetProperty(s_unit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0,
                             &fmt, sizeof fmt) != noErr ||
        AudioUnitSetProperty(s_unit, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0,
                             &cb, sizeof cb) != noErr ||
        AudioUnitSetProperty(s_unit, kAudioUnitProperty_MaximumFramesPerSlice, kAudioUnitScope_Global, 0,
                             &most, sizeof most) != noErr ||
        AudioUnitInitialize(s_unit) != noErr) {
        unit_drop();
        return 0;
    }
    return 1;
}

static int sound_start(void)
{
    AVAudioSession *a = [AVAudioSession sharedInstance];
    NSError *err = nil;
    if (s_plays)
        return 1;
    if (![a setCategory:AVAudioSessionCategoryPlayback error:&err])
        NSLog(@"sound: %@", err);
    [a setPreferredSampleRate:s_rate error:nil];        /* (wishes: the device has its own) */
    [a setPreferredIOBufferDuration:0.01 error:nil];
    if (![a setActive:YES error:&err]) {
        NSLog(@"sound: %@", err);
        return 0;
    }
    if (!unit_make())
        return 0;
    if (AudioOutputUnitStart(s_unit) != noErr) {
        unit_drop();
        return 0;
    }
    s_plays = 1;
    return 1;
}

static void sound_stop(void)
{
    if (s_unit)
        AudioOutputUnitStop(s_unit);
    s_plays = 0;
    s_thrown = host_ticks_ns();
}

/* the sound is to be had again: at once */
static void try_now(void)
{
    s_taken = 0;
    s_next_try = 0;
}

/* ---- what the system tells of the session --------------------------------------------- */
static void watch(NSString *what, void (^fn)(NSNotification *))
{
    [s_watch addObject:[[NSNotificationCenter defaultCenter] addObserverForName:what object:nil
                                                                          queue:[NSOperationQueue mainQueue]
                                                                     usingBlock:fn]];
}

static void watches(void)
{
    if (s_watch)
        return;
    s_watch = [NSMutableArray array];
    watch(AVAudioSessionInterruptionNotification, ^(NSNotification *n) {
        if ([n.userInfo[AVAudioSessionInterruptionTypeKey] unsignedIntegerValue] == AVAudioSessionInterruptionTypeBegan) {
            sound_stop();
            s_taken = 1;
        } else {
            try_now();
        }
    });
    /* headphones pulled, a loudspeaker found: the unit goes over to it, as a rule */
    watch(AVAudioSessionRouteChangeNotification, ^(NSNotification *n) {
        UInt32 runs = 0, size = sizeof runs;
        (void)n;
        if (s_plays && (AudioUnitGetProperty(s_unit, kAudioOutputUnitProperty_IsRunning, kAudioUnitScope_Global, 0,
                                             &runs, &size) != noErr || !runs)) {
            unit_drop();
            s_thrown = host_ticks_ns();
            try_now();
        }
    });
    watch(AVAudioSessionMediaServicesWereLostNotification, ^(NSNotification *n) {
        (void)n;
        unit_drop();
        s_thrown = host_ticks_ns();
        s_taken = 1;
    });
    watch(AVAudioSessionMediaServicesWereResetNotification, ^(NSNotification *n) {
        (void)n;
        unit_drop();                    /* (nothing made before is good any more) */
        s_thrown = host_ticks_ns();
        try_now();
    });
}

/* ---- what the rest of the host asks for ------------------------------------------------ */
void host_ios_sound_shown(int shown)
{
    @autoreleasepool {
        s_shown = shown;
        if (shown) {
            try_now();                  /* (the end of a call is not always told) */
        } else if (s_plays) {
            sound_stop();
            [[AVAudioSession sharedInstance] setActive:NO withOptions:AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation
                                                 error:nil];
        }
    }
}

void host_ios_sound_step(void)
{
    static float away[1024];
    uint64_t now, n;
    if (!s_afn || s_plays || !s_shown)
        return;
    now = host_ticks_ns();
    if (!s_taken && now >= s_next_try) {
        s_next_try = now + RETRY_NS;
        @autoreleasepool {
            if (sound_start())
                return;
        }
    }
    n = (now - s_thrown) * (uint64_t)s_rate / 1000000000ull;
    if (n > (uint64_t)s_rate)           /* (the program stood still meanwhile) */
        n = (uint64_t)s_rate;
    if (n < 256)
        return;
    s_thrown = now;
    while (n) {
        int part = n > 512 ? 512 : (int)n;
        s_afn(away, part, s_auser);
        n -= (uint64_t)part;
    }
}

int host_audio_open(int rate, host_audio_fn fn, void *user)
{
    if (s_afn)
        return 1;
    @autoreleasepool {
        s_rate = rate;
        s_auser = user;
        s_afn = fn;
        s_thrown = host_ticks_ns();
        watches();
        if (!sound_start())             /* (it may be another's just now: it is tried again) */
            s_next_try = host_ticks_ns() + RETRY_NS;
    }
    return 1;
}

void host_audio_close(void)
{
    @autoreleasepool {
        for (id w in s_watch)
            [[NSNotificationCenter defaultCenter] removeObserver:w];
        s_watch = nil;
        unit_drop();
        s_afn = NULL;
    }
}
