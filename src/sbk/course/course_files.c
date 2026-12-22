/* What a race is loaded with: the course's own files, then the riders'. */
#include "sbk.h"

/* Where each file's block is kept, as places in loaded_blocks. */
enum {
    COURSE_MODEL = 8,
    COURSE_PICTURES,
    THINGS_MODEL,
    THINGS_PICTURES,
    BOARD_MODEL,
    BOARD_PICTURES,
    RIDER_MODEL,            /* one for each rider */
    RIDER_PICTURES = 18,    /* one for each rider */
    RIDER_MOTIONS = 22,     /* one for each rider */
    COURSE_GROUND = 27,
    EFFECT_SPRITES,
    COURSE_SPRITES,
    SHOT_SPRITES,
    SNOWFLAKE_SPRITES = 42
};

/* The files, in the ROM's order: each ends where the next begins. */
extern u8 course_0_model_file[];
extern u8 course_1_model_file[];
extern u8 course_2_model_file[];
extern u8 course_3_model_file[];
extern u8 course_4_model_file[];
extern u8 course_5_model_file[];
extern u8 course_6_model_file[];
extern u8 course_7_model_file[];
extern u8 course_8_model_file[];
extern u8 course_9_model_file[];
extern u8 reward_stand_model_file[];
extern u8 course_things_model_file[];
extern u8 board_models_file[];
extern u8 rider_0_model_file[];
extern u8 course_0_pictures_file[];
extern u8 course_1_pictures_file[];
extern u8 course_2_pictures_file[];
extern u8 course_3_pictures_file[];
extern u8 course_4_pictures_file[];
extern u8 course_5_pictures_file[];
extern u8 course_6_pictures_file[];
extern u8 course_7_pictures_file[];
extern u8 course_8_pictures_file[];
extern u8 course_9_pictures_file[];
extern u8 course_things_pictures_file[];
extern u8 reward_stand_pictures_file[];
extern u8 effect_sprites_file[];
extern u8 course_0_sprites_file[];
extern u8 course_1_sprites_file[];
extern u8 course_2_sprites_file[];
extern u8 course_3_sprites_file[];
extern u8 course_4_sprites_file[];
extern u8 course_5_sprites_file[];
extern u8 course_6_sprites_file[];
extern u8 course_8_sprites_file[];
extern u8 course_9_sprites_file[];
extern u8 board_designs_file[];
extern u8 option_labels_file[];
extern u8 course_0_ground_file[];
extern u8 course_1_ground_file[];
extern u8 course_2_ground_file[];
extern u8 course_3_ground_file[];
extern u8 course_4_ground_file[];
extern u8 course_5_ground_file[];
extern u8 course_6_ground_file[];
extern u8 course_7_ground_file[];
extern u8 course_8_ground_file[];
extern u8 course_9_ground_file[];
extern u8 small_letters_file[];
extern u8 shot_sprites_file[];
extern u8 panel_sprites_file[];
extern u8 snowflake_sprites_file[];
extern u8 title_sprites_file[];

/* The riders' files, by rider: the start and the end of each. */
extern u8 *rider_model_rom_files[12]; /* models */
extern u8 *rider_picture_rom_files[12]; /* pictures */
extern u8 *rider_motion_rom_files[12]; /* motions */
extern s16 loaded_blocks[];
extern s16 course;

s32 MemoryTake(u32 size);
u8 *MemoryAddress(s32 block);
void MemoryFix(s32 block);
void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void GroundInit(void);
void CartRead(u8 *rom, void *to, s32 size);

/*
 * @routine 80043950 CourseLoadFiles
 * WHAT IT DOES: Loads the files of the race's course and those every course uses.
 * HOW: The course's model is read as it is into a block that must not move; its
 *   pictures and its ground are unpacked, and GroundInit finds the ground's tables. One
 *   more packed file goes with every course but 7. Then the files for what stands on a
 *   course.
 * Entry: nothing; the course is in course. Exit: nothing.
 */
void CourseLoadFiles(void) {
    u8 *to;
    u32 size;

    switch (course) {
    case 0:
        size = course_1_model_file - course_0_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_0_model_file, to, size);
        FileLoadPacked(course_0_pictures_file, course_1_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_0_ground_file, course_1_ground_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_0_sprites_file, course_1_sprites_file, COURSE_SPRITES);
        break;
    case 1:
        size = course_2_model_file - course_1_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_1_model_file, to, size);
        FileLoadPacked(course_1_pictures_file, course_2_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_1_ground_file, course_2_ground_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_1_sprites_file, course_2_sprites_file, COURSE_SPRITES);
        break;
    case 2:
        size = course_3_model_file - course_2_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_2_model_file, to, size);
        FileLoadPacked(course_2_pictures_file, course_3_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_2_ground_file, course_3_ground_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_2_sprites_file, course_3_sprites_file, COURSE_SPRITES);
        break;
    case 3:
        size = course_4_model_file - course_3_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_3_model_file, to, size);
        FileLoadPacked(course_3_pictures_file, course_4_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_3_ground_file, course_4_ground_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_3_sprites_file, course_4_sprites_file, COURSE_SPRITES);
        break;
    case 4:
        size = course_5_model_file - course_4_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_4_model_file, to, size);
        FileLoadPacked(course_4_pictures_file, course_5_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_4_ground_file, course_5_ground_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_4_sprites_file, course_5_sprites_file, COURSE_SPRITES);
        break;
    case 5:
        size = course_6_model_file - course_5_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_5_model_file, to, size);
        FileLoadPacked(course_5_pictures_file, course_6_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_5_ground_file, course_6_ground_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_5_sprites_file, course_6_sprites_file, COURSE_SPRITES);
        break;
    case 6:
        size = course_7_model_file - course_6_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_6_model_file, to, size);
        FileLoadPacked(course_6_pictures_file, course_7_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_6_ground_file, course_7_ground_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_6_sprites_file, course_8_sprites_file, COURSE_SPRITES);
        break;
    case 7:
        size = course_8_model_file - course_7_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_7_model_file, to, size);
        FileLoadPacked(course_7_pictures_file, course_8_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_7_ground_file, course_8_ground_file, COURSE_GROUND);
        GroundInit();
        break;
    case 8:
        size = course_9_model_file - course_8_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_8_model_file, to, size);
        FileLoadPacked(course_8_pictures_file, course_9_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_8_ground_file, course_9_ground_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_8_sprites_file, course_9_sprites_file, COURSE_SPRITES);
        break;
    case 9:
        size = reward_stand_model_file - course_9_model_file;
        loaded_blocks[COURSE_MODEL] = MemoryTake(size);
        MemoryFix(loaded_blocks[COURSE_MODEL]);
        to = MemoryAddress(loaded_blocks[COURSE_MODEL]);
        CartRead(course_9_model_file, to, size);
        FileLoadPacked(course_9_pictures_file, course_things_pictures_file, COURSE_PICTURES);
        FileLoadPacked(course_9_ground_file, small_letters_file, COURSE_GROUND);
        GroundInit();
        FileLoadPacked(course_9_sprites_file, board_designs_file, COURSE_SPRITES);
        break;
    }
    size = board_models_file - course_things_model_file;
    loaded_blocks[THINGS_MODEL] = MemoryTake(size);
    MemoryFix(loaded_blocks[THINGS_MODEL]);
    to = MemoryAddress(loaded_blocks[THINGS_MODEL]);
    CartRead(course_things_model_file, to, size);
    FileLoadPacked(course_things_pictures_file, reward_stand_pictures_file, THINGS_PICTURES);
    FileLoadPacked(effect_sprites_file, course_0_sprites_file, EFFECT_SPRITES);
    FileLoadPacked(snowflake_sprites_file, title_sprites_file, SNOWFLAKE_SPRITES);
}

/*
 * @routine 800440F4 CourseLoadRiders
 * WHAT IT DOES: Loads the boards and each rider that takes part.
 * HOW: The models are read as they are, the pictures and motions unpacked. A
 *   rider's files are found by who he is, character, in three tables.
 * Entry: nothing; the riders are set. Exit: nothing.
 */
void CourseLoadRiders(void) {
    s32 i;
    s32 size;
    u8 *to;

    loaded_blocks[BOARD_MODEL] = MemoryTake(rider_0_model_file - board_models_file);
    to = MemoryAddress(loaded_blocks[BOARD_MODEL]);
    CartRead(board_models_file, to, rider_0_model_file - board_models_file);
    FileLoadPacked(board_designs_file, option_labels_file, BOARD_PICTURES);
    for (i = 0; i < 4; i++) {
        if (riders[i].takes_part != 0) {
            size = rider_model_rom_files[riders[i].character * 2 + 1] - rider_model_rom_files[riders[i].character * 2];
            loaded_blocks[RIDER_MODEL + i] = MemoryTake(size);
            to = MemoryAddress(loaded_blocks[RIDER_MODEL + i]);
            CartRead(rider_model_rom_files[riders[i].character * 2], to, size);
            FileLoadPacked(rider_picture_rom_files[riders[i].character * 2], rider_picture_rom_files[riders[i].character * 2 + 1], i + RIDER_PICTURES);
            FileLoadPacked(rider_motion_rom_files[riders[i].character * 2], rider_motion_rom_files[riders[i].character * 2 + 1], i + RIDER_MOTIONS);
        }
    }
    FileLoadPacked(shot_sprites_file, panel_sprites_file, SHOT_SPRITES);
}
