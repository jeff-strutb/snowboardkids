/* A model that stands outside the ring of the town and moves by itself. */
#include "sbk2.h"
#include "town.h"

typedef struct FarModel {
    /* 0x00 */ Xform place;
    /* 0x20 */ Actor *model;
} FarModel;
TASK_FITS(FarModel);

/*
 * @routine 80019B70 TownFarModelStart
 * WHAT IT DOES: Makes the model that stands outside the town.
 * HOW: Model 19.
 * Entry: the task's work. Exit: nothing.
 */
void TownFarModelStart(FarModel *far_model) {
    Town *town = SceneMemory();

    far_model->model = ActorMakePlain(19, &town->camera);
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

    if (town->wait == 0 && TickLast()) {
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
    if (TickWhole()) {
        far_model->place = identity_matrix;
        far_model->place.t.x = 0x830000;
        far_model->place.t.y = 0x340000;
        far_model->place.t.z = -0x830000;
        ActorSetPlace(far_model->model, &far_model->place);
        ActorPlay(far_model->model, 0);
        TaskSetEnd(TownFarModelEnd);
    }
    ActorDraw(far_model->model);
    if (TickLast()) {
        TaskSetStep(TownFarModelUpdate);
    }
}

/*
 * @routine 80019C7C TownFarModelUpdate
 * WHAT IT DOES: Moves the model.
 * HOW: Goes on with its motion in every tick.
 * Entry: the task's work. Exit: nothing.
 */
void TownFarModelUpdate(FarModel *far_model) {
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
