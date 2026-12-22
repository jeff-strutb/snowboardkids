/* Drawing models. A model has up to three display lists, drawn in three passes of
 * the picture, and a matrix that is made for the first one that is drawn. Each kind
 * of model has a routine that sets things up, one for each pass, and one that puts
 * the passes into the view's list of things to draw. */
#include "sbk2.h"

enum { SHINY = 1 };           /* ModelLists.flags: it mirrors its surroundings */
enum { PASS_1 = 1, PASS_2 = 3, PASS_3 = 5 };
enum { FACING_TURN = 1 };     /* the second matrix of a model that turns with the view, as its owner's part */

#define RGB(colour) ((u32)(colour)[0] << 24 | (colour)[1] << 16 | (colour)[2] << 8)

/*
 * WHAT IT DOES: The colours of the two lights: a model's own, or the view's again.
 */
void ModelLightsSet(const u8 *light, const u8 *shade) {
    gSPLightColor(draw_list_end++, 1, RGB(light));
    gSPLightColor(draw_list_end++, 2, RGB(shade));
}

/*
 * WHAT IT DOES: Sets the directions a model mirrors, if it shines.
 * Entry: the lists, where the model stands. Exit: 0 when there is no memory for them.
 */
s32 ModelMirror(const ModelLists *lists, const Xform *at) {
    f32 at_x;
    f32 at_y;
    f32 at_z;
    f32 up_x;
    f32 up_y;
    f32 up_z;
    LookAt *look;

    if (lists->flags & SHINY) {
        look = PictureAlloc(sizeof(LookAt));
        if (look == NULL) {
            return 0;
        }
        MirrorDirections(&view_now->camera, at, &at_x, &at_y, &at_z, &up_x, &up_y, &up_z);
        LookAtMake(look, at_x, at_y, at_z, up_x, up_y, up_z);
        gSPLookAtX(draw_list_end++, &look->x);
        gSPLookAtY(draw_list_end++, &look->y);
    }
    return 1;
}

/*
 * WHAT IT DOES: Has the display list draw models now, with their pictures in perspective, and
 *   names the files of one.
 * Entry: the model. Exit: drawn_last.
 */
void ModelFilesSet(const Model *model) {
    if (drawn_last != DRAWN_MODELS) {
        gDPSetTexturePersp(draw_list_end++, G_TP_PERSP);
        drawn_last = DRAWN_MODELS;
    }
    gxModelFiles(draw_list_end++, model->shapes, model->pictures, model->paint);
}

/*
 * @routine 80062CF0 FullModelSetUp
 * WHAT IT DOES: Sets the display list up for a model, with the matrix of MatrixFromXform.
 * HOW: Makes its matrix once a tick, and the two mirror directions if it shines. Without memory for them nothing is
 *   done. Then names its files.
 * Entry: the model. Exit: draw_list_end moves on; drawn_last as set.
 */
void FullModelSetUp(Model *model) {
    if (model->matrix == NULL) {
        model->matrix = PictureAlloc(sizeof(Mtx));
        if (model->matrix == NULL) {
            return;
        }
        MatrixFromXform(&model->at, model->matrix);
    }
    if (!ModelMirror(model->lists, &model->at)) {
        return;
    }
    ModelFilesSet(model);
    gSPMatrixOf(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, DrawOwner(model), 0);
}

/*
 * @routine 8006300C FullModelDrawFirst
 * WHAT IT DOES: Draws the first pass of a model.
 * HOW: Sets things up with FullModelSetUp, then calls the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FullModelDrawFirst(Model *model) {
    FullModelSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[0]);
}

/*
 * @routine 80063058 FullModelDrawSecond
 * WHAT IT DOES: Draws the second pass of a model.
 * HOW: Sets things up with FullModelSetUp, then calls the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FullModelDrawSecond(Model *model) {
    FullModelSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[1]);
}

/*
 * @routine 800630A4 FullModelDrawThird
 * WHAT IT DOES: Draws the third pass of a model.
 * HOW: Sets things up with FullModelSetUp, then calls the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FullModelDrawThird(Model *model) {
    FullModelSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[2]);
}

/*
 * @routine 800630F0 FullModelShow
 * WHAT IT DOES: Has a model drawn in this tick.
 * HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
 * Entry: the view, the model. Exit: the view's queue.
 */
void FullModelShow(s32 view, Model *model) {
    model->matrix = NULL;
    if (model->lists->pass[0] != NULL) {
        DrawAdd(view, PASS_1, FullModelDrawFirst, model);
    }
    if (model->lists->pass[1] != NULL) {
        DrawAdd(view, PASS_2, FullModelDrawSecond, model);
    }
    if (model->lists->pass[2] != NULL) {
        DrawAdd(view, PASS_3, FullModelDrawThird, model);
    }
}

/*
 * @routine 8006318C ModelSetUp
 * WHAT IT DOES: Sets the display list up for a model, with the matrix of MatrixFromXformSmall.
 * HOW: As FullModelSetUp.
 * Entry: the model. Exit: draw_list_end moves on; drawn_last as set.
 */
void ModelSetUp(Model *model) {
    if (model->matrix == NULL) {
        model->matrix = PictureAlloc(sizeof(Mtx));
        if (model->matrix == NULL) {
            return;
        }
        MatrixFromXformSmall(&model->at, model->matrix);
    }
    if (!ModelMirror(model->lists, &model->at)) {
        return;
    }
    ModelFilesSet(model);
    gSPMatrixOf(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, DrawOwner(model), 0);
}

/*
 * @routine 800634E8 ModelDrawFirst
 * WHAT IT DOES: Draws the first pass of a model.
 * HOW: Sets things up with ModelSetUp, then calls the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void ModelDrawFirst(Model *model) {
    ModelSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[0]);
}

/*
 * @routine 80063534 ModelDrawSecond
 * WHAT IT DOES: Draws the second pass of a model.
 * HOW: Sets things up with ModelSetUp, then calls the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void ModelDrawSecond(Model *model) {
    ModelSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[1]);
}

/*
 * @routine 80063580 ModelDrawThird
 * WHAT IT DOES: Draws the third pass of a model.
 * HOW: Sets things up with ModelSetUp, then calls the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void ModelDrawThird(Model *model) {
    ModelSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[2]);
}

/*
 * @routine 800635CC ModelShow
 * WHAT IT DOES: Has a model drawn in this tick.
 * HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
 * Entry: the view, the model. Exit: the view's queue.
 */
void ModelShow(s32 view, Model *model) {
    model->matrix = NULL;
    if (model->lists->pass[0] != NULL) {
        DrawAdd(view, PASS_1, ModelDrawFirst, model);
    }
    if (model->lists->pass[1] != NULL) {
        DrawAdd(view, PASS_2, ModelDrawSecond, model);
    }
    if (model->lists->pass[2] != NULL) {
        DrawAdd(view, PASS_3, ModelDrawThird, model);
    }
}

/*
 * @routine 80063668 SeenModelDrawFirst
 * WHAT IT DOES: Draws the first pass of a model in sight.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
 *   the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void SeenModelDrawFirst(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        ModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[0]);
    }
}

/*
 * @routine 800636C8 SeenModelDrawSecond
 * WHAT IT DOES: Draws the second pass of a model in sight.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
 *   the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void SeenModelDrawSecond(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        ModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[1]);
    }
}

/*
 * @routine 80063728 SeenModelDrawThird
 * WHAT IT DOES: Draws the third pass of a model in sight.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
 *   the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void SeenModelDrawThird(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        ModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[2]);
    }
}

/*
 * @routine 80063788 SeenModelShow
 * WHAT IT DOES: Has a model, when it is in sight, drawn in this tick.
 * HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
 * Entry: the view, the model. Exit: the view's queue.
 */
void SeenModelShow(s32 view, Model *model) {
    model->matrix = NULL;
    if (model->lists->pass[0] != NULL) {
        DrawAdd(view, PASS_1, SeenModelDrawFirst, model);
    }
    if (model->lists->pass[1] != NULL) {
        DrawAdd(view, PASS_2, SeenModelDrawSecond, model);
    }
    if (model->lists->pass[2] != NULL) {
        DrawAdd(view, PASS_3, SeenModelDrawThird, model);
    }
}

/*
 * @routine 80063824 FadedModelDrawFirst
 * WHAT IT DOES: Draws the first pass of a model that fades.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
 *   the list. Its alpha goes to the environment colour.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FadedModelDrawFirst(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        gDPSetEnvColor(draw_list_end++, 255, 255, 255, model->alpha);
        ModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[0]);
    }
}

/*
 * @routine 800638C0 FadedModelDrawSecond
 * WHAT IT DOES: Draws the second pass of a model that fades.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
 *   the list. Its alpha goes to the environment colour.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FadedModelDrawSecond(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        gDPSetEnvColor(draw_list_end++, 255, 255, 255, model->alpha);
        ModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[1]);
    }
}

/*
 * @routine 8006395C FadedModelDrawThird
 * WHAT IT DOES: Draws the third pass of a model that fades.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with ModelSetUp, then calls
 *   the list. Its alpha goes to the environment colour.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FadedModelDrawThird(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        gDPSetEnvColor(draw_list_end++, 255, 255, 255, model->alpha);
        ModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[2]);
    }
}

/*
 * @routine 800639F8 FadedModelShow
 * WHAT IT DOES: Has a model that fades, when it is in sight, drawn in this tick.
 * HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
 * Entry: the view, the model. Exit: the view's queue.
 */
void FadedModelShow(s32 view, Model *model) {
    model->matrix = NULL;
    if (model->lists->pass[0] != NULL) {
        DrawAdd(view, PASS_1, FadedModelDrawFirst, model);
    }
    if (model->lists->pass[1] != NULL) {
        DrawAdd(view, PASS_2, FadedModelDrawSecond, model);
    }
    if (model->lists->pass[2] != NULL) {
        DrawAdd(view, PASS_3, FadedModelDrawThird, model);
    }
}

/*
 * @routine 80063A94 FacingModelSetUp
 * WHAT IT DOES: Sets the display list up for a model that turns along with the view, so that it always shows the same
 *   side.
 * HOW: Makes two matrices, one of its place and one of its turn, and puts the view's turn view_turn_matrix between them.
 *   The rest is as in ModelSetUp.
 * Entry: the model. Exit: draw_list_end moves on; drawn_last as set.
 */
void FacingModelSetUp(Model *model) {
    Xform place;
    Xform turn;

    if (model->matrix == NULL) {
        model->matrix = PictureAlloc(2 * sizeof(Mtx));
        if (model->matrix == NULL) {
            return;
        }
        place = unturned_place;
        place.t = model->at.t;
        MatrixFromXform(&place, model->matrix);
        turn = model->at;
        turn.t.x = turn.t.y = turn.t.z = 0;
        MatrixFromXformSmall(&turn, model->matrix + 1);
    }
    if (!ModelMirror(model->lists, &model->at)) {
        return;
    }
    ModelFilesSet(model);
    gSPMatrixOf(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, DrawOwner(model), 0);
    gSPMatrixFacing(draw_list_end++);
    gSPMatrixOf(draw_list_end++, model->matrix + 1, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW, DrawOwner(model), FACING_TURN);
}

/*
 * @routine 8006405C FacingModelDrawFirst
 * WHAT IT DOES: Draws the first pass of a model that turns along with the view, if it is in sight.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with FacingModelSetUp, then calls
 *   the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FacingModelDrawFirst(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        FacingModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[0]);
    }
}

/*
 * @routine 800640BC FacingModelDrawSecond
 * WHAT IT DOES: Draws the second pass of a model that turns along with the view, if it is in sight.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with FacingModelSetUp, then calls
 *   the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FacingModelDrawSecond(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        FacingModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[1]);
    }
}

/*
 * @routine 8006411C FacingModelDrawThird
 * WHAT IT DOES: Draws the third pass of a model that turns along with the view, if it is in sight.
 * HOW: Leaves it out when PlaceTooFar says that it is out of sight. Sets things up with FacingModelSetUp, then calls
 *   the list.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void FacingModelDrawThird(Model *model) {
    if (PlaceTooFar(&model->at.t) == 0) {
        FacingModelSetUp(model);
        gSPDisplayList(draw_list_end++, model->lists->pass[2]);
    }
}

/*
 * @routine 8006417C FacingModelShow
 * WHAT IT DOES: Has a model that turns along with the view, when it is in sight, drawn in this tick.
 * HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
 * Entry: the view, the model. Exit: the view's queue.
 */
void FacingModelShow(s32 view, Model *model) {
    model->matrix = NULL;
    if (model->lists->pass[0] != NULL) {
        DrawAdd(view, PASS_1, FacingModelDrawFirst, model);
    }
    if (model->lists->pass[1] != NULL) {
        DrawAdd(view, PASS_2, FacingModelDrawSecond, model);
    }
    if (model->lists->pass[2] != NULL) {
        DrawAdd(view, PASS_3, FacingModelDrawThird, model);
    }
}

/*
 * @routine 80064218 ModelRowSetUp
 * WHAT IT DOES: Sets the display list up for a row of models.
 * HOW: Takes the memory for all their matrices at once and makes them, the first time in a tick. Without memory for them nothing is done.
 * Entry: the first model. Exit: the matrices; draw_list_end moves on; drawn_last as set.
 */
void ModelRowSetUp(Model *models) {
    s32 i;

    if (models->matrix == NULL) {
        models->matrix = PictureAlloc(models->count * sizeof(Mtx));
        if (models->matrix == NULL) {
            return;
        }
        for (i = 0; i < models->count; i++) {
            models[i].matrix = models->matrix + i;
            MatrixFromXformSmall(&models[i].at, models[i].matrix);
        }
    }
    ModelFilesSet(models);
}

/*
 * @routine 800643AC ModelRowMemberSetUp
 * WHAT IT DOES: Sets the display list up for one model of a row.
 * HOW: Names its files and sets its matrix. If it shines, the mirror directions are made for the
 *   first
 *   model of the row, not for itself.
 * Entry: the first model, which one. Exit: draw_list_end moves on; drawn_last as set.
 */
void ModelRowMemberSetUp(Model *models, s32 i) {
    if (!ModelMirror(models[i].lists, &models->at)) {
        return;
    }
    ModelFilesSet(&models[i]);
    gSPMatrixOf(draw_list_end++, models[i].matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, DrawOwner(&models[i]), 0);
}

/*
 * @routine 80064628 ModelRowDrawFirst
 * WHAT IT DOES: Draws the first pass of a row of models.
 * HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass.
 * Entry: the first model. Exit: draw_list_end moves on.
 */
void ModelRowDrawFirst(Model *models) {
    s32 i;

    ModelRowSetUp(models);
    for (i = 0; i < models->count; i++) {
        if (models[i].lists->pass[0] != NULL) {
            ModelRowMemberSetUp(models, i);
            gSPDisplayList(draw_list_end++, models[i].lists->pass[0]);
        }
    }
}

/*
 * @routine 800646C8 ModelRowDrawSecond
 * WHAT IT DOES: Draws the second pass of a row of models.
 * HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass.
 * Entry: the first model. Exit: draw_list_end moves on.
 */
void ModelRowDrawSecond(Model *models) {
    s32 i;

    ModelRowSetUp(models);
    for (i = 0; i < models->count; i++) {
        if (models[i].lists->pass[1] != NULL) {
            ModelRowMemberSetUp(models, i);
            gSPDisplayList(draw_list_end++, models[i].lists->pass[1]);
        }
    }
}

/*
 * @routine 80064768 ModelRowDrawThird
 * WHAT IT DOES: Draws the third pass of a row of models.
 * HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass.
 * Entry: the first model. Exit: draw_list_end moves on.
 */
void ModelRowDrawThird(Model *models) {
    s32 i;

    ModelRowSetUp(models);
    for (i = 0; i < models->count; i++) {
        if (models[i].lists->pass[2] != NULL) {
            ModelRowMemberSetUp(models, i);
            gSPDisplayList(draw_list_end++, models[i].lists->pass[2]);
        }
    }
}

/*
 * @routine 80064808 ModelRowShow
 * WHAT IT DOES: Has a row of models drawn in this tick.
 * HOW: Queues a routine for each pass that any of them has a list for. Their matrices are made anew.
 * Entry: the view, the first model, how many. Exit: the view's queue.
 */
void ModelRowShow(s32 view, Model *models, s32 count) {
    s32 i;
    s32 passes;

    passes = 0;
    models->count = count;
    for (i = 0; i < count; i++) {
        models[i].matrix = NULL;
        if (models[i].lists->pass[0] != NULL) {
            passes |= 1;
        }
        if (models[i].lists->pass[1] != NULL) {
            passes |= 2;
        }
        if (models[i].lists->pass[2] != NULL) {
            passes |= 4;
        }
    }
    if (passes & 1) {
        DrawAdd(view, PASS_1, ModelRowDrawFirst, models);
    }
    if (passes & 2) {
        DrawAdd(view, PASS_2, ModelRowDrawSecond, models);
    }
    if (passes & 4) {
        DrawAdd(view, PASS_3, ModelRowDrawThird, models);
    }
}

/*
 * @routine 800648EC LitSingleSetUp
 * WHAT IT DOES: Sets the display list up for a model with lights of its own.
 * HOW: As FullModelSetUp, but with the matrix of MatrixFromXformSmall, and gives the lights the model's colours.
 * Entry: the model. Exit: draw_list_end moves on; drawn_last as set.
 */
void LitSingleSetUp(Model *model) {
    if (model->matrix == NULL) {
        model->matrix = PictureAlloc(sizeof(Mtx));
        if (model->matrix == NULL) {
            return;
        }
        MatrixFromXformSmall(&model->at, model->matrix);
    }
    if (!ModelMirror(model->lists, &model->at)) {
        return;
    }
    ModelFilesSet(model);
    ModelLightsSet(model->light, model->shade);
    gSPMatrixOf(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, DrawOwner(model), 0);
}

/*
 * @routine 80064CF4 LitSingleDrawFirst
 * WHAT IT DOES: Draws the first pass of a model with lights of its own.
 * HOW: Sets things up with LitSingleSetUp, then calls the list. Afterwards the lights have the view's own colours again.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void LitSingleDrawFirst(Model *model) {
    LitSingleSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[0]);
    ModelLightsSet(view_now->lights[0].colour, view_now->lights[1].colour);
}

/*
 * @routine 80064E34 LitSingleDrawSecond
 * WHAT IT DOES: Draws the second pass of a model with lights of its own.
 * HOW: Sets things up with LitSingleSetUp, then calls the list. Afterwards the lights have the view's own colours again.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void LitSingleDrawSecond(Model *model) {
    LitSingleSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[1]);
    ModelLightsSet(view_now->lights[0].colour, view_now->lights[1].colour);
}

/*
 * @routine 80064F74 LitSingleDrawThird
 * WHAT IT DOES: Draws the third pass of a model with lights of its own.
 * HOW: Sets things up with LitSingleSetUp, then calls the list. Afterwards the lights have the view's own colours again.
 * Entry: the model. Exit: draw_list_end moves on.
 */
void LitSingleDrawThird(Model *model) {
    LitSingleSetUp(model);
    gSPDisplayList(draw_list_end++, model->lists->pass[2]);
    ModelLightsSet(view_now->lights[0].colour, view_now->lights[1].colour);
}

/*
 * @routine 800650B4 LitSingleShow
 * WHAT IT DOES: Has a model with lights of its own drawn in this tick.
 * HOW: Queues a routine for each pass it has a list for. Its matrix is made anew.
 * Entry: the view, the model. Exit: the view's queue.
 */
void LitSingleShow(s32 view, Model *model) {
    model->matrix = NULL;
    if (model->lists->pass[0] != NULL) {
        DrawAdd(view, PASS_1, LitSingleDrawFirst, model);
    }
    if (model->lists->pass[1] != NULL) {
        DrawAdd(view, PASS_2, LitSingleDrawSecond, model);
    }
    if (model->lists->pass[2] != NULL) {
        DrawAdd(view, PASS_3, LitSingleDrawThird, model);
    }
}

/*
 * @routine 80065150 LitModelDrawFirst
 * WHAT IT DOES: Draws the first pass of a row of models with lights of their own.
 * HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass. The lights have the
 *   colours of the
 *   first model while they are drawn, then the view's own again.
 * Entry: the first model. Exit: draw_list_end moves on.
 */
void LitModelDrawFirst(Model *models) {
    s32 i;

    ModelRowSetUp(models);
    ModelLightsSet(models->light, models->shade);
    for (i = 0; i < models->count; i++) {
        if (models[i].lists->pass[0] != NULL) {
            ModelRowMemberSetUp(models, i);
            gSPDisplayList(draw_list_end++, models[i].lists->pass[0]);
        }
    }
    ModelLightsSet(view_now->lights[0].colour, view_now->lights[1].colour);
}

/*
 * @routine 800653E0 LitModelDrawSecond
 * WHAT IT DOES: Draws the second pass of a row of models with lights of their own.
 * HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass. The lights have the
 *   colours of the
 *   first model while they are drawn, then the view's own again.
 * Entry: the first model. Exit: draw_list_end moves on.
 */
void LitModelDrawSecond(Model *models) {
    s32 i;

    ModelRowSetUp(models);
    ModelLightsSet(models->light, models->shade);
    for (i = 0; i < models->count; i++) {
        if (models[i].lists->pass[1] != NULL) {
            ModelRowMemberSetUp(models, i);
            gSPDisplayList(draw_list_end++, models[i].lists->pass[1]);
        }
    }
    ModelLightsSet(view_now->lights[0].colour, view_now->lights[1].colour);
}
