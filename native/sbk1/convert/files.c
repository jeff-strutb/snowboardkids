/* files.c: where each of the game's files lies on the cartridge, and its bytes as
 * they lay in the console's memory. */
#include <stdarg.h>
#include <stdlib.h>
#include "convert.h"

#define ROM_SIZE 0x800000
#define RIDERS 6
#define DEMOS 5
#define LESSONS 12
#define SONGS 19

/* The tables of the program that say where a run of files lies. */
#define RIDER_MODEL_ROM_FILES 0x800D4020    /* a start and an end for each */
#define RIDER_PICTURE_ROM_FILES 0x800D4050
#define RIDER_MOTION_ROM_FILES 0x800D4080
#define DEMO_RACES 0x800BB834               /* records of 0x10, the start at 4 and the end at 8 */
#define LESSON_RUNS 0x800D3C00              /* records of 0xC, the same */
#define SONG_TABLE 0x800DBC5C

enum { RAW, PACKED };

typedef struct Place {
    u32 start;
    u32 end;
    s32 kind;
} Place;

/* Where a file lies alone, in the cartridge's own order; the runs of files the program
 * has a table of are put in from there. */
static Place places[FILES] = {
    [FILE_COURSE_0_MODEL + 0] = {0x0E35C0, 0x0EC9A0, RAW},
    [FILE_COURSE_0_MODEL + 1] = {0x0EC9A0, 0x0F6160, RAW},
    [FILE_COURSE_0_MODEL + 2] = {0x0F6160, 0x0FEDA0, RAW},
    [FILE_COURSE_0_MODEL + 3] = {0x0FEDA0, 0x10AAB0, RAW},
    [FILE_COURSE_0_MODEL + 4] = {0x10AAB0, 0x118670, RAW},
    [FILE_COURSE_0_MODEL + 5] = {0x118670, 0x125C90, RAW},
    [FILE_COURSE_0_MODEL + 6] = {0x125C90, 0x131A90, RAW},
    [FILE_COURSE_0_MODEL + 7] = {0x131A90, 0x1384B0, RAW},
    [FILE_COURSE_0_MODEL + 8] = {0x1384B0, 0x13F3B0, RAW},
    [FILE_COURSE_0_MODEL + 9] = {0x13F3B0, 0x145380, RAW},
    [FILE_REWARD_STAND_MODEL] = {0x145380, 0x1467B0, RAW},
    [FILE_TITLE_SCENERY_MODEL] = {0x1467B0, 0x147910, RAW},
    [FILE_COURSE_THINGS_MODEL] = {0x147910, 0x14B450, RAW},
    [FILE_BOARD_MODELS] = {0x14B450, 0x1502A0, RAW},

    [FILE_COURSE_0_PICTURES + 0] = {0x163410, 0x171480, PACKED},
    [FILE_COURSE_0_PICTURES + 1] = {0x171480, 0x17D220, PACKED},
    [FILE_COURSE_0_PICTURES + 2] = {0x17D220, 0x186910, PACKED},
    [FILE_COURSE_0_PICTURES + 3] = {0x186910, 0x197490, PACKED},
    [FILE_COURSE_0_PICTURES + 4] = {0x197490, 0x1A5620, PACKED},
    [FILE_COURSE_0_PICTURES + 5] = {0x1A5620, 0x1B3160, PACKED},
    [FILE_COURSE_0_PICTURES + 6] = {0x1B3160, 0x1C24B0, PACKED},
    [FILE_COURSE_0_PICTURES + 7] = {0x1C24B0, 0x1C9630, PACKED},
    [FILE_COURSE_0_PICTURES + 8] = {0x1C9630, 0x1D3070, PACKED},
    [FILE_COURSE_0_PICTURES + 9] = {0x1D3070, 0x1D82B0, PACKED},
    [FILE_COURSE_THINGS_PICTURES] = {0x1D82B0, 0x1DCED0, PACKED},
    [FILE_REWARD_STAND_PICTURES] = {0x1DCED0, 0x1DE360, PACKED},
    [FILE_TITLE_SCENERY_PICTURES] = {0x1DE360, 0x1E0F70, PACKED},

    [FILE_REWARD_WORDS] = {0x1E0F70, 0x1E19C0, PACKED},
    [FILE_EFFECT_SPRITES] = {0x1E74E0, 0x1EC0F0, PACKED},
    [FILE_COURSE_0_SPRITES + 0] = {0x1EC0F0, 0x1EC4A0, PACKED},
    [FILE_COURSE_0_SPRITES + 1] = {0x1EC4A0, 0x1EC810, PACKED},
    [FILE_COURSE_0_SPRITES + 2] = {0x1EC810, 0x1ECD00, PACKED},
    [FILE_COURSE_0_SPRITES + 3] = {0x1ECD00, 0x1ED910, PACKED},
    [FILE_COURSE_0_SPRITES + 4] = {0x1ED910, 0x1EDC80, PACKED},
    [FILE_COURSE_0_SPRITES + 5] = {0x1EDC80, 0x1EE060, PACKED},
    [FILE_COURSE_0_SPRITES + 6] = {0x1EE060, 0x1EEEA0, PACKED},
    [FILE_COURSE_0_SPRITES + 8] = {0x1EEEA0, 0x1EF1D0, PACKED},
    [FILE_COURSE_0_SPRITES + 9] = {0x1EF1D0, 0x1EF530, PACKED},
    [FILE_BOARD_DESIGNS] = {0x1EF530, 0x1F1A90, PACKED},
    [FILE_OPTION_LABELS] = {0x1F1A90, 0x1F2220, PACKED},

    [FILE_FIGURE_MOTIONS] = {0x215BE0, 0x21D9D0, PACKED},
    [FILE_COURSE_0_GROUND + 0] = {0x21D9D0, 0x222500, PACKED},
    [FILE_COURSE_0_GROUND + 1] = {0x222500, 0x2274A0, PACKED},
    [FILE_COURSE_0_GROUND + 2] = {0x2274A0, 0x22AE50, PACKED},
    [FILE_COURSE_0_GROUND + 3] = {0x22AE50, 0x2308E0, PACKED},
    [FILE_COURSE_0_GROUND + 4] = {0x2308E0, 0x2349E0, PACKED},
    [FILE_COURSE_0_GROUND + 5] = {0x2349E0, 0x23A7D0, PACKED},
    [FILE_COURSE_0_GROUND + 6] = {0x23A7D0, 0x23E9D0, PACKED},
    [FILE_COURSE_0_GROUND + 7] = {0x23E9D0, 0x23FCC0, PACKED},
    [FILE_COURSE_0_GROUND + 8] = {0x23FCC0, 0x241160, PACKED},
    [FILE_COURSE_0_GROUND + 9] = {0x241160, 0x2427D0, PACKED},

    [FILE_SMALL_LETTERS] = {0x2427D0, 0x243270, PACKED},
    [FILE_SHOT_SPRITES] = {0x243270, 0x245A80, PACKED},
    [FILE_PANEL_SPRITES] = {0x245A80, 0x24C8E0, PACKED},
    [FILE_OPENING_SCENE_INPUTS] = {0x24C8E0, 0x24DBE0, PACKED},
    [FILE_WAVE_BANK] = {0x275A90, 0x27E290, PACKED},
    [FILE_WAVES] = {0x27E290, 0x541D50, RAW},

    [FILE_BIG_LETTERS] = {0x593D10, 0x598A70, PACKED},
    [FILE_NARROW_LETTERS] = {0x598A70, 0x59AAA0, PACKED},
    [FILE_MENU_WINDOWS] = {0x59AAA0, 0x59DFE0, PACKED},
    [FILE_MENU_BACKGROUND] = {0x59DFE0, 0x59E7F0, PACKED},
    [FILE_MAIN_MENU_SPRITES] = {0x5A1ED0, 0x5C5320, PACKED},
    [FILE_BOARD_MENU_SPRITES] = {0x5CBA80, 0x5CCD40, PACKED},
    [FILE_SKILL_MENU_PICTURES] = {0x5CCD40, 0x5D4280, PACKED},
    [FILE_SHOP_SPRITES] = {0x5D4280, 0x5DAF30, PACKED},
    [FILE_SNOWFLAKE_SPRITES] = {0x5DAF30, 0x5DB9D0, PACKED},
    [FILE_TITLE_SPRITES] = {0x5DB9D0, 0x5DCBE0, PACKED},
    [FILE_TITLE_BACKGROUND] = {0x5DCBE0, 0x5DFDD0, PACKED},
    [FILE_PAK_NOTES_SPRITES] = {0x5DFDD0, 0x5E0350, PACKED},
    [FILE_PAK_NOTES_BACKGROUND] = {0x5E0350, 0x5E0E40, PACKED},
    [FILE_SECOND_LOGO] = {0x5E0E40, 0x5E26E0, PACKED},
    [FILE_FIRST_LOGO] = {0x5E26E0, 0x5E34A0, PACKED},
    [FILE_ENDING_MOTIONS] = {0x5E34A0, 0x608560, PACKED},
    [FILE_ENDING_SPRITES] = {0x608560, 0x609AA0, PACKED},
    [FILE_ENDING_BACKDROP] = {0x609AA0, 0x60ECB0, PACKED},
    [FILE_ENDING_FRONT] = {0x60ECB0, 0x60F1A0, PACKED},
    [FILE_MESSAGE_WINDOW] = {0x60F1A0, 0x60F990, PACKED},
};

/* what conv_file has given out */
static struct { const u8 *bytes; u32 size; } given[FILES];
static s32 places_complete;

void conv_stop(const char *format, ...) {
    va_list args;

    va_start(args, format);
    fprintf(stderr, "convert: ");
    vfprintf(stderr, format, args);
    fprintf(stderr, "\n");
    va_end(args);
    sbk_convert_stop();
}

/* a run of files from a table: count of them, their starts step bytes apart, each end
 * in the word after the start */
static void PlacesFromTable(s32 file, s32 count, u32 table, u32 step, s32 kind) {
    s32 i;

    for (i = 0; i < count; i++) {
        places[file + i].start = sbk_data_word(table + i * step);
        places[file + i].end = sbk_data_word(table + i * step + 4);
        places[file + i].kind = kind;
        if (file + i == FILE_LESSON_0_INPUTS && places[file + i].start == 0) {
            continue;       /* the lesson that has none */
        }
        if (places[file + i].start == 0 || places[file + i].end <= places[file + i].start || places[file + i].end > ROM_SIZE) {
            conv_stop("the program's table at %08X puts file %d at %06X to %06X", table, file + i, places[file + i].start, places[file + i].end);
        }
    }
}

static void PlacesComplete(void) {
    if (places_complete) {
        return;
    }
    places_complete = 1;
    PlacesFromTable(FILE_RIDER_0_MODEL, RIDERS, RIDER_MODEL_ROM_FILES, 8, RAW);
    PlacesFromTable(FILE_RIDER_0_PICTURES, RIDERS, RIDER_PICTURE_ROM_FILES, 8, PACKED);
    PlacesFromTable(FILE_RIDER_0_MOTIONS, RIDERS, RIDER_MOTION_ROM_FILES, 8, PACKED);
    PlacesFromTable(FILE_DEMO_RACE_0_INPUTS, DEMOS, DEMO_RACES + 4, 0x10, PACKED);
    PlacesFromTable(FILE_LESSON_0_INPUTS, LESSONS, LESSON_RUNS + 4, 0xC, PACKED);
    PlacesFromTable(FILE_SONG_0, SONGS, SONG_TABLE, 8, RAW);
}

const u8 *conv_file(s32 file, u32 *size) {
    const Place *place;
    const u8 *bytes;

    if (file <= FILE_NONE || file >= FILES) {
        conv_stop("there is no file %d", file);
    }
    PlacesComplete();
    if (given[file].bytes == NULL) {
        place = &places[file];
        if (place->start == 0) {
            conv_stop("file %d is not on the cartridge", file);
        }
        bytes = sbk_rom_bytes(place->start, place->end - place->start);
        given[file].size = place->end - place->start;
        given[file].bytes = bytes;
        if (place->kind == PACKED) {
            given[file].bytes = conv_unpack(bytes, place->end - place->start, &given[file].size);
        }
    }
    if (size != NULL) {
        *size = given[file].size;
    }
    return given[file].bytes;
}
