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

extern s16 course;

/*
 * @routine 80043950 CourseLoadFiles
 * WHAT IT DOES: Loads the files of the race's course and those every course uses.
 * HOW: The course's files are found by its number; GroundInit finds the ground's
 *   tables. Every course but 7 has a sheet of sprites too. Then the files for what
 *   stands on a course.
 * Entry: nothing; the course is in course. Exit: nothing.
 */
void CourseLoadFiles(void) {
    if (course >= 0 && course <= 9) {
        FileLoad(FILE_COURSE_0_MODEL + course, COURSE_MODEL);
        FileLoad(FILE_COURSE_0_PICTURES + course, COURSE_PICTURES);
        FileLoad(FILE_COURSE_0_GROUND + course, COURSE_GROUND);
        GroundInit();
        if (course != 7) {
            FileLoad(FILE_COURSE_0_SPRITES + course, COURSE_SPRITES);
        }
    }
    FileLoad(FILE_COURSE_THINGS_MODEL, THINGS_MODEL);
    FileLoad(FILE_COURSE_THINGS_PICTURES, THINGS_PICTURES);
    FileLoad(FILE_EFFECT_SPRITES, EFFECT_SPRITES);
    FileLoad(FILE_SNOWFLAKE_SPRITES, SNOWFLAKE_SPRITES);
}

/*
 * @routine 800440F4 CourseLoadRiders
 * WHAT IT DOES: Loads the boards and each rider that takes part.
 * HOW: A rider's files are found by who he is, character.
 * Entry: nothing; the riders are set. Exit: nothing.
 */
void CourseLoadRiders(void) {
    s32 i;

    FileLoad(FILE_BOARD_MODELS, BOARD_MODEL);
    FileLoad(FILE_BOARD_DESIGNS, BOARD_PICTURES);
    for (i = 0; i < 4; i++) {
        if (riders[i].takes_part != 0) {
            FileLoad(FILE_RIDER_0_MODEL + riders[i].character, RIDER_MODEL + i);
            FileLoad(FILE_RIDER_0_PICTURES + riders[i].character, RIDER_PICTURES + i);
            FileLoad(FILE_RIDER_0_MOTIONS + riders[i].character, RIDER_MOTIONS + i);
        }
    }
    FileLoad(FILE_SHOT_SPRITES, SHOT_SPRITES);
}
