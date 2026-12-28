/* convert.h: the build's converter: the cartridge's data made into the game's own
 * native records, once, when the game is built (snowboardkids2 --convert). Nothing
 * here is part of play.
 *
 * A file's record and all it points at are allocated from the pack between
 * sbk_pack_begin(file) and sbk_pack_end(record), file being its FileId. */
#ifndef CONVERT_H
#define CONVERT_H
#include <stdio.h>
#include <string.h>
#include "sbk2.h"
#include "files.h"
#include "sbk_core.h"
#include "pack.h"

/* ---- the files (convert/files.c) ------------------------------------------------- */

/* what a file is (tools/files.py) */
enum {
/* files.py: from here */
    KIND_SHAPES,              /* the shapes of models: display lists and their vertices */
    KIND_PICTURES,            /* the models' pictures, and most of their vertices */
    KIND_PAINT,               /* the paint of a snowboard */
    KIND_SHEET,               /* sprite sheets, letters among them */
    KIND_TILES,               /* tiled pictures */
    KIND_GROUND,              /* the ground of a course */
    KIND_PLACES,              /* where things stand on a course: ITEM_BOXES, COINS, LYING_ITEMS, PICTURE_BOARDS, TARGET_BOARDS */
    KIND_WAYS,                /* the ways computer riders take */
    KIND_INPUTS,              /* recorded inputs */
    KIND_SNAPSHOTS,           /* the riders at each cut of the race's intro */
    KIND_MOTIONS,             /* motions of riders and actors */
    KIND_CORNERS,             /* rows of vertices */
    KIND_PATHS,               /* the paths of the town's people */
    KIND_MESSAGES,            /* texts */
    KIND_TIMES,               /* the words of the credits song */
    KIND_SCRIPT,              /* cutscenes */
    KIND_BANK,                /* the banks of waves */
    KIND_SONG,                /* songs */
    KIND_WAVES,               /* the waves' bytes, for the build alone (conv_file) */
    KIND_UNUSED,              /* nothing in the game loads them; they have no record */
/* files.py: to here */
    KINDS
};

/* a file's bytes as they lay in the console's memory (unpacked), and how many; kept for
 * the converter's whole run */
const u8 *conv_file(s32 file, u32 *size);
s32 conv_file_kind(s32 file);
/* the file that starts at a place of the cartridge: what a table's RawFile or PackedFile
 * means. 0 gives FILE_NONE; the build ends at a place where none starts */
s32 conv_file_at(u32 start);
/* the build ends here: the cartridge holds something the converter does not know */
void conv_stop(const char *format, ...) __attribute__((noreturn, format(printf, 1, 2)));

/* convert/unpack.c: packed bytes, unpacked to size bytes; the memory is the converter's own */
u8 *conv_unpack(const u8 *packed, u32 packed_size, u32 size);

/* ---- each kind of file ------------------------------------------------------------ */

/* All files of a kind. conv_models comes first: the program's data points into the models.
 * Then sbk_lift fills the program's data, then the rest. */
void conv_models(void);         /* models.c: shapes, pictures, paint */
void conv_sheets(void);         /* sheets.c: sprite sheets and tiled pictures */
void conv_program(void);        /* program.c: whether all that is CONVERTED has been set */
void conv_ground(void);         /* ground.c: grounds, places, ways, motions, inputs, texts, scripts */
void conv_sounds(void);         /* sounds.c: the wave banks and the songs */

/* ---- drawing (models.c, lists.c) -------------------------------------------------- */

/* What an address in the program's data that names a shapes file (0x01......) is natively.
 * The symbol's address and the pointer's offset in it say which file is meant (models.c
 * knows every table of lists). kind is what the pointer is declared to point at. NULL for
 * a list no model ever draws. */
enum { CONV_GFX, CONV_VTX, CONV_IMAGE, CONV_PALETTE };
void *conv_segment_pointer(u32 symbol, u32 offset, u32 value, int kind);

/* A display list in the program's data, count commands of two words each, made native
 * in place of as many: pictures it loads become bindings, what is left over is GX_NOP.
 * The addresses in it are the program's own (sbk_data_ptr), or vertices its user names
 * (segment 2: gxVertices). */
void conv_program_list(Gfx *out, u32 address, s32 count);

/* (lists.c) The files the lists converted from here on are of: shapes, and the pictures
 * drawn with them. FILE_NONE twice: the program's own. */
void conv_lists_begin(s32 shapes, s32 pictures);
/* a list of the shapes' file, by its address in it, and all it calls, from the pack */
Gfx *conv_list(u32 address);

/* A snowboard's paint is one picture and its palette, the same way in all of them. The
 * lists of the boards name them by index: picture 0, palette 0 of the paint's PicturesFile. */
#define PAINT_WIDTH 64
#define PAINT_HEIGHT 64
#define PAINT_PALETTE 0x800     /* where its 16 colours lie, behind the texels of 4 bits */
#define PAINT_SIZE 0x820

/* the conversion cannot go on, for a reason already said on stderr (os/pack.c) */
void sbk_convert_stop(void) __attribute__((noreturn));
#endif
