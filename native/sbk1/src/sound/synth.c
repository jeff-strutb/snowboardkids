/* The synthesizer: 24 voices, each a wave played at a speed, with a volume that
 * glides, a place from left to right and a share that goes to the reverb. It does
 * what Nintendo's synthesizer library and its program for the signal processor did,
 * step for step, in floating point: the library's arithmetic for the volumes, the
 * processor's four sample filter for the pitch, and the reverb called big room.
 *
 * Sound is made in stretches: the music player moves on (MusicUpdate), then what
 * sounds until its next update is made, a block of up to 160 samples at a time. What
 * the player tells a voice therefore holds from the start of a stretch. Samples count
 * as the console's do, 32768 for full, until they are handed out. */
#include <math.h>
#include "sound.h"

#define VOICES CHANNELS
#define BLOCK 160               /* samples made at once; the reverb reads its line by blocks */
#define STEP 16                 /* a stretch is a whole number of these */
#define STRETCH_MOST 1024
#define MICROSECONDS 1000000
#define PANS 128
#define UNITY 32768.0f
#define FASTEST 1.99996         /* a wave is played no faster than this */
#define TAPS 4                  /* samples the filter takes for one */
#define GLIDE 8                 /* samples a volume goes in a straight line */
#define LN2 0.693147180559945309417
#define HALF_POWER 0.70710678f  /* one over the root of two */
#define SILENT 1e-6f            /* a sample this small is none */

/* A volume on its way: it nears the target by the same factor in every 8 samples. */
typedef struct Glide {
    f32 value;
    f32 target;
    f32 next;                   /* what it is to be after these 8 samples */
    f32 rate;
    f32 step;
} Glide;

typedef struct SynthVoice {
    const Wave *wave;
    s32 position;               /* the next sample of it to take */
    s32 loops_left;             /* -1: for ever */
    s32 speed;                  /* in 32768ths of a sample */
    s32 fraction;               /* in 65536ths, how far past the second of the last four */
    f32 last[TAPS];             /* the samples taken last */
    s32 playing;
    s32 changed;                /* the glides are to be set again */
    s32 pan;                    /* 0 to 127 */
    s32 volume;                 /* the square of what was asked for */
    s32 left;                   /* the volumes a glide starts from */
    s32 right;
    f32 left_rate;
    f32 right_rate;
    s32 glide_time;             /* samples since the volume was set */
    s32 glide_length;           /* samples it takes */
    f32 dry;                    /* the share that is heard as it is */
    f32 wet;                    /* the share that goes to the reverb */
    Glide glide[2];
} SynthVoice;

/* what the voices add up to: left and right, as they are and for the reverb */
typedef struct Mix {
    f32 dry[2][BLOCK];
    f32 wet[2][BLOCK];
} Mix;

static const SynthTables *tables;       /* NULL until the player starts */
static SynthVoice synth_voices[VOICES];
static f32 reverb_line[REVERB_ROOM];
static s32 reverb_at;                   /* where in the line the next sample goes */
static f32 reverb_low_pass[REVERB_SECTIONS]; /* each filter's last sample */
static f32 stretch[STRETCH_MOST][2];    /* the sound made last */
static s32 stretch_count;
static s32 stretch_used;                /* how much of it was handed out */
static s32 update_offset;               /* samples from the stretch's start to when the update was due */

/*
 * WHAT IT DOES: Empties the synthesizer for a new start.
 * HOW: Every voice is still, at its wave's own speed; the reverb's line is silent.
 * Entry: the bank, for the tables in it. Exit: nothing.
 */
void SynthSetUp(const struct WaveBankFile *bank) {
    s32 i;

    memset(synth_voices, 0, sizeof(synth_voices));
    for (i = 0; i < VOICES; i++) {
        synth_voices[i].speed = 32768;
        synth_voices[i].changed = 1;
        synth_voices[i].volume = 1;
        synth_voices[i].left = 1;
        synth_voices[i].right = 1;
        synth_voices[i].left_rate = 1.0f;
        synth_voices[i].right_rate = 1.0f;
    }
    memset(reverb_line, 0, sizeof(reverb_line));
    memset(reverb_low_pass, 0, sizeof(reverb_low_pass));
    reverb_at = 0;
    stretch_count = 0;
    stretch_used = 0;
    update_offset = 0;
    tables = &bank->tables;
}

/*
 * WHAT IT DOES: Turns a time into samples.
 * HOW: To the nearest one.
 * Entry: microseconds. Exit: samples.
 */
static s32 SamplesIn(s32 time) {
    return (s32)(((s64)time * SOUND_RATE + MICROSECONDS / 2) / MICROSECONDS);
}

/*
 * WHAT IT DOES: The volume a voice has on one side when it has got where it goes.
 * Entry: the voice; its pan for the left side, 127 less that for the right. Exit:
 *   the volume, 0 to 0x7FFF.
 */
static s32 SideVolume(const SynthVoice *v, s32 pan) {
    return v->volume * tables->equal_power[pan] >> 15;
}

/*
 * WHAT IT DOES: The factor by which a volume must change in every 8 samples to get
 *   from one value to another in time.
 * HOW: By the logarithm of the two values' ratio, which is taken from a table of
 *   eight steps, so a glide may end a little before its time or a few percent off;
 *   the next change puts that right. The factor is cut to 65536ths.
 * Entry: from, to, the samples it takes. Exit: the factor.
 */
static f32 GlideRate(s32 from, s32 to, s32 count) {
    f64 part;
    f64 log;
    f64 rate;
    s32 exponent;
    s32 whole;

    if (count == 0) {
        return to >= from ? 32768.0f : 0.0f; /* at once */
    }
    if (to < 1) {
        to = 1;
    }
    if (from <= 0) {
        from = 1;
    }
    part = frexp((f64)to / (f64)from, &exponent);
    log = (tables->log2_steps[(s32)(part * 16.0) - 8] + (f64)exponent) * LN2;
    rate = exp(log * GLIDE / (f64)count);
    if (rate >= 32767.0) {
        return 32767.0f;
    }
    whole = (s32)rate;
    return (f32)((f64)whole + (f64)(s32)((rate - (f64)whole) * 65535.0) / 65536.0);
}

/*
 * WHAT IT DOES: Where a glide has got to.
 * Entry: what it started from, the samples since, its rate. Exit: the volume.
 */
static s32 GlideVolume(s32 from, s32 count, f32 rate) {
    f64 volume;

    count /= GLIDE;
    if (count == 0) {
        return from;
    }
    volume = (f64)from * pow((f64)rate, (f64)count);
    return volume < 32767.0 ? (s32)volume : 32767;
}

/*
 * WHAT IT DOES: Notes where a voice's volumes are, before something about them is
 *   changed.
 * HOW: Where the glide leads when its time is over, else how far it has come. A
 *   volume of 0 counts as 1, for a factor could not raise it.
 * Entry: the voice. Exit: nothing.
 */
static void VoiceSettle(SynthVoice *v) {
    if (v->glide_time >= v->glide_length) {
        v->left = SideVolume(v, v->pan);
        v->right = SideVolume(v, PANS - 1 - v->pan);
        v->glide_time = v->glide_length;
    } else {
        v->left = GlideVolume(v->left, v->glide_time, v->left_rate);
        v->right = GlideVolume(v->right, v->glide_time, v->right_rate);
    }
    if (v->left == 0) {
        v->left = 1;
    }
    if (v->right == 0) {
        v->right = 1;
    }
    v->changed = 1;
}

/*
 * WHAT IT DOES: Starts a voice on a wave from its beginning.
 * Entry: the voice's number, the wave. Exit: nothing.
 */
void SynthStartVoice(s32 number, const struct Wave *wave) {
    SynthVoice *v = &synth_voices[number];

    v->wave = wave;
    v->position = 0;
    v->loops_left = wave->loop_count;
    v->playing = 1;
}

/*
 * WHAT IT DOES: Silences a voice at once.
 * HOW: Its volume is as good as none from then on, so that the next note rises from
 *   there. Speed, pan and reverb stay.
 * Entry: the voice's number. Exit: nothing.
 */
void SynthStopVoice(s32 number) {
    SynthVoice *v = &synth_voices[number];

    v->playing = 0;
    v->changed = 1;
    v->volume = 1;
    v->position = 0;
    v->fraction = 0;
    memset(v->last, 0, sizeof(v->last));
}

/*
 * WHAT IT DOES: Sets a voice's volume.
 * HOW: What is asked for is squared, which sounds more even.
 * Entry: the voice's number; the volume, 0 to 0x7FFF; how many microseconds it takes
 *   to get there. Exit: nothing.
 */
void SynthSetVolume(s32 number, s32 volume, s32 time) {
    SynthVoice *v = &synth_voices[number];

    VoiceSettle(v);
    v->glide_time = 0;
    v->volume = volume * volume >> 15;
    v->glide_length = SamplesIn(time) & ~(STEP - 1);
}

/*
 * WHAT IT DOES: Sets where a voice is heard.
 * HOW: The two sides glide there in the time the last volume took.
 * Entry: the voice's number; the place, 0 left to 127 right. Exit: nothing.
 */
void SynthSetPan(s32 number, s32 pan) {
    SynthVoice *v = &synth_voices[number];

    VoiceSettle(v);
    v->pan = pan & (PANS - 1);
}

/*
 * WHAT IT DOES: Sets how much of a voice goes to the reverb.
 * Entry: the voice's number; the share, 0 none to 127 all. Exit: nothing.
 */
void SynthSetReverb(s32 number, s32 share) {
    SynthVoice *v = &synth_voices[number];

    VoiceSettle(v);
    share &= PANS - 1;
    v->dry = tables->equal_power[share] / UNITY;
    v->wet = tables->equal_power[PANS - 1 - share] / UNITY;
}

/*
 * WHAT IT DOES: Sets how fast a voice plays its wave.
 * HOW: In 32768ths, and just less than twice as fast at most.
 * Entry: the voice's number; the speed, 1 the wave's own. Exit: nothing.
 */
void SynthSetPitch(s32 number, f32 speed) {
    if (speed > FASTEST) {
        speed = (f32)FASTEST;
    }
    if (!(speed > 0.0f)) {
        speed = 0.0f;
    }
    synth_voices[number].speed = (s32)(speed * UNITY);
}

/*
 * WHAT IT DOES: Takes the next samples of a voice's wave.
 * HOW: Goes back at a loop's end as often as it should. Past the wave's end there
 *   is silence; the voice goes on until it is stopped.
 * Entry: the voice; where to put them; how many. Exit: nothing.
 */
static void VoiceTakeSamples(SynthVoice *v, f32 *out, s32 count) {
    const Wave *wave = v->wave;
    s32 looped;
    s32 run;
    s32 i;

    while (count > 0) {
        looped = v->loops_left != 0;
        run = (looped ? wave->loop_end : wave->length) - v->position;
        if (run <= 0) {
            if (looped) {
                v->position = wave->loop_start;
                if (v->loops_left > 0) {
                    v->loops_left--;
                }
                continue;
            }
            memset(out, 0, count * sizeof(*out));
            return;
        }
        if (run > count) {
            run = count;
        }
        for (i = 0; i < run; i++) {
            out[i] = wave->samples[v->position + i];
        }
        v->position += run;
        out += run;
        count -= run;
    }
}

/*
 * WHAT IT DOES: Makes a voice's next samples at its speed.
 * HOW: Each is made of four of the wave's, whose shares come from a table of 64
 *   places between two of them.
 * Entry: the voice; where to put them; how many. Exit: nothing.
 */
static void VoiceResample(SynthVoice *v, f32 *out, s32 count) {
    f32 in[TAPS + 2 * BLOCK + 1];
    const f32 *filter;
    const f32 *from;
    s32 taken;
    s32 at;
    s32 i;

    taken = (v->fraction + 2 * v->speed * count) >> 16;
    memcpy(in, v->last, sizeof(v->last));
    VoiceTakeSamples(v, in + TAPS, taken);
    at = v->fraction;
    for (i = 0; i < count; i++) {
        from = &in[at >> 16];
        filter = tables->filter[(at & 0xFFFF) >> 10];
        out[i] = from[0] * filter[0] + from[1] * filter[1] + from[2] * filter[2] + from[3] * filter[3];
        at += 2 * v->speed;
    }
    v->fraction = at & 0xFFFF;
    memcpy(v->last, in + taken, sizeof(v->last));
}

/*
 * WHAT IT DOES: Sets one side's glide going.
 * Entry: the glide; the volume it starts from, the one it goes to, its rate. Exit:
 *   nothing.
 */
static void GlideStart(Glide *g, s32 from, s32 to, f32 rate) {
    g->value = from;
    g->target = to;
    g->next = from;
    g->rate = rate;
    g->step = 0.0f;
}

/*
 * WHAT IT DOES: Works out a glide's way through the next 8 samples.
 * Entry: the glide. Exit: nothing.
 */
static void GlideAim(Glide *g) {
    if (g->value == g->target) {
        g->step = 0.0f;
        return;
    }
    if (g->target == 0.0f && g->value < 1.0f) {
        g->value = 0.0f;        /* below 1 the console had nothing left */
        g->step = 0.0f;
        return;
    }
    g->next *= g->rate;
    g->step = (g->next - g->value) / GLIDE;
}

/*
 * WHAT IT DOES: Moves a glide on by one sample.
 * HOW: It stops at its target.
 * Entry: the glide. Exit: the volume, 1 for full.
 */
static f32 GlideStep(Glide *g) {
    if (g->step != 0.0f) {
        g->value += g->step;
        if (g->step < 0.0f ? g->value <= g->target : g->value >= g->target) {
            g->value = g->target;
            g->step = 0.0f;
        }
    }
    return g->value / UNITY;
}

/*
 * WHAT IT DOES: Adds a voice's next block to the mix.
 * Entry: the voice, the mix, how many samples. Exit: nothing.
 */
static void VoiceMix(SynthVoice *v, Mix *mix, s32 count) {
    f32 samples[BLOCK];
    f32 volume;
    s32 to;
    s32 side;
    s32 i;

    if (!v->playing) {
        return;
    }
    VoiceResample(v, samples, count);
    if (v->changed) {
        v->changed = 0;
        to = SideVolume(v, v->pan);
        v->left_rate = GlideRate(v->left, to, v->glide_length);
        GlideStart(&v->glide[0], v->left, to, v->left_rate);
        to = SideVolume(v, PANS - 1 - v->pan);
        v->right_rate = GlideRate(v->right, to, v->glide_length);
        GlideStart(&v->glide[1], v->right, to, v->right_rate);
    }
    for (side = 0; side < 2; side++) {
        for (i = 0; i < count; i++) {
            if (i % GLIDE == 0) {
                GlideAim(&v->glide[side]);
            }
            volume = GlideStep(&v->glide[side]) * samples[i];
            mix->dry[side][i] += volume * v->dry;
            mix->wet[side][i] += volume * v->wet;
        }
    }
    v->glide_time += count;
    if (v->glide_time > v->glide_length) {
        v->glide_time = v->glide_length;
    }
}

/*
 * WHAT IT DOES: Reads a block out of the reverb's line.
 * Entry: how many samples back it starts; where to; how many. Exit: nothing.
 */
static void ReverbLoad(s32 back, f32 *out, s32 count) {
    s32 at = reverb_at - back;
    s32 i;

    if (at < 0) {
        at += tables->reverb_length;
    }
    for (i = 0; i < count; i++) {
        out[i] = reverb_line[at];
        if (++at == tables->reverb_length) {
            at = 0;
        }
    }
}

/*
 * WHAT IT DOES: Writes a block into the reverb's line.
 * Entry: how many samples back it starts; the block; how many. Exit: nothing.
 */
static void ReverbSave(s32 back, const f32 *in, s32 count) {
    s32 at = reverb_at - back;
    s32 i;

    if (at < 0) {
        at += tables->reverb_length;
    }
    for (i = 0; i < count; i++) {
        reverb_line[at] = in[i] > -SILENT && in[i] < SILENT ? 0.0f : in[i];
        if (++at == tables->reverb_length) {
            at = 0;
        }
    }
}

/*
 * WHAT IT DOES: Makes the reverb of a block.
 * HOW: The two sides, added up, go into a line. Each section takes two blocks of it,
 *   a newer and an older one, adds to each a part of the other and puts them back;
 *   the older one is also what is heard. The sections follow one another within the
 *   block, so each finds what the ones before it left.
 * Entry: the mix; how many samples. Exit: nothing; the reverb is added to both sides.
 */
static void ReverbMix(Mix *mix, s32 count) {
    f32 newer[BLOCK];
    f32 older[BLOCK];
    f32 heard[BLOCK];
    const ReverbSection *section;
    f32 last;
    s32 n;
    s32 i;

    for (i = 0; i < count; i++) {
        newer[i] = (mix->wet[0][i] + mix->wet[1][i]) * HALF_POWER;
        heard[i] = 0.0f;
    }
    ReverbSave(0, newer, count);
    for (n = 0; n < tables->reverb_sections; n++) {
        section = &tables->reverb[n];
        ReverbLoad(section->input, newer, count);
        ReverbLoad(section->output, older, count);
        if (section->feed_forward != 0.0f) {
            for (i = 0; i < count; i++) {
                older[i] += newer[i] * section->feed_forward;
            }
        }
        if (section->feedback != 0.0f) {
            for (i = 0; i < count; i++) {
                newer[i] += older[i] * section->feedback;
            }
            ReverbSave(section->input, newer, count);
        }
        if (section->low_pass != 0.0f) {
            last = reverb_low_pass[n];
            for (i = 0; i < count; i++) {
                last = older[i] * (1.0f - section->low_pass) + last * section->low_pass;
                older[i] = last;
            }
            reverb_low_pass[n] = last > -SILENT && last < SILENT ? 0.0f : last;
        }
        ReverbSave(section->output, older, count);
        if (section->gain != 0.0f) {
            for (i = 0; i < count; i++) {
                heard[i] += older[i] * section->gain;
            }
        }
    }
    reverb_at = (reverb_at + count) % tables->reverb_length;
    for (i = 0; i < count; i++) {
        mix->dry[0][i] += heard[i];
        mix->dry[1][i] += heard[i];
    }
}

/*
 * WHAT IT DOES: Cuts a sample to what the console's output could hold.
 * Entry: the sample, 32768 for full. Exit: the sample, 1 for full.
 */
static f32 OutputSample(f32 sample) {
    if (sample > 32767.0f) {
        sample = 32767.0f;
    }
    if (sample < -32768.0f) {
        sample = -32768.0f;
    }
    return sample / UNITY;
}

/*
 * WHAT IT DOES: Moves the player on by one update and makes the sound until the next.
 * HOW: The updates are a whole number of samples apart, 367, but what they change
 *   takes hold at multiples of 16; so a stretch is 352 or 368 samples long and the
 *   updates keep their time. A stretch is made in blocks of 160 and what is left.
 * Entry: nothing. Exit: nothing; the sound in stretch.
 */
static void StretchMake(void) {
    Mix mix;
    s32 next;
    s32 count;
    s32 done;
    s32 i;

    next = update_offset + SamplesIn(MusicUpdate());
    stretch_count = next & ~(STEP - 1);
    if (stretch_count > STRETCH_MOST) {
        stretch_count = STRETCH_MOST;
    }
    update_offset = next - stretch_count;
    stretch_used = 0;
    for (done = 0; done < stretch_count; done += count) {
        count = stretch_count - done;
        if (count > BLOCK) {
            count = BLOCK;
        }
        memset(&mix, 0, sizeof(mix));
        for (i = 0; i < VOICES; i++) {
            VoiceMix(&synth_voices[i], &mix, count);
        }
        ReverbMix(&mix, count);
        for (i = 0; i < count; i++) {
            stretch[done + i][0] = OutputSample(mix.dry[0][i]);
            stretch[done + i][1] = OutputSample(mix.dry[1][i]);
        }
    }
}

/*
 * WHAT IT DOES: Makes the game's sound. The mixer calls it from its own thread.
 * HOW: Hands out what has been made, a stretch after the other. Before the player
 *   has started there is silence.
 * Entry: where to put the samples, left and right in turn, 1 for full; how many of
 *   both. Exit: nothing.
 */
void SoundMix(f32 *lr, s32 frames) {
    s32 count;

    MachineSoundLock();
    if (tables == NULL) {
        memset(lr, 0, frames * 2 * sizeof(*lr));
        frames = 0;
    }
    while (frames > 0) {
        if (stretch_used == stretch_count) {
            StretchMake();
        }
        count = stretch_count - stretch_used;
        if (count > frames) {
            count = frames;
        }
        memcpy(lr, stretch[stretch_used], count * sizeof(stretch[0]));
        stretch_used += count;
        lr += 2 * count;
        frames -= count;
    }
    MachineSoundUnlock();
}
