/* texts.c: the message files, the words of the lessons, the words of the credits' song.
 * All places in them count from the file's start. */
#include "records.h"

#define GROUP 8                 /* bytes of each on the cartridge */
#define SONG_LINE 8
#define NO_TIMES 0xFFFFFFFF

/* a text's codes, up to and with its end */
static const u16 *TextConvert(s32 file, const u8 *data, u32 size, u32 at) {
    u16 *text;
    u32 count;
    u32 i;
    u16 code;

    count = 0;
    do {
        RecordInside(file, size, at, count + 1, 2, "codes of a text");
        code = sbk_rd16(data + at + count * 2);
        count++;
        if (code == TEXT_COLOUR) {
            count++;
        } else if (code == TEXT_SKIP) {
            count += 3;
        }
    } while (code != TEXT_END);
    text = sbk_pack_alloc(count * sizeof(*text));
    for (i = 0; i < count; i++) {
        text[i] = sbk_rd16(data + at + i * 2);
    }
    return text;
}

static const u16 *const *TextsConvert(s32 file, const u8 *data, u32 size, u32 at, s32 count) {
    const u16 **texts;
    s32 i;

    RecordInside(file, size, at, count, 4, "texts");
    texts = sbk_pack_alloc(count * sizeof(*texts));
    for (i = 0; i < count; i++) {
        texts[i] = TextConvert(file, data, size, sbk_rd32(data + at + i * 4));
    }
    return texts;
}

/* the places of the texts, the first text behind them */
static void LessonsConvert(s32 file) {
    const u8 *data;
    TextFile *out;
    u32 size;
    u32 first;

    data = RecordBytes(file, 4, &size);
    first = sbk_rd32(data);
    if (first == 0 || (first & 3) != 0 || first > size) {
        conv_stop("the lessons' words begin at %u of %u bytes", first, size);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->count = first / 4;
    out->texts = TextsConvert(file, data, size, 0, out->count);
    sbk_pack_end(out);
}

/* two words, where the groups lie and where their number stands; a group is where its texts'
 * places lie and how many it has */
void MessagesConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    MessageFile *out;
    MessageGroup *groups;
    u32 size;
    u32 groups_at;
    u32 count_at;
    s32 i;

    if (file == FILE_LESSON_MESSAGES) {
        LessonsConvert(file);
        return;
    }
    data = RecordBytes(file, 8, &size);
    groups_at = sbk_rd32(data);
    count_at = sbk_rd32(data + 4);
    RecordInside(file, size, count_at, 1, 4, "counts");
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->count = sbk_rd32(data + count_at);
    RecordInside(file, size, groups_at, out->count, GROUP, "groups");
    out->groups = groups = sbk_pack_alloc(out->count * sizeof(*groups));
    for (i = 0; i < out->count; i++) {
        from = data + groups_at + i * GROUP;
        groups[i].count = sbk_rd32(from + 4);
        groups[i].texts = TextsConvert(file, data, size, sbk_rd32(from), groups[i].count);
    }
    sbk_pack_end(out);
}

/* two words, where the lines lie and where their number stands */
void SongWordsConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    SongWordsFile *out;
    SongLine *lines;
    u8 *times;
    u32 size;
    u32 lines_at;
    u32 count_at;
    u32 times_at;
    s32 i;

    data = RecordBytes(file, 8, &size);
    lines_at = sbk_rd32(data);
    count_at = sbk_rd32(data + 4);
    RecordInside(file, size, count_at, 1, 4, "counts");
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->count = sbk_rd32(data + count_at);
    RecordInside(file, size, lines_at, out->count, SONG_LINE, "lines");
    out->lines = lines = sbk_pack_alloc(out->count * sizeof(*lines));
    for (i = 0; i < out->count; i++) {
        from = data + lines_at + i * SONG_LINE;
        lines[i].frame = sbk_rd16(from);
        lines[i].length = sbk_rd16(from + 2);
        times_at = sbk_rd32(from + 4);
        if (times_at != NO_TIMES) {
            if (lines[i].length <= 0) {
                conv_stop("line %d of the song has %d letters", i, lines[i].length);
            }
            RecordInside(file, size, times_at, lines[i].length, 1, "times");
            lines[i].times = times = sbk_pack_alloc(lines[i].length);
            memcpy(times, data + times_at, lines[i].length);
        }
    }
    sbk_pack_end(out);
}
