/* A model that moves along with the camera, so that it always lies around it. */
#include "sbk2.h"

enum { SHINY = 1 };              /* ModelFile.flags: it mirrors its surroundings */
enum { DRAWING_MODELS = 3 };     /* drawn_last */

/* what a model's file starts with */
typedef struct ModelFile {
    /* 0x0 */ s32 flags;
    /* 0x4 */ Gfx *first;      /* its display lists, or NULL */
    /* 0x8 */ Gfx *second;
    /* 0xC */ Gfx *third;
} ModelFile;

typedef struct Model {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelFile *file;
    /* 0x24 */ void *segment1;
    /* 0x28 */ void *segment2;
    /* 0x2C */ void *segment3;
    /* 0x30 */ Mtx *matrix;    /* made in the frame it is drawn in */
} Model;

/* the two directions a mirroring surface needs */
typedef struct LookAt {
    /* 0x00 */ u8 x[0x10];
    /* 0x10 */ u8 y[0x10];
} LookAt;

/* a view of the frame */
typedef struct View {
    /* 0x000 */ u8 pad000[0x120];
    /* 0x120 */ Xform eye;
} View;

extern Xform unturned_place;   /* no turn; the move is set as needed */
extern void *segment1_set;   /* the segments set last */
extern void *segment2_set;
extern void *segment3_set;
extern Gfx *draw_list_end;    /* the end of the display list being built */
extern s16 drawn_last;     /* what the last things drawn were */
extern View *view_now;   /* the view being drawn */

void *PictureAlloc(s32 size);
void MatrixFromXform(Xform *from, Mtx *to);
void MirrorDirections(Xform *eye, Xform *model, f32 *at_x, f32 *at_y, f32 *at_z, f32 *up_x, f32 *up_y, f32 *up_z);
void DrawAdd(u16 view, u8 layer, void *draw, void *arg);
void guLookAtReflect(Mtx *m, LookAt *look, f32 eye_x, f32 eye_y, f32 eye_z, f32 at_x, f32 at_y, f32 at_z, f32 up_x, f32 up_y, f32 up_z);

/*
 * @routine 800659E4 CameraModelDraw
 * WHAT IT DOES: Draws a model at the place of the camera, unturned.
 * HOW: Makes its matrix from the eye's place, the mirror directions if it shines, sets the segments that are not set yet
 *   and calls its three display lists. Without memory for the matrices it is not drawn.
 * Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
 */
void CameraModelDraw(Model *model) {
    Mtx unused;
    f32 at_x;
    f32 at_y;
    f32 at_z;
    f32 up_x;
    f32 up_y;
    f32 up_z;
    LookAt *look;

    model->matrix = PictureAlloc(sizeof(Mtx));
    if (model->matrix == NULL) {
        return;
    }
    unturned_place.t = view_now->eye.t;
    MatrixFromXform(&unturned_place, model->matrix);
    if (model->file->flags & SHINY) {
        look = PictureAlloc(sizeof(LookAt));
        if (look == NULL) {
            return;
        }
        MirrorDirections(&view_now->eye, &model->at, &at_x, &at_y, &at_z, &up_x, &up_y, &up_z);
        guLookAtReflect(&unused, look, 0.0f, 0.0f, 0.0f, at_x, at_y, at_z, up_x, up_y, up_z);
        gSPLookAtX(draw_list_end++, look->x);
        gSPLookAtY(draw_list_end++, look->y);
    }
    if (drawn_last != DRAWING_MODELS) {
        drawn_last = DRAWING_MODELS;
        gDPPipeSync(draw_list_end++);
        gDPSetTexturePersp(draw_list_end++, G_TP_PERSP);
        if (model->segment1 != NULL) {
            gSPSegment(draw_list_end++, 1, model->segment1);
        }
        if (model->segment2 != NULL) {
            gSPSegment(draw_list_end++, 2, model->segment2);
        }
        if (model->segment3 != NULL) {
            gSPSegment(draw_list_end++, 3, model->segment3);
        }
    } else {
        if (model->segment1 != NULL && model->segment1 != segment1_set) {
            gSPSegment(draw_list_end++, 1, model->segment1);
        }
        if (model->segment2 != NULL && model->segment2 != segment2_set) {
            gSPSegment(draw_list_end++, 2, model->segment2);
        }
        if (model->segment3 != NULL && model->segment3 != segment3_set) {
            gSPSegment(draw_list_end++, 3, model->segment3);
        }
    }
    segment1_set = model->segment1;
    segment2_set = model->segment2;
    segment3_set = model->segment3;
    gSPMatrix(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
    if (model->file->first != NULL) {
        gSPDisplayList(draw_list_end++, model->file->first);
    }
    if (model->file->second != NULL) {
        gSPDisplayList(draw_list_end++, model->file->second);
    }
    if (model->file->third != NULL) {
        gSPDisplayList(draw_list_end++, model->file->third);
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
