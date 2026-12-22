/* sheets.c: the sprite sheets and the tiled pictures.
 *
 * A sheet is a word that is not looked at, the number of sprites, a record of 8 bytes for
 * each (where its texels lie, its palette, its width and height), the palettes of 16
 * colours, and the texels, 4 or 8 bits each. Which it is the file does not say: the game
 * knows it for each sprite it draws. */
#include "convert.h"

#define COUNT(a) (sizeof(a) / sizeof((a)[0]))
#define RECORD 8                /* bytes of a sprite's record */
#define PALETTE 32              /* bytes of a palette of 16 colours */
#define WIDE 256                /* colours of a wide one */
#define TILE_HEADER 16

/* The sheets, and the sprites in each that the game draws with 256 colours
 * (SheetSpriteDrawFull, SheetSpriteDrawInWindow, SpriteDrawFullPalette, the crossfade). */
typedef struct Sheet {
    s32 file;
    s32 first_wide;
    s32 last_wide;              /* below the first when there are none */
} Sheet;

#define NO_WIDE 0, -1

static const Sheet sheets[] = {
    {FILE_REWARD_WORDS, NO_WIDE},
    {FILE_EFFECT_SPRITES, NO_WIDE},
    {FILE_COURSE_0_SPRITES + 0, NO_WIDE},
    {FILE_COURSE_0_SPRITES + 1, NO_WIDE},
    {FILE_COURSE_0_SPRITES + 2, NO_WIDE},
    {FILE_COURSE_0_SPRITES + 3, NO_WIDE},
    {FILE_COURSE_0_SPRITES + 4, NO_WIDE},
    {FILE_COURSE_0_SPRITES + 5, NO_WIDE},
    {FILE_COURSE_0_SPRITES + 6, NO_WIDE},
    {FILE_COURSE_0_SPRITES + 8, NO_WIDE},   /* course 7 has none */
    {FILE_COURSE_0_SPRITES + 9, NO_WIDE},
    {FILE_BOARD_DESIGNS, NO_WIDE},
    {FILE_OPTION_LABELS, NO_WIDE},
    {FILE_SMALL_LETTERS, NO_WIDE},
    {FILE_SHOT_SPRITES, NO_WIDE},
    {FILE_PANEL_SPRITES, 65, 71},           /* the riders in the standings */
    {FILE_BIG_LETTERS, NO_WIDE},
    {FILE_NARROW_LETTERS, NO_WIDE},
    {FILE_MENU_WINDOWS, 55, 66},            /* the faces */
    {FILE_MAIN_MENU_SPRITES, 59, 394},      /* the pictures of the courses, in tiles */
    {FILE_BOARD_MENU_SPRITES, NO_WIDE},
    {FILE_SKILL_MENU_PICTURES, 0, 62},
    {FILE_SHOP_SPRITES, 26, 95},            /* the shop and its riders */
    {FILE_SNOWFLAKE_SPRITES, NO_WIDE},
    {FILE_TITLE_SPRITES, NO_WIDE},
    {FILE_PAK_NOTES_SPRITES, NO_WIDE},
    {FILE_ENDING_SPRITES, NO_WIDE},
    {FILE_MESSAGE_WINDOW, NO_WIDE},
};

typedef struct TileFile {
    s32 file;
    s32 wide;                   /* its tiles have 256 colours */
} TileFile;

static const TileFile tile_files[] = {
    {FILE_MENU_BACKGROUND, 0},
    {FILE_TITLE_BACKGROUND, 1},
    {FILE_PAK_NOTES_BACKGROUND, 0},
    {FILE_ENDING_BACKDROP, 1},
    {FILE_ENDING_FRONT, 0},
    {FILE_FIRST_LOGO, 1},
    {FILE_SECOND_LOGO, 1},
};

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
        conv_stop("a sprite of %d by %d at %u in a file of %u bytes", width, height, texels, size);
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

static void SheetConvert(const Sheet *sheet) {
    const u8 *data;
    const u8 *record;
    SpriteSheet *out;
    Sprite *sprites;
    u32 size;
    u32 texels;
    u32 first_texels;
    u32 next;
    u32 bytes;
    u32 room;
    u32 palettes_at;
    u32 highest;
    s32 count;
    s32 width;
    s32 height;
    s32 wide;
    s32 i;
    s32 j;

    data = conv_file(sheet->file, &size);
    if (size < 8) {
        conv_stop("sheet %d has %u bytes", sheet->file, size);
    }
    count = sbk_rd32(data + 4);
    if (count <= 0 || (u32)count > (size - 8) / RECORD || sheet->last_wide >= count) {
        conv_stop("sheet %d has %d sprites", sheet->file, count);
    }
    palettes_at = 8 + count * RECORD;
    first_texels = size;
    for (i = 0; i < count; i++) {
        texels = sbk_rd32(data + 8 + i * RECORD);
        if (texels < first_texels) {
            first_texels = texels;
        }
    }
    if (first_texels <= palettes_at || (first_texels - palettes_at) % PALETTE != 0) {
        conv_stop("sheet %d has its palettes from %u to %u", sheet->file, palettes_at, first_texels);
    }

    sbk_pack_begin(sheet->file);
    out = sbk_pack_alloc(sizeof(*out));
    out->count = count;
    out->palette_count = (first_texels - palettes_at) / PALETTE;
    out->sprites = sprites = sbk_pack_alloc(count * sizeof(Sprite));
    out->palettes = PalettesMake(data, size, palettes_at, out->palette_count, 16);
    if (sheet->last_wide >= sheet->first_wide) {
        /* from every palette on; the last ones run on into the texels, as on the console */
        out->wide = PalettesMake(data, size, palettes_at, out->palette_count, WIDE);
    }
    for (i = 0; i < count; i++) {
        record = data + 8 + i * RECORD;
        texels = sbk_rd32(record);
        sprites[i].palette = sbk_rd16(record + 4);
        sprites[i].width = width = record[6];
        sprites[i].height = height = record[7];
        wide = i >= sheet->first_wide && i <= sheet->last_wide;
        if (sprites[i].palette >= out->palette_count) {
            conv_stop("sheet %d: sprite %d has palette %d of %d", sheet->file, i, sprites[i].palette, out->palette_count);
        }

        /* the texels of each lie close behind those of the one before (up to 7 bytes are
         * left between two): that shows how many bits a texel has */
        bytes = wide ? width * height : (width * height) >> 1;
        next = size;
        for (j = 0; j < count; j++) {
            room = sbk_rd32(data + 8 + j * RECORD);
            if (room > texels && room < next) {
                next = room;
            }
        }
        room = next - texels;
        if (texels >= size || room < bytes || (!wide && i != count - 1 && room >= bytes + 8)) {
            conv_stop("sheet %d: sprite %d of %d by %d has %u bytes", sheet->file, i, width, height, room);
        }
        if (wide) {
            highest = 0;
            for (j = 0; j < (s32)bytes; j++) {
                if (data[texels + j] > highest) {
                    highest = data[texels + j];
                }
            }
            if (palettes_at + sprites[i].palette * PALETTE + highest * 2 + 2 > size) {
                conv_stop("sheet %d: sprite %d has colours behind the file's end", sheet->file, i);
            }
        }

        /* the boards bind a design as 64 by 64, whatever its record says */
        if (sheet->file == FILE_BOARD_DESIGNS) {
            if (width != 64 || height > 64) {
                conv_stop("board design %d is %d by %d", i, width, height);
            }
            height = 64;
        }
        sprites[i].image = PictureMake(data, size, texels, width, height, wide);
    }
    sbk_pack_end(out);
}

/* A tiled picture is a header of halfwords (columns, rows, a tile's width and height, how
 * many kinds of tile, where the map, the palettes and the texels lie), the kinds from 0 on,
 * and those three. The pictures lie one behind the other and are named from 1. */
static void TilesConvert(const TileFile *tiles) {
    const u8 *data;
    const u8 *from;
    TileMapFile *out;
    const SbkImage **pictures;
    Tile *kinds;
    const Tile *kind;
    s16 *map;
    u32 size;
    u32 map_at;
    u32 palettes_at;
    u32 texels_at;
    u32 bytes;
    s32 kind_count;
    s32 places;
    s32 i;

    data = conv_file(tiles->file, &size);
    if (size < TILE_HEADER) {
        conv_stop("tiled picture %d has %u bytes", tiles->file, size);
    }
    sbk_pack_begin(tiles->file);
    out = sbk_pack_alloc(sizeof(*out));
    out->columns = sbk_rd16(data);
    out->rows = sbk_rd16(data + 2);
    out->tile_width = sbk_rd16(data + 4);
    out->tile_height = sbk_rd16(data + 6);
    kind_count = sbk_rd16(data + 8);
    map_at = sbk_rd16(data + 0xA);
    palettes_at = sbk_rd16(data + 0xC);
    texels_at = sbk_rd16(data + 0xE);
    places = out->columns * out->rows;
    if (out->columns <= 0 || out->rows <= 0 || (out->tile_width != 16 && out->tile_width != 32) || out->tile_height <= 0 ||
        (u32)(TILE_HEADER + kind_count * 4) > map_at || map_at + places * 2 > palettes_at ||
        palettes_at >= texels_at || (texels_at - palettes_at) % PALETTE != 0 || texels_at >= size) {
        conv_stop("file %d is not a tiled picture", tiles->file);
    }
    bytes = out->tile_width * out->tile_height;
    if (!tiles->wide) {
        bytes >>= 1;
    }
    if ((size - texels_at) % bytes != 0) {
        conv_stop("tiled picture %d has %u bytes of texels, and %u to a tile", tiles->file, size - texels_at, bytes);
    }
    out->picture_count = (size - texels_at) / bytes;
    pictures = sbk_pack_alloc(out->picture_count * sizeof(*pictures));
    for (i = 0; i < out->picture_count; i++) {
        pictures[i] = PictureMake(data, size, texels_at + i * bytes, out->tile_width, out->tile_height, tiles->wide);
    }
    out->pictures = pictures;
    out->palette_count = (texels_at - palettes_at) / PALETTE;
    out->palettes = PalettesMake(data, size, palettes_at, out->palette_count, 16);
    out->map = map = sbk_pack_alloc(places * sizeof(s16));
    for (i = 0; i < places; i++) {
        map[i] = sbk_rd16(data + map_at + i * 2);
        if (map[i] < 0 || map[i] >= kind_count) {
            conv_stop("tiled picture %d shows tile %d of %d", tiles->file, map[i], kind_count);
        }
    }
    out->tiles = kinds = sbk_pack_alloc(kind_count * sizeof(Tile));
    for (i = 0; i < kind_count; i++) {
        from = data + TILE_HEADER + i * 4;
        kinds[i].picture = sbk_rd16(from);
        kinds[i].palette = from[2];
        kinds[i].turn = from[3];
    }
    /* a kind the map does not show may name no picture (file 72 has such ones) */
    for (i = 0; i < places; i++) {
        kind = &kinds[map[i]];
        if (map[i] != 0 && (kind->picture < 1 || kind->picture > out->picture_count ||
                            kind->palette + (tiles->wide ? 16 : 1) > out->palette_count)) {
            conv_stop("tiled picture %d shows tile %d, with picture %d and palette %d", tiles->file, map[i], kind->picture, kind->palette);
        }
    }
    sbk_pack_end(out);
}

void conv_sheets(void) {
    u32 i;

    for (i = 0; i < COUNT(sheets); i++) {
        SheetConvert(&sheets[i]);
    }
    for (i = 0; i < COUNT(tile_files); i++) {
        TilesConvert(&tile_files[i]);
    }
}
