/* out.c: the mixer's output to the host.
 *
 * The mixer (mixer.c) hands over what it has made, stereo floats at the game's
 * own rate.  It goes into a ring the host's audio callback drains, resampled to
 * the device's rate.  The game never waits on this ring, so audio cannot
 * change what the game does.
 *
 * The resampling is band-limited, as the N64's own output was (its DAC and
 * the analog filter after it): each output sample is the ring's signal
 * between two of its samples, read through a 32-tap windowed sinc cut at
 * 0.45 of the game's rate.  Taking the nearest sample instead (the game's
 * 22 kHz onto 44 or 48 kHz) repeats samples two or three times unevenly, which
 * folds distortion back into the audible band, heard as a scratchy sound.
 *
 * The same sinc can cut lower (sbk_audio_lowpass, SBK_AUDIO_LOWPASS=Hz), as a
 * television's loudspeaker did: cut at 7 kHz it is flat to 6 kHz, -25 dB at
 * 8 kHz and -77 dB at 9 kHz. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "host.h"
#include "plat.h"
#include "../../src/sound/sound_data.h"

#define RING (1 << 16)              /* stereo frames */
#define LEAD_MS 60                  /* the host's cushion against the wall clock's jitter */
#define FADE 128                    /* frames the sound takes to fall silent and to come back when the
                                       game stands still, so that it does not click */
static float s_ring[RING][2];
static volatile uint32_t s_w, s_r;
static int s_rising;                /* frames of the fade that brings the sound back still to come */
static double s_pos, s_step = 1.0;
static int s_open, s_devrate = 48000;   /* what the device is opened at */
static host_mutex *s_m;

#define TAPS 32                     /* the sinc's taps: samples r - 15 .. r + 16 about position r + frac */
#define PHASES 256                  /* the fractions it is tabulated at */
static float s_sinc[PHASES + 1][TAPS];
static volatile int s_lowpass;      /* the cut asked for, Hz (0: 0.45 of the game's rate) */
static int s_sinc_hz = -1, s_sinc_rate;   /* what the table was made for */

void sbk_audio_lowpass(int hz) { s_lowpass = hz > 0 ? hz : 0; }

/* the table for the game's rate and the cut asked for (made again when either changes) */
static void sinc_init(int rate)
{
    const double pi = 3.14159265358979323846;
    double cut = 0.45;
    int p, j;
    if (s_lowpass == s_sinc_hz && rate == s_sinc_rate)
        return;
    s_sinc_hz = s_lowpass;
    s_sinc_rate = rate;
    if (s_lowpass > 0 && rate > 0 && (double)s_lowpass / rate < cut)
        cut = (double)s_lowpass / rate;
    for (p = 0; p <= PHASES; p++) {
        double sum = 0, h[TAPS];
        for (j = 0; j < TAPS; j++) {
            double d = (j - (TAPS / 2 - 1)) - (double)p / PHASES, x = 2 * cut * d;
            double w = 0.42 + 0.5 * cos(pi * d / (TAPS / 2)) + 0.08 * cos(2 * pi * d / (TAPS / 2));   /* Blackman */
            h[j] = 2 * cut * (x == 0 ? 1 : sin(pi * x) / (pi * x)) * w;
            sum += h[j];
        }
        for (j = 0; j < TAPS; j++)
            s_sinc[p][j] = (float)(h[j] / sum);                  /* unity gain at every phase */
    }
}

/* the device's clock is not the game's: over a long session the buffered
 * audio would creep.  Its average over a few seconds is held at what it
 * settled to once the game started, by playing up to 0.2% faster or slower
 * (inaudible), so the latency stays the N64's own plus LEAD_MS. */
static double s_avg = -1, s_target = -1, s_trim = 1.0;
static uint64_t s_played;

static void trim(void)
{
    double have = (double)(s_w - s_r), err;
    s_avg = s_avg < 0 ? have : s_avg + (have - s_avg) * 0.002;
    if (s_target < 0) {
        if (s_played > (uint64_t)s_devrate * 5)       /* settled: the game has been queueing for 5 s */
            s_target = s_avg;
        return;
    }
    err = (s_avg - s_target) / (s_target > 1 ? s_target : 1);
    s_trim = 1.0 + (err > 1 ? 1 : err < -1 ? -1 : err) * 0.002;
}

static void cb(float *lr, int frames, void *user)
{
    int i;
    (void)user;
    host_mutex_lock(s_m);
    if (s_w != 0) {                         /* nothing to go by before the game's first sound */
        s_played += (uint64_t)frames;
        sinc_init((int)(s_step * s_devrate + 0.5));
        trim();
    }
    for (i = 0; i < frames; i++) {
        uint32_t have = s_w - s_r;
        if (have < TAPS / 2 + 1) {          /* the sinc reaches 16 samples ahead */
            lr[2 * i] = lr[2 * i + 1] = 0.0f;
            continue;
        }
        {
            int ph = (int)(s_pos * PHASES + 0.5);
            const float *h = s_sinc[ph > PHASES ? PHASES : ph];
            uint32_t k = s_r - (TAPS / 2 - 1);
            float l = 0, r = 0, left = (float)(have - TAPS / 2) / FADE;
            int j;
            for (j = 0; j < TAPS; j++, k++) {
                l += h[j] * s_ring[k & (RING - 1)][0];
                r += h[j] * s_ring[k & (RING - 1)][1];
            }
            if (left > 1.0f)                /* else the ring runs dry: the game stands still */
                left = 1.0f;
            lr[2 * i] = l * left;
            lr[2 * i + 1] = r * left;
        }
        s_pos += s_step * s_trim;
        while (s_pos >= 1.0 && s_w != s_r) {
            s_pos -= 1.0;
            s_r++;
        }
    }
    host_mutex_unlock(s_m);
}

void sbk_audio_init(void)
{
    s_m = host_mutex_new();
    if (getenv("SBK_AUDIO_LOWPASS"))
        sbk_audio_lowpass(atoi(getenv("SBK_AUDIO_LOWPASS")));
    sinc_init(SOUND_RATE);
    if (sbk_config.headless || getenv("SBK_NOSOUND"))
        return;
    s_open = host_audio_open(s_devrate, cb, NULL) != 0;
}

/* how much the host has yet to play, in milliseconds (SBK_STATS) */
int sbk_audio_buffered_ms(void)
{
    return s_open ? (int)((uint64_t)(s_w - s_r) * 1000 / (uint32_t)(s_devrate * (s_step > 0 ? s_step : 1))) : -1;
}

/* SBK_WAVDUMP=FILE@F0: what the game plays from retrace F0 on, raw 16-bit stereo
 * (little-endian) at its rate, for tools */
static void wav_dump(const float *lr, int frames)
{
    static FILE *f;
    static int init;
    static unsigned from;
    int i;
    if (!init) {
        char path[512];
        init = 1;
        if (getenv("SBK_WAVDUMP") && sscanf(getenv("SBK_WAVDUMP"), "%511[^@]@%u", path, &from) == 2)
            f = fopen(path, "wb");
    }
    if (!f || sbk_frame() < from)
        return;
    for (i = 0; i < 2 * frames; i++) {
        float s = lr[i] * 32768.0f;
        int v = s > 32767.0f ? 32767 : s > -32768.0f ? (int)s : -32768;
        unsigned char b[2] = {(unsigned char)(v & 0xFF), (unsigned char)(v >> 8 & 0xFF)};
        fwrite(b, 1, 2, f);
    }
}

void sbk_audio_buffer(const float *lr, int frames, int rate)
{
    int i;
    wav_dump(lr, frames);
    if (!s_open || rate <= 0)
        return;
    host_mutex_lock(s_m);
    s_step = (double)rate / s_devrate;
    if (s_w - s_r < TAPS) {             /* starting, or the game was paused: lead with silence */
        uint32_t lead = (uint32_t)rate * LEAD_MS / 1000, k;
        for (k = s_r - TAPS / 2; k != s_w; k++)     /* (what was left of the last sound is gone) */
            s_ring[k & (RING - 1)][0] = s_ring[k & (RING - 1)][1] = 0.0f;
        for (i = 0; i < (int)lead; i++, s_w++)
            s_ring[s_w & (RING - 1)][0] = s_ring[s_w & (RING - 1)][1] = 0.0f;
        s_rising = FADE;
    }
    for (i = 0; i < frames; i++) {
        float up = s_rising > 0 ? 1.0f - (float)s_rising-- / FADE : 1.0f;
        uint32_t k;
        if (s_w - s_r >= RING - TAPS)    /* (the sinc reads 15 samples behind the read point) */
            break;
        k = s_w & (RING - 1);
        s_ring[k][0] = lr[2 * i] * up;
        s_ring[k][1] = lr[2 * i + 1] * up;
        s_w++;
    }
    host_mutex_unlock(s_m);
}
