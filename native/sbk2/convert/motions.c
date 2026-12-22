/* motions.c: the files of motions, the riders' and the actors'.
 *
 * A file begins with words: where the links lie, where the places lie, then where each
 * motion lies. The links are pairs of bytes, a part and the part it hangs on. A motion is
 * its number of bones, its first link, and for each bone how far its keys lie from the
 * motion's start; a bone's keys end with one whose time is 0. */
#include "records.h"

#define HEAD 8                  /* bytes before the motions' words */
#define LINK 2
#define KEY 10
#define PLACE 6
#define PARTS 32                /* the most parts a body has */

/* the keys of all bones, each row once: many bones share theirs */
typedef struct KeyRow {
    u32 at;                     /* in the file */
    s32 count;
    const MotionKey *keys;
} KeyRow;

static const MotionKey *KeysConvert(s32 file, const u8 *data, u32 size, u32 at, s32 place_count, KeyRow *rows, s32 *row_count) {
    const u8 *from;
    MotionKey *keys;
    s32 count;
    s32 i;

    for (i = *row_count - 1; i >= 0; i--) {
        if (rows[i].at == at) {
            return rows[i].keys;
        }
    }
    count = 0;
    do {
        RecordInside(file, size, at + count * KEY, 1, KEY, "keys");
        count++;
    } while (sbk_rd16(data + at + (count - 1) * KEY) != 0);
    keys = sbk_pack_alloc(count * sizeof(*keys));
    for (i = 0; i < count; i++) {
        from = data + at + i * KEY;
        keys[i].time = sbk_rd16(from);
        keys[i].axis_x = sbk_rd16(from + 2);
        keys[i].axis_y = sbk_rd16(from + 4);
        keys[i].angle = sbk_rd16(from + 6);
        keys[i].place = sbk_rd16(from + 8);
        if (keys[i].place >= place_count) {
            conv_stop("motions %d: a key at %u names place %d of %d", file, at + i * KEY, keys[i].place, place_count);
        }
    }
    rows[*row_count].at = at;
    rows[*row_count].count = count;
    rows[*row_count].keys = keys;
    (*row_count)++;
    return keys;
}

void MotionsConvert(s32 file) {
    static KeyRow rows[0x1000];
    const u8 *data;
    MotionFile *out;
    BodyMotion *motions;
    PartLink *links;
    Vec3s *places;
    const MotionKey **keys;
    u32 size;
    u32 links_at;
    u32 places_at;
    u32 first;
    u32 at;
    s32 link_count;
    s32 row_count;
    s32 bones;
    s32 link;
    s32 i;
    s32 j;

    data = RecordBytes(file, HEAD + 4, &size);
    links_at = sbk_rd32(data);
    places_at = sbk_rd32(data + 4);
    if (links_at < HEAD + 4 || (links_at & 3) != 0 || places_at <= links_at || places_at >= size) {
        conv_stop("file %d is not one of motions", file);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->count = (links_at - HEAD) / 4;
    first = size;
    for (i = 0; i < out->count; i++) {
        at = sbk_rd32(data + HEAD + i * 4);
        if (at < first) {
            first = at;
        }
    }
    if (first <= places_at || (first - places_at) % PLACE != 0) {
        conv_stop("motions %d have their places from %u to %u", file, places_at, first);
    }

    link_count = (places_at - links_at) / LINK;
    links = sbk_pack_alloc(link_count * sizeof(*links));
    for (i = 0; i < link_count; i++) {
        links[i].part = data[links_at + i * LINK];
        links[i].parent = data[links_at + i * LINK + 1];
        if (links[i].part >= PARTS || (links[i].parent >= PARTS && links[i].parent != PART_NO_PARENT)) {
            conv_stop("motions %d: link %d joins part %d to %d", file, i, links[i].part, links[i].parent);
        }
    }

    out->place_count = (first - places_at) / PLACE;
    out->places = places = sbk_pack_alloc(out->place_count * sizeof(*places));
    for (i = 0; i < out->place_count; i++) {
        places[i] = Vec3sRead(data + places_at + i * PLACE);
    }

    out->motions = motions = sbk_pack_alloc(out->count * sizeof(*motions));
    row_count = 0;
    for (i = 0; i < out->count; i++) {
        at = sbk_rd32(data + HEAD + i * 4);
        RecordInside(file, size, at, 1, 4, "motions");
        bones = sbk_rd16(data + at);
        link = sbk_rd16(data + at + 2);
        RecordInside(file, size, at + 4, bones, 2, "bones");
        if (bones == 0 || link + bones > link_count) {
            conv_stop("motions %d: motion %d has %d bones, and links from %d of %d", file, i, bones, link, link_count);
        }
        if (row_count + bones > (s32)COUNT(rows)) {
            conv_stop("motions %d have more than %d rows of keys", file, (s32)COUNT(rows));
        }
        motions[i].bone_count = bones;
        motions[i].links = &links[link];
        motions[i].keys = keys = sbk_pack_alloc(bones * sizeof(*keys));
        for (j = 0; j < bones; j++) {
            keys[j] = KeysConvert(file, data, size, at + sbk_rd16(data + at + 4 + j * 2), out->place_count, rows, &row_count);
        }
    }
    sbk_pack_end(out);
}
