/* The model that stands beside the choice of a course: a figure of its own, or the
 * rider who tells about a special course. */
#include "sbk2.h"
#include "menu.h"

#define COURSE_PAGE 8   /* the scene's state while the page is read */
#define HOST 0x3A       /* the model beside the list */
#define POSE_REST 2     /* the scene asks for the first motion again */

typedef struct CourseRider {
    Actor *model;
    Xform place;
    u16 motion;
} CourseRider;

TASK_FITS(CourseRider);

/* The special courses, 12 to 15, have four numbers each: the models, their clothes, their motions at rest and
 * those on the page, four of a kind one after the other. The name stands where the last kind would begin for course 0. */
extern u16 course_rider_page_motions[];
#define RIDER_MODEL(course) course_rider_page_motions[(course) - 12]
#define RIDER_CLOTHES(course) course_rider_page_motions[(course) - 8]
#define RIDER_REST_MOTION(course) course_rider_page_motions[(course) - 4]
#define RIDER_PAGE_MOTION(course) course_rider_page_motions[course]

/*
 * @routine 80021270 CourseRiderInit
 * WHAT IT DOES: Makes the model beside the choice of a course.
 * HOW: A special course brings its own, turned the other way and to the right; the list has always the same one. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task's work. Exit: nothing.
 */
void CourseRiderInit(CourseRider *self) {
    CourseSelect *scene;
    s32 rider;
    s32 set;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    rider = HOST;
    set = -1;
    if (scene->single != 0) {
        rider = RIDER_MODEL(session->course);
        set = RIDER_CLOTHES(session->course);
        self->motion = RIDER_REST_MOTION(session->course);
    } else {
        self->motion = 13;
    }
    if (scene->single == 0) {
        self->model = ActorMakePlain(rider, &scene->views[0]);
    } else {
        self->model = ActorMake(rider, &scene->views[0], set, -1, -1, -1);
    }
    self->place = identity_matrix;
    if (scene->single != 0 && rider != HOST) {
        TurnY(&self->place, 0x1E00);
        self->place.t.x = 0x280000;
    } else {
        TurnY(&self->place, 0x200);
        if (scene->single == 0) {
            self->place.t.x = -0x280000;
        } else {
            self->place.t.x = -0x300000;
        }
    }
    self->place.t.y = -0x2A0000;
    self->place.t.z = 0x100000;
    TaskSetEnd(CourseRiderEnd);
    TaskSetStep(CourseRiderStart);
}

/*
 * @routine 800213C8 CourseRiderStart
 * WHAT IT DOES: Stands the model in its place with its first motion.
 * HOW: On the first special course its size is set to the usual one as well.
 * Entry: the task's work. Exit: nothing.
 */
void CourseRiderStart(CourseRider *self) {
    CourseSelect *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        if (scene->single != 0 && session->course == 12) {
            TurnScale(&self->place, 0x1000, 0x1000, 0x1000);
        }
        ActorSetPlace(self->model, &self->place);
        ActorPlay(self->model, self->motion);
    }
    ActorDraw(self->model);
    if (TickLast()) {
        TaskSetStep(CourseRiderUpdate);
    }
}

/*
 * @routine 8002144C CourseRiderUpdate
 * WHAT IT DOES: Moves and draws the model.
 * HOW: When a motion ends the next may follow it: beside the list once, on the page as the course has it. The scene may ask for a motion through pose; it begins with the next step.
 * Entry: the task's work. Exit: nothing.
 */
void CourseRiderUpdate(CourseRider *self) {
    CourseSelect *scene;
    s32 ended;
    u16 motion;

    scene = SceneMemory();
    ActorSetPlace(self->model, &self->place);
    ended = ActorStep(self->model);
    ViewClearDepth(&scene->views[0]);
    ActorDraw(self->model);
    if (scene->single != 0) {
        if (scene->pose != 0) {
            if (TickLast()) {
                CourseRiderSetPose(scene->pose, self);
            }
        } else if (ended != 0 && scene->state == COURSE_PAGE) {
            CourseRiderNextMotion(self);
        }
    } else if (ended != 0) {
        motion = self->motion;
        if (motion == 13) {
            self->motion = motion + 1;
            ActorPlay(self->model, self->motion);
        }
    }
}

/*
 * @routine 8002152C CourseRiderEnd
 * WHAT IT DOES: Ends the model.
 * HOW: Nothing else to clear up.
 * Entry: the task's work. Exit: nothing.
 */
void CourseRiderEnd(CourseRider *self) {
    ActorFree(self->model);
}

/*
 * @routine 80021548 CourseRiderSetPose
 * WHAT IT DOES: Gives the model the motion the scene asks for.
 * HOW: At rest or on the page, by course; the wish is struck off.
 * Entry: the pose, the task's work. Exit: nothing.
 */
void CourseRiderSetPose(u8 pose, CourseRider *self) {
    CourseSelect *scene;

    scene = SceneMemory();
    scene->pose = 0;
    if (pose == POSE_REST) {
        self->motion = RIDER_REST_MOTION(session->course);
    } else {
        self->motion = RIDER_PAGE_MOTION(session->course);
    }
    ActorPlay(self->model, self->motion);
}

/*
 * @routine 800215DC CourseRiderNextMotion
 * WHAT IT DOES: Lets the second motion on the page follow the first.
 * HOW: Only two of the special courses have one.
 * Entry: the task's work. Exit: nothing.
 */
void CourseRiderNextMotion(CourseRider *self) {
    SceneMemory();
    if (session->course == 13) {
        if (self->motion == 13) {
            self->motion++;
            ActorPlay(self->model, self->motion);
        }
    } else if (session->course == 14) {
        if (self->motion == 1) {
            self->motion = 2;
            ActorPlay(self->model, self->motion);
        }
    }
}
