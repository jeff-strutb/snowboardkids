/* places.c: the files that say where things stand on a course and what their corners are,
 * the ways computer riders take and the ways the people of the town walk. */
#include "records.h"
#include "race.h"

#define STAND 0x10              /* bytes of a coin, a box, a lying item, a target board */
#define PICTURE_BOARD 0x14
#define CORNER 0x10             /* of a vertex */
#define SPOT 12
#define WAY 4

/* Where the only row of a file begins, and how many there are of it: it ends with one whose
 * first number, a byte or a halfword, is below 0. */
static u32 StandsFind(s32 file, const u8 *data, u32 size, s32 *count) {
    u32 at;

    at = sbk_rd32(data);
    *count = 0;
    for (;;) {
        RecordInside(file, size, at + *count * STAND, 1, 2, "things");
        if (data[at + *count * STAND] & 0x80) {
            return at;
        }
        RecordInside(file, size, at + *count * STAND, 1, STAND, "things");
        (*count)++;
    }
}

static void CoinsConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    CoinsFile *out;
    CoinPlace *places;
    u32 size;
    u32 at;
    s32 i;

    data = RecordBytes(file, 4, &size);
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    at = StandsFind(file, data, size, &out->count);
    out->places = places = sbk_pack_alloc(out->count * sizeof(*places));
    for (i = 0; i < out->count; i++) {
        from = data + at + i * STAND;
        places[i].shown = from[0];
        places[i].seen = from[1];
        places[i].wait = sbk_rd16(from + 2);
        places[i].at = Vec3iRead(from + 4);
    }
    sbk_pack_end(out);
}

static void BoxesConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    ItemBoxesFile *out;
    ItemBoxPlace *places;
    u32 size;
    u32 at;
    s32 i;

    data = RecordBytes(file, 4, &size);
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    at = StandsFind(file, data, size, &out->count);
    out->places = places = sbk_pack_alloc(out->count * sizeof(*places));
    for (i = 0; i < out->count; i++) {
        from = data + at + i * STAND;
        places[i].kind = sbk_rd16(from);
        places[i].turn = sbk_rd16(from + 2);
        places[i].at = Vec3iRead(from + 4);
        if (places[i].kind > 1) {
            conv_stop("file %d: item box %d is of kind %d", file, i, places[i].kind);
        }
    }
    sbk_pack_end(out);
}

static void LyingItemsConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    LyingItemsFile *out;
    LyingItemPlace *places;
    u32 size;
    u32 at;
    s32 i;

    data = RecordBytes(file, 4, &size);
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    at = StandsFind(file, data, size, &out->count);
    out->places = places = sbk_pack_alloc(out->count * sizeof(*places));
    for (i = 0; i < out->count; i++) {
        from = data + at + i * STAND;
        places[i].shown = from[0];
        places[i].kind = from[1];
        places[i].item = sbk_rd16(from + 2);
        places[i].at = Vec3iRead(from + 4);
        if (places[i].kind < 0 || places[i].kind > 1) {
            conv_stop("file %d: lying item %d is of kind %d", file, i, places[i].kind);
        }
    }
    sbk_pack_end(out);
}

static void TargetBoardsConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    TargetBoardsFile *out;
    TargetBoardPlace *places;
    u32 size;
    u32 at;
    s32 i;

    data = RecordBytes(file, 4, &size);
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    at = StandsFind(file, data, size, &out->count);
    out->places = places = sbk_pack_alloc(out->count * sizeof(*places));
    for (i = 0; i < out->count; i++) {
        from = data + at + i * STAND;
        places[i].state = from[0];
        places[i].at = Vec3iRead(from + 4);
    }
    sbk_pack_end(out);
}

static Vtx *CornersConvert(s32 file, const u8 *data, u32 size, u32 at, s32 count) {
    const u8 *from;
    Vtx *corners;
    s32 i;

    RecordInside(file, size, at, count, CORNER, "corners");
    corners = sbk_pack_alloc(count * sizeof(*corners));
    for (i = 0; i < count; i++) {
        from = data + at + i * CORNER;
        corners[i].v.ob[0] = sbk_rd16(from);
        corners[i].v.ob[1] = sbk_rd16(from + 2);
        corners[i].v.ob[2] = sbk_rd16(from + 4);
        corners[i].v.flag = sbk_rd16(from + 6);
        corners[i].v.tc[0] = sbk_rd16(from + 8);
        corners[i].v.tc[1] = sbk_rd16(from + 10);
        memcpy(corners[i].v.cn, from + 12, 4);
    }
    return corners;
}

/* two words, where the corners and where the boards lie; the boards end as the others do */
static void PictureBoardsConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    PictureBoardsFile *out;
    PictureBoardPlace *places;
    u32 size;
    u32 corners_at;
    u32 at;
    s32 i;

    data = RecordBytes(file, 8, &size);
    corners_at = sbk_rd32(data);
    at = sbk_rd32(data + 4);
    if (corners_at < 8 || at <= corners_at || (at - corners_at) % (4 * CORNER) != 0) {
        conv_stop("file %d has the corners of its boards from %u to %u", file, corners_at, at);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->shape_count = (at - corners_at) / (4 * CORNER);
    out->corners = CornersConvert(file, data, size, corners_at, out->shape_count * 4);
    for (;;) {
        RecordInside(file, size, at + out->count * PICTURE_BOARD, 1, 2, "boards");
        if (data[at + out->count * PICTURE_BOARD] & 0x80) {
            break;
        }
        RecordInside(file, size, at + out->count * PICTURE_BOARD, 1, PICTURE_BOARD, "boards");
        out->count++;
    }
    out->places = places = sbk_pack_alloc(out->count * sizeof(*places));
    for (i = 0; i < out->count; i++) {
        from = data + at + i * PICTURE_BOARD;
        places[i].picture = sbk_rd16(from);
        places[i].frames = sbk_rd16(from + 2);
        places[i].shape = sbk_rd16(from + 4);
        places[i].bulk = sbk_rd16(from + 6);
        places[i].at = Vec3iRead(from + 8);
        if (places[i].shape >= out->shape_count) {
            conv_stop("file %d: board %d has shape %d of %d", file, i, places[i].shape, out->shape_count);
        }
    }
    sbk_pack_end(out);
}

/* two words, where the corners and where the spots lie, one behind the other */
static void RaceCornersConvert(s32 file) {
    const u8 *data;
    RaceCorners *out;
    Vec3i *spots;
    u32 size;
    u32 corners_at;
    u32 spots_at;
    s32 i;

    data = RecordBytes(file, 8, &size);
    corners_at = sbk_rd32(data);
    spots_at = sbk_rd32(data + 4);
    if (corners_at < 8 || spots_at <= corners_at || (spots_at - corners_at) % CORNER != 0 || spots_at >= size ||
        (size - spots_at) % SPOT != 0) {
        conv_stop("the race's corners lie at %u, the spots at %u of %u bytes", corners_at, spots_at, size);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->corner_count = (spots_at - corners_at) / CORNER;
    out->corners = CornersConvert(file, data, size, corners_at, out->corner_count);
    out->spot_count = (size - spots_at) / SPOT;
    out->spots = spots = sbk_pack_alloc(out->spot_count * sizeof(*spots));
    for (i = 0; i < out->spot_count; i++) {
        spots[i] = Vec3iRead(data + spots_at + i * SPOT);
    }
    sbk_pack_end(out);
}

/* the race's; or nothing but corners: four to a flash, 24 to a step of a bursting box */
void CornersFileConvert(s32 file) {
    const u8 *data;
    CornersFile *out;
    u32 size;
    u32 each;

    if (file == FILE_RACE_CORNERS) {
        RaceCornersConvert(file);
        return;
    }
    each = file == FILE_BOX_BURST_CORNERS ? 24 : 4;
    data = RecordBytes(file, CORNER, &size);
    if (size % (each * CORNER) != 0) {
        conv_stop("file %d of corners has %u bytes", file, size);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->count = size / CORNER;
    out->corners = CornersConvert(file, data, size, 0, out->count);
    sbk_pack_end(out);
}

/* coins, item boxes, lying items, target boards or picture boards */
void PlacesConvert(s32 file) {
    if (file >= FILE_COURSE_0_COINS && file <= FILE_COURSE_15_ITEM_BOXES) {
        if ((file - FILE_COURSE_0_COINS) & 1) {     /* the two take turns, course by course */
            BoxesConvert(file);
        } else {
            CoinsConvert(file);
        }
    } else if (file >= FILE_LYING_ITEMS_0 && file <= FILE_LYING_ITEMS_3) {
        LyingItemsConvert(file);
    } else if (file == FILE_TARGET_BOARDS) {
        TargetBoardsConvert(file);
    } else {
        PictureBoardsConvert(file);
    }
}

/* four words, where the row of each rider's number begins; a row goes on to the next one, and
 * some have the same */
void WaysConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    CourseWays *out;
    CourseWay *all;
    u32 size;
    u32 at;
    s32 count;
    s32 i;

    data = RecordBytes(file, 16 + WAY, &size);
    if (size % WAY != 0) {
        conv_stop("the ways of file %d have %u bytes", file, size);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    count = (size - 16) / WAY;
    all = sbk_pack_alloc(count * sizeof(*all));
    for (i = 0; i < count; i++) {
        from = data + 16 + i * WAY;
        all[i].way = from[0];
        all[i].start_lane = from[1];
        all[i].end_lane = from[2];
        all[i].deed = from[3];
    }
    for (i = 0; i < 4; i++) {
        at = sbk_rd32(data + i * 4);
        if (at < 16 || at >= size || (at & 3) != 0) {
            conv_stop("file %d: the ways of rider %d begin at %u of %u", file, i, at, size);
        }
        out->riders[i] = &all[(at - 16) / WAY];
    }
    sbk_pack_end(out);
}

/* paths one behind the other: how many points one has, then x and z of each; 0 ends them */
void TownPathsConvert(s32 file) {
    const u8 *data;
    TownPaths *out;
    const s16 **paths;
    s16 *path;
    u32 size;
    u32 at;
    s32 points;
    s32 i;
    s32 j;

    data = RecordBytes(file, 2, &size);
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    for (at = 0; at + 2 <= size && sbk_rd16(data + at) != 0; at += 2 + sbk_rd16(data + at) * 4) {
        RecordInside(file, size, at + 2, sbk_rd16(data + at), 4, "points of a path");
        out->count++;
    }
    out->paths = paths = sbk_pack_alloc(out->count * sizeof(*paths));
    at = 0;
    for (i = 0; i < out->count; i++) {
        points = sbk_rd16(data + at);
        paths[i] = path = sbk_pack_alloc((1 + points * 2) * sizeof(*path));
        for (j = 0; j < 1 + points * 2; j++) {
            path[j] = sbk_rd16(data + at + j * 2);
        }
        at += 2 + points * 4;
    }
    sbk_pack_end(out);
}
