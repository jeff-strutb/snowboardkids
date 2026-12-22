/* Where each course's files lie in the cartridge, and what is known of a course
 * beside them. Files are packed; the loader gets where one starts and ends and
 * how long it is unpacked. The files all courses share are here too. */
#include "sbk2.h"

typedef struct PackedFile {
    u8 *start;
    u8 *end;
    s32 size; /* unpacked */
} PackedFile;

typedef struct PlainFile {
    u8 *start;
    u8 *end;
} PlainFile;

/* What a course is told by. */
typedef struct CourseFacts {
    /* 0x00 */ s32 goal_x;
    /* 0x04 */ s32 goal_z;
    /* 0x08 */ s32 pad08[9];
} CourseFacts; /* 0x2C */

extern CourseFacts course_facts[16];
extern PackedFile course_first_files[16];
extern PackedFile course_second_files[16];
extern PlainFile course_plain_files[16];
extern PackedFile course_third_files[16];
extern void *course_first_records[16];
extern void *course_second_records[16];
extern void *course_third_records[16];

/* places in the cartridge */
extern u8 course_plain_file[];
extern u8 course_plain_file_end[];
extern u8 course_shared_file_1[];
extern u8 course_shared_file_1_end[];
extern u8 course_shared_file_2[];
extern u8 course_shared_file_3[], course_shared_file_2_end[];
extern u8 course_shared_file_4[], course_shared_file_3_end[];
extern u8 course_shared_file_5[], course_shared_file_4_end[];
extern u8 course_shared_file_6[], course_shared_file_5_end[];
extern u8 course_shared_file_6_end[];

/*
 * @routine 80055D10 CourseFactsFind
 * WHAT IT DOES: Finds what is known of a course: where its goal is and more.
 * HOW: A table of 16.
 * Entry: the course. Exit: its record.
 */
CourseFacts *CourseFactsFind(s32 course) {
    return &course_facts[course];
}

/*
 * @routine 80055D34 CourseLoadFirstFile
 * WHAT IT DOES: Loads the first of a course's three packed files.
 * HOW: Looks it up in its table and asks for it.
 * Entry: the course. Exit: the memory it goes to.
 */
void *CourseLoadFirstFile(s32 course) {
    return LoadPacked(course_first_files[course].start, course_first_files[course].end, course_first_files[course].size);
}

/*
 * @routine 80055D7C CourseLoadSecondFile
 * WHAT IT DOES: Loads the second of a course's three packed files.
 * HOW: Looks it up in its table and asks for it.
 * Entry: the course. Exit: the memory it goes to.
 */
void *CourseLoadSecondFile(s32 course) {
    return LoadPacked(course_second_files[course].start, course_second_files[course].end, course_second_files[course].size);
}

/*
 * @routine 80055DC4 CourseLoadPlainFile
 * WHAT IT DOES: Loads the one file of a course that is not packed.
 * HOW: Looks it up in its table and asks for it.
 * Entry: the course. Exit: the memory it goes to.
 */
void *CourseLoadPlainFile(s32 course) {
    return LoadPlain(course_plain_files[course].start, course_plain_files[course].end);
}

/*
 * @routine 80055DF8 CourseLoadThirdFile
 * WHAT IT DOES: Loads the third of a course's packed files, the largest.
 * HOW: Looks it up in its table and asks for it.
 * Entry: the course. Exit: the memory it goes to.
 */
void *CourseLoadThirdFile(s32 course) {
    return LoadPacked(course_third_files[course].start, course_third_files[course].end, course_third_files[course].size);
}

/*
 * @routine 80055E40 CourseFirstRecord
 * WHAT IT DOES: Finds the first of three records the program holds for a course.
 * HOW: A table of 16.
 * Entry: the course. Exit: the record.
 */
void *CourseFirstRecord(s32 course) {
    return course_first_records[course];
}

/*
 * @routine 80055E54 CourseSecondRecord
 * WHAT IT DOES: Finds the second of three records the program holds for a course.
 * HOW: A table of 16.
 * Entry: the course. Exit: the record.
 */
void *CourseSecondRecord(s32 course) {
    return course_second_records[course];
}

/*
 * @routine 80055E68 CourseThirdRecord
 * WHAT IT DOES: Finds the third of three records the program holds for a course.
 * HOW: A table of 16.
 * Entry: the course. Exit: the record.
 */
void *CourseThirdRecord(s32 course) {
    return course_third_records[course];
}

/*
 * @routine 80055E7C CommonLoadPlainFile
 * WHAT IT DOES: Loads the file that is not packed and lies before those of the courses.
 * HOW: Asks for a file that is not packed.
 * Entry: nothing. Exit: the memory it goes to.
 */
void *CommonLoadPlainFile(void) {
    return LoadPlain(course_plain_file, course_plain_file_end);
}

/*
 * @routine 80055EA4 CommonLoadPackedFile
 * WHAT IT DOES: Loads the packed file that goes with CommonLoadPlainFile's; the same things use both.
 * HOW: Asks for it by its place in the cartridge.
 * Entry: nothing. Exit: the memory it goes to.
 */
void *CommonLoadPackedFile(void) {
    return LoadPacked(course_shared_file_1, course_shared_file_1_end, 0x5740);
}

/*
 * @routine 80055ED0 CourseThingsLoadLargeFile
 * WHAT IT DOES: Loads the large packed file many things on a course are drawn from.
 * HOW: Asks for it by its place in the cartridge.
 * Entry: nothing. Exit: the memory it goes to.
 */
void *CourseThingsLoadLargeFile(void) {
    return LoadPacked(course_shared_file_2, course_shared_file_2_end, 0x5E28);
}

/*
 * @routine 80055EFC CourseThingsLoadSecondSmall
 * WHAT IT DOES: Loads the second small packed file for things on a course.
 * HOW: Asks for it by its place in the cartridge.
 * Entry: nothing. Exit: the memory it goes to.
 */
void *CourseThingsLoadSecondSmall(void) {
    return LoadPacked(course_shared_file_4, course_shared_file_4_end, 0xE08);
}

/*
 * @routine 80055F28 CourseThingsLoadThirdSmall
 * WHAT IT DOES: Loads the third small packed file for things on a course.
 * HOW: Asks for it by its place in the cartridge.
 * Entry: nothing. Exit: the memory it goes to.
 */
void *CourseThingsLoadThirdSmall(void) {
    return LoadPacked(course_shared_file_5, course_shared_file_5_end, 0x868);
}

/*
 * @routine 80055F54 CourseThingsLoadFourthSmall
 * WHAT IT DOES: Loads the fourth small packed file for things on a course.
 * HOW: Asks for it by its place in the cartridge.
 * Entry: nothing. Exit: the memory it goes to.
 */
void *CourseThingsLoadFourthSmall(void) {
    return LoadPacked(course_shared_file_6, course_shared_file_6_end, 0xA88);
}

/*
 * @routine 80055F80 CourseThingsLoadFirstSmall
 * WHAT IT DOES: Loads the first small packed file, which menus use too.
 * HOW: Asks for it by its place in the cartridge.
 * Entry: nothing. Exit: the memory it goes to.
 */
void *CourseThingsLoadFirstSmall(void) {
    return LoadPacked(course_shared_file_3, course_shared_file_3_end, 0x438);
}
