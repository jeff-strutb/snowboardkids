/* models.c: the models' files and the pictures on them: every list the game draws, by its
 * name (models.h) or through a table of the program's data, made native by lists.c. */
#include <stdlib.h>
#include "convert.h"

#define COUNT(a) (sizeof(a) / sizeof((a)[0]))
#define COURSES 10
#define RIDERS 6
#define SEGMENT_MODEL 2

/* The lists the game calls by name, and where each begins in its file. */
static const struct { s32 file; u32 offset; Gfx **list; } named_lists[] = {
    {FILE_COURSE_0_MODEL + 0, 0x8900, &course_0_dl},
    {FILE_COURSE_0_MODEL + 0, 0x89E0, &course_0_sky_dl},
    {FILE_COURSE_0_MODEL + 0, 0x8D50, &course_0_clouds_dl},
    {FILE_COURSE_0_MODEL + 1, 0x8E30, &course_1_dl},
    {FILE_COURSE_0_MODEL + 1, 0x8F80, &course_1_sky_dl},
    {FILE_COURSE_0_MODEL + 2, 0x8628, &course_2_dl},
    {FILE_COURSE_0_MODEL + 2, 0x8790, &course_2_sky_dl},
    {FILE_COURSE_0_MODEL + 3, 0xB400, &course_3_dl},
    {FILE_COURSE_0_MODEL + 3, 0xB4E0, &course_3_sky_dl},
    {FILE_COURSE_0_MODEL + 4, 0xBD48, &course_4_dl},
    {FILE_COURSE_0_MODEL + 4, 0xBF40, &course_4_sky_dl},
    {FILE_COURSE_0_MODEL + 4, 0xC1C8, &carousel_dl},
    {FILE_COURSE_0_MODEL + 4, 0xC6A0, &carousel_first_horses_dl},
    {FILE_COURSE_0_MODEL + 4, 0xC7D8, &carousel_second_horses_dl},
    {FILE_COURSE_0_MODEL + 4, 0xC910, &bumper_dl},
    {FILE_COURSE_0_MODEL + 4, 0xCC20, &big_wheel_dl},
    {FILE_COURSE_0_MODEL + 4, 0xCE48, &big_wheel_stand_dl},
    {FILE_COURSE_0_MODEL + 4, 0xCFB0, &tipping_disc_dl},
    {FILE_COURSE_0_MODEL + 4, 0xD3A8, &tipping_disc_pole_dl},
    {FILE_COURSE_0_MODEL + 5, 0xC060, &course_5_dl},
    {FILE_COURSE_0_MODEL + 5, 0xC238, &course_5_sky_dl},
    {FILE_COURSE_0_MODEL + 5, 0xC7A8, &course_5_suns_dl},
    {FILE_COURSE_0_MODEL + 6, 0xB7B8, &course_6_dl},
    {FILE_COURSE_0_MODEL + 6, 0xB8C8, &course_6_sky_dl},
    {FILE_COURSE_0_MODEL + 7, 0x6430, &course_7_dl},
    {FILE_COURSE_0_MODEL + 7, 0x6548, &course_7_sky_dl},
    {FILE_COURSE_0_MODEL + 8, 0x67B0, &course_8_dl},
    {FILE_COURSE_0_MODEL + 8, 0x6880, &course_8_sky_dl},
    {FILE_COURSE_0_MODEL + 9, 0x57D8, &course_9_dl},
    {FILE_COURSE_0_MODEL + 9, 0x58A8, &course_9_sky_dl},
    {FILE_COURSE_THINGS_MODEL, 0x0910, &lift_seat_dl},
    {FILE_COURSE_THINGS_MODEL, 0x1678, &gate_stand_dl},
    {FILE_COURSE_THINGS_MODEL, 0x1730, &gate_arm_dl},
    {FILE_COURSE_THINGS_MODEL, 0x1810, &gate_lamp_red_dl},
    {FILE_COURSE_THINGS_MODEL, 0x18E8, &gate_lamp_green_dl},
    {FILE_COURSE_THINGS_MODEL, 0x19C0, &snowman_dl},
    {FILE_COURSE_THINGS_MODEL, 0x1D00, &penguin_dl},
    {FILE_COURSE_THINGS_MODEL, 0x2208, &fan_frame_dl},
    {FILE_COURSE_THINGS_MODEL, 0x23A8, &fan_blades_dl},
    {FILE_COURSE_THINGS_MODEL, 0x2490, &parachute_dl},
    {FILE_COURSE_THINGS_MODEL, 0x2660, &pan_dl},
    {FILE_COURSE_THINGS_MODEL, 0x28F0, &helicopter_body_dl},
    {FILE_COURSE_THINGS_MODEL, 0x2DB8, &helicopter_rotor_dl},
    {FILE_COURSE_THINGS_MODEL, 0x3218, &lift_basket_dl},
    {FILE_COURSE_THINGS_MODEL, 0x3538, &back_paddle_dl},
    {FILE_COURSE_THINGS_MODEL, 0x35F8, &bomb_blast_dl},
    {FILE_COURSE_THINGS_MODEL, 0x3870, &ice_block_dl},
    {FILE_COURSE_THINGS_MODEL, 0x3A38, &shot_box_dl},
    {FILE_COURSE_THINGS_MODEL, 0x3AB8, &item_box_dl},
    {FILE_REWARD_STAND_MODEL, 0x0000, &copper_stand_dl},
    {FILE_REWARD_STAND_MODEL, 0x06C8, &silver_stand_dl},
    {FILE_REWARD_STAND_MODEL, 0x0D78, &gold_stand_dl},
    {FILE_TITLE_SCENERY_MODEL, 0x0E48, &title_slope_dl},
    {FILE_TITLE_SCENERY_MODEL, 0x0E70, &title_sky_dl},
};

/* The files the entries of a table point into, in its order. */
static const s32 strip_files[] = {      /* the course that makes each strip (course_objects.c) */
    FILE_COURSE_0_MODEL + 5, FILE_COURSE_0_MODEL + 5, FILE_COURSE_0_MODEL + 2, FILE_COURSE_0_MODEL + 7,
    FILE_COURSE_0_MODEL + 4, FILE_COURSE_0_MODEL + 4, FILE_COURSE_0_MODEL + 1, FILE_COURSE_0_MODEL + 1,
};
static const s32 water_files[] = {FILE_COURSE_0_MODEL + 0, FILE_COURSE_0_MODEL + 3, FILE_COURSE_0_MODEL + 3};
static const s32 slab_files[] = {FILE_COURSE_0_MODEL + 1, FILE_COURSE_0_MODEL + 7};

/* The tables of the program's data that point into the model files: all there are. The
 * pointers of a record lie between first and first + pointers words; the records of one
 * file follow each other, or files names each one's. */
typedef struct Table {
    u32 address;
    s32 records;
    s32 record;                 /* words of one */
    s32 first;
    s32 pointers;
    s32 file;                   /* of the first record, */
    s32 step;                   /* and what the next one's is more; */
    const s32 *files;           /* or each one's */
} Table;

#define GOAL_GATE_MODELS 0x800D6400
#define WATER_SURFACES 0x800DA804
#define WATER_SOURCE 2          /* the word of a record that names vertices, and */
#define WATER_COUNT 3           /* the one with their count, in its high half */

static const Table tables[] = {
    {0x800D3CB0, RIDERS, 13, 0, 13, FILE_RIDER_0_MODEL, 1, NULL},           /* figure_part_lists */
    {0x800D5FF0, COUNT(strip_files), 2, 0, 1, 0, 0, strip_files},           /* scrolling_strips */
    {GOAL_GATE_MODELS, COURSES, 4, 0, 4, FILE_COURSE_0_MODEL, 1, NULL},     /* goal_gate_models */
    {0x800DA1C0, 26, 1, 0, 1, FILE_COURSE_THINGS_MODEL, 0, NULL},           /* thing_models */
    {WATER_SURFACES, COUNT(water_files), 5, 0, 3, 0, 0, water_files},       /* water_surfaces */
    {0x800DA840, COUNT(slab_files), 7, 6, 1, 0, 0, slab_files},             /* slab_places */
    {0x800DE098, 30, 1, 0, 1, FILE_BOARD_MODELS, 0, NULL},                  /* board_dls, board_clear_dls */
};

/* the riders' parts lie in tables of their own, thirteen solid and thirteen clear, one
 * behind the other: an entry for each rider (rider_hips_dls and so on) */
#define RIDER_TABLES 0x800DE110
#define RIDER_TABLE_COUNT 26

/* what has been made, for conv_segment_pointer */
typedef struct Made {
    s32 file;
    u32 address;
    s32 kind;
    void *native;
} Made;

static Made *made;
static s32 made_count;
static s32 made_room;

/* A pointer in one of the tables: the file it is meant in. Exit: 0 for what no table holds. */
static s32 PointerFile(u32 address, s32 *kind) {
    const Table *table;
    u32 word;
    u32 i;
    s32 record;
    s32 place;

    *kind = CONV_GFX;
    if (address & 3) {
        return FILE_NONE;
    }
    if (address >= RIDER_TABLES && address < RIDER_TABLES + RIDER_TABLE_COUNT * RIDERS * 4) {
        return FILE_RIDER_0_MODEL + (address - RIDER_TABLES) / 4 % RIDERS;
    }
    for (i = 0; i < COUNT(tables); i++) {
        table = &tables[i];
        if (address < table->address) {
            continue;
        }
        word = (address - table->address) / 4;
        if (word >= (u32)(table->records * table->record)) {
            continue;
        }
        record = word / table->record;
        place = word % table->record - table->first;
        if (place < 0 || place >= table->pointers) {
            return FILE_NONE;
        }
        if (table->address == WATER_SURFACES && place == WATER_SOURCE) {
            *kind = CONV_VTX;
        }
        return table->files != NULL ? table->files[record] : table->file + record * table->step;
    }
    return FILE_NONE;
}

/* The gates the game never puts up have entries all the same, left from another state of
 * the files: they name the middle of a list or nothing at all. The first of the two gates
 * stands on course 0 alone, and courses 2 and 7 have none (course_objects.c). */
static s32 GateUnused(u32 address) {
    u32 entry;
    u32 course;

    if (address < GOAL_GATE_MODELS || address >= GOAL_GATE_MODELS + COURSES * 4 * 4) {
        return 0;
    }
    entry = (address - GOAL_GATE_MODELS) / 4;
    course = entry / 4;
    return (entry % 4 < 2 && course != 0) || course == 2 || course == 7;
}

static void *MadeFind(s32 file, u32 address, s32 kind) {
    s32 i;

    for (i = 0; i < made_count; i++) {
        if (made[i].file == file && made[i].address == address && made[i].kind == kind) {
            return made[i].native;
        }
    }
    return NULL;
}

static void MadeAdd(s32 file, u32 address, s32 kind, void *native) {
    if (made_count == made_room) {
        made_room = made_room == 0 ? 256 : made_room * 2;
        made = realloc(made, made_room * sizeof(*made));
        if (made == NULL) {
            conv_stop("out of memory");
        }
    }
    made[made_count].file = file;
    made[made_count].address = address;
    made[made_count].kind = kind;
    made[made_count].native = native;
    made_count++;
}

/* what the word at an address of a table names, when it is in this file */
static void PointerConvert(u32 address, s32 file, const u8 *model, u32 model_size, const u8 *pictures, u32 pictures_size) {
    u32 value;
    s32 kind;
    s32 count;

    if (PointerFile(address, &kind) != file || GateUnused(address)) {
        return;
    }
    value = sbk_data_word(address);
    if (value == 0 || value & 0x80000000u) {        /* none, or a list of the program's own */
        return;
    }
    if (value >> 24 != SEGMENT_MODEL) {
        conv_stop("the pointer %08X at %08X is not to a model file", value, address);
    }
    if (MadeFind(file, value, kind) != NULL) {
        return;
    }
    if (kind == CONV_VTX) {
        count = (s16)(sbk_data_word(address + (WATER_COUNT - WATER_SOURCE) * 4) >> 16);
        if (count <= 0) {
            conv_stop("the water at %08X has %d corners", address, count);
        }
        MadeAdd(file, value, kind, conv_vertices(model, model_size, pictures, pictures_size, value & 0xFFFFFF, count));
    } else {
        MadeAdd(file, value, kind, conv_list(model, model_size, pictures, pictures_size, value & 0xFFFFFF));
    }
}

/* A model with its pictures, 0 for the boards, whose file has its own. */
static void ModelConvert(s32 file, s32 pictures_file) {
    const u8 *model;
    const u8 *pictures;
    ModelFile *out;
    PicturesFile *out_pictures;
    const Gfx **lists;
    const SbkImage **images;
    u32 model_size;
    u32 pictures_size;
    u32 i;
    s32 first;
    s32 j;

    model = conv_file(file, &model_size);
    pictures = NULL;
    pictures_size = 0;
    if (pictures_file != FILE_NONE) {
        pictures = conv_file(pictures_file, &pictures_size);
    }

    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    first = made_count;
    for (i = 0; i < COUNT(named_lists); i++) {
        if (named_lists[i].file == file) {
            *named_lists[i].list = conv_list(model, model_size, pictures, pictures_size, named_lists[i].offset);
            if (MadeFind(file, SEGMENT_MODEL << 24 | named_lists[i].offset, CONV_GFX) == NULL) {
                MadeAdd(file, SEGMENT_MODEL << 24 | named_lists[i].offset, CONV_GFX, *named_lists[i].list);
            }
        }
    }
    for (i = 0; i < COUNT(tables); i++) {
        for (j = 0; j < tables[i].records * tables[i].record; j++) {
            PointerConvert(tables[i].address + j * 4, file, model, model_size, pictures, pictures_size);
        }
    }
    for (j = 0; j < RIDER_TABLE_COUNT * RIDERS; j++) {
        PointerConvert(RIDER_TABLES + j * 4, file, model, model_size, pictures, pictures_size);
    }
    lists = sbk_pack_alloc((made_count - first) * sizeof(*lists));
    for (j = first; j < made_count; j++) {
        if (made[j].kind == CONV_GFX) {
            lists[out->list_count++] = made[j].native;
        }
    }
    if (out->list_count == 0) {
        conv_stop("nothing draws model file %d", file);
    }
    out->lists = lists;
    sbk_pack_end(out);

    if (pictures_file != FILE_NONE) {
        sbk_pack_begin(pictures_file);
        out_pictures = sbk_pack_alloc(sizeof(*out_pictures));
        out_pictures->image_count = sbk_image_count();
        images = sbk_pack_alloc(out_pictures->image_count * sizeof(*images));
        for (j = 0; j < out_pictures->image_count; j++) {
            images[j] = sbk_image_at(j);
        }
        out_pictures->images = images;
        sbk_pack_end(out_pictures);
    }
}

void conv_models(void) {
    s32 i;

    for (i = 0; i < COURSES; i++) {
        ModelConvert(FILE_COURSE_0_MODEL + i, FILE_COURSE_0_PICTURES + i);
    }
    ModelConvert(FILE_REWARD_STAND_MODEL, FILE_REWARD_STAND_PICTURES);
    ModelConvert(FILE_TITLE_SCENERY_MODEL, FILE_TITLE_SCENERY_PICTURES);
    ModelConvert(FILE_COURSE_THINGS_MODEL, FILE_COURSE_THINGS_PICTURES);
    ModelConvert(FILE_BOARD_MODELS, FILE_NONE);
    for (i = 0; i < RIDERS; i++) {
        ModelConvert(FILE_RIDER_0_MODEL + i, FILE_RIDER_0_PICTURES + i);
    }
}

void *conv_segment_pointer(u32 symbol, u32 offset, u32 value, int kind) {
    void *native;
    s32 file;
    s32 known;

    if (value == 0) {
        return NULL;
    }
    file = PointerFile(symbol + offset, &known);
    if (file == FILE_NONE) {
        conv_stop("%08X at %08X + 0x%X names a model file, and it is not known which", value, symbol, offset);
    }
    if (kind != known) {
        conv_stop("%08X at %08X + 0x%X is declared to point at something else than it does", value, symbol, offset);
    }
    if (GateUnused(symbol + offset)) {
        return NULL;
    }
    native = MadeFind(file, value, kind);
    if (native == NULL) {
        conv_stop("%08X at %08X + 0x%X names what has not been converted", value, symbol, offset);
    }
    return native;
}
