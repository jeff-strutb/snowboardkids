/* ground.c: the grounds of the courses. A file is three rows, each with its count before it
 * in a halfword: the points, the triangles, the cells. Also the way through all files that
 * are neither models, pictures nor sound. */
#include "records.h"
#include "race.h"

#define POINT 6                 /* bytes of each on the cartridge */
#define TRIANGLE 8
#define CELL 0x24

/* a row's count, and where the row begins */
static s32 RowCount(s32 file, const u8 *data, u32 size, u32 *at, u32 each, const char *what) {
    s32 count;

    RecordInside(file, size, *at, 1, 2, "counts");
    count = sbk_rd16(data + *at);
    *at += 2;
    RecordInside(file, size, *at, count, each, what);
    if (count == 0) {
        conv_stop("ground %d has no %s", file, what);
    }
    return count;
}

static void GroundConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    GroundFile *out;
    Vec3s *points;
    GroundTriangle *triangles;
    GroundCell *cells;
    GroundCell *cell;
    u32 size;
    u32 at;
    s32 i;
    s32 j;

    data = RecordBytes(file, 6, &size);
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    at = 0;

    out->point_count = RowCount(file, data, size, &at, POINT, "points");
    out->points = points = sbk_pack_alloc(out->point_count * sizeof(*points));
    for (i = 0; i < out->point_count; i++) {
        points[i] = Vec3sRead(data + at);
        at += POINT;
    }

    out->triangle_count = RowCount(file, data, size, &at, TRIANGLE, "triangles");
    out->triangles = triangles = sbk_pack_alloc(out->triangle_count * sizeof(*triangles));
    for (i = 0; i < out->triangle_count; i++) {
        from = data + at;
        triangles[i].a = sbk_rd16(from);
        triangles[i].b = sbk_rd16(from + 2);
        triangles[i].c = sbk_rd16(from + 4);
        triangles[i].flags = from[6];
        triangles[i].mark = from[7];
        if (triangles[i].a >= out->point_count || triangles[i].b >= out->point_count || triangles[i].c >= out->point_count) {
            conv_stop("ground %d: triangle %d has a corner behind the %d points", file, i, out->point_count);
        }
        at += TRIANGLE;
    }

    out->cell_count = RowCount(file, data, size, &at, CELL, "cells");
    out->cells = cells = sbk_pack_alloc(out->cell_count * sizeof(*cells));
    for (i = 0; i < out->cell_count; i++) {
        from = data + at;
        cell = &cells[i];
        for (j = 0; j < 4; j++) {
            cell->next[j] = sbk_rd16(from + j * 2);
            if (cell->next[j] >= out->cell_count) {
                conv_stop("ground %d: cell %d leads to %d of %d", file, i, cell->next[j], out->cell_count);
            }
        }
        cell->pad08 = sbk_rd16(from + 0x08);
        cell->left = sbk_rd16(from + 0x0A);
        cell->floor = sbk_rd16(from + 0x0C);
        cell->floor_count = sbk_rd16(from + 0x0E);
        cell->roof = sbk_rd16(from + 0x10);
        cell->roof_count = sbk_rd16(from + 0x12);
        cell->a = sbk_rd16(from + 0x14);
        cell->middle_0 = sbk_rd16(from + 0x16);
        cell->b = sbk_rd16(from + 0x18);
        cell->c = sbk_rd16(from + 0x1A);
        cell->middle_1 = sbk_rd16(from + 0x1C);
        cell->d = sbk_rd16(from + 0x1E);
        cell->pad20[0] = sbk_rd16(from + 0x20);
        cell->pad20[1] = sbk_rd16(from + 0x22);
        if (cell->floor + cell->floor_count > out->triangle_count || cell->roof + cell->roof_count > out->triangle_count) {
            conv_stop("ground %d: cell %d has triangles behind the last", file, i);
        }
        if (cell->a >= out->point_count || cell->middle_0 >= out->point_count || cell->b >= out->point_count ||
            cell->c >= out->point_count || cell->middle_1 >= out->point_count || cell->d >= out->point_count) {
            conv_stop("ground %d: cell %d has a corner behind the %d points", file, i, out->point_count);
        }
        at += CELL;
    }
    if (at != size) {
        conv_stop("ground %d ends at %u and has %u bytes", file, at, size);
    }
    sbk_pack_end(out);
}

void conv_ground(void) {
    s32 file;

    for (file = FILE_NONE + 1; file < FILES; file++) {
        switch (conv_file_kind(file)) {
        case KIND_GROUND: GroundConvert(file); break;
        case KIND_PLACES: PlacesConvert(file); break;
        case KIND_WAYS: WaysConvert(file); break;
        case KIND_INPUTS: InputsConvert(file); break;
        case KIND_SNAPSHOTS: SnapshotsConvert(file); break;
        case KIND_MOTIONS: MotionsConvert(file); break;
        case KIND_CORNERS: CornersFileConvert(file); break;
        case KIND_PATHS: TownPathsConvert(file); break;
        case KIND_MESSAGES: MessagesConvert(file); break;
        case KIND_TIMES: SongWordsConvert(file); break;
        case KIND_SCRIPT: ScriptConvert(file); break;
        default: break;         /* models.c, sheets.c and sounds.c have the rest */
        }
    }
}
