/* sounds.c: the sound's files made native: the bank of waves, unpacked, with the
 * tables of the synthesizer that lie in the program's data; and the songs.
 *
 * The waves are packed four bits to a sample (ADPCM): 9 bytes make a frame of 16
 * samples, each frame naming one of the wave's predictors, by which its samples are
 * foretold from the two before them. All in whole numbers, as the signal processor
 * did it. */
#include "convert.h"
#include "../src/sound/sound_data.h"

/* where the synthesizer's tables lie in the program's data */
#define EQUAL_POWER 0x800E0340      /* 128 halfwords */
#define LOG2_STEPS 0x800E0440       /* 8 doubles */
#define BIG_ROOM 0x800E0218         /* the reverb the game asks for */
#define SOUND_PROGRAM_DATA 0x800E1F00
#define FILTER (SOUND_PROGRAM_DATA + 0xC0) /* 64 times 4 halfwords */

#define SONGS 19                    /* all there are; the last file numbers of songs have none */
#define FRAME_BYTES 9
#define FRAME 16
#define ORDER 2

/* the bank: 16 bytes of name, the count, then where each wave's record lies */
#define BANK_COUNT 0x10
#define BANK_TABLE 0x14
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

/* The reverb as the library makes it of its table: the count of sections, the line's
 * length, then eight numbers to a section: where it reads the line, twice; feedback,
 * feed forward and gain in 32768ths; how fast and how far the older end sways (this
 * room's stand still); the low-pass filter. */
static void ReverbConvert(SynthTables *tables) {
    ReverbSection *section;
    u32 at = BIG_ROOM;
    s32 share;
    s32 i;

    tables->reverb_sections = (s32)sbk_data_word(at);
    tables->reverb_length = (s32)sbk_data_word(at + 4);
    if (tables->reverb_sections < 0 || tables->reverb_sections > REVERB_SECTIONS || tables->reverb_length <= 0 ||
        tables->reverb_length > REVERB_ROOM) {
        Fail("the reverb is larger than there is room for", tables->reverb_length);
    }
    at += 8;
    for (i = 0; i < tables->reverb_sections; i++, at += 32) {
        section = &tables->reverb[i];
        section->input = (s32)sbk_data_word(at);
        section->output = (s32)sbk_data_word(at + 4);
        section->feedback = (s16)sbk_data_word(at + 8) / 32768.0f;
        section->feed_forward = (s16)sbk_data_word(at + 12) / 32768.0f;
        section->gain = (s16)sbk_data_word(at + 16) / 32768.0f;
        if (section->input < 0 || section->output < 0 || section->input > tables->reverb_length ||
            section->output > tables->reverb_length || sbk_data_word(at + 20) != 0) {
            Fail("a section of the reverb is of a kind not known", i);
        }
        share = (s16)sbk_data_word(at + 28) * 16384 >> 15; /* the library's cut to 16384ths */
        section->low_pass = share / 16384.0f;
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
    ReverbConvert(tables);
}

static void BankConvert(void) {
    Bytes bank = {NULL, 0, "the wave bank is cut short"};
    Bytes data = {NULL, 0, "the waves are cut short"};
    WaveBankFile *file;
    Wave *waves;
    s32 count;
    s32 i;

    bank.at = conv_file(FILE_WAVE_BANK, &bank.size);
    data.at = conv_file(FILE_WAVES, &data.size);
    count = (s32)WordAt(&bank, BANK_COUNT);
    if (count <= 0 || (u32)count > bank.size / 4) {
        Fail("the wave bank's count is wrong", count);
    }
    sbk_pack_begin(FILE_WAVE_BANK);
    file = sbk_pack_alloc(sizeof(*file));
    waves = sbk_pack_alloc(count * sizeof(*waves));
    for (i = 0; i < count; i++) {
        WaveConvert(&bank, &data, WordAt(&bank, BANK_TABLE + 4 * i), &waves[i], i);
    }
    file->wave_count = count;
    file->waves = waves;
    TablesConvert(&file->tables);
    sbk_pack_end(file);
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

/* A song: a count of tracks and five offsets, then what they lead to. Its bytes are
 * kept as they are; the offsets become pointers into them. */
static void SongConvert(s32 number) {
    Bytes in = {NULL, 0, "a song is cut short"};
    Song *song;
    u8 *bytes;
    u32 drums;
    u32 end;
    u32 other;
    s32 i;

    in.at = conv_file(FILE_SONG_0 + number, &in.size);
    sbk_pack_begin(FILE_SONG_0 + number);
    song = sbk_pack_alloc(sizeof(*song));
    bytes = sbk_pack_alloc(in.size);
    memcpy(bytes, in.at, in.size);
    song->count = (s32)WordAt(&in, 0);
    if (song->count < 0 || (u32)song->count > in.size / 12) {
        Fail("a song's count of tracks is wrong", number);
    }
    song->tracks = StreamsConvert(&in, bytes, WordAt(&in, 4), song->count);
    song->volumes = StreamsConvert(&in, bytes, WordAt(&in, 8), song->count);
    song->bends = StreamsConvert(&in, bytes, WordAt(&in, 12), song->count);
    song->envelopes = BytesAt(&in, WordAt(&in, 16), 7) - in.at + bytes;
    /* no count of the drum sets is kept: their table ends where the next thing starts */
    drums = WordAt(&in, 20);
    if (drums != 0) {
        end = in.size;
        for (i = 1; i <= 4; i++) {
            other = WordAt(&in, 4 * i);
            if (other > drums && other < end) {
                end = other;
            }
        }
        song->drum_sets = (const Drum *const *)StreamsConvert(&in, bytes, drums, (s32)((end - drums) / 4));
    }
    sbk_pack_end(song);
}

/*
 * WHAT IT DOES: Makes all of the sound's files.
 * Entry: nothing. Exit: nothing; they are in the pack.
 */
void conv_sounds(void) {
    s32 i;

    BankConvert();
    for (i = 0; i < SONGS; i++) {
        SongConvert(i);
    }
}
