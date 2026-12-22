/* A model that stands outside the ring of the town and moves by itself. */
#include "sbk2.h"

typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the town's own memory */
typedef struct Town {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ Camera front;     /* for what is drawn over it */
    /* 0x3B0 */ Xform figure;     /* where the walker stands and how he is turned */
    /* 0x3D0 */ Vec3i figure_at;
    /* 0x3DC */ void *letters;
    /* 0x3E0 */ void *window;
    /* 0x3E4 */ void *pad3E4;
    /* 0x3E8 */ s16 pad3E8;
    /* 0x3EC */ s32 x;
    /* 0x3F0 */ s32 z;
    /* 0x3F4 */ s16 turn;         /* the way round the town, seen from its middle */
    /* 0x3F8 */ s32 radius;       /* and how far from it */
    /* 0x3FC */ u16 face;
    /* 0x3FE */ s16 body_radius;
    /* 0x400 */ u8 motion;
    /* 0x401 */ u8 motion_done;
    /* 0x402 */ u8 pad402;
    /* 0x403 */ u8 look;
    /* 0x404 */ u8 turning;       /* he turns about on the spot */
    /* 0x405 */ u8 pad405[3];
    /* 0x408 */ s32 person_x[2];  /* the people who stand in the way */
    /* 0x410 */ s32 person_z[2];
    /* 0x418 */ s16 person_radius[2];
    /* 0x41C */ s32 person_count;
    /* 0x420 */ u8 pad420[4];
    /* 0x424 */ u8 at_door;
    /* 0x425 */ u8 door;
    /* 0x426 */ u8 speed;
    /* 0x427 */ u8 leaving;       /* the door and 1, 0xFF for out at one of the two ends */
    /* 0x428 */ u8 pad428;
    /* 0x429 */ u8 wait;
    /* 0x42A */ u8 pad42A;
    /* 0x42B */ u8 talks_to;
    /* 0x42C */ u8 pad42C[2];
    /* 0x42E */ u8 pad42E;
} Town; /* 0x430 */

typedef struct FarModel {
    /* 0x00 */ Xform place;
    /* 0x20 */ void *model;
} FarModel;

extern Xform identity_matrix; /* not turned, at the middle */

void TownFarModelWait(FarModel *far_model);
void TownFarModelReady(FarModel *far_model);
void TownFarModelUpdate(FarModel *far_model);
void TownFarModelEnd(FarModel *far_model);

void ActorSetPlace();
void *ActorMakePlain();
void *ActorFree(void *model);
void ActorPlay(void *model, s16 motion);
s32 ActorStep();
void ActorDraw();
void TaskSetStep();
void TaskSetEnd();

/*
 * @routine 80019B70 TownFarModelStart
 * WHAT IT DOES: Makes the model that stands outside the town.
 * HOW: Model 19.
 * Entry: the task's work. Exit: nothing.
 */
void TownFarModelStart(FarModel *far_model) {
    Town *town = SceneMemory();

    far_model->model = ActorMakePlain(19, town);
    TaskSetEnd(TownFarModelEnd);
    TaskSetStep(TownFarModelWait);
}

/*
 * @routine 80019BBC TownFarModelWait
 * WHAT IT DOES: Holds the model until the town is there.
 * HOW: Waits for its count to run out.
 * Entry: the task's work. Exit: nothing.
 */
void TownFarModelWait(FarModel *far_model) {
    Town *town = SceneMemory();

    if (town->wait == 0) {
        TaskSetStep(TownFarModelReady);
    }
}

/*
 * @routine 80019BF0 TownFarModelReady
 * WHAT IT DOES: Puts the model in its place.
 * HOW: Not turned, far out and high up, with its first motion.
 * Entry: the task's work. Exit: nothing.
 */
void TownFarModelReady(FarModel *far_model) {
    SceneMemory();
    far_model->place = identity_matrix;
    far_model->place.t.x = 0x830000;
    far_model->place.t.y = 0x340000;
    far_model->place.t.z = -0x830000;
    ActorSetPlace(far_model->model, &far_model->place);
    ActorPlay(far_model->model, 0);
    ActorDraw(far_model->model);
    TaskSetEnd(TownFarModelEnd);
    TaskSetStep(TownFarModelUpdate);
}

/*
 * @routine 80019C7C TownFarModelUpdate
 * WHAT IT DOES: Moves the model.
 * HOW: Goes on with its motion each frame.
 * Entry: the task's work. Exit: nothing.
 */
void TownFarModelUpdate(FarModel *far_model) {
    SceneMemory();
    ActorStep(far_model->model);
    ActorDraw(far_model->model);
}

/*
 * @routine 80019CB4 TownFarModelEnd
 * WHAT IT DOES: Gives the model back.
 * HOW: Frees it when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TownFarModelEnd(FarModel *far_model) {
    ActorFree(far_model->model);
}
