/* lists.c: the cartridge's display lists made native (include/gbi.h).
 *
 * A command there is two words, those of F3DEX2: a triangle names its vertices by twice
 * their slot, the geometry's modes are cleared and set by one command. Most commands have
 * a native one of the same meaning. The handful that load a picture become one binding:
 * where they get to before something is drawn is what counts, so the state they build up
 * is followed and the binding made when it is needed.
 *
 * A list that draws with the picture its caller has bound loads none of its own and gets
 * no binding. An address is in the shapes' file (segment 1), in the file of its pictures
 * (segment 2; the vertices lie there too), in a snowboard's paint (segment 3), or the
 * program's own. The paint is chosen in play, so what is taken from it is named by index.
 * build-notes/models.md says what the drawer makes of it. */
#include <stdlib.h>
#include "convert.h"

#define SEGMENT_SHAPES 1
#define SEGMENT_PICTURES 2
#define SEGMENT_PAINT 3
#define PROGRAM 0x80000000u
#define VERTEX 16               /* bytes of one on the cartridge */
#define SLOTS 32                /* of the vertices loaded */
#define TILES 8
#define PALETTE_MEMORY 0x100    /* the half of the texture memory the palettes lie in, in words of 8 bytes */
#define NOT_LOADED 0xFFFFFFFFu

/* the commands' names, by their first byte */
enum {
    OP_NONE = 0x00, OP_VTX = 0x01, OP_CULL = 0x03, OP_BRANCH_Z = 0x04, OP_TRI1 = 0x05, OP_TRI2 = 0x06,
    OP_NOT_KNOWN_0B = 0x0B,
    OP_TEXTURE = 0xD7, OP_GEOMETRY = 0xD9, OP_LIST = 0xDE, OP_END = 0xDF, OP_BRANCH_LIST = 0xE1,
    OP_OTHERMODE_L = 0xE2, OP_OTHERMODE_H = 0xE3,
    OP_LOAD_SYNC = 0xE6, OP_PIPE_SYNC = 0xE7, OP_TILE_SYNC = 0xE8,
    OP_KEY_GB = 0xEA, OP_KEY_R = 0xEB, OP_CONVERT = 0xEC, OP_SET_PRIM_DEPTH = 0xEE,
    OP_LOAD_PALETTE = 0xF0, OP_TILE_SIZE = 0xF2, OP_LOAD_BLOCK = 0xF3, OP_LOAD_TILE = 0xF4,
    OP_SET_TILE = 0xF5, OP_FILL_COLOUR = 0xF7, OP_FOG_COLOUR = 0xF8, OP_BLEND_COLOUR = 0xF9, OP_PRIM_COLOUR = 0xFA,
    OP_ENV_COLOUR = 0xFB, OP_COMBINE = 0xFC, OP_SET_IMAGE = 0xFD
};

/* A rider in the race has three lists for each part, for near, farther and far. A list that
 * chooses among them loads one vertex and goes on in the first whose depth it is not past.
 * The depth of the last lies behind the far end of every view the game has. */
#define DEPTH_ALL 0x03FF0000u   /* the far end's: 1023, 16.16 */
#define DEPTH_LAST 0x03FE0000u  /* the greatest a vertex in sight gets: 1022 */


/* The file the lists of the moment are from. What has been converted of it is kept, so
 * that a list called twice, or the same vertices, are there once. */
typedef struct Made {
    u32 address;                /* with its segment */
    s32 count;                  /* vertices */
    void *native;
} Made;

typedef struct MadeList {
    Made *made;
    s32 count;
    s32 room;
} MadeList;

static struct {
    const u8 *shapes;
    u32 shapes_size;
    const u8 *pictures;
    u32 pictures_size;
    MadeList lists;
    MadeList vertices;
} file;

/* the texture commands' state, as one list builds it up */
typedef struct TextureTile {
    s32 set;                    /* a tile command of this list has set it */
    s32 format;
    s32 size;
    u32 line;                   /* of a row in the texture memory, words of 8 bytes */
    u32 memory;                 /* where it lies there */
    u32 palette;
    u32 wrap_s, wrap_t, mask_s, mask_t, shift_s, shift_t;
    s32 sized;
    u32 s0, t0, s1, t1;         /* quarter texels */
    s32 changed;                /* since its binding was made */
} TextureTile;

typedef struct TextureState {
    u32 image;                  /* the picture named last, */
    s32 image_size;             /* its texels' size */
    u32 image_width;            /* and its width in them */
    TextureTile tile[TILES];
    u32 loaded;                 /* the address of what was loaded last, NOT_LOADED for nothing */
    u32 loaded_memory;          /* and where to */
    u32 loaded_bytes;
    u32 loaded_pitch;           /* a row's bytes; 0: loaded in one piece, the tile's line */
    u32 loaded_dxt;             /* in one piece: 0x800 over the words of a row, rounded up */
    u32 colours;                /* the address of the palette loaded last, NOT_LOADED for none */
    u32 colours_first;          /* the place of its first colour, */
    u32 colours_count;          /* and how many it has */
} TextureState;

/* what is being written */
typedef struct Output {
    Gfx *list;
    s32 count;
    s32 room;
    s32 fixed;                  /* the room may not grow */
    u32 address;                /* of the list, for messages */
    u32 branch;                 /* the list the next OP_BRANCH_Z goes on in, 0 for none */
} Output;

static void Put(Output *out, u32 op, u32 x, u32 y, u32 z, u32 a, u32 b, const void *p) {
    Gfx *g;

    if (out->count == out->room) {
        if (out->fixed) {
            conv_stop("list %08X does not fit in its own place", out->address);
        }
        out->room = out->room == 0 ? 256 : out->room * 2;
        out->list = realloc(out->list, out->room * sizeof(Gfx));
        if (out->list == NULL) {
            conv_stop("out of memory");
        }
    }
    g = &out->list[out->count++];
    memset(g, 0, sizeof(*g));
    g->op = op;
    g->x = x;
    g->y = y;
    g->z = z;
    g->a = a;
    g->b = b;
    g->p = p;
}

static void *MadeFind(const MadeList *list, u32 address, s32 count) {
    s32 i;

    for (i = 0; i < list->count; i++) {
        if (list->made[i].address == address && list->made[i].count == count) {
            return list->made[i].native;
        }
    }
    return NULL;
}

static void MadeAdd(MadeList *list, u32 address, s32 count, void *native) {
    if (list->count == list->room) {
        list->room = list->room == 0 ? 256 : list->room * 2;
        list->made = realloc(list->made, list->room * sizeof(Made));
        if (list->made == NULL) {
            conv_stop("out of memory");
        }
    }
    list->made[list->count].address = address;
    list->made[list->count].count = count;
    list->made[list->count].native = native;
    list->count++;
}

/* The bytes an address of a list names, size of them. */
static const u8 *Bytes(u32 address, u32 size, const char *what, u32 list) {
    const u8 *data;
    u32 length;
    u32 offset;

    if (address & PROGRAM) {
        return sbk_data_bytes(address, size);
    }
    offset = address & 0xFFFFFF;
    data = NULL;
    length = 0;
    if (address >> 24 == SEGMENT_SHAPES) {
        data = file.shapes;
        length = file.shapes_size;
    } else if (address >> 24 == SEGMENT_PICTURES) {
        data = file.pictures;
        length = file.pictures_size;
    }
    if (data == NULL || offset > length || size > length - offset) {
        conv_stop("list %08X: %s at %08X, %u bytes, lies in no file it is drawn with", list, what, address, size);
    }
    return data + offset;
}

static Vtx *VerticesMake(u32 address, s32 count, u32 list) {
    const u8 *from;
    Vtx *vertices;
    s32 i;
    s32 j;

    vertices = MadeFind(&file.vertices, address, count);
    if (vertices != NULL) {
        return vertices;
    }
    from = Bytes(address, count * VERTEX, "vertices", list);
    vertices = sbk_pack_alloc(count * sizeof(Vtx));
    for (i = 0; i < count; i++, from += VERTEX) {
        for (j = 0; j < 3; j++) {
            vertices[i].v.ob[j] = sbk_rd16(from + j * 2);
        }
        vertices[i].v.flag = sbk_rd16(from + 6);
        vertices[i].v.tc[0] = sbk_rd16(from + 8);
        vertices[i].v.tc[1] = sbk_rd16(from + 10);
        for (j = 0; j < 4; j++) {
            vertices[i].v.cn[j] = from[12 + j];
        }
    }
    MadeAdd(&file.vertices, address, count, vertices);
    return vertices;
}

/* ---- pictures ------------------------------------------------------------------ */

/* bytes from a count of texels of a size (0 for 4 bits, 1 for 8, 2 for 16, 3 for 32) */
static u32 TexelBytes(u32 texels, s32 size) {
    return (texels << size) >> 1;
}

/* The palette a tile of indices is drawn with: the bank of 16 it names, or all 256. */
static const SbkPalette *TilePalette(const Output *out, const TextureState *state, const TextureTile *tile) {
    u32 first;
    u32 count;

    first = tile->size == 0 ? tile->palette * 16 : 0;
    count = tile->size == 0 ? 16 : 256;
    if (state->colours == NOT_LOADED || state->colours_first != first || state->colours_count != count) {
        conv_stop("list %08X draws with a palette it has not loaded", out->address);
    }
    if (state->colours >> 24 == SEGMENT_PAINT) {
        return NULL;
    }
    return sbk_palette_n64(Bytes(state->colours, count * 2, "a palette", out->address), count);
}

/* The binding of a tile: its picture is what was loaded to where it lies. A picture is
 * as wide and high as it repeats (its masks), or as what was loaded where it does not. */
static void TileBind(Output *out, TextureState *state, s32 number) {
    TextureTile *tile;
    const SbkPalette *palette;
    const SbkImage *image;
    const u8 *texels;
    u32 pitch;
    u32 width;
    u32 height;
    u32 wide;
    u32 high;

    tile = &state->tile[number];
    tile->changed = 0;
    wide = ((tile->s1 - tile->s0) >> 2) + 1;
    high = ((tile->t1 - tile->t0) >> 2) + 1;
    if (!tile->set && tile->sized) {        /* the window alone is moved */
        Put(out, GX_WINDOW, number, 0, 0, tile->s0 | tile->t0 << 16, wide | high << 16, NULL);
        return;
    }
    if (state->loaded == NOT_LOADED && tile->line == 0) {   /* cleared, not to be drawn with */
        return;
    }
    if (!tile->sized || state->loaded == NOT_LOADED || state->loaded_memory != tile->memory || tile->line == 0) {
        conv_stop("list %08X draws with a picture it has not loaded whole", out->address);
    }
    if (tile->size == 3 || tile->s0 != 0 || tile->t0 != 0) {
        conv_stop("list %08X loads a picture in a way not known", out->address);
    }
    pitch = state->loaded_pitch;
    if (pitch == 0) {
        pitch = tile->line * 8;
        if (state->loaded_dxt != (0x800 + tile->line - 1) / tile->line) {
            conv_stop("list %08X: a picture's rows are not as long as its loading says", out->address);
        }
    }
    width = (pitch * 2) >> tile->size;
    height = state->loaded_bytes / pitch;
    if (tile->mask_s != 0) {
        if (1u << tile->mask_s > width) {
            conv_stop("list %08X: a picture %u wide repeats after %u", out->address, width, 1u << tile->mask_s);
        }
        width = 1u << tile->mask_s;
    } else if (wide > width) {
        conv_stop("list %08X: a picture %u wide is shown %u wide", out->address, width, wide);
    }
    if (tile->mask_t != 0) {
        if (1u << tile->mask_t > height) {
            conv_stop("list %08X: a picture %u high repeats after %u", out->address, height, 1u << tile->mask_t);
        }
        height = 1u << tile->mask_t;
    } else if (high > height) {
        conv_stop("list %08X: a picture %u high is shown %u high", out->address, height, high);
    }
    if (state->loaded >> 24 == SEGMENT_PAINT) {
        if ((state->loaded & 0xFFFFFF) != 0 || tile->format != G_IM_FMT_CI || tile->size != 0 || width != PAINT_WIDTH ||
            height != PAINT_HEIGHT || pitch != PAINT_WIDTH / 2) {
            conv_stop("list %08X takes something else from the paint than its picture", out->address);
        }
        if (TilePalette(out, state, tile) != NULL) {
            conv_stop("list %08X draws the paint in other colours than its own", out->address);
        }
        Put(out, GX_BIND, number, 0, 0, 0, GX_OF_PAINT, NULL);
    } else {
        palette = NULL;
        if (tile->format == G_IM_FMT_CI) {
            palette = TilePalette(out, state, tile);
            if (palette == NULL) {
                conv_stop("list %08X draws a picture in the paint's colours", out->address);
            }
        }
        texels = Bytes(state->loaded, pitch * height, "a picture", out->address);
        image = sbk_image_n64(tile->format, tile->size, width, height, pitch, 0, texels, palette);
        Put(out, GX_BIND, number, 0, 0, 0, 0, image);
    }
    Put(out, GX_BIND_WRAP, number, tile->wrap_s, tile->wrap_t,
        tile->mask_s | tile->mask_t << 8 | tile->shift_s << 16 | tile->shift_t << 24, 0, NULL);
    Put(out, GX_WINDOW, number, 0, 0, 0, wide | high << 16, NULL);
}

/* the bindings of what has changed: something is about to be drawn. (A tile that is only
 * there to load through never gets a size and has none.) */
static void TilesBind(Output *out, TextureState *state) {
    s32 i;

    for (i = 0; i < TILES; i++) {
        if (state->tile[i].changed && (state->tile[i].sized || i == 0)) {
            TileBind(out, state, i);
        }
    }
}

static void TileSet(TextureTile *tile, u32 w0, u32 w1) {
    tile->set = 1;
    tile->changed = 1;
    tile->format = (w0 >> 21) & 7;
    tile->size = (w0 >> 19) & 3;
    tile->line = (w0 >> 9) & 0x1FF;
    tile->memory = w0 & 0x1FF;
    tile->palette = (w1 >> 20) & 0xF;
    tile->wrap_t = (w1 >> 18) & 3;
    tile->mask_t = (w1 >> 14) & 0xF;
    tile->shift_t = (w1 >> 10) & 0xF;
    tile->wrap_s = (w1 >> 8) & 3;
    tile->mask_s = (w1 >> 4) & 0xF;
    tile->shift_s = w1 & 0xF;
}

/* new texels where a tile's picture lies */
static void Loaded(TextureState *state, u32 memory, u32 bytes, u32 pitch) {
    s32 i;

    state->loaded = state->image;
    state->loaded_memory = memory;
    state->loaded_bytes = bytes;
    state->loaded_pitch = pitch;
    for (i = 0; i < TILES; i++) {
        if (state->tile[i].set && state->tile[i].sized && state->tile[i].memory == memory) {
            state->tile[i].changed = 1;
        }
    }
}

/* A picture loaded in one piece. Its rows follow each other without gaps; dxt says after
 * how many words the odd ones begin, and the rows are then exchanged in halves, which
 * drawing undoes: the texels lie in the cartridge as they are seen. */
static void LoadBlock(Output *out, TextureState *state, u32 w0, u32 w1) {
    TextureTile *tile;
    u32 texels;
    u32 dxt;
    u32 bytes;

    tile = &state->tile[(w1 >> 24) & 7];
    texels = ((w1 >> 12) & 0xFFF) + 1;
    dxt = w1 & 0xFFF;
    bytes = TexelBytes(texels, state->image_size);
    if ((w0 & 0xFFFFFF) != 0 || !tile->set || dxt == 0 || state->image == NOT_LOADED || bytes == 0) {
        conv_stop("list %08X loads a picture in a way not known", out->address);
    }
    Loaded(state, tile->memory, bytes, 0);
    state->loaded_dxt = dxt;
}

/* A part of a picture loaded row by row, from its first texel on. */
static void LoadTile(Output *out, TextureState *state, u32 w0, u32 w1) {
    TextureTile *tile;
    u32 pitch;
    u32 rows;

    tile = &state->tile[(w1 >> 24) & 7];
    pitch = TexelBytes(state->image_width, state->image_size);
    rows = ((w1 & 0xFFF) >> 2) + 1;
    if ((w0 & 0xFFFFFF) != 0 || !tile->set || state->image == NOT_LOADED ||
        TexelBytes(((w1 >> 14) & 0x3FF) + 1, state->image_size) < pitch) {
        conv_stop("list %08X loads a part of a picture in a way not known", out->address);
    }
    Loaded(state, tile->memory, pitch * rows, pitch);
}

/* Colours go to one of the sixteen banks of 16, or to all of them. */
static void LoadPalette(Output *out, TextureState *state, u32 w0, u32 w1) {
    TextureTile *tile;
    u32 count;
    s32 i;

    tile = &state->tile[(w1 >> 24) & 7];
    count = ((w1 >> 14) & 0x3FF) + 1;
    if ((w0 & 0xFFFFFF) != 0 || !tile->set || state->image == NOT_LOADED || tile->memory < PALETTE_MEMORY ||
        tile->memory - PALETTE_MEMORY + count > 256 || state->image_size != G_IM_SIZ_16b) {
        conv_stop("list %08X loads a palette in a way not known", out->address);
    }
    if (state->image >> 24 == SEGMENT_PAINT && (state->image & 0xFFFFFF) != PAINT_PALETTE) {
        conv_stop("list %08X takes something else from the paint than its palette", out->address);
    }
    state->colours = state->image;
    state->colours_first = tile->memory - PALETTE_MEMORY;
    state->colours_count = count;
    for (i = 0; i < TILES; i++) {
        if (state->tile[i].set && state->tile[i].sized && state->tile[i].format == G_IM_FMT_CI) {
            state->tile[i].changed = 1;
        }
    }
}

/* ---- the lists ------------------------------------------------------------------ */
static Gfx *ListMake(u32 address);

static u32 Slot(const Output *out, u32 index) {
    if ((index & 1) || index >= SLOTS * 2) {
        conv_stop("list %08X names vertex %u", out->address, index);
    }
    return index >> 1;
}

/* a field of the drawing's modes: where it starts and how many bits it has */
static void ModePut(Output *out, u32 op, u32 w0, u32 w1) {
    u32 length;
    u32 shift;

    length = (w0 & 0xFF) + 1;
    if (length + ((w0 >> 8) & 0xFF) > 32) {
        conv_stop("list %08X sets a mode by %08X", out->address, w0);
    }
    shift = 32 - length - ((w0 >> 8) & 0xFF);
    Put(out, op, shift, length, 0, w1, 0, NULL);
}

/* One command. Exit: 1 when the list ends with it. */
static s32 Command(Output *out, TextureState *state, u32 w0, u32 w1) {
    TextureTile *tile;
    const Gfx *list;
    u32 count;
    u32 end;

    if (out->branch != 0 && w0 >> 24 != OP_BRANCH_Z) {
        conv_stop("list %08X names a list to go on in and does not", out->address);
    }
    switch (w0 >> 24) {
    case OP_NONE:
    case OP_PIPE_SYNC:
    case OP_LOAD_SYNC:
    case OP_TILE_SYNC:
        break;
    case OP_NOT_KNOWN_0B:                   /* in the sprites' set up; F3DEX2 has no such command */
        if ((w0 & 0xFFFFFF) != 0 || w1 != 8) {
            conv_stop("list %08X has a command not known, %08X %08X", out->address, w0, w1);
        }
        break;
    case OP_FILL_COLOUR:                    /* put to 0 once, and nothing of the game uses them */
    case OP_CONVERT:
    case OP_KEY_R:
    case OP_KEY_GB:
        if ((w0 & 0xFFFFFF) != 0 || w1 != 0) {
            conv_stop("list %08X sets a colour not known, %08X %08X", out->address, w0, w1);
        }
        break;
    case OP_VTX:
        count = (w0 >> 12) & 0xFF;
        end = (w0 & 0xFF) >> 1;             /* the slot behind the last */
        if (count == 0 || (w0 & 0xF00F01) != 0 || end > SLOTS || end < count) {
            conv_stop("list %08X loads vertices by %08X", out->address, w0);
        }
        if (file.shapes == NULL && w1 >> 24 == SEGMENT_PICTURES) {      /* whoever draws it names them */
            if ((w1 & 0xFFFFFF) % VERTEX != 0) {
                conv_stop("list %08X loads vertices from %08X", out->address, w1);
            }
            Put(out, GX_VTX, count, end - count, 0, (w1 & 0xFFFFFF) / VERTEX, 0, NULL);
            break;
        }
        Put(out, GX_VTX, count, end - count, 0, 0, 0, VerticesMake(w1, count, out->address));
        break;
    case OP_CULL:
        /* The corners of a box are in slots 0 to 7. The lists name 8 as the last, one too
         * many: what lies there is left from the model before, and can only keep a model
         * that is out of sight from being left out. */
        if (w0 != OP_CULL << 24 || w1 != 8 * 2) {
            conv_stop("list %08X is left out by %08X %08X", out->address, w0, w1);
        }
        Put(out, GX_CULL, 0, 7, 0, 0, 0, NULL);
        break;
    case OP_BRANCH_LIST:
        if ((w0 & 0xFFFFFF) != 0 || w1 == 0) {
            conv_stop("list %08X goes on by %08X %08X", out->address, w0, w1);
        }
        out->branch = w1;
        break;
    case OP_BRANCH_Z:
        if (out->branch == 0 || (w0 & 0xFFFFFF) != 0 || w1 > DEPTH_ALL) {
            conv_stop("list %08X goes on by %08X %08X", out->address, w0, w1);
        }
        list = ListMake(out->branch);
        out->branch = 0;
        if (w1 >= DEPTH_LAST) {             /* the whole course is seen, so this one is for all the rest */
            Put(out, GX_JUMP, 0, 0, 0, 0, 0, list);
        } else {
            Put(out, GX_NEARER, 0, 0, 0, w1, 0, list);
        }
        break;
    case OP_TRI1:
        TilesBind(out, state);
        Put(out, GX_TRI1, Slot(out, (w0 >> 16) & 0xFF), Slot(out, (w0 >> 8) & 0xFF), Slot(out, w0 & 0xFF), 0, 0, NULL);
        break;
    case OP_TRI2:
        TilesBind(out, state);
        Put(out, GX_TRI2, Slot(out, (w0 >> 16) & 0xFF), Slot(out, (w0 >> 8) & 0xFF), Slot(out, w0 & 0xFF),
            Slot(out, (w1 >> 16) & 0xFF) << 16 | Slot(out, (w1 >> 8) & 0xFF) << 8 | Slot(out, w1 & 0xFF), 0, NULL);
        break;
    case OP_LIST:
        TilesBind(out, state);
        if (w1 >> 24 != SEGMENT_SHAPES) {
            conv_stop("list %08X calls %08X", out->address, w1);
        }
        list = ListMake(w1);
        if ((w0 >> 16) & 0xFF) {            /* does not come back */
            Put(out, GX_JUMP, 0, 0, 0, 0, 0, list);
            return 1;
        }
        Put(out, GX_CALL, 0, 0, 0, 0, 0, list);
        break;
    case OP_END:
        TilesBind(out, state);
        Put(out, GX_END, 0, 0, 0, 0, 0, NULL);
        return 1;
    case OP_GEOMETRY:                       /* the bits that stay, those that are set */
        if ((~w0 & 0xFFFFFF) != 0) {
            Put(out, GX_GEOM_CLEAR, 0, 0, 0, ~w0 & 0xFFFFFF, 0, NULL);
        }
        if (w1 != 0) {
            Put(out, GX_GEOM_SET, 0, 0, 0, w1, 0, NULL);
        }
        break;
    case OP_OTHERMODE_H:
        ModePut(out, GX_OTHERMODE_H, w0, w1);
        break;
    case OP_OTHERMODE_L:
        ModePut(out, GX_OTHERMODE_L, w0, w1);
        break;
    case OP_TEXTURE:
        Put(out, GX_TEXTURE, (w0 >> 1) & 0x7F, (w0 >> 8) & 7, (w0 >> 11) & 7, w1, 0, NULL);
        break;
    case OP_COMBINE:
        Put(out, GX_COMBINE, 0, 0, 0, w0 & 0xFFFFFF, w1, NULL);
        break;
    case OP_PRIM_COLOUR:
        Put(out, GX_PRIMCOLOR, (w0 >> 8) & 0xFF, w0 & 0xFF, 0, w1, 0, NULL);
        break;
    case OP_ENV_COLOUR:
        Put(out, GX_ENVCOLOR, 0, 0, 0, w1, 0, NULL);
        break;
    case OP_FOG_COLOUR:
        Put(out, GX_FOGCOLOR, 0, 0, 0, w1, 0, NULL);
        break;
    case OP_BLEND_COLOUR:
        Put(out, GX_BLENDCOLOR, 0, 0, 0, w1, 0, NULL);
        break;
    case OP_SET_PRIM_DEPTH:
        Put(out, GX_PRIMDEPTH, 0, 0, 0, w1, 0, NULL);
        break;
    case OP_SET_IMAGE:
        state->image = w1;
        state->image_size = (w0 >> 19) & 3;
        state->image_width = (w0 & 0xFFF) + 1;
        break;
    case OP_SET_TILE:
        TileSet(&state->tile[(w1 >> 24) & 7], w0, w1);
        break;
    case OP_TILE_SIZE:
        tile = &state->tile[(w1 >> 24) & 7];
        tile->sized = 1;
        tile->changed = 1;
        tile->s0 = (w0 >> 12) & 0xFFF;
        tile->t0 = w0 & 0xFFF;
        tile->s1 = (w1 >> 12) & 0xFFF;
        tile->t1 = w1 & 0xFFF;
        break;
    case OP_LOAD_BLOCK:
        LoadBlock(out, state, w0, w1);
        break;
    case OP_LOAD_TILE:
        LoadTile(out, state, w0, w1);
        break;
    case OP_LOAD_PALETTE:
        LoadPalette(out, state, w0, w1);
        break;
    default:
        conv_stop("list %08X has a command not known, %08X %08X", out->address, w0, w1);
    }
    return 0;
}

static void StateClear(TextureState *state) {
    memset(state, 0, sizeof(*state));
    state->image = NOT_LOADED;
    state->loaded = NOT_LOADED;
    state->colours = NOT_LOADED;
}

/* a list of the shapes' file, and all it calls */
static Gfx *ListMake(u32 address) {
    TextureState state;
    Output out;
    const u8 *from;
    Gfx *list;
    u32 at;

    list = MadeFind(&file.lists, address, 0);
    if (list != NULL) {
        return list;
    }
    memset(&out, 0, sizeof(out));
    out.address = address;
    StateClear(&state);
    at = address;
    do {
        from = Bytes(at, 8, "a command", address);
        at += 8;
    } while (!Command(&out, &state, sbk_rd32(from), sbk_rd32(from + 4)));
    list = sbk_pack_alloc(out.count * sizeof(Gfx));
    memcpy(list, out.list, out.count * sizeof(Gfx));
    free(out.list);
    MadeAdd(&file.lists, address, 0, list);
    return list;
}

void conv_lists_begin(s32 shapes, s32 pictures) {
    file.lists.count = 0;
    file.vertices.count = 0;
    file.shapes = NULL;
    file.shapes_size = 0;
    file.pictures = NULL;
    file.pictures_size = 0;
    if (shapes != FILE_NONE) {
        file.shapes = conv_file(shapes, &file.shapes_size);
        file.pictures = conv_file(pictures, &file.pictures_size);
    }
    sbk_image_scope();
}

Gfx *conv_list(u32 address) {
    if (file.shapes == NULL || address >> 24 != SEGMENT_SHAPES) {
        conv_stop("list %08X is in no file of shapes", address);
    }
    return ListMake(address);
}

void conv_program_list(Gfx *to, u32 address, s32 count) {
    TextureState state;
    Output out;
    s32 i;
    s32 ended;

    conv_lists_begin(FILE_NONE, FILE_NONE);
    memset(to, 0, count * sizeof(Gfx));             /* GX_NOP */
    memset(&out, 0, sizeof(out));
    out.list = to;
    out.room = count;
    out.fixed = 1;
    out.address = address;
    StateClear(&state);
    ended = 0;
    for (i = 0; i < count && !ended; i++) {
        ended = Command(&out, &state, sbk_data_word(address + i * 8), sbk_data_word(address + i * 8 + 4));
    }
    if (!ended) {
        conv_stop("list %08X does not end in its %d commands", address, count);
    }
}
