/* models.c: the models: every list the game draws, made native by lists.c, and the
 * pictures on them.
 *
 * The program holds the lists of its models in tables of ModelLists: flags, and a list
 * for each of three passes. Which file a table's lists lie in stands elsewhere, in the
 * records of the riders, actors, places and so on, or in the code that draws them. So all
 * tables are found first, each with its files (TablesFind); then the files are gone
 * through one by one; and a pointer of the program's data is looked up by where it stands
 * (conv_segment_pointer). */
#include <stdlib.h>
#include "convert.h"

#define COUNT(a) ((s32)(sizeof(a) / sizeof((a)[0])))
#define SEGMENT_SHAPES 1
#define RECORD 0x10             /* a ModelLists on the cartridge */
#define PASSES 3

/* a run of ModelLists whose lists are all in one file */
typedef struct Table {
    u32 address;
    s32 records;
    s32 shapes;                 /* FILE_NONE: nothing draws them */
    s32 pictures;
    Gfx **lists;                /* PASSES for each record */
} Table;

static Table *tables;
static s32 table_count;
static s32 table_room;

/* ---- where the program keeps them --------------------------------------------------- */
#define RIDERS 12
#define LOOKS 4
#define COURSES 15              /* a 16th is the last once more */
#define BOARDS 18

#define RIDER_MODEL_FILES 0x80094390    /* for each rider, where the RawFiles of his looks are */
#define RIDER_PICTURE_FILES 0x80094600  /* the same for the PackedFiles, */
#define RIDER_PLAIN_LISTS 0x80094780    /* the lists with one shape for a part, */
#define RIDER_LISTS 0x800947B0          /* and those that choose by distance */
#define BOARD_MODEL_FILES 0x80094900
#define BOARD_PICTURE_FILES 0x80094990
#define BOARD_LISTS 0x80094B28
#define COURSE_PLAIN_FILES 0x800913D0
#define COURSE_THIRD_FILES 0x80091450
#define COURSE_LISTS 0x80094CC0         /* the courses', one behind the other, */
#define COURSE_FIRST_RECORDS 0x80091510 /* each from here on */
#define COURSE_LISTS_END 0x80095AA0
#define ACTOR_KINDS 0x80089A6C
#define ACTOR_KIND_COUNT 0x8008BD28
#define PLACE_KINDS 0x800891A8
#define PLACES 13                       /* the last kind has no model */
#define HELD_KINDS 0x800895A0
#define HELD_KIND_COUNT 0x80089768
#define IRIS_FILES 0x8008CD98
#define IRISES 2

#define PLAIN_FILE 8            /* bytes of a RawFile there, */
#define PACKED_FILE 12          /* and of a PackedFile */

/* The runs only the code knows the files of. */
static const Table known[] = {
    {0x8009A670, 17, FILE_COURSE_THINGS_SHAPES, FILE_COURSE_THINGS_PICTURES, NULL},     /* what all courses share */
    {0x830B1140, 1, FILE_CHARACTER_MARKS_SHAPES, FILE_CHARACTER_MARKS_PICTURES, NULL},  /* character_mark_lists */
    {0x800882B0, 1, FILE_ACTOR_HELICOPTER_SHAPES, FILE_ACTOR_HELICOPTER_PICTURES, NULL}, /* its rotor */
    {0x800885D0, 3, FILE_ACTOR_UFO_SHAPES, FILE_ACTOR_UFO_PICTURES, NULL},              /* body, ring, beam */
    {0x80088640, 1, FILE_ACTOR_BUS_SHAPES, FILE_ACTOR_BUS_PICTURES, NULL},              /* its wheels */
    {0x80088720, 1, FILE_ACTOR_ITEM_BOX_O_SHAPES, FILE_ACTOR_ITEM_BOX_O_PICTURES, NULL}, /* the box that rocks */
    {0x80088650, 2, FILE_ROCKET_FAN_SHAPES, FILE_ROCKET_FAN_PICTURES, NULL},            /* body, blade */
    {0x80088670, 3, FILE_GROWING_MARK_SHAPES, FILE_GROWING_MARK_PICTURES, NULL},        /* the mark, its shine */
    {0x80089510, 1, FILE_LIGHT_SPOT_SHAPES, FILE_LIGHT_SPOT_PICTURES, NULL},
    {0x80089520, 1, FILE_GROWING_LIGHT_SHAPES, FILE_GROWING_LIGHT_PICTURES, NULL},
    /* Lists no record names, left from another state of the files: a second set of the
     * town's things, a part of the haunted place, and a model whose files nothing loads. */
    {0x80088460, 7, FILE_NONE, FILE_NONE, NULL},
    {0x800881D0, 1, FILE_NONE, FILE_NONE, NULL},
    {0x80088380, 2, FILE_NONE, FILE_NONE, NULL},
};

/* Adds a run. Many records of the program name the same one; they have to agree. */
static void TableAdd(u32 address, s32 records, s32 shapes, s32 pictures) {
    Table *table;
    s32 i;

    if (address == 0) {
        return;
    }
    for (i = 0; i < table_count; i++) {
        table = &tables[i];
        if (address >= table->address + table->records * RECORD || address + records * RECORD <= table->address) {
            continue;
        }
        if (address != table->address || records != table->records || shapes != table->shapes ||
            pictures != table->pictures) {
            conv_stop("the lists at %08X are said to be of file %d, and of file %d", address, shapes, table->shapes);
        }
        return;
    }
    if (table_count == table_room) {
        table_room = table_room == 0 ? 256 : table_room * 2;
        tables = realloc(tables, table_room * sizeof(*tables));
        if (tables == NULL) {
            conv_stop("out of memory");
        }
    }
    table = &tables[table_count++];
    table->address = address;
    table->records = records;
    table->shapes = shapes;
    table->pictures = pictures;
    table->lists = calloc(records * PASSES, sizeof(*table->lists));
    if (table->lists == NULL) {
        conv_stop("out of memory");
    }
}

/* the file a table of the program names at an address */
static s32 FileAt(u32 address) {
    return conv_file_at(sbk_data_word(address));
}

/* Riders: each part of a body has a record. The snowman and the robot have a body of
 * their own kind. */
static void RidersFind(void) {
    static const s32 parts[RIDERS] = {16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 3, 24};
    s32 rider;
    s32 look;
    s32 shapes;
    s32 pictures;

    for (rider = 0; rider < RIDERS; rider++) {
        for (look = 0; look < LOOKS; look++) {
            shapes = FileAt(sbk_data_word(RIDER_MODEL_FILES + rider * 4) + look * PLAIN_FILE);
            pictures = FileAt(sbk_data_word(RIDER_PICTURE_FILES + rider * 4) + look * PACKED_FILE);
            TableAdd(sbk_data_word(sbk_data_word(RIDER_PLAIN_LISTS + rider * 4) + look * 4), parts[rider], shapes, pictures);
            TableAdd(sbk_data_word(sbk_data_word(RIDER_LISTS + rider * 4) + look * 4), parts[rider], shapes, pictures);
        }
    }
}

/* Actors: a record of 0x4C each, with its model, if it does not wear a rider's, and its
 * heads with other faces. */
static void ActorsFind(void) {
    u32 kind;
    u32 face;
    s32 count;
    s32 i;
    s32 j;

    count = sbk_data_word(ACTOR_KIND_COUNT);
    for (i = 0; i < count; i++) {
        kind = ACTOR_KINDS + i * 0x4C;
        if (sbk_data_word(kind + 8) != 0) {
            TableAdd(sbk_data_word(kind + 0x1C), sbk_data_bytes(kind + 0x20, 1)[0], FileAt(kind + 8), FileAt(kind + 0x10));
        }
        for (j = 0; j < sbk_data_bytes(kind + 0x48, 1)[0]; j++) {
            face = sbk_data_word(kind + 0x44) + j * 0x18;
            TableAdd(sbk_data_word(face + 0x14), sbk_data_bytes(face + 0x13, 1)[0], FileAt(face), FileAt(face + 8));
        }
    }
}

/* Places: a record of 0x3C each: the ground, the sky, and things of 0x24. */
static void PlacesFind(void) {
    u32 kind;
    s32 shapes;
    s32 pictures;
    s32 i;
    s32 j;

    for (i = 0; i < PLACES; i++) {
        kind = PLACE_KINDS + i * 0x3C;
        shapes = FileAt(kind + 8);
        pictures = FileAt(kind + 0x10);
        TableAdd(sbk_data_word(kind + 0x1C), 1, shapes, pictures);
        TableAdd(sbk_data_word(kind + 0x24), 1, shapes, pictures);
        for (j = 0; j < sbk_rd16(sbk_data_bytes(kind + 0x30, 2)); j++) {
            TableAdd(sbk_data_word(sbk_data_word(kind + 0x2C) + j * 0x24 + 4), 1, shapes, pictures);
        }
    }
}

static void CoursesFind(void) {
    u32 first[COURSES + 1];
    s32 i;

    for (i = 0; i < COURSES; i++) {
        first[i] = sbk_data_word(COURSE_FIRST_RECORDS + i * 4);
    }
    first[COURSES] = COURSE_LISTS_END;
    for (i = 0; i < COURSES; i++) {
        if (first[0] != COURSE_LISTS || first[i + 1] <= first[i]) {
            conv_stop("the lists of course %d are said to lie from %08X to %08X", i, first[i], first[i + 1]);
        }
        TableAdd(first[i], (first[i + 1] - first[i]) / RECORD, FileAt(COURSE_PLAIN_FILES + i * PLAIN_FILE),
                 FileAt(COURSE_THIRD_FILES + i * PACKED_FILE));
    }
}

static void TablesFind(void) {
    u32 kind;
    s32 count;
    s32 i;

    RidersFind();
    ActorsFind();
    PlacesFind();
    CoursesFind();
    count = sbk_data_word(HELD_KIND_COUNT);
    for (i = 0; i < count; i++) {
        kind = HELD_KINDS + i * 0x18;
        TableAdd(sbk_data_word(kind + 0x14), 1, FileAt(kind), FileAt(kind + 8));
    }
    for (i = 0; i < IRISES; i++) {
        kind = IRIS_FILES + i * 0x18;
        TableAdd(sbk_data_word(kind + 0x14), 1, FileAt(kind), FileAt(kind + 8));
    }
    for (i = 0; i < BOARDS; i++) {
        TableAdd(sbk_data_word(BOARD_LISTS + i * 4), 1, FileAt(BOARD_MODEL_FILES + i * PLAIN_FILE),
                 FileAt(BOARD_PICTURE_FILES + i * PACKED_FILE));
    }
    for (i = 0; i < COUNT(known); i++) {
        TableAdd(known[i].address, known[i].records, known[i].shapes, known[i].pictures);
    }
}

/* ---- the files ----------------------------------------------------------------------- */

/* the lists of a run, native; and into all those not there yet. Exit: how many are there. */
static s32 TableConvert(Table *table, const Gfx **all, s32 count) {
    u32 value;
    s32 i;
    s32 j;

    for (i = 0; i < table->records * PASSES; i++) {
        value = sbk_data_word(table->address + i / PASSES * RECORD + 4 + i % PASSES * 4);
        if (value == 0) {
            continue;
        }
        if (value >> 24 != SEGMENT_SHAPES) {
            conv_stop("the lists at %08X have one at %08X", table->address, value);
        }
        table->lists[i] = conv_list(value);
        for (j = 0; j < count && all[j] != table->lists[i]; j++) {
        }
        if (j == count) {
            all[count++] = table->lists[i];
        }
    }
    return count;
}

/* the shapes of a model, all the lists there are of it, and the pictures these draw with */
static void ModelConvert(s32 file) {
    ShapesFile *shapes;
    PicturesFile *pictures;
    const SbkImage **images;
    const Gfx **lists;
    s32 pictures_file;
    s32 count;
    s32 i;

    pictures_file = FILE_NONE;
    count = 0;
    for (i = 0; i < table_count; i++) {
        if (tables[i].shapes == file) {
            if (pictures_file != FILE_NONE && tables[i].pictures != pictures_file) {
                conv_stop("file %d is drawn with file %d and with file %d", file, pictures_file, tables[i].pictures);
            }
            pictures_file = tables[i].pictures;
            count += tables[i].records * PASSES;
        }
    }
    if (pictures_file == FILE_NONE) {
        conv_stop("nothing draws file %d", file);
    }

    conv_lists_begin(file, pictures_file);
    sbk_pack_begin(file);
    shapes = sbk_pack_alloc(sizeof(*shapes));
    lists = sbk_pack_alloc(count * sizeof(*lists));
    for (i = 0; i < table_count; i++) {
        if (tables[i].shapes == file) {
            shapes->list_count = TableConvert(&tables[i], lists, shapes->list_count);
        }
    }
    shapes->lists = lists;
    sbk_pack_end(shapes);

    sbk_pack_begin(pictures_file);
    pictures = sbk_pack_alloc(sizeof(*pictures));
    pictures->image_count = sbk_image_count();
    images = sbk_pack_alloc(sbk_image_count() * sizeof(*images));
    for (i = 0; i < sbk_image_count(); i++) {
        images[i] = sbk_image_at(i);
    }
    pictures->images = images;
    sbk_pack_end(pictures);
}

/* a snowboard's paint: one picture with its palette */
static void PaintConvert(s32 file) {
    PicturesFile *paint;
    const SbkImage **image;
    const SbkPalette **palette;
    const u8 *bytes;
    u32 size;

    bytes = conv_file(file, &size);
    if (size != PAINT_SIZE) {
        conv_stop("the paint in file %d has %u bytes", file, size);
    }
    sbk_image_scope();
    sbk_pack_begin(file);
    paint = sbk_pack_alloc(sizeof(*paint));
    image = sbk_pack_alloc(sizeof(*image));
    palette = sbk_pack_alloc(sizeof(*palette));
    *palette = sbk_palette_n64(bytes + PAINT_PALETTE, 16);
    *image = sbk_image_n64(G_IM_FMT_CI, G_IM_SIZ_4b, PAINT_WIDTH, PAINT_HEIGHT, PAINT_WIDTH / 2, 0, bytes, *palette);
    paint->image_count = 1;
    paint->images = image;
    paint->palette_count = 1;
    paint->palettes = palette;
    sbk_pack_end(paint);
}

void conv_models(void) {
    s32 file;

    TablesFind();
    for (file = FILE_NONE + 1; file < FILES; file++) {
        if (conv_file_kind(file) == KIND_SHAPES) {
            ModelConvert(file);
        } else if (conv_file_kind(file) == KIND_PAINT) {
            PaintConvert(file);
        }
    }
}

void *conv_segment_pointer(u32 symbol, u32 offset, u32 value, int kind) {
    const Table *table;
    u32 address;
    u32 word;
    s32 i;

    if (value == 0) {
        return NULL;
    }
    address = symbol + offset;
    for (i = 0; i < table_count; i++) {
        table = &tables[i];
        if (address < table->address || address >= table->address + table->records * RECORD) {
            continue;
        }
        word = (address - table->address) % RECORD / 4;
        if ((address & 3) != 0 || word == 0 || kind != CONV_GFX) {
            conv_stop("%08X at %08X + 0x%X is declared to be something else than a list", value, symbol, offset);
        }
        /* (NULL for a list nothing draws) */
        return table->lists[(address - table->address) / RECORD * PASSES + word - 1];
    }
    conv_stop("%08X at %08X + 0x%X names a list, and it is not known in which file", value, symbol, offset);
}
