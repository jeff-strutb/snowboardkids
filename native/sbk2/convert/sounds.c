/* sounds.c: the sound's files made native: the four banks of waves, unpacked, that of
 * the sound effects with the tables of the synthesizer that lie in the program's data;
 * and the songs.
 *
 * The waves are packed four bits to a sample (ADPCM): 9 bytes make a frame of 16
 * samples, each frame naming one of the wave's predictors, by which its samples are
 * foretold from the two before them. All in whole numbers, as the signal processor
 * did it.
 *
 * Every track, of the songs and of the sound effects, is walked once from its start to
 * its end: the player checks nothing while it plays. */
#include "convert.h"
#include "sbk2.h"
#include "../src/sound/sound_data.h"

/* where things lie in the program's data */
#define SOUND_EFFECTS 0x80092E28    /* where each effect's track is */
#define EFFECTS 312
#define EFFECTS_FIRST 0x800915D0    /* the tracks lie from here up to that table */
#define ECHO_COUNT 0x8009B2F0       /* the game's echoes, then where each lies */
#define EQUAL_POWER 0x8009BCC0      /* 128 halfwords */
#define LOG2_STEPS 0x8009ED90       /* 8 doubles */
#define SOUND_PROGRAM_DATA 0x8009D270
#define FILTER (SOUND_PROGRAM_DATA + 0xC0) /* 64 times 4 halfwords */

#define SONGS 33
#define FRAME_BYTES 9
#define FRAME 16
#define ORDER 2

/* a bank: 16 bytes of name, then its count and where its tables lie */
#define BANK_COUNT 0x20
#define BANK_NOTES 0x24             /* a byte a wave: the note it is */
#define BANK_DETUNES 0x28           /* four bytes a wave, the first counts */
#define BANK_WAVES 0x2C             /* where each wave's record lies */
#define MIDDLE_NOTE 0x30
/* a wave's record */
#define WAVE_DATA 0x00              /* in the waves' file */
#define WAVE_SIZE 0x04
#define WAVE_TYPE 0x08              /* 0: packed */
#define WAVE_LOOP 0x0C              /* 0: none */
#define WAVE_BOOK 0x10
/* a loop: its start, its end, its count, the 16 samples of the start's frame */
#define LOOP_STATE 0x0C
/* a book: the order, how many predictors, then for each two times 8 numbers */
#define BOOK_PREDICTORS 8

/* the bytes of a track */
#define COMMAND 0x80                /* from here on a command, below it a note */
#define COMMANDS 43
#define PAUSE 0x60
#define WIDE 0x80                   /* a number whose first byte has this takes another */
#define ENDLESS 0x7FFF
#define LOOPS 4                     /* how deep they may go */
#define LOOP_FOREVER 0xFF
#define ENVELOPE_BYTES 7
#define REVERB_MOST 0x7F
enum {
    TRACK_END = 0x80,
    TRACK_WAVE = 0x81,
    TRACK_FIXED_LENGTH = 0x8B,
    TRACK_OWN_LENGTH = 0x8C,
    TRACK_ENVELOPE = 0x90,
    TRACK_LOOP = 0x95,
    TRACK_LOOP_END = 0x96,
    TRACK_VELOCITIES = 0x99,
    TRACK_NO_VELOCITIES = 0x9A,
    TRACK_ONE_VELOCITY = 0x9B,
    TRACK_DRUMS = 0x9E,
    TRACK_JUMP = 0xA1,
    TRACK_REVERB = 0xA2,
    TRACK_EFFECT = 0xA7
};
#define NUMBER (-1)                 /* a number of one byte or two */
/* the bytes that follow each command (src/sound/music_commands.c) */
static const s8 command_bytes[COMMANDS] = {
    0, NUMBER, 1, 0, 7, 1, 2, 1, 3, 3, 0, NUMBER, 0, 1, 0, 1,   /* 0x80 to 0x8F */
    NUMBER, 0, 0, 0, 0, 1, 0, 3, 0, 0, 0, 1, 1, 2, 1, 0,        /* 0x90 to 0x9F */
    1, 6, 1, 2, 2, 2, 1, NUMBER, 1, 1, 1,                       /* 0xA0 to 0xAA */
};

/* the banks and the bytes of their waves */
static const struct {
    s32 bank;
    s32 waves;
} banks[] = {
    {FILE_PLACED_SOUND_BANK, FILE_PLACED_SOUND_WAVES},
    {FILE_BANK_1, FILE_BANK_1_WAVES},
    {FILE_BANK_2, FILE_BANK_2_WAVES},
    {FILE_BANK_3, FILE_BANK_3_WAVES},
};
#define BANKS (s32)(sizeof(banks) / sizeof(banks[0]))
static s32 bank_counts[BANKS];      /* the waves each has */

extern PackedFile song_files[SONGS];
extern PackedFile song_bank_files[SONGS];

#define CENTS 173123.404906676     /* 1200 over the logarithm of 2, times 100: what the library divides a sway by */

/* a file's bytes, with their end known */
typedef struct Bytes {
    const u8 *at;
    u32 size;
    const char *name;
} Bytes;

static void Fail(const char *what, s32 number) {
    conv_stop("sounds: %s (%d)", what, number);
}

static const u8 *BytesAt(const Bytes *file, u32 offset, u32 count) {
    if (offset > file->size || count > file->size - offset) {
        Fail(file->name, (s32)offset);
    }
    return file->at + offset;
}

static u32 WordAt(const Bytes *file, u32 offset) {
    return sbk_rd32(BytesAt(file, offset, 4));
}

static s16 HalfAt(const u8 *bytes, s32 number) {
    return (s16)sbk_rd16(bytes + 2 * number);
}

/* a halfword of the program's data */
static s16 DataHalf(u32 address) {
    u32 word = sbk_data_word(address & ~3u);

    return (s16)(address & 2 ? word : word >> 16);
}

static s16 Clamp(s32 sample) {
    return (s16)(sample > 32767 ? 32767 : sample < -32768 ? -32768 : sample);
}

/* one frame: in, its 9 bytes; before, the two samples that come before it */
static void FrameUnpack(const u8 *in, const u8 *predictors, s32 predictor_count, const s16 before[ORDER], s16 *out) {
    const u8 *book;
    s16 steps[FRAME];
    s16 first = before[0];
    s16 second = before[1];
    s32 scale = in[0] >> 4;
    s32 predictor = in[0] & 0xF;
    s32 value;
    s32 half;
    s32 i;
    s32 k;

    if (predictor >= predictor_count) {
        Fail("a frame names a predictor its book has not", predictor);
    }
    if (scale > 12) {
        scale = 12;
    }
    book = predictors + predictor * ORDER * 8 * 2;
    for (i = 0; i < FRAME; i++) {
        value = i & 1 ? in[1 + i / 2] & 0xF : in[1 + i / 2] >> 4;
        steps[i] = (s16)((value & 8 ? value - 16 : value) * (1 << scale));
    }
    for (half = 0; half < FRAME; half += 8) {
        for (i = 0; i < 8; i++) {
            value = steps[half + i] * 2048 + HalfAt(book, i) * first + HalfAt(book, 8 + i) * second;
            for (k = 0; k < i; k++) {
                value += HalfAt(book, 8 + k) * steps[half + i - 1 - k];
            }
            out[half + i] = Clamp(value >> 11);
        }
        first = out[half + 6];
        second = out[half + 7];
    }
}

/* How far a wave's own pitch lies from the note that plays it as it is, in semitones:
 * its base note's distance from the middle one and its detune in 100ths. */
static f32 WavePitch(const Bytes *bank, s32 number) {
    s8 base = (s8)(*BytesAt(bank, WordAt(bank, BANK_NOTES) + (u32)number, 1) - MIDDLE_NOTE);
    s8 detune = (s8)*BytesAt(bank, WordAt(bank, BANK_DETUNES) + 4 * (u32)number, 1);

    return (f32)(detune / 100.0) + (f32)base;
}

/* One wave. Where it loops the console went on from the samples kept with the loop;
 * they are the ones unpacking gives there, which is made sure of, so that the wave
 * need be unpacked but once. */
static void WaveConvert(const Bytes *bank, const Bytes *waves, u32 record, Wave *wave, s32 number) {
    static const s16 silence[ORDER];
    u32 data = WordAt(bank, record + WAVE_DATA);
    u32 frames = WordAt(bank, record + WAVE_SIZE) / FRAME_BYTES;
    u32 loop = WordAt(bank, record + WAVE_LOOP);
    u32 book = WordAt(bank, record + WAVE_BOOK);
    u32 predictor_count;
    const u8 *predictors;
    const u8 *in;
    const u8 *state;
    s16 *out;
    u32 i;

    if (WordAt(bank, record + WAVE_SIZE) % FRAME_BYTES != 0) {
        Fail("a wave ends within a frame", number);
    }
    if (*BytesAt(bank, record + WAVE_TYPE, 1) != 0 || WordAt(bank, book) != ORDER) {
        Fail("a wave is packed in a way not known", number);
    }
    predictor_count = WordAt(bank, book + 4);
    if (predictor_count > FRAME) {
        Fail("a wave has too many predictors", number);
    }
    predictors = BytesAt(bank, book + BOOK_PREDICTORS, predictor_count * ORDER * 8 * 2);
    in = BytesAt(waves, data, frames * FRAME_BYTES);
    out = sbk_pack_alloc(frames * FRAME * sizeof(s16));
    for (i = 0; i < frames; i++) {
        FrameUnpack(in + i * FRAME_BYTES, predictors, (s32)predictor_count,
                    i == 0 ? silence : &out[i * FRAME - ORDER], &out[i * FRAME]);
    }
    wave->samples = out;
    wave->length = (s32)(frames * FRAME);
    wave->pitch = WavePitch(bank, number);
    if (loop != 0) {
        wave->loop_start = (s32)WordAt(bank, loop);
        wave->loop_end = (s32)WordAt(bank, loop + 4);
        wave->loop_count = (s32)WordAt(bank, loop + 8);
        if (wave->loop_start < 0 || wave->loop_end <= wave->loop_start || wave->loop_end > wave->length) {
            Fail("a wave's loop lies outside it", number);
        }
        state = BytesAt(bank, loop + LOOP_STATE, FRAME * 2);
        for (i = 0; i < FRAME; i++) {
            if (HalfAt(state, (s32)i) != out[(wave->loop_start & ~(FRAME - 1)) + (s32)i]) {
                Fail("a wave's loop does not go on from what lies there", number);
            }
        }
    }
}

/* An echo as the library makes it of its table: the count of taps, the line's length,
 * then eight numbers to a tap: where it reads the line, twice; feedback, feed forward
 * and gain in 32768ths; how fast and how far the older end sways; the low-pass filter. */
static void EchoConvert(Echo *echo, u32 at, s32 number) {
    EchoTap *tap;
    s32 rate;
    s32 share;
    s32 i;

    echo->tap_count = (s32)sbk_data_word(at);
    echo->length = (s32)sbk_data_word(at + 4);
    if (echo->tap_count < 0 || echo->tap_count > ECHO_TAPS || echo->length <= 0 || echo->length > ECHO_ROOM) {
        Fail("an echo is larger than there is room for", number);
    }
    at += 8;
    for (i = 0; i < echo->tap_count; i++, at += 32) {
        tap = &echo->taps[i];
        tap->in = (s32)sbk_data_word(at);
        tap->out = (s32)sbk_data_word(at + 4);
        if (tap->in < 0 || tap->out <= tap->in || tap->out > echo->length) {
            Fail("a tap of an echo lies outside its line", number);
        }
        tap->back = (s16)sbk_data_word(at + 8) / 32768.0f;
        tap->forward = (s16)sbk_data_word(at + 12) / 32768.0f;
        tap->gain = (s16)sbk_data_word(at + 16) / 32768.0f;
        rate = (s32)sbk_data_word(at + 20);
        if (rate != 0) {
            tap->chorus_step = (f32)((f32)rate / 1000 * 2.0) / SOUND_RATE;
            tap->chorus_depth = (f32)((f32)(s32)sbk_data_word(at + 24) / CENTS) * (f32)(tap->out - tap->in);
        }
        share = (s16)sbk_data_word(at + 28) >> 1; /* the library's cut to 16384ths */
        tap->low_pass = share / 16384.0f;
    }
}

static void TablesConvert(SynthTables *tables) {
    union {
        u64 bits;
        f64 value;
    } number;
    s32 i;
    s32 k;

    for (i = 0; i < 128; i++) {
        tables->equal_power[i] = DataHalf(EQUAL_POWER + 2 * i);
    }
    for (i = 0; i < 8; i++) {
        number.bits = (u64)sbk_data_word(LOG2_STEPS + 8 * i) << 32 | sbk_data_word(LOG2_STEPS + 8 * i + 4);
        tables->log2_steps[i] = number.value;
    }
    for (i = 0; i < 64; i++) {
        for (k = 0; k < 4; k++) {
            tables->filter[i][k] = DataHalf(FILTER + 8 * i + 2 * k) / 32768.0f;
        }
    }
    if (sbk_data_word(ECHO_COUNT) != ECHOES) {
        Fail("there are not as many echoes as there should be", (s32)sbk_data_word(ECHO_COUNT));
    }
    for (i = 0; i < ECHOES; i++) {
        EchoConvert(&tables->echoes[i], sbk_data_word(ECHO_COUNT + 4 + 4 * i), i);
    }
}

/* A bank with all its waves. The first, the sound effects', brings the tables. */
static void BankConvert(s32 number) {
    Bytes bank = {NULL, 0, "a wave bank is cut short"};
    Bytes data = {NULL, 0, "the waves are cut short"};
    WaveBankFile *file;
    SynthTables *tables;
    Wave *waves;
    u32 records;
    s32 count;
    s32 i;

    bank.at = conv_file(banks[number].bank, &bank.size);
    data.at = conv_file(banks[number].waves, &data.size);
    count = (s32)WordAt(&bank, BANK_COUNT);
    if (count <= 0 || (u32)count > bank.size / 4) {
        Fail("a wave bank's count is wrong", count);
    }
    bank_counts[number] = count;
    records = WordAt(&bank, BANK_WAVES);
    sbk_pack_begin(banks[number].bank);
    file = sbk_pack_alloc(sizeof(*file));
    waves = sbk_pack_alloc(count * sizeof(*waves));
    for (i = 0; i < count; i++) {
        WaveConvert(&bank, &data, WordAt(&bank, records + 4 * i), &waves[i], i);
    }
    file->wave_count = count;
    file->waves = waves;
    if (number == 0) {
        tables = sbk_pack_alloc(sizeof(*tables));
        TablesConvert(tables);
        file->tables = tables;
    }
    sbk_pack_end(file);
}

static u32 ByteTake(const Bytes *file, u32 *at) {
    return *BytesAt(file, (*at)++, 1);
}

/* a number of one byte or two, high byte first */
static u32 NumberTake(const Bytes *file, u32 *at) {
    u32 value = ByteTake(file, at);

    return value & WIDE ? (value & ~WIDE) << 8 | ByteTake(file, at) : value;
}

/* Walks a track from at to its end, which is command 0x80 or the end of a loop that
 * never ends. Loops are gone through once: they set the other streams back too. waves is
 * how many its bank has; envelopes how many the song has, -1 for a sound effect, which
 * may not use what a song brings. Hands back how many ticks it lasts. */
static u32 TrackWalk(const Bytes *file, u32 at, s32 waves, s32 envelopes, s32 number) {
    u32 loops[LOOPS];
    u32 fixed = 0;
    u32 ticks = 0;
    u32 value;
    u32 wave = 0;
    u32 byte;
    s32 depth = 0;
    s32 own_length = 0;
    s32 velocities = 0;
    s32 bytes;

    for (;;) {
        byte = ByteTake(file, &at);
        if (byte < COMMAND) {
            if (byte > PAUSE) {
                Fail("a track has a note there is not", number);
            }
            if (byte != PAUSE && wave >= (u32)waves) {
                Fail("a track plays a wave its bank has not", number);
            }
            if (velocities) {
                ByteTake(file, &at);
            }
            value = fixed != 0 && !own_length ? fixed : NumberTake(file, &at);
            own_length = 0;
            if (value == ENDLESS) {
                return ticks;
            }
            ticks += value;
            continue;
        }
        if (byte >= COMMAND + COMMANDS) {
            Fail("a track has a command there is not", number);
        }
        bytes = command_bytes[byte - COMMAND];
        value = 0;
        if (bytes == NUMBER) {
            value = NumberTake(file, &at);
        } else if (bytes != 0) {
            value = *BytesAt(file, at, (u32)bytes);
            at += (u32)bytes;
        }
        switch (byte) {
        case TRACK_END:
            return ticks;
        case TRACK_WAVE:
            wave = value;
            break;
        case TRACK_FIXED_LENGTH:
            fixed = value;
            break;
        case TRACK_OWN_LENGTH:
            own_length = 1;
            break;
        case TRACK_ENVELOPE:
            if ((s32)value >= envelopes) {
                Fail("a track takes an envelope its song has not", number);
            }
            break;
        case TRACK_LOOP:
            if (depth == LOOPS) {
                Fail("a track's loops go too deep", number);
            }
            loops[depth++] = value;
            break;
        case TRACK_LOOP_END:
            if (depth == 0) {
                Fail("a track ends a loop it is not in", number);
            }
            if (loops[--depth] == LOOP_FOREVER) {
                return ticks;
            }
            break;
        case TRACK_VELOCITIES:
            velocities = 1;
            break;
        case TRACK_NO_VELOCITIES:
        case TRACK_ONE_VELOCITY:
            velocities = 0;
            break;
        case TRACK_REVERB:
            if (value > REVERB_MOST) {
                Fail("a track asks for too much reverb", number);
            }
            break;
        case TRACK_EFFECT:
            if (value >= EFFECTS) {
                Fail("a track starts a sound there is not", number);
            }
            break;
        case TRACK_DRUMS:
        case TRACK_JUMP:
            Fail("a track has drums or jumps, which no song has", number);
        }
    }
}

/* Walks a stream of volumes or bends for as long as its track lasts. */
static void StreamWalk(const Bytes *song, u32 at, u32 ticks) {
    u32 lasts = 0;

    while (lasts < ticks) {
        lasts += ByteTake(song, &at) & WIDE ? NumberTake(song, &at) + 2 : 1;
    }
}

/* count offsets from the song's start, at at, as pointers into its bytes */
static const u8 *const *StreamsConvert(const Bytes *song, const u8 *bytes, u32 at, s32 count) {
    const u8 **streams = sbk_pack_alloc(count * sizeof(*streams));
    u32 offset;
    s32 i;

    for (i = 0; i < count; i++) {
        offset = WordAt(song, at + 4 * i);
        if (offset != 0) {
            BytesAt(song, offset, 1);
            streams[i] = bytes + offset;
        }
    }
    return streams;
}

/* the waves of a song's bank */
static s32 SongWaves(s32 number) {
    s32 i;

    for (i = 1; i < BANKS; i++) {
        if (banks[i].bank == song_bank_files[number].file) {
            return bank_counts[i];
        }
    }
    Fail("a song's bank is none of the songs'", number);
    return 0;
}

/* A song: a count of tracks and five offsets, then what they lead to. Its bytes are
 * kept as they are; the offsets become pointers into them. The envelopes end where the
 * first stream starts. None of the game's songs has drum sets: their table starts, empty,
 * where the envelopes do. */
static void SongConvert(s32 number) {
    Bytes in = {NULL, 0, "a song is cut short"};
    SongFile *song;
    u8 *bytes;
    u32 tables[3];
    u32 streams[3];
    u32 envelopes;
    u32 first;
    u32 ticks;
    s32 i;
    s32 k;

    in.at = conv_file(song_files[number].file, &in.size);
    sbk_pack_begin(song_files[number].file);
    song = sbk_pack_alloc(sizeof(*song));
    bytes = sbk_pack_alloc(in.size);
    memcpy(bytes, in.at, in.size);
    song->count = (s32)WordAt(&in, 0);
    if (song->count <= 0 || (u32)song->count > in.size / 12) {
        Fail("a song's count of tracks is wrong", number);
    }
    for (k = 0; k < 3; k++) {
        tables[k] = WordAt(&in, 4 + 4 * k);
    }
    song->tracks = StreamsConvert(&in, bytes, tables[0], song->count);
    song->volumes = StreamsConvert(&in, bytes, tables[1], song->count);
    song->bends = StreamsConvert(&in, bytes, tables[2], song->count);
    envelopes = WordAt(&in, 16);
    if (WordAt(&in, 20) != envelopes) {
        Fail("a song has drum sets", number);
    }
    song->envelopes = BytesAt(&in, envelopes, 0) - in.at + bytes;
    first = in.size;
    for (i = 0; i < song->count; i++) {
        for (k = 0; k < 3; k++) {
            streams[k] = WordAt(&in, tables[k] + 4 * i);
            if (streams[k] != 0 && streams[k] < first) {
                first = streams[k];
            }
        }
    }
    if (first < envelopes) {
        Fail("a song's envelopes do not lie before its tracks", number);
    }
    for (i = 0; i < song->count; i++) {
        for (k = 0; k < 3; k++) {
            streams[k] = WordAt(&in, tables[k] + 4 * i);
        }
        if (streams[0] != 0) {
            ticks = TrackWalk(&in, streams[0], SongWaves(number), (s32)((first - envelopes) / ENVELOPE_BYTES), number);
            for (k = 1; k < 3; k++) {
                if (streams[k] != 0) {
                    StreamWalk(&in, streams[k], ticks);
                }
            }
        }
    }
    sbk_pack_end(song);
}

/* The sound effects' tracks lie in the program's data and are made native with it. */
static void EffectsCheck(void) {
    Bytes tracks = {NULL, SOUND_EFFECTS - EFFECTS_FIRST, "a sound effect lies outside the others"};
    s32 i;

    tracks.at = sbk_data_bytes(EFFECTS_FIRST, tracks.size);
    for (i = 0; i < EFFECTS; i++) {
        TrackWalk(&tracks, sbk_data_word(SOUND_EFFECTS + 4 * i) - EFFECTS_FIRST, bank_counts[0], -1, i);
    }
}

/*
 * WHAT IT DOES: Makes all of the sound's files.
 * HOW: A file that two songs name is made once.
 * Entry: nothing. Exit: nothing; they are in the pack.
 */
void conv_sounds(void) {
    s32 i;
    s32 k;

    for (i = 0; i < BANKS; i++) {
        BankConvert(i);
    }
    for (i = 0; i < SONGS; i++) {
        for (k = 0; k < i && song_files[k].file != song_files[i].file; k++) {
        }
        if (k == i) {
            SongConvert(i);
        }
    }
    EffectsCheck();
}
