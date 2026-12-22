/* A model that moves along with the camera, so that it always lies around it. */
#include "sbk2.h"

/*
 * @routine 800659E4 CameraModelDraw
 * WHAT IT DOES: Draws a model at the place of the camera, unturned.
 * HOW: Makes its matrix from the eye's place, the mirror directions if it shines, names its files
 *   and calls its three display lists. Without memory for the matrices it is not drawn.
 * Entry: the model. Exit: draw_list_end moves on; drawn_last as set.
 */
void CameraModelDraw(Model *model) {
    s32 i;

    model->matrix = PictureAlloc(sizeof(Mtx));
    if (model->matrix == NULL) {
        return;
    }
    unturned_place.t = view_now->camera.t;
    MatrixFromXform(&unturned_place, model->matrix);
    if (!ModelMirror(model->lists, &model->at)) {
        return;
    }
    ModelFilesSet(model);
    gSPMatrixOf(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, DrawOwner(model), 0);
    for (i = 0; i < 3; i++) {
        if (model->lists->pass[i] != NULL) {
            gSPDisplayList(draw_list_end++, model->lists->pass[i]);
        }
    }
}

/*
 * @routine 80065DA8 CameraModelShow
 * WHAT IT DOES: Asks for a model to be drawn around the camera of a view, behind everything else.
 * HOW: Forgets its matrix and asks for the draw in the lowest layer.
 * Entry: the view, the model. Exit: nothing.
 */
void CameraModelShow(u16 view, Model *model) {
    model->matrix = NULL;
    DrawAdd(view, 0, CameraModelDraw, model);
}
