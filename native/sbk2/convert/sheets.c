/* sheets.c: the sprite sheets and the tiled pictures.
 *
 * A sheet is a word that is not looked at, the number of pictures, a record of 16 bytes for
 * each (where its texels lie, its palette, its width and height, its format and the size of
 * its texels), the palettes of 16 colours, and the texels, 4 or 8 bits each. */
#include "records.h"

#define HEAD 8                  /* bytes before the records */
#define PICTURE 0x10            /* bytes of a picture's record */
#define PALETTE 32              /* bytes of a palette of 16 colours */
#define WIDE 256                /* colours of a wide one */
#define TILE_HEAD 16
#define TILE 4                  /* bytes of a tile's record */

/* the only format the sheets have, and the two sizes, as their records name them; and the
 * format the shadow is drawn in (sbk_image.h) */
enum { FORMAT_INDEXED = 0, FORMAT_BRIGHTNESS = 4 };
enum { TEXELS_4 = 0, TEXELS_8 = 1 };

#define SHADE_SIDE 32           /* the riders' shadow is so wide and high */

/* a byte of a file; behind its end the texels are clear */
static u32 ByteAt(const u8 *data, u32 size, u32 at) {
    return at < size ? data[at] : 0;
}

static u32 TexelAt(const u8 *data, u32 size, u32 row, s32 x, s32 wide) {
    u32 byte;

    if (wide) {
        return ByteAt(data, size, row + x);
    }
    byte = ByteAt(data, size, row + (x >> 1));
    return (x & 1) ? byte & 0xF : byte >> 4;
}

/* A picture with the column and the row behind it, as the game loads it: one texel more
 * each way than it is wide and high. The row more is the texels that follow the picture.
 * The column more is the next row's first texel, but where the console's texture memory
 * had no room at a row's end for it (a row of 4-bit texels that fills its last 8 bytes)
 * the next row was loaded over it: read there, that row gives its ninth texel. */
static SbkImage *PictureMake(const u8 *data, u32 size, u32 texels, s32 width, s32 height, s32 wide) {
    SbkImage *image;
    u32 stride;
    u32 row;
    u8 *out;
    s32 x;
    s32 y;
    s32 loaded_over;

    if (width <= 0 || height <= 0 || (width & 1) || texels >= size) {
        conv_stop("a picture of %d by %d at %u in a file of %u bytes", width, height, texels, size);
    }
    stride = wide ? width : width >> 1;
    loaded_over = !wide && (stride & 7) == 0;
    image = sbk_image_new_indexed(width + 1, height + 1, !wide, NULL);
    out = image->idx;
    for (y = 0; y <= height; y++) {
        row = texels + y * stride;
        for (x = 0; x < width; x++) {
            *out++ = TexelAt(data, size, row, x, wide);
        }
        if (loaded_over && y < height) {
            *out++ = TexelAt(data, size, row + stride, 8, wide);
        } else {
            *out++ = TexelAt(data, size, row, width, wide);
        }
    }
    return image;
}

/* count palettes, of so many colours, one starting every 16 colours */
static SbkPalette *PalettesMake(const u8 *data, u32 size, u32 at, s32 count, s32 colours) {
    SbkPalette *palettes;
    SbkPalette *one;
    s32 i;
    s32 j;
    u32 place;

    palettes = sbk_pack_alloc(count * sizeof(SbkPalette));
    for (i = 0; i < count; i++) {
        one = sbk_palette_new(colours);
        for (j = 0; j < colours; j++) {
            place = at + i * PALETTE + j * 2;
            one->c[j] = sbk_rgba5551((ByteAt(data, size, place) << 8) | ByteAt(data, size, place + 1));
        }
        palettes[i] = *one;
    }
    return palettes;
}

/* where the texels that follow those at texels begin */
static u32 TexelsNext(const u8 *data, u32 size, s32 count, u32 texels) {
    u32 next;
    u32 other;
    s32 i;

    next = size;
    for (i = 0; i < count; i++) {
        other = sbk_rd32(data + HEAD + i * PICTURE);
        if (other > texels && other < next) {
            next = other;
        }
    }
    return next;
}

static void SheetConvert(s32 file) {
    const u8 *data;
    const u8 *record;
    SpriteSheet *out;
    SheetPicture *pictures;
    SheetPicture *picture;
    u32 size;
    u32 texels;
    u32 first_texels;
    u32 bytes;
    u32 room;
    u32 palettes_at;
    u32 texel_size;
    s32 highest;
    s32 any_wide;
    s32 i;
    s32 j;

    data = RecordBytes(file, HEAD + PICTURE, &size);
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->count = sbk_rd32(data + 4);
    RecordInside(file, size, HEAD, out->count, PICTURE, "pictures");
    palettes_at = HEAD + out->count * PICTURE;
    first_texels = size;
    for (i = 0; i < out->count; i++) {
        texels = sbk_rd32(data + HEAD + i * PICTURE);
        if (texels < first_texels) {
            first_texels = texels;
        }
    }
    if (out->count == 0 || first_texels <= palettes_at || (first_texels - palettes_at) % PALETTE != 0) {
        conv_stop("sheet %d has %d pictures and its palettes from %u to %u", file, out->count, palettes_at, first_texels);
    }
    out->palette_count = (first_texels - palettes_at) / PALETTE;
    out->palettes = PalettesMake(data, size, palettes_at, out->palette_count, 16);

    any_wide = 0;
    out->pictures = pictures = sbk_pack_alloc(out->count * sizeof(*pictures));
    for (i = 0; i < out->count; i++) {
        picture = &pictures[i];
        record = data + HEAD + i * PICTURE;
        texels = sbk_rd32(record);
        picture->palette = sbk_rd16(record + 4);
        picture->width = sbk_rd16(record + 6);
        picture->height = sbk_rd16(record + 8);
        texel_size = sbk_rd16(record + 0xC);
        if (sbk_rd16(record + 0xA) != FORMAT_INDEXED || texel_size > TEXELS_8) {
            conv_stop("sheet %d: picture %d has format %d and size %u", file, i, sbk_rd16(record + 0xA), texel_size);
        }
        picture->wide = texel_size == TEXELS_8;
        any_wide |= picture->wide;

        /* the texels of each lie close behind those of the one before (up to 7 bytes are
         * left between two) */
        bytes = picture->width * picture->height;
        if (!picture->wide) {
            bytes >>= 1;
        }
        room = TexelsNext(data, size, out->count, texels) - texels;
        if (texels >= size || room < bytes || room >= bytes + 8) {
            conv_stop("sheet %d: picture %d of %d by %d has %u bytes", file, i, picture->width, picture->height, room);
        }
        highest = 0;
        if (picture->wide) {
            for (j = 0; j < (s32)bytes; j++) {
                if (data[texels + j] > highest) {
                    highest = data[texels + j];
                }
            }
        }
        if (picture->palette * 16 + highest >= out->palette_count * 16) {
            conv_stop("sheet %d: picture %d has palette %d of %d", file, i, picture->palette, out->palette_count);
        }
        picture->image = PictureMake(data, size, texels, picture->width, picture->height, picture->wide);
    }
    if (any_wide) {
        /* from every palette on; the last ones run on into the texels, as on the console */
        out->wide = PalettesMake(data, size, palettes_at, out->palette_count, WIDE);
    }

    /* the riders' shadow is the first of these, its texels read as brightness */
    if (file == FILE_EFFECT_SPRITES) {
        if (pictures[0].width != SHADE_SIDE || pictures[0].height != SHADE_SIDE || pictures[0].wide) {
            conv_stop("the riders' shadow is %d by %d", pictures[0].width, pictures[0].height);
        }
        out->shade = sbk_image_n64(FORMAT_BRIGHTNESS, TEXELS_4, SHADE_SIDE, SHADE_SIDE, SHADE_SIDE / 2, 0,
                                   data + sbk_rd32(data + HEAD), NULL);
    }
    sbk_pack_end(out);
}

/* A tiled picture is a header (columns and rows in halfwords, a tile's width and height in
 * bytes, then in halfwords whether it has 256 colours, how many kinds of tile, where the
 * map, the palettes and the texels lie), the kinds from 0 on, and those three. The pictures
 * lie one behind the other and are named from 1. */
static void TilesConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    TileMapFile *out;
    const SbkImage **pictures;
    Tile *tiles;
    const Tile *tile;
    u16 *map;
    u32 size;
    u32 map_at;
    u32 palettes_at;
    u32 texels_at;
    u32 bytes;
    s32 full;
    s32 places;
    s32 sixteens;
    s32 i;

    data = RecordBytes(file, TILE_HEAD, &size);
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->columns = sbk_rd16(data);
    out->rows = sbk_rd16(data + 2);
    out->tile_width = data[4];
    out->tile_height = data[5];
    full = sbk_rd16(data + 6);
    out->tile_count = sbk_rd16(data + 8);
    map_at = sbk_rd16(data + 0xA);
    palettes_at = sbk_rd16(data + 0xC);
    texels_at = sbk_rd16(data + 0xE);
    places = out->columns * out->rows;
    if (places == 0 || (out->tile_width != 16 && out->tile_width != 32) || out->tile_height != out->tile_width || full > 1 ||
        (u32)(TILE_HEAD + out->tile_count * TILE) > map_at || map_at + places * 2 > palettes_at ||
        palettes_at >= texels_at || (texels_at - palettes_at) % PALETTE != 0 || texels_at >= size) {
        conv_stop("file %d is not a tiled picture", file);
    }
    out->wide = full;
    bytes = out->tile_width * out->tile_height;
    if (!out->wide) {
        bytes >>= 1;
    }
    if ((size - texels_at) % bytes != 0) {
        conv_stop("tiled picture %d has %u bytes of texels, and %u to a tile", file, size - texels_at, bytes);
    }
    out->picture_count = (size - texels_at) / bytes;
    out->pictures = pictures = sbk_pack_alloc(out->picture_count * sizeof(*pictures));
    for (i = 0; i < out->picture_count; i++) {
        pictures[i] = PictureMake(data, size, texels_at + i * bytes, out->tile_width, out->tile_height, out->wide);
    }

    sixteens = (texels_at - palettes_at) / PALETTE;
    out->palette_count = out->wide ? sixteens - (WIDE / 16 - 1) : sixteens;
    if (out->palette_count <= 0) {
        conv_stop("tiled picture %d has %d colours", file, sixteens * 16);
    }
    out->palettes = PalettesMake(data, size, palettes_at, out->palette_count, out->wide ? WIDE : 16);

    out->tiles = tiles = sbk_pack_alloc(out->tile_count * sizeof(*tiles));
    for (i = 0; i < out->tile_count; i++) {
        from = data + TILE_HEAD + i * TILE;
        tiles[i].picture = sbk_rd16(from);
        tiles[i].palette = from[2];
        tiles[i].turn = from[3];
    }
    out->map = map = sbk_pack_alloc(places * sizeof(*map));
    for (i = 0; i < places; i++) {
        map[i] = sbk_rd16(data + map_at + i * 2);
        if (map[i] >= out->tile_count) {
            conv_stop("tiled picture %d shows tile %d of %d", file, map[i], out->tile_count);
        }
        /* tile 0 is nothing; one the map does not show may name no picture */
        tile = &tiles[map[i]];
        if (map[i] != 0 && (tile->picture < 1 || tile->picture > out->picture_count || tile->palette >= out->palette_count)) {
            conv_stop("tiled picture %d shows tile %d, with picture %d and palette %d", file, map[i], tile->picture, tile->palette);
        }
    }
    sbk_pack_end(out);
}

void conv_sheets(void) {
    s32 file;

    for (file = FILE_NONE + 1; file < FILES; file++) {
        switch (conv_file_kind(file)) {
        case KIND_SHEET: SheetConvert(file); break;
        case KIND_TILES: TilesConvert(file); break;
        default: break;
        }
    }
}
