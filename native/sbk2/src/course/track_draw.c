/* The course itself: its ground and what surrounds it. */
#include "course_things.h"

typedef struct TrackDraw {
    /* 0x00 */ Model ground;
    /* 0x3C */ Model sky;
    /* 0x78 */ Model cave;   /* stands for the sky in the cave of course 1 */
    /* 0xB4 */ s16 course;
} TrackDraw;
TASK_FITS(TrackDraw);

enum { CAVE_CELL = 0x39 };    /* the first piece of ground inside */

extern ModelLists cave_model; /* the inside of the cave */

/*
 * @routine 80045480 TrackLoad
 * WHAT IT DOES: Loads the course's model.
 * HOW: Ground, sky and cave use the same two files, each with its own list of parts, and none is turned or moved.
 * Entry: the task, its course filled in. Exit: nothing.
 */
void TrackLoad(TrackDraw *o) {
    o->ground.at = identity_matrix;
    o->ground.lists = CourseFirstRecord(o->course);
    o->ground.shapes = CourseLoadPlainFile(o->course);
    o->ground.pictures = CourseLoadThirdFile(o->course);
    o->ground.paint = NULL;
    o->sky.at = identity_matrix;
    o->sky.lists = CourseSecondRecord(o->course);
    o->sky.shapes = o->ground.shapes;
    o->sky.pictures = o->ground.pictures;
    o->sky.paint = NULL;
    o->cave.at = identity_matrix;
    o->cave.lists = &cave_model;
    o->cave.shapes = o->ground.shapes;
    o->cave.pictures = o->ground.pictures;
    o->cave.paint = NULL;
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

    for (i = 0; i < VIEWS; i++) {
        FullModelShow(i, &o->ground);
    }
    if (o->sky.lists != NULL) {
        for (i = 0; i < VIEWS; i++) {
            CameraModelShow(i + VIEW_SKIES, &o->sky);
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
    const CourseFacts *facts;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->human_count; i++) {
        FullModelShow(i, &o->ground);
    }
    for (i = 0; i < race->human_count; i++) {
        if (race->riders[i].ground_cell < CAVE_CELL) {
            CameraModelShow(i + VIEW_SKIES, &o->sky);
            facts = CourseFactsFind(race->course);
            ViewGroupSetFog(i + VIEW_GROUP, 995, 999, facts->fog_red, facts->fog_green, facts->fog_blue);
        } else {
            CameraModelShow(i + VIEW_SKIES, &o->cave);
            ViewGroupSetFog(i + VIEW_GROUP, 995, 999, 16, 16, 48);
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
