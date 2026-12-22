/* The course itself: its ground and what surrounds it. */
#include "sbk2.h"

/* a list of drawings for a model: solid, cut out, see-through */
typedef struct ModelParts {
    s32 pad00;
    Gfx *solid;
    Gfx *cut_out;
    Gfx *clear;
} ModelParts; /* 0x10 */

/* one piece of a model, as the drawing routines take it */
typedef struct Model {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ u8 pad34[8];
} Model; /* 0x3C */

/* a course's fixed places and colors */
typedef struct CoursePlace {
    /* 0x00 */ u8 pad00[0x24];
    /* 0x24 */ u8 fog_red;
    /* 0x25 */ u8 fog_green;
    /* 0x26 */ u8 fog_blue;
} CoursePlace;

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x48];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x2];
    /* 0x5F */ u8 rider_count;
} Race;

typedef struct TrackDraw {
    /* 0x00 */ Model ground;
    /* 0x3C */ Model sky;
    /* 0x78 */ Model cave;   /* stands for the sky in the cave of course 1 */
    /* 0xB4 */ s16 course;
} TrackDraw;

extern Xform identity_matrix;      /* the identity */
extern ModelParts cave_model; /* the inside of the cave */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
u8 SceneMark(void);
CoursePlace *CourseFactsFind(s32 course);
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
ModelParts *CourseFirstRecord(s32 course);
ModelParts *CourseSecondRecord(s32 course);
void FullModelShow();
void CameraModelShow();
void ViewGroupSetFog(u16 view, s16 near, s16 far, u8 red, u8 green, u8 blue);
void TrackChooseDraw(TrackDraw *o);
void TrackDrawPlain(TrackDraw *o);
void TrackDrawWithCave(TrackDraw *o);
void TrackFree(TrackDraw *o);

/*
 * @routine 80045480 TrackLoad
 * WHAT IT DOES: Loads the course's model.
 * HOW: Ground, sky and cave use the same two files, each with its own list of parts, and none is turned or moved.
 * Entry: the task, its course filled in. Exit: nothing.
 */
void TrackLoad(TrackDraw *o) {
    o->ground.at = identity_matrix;
    o->ground.parts = CourseFirstRecord(o->course);
    o->ground.shapes = CourseLoadPlainFile(o->course);
    o->ground.pictures = CourseLoadThirdFile(o->course);
    o->ground.more_pictures = 0;
    o->sky.at = identity_matrix;
    o->sky.parts = CourseSecondRecord(o->course);
    o->sky.shapes = o->ground.shapes;
    o->sky.pictures = o->ground.pictures;
    o->sky.more_pictures = 0;
    o->cave.at = identity_matrix;
    o->cave.parts = &cave_model;
    o->cave.shapes = o->ground.shapes;
    o->cave.pictures = o->ground.pictures;
    o->cave.more_pictures = 0;
    TaskSetEnd(TrackFree);
    TaskSetStep(TrackChooseDraw);
}

/*
 * @routine 80045564 TrackChooseDraw
 * WHAT IT DOES: Picks how the course is drawn.
 * HOW: Course 1 in the scene marked 0x37 has the cave; all others are drawn plainly.
 * Entry: the task. Exit: nothing.
 */
void TrackChooseDraw(TrackDraw *o) {
    if (o->course == 1 && SceneMark() == 0x37) {
        TaskRunStep(TrackDrawWithCave);
    } else {
        TaskRunStep(TrackDrawPlain);
    }
}

/*
 * @routine 800455BC TrackDrawPlain
 * WHAT IT DOES: Draws the course in all four views.
 * HOW: The sky, where there is one, goes to the views 4 to 7, which are drawn behind the first four.
 * Entry: the task. Exit: nothing.
 */
void TrackDrawPlain(TrackDraw *o) {
    s32 i;

    for (i = 0; i < 4; i++) {
        FullModelShow(i, &o->ground);
    }
    if (o->sky.parts != NULL) {
        for (i = 0; i < 4; i++) {
            CameraModelShow(i + 4, &o->sky);
        }
    }
}

/*
 * @routine 8004562C TrackDrawWithCave
 * WHAT IT DOES: Draws the course that has a cave.
 * HOW: A rider whose piece of ground is number 0x39 or later is inside: his view gets the cave and dark blue fog, the others the sky and the course's fog.
 * Entry: the task. Exit: nothing.
 */
void TrackDrawWithCave(TrackDraw *o) {
    Race *race;
    CoursePlace *place;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        FullModelShow(i, &o->ground);
    }
    for (i = 0; i < race->rider_count; i++) {
        if (race->riders[i].ground_cell < 0x39) {
            CameraModelShow(i + 4, &o->sky);
            place = CourseFactsFind(race->course);
            ViewGroupSetFog(i + 100, 995, 999, place->fog_red, place->fog_green, place->fog_blue);
        } else {
            CameraModelShow(i + 4, &o->cave);
            ViewGroupSetFog(i + 100, 995, 999, 16, 16, 48);
        }
    }
}

/*
 * @routine 80045768 TrackFree
 * WHAT IT DOES: Gives back the course's model.
 * HOW: Frees its two files.
 * Entry: the task. Exit: nothing.
 */
void TrackFree(TrackDraw *o) {
    o->ground.shapes = BlockFree(o->ground.shapes);
    o->ground.pictures = BlockFree(o->ground.pictures);
}

/*
 * @routine 800457A0 TrackMake
 * WHAT IT DOES: Puts the course's model on the screen.
 * HOW: Makes the task that draws it.
 * Entry: the course. Exit: nothing.
 */
void TrackMake(s32 course) {
    TrackDraw *o;

    o = TaskStart(TrackLoad, 0, 0, 0xD2);
    if (o != NULL) {
        o->course = course;
    }
}
