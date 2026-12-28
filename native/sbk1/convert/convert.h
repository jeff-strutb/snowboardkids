/* convert.h: the build's converter: the cartridge's data made into the game's own
 * native records, once, when the game is built (snowboardkids --convert). Nothing
 * here is part of play.
 *
 * A file's record and all it points at are allocated from the pack between
 * sbk_pack_begin(file) and sbk_pack_end(record), file being its FileId. */
#ifndef CONVERT_H
#define CONVERT_H
#include "sbk.h"
#include "sbk_core.h"
#include "pack.h"

/* convert/files.c: a file's bytes as they lay in the console's memory (unpacked), and
 * how many; kept for the converter's whole run */
const u8 *conv_file(s32 file, u32 *size);
/* the build ends here: the cartridge holds something the converter does not know */
void conv_stop(const char *format, ...) __attribute__((noreturn, format(printf, 1, 2)));

/* convert/unpack.c: packed bytes as they are unpacked; the memory is the converter's own */
u8 *conv_unpack(const u8 *packed, u32 packed_size, u32 *size);

/* Each kind of file, all of them. conv_models comes first: the program's data points
 * into the models. Then sbk_lift fills the program's data, then the rest. */
void conv_models(void);         /* models.c: the models, their pictures, models.h's lists */
void conv_sheets(void);         /* sheets.c: sprite sheets and tiled pictures */
void conv_program(void);        /* program.c: models.h's palettes and what else is CONVERTED */
void conv_ground(void);         /* ground.c: grounds, motions, recorded inputs */
void conv_sounds(void);         /* sounds.c: the wave bank and the songs */

/* What an address in the program's data that names a model file (0x02......) or a
 * pictures file (0x03......) is natively. The symbol's address and the pointer's
 * offset in it say which file is meant (models.c has the table). kind is what the
 * pointer is declared to point at. */
enum { CONV_GFX, CONV_VTX, CONV_IMAGE, CONV_PALETTE };
void *conv_segment_pointer(u32 symbol, u32 offset, u32 value, int kind);

/* A display list in the program's data, count commands of two words each, made native
 * in place of as many: pictures it loads become bindings, what is left over is GX_NOP.
 * The addresses in it are the program's own (sbk_data_ptr). */
void conv_program_list(Gfx *out, u32 address, s32 count);

/* (lists.c) the same for a list of a model file: its commands and all it calls, from
 * the pack; the model's and the pictures file's bytes are given */
Gfx *conv_list(const u8 *model, u32 model_size, const u8 *pictures, u32 pictures_size, u32 offset);
/* ... and count vertices of the model file, one behind the other */
Vtx *conv_vertices(const u8 *model, u32 model_size, const u8 *pictures, u32 pictures_size, u32 offset, s32 count);

/* the conversion cannot go on, for a reason already said on stderr (os/pack.c) */
void sbk_convert_stop(void) __attribute__((noreturn));
#endif
