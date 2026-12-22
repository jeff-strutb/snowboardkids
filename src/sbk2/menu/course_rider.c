/* The model that stands beside the choice of a course: a figure of its own, or the
 * rider who tells about a special course. */
#include "sbk2.h"

#define COURSE_PAGE 8   /* the scene's state while the page is read */
#define HOST 0x3A       /* the model beside the list */
#define POSE_REST 2     /* the scene asks for the first motion again */

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the course scene, as far as it is read here */
typedef struct CourseSelect {
    /* 0x000 */ View views[6];
    /* 0xB10 */ u8 padB10[0x1C];
    /* 0xB2C */ s8 cursor;
    /* 0xB2D */ u8 padB2D[2];
    /* 0xB2F */ u8 state;
    /* 0xB30 */ u8 course;
    /* 0xB31 */ u8 old_course;
    /* 0xB32 */ u8 direction;
    /* 0xB33 */ u8 courses[16];
    /* 0xB43 */ u8 padB43[2];
    /* 0xB45 */ u8 single;    /* only one course, with a page about it */
    /* 0xB46 */ u8 laps;
    /* 0xB47 */ u8 pose;      /* what the rider on the page shall do */
} CourseSelect;

typedef struct Game {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 mode; /* 0 alone, 1 several players */
    /* 0x05 */ u8 pad05[2];
    /* 0x07 */ u8 course;
} Game;

typedef struct CourseRider {
    /* 0x00 */ void *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ u16 motion;
} CourseRider;

/* these four are read from the twelfth entry on: only the special courses have one */
extern u16 course_rider_models[];  /* the model */
extern u16 course_rider_clothes[];  /* its clothes */
extern u16 course_rider_rest_motions[];  /* its motion at rest */
extern u16 course_rider_page_motions[];  /* its motion on the page */
extern Xform identity_matrix;  /* no turn, no move */
extern Game *session;

void ActorSetPlace();
void *ActorMakePlain(s32 kind, void *view);
void *ActorMake(s32 kind, void *view, s8 set, s8 board, s8 colors, s16 held);
void ActorFree();
void ActorPlay(void *model, s16 motion);
s32 ActorStep(void *model);
void ActorDraw();
void TaskSetStep();
void TaskSetEnd();
void TurnY(Xform *to, u16 angle);
void TurnScale(Xform *place, s16 x, s16 y, s16 z);
void ViewClearDepth();
void CourseRiderStart(CourseRider *self);
void CourseRiderUpdate(CourseRider *self);
void CourseRiderEnd(CourseRider *self);
void CourseRiderSetPose(u8 pose, CourseRider *self);
void CourseRiderNextMotion(CourseRider *self);

/*
 * @routine 80021270 CourseRiderInit
 * WHAT IT DOES: Makes the model beside the choice of a course.
 * HOW: A special course brings its own, turned the other way and to the right; the list has always the same one.
 * Entry: the task's work. Exit: nothing.
 */
void CourseRiderInit(CourseRider *self) {
    CourseSelect *scene;
    s32 rider;
    s32 set;

    scene = SceneMemory();
    rider = HOST;
    if (scene->single != 0) {
        rider = course_rider_models[session->course];
        set = course_rider_clothes[session->course];
        self->motion = course_rider_rest_motions[session->course];
    } else {
        self->motion = 13;
    }
    if (scene->single == 0) {
        self->model = ActorMakePlain(rider, scene);
    } else {
        self->model = ActorMake(rider, scene, set, -1, -1, -1);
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
    if (scene->single != 0 && session->course == 12) {
        TurnScale(&self->place, 0x1000, 0x1000, 0x1000);
    }
    ActorSetPlace(self->model, &self->place);
    ActorPlay(self->model, self->motion);
    ActorDraw(self->model);
    TaskSetStep(CourseRiderUpdate);
}

/*
 * @routine 8002144C CourseRiderUpdate
 * WHAT IT DOES: Moves and draws the model.
 * HOW: When a motion ends the next may follow it: beside the list once, on the page as the course has it. The scene may ask for a motion through pose.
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
            CourseRiderSetPose(scene->pose, self);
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
        self->motion = course_rider_rest_motions[session->course];
    } else {
        self->motion = course_rider_page_motions[session->course];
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
