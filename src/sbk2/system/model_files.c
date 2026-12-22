/* The files of models, pictures and motions: which part of the game's ROM holds
 * the one that is wanted, and loading it into the scene's memory. Plain files are
 * named by where they begin and end; packed ones also by their size when unpacked. */
#include "sbk2.h"

typedef struct PlainFile {
    void *start;
    void *end;
} PlainFile; /* 0x08 */

typedef struct PackedFile {
    void *start;
    void *end;
    s32 size;
} PackedFile; /* 0x0C */

typedef struct ModelLists ModelLists; /* what a model is drawn from; draw/model_draw.c has the record */

/* The race's memory. */
typedef struct RaceMemory {
    /* 0x00 */ u8 pad00[0x7A];
    /* 0x7A */ u8 course;
} RaceMemory;

#define LOAD_PLAIN(file) LoadPlain((file).start, (file).end)
#define LOAD_PACKED(file) LoadPacked((file).start, (file).end, (file).size)

#define NO_MOTIONS 10   /* the rider without a file of motions */
#define NO_PICTURES 16  /* the board without a file of pictures of its own */
#define COURSE_1_SIZE 0x250
#define COURSE_2_SIZE 0x260
#define COURSE_3_SIZE 0x270

/* By rider, then by look. */
extern PlainFile *rider_model_files[];
extern PackedFile *rider_picture_files[];
extern PackedFile rider_motion_files[];    /* by rider: his motions */
extern ModelLists **rider_plain_lists[];
extern ModelLists **rider_lists[];
extern PackedFile rider_set_pictures[];
/* By board. */
extern PlainFile board_model_files[];
extern PackedFile board_picture_files[];
extern PackedFile board_paint_files[];
extern ModelLists *board_lists[];
extern PackedFile board_pictures_first[];
extern PackedFile board_pictures_second[];
/* Places in the ROM. */
extern u8 rider_shared_pictures_file[];
extern u8 rider_shared_pictures_file_end[];
extern u8 course_rider_pictures_1[];
extern u8 course_rider_pictures_2[], course_rider_pictures_1_end[];
extern u8 course_rider_pictures_3[], course_rider_pictures_2_end[];
extern u8 course_rider_pictures_3_end[];

void *ActorFaceFile(s16 rider, s16 look, s16 which);

/*
 * @routine 8005D990 RiderModelsLoad
 * WHAT IT DOES: Loads the models of a rider in one of his looks.
 * HOW: Finds the file by rider and look; it is a plain one.
 * Entry: the rider, the look. Exit: the memory it is loaded into.
 */
void *RiderModelsLoad(s16 rider, s16 look) {
    return LOAD_PLAIN(rider_model_files[rider][look]);
}

/*
 * @routine 8005D9D0 RiderPicturesLoad
 * WHAT IT DOES: Loads the pictures on a rider's models in one of his looks.
 * HOW: Finds the file by rider and look; it is a packed one.
 * Entry: the rider, the look. Exit: the memory it is loaded into.
 */
void *RiderPicturesLoad(s16 rider, s16 look) {
    PackedFile *looks;

    looks = rider_picture_files[rider];
    return LOAD_PACKED(looks[look]);
}

/*
 * @routine 8005DA20 RiderMotionsLoad
 * WHAT IT DOES: Loads the motions of a rider.
 * HOW: Finds the file by rider; rider 10 has none.
 * Entry: the rider. Exit: the memory it is loaded into, or NULL.
 */
void *RiderMotionsLoad(s16 rider) {
    void *file;

    if (rider != NO_MOTIONS) {
        file = LOAD_PACKED(rider_motion_files[rider]);
    } else {
        file = NULL;
    }
    return file;
}

/*
 * @routine 8005DA84 RiderPlainListsFind
 * WHAT IT DOES: Finds what a rider's models are drawn from, for the course where the riders wear the first set.
 * HOW: Looks it up by rider and look.
 * Entry: the rider, the look. Exit: the display lists of his parts, one record for each.
 */
ModelLists *RiderPlainListsFind(s16 rider, s16 look) {
    return rider_plain_lists[rider][look];
}

/*
 * @routine 8005DAAC RiderListsFind
 * WHAT IT DOES: Finds what a rider's models are drawn from.
 * HOW: Looks it up by rider and look.
 * Entry: the rider, the look. Exit: the display lists of his parts, one record for each.
 */
ModelLists *RiderListsFind(s16 rider, s16 look) {
    return rider_lists[rider][look];
}

/*
 * @routine 8005DAD4 EffectPicturesLoad
 * WHAT IT DOES: Loads the pictures that all of the race's effects share.
 * HOW: One packed file.
 * Entry: nothing. Exit: the memory it is loaded into.
 */
void *EffectPicturesLoad(void) {
    return LoadPacked(rider_shared_pictures_file, rider_shared_pictures_file_end, 0xA518);
}

/*
 * @routine 8005DB00 TaskFileLoad
 * WHAT IT DOES: Loads one of the files that three of the race's tasks draw from.
 * HOW: Finds the packed file by its number.
 * Entry: the number. Exit: the memory it is loaded into.
 */
void *TaskFileLoad(s32 number) {
    return LOAD_PACKED(rider_set_pictures[number]);
}

/*
 * @routine 8005DB48 BoardModelLoad
 * WHAT IT DOES: Loads the model of a snowboard.
 * HOW: Finds the plain file by board.
 * Entry: the board. Exit: the memory it is loaded into.
 */
void *BoardModelLoad(s16 board) {
    return LOAD_PLAIN(board_model_files[board]);
}

/*
 * @routine 8005DB80 BoardPicturesLoad
 * WHAT IT DOES: Loads the pictures on a snowboard.
 * HOW: Finds the packed file by board.
 * Entry: the board. Exit: the memory it is loaded into.
 */
void *BoardPicturesLoad(s16 board) {
    return LOAD_PACKED(board_picture_files[board]);
}

/*
 * @routine 8005DBD0 BoardPaintLoad
 * WHAT IT DOES: Loads the paint of a snowboard.
 * HOW: Finds the packed file by paint. Paint 16 is none; one past it is taken as paint 0.
 * Entry: the paint. Exit: the memory it is loaded into, or NULL.
 */
void *BoardPaintLoad(s16 paint) {
    void *file;

    if (paint != NO_PICTURES) {
        if (paint >= NO_PICTURES) {
            paint = 0;
        }
        file = LOAD_PACKED(board_paint_files[paint]);
    } else {
        file = NULL;
    }
    return file;
}

/*
 * @routine 8005DC48 BoardListsFind
 * WHAT IT DOES: Finds what a snowboard's model is drawn from.
 * HOW: Looks it up by board.
 * Entry: the board. Exit: its display lists.
 */
ModelLists *BoardListsFind(s16 board) {
    return board_lists[board];
}

/*
 * @routine 8005DC60 CourseRiderFileLoad
 * WHAT IT DOES: Loads the file a rider's record holds at 01C, which goes with the course.
 * HOW: Courses 1, 2 and 3 have one of their own; elsewhere it is found by number.
 * Entry: the number. Exit: the memory it is loaded into.
 */
void *CourseRiderFileLoad(s32 number) {
    RaceMemory *race;
    s32 course;
    void *file;

    race = SceneMemory();
    course = race->course;
    if (course == 1) {
        file = LoadPacked(course_rider_pictures_1, course_rider_pictures_1_end, COURSE_1_SIZE);
    } else if (course == 2) {
        file = LoadPacked(course_rider_pictures_2, course_rider_pictures_2_end, COURSE_2_SIZE);
    } else if (course != 3) {
        file = LOAD_PACKED(board_pictures_first[number]);
    } else {
        file = LoadPacked(course_rider_pictures_3, course_rider_pictures_3_end, COURSE_3_SIZE);
    }
    return file;
}

/*
 * @routine 8005DD20 CourseRiderFileSize
 * WHAT IT DOES: Tells how large the file is that CourseRiderFileLoad loads. Nothing is known to reach it.
 * HOW: Goes by the course in the same way.
 * Entry: the number. Exit: the size when unpacked.
 */
s32 CourseRiderFileSize(s32 number) {
    RaceMemory *race;
    s32 course;
    s32 size;

    race = SceneMemory();
    course = race->course;
    if (course == 1) {
        size = COURSE_1_SIZE;
    } else if (course == 2) {
        size = COURSE_2_SIZE;
    } else if (course != 3) {
        size = board_pictures_first[number].size;
    } else {
        size = COURSE_3_SIZE;
    }
    return size;
}

/*
 * @routine 8005DD90 RiderExtraFileLoad
 * WHAT IT DOES: Loads the file a rider's record holds at 02C.
 * HOW: Finds the packed file by its number.
 * Entry: the number. Exit: the memory it is loaded into.
 */
void *RiderExtraFileLoad(s32 number) {
    return LOAD_PACKED(board_pictures_second[number]);
}

/*
 * @routine 8005DDD8 FaceListsFind
 * WHAT IT DOES: Finds what a rider's heads with other faces are drawn from.
 * HOW: Asks for the third of the three things a set of heads has.
 * Entry: the rider, the look. Exit: the display lists of the heads, one record for each.
 */
ModelLists *FaceListsFind(s16 rider, s16 look) {
    return ActorFaceFile(rider, look, 2);
}

/*
 * @routine 8005DE04 FaceModelsLoad
 * WHAT IT DOES: Loads the models of a rider's heads with other faces.
 * HOW: Asks for the first of the three things a set of heads has.
 * Entry: the rider, the look. Exit: the memory it is loaded into.
 */
void *FaceModelsLoad(s16 rider, s16 look) {
    return ActorFaceFile(rider, look, 0);
}

/*
 * @routine 8005DE30 FacePicturesLoad
 * WHAT IT DOES: Loads the pictures on a rider's heads with other faces.
 * HOW: Asks for the second of the three things a set of heads has.
 * Entry: the rider, the look. Exit: the memory it is loaded into.
 */
void *FacePicturesLoad(s16 rider, s16 look) {
    return ActorFaceFile(rider, look, 1);
}
