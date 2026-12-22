/* lists.c: the cartridge's display lists made native (include/gbi.h).
 *
 * A command there is two words. The geometry's are those of F3DLX 1.23: a triangle names
 * its vertices by twice their slot, a vertex load holds its count in bits 10 to 15. Most
 * commands have a native one of the same meaning. The handful that load a picture become
 * one binding: where they get to before something is drawn is what counts, so the state
 * they build up is followed and the binding made when it is needed.
 *
 * A list that draws with the picture its caller has bound loads none of its own and gets
 * no binding. Addresses are the model's file (segment 2), its pictures' (segment 3; the
 * courses' and riders' vertices lie there too), or the program's own. */
#include <stdlib.h>
#include "convert.h"

#define SEGMENT_MODEL 2
#define SEGMENT_PICTURES 3
#define PROGRAM 0x80000000u
#define VERTEX 16               /* bytes of one on the cartridge */
#define SLOTS 32                /* of the vertices loaded */
#define TILES 8
#define PALETTE_MEMORY 0x100    /* the half of the texture memory the palettes lie in, in words of 8 bytes */
#define NOT_LOADED 0xFFFFFFFFu

/* the commands' names, by their first byte */
enum {
    OP_VTX = 0x04, OP_LIST = 0x06,
    OP_TRI2 = 0xB1, OP_MODIFY_VERTEX = 0xB2, OP_CLEAR_GEOMETRY = 0xB6, OP_SET_GEOMETRY = 0xB7, OP_END = 0xB8,
    OP_OTHERMODE_L = 0xB9, OP_OTHERMODE_H = 0xBA, OP_TEXTURE = 0xBB, OP_CULL = 0xBE, OP_TRI1 = 0xBF,
    OP_LOAD_SYNC = 0xE6, OP_PIPE_SYNC = 0xE7, OP_TILE_SYNC = 0xE8, OP_SET_PRIM_DEPTH = 0xEE,
    OP_SET_OTHERMODE = 0xEF, OP_LOAD_PALETTE = 0xF0, OP_TILE_SIZE = 0xF2, OP_LOAD_BLOCK = 0xF3, OP_LOAD_TILE = 0xF4,
    OP_SET_TILE = 0xF5, OP_FILL_COLOUR = 0xF7, OP_FOG_COLOUR = 0xF8, OP_BLEND_COLOUR = 0xF9, OP_PRIM_COLOUR = 0xFA,
    OP_ENV_COLOUR = 0xFB, OP_COMBINE = 0xFC, OP_SET_IMAGE = 0xFD
};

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
    const u8 *model;
    u32 model_size;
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
} TextureState;

/* what is being written */
typedef struct Output {
    Gfx *list;
    s32 count;
    s32 room;
    s32 fixed;                  /* the room may not grow */
    u32 address;                /* of the list, for messages */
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
    if (address >> 24 == SEGMENT_MODEL) {
        data = file.model;
        length = file.model_size;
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

/* The binding of a tile: its picture is what was loaded to where it lies. A picture is
 * as wide and high as it repeats (its masks), or as what was loaded where it does not. */
static void TileBind(Output *out, TextureState *state, s32 number) {
    TextureTile *tile;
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
    texels = Bytes(state->loaded, pitch * height, "a picture", out->address);
    image = sbk_image_n64(tile->format, tile->size, width, height, pitch, 0, texels, NULL);
    Put(out, GX_BIND, number, 0, 0, 0, 0, image);
    Put(out, GX_BIND_WRAP, number, tile->wrap_s, tile->wrap_t,
        tile->mask_s | tile->mask_t << 8 | tile->shift_s << 16 | tile->shift_t << 24, tile->palette, NULL);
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

/* Colours go to one of the sixteen banks of 16, or on through those behind it. */
static void LoadPalette(Output *out, TextureState *state, u32 w0, u32 w1) {
    TextureTile *tile;
    s32 count;
    u32 first;

    tile = &state->tile[(w1 >> 24) & 7];
    count = ((w1 >> 14) & 0x3FF) + 1;
    if ((w0 & 0xFFFFFF) != 0 || !tile->set || state->image == NOT_LOADED || tile->memory < PALETTE_MEMORY ||
        tile->memory - PALETTE_MEMORY + count > 256 || state->image_size != 2) {
        conv_stop("list %08X loads a palette in a way not known", out->address);
    }
    first = tile->memory - PALETTE_MEMORY;
    Put(out, GX_PALETTE, first, count - 1, 0, 0, 0, sbk_palette_n64(Bytes(state->image, count * 2, "a palette", out->address), count));
}

/* ---- the lists ------------------------------------------------------------------ */
static Gfx *ListMake(u32 address);

static u32 Slot(const Output *out, u32 index) {
    if ((index & 1) || index >= SLOTS * 2) {
        conv_stop("list %08X names vertex %u", out->address, index);
    }
    return index >> 1;
}

/* One command. Exit: 1 when the list ends with it. */
static s32 Command(Output *out, TextureState *state, u32 w0, u32 w1) {
    TextureTile *tile;
    const Gfx *list;
    u32 count;

    switch (w0 >> 24) {
    case OP_PIPE_SYNC:
    case OP_LOAD_SYNC:
    case OP_TILE_SYNC:
        break;
    case OP_VTX:
        count = (w0 >> 10) & 0x3F;
        if (count == 0 || count + Slot(out, (w0 >> 16) & 0xFF) > SLOTS || (w0 & 0x3FF) != count * VERTEX - 1) {
            conv_stop("list %08X loads vertices by %08X", out->address, w0);
        }
        Put(out, GX_VTX, count, Slot(out, (w0 >> 16) & 0xFF), 0, 0, 0, VerticesMake(w1, count, out->address));
        break;
    case OP_MODIFY_VERTEX:
        count = (w0 >> 16) & 0xFF;
        if (count != 0x10 && count != 0x14) {       /* its colour, its place in the picture */
            conv_stop("list %08X changes %02X of a vertex", out->address, count);
        }
        Put(out, GX_MODVTX, Slot(out, w0 & 0xFFFF), count, 0, w1, 0, NULL);
        break;
    case OP_CULL:
        Put(out, GX_CULL, Slot(out, w0 & 0xFFFF), Slot(out, w1), 0, 0, 0, NULL);
        break;
    case OP_TRI1:
        TilesBind(out, state);
        Put(out, GX_TRI1, Slot(out, (w1 >> 16) & 0xFF), Slot(out, (w1 >> 8) & 0xFF), Slot(out, w1 & 0xFF), 0, 0, NULL);
        break;
    case OP_TRI2:
        TilesBind(out, state);
        Put(out, GX_TRI2, Slot(out, (w0 >> 16) & 0xFF), Slot(out, (w0 >> 8) & 0xFF), Slot(out, w0 & 0xFF),
            Slot(out, (w1 >> 16) & 0xFF) << 16 | Slot(out, (w1 >> 8) & 0xFF) << 8 | Slot(out, w1 & 0xFF), 0, NULL);
        break;
    case OP_LIST:
        TilesBind(out, state);
        if (w1 & PROGRAM) {
            list = sbk_data_ptr(w1);
            if (list == NULL) {
                conv_stop("list %08X goes on in %08X, which nothing holds", out->address, w1);
            }
        } else {
            list = ListMake(w1);
        }
        if ((w0 >> 16) & 0xFF) {                    /* does not come back */
            Put(out, GX_JUMP, 0, 0, 0, 0, 0, list);
            return 1;
        }
        Put(out, GX_CALL, 0, 0, 0, 0, 0, list);
        break;
    case OP_END:
        TilesBind(out, state);
        Put(out, GX_END, 0, 0, 0, 0, 0, NULL);
        return 1;
    case OP_SET_GEOMETRY:
        Put(out, GX_GEOM_SET, 0, 0, 0, w1, 0, NULL);
        break;
    case OP_CLEAR_GEOMETRY:
        Put(out, GX_GEOM_CLEAR, 0, 0, 0, w1, 0, NULL);
        break;
    case OP_OTHERMODE_H:
        Put(out, GX_OTHERMODE_H, (w0 >> 8) & 0xFF, w0 & 0xFF, 0, w1, 0, NULL);
        break;
    case OP_OTHERMODE_L:
        Put(out, GX_OTHERMODE_L, (w0 >> 8) & 0xFF, w0 & 0xFF, 0, w1, 0, NULL);
        break;
    case OP_SET_OTHERMODE:
        Put(out, GX_SETOTHERMODE, 0, 0, 0, w0 & 0xFFFFFF, w1, NULL);
        break;
    case OP_TEXTURE:
        Put(out, GX_TEXTURE, w0 & 0xFF, (w0 >> 8) & 7, (w0 >> 11) & 7, w1, 0, NULL);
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
    case OP_FILL_COLOUR:
        Put(out, GX_FILLCOLOR, 0, 0, 0, w1, 0, NULL);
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
}

/* a list of the model file, and all it calls */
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

/* from here on lists are of this file: nothing made before is shared with them */
static void FileSet(const u8 *model, u32 model_size, const u8 *pictures, u32 pictures_size) {
    if (file.model == model && file.pictures == pictures) {
        return;
    }
    file.model = model;
    file.model_size = model_size;
    file.pictures = pictures;
    file.pictures_size = pictures_size;
    file.lists.count = 0;
    file.vertices.count = 0;
    sbk_image_scope();
}

Gfx *conv_list(const u8 *model, u32 model_size, const u8 *pictures, u32 pictures_size, u32 offset) {
    FileSet(model, model_size, pictures, pictures_size);
    return ListMake(SEGMENT_MODEL << 24 | offset);
}

Vtx *conv_vertices(const u8 *model, u32 model_size, const u8 *pictures, u32 pictures_size, u32 offset, s32 count) {
    FileSet(model, model_size, pictures, pictures_size);
    return VerticesMake(SEGMENT_MODEL << 24 | offset, count, SEGMENT_MODEL << 24 | offset);
}

void conv_program_list(Gfx *to, u32 address, s32 count) {
    TextureState state;
    Output out;
    s32 i;
    s32 ended;

    FileSet(NULL, 0, NULL, 0);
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
