/* Which files each course has, and what is known of a course beside them. The files all
 * courses share are here too. */
#include "sbk2.h"

extern CourseFacts course_facts[COURSES];
extern PackedFile course_first_files[COURSES];
extern PackedFile course_second_files[COURSES];
extern RawFile course_plain_files[COURSES];
extern PackedFile course_third_files[COURSES];
extern ModelLists *course_first_records[COURSES];
extern ModelLists *course_second_records[COURSES];
extern ModelLists *course_third_records[COURSES];

/*
 * @routine 80055D10 CourseFactsFind
 * WHAT IT DOES: Finds what is known of a course: where its goal is and more.
 * HOW: A table of 16.
 * Entry: the course. Exit: its record.
 */
const CourseFacts *CourseFactsFind(s32 course) {
    return &course_facts[course];
}

/*
 * @routine 80055D34 CourseLoadFirstFile
 * WHAT IT DOES: Loads the ground of a course.
 * HOW: Looks it up in its table and asks for it.
 * Entry: the course. Exit: the file.
 */
const GroundFile *CourseLoadFirstFile(s32 course) {
    return LoadPacked(course_first_files[course].file);
}

/*
 * @routine 80055D7C CourseLoadSecondFile
 * WHAT IT DOES: Loads the sheet of a course's own pictures.
 * HOW: Looks it up in its table and asks for it.
 * Entry: the course. Exit: the file.
 */
const SpriteSheet *CourseLoadSecondFile(s32 course) {
    return LoadPacked(course_second_files[course].file);
}

/*
 * @routine 80055DC4 CourseLoadPlainFile
 * WHAT IT DOES: Loads the shapes of a course's models.
 * HOW: Looks it up in its table and asks for it.
 * Entry: the course. Exit: the file.
 */
const void *CourseLoadPlainFile(s32 course) {
    return LoadPlain(course_plain_files[course].file);
}

/*
 * @routine 80055DF8 CourseLoadThirdFile
 * WHAT IT DOES: Loads the pictures of a course's models.
 * HOW: Looks it up in its table and asks for it.
 * Entry: the course. Exit: the file.
 */
const void *CourseLoadThirdFile(s32 course) {
    return LoadPacked(course_third_files[course].file);
}

/*
 * @routine 80055E40 CourseFirstRecord
 * WHAT IT DOES: Finds the lists of a course's model.
 * HOW: A table of 16.
 * Entry: the course. Exit: the record.
 */
const ModelLists *CourseFirstRecord(s32 course) {
    return course_first_records[course];
}

/*
 * @routine 80055E54 CourseSecondRecord
 * WHAT IT DOES: Finds the lists of a course's sky.
 * HOW: A table of 16.
 * Entry: the course. Exit: the record, or NULL when it has none.
 */
const ModelLists *CourseSecondRecord(s32 course) {
    return course_second_records[course];
}

/*
 * @routine 80055E68 CourseThirdRecord
 * WHAT IT DOES: Finds the lists of the third model the program holds for a course.
 * HOW: A table of 16.
 * Entry: the course. Exit: the record.
 */
const ModelLists *CourseThirdRecord(s32 course) {
    return course_third_records[course];
}

/*
 * @routine 80055E7C CommonLoadPlainFile
 * WHAT IT DOES: Loads the shapes of the models that stand on all courses.
 * HOW: Asks for the file.
 * Entry: nothing. Exit: the file.
 */
const void *CommonLoadPlainFile(void) {
    return LoadPlain(FILE_COURSE_THINGS_SHAPES);
}

/*
 * @routine 80055EA4 CommonLoadPackedFile
 * WHAT IT DOES: Loads the pictures that go with CommonLoadPlainFile's shapes.
 * HOW: Asks for the file.
 * Entry: nothing. Exit: the file.
 */
const void *CommonLoadPackedFile(void) {
    return LoadPacked(FILE_COURSE_THINGS_PICTURES);
}

/*
 * @routine 80055ED0 CourseThingsLoadLargeFile
 * WHAT IT DOES: Loads the large sheet many things on a course are drawn from.
 * HOW: Asks for the file.
 * Entry: nothing. Exit: the file.
 */
const SpriteSheet *CourseThingsLoadLargeFile(void) {
    return LoadPacked(FILE_COURSE_PANEL_SPRITES);
}

/*
 * @routine 80055EFC CourseThingsLoadSecondSmall
 * WHAT IT DOES: Loads the second small sheet for things on a course.
 * HOW: Asks for the file.
 * Entry: nothing. Exit: the file.
 */
const SpriteSheet *CourseThingsLoadSecondSmall(void) {
    return LoadPacked(FILE_COURSE_SMALL_SPRITES_2);
}

/*
 * @routine 80055F28 CourseThingsLoadThirdSmall
 * WHAT IT DOES: Loads the third small sheet for things on a course.
 * HOW: Asks for the file.
 * Entry: nothing. Exit: the file.
 */
const SpriteSheet *CourseThingsLoadThirdSmall(void) {
    return LoadPacked(FILE_COURSE_SMALL_SPRITES_3);
}

/*
 * @routine 80055F54 CourseThingsLoadFourthSmall
 * WHAT IT DOES: Loads the fourth small sheet for things on a course.
 * HOW: Asks for the file.
 * Entry: nothing. Exit: the file.
 */
const SpriteSheet *CourseThingsLoadFourthSmall(void) {
    return LoadPacked(FILE_COURSE_SMALL_SPRITES_4);
}

/*
 * @routine 80055F80 CourseThingsLoadFirstSmall
 * WHAT IT DOES: Loads the first small sheet, which menus use too.
 * HOW: Asks for the file.
 * Entry: nothing. Exit: the file.
 */
const SpriteSheet *CourseThingsLoadFirstSmall(void) {
    return LoadPacked(FILE_PAPER_SPRITES);
}
