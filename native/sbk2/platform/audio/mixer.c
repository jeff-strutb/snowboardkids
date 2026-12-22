/* mixer.c: the mixer's thread, between the game's synthesizer and the output.
 *
 * The game makes its sound when it is asked to (SoundMix, src/sound/synthesizer.c), at a
 * rate of its own (SOUND_RATE), and moves its music on by that count of samples. This
 * thread asks, every few milliseconds, for as much as the clock says has passed, and
 * hands it to the output (out.c). The clock stands still while the window is in the
 * background, and the music with it. */
#include <stdint.h>
#include "host.h"
#include "plat.h"
#include "sbk2.h"
#include "../../src/sound/sound_data.h"

#define TICK_US   5000              /* how often it wakes */
#define MIX_CHUNK 256               /* frames asked for at a time: the game waits no longer than
                                       these take when it wants the sound's state itself */
#define MIX_MAX   8192              /* the most made at one waking: a stall is not caught up */

/* Without a window the time is not the host's, and the sound is made as the console made
 * it: at each retrace a piece for its output, as long as what that still has to play
 * leaves room for (src/sbk2/sound/audio_thread.c, SoundPieceMake). The music then moves on
 * at the same retraces as there, and a song ends in the same frame. */
#define DAC_RATE 22047              /* the console's nearest to 22050 */
#define PIECE 368                   /* a retrace's samples, to a whole 16 */
#define PIECE_LEAST (PIECE - 16)
#define PIECE_MORE 256

static int console_piece(uint32_t retrace)
{
    static int64_t queued, next, began; /* samples handed over; where the piece after the one that plays
                                           begins; the sample that was played at retrace 0, by the rate */
    static int last;
    int64_t played = began + (int64_t)retrace * DAC_RATE / 60;
    int count;
    if (played > queued) {              /* it ran dry */
        began += queued - played;
        played = queued;
    }
    if (last) {
        if (played >= next)
            next = played == queued ? queued + last : queued;
        queued += last;
    }
    count = (PIECE - (int)((played < next ? next : queued) - played) + PIECE_MORE) & ~15;
    return last = count < PIECE_LEAST ? PIECE_LEAST : count;
}

static void headless_main(void)
{
    static float lr[2 * MIX_CHUNK];
    uint32_t made = 0;
    sbk_audio_tick(1000000 / 60);
    for (;;) {
        while (made < sbk_frame()) {
            int left = console_piece(++made);
            while (left > 0) {
                int n = left < MIX_CHUNK ? left : MIX_CHUNK;
                SoundMix(lr, n);
                sbk_audio_buffer(lr, n, SOUND_RATE);
                left -= n;
            }
        }
        sbk_audio_wait();
    }
}

static void mixer_main(void *arg)
{
    static float lr[2 * MIX_CHUNK];
    uint64_t last = sbk_count(), owed = 0;  /* owed: ticks * SOUND_RATE not yet made a whole frame */
    (void)arg;
    if (sbk_config.headless)
        headless_main();
    sbk_audio_tick(TICK_US);
    for (;;) {
        uint64_t now, frames;
        sbk_audio_wait();
        now = sbk_count();
        if (now <= last)
            continue;
        owed += (now - last) * SOUND_RATE;
        last = now;
        frames = owed / SBK_TICKS_HZ;
        owed %= SBK_TICKS_HZ;
        if (frames > MIX_MAX)
            frames = MIX_MAX;
        while (frames > 0) {
            int n = frames < MIX_CHUNK ? (int)frames : MIX_CHUNK;
            SoundMix(lr, n);
            sbk_audio_buffer(lr, n, SOUND_RATE);
            frames -= (uint64_t)n;
        }
    }
}

/* the game's sound is set up (SoundSceneSetUp): the thread sets out, once */
void MachineSoundStart(void)
{
    static int started;
    if (started)
        return;
    started = 1;
    sbk_audio_start(mixer_main);
}
