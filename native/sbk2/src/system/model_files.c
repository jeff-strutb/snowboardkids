/* The files of models, pictures and motions: which one is wanted, and loading it. */
#include "sbk2.h"

#define NO_MOTIONS 10   /* the rider without a file of motions */
#define NO_PICTURES 16  /* the board without a file of pictures of its own */

#define RIDER_FILES 12  /* riders, and those that only show themselves */

/* By rider, then by look. */
extern RawFile *rider_model_files[RIDER_FILES];
extern PackedFile *rider_picture_files[RIDER_FILES];
extern PackedFile rider_motion_files[];    /* by rider: his motions */
extern const ModelLists **rider_plain_lists[RIDER_FILES];
extern const ModelLists **rider_lists[RIDER_FILES];
extern PackedFile rider_set_pictures[];
/* By board. */
extern RawFile board_model_files[];
extern PackedFile board_picture_files[];
extern PackedFile board_paint_files[];
extern const ModelLists *board_lists[];
extern PackedFile board_pictures_first[];
extern PackedFile board_pictures_second[];

/*
 * @routine 8005D990 RiderModelsLoad
 * WHAT IT DOES: Loads the models of a rider in one of his looks.
 * HOW: Finds the file by rider and look.
 * Entry: the rider, the look. Exit: its record.
 */
const void *RiderModelsLoad(s16 rider, s16 look) {
    return LoadPlain(rider_model_files[rider][look].file);
}

/*
 * @routine 8005D9D0 RiderPicturesLoad
 * WHAT IT DOES: Loads the pictures on a rider's models in one of his looks.
 * HOW: Finds the file by rider and look.
 * Entry: the rider, the look. Exit: its record.
 */
const void *RiderPicturesLoad(s16 rider, s16 look) {
    PackedFile *looks;

    looks = rider_picture_files[rider];
    return LoadPacked(looks[look].file);
}

/*
 * @routine 8005DA20 RiderMotionsLoad
 * WHAT IT DOES: Loads the motions of a rider.
 * HOW: Finds the file by rider; rider 10 has none.
 * Entry: the rider. Exit: its record, or NULL.
 */
const void *RiderMotionsLoad(s16 rider) {
    const void *file;

    if (rider != NO_MOTIONS) {
        file = LoadPacked(rider_motion_files[rider].file);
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
const ModelLists *RiderPlainListsFind(s16 rider, s16 look) {
    return rider_plain_lists[rider][look];
}

/*
 * @routine 8005DAAC RiderListsFind
 * WHAT IT DOES: Finds what a rider's models are drawn from.
 * HOW: Looks it up by rider and look.
 * Entry: the rider, the look. Exit: the display lists of his parts, one record for each.
 */
const ModelLists *RiderListsFind(s16 rider, s16 look) {
    return rider_lists[rider][look];
}

/*
 * @routine 8005DAD4 EffectPicturesLoad
 * WHAT IT DOES: Loads the pictures that all of the race's effects share.
 * HOW: One file.
 * Entry: nothing. Exit: its record.
 */
const void *EffectPicturesLoad(void) {
    return LoadPacked(FILE_EFFECT_SPRITES);
}

/*
 * @routine 8005DB00 TaskFileLoad
 * WHAT IT DOES: Loads one of the files that three of the race's tasks draw from.
 * HOW: Finds the file by its number.
 * Entry: the number. Exit: its record.
 */
const void *TaskFileLoad(s32 number) {
    return LoadPacked(rider_set_pictures[number].file);
}

/*
 * @routine 8005DB48 BoardModelLoad
 * WHAT IT DOES: Loads the model of a snowboard.
 * HOW: Finds the file by board.
 * Entry: the board. Exit: its record.
 */
const void *BoardModelLoad(s16 board) {
    return LoadPlain(board_model_files[board].file);
}

/*
 * @routine 8005DB80 BoardPicturesLoad
 * WHAT IT DOES: Loads the pictures on a snowboard.
 * HOW: Finds the file by board.
 * Entry: the board. Exit: its record.
 */
const void *BoardPicturesLoad(s16 board) {
    return LoadPacked(board_picture_files[board].file);
}

/*
 * @routine 8005DBD0 BoardPaintLoad
 * WHAT IT DOES: Loads the paint of a snowboard.
 * HOW: Finds the file by paint. Paint 16 is none; one past it is taken as paint 0.
 * Entry: the paint. Exit: its record, or NULL.
 */
const void *BoardPaintLoad(s16 paint) {
    const void *file;

    if (paint != NO_PICTURES) {
        if (paint >= NO_PICTURES) {
            paint = 0;
        }
        file = LoadPacked(board_paint_files[paint].file);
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
const ModelLists *BoardListsFind(s16 board) {
    return board_lists[board];
}

/*
 * @routine 8005DC60 CourseRiderFileLoad
 * WHAT IT DOES: Loads the ways that computer riders take on a course.
 * HOW: The three races against a boss have a file of their own; else it is found by the course.
 * Entry: the course. Exit: its record.
 */
const void *CourseRiderFileLoad(s32 course) {
    Race *race;

    race = SceneMemory();
    switch (race->mode) {
    case MODE_BOSS_7:
        return LoadPacked(FILE_COURSE_1_WAYS_ALONE);
    case MODE_BOSS_3:
        return LoadPacked(FILE_COURSE_2_WAYS_ALONE);
    case MODE_BOSS_11:
        return LoadPacked(FILE_COURSE_3_WAYS_ALONE);
    }
    return LoadPacked(board_pictures_first[course].file);
}

/*
 * @routine 8005DD90 RiderExtraFileLoad
 * WHAT IT DOES: Loads the recorded inputs of a rider.
 * HOW: Finds the file by its number.
 * Entry: the number. Exit: its record.
 */
const void *RiderExtraFileLoad(s32 number) {
    return LoadPacked(board_pictures_second[number].file);
}

/*
 * @routine 8005DDD8 FaceListsFind
 * WHAT IT DOES: Finds what a rider's heads with other faces are drawn from.
 * HOW: Asks for the third of the three things a set of heads has.
 * Entry: the rider, the look. Exit: the display lists of the heads, one record for each.
 */
const ModelLists *FaceListsFind(s16 rider, s16 look) {
    return ActorFaceFile(rider, look, 2);
}

/*
 * @routine 8005DE04 FaceModelsLoad
 * WHAT IT DOES: Loads the models of a rider's heads with other faces.
 * HOW: Asks for the first of the three things a set of heads has.
 * Entry: the rider, the look. Exit: its record.
 */
const void *FaceModelsLoad(s16 rider, s16 look) {
    return ActorFaceFile(rider, look, 0);
}

/*
 * @routine 8005DE30 FacePicturesLoad
 * WHAT IT DOES: Loads the pictures on a rider's heads with other faces.
 * HOW: Asks for the second of the three things a set of heads has.
 * Entry: the rider, the look. Exit: its record.
 */
const void *FacePicturesLoad(s16 rider, s16 look) {
    return ActorFaceFile(rider, look, 1);
}
