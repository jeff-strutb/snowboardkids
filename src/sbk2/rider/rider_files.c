/* What a rider needs from the ROM: loaded before a race and given back after it. */
#include "sbk2.h"

enum { RIDERS_TO_CHOOSE = 6, BOARDS_WITH_COLORS = 9 };

/* the scene of the race, as far as it is used here */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x5C];
    /* 0x5C */ u8 course;
} Race;

s32 RiderModelsLoad();
s32 RiderPicturesLoad();
s32 RiderMotionsLoad();
s32 FaceModelsLoad();
s32 FacePicturesLoad();
s32 BoardModelLoad();
s32 BoardPicturesLoad();
s32 BoardPaintLoad();
s32 EffectPicturesLoad();
s32 CourseRiderFileLoad();
s32 RiderExtraFileLoad();

/* gives a file back and leaves nothing in its place */
#define FILE_FREE(field) (field) = (s32)BlockFree((void *)(field))

/*
 * @routine 820B99E0 RiderFilesLoad
 * WHAT IT DOES: Loads the files of a rider: his body, his board and their pictures.
 * HOW: By who he is, his clothes, his board and its colour; those who can be chosen have two more. A computer rider gets the lines he is to
 *   ride on this course, and one more file goes by replay_number when input_kind asks for it.
 * Entry: the rider. Exit: nothing; the files in the rider.
 */
void RiderFilesLoad(Player *p) {
    Race *race;

    race = SceneMemory();
    p->body_shapes = RiderModelsLoad(p->body_kind, p->body_dress);
    p->body_pictures = RiderPicturesLoad(p->body_kind, p->body_dress);
    p->motions = RiderMotionsLoad(p->body_kind);
    if (p->body_kind < RIDERS_TO_CHOOSE) {
        p->face_shapes = FaceModelsLoad(p->body_kind, p->body_dress);
        p->face_pictures = FacePicturesLoad(p->body_kind, p->body_dress);
    }
    p->board_shapes = BoardModelLoad(p->board);
    p->board_pictures = BoardPicturesLoad(p->board);
    if (p->board < BOARDS_WITH_COLORS) {
        p->board_paint = BoardPaintLoad(p->board_colour);
    } else {
        p->board_paint = 0;
    }
    p->effect_pictures = EffectPicturesLoad();
    if (p->by_computer != 0) {
        p->course_ways = CourseRiderFileLoad(race->course);
    }
    if (p->input_kind != 0) {
        p->replay_input = RiderExtraFileLoad(p->replay_number);
    }
}

/*
 * @routine 820B9AE0 RiderFilesFree
 * WHAT IT DOES: Gives a rider's files back.
 * HOW: One after the other; those never loaded are 0, which is allowed.
 * Entry: the rider. Exit: nothing.
 */
void RiderFilesFree(Player *p) {
    Xform unused;

    FILE_FREE(p->body_shapes);
    FILE_FREE(p->body_pictures);
    FILE_FREE(p->motions);
    FILE_FREE(p->face_shapes);
    FILE_FREE(p->face_pictures);
    FILE_FREE(p->board_shapes);
    FILE_FREE(p->board_pictures);
    FILE_FREE(p->board_paint);
    FILE_FREE(p->effect_pictures);
    FILE_FREE(p->course_ways);
    FILE_FREE(p->replay_input);
}
