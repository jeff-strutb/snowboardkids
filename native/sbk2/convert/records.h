/* records.h: the converters of the files that are neither models, their pictures nor
 * sound, and what they share. */
#ifndef CONVERT_RECORDS_H
#define CONVERT_RECORDS_H
#include "convert.h"

#define COUNT(a) (sizeof(a) / sizeof((a)[0]))

/* one file of each kind (conv_ground in ground.c goes through them all) */
void MotionsConvert(s32 file);          /* motions.c */
void MessagesConvert(s32 file);         /* texts.c */
void SongWordsConvert(s32 file);
void PlacesConvert(s32 file);           /* places.c */
void CornersFileConvert(s32 file);
void WaysConvert(s32 file);
void TownPathsConvert(s32 file);
void InputsConvert(s32 file);           /* inputs.c */
void SnapshotsConvert(s32 file);
void ScriptConvert(s32 file);           /* scripts.c */

/* the file's bytes; the build stops when there are fewer than least */
static inline const u8 *RecordBytes(s32 file, u32 least, u32 *size) {
    const u8 *data = conv_file(file, size);

    if (*size < least) {
        conv_stop("file %d has %u bytes, and %u are needed", file, *size, least);
    }
    return data;
}

/* count things of each bytes from at on have to lie in the file */
static inline void RecordInside(s32 file, u32 size, u32 at, u32 count, u32 each, const char *what) {
    if (at > size || count > (size - at) / each) {
        conv_stop("file %d: %u %s of %u bytes at %u do not fit in its %u bytes", file, count, what, each, at, size);
    }
}

static inline Vec3i Vec3iRead(const u8 *from) {
    Vec3i out = {(s32)sbk_rd32(from), (s32)sbk_rd32(from + 4), (s32)sbk_rd32(from + 8)};

    return out;
}

static inline Vec3s Vec3sRead(const u8 *from) {
    Vec3s out = {(s16)sbk_rd16(from), (s16)sbk_rd16(from + 2), (s16)sbk_rd16(from + 4)};

    return out;
}

#endif
