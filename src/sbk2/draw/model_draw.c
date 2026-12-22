/* Drawing models. A model has up to three display lists, drawn in three passes of
 * the frame, and a matrix that is made for the first one that is drawn. Each kind
 * of model has a routine that sets things up, one for each pass, and one that puts
 * the passes into the view's list of things to draw. */
#include "sbk2.h"

enum { SHINY = 1 };           /* ModelLists.flags: it mirrors its surroundings */
enum { DRAWING_MODELS = 3 };  /* drawn_last */
enum { PASS_1 = 1, PASS_2 = 3, PASS_3 = 5 };

typedef struct ModelLists {
    /* 0x0 */ s32 flags;
    /* 0x4 */ Gfx *pass[3];   /* or NULL */
} ModelLists; /* 0x10 */

typedef struct Model {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelLists *lists;
    /* 0x24 */ void *segment1;   /* what its lists point into; NULL leaves what is set */
    /* 0x28 */ void *segment2;
    /* 0x2C */ void *segment3;
    /* 0x30 */ Mtx *matrix;      /* made in the frame it is drawn in */
    /* 0x34 */ u8 light[3];      /* the colour of the light on it */
    /* 0x37 */ u8 count;         /* for a row of models, on the first: how many */
    /* 0x38 */ u8 shade[3];      /* and of the light from all around */
    /* 0x3B */ u8 alpha;
} Model; /* 0x3C */

/* the two directions a mirroring surface needs */
typedef struct LookAt {
    /* 0x00 */ u8 x[0x10];
    /* 0x10 */ u8 y[0x10];
} LookAt;

/* a view of the frame */
typedef struct View {
    /* 0x000 */ u8 pad000[0x120];
    /* 0x120 */ Xform eye;
    /* 0x140 */ u8 pad140[8];
    /* 0x148 */ u8 light[3];
    /* 0x14B */ u8 pad14B[0xD];
    /* 0x158 */ u8 shade[3];
} View;

/* Marks that the display list draws models now, with their pictures in perspective, and sets all three segments. */
#define BEGIN_MODELS(model)                                             \
{                                                                       \
    gDPPipeSync(draw_list_end++);                                          \
    gDPSetTexturePersp(draw_list_end++, G_TP_PERSP);                       \
    drawn_last = DRAWING_MODELS;                                        \
    if ((model)->segment1 != NULL) {                                    \
        gSPSegment(draw_list_end++, 1, (model)->segment1);                 \
    }                                                                   \
    if ((model)->segment2 != NULL) {                                    \
        gSPSegment(draw_list_end++, 2, (model)->segment2);                 \
    }                                                                   \
    if ((model)->segment3 != NULL) {                                    \
        gSPSegment(draw_list_end++, 3, (model)->segment3);                 \
    }                                                                   \
}

#define KEEP_SEGMENTS(model)                                            \
{                                                                       \
    segment1_set = (model)->segment1;                                     \
    segment2_set = (model)->segment2;                                     \
    segment3_set = (model)->segment3;                                     \
}

/* Sets a segment if the model needs it and another one is set. */
#define NEED_SEGMENT(number, wanted, set)                               \
    if ((wanted) != NULL && (wanted) != (set)) {                        \
        gSPSegment(draw_list_end++, number, wanted);                       \
    }

/* The same, keeping what is set. */
#define SWAP_SEGMENT(number, wanted, set)                               \
    if ((wanted) != (set)) {                                            \
        if ((wanted) != NULL) {                                         \
            gSPSegment(draw_list_end++, number, wanted);                   \
        }                                                               \
        (set) = (wanted);                                               \
    }

#define RGB(colour) (((colour)[0] << 24) | ((colour)[1] << 16) | ((colour)[2] << 8))

/* The colours of the two lights: a model's own, or the view's again. */
#define SET_LIGHTS(from)                                                \
{                                                                       \
    gSPLightColor(draw_list_end++, 1, RGB((from)->light));                 \
    gSPLightColor(draw_list_end++, 2, RGB((from)->shade));                 \
}

extern void *segment1_set;   /* the segments set last */
extern void *segment2_set;
extern void *segment3_set;
extern Gfx *draw_list_end;    /* the end of the display list being built */
extern Mtx *view_turn_matrix;    /* the view's turn */
extern s16 drawn_last;     /* what the last things drawn were */
extern View *view_now;   /* the view being drawn */

void *PictureAlloc(s32 size);
void MatrixFromXform(Xform *from, Mtx *to);
void MatrixFromXformSmall(Xform *from, Mtx *to);
void MirrorDirections(Xform *eye, Xform *model, f32 *at_x, f32 *at_y, f32 *at_z, f32 *up_x, f32 *up_y, f32 *up_z);
void guLookAtReflect(Mtx *m, LookAt *look, f32 eye_x, f32 eye_y, f32 eye_z, f32 at_x, f32 at_y, f32 at_z, f32 up_x, f32 up_y, f32 up_z);
void DrawAdd(u16 view, u8 layer, void *draw, void *arg);
s32 PlaceTooFar(Vec3i *at);

/*
 * @routine 80062CF0 FullModelSetUp
 * WHAT IT DOES: Sets the display list up for a model, with the matrix of MatrixFromXform.
 * HOW: Makes its matrix once a frame, and the two mirror directions if it shines. Without memory for them nothing is
 *   done. Then sets the segments that are not set yet.
 * Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
 */
void FullModelSetUp(Model *model) {
    Mtx unused;
    f32 at_x;
    f32 at_y;
    f32 at_z;
    f32 up_x;
    f32 up_y;
    f32 up_z;
    LookAt *look;

    if (model->matrix == NULL) {
        model->matrix = PictureAlloc(sizeof(Mtx));
        if (model->matrix == NULL) {
            return;
        }
        MatrixFromXform(&model->at, model->matrix);
    }
    if (model->lists->flags & SHINY) {
        look = PictureAlloc(sizeof(LookAt));
        if (look == NULL) {
            return;
        }
        MirrorDirections(&view_now->eye, &model->at, &at_x, &at_y, &at_z, &up_x, &up_y, &up_z);
        guLookAtReflect(&unused, look, 0, 0, 0, at_x, at_y, at_z, up_x, up_y, up_z);
        gSPLookAtX(draw_list_end++, look->x);
        gSPLookAtY(draw_list_end++, look->y);
    }
    if (drawn_last != DRAWING_MODELS) {
        BEGIN_MODELS(model);
    } else {
        NEED_SEGMENT(1, model->segment1, segment1_set);
        NEED_SEGMENT(2, model->segment2, segment2_set);
        NEED_SEGMENT(3, model->segment3, segment3_set);
    }
    KEEP_SEGMENTS(model);
    gSPMatrix(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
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
 * WHAT IT DOES: Has a model drawn in this frame.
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
 * HOW: As FullModelSetUp, but a segment is only stored when it changes.
 * Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
 */
void ModelSetUp(Model *model) {
    Mtx unused;
    f32 at_x;
    f32 at_y;
    f32 at_z;
    f32 up_x;
    f32 up_y;
    f32 up_z;
    LookAt *look;

    if (model->matrix == NULL) {
        model->matrix = PictureAlloc(sizeof(Mtx));
        if (model->matrix == NULL) {
            return;
        }
        MatrixFromXformSmall(&model->at, model->matrix);
    }
    if (model->lists->flags & SHINY) {
        look = PictureAlloc(sizeof(LookAt));
        if (look == NULL) {
            return;
        }
        MirrorDirections(&view_now->eye, &model->at, &at_x, &at_y, &at_z, &up_x, &up_y, &up_z);
        guLookAtReflect(&unused, look, 0, 0, 0, at_x, at_y, at_z, up_x, up_y, up_z);
        gSPLookAtX(draw_list_end++, look->x);
        gSPLookAtY(draw_list_end++, look->y);
    }
    if (drawn_last != DRAWING_MODELS) {
        BEGIN_MODELS(model);
        KEEP_SEGMENTS(model);
    } else {
        SWAP_SEGMENT(1, model->segment1, segment1_set);
        SWAP_SEGMENT(2, model->segment2, segment2_set);
        SWAP_SEGMENT(3, model->segment3, segment3_set);
    }
    gSPMatrix(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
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
 * WHAT IT DOES: Has a model drawn in this frame.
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
 * WHAT IT DOES: Has a model, when it is in sight, drawn in this frame.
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
        ModelSetUp(model);
        gDPPipeSync(draw_list_end++);
        gDPSetEnvColor(draw_list_end++, 255, 255, 255, model->alpha);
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
        ModelSetUp(model);
        gDPPipeSync(draw_list_end++);
        gDPSetEnvColor(draw_list_end++, 255, 255, 255, model->alpha);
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
        ModelSetUp(model);
        gDPPipeSync(draw_list_end++);
        gDPSetEnvColor(draw_list_end++, 255, 255, 255, model->alpha);
        gSPDisplayList(draw_list_end++, model->lists->pass[2]);
    }
}

/*
 * @routine 800639F8 FadedModelShow
 * WHAT IT DOES: Has a model that fades, when it is in sight, drawn in this frame.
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
 *   The rest
 *   is as in ModelSetUp.
 * Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
 */
void FacingModelSetUp(Model *model) {
    Mtx unused;
    f32 at_x;
    f32 at_y;
    f32 at_z;
    f32 up_x;
    f32 up_y;
    f32 up_z;
    LookAt *look;

    if (model->matrix == NULL) {
        model->matrix = PictureAlloc(2 * sizeof(Mtx));
        if (model->matrix == NULL) {
            return;
        }
        model->matrix[0].m[0] = 0x10000;
        model->matrix[0].m[1] = 0;
        model->matrix[0].m[2] = 1;
        model->matrix[0].m[3] = 0;
        model->matrix[0].m[4] = 0;
        model->matrix[0].m[5] = 0x10000;
        model->matrix[0].m[6] = (model->at.t.x & 0xFFFF0000) + ((model->at.t.y >> 16) & 0xFFFF);
        model->matrix[0].m[7] = (model->at.t.z & 0xFFFF0000) + 1;
        model->matrix[0].m[8] = 0;
        model->matrix[0].m[9] = 0;
        model->matrix[0].m[10] = 0;
        model->matrix[0].m[11] = 0;
        model->matrix[0].m[12] = 0;
        model->matrix[0].m[13] = 0;
        model->matrix[0].m[14] = (model->at.t.x << 16) + (model->at.t.y & 0xFFFF);
        model->matrix[0].m[15] = model->at.t.z << 16;
        model->matrix[1].m[0] = ((model->at.m[0][0] << 1) & 0xFFFF0000) + ((model->at.m[0][1] >> 15) & 0xFFFF);
        model->matrix[1].m[1] = (model->at.m[0][2] << 1) & 0xFFFF0000;
        model->matrix[1].m[2] = ((model->at.m[1][0] << 1) & 0xFFFF0000) + ((model->at.m[1][1] >> 15) & 0xFFFF);
        model->matrix[1].m[3] = (model->at.m[1][2] << 1) & 0xFFFF0000;
        model->matrix[1].m[4] = ((model->at.m[2][0] << 1) & 0xFFFF0000) + ((model->at.m[2][1] >> 15) & 0xFFFF);
        model->matrix[1].m[5] = (model->at.m[2][2] << 1) & 0xFFFF0000;
        model->matrix[1].m[6] = 0;
        model->matrix[1].m[7] = 1;
        model->matrix[1].m[8] = ((model->at.m[0][0] << 17) & 0xFFFF0000) + ((model->at.m[0][1] << 1) & 0xFFFF);
        model->matrix[1].m[9] = (model->at.m[0][2] << 17) & 0xFFFF0000;
        model->matrix[1].m[10] = ((model->at.m[1][0] << 17) & 0xFFFF0000) + ((model->at.m[1][1] << 1) & 0xFFFF);
        model->matrix[1].m[11] = (model->at.m[1][2] << 17) & 0xFFFF0000;
        model->matrix[1].m[12] = ((model->at.m[2][0] << 17) & 0xFFFF0000) + ((model->at.m[2][1] << 1) & 0xFFFF);
        model->matrix[1].m[13] = (model->at.m[2][2] << 17) & 0xFFFF0000;
        model->matrix[1].m[14] = 0;
        model->matrix[1].m[15] = 0;
    }
    if (model->lists->flags & SHINY) {
        look = PictureAlloc(sizeof(LookAt));
        if (look == NULL) {
            return;
        }
        MirrorDirections(&view_now->eye, &model->at, &at_x, &at_y, &at_z, &up_x, &up_y, &up_z);
        guLookAtReflect(&unused, look, 0, 0, 0, at_x, at_y, at_z, up_x, up_y, up_z);
        gSPLookAtX(draw_list_end++, look->x);
        gSPLookAtY(draw_list_end++, look->y);
    }
    if (drawn_last != DRAWING_MODELS) {
        BEGIN_MODELS(model);
        KEEP_SEGMENTS(model);
    } else {
        SWAP_SEGMENT(1, model->segment1, segment1_set);
        SWAP_SEGMENT(2, model->segment2, segment2_set);
        SWAP_SEGMENT(3, model->segment3, segment3_set);
    }
    gSPMatrix(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
    gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
    gSPMatrix(draw_list_end++, model->matrix + 1, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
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
 * WHAT IT DOES: Has a model that turns along with the view, when it is in sight, drawn in this frame.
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
 * HOW: Takes the memory for all their matrices at once and makes them, the first time in a frame. The segments are
 *   those of
 *   the first model. Without memory for them nothing is done.
 * Entry: the first model. Exit: the matrices; draw_list_end moves on; the segments and drawn_last as set.
 */
void ModelRowSetUp(Model *models) {
    Mtx unused;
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
    if (drawn_last != DRAWING_MODELS) {
        BEGIN_MODELS(models);
        KEEP_SEGMENTS(models);
    }
}

/*
 * @routine 800643AC ModelRowMemberSetUp
 * WHAT IT DOES: Sets the display list up for one model of a row.
 * HOW: Sets its segments that are not set yet and its matrix. If it shines, the mirror directions are made for the
 *   first
 *   model of the row, not for itself.
 * Entry: the first model, which one. Exit: draw_list_end moves on; the segments and drawn_last as set.
 */
void ModelRowMemberSetUp(Model *models, s32 i) {
    Mtx unused;
    f32 at_x;
    f32 at_y;
    f32 at_z;
    f32 up_x;
    f32 up_y;
    f32 up_z;
    LookAt *look;

    if (models[i].lists->flags & SHINY) {
        look = PictureAlloc(sizeof(LookAt));
        if (look == NULL) {
            return;
        }
        MirrorDirections(&view_now->eye, &models->at, &at_x, &at_y, &at_z, &up_x, &up_y, &up_z);
        guLookAtReflect(&unused, look, 0, 0, 0, at_x, at_y, at_z, up_x, up_y, up_z);
        gSPLookAtX(draw_list_end++, look->x);
        gSPLookAtY(draw_list_end++, look->y);
    }
    SWAP_SEGMENT(1, models[i].segment1, segment1_set);
    SWAP_SEGMENT(2, models[i].segment2, segment2_set);
    SWAP_SEGMENT(3, models[i].segment3, segment3_set);
    gSPMatrix(draw_list_end++, models[i].matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
}

/*
 * @routine 80064628 ModelRowDrawFirst
 * WHAT IT DOES: Draws the first pass of a row of models.
 * HOW: Sets things up with ModelRowSetUp, then takes each model that has a list for this pass.
 * Entry: the first model. Exit: draw_list_end moves on.
 */
void ModelRowDrawFirst(Model *models) {
    Mtx unused;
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
    Mtx unused;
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
    Mtx unused;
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
 * WHAT IT DOES: Has a row of models drawn in this frame.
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
 * Entry: the model. Exit: draw_list_end moves on; the segments and drawn_last as set.
 */
void LitSingleSetUp(Model *model) {
    Mtx unused;
    f32 at_x;
    f32 at_y;
    f32 at_z;
    f32 up_x;
    f32 up_y;
    f32 up_z;
    LookAt *look;

    if (model->matrix == NULL) {
        model->matrix = PictureAlloc(sizeof(Mtx));
        if (model->matrix == NULL) {
            return;
        }
        MatrixFromXformSmall(&model->at, model->matrix);
    }
    if (model->lists->flags & SHINY) {
        look = PictureAlloc(sizeof(LookAt));
        if (look == NULL) {
            return;
        }
        MirrorDirections(&view_now->eye, &model->at, &at_x, &at_y, &at_z, &up_x, &up_y, &up_z);
        guLookAtReflect(&unused, look, 0, 0, 0, at_x, at_y, at_z, up_x, up_y, up_z);
        gSPLookAtX(draw_list_end++, look->x);
        gSPLookAtY(draw_list_end++, look->y);
    }
    if (drawn_last != DRAWING_MODELS) {
        BEGIN_MODELS(model);
    } else {
        NEED_SEGMENT(1, model->segment1, segment1_set);
        NEED_SEGMENT(2, model->segment2, segment2_set);
        NEED_SEGMENT(3, model->segment3, segment3_set);
    }
    KEEP_SEGMENTS(model);
    SET_LIGHTS(model);
    gSPMatrix(draw_list_end++, model->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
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
    SET_LIGHTS(view_now);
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
    SET_LIGHTS(view_now);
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
    SET_LIGHTS(view_now);
}

/*
 * @routine 800650B4 LitSingleShow
 * WHAT IT DOES: Has a model with lights of its own drawn in this frame.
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
    Mtx unused;
    s32 i;

    ModelRowSetUp(models);
    SET_LIGHTS(models);
    for (i = 0; i < models->count; i++) {
        if (models[i].lists->pass[0] != NULL) {
            ModelRowMemberSetUp(models, i);
            gSPDisplayList(draw_list_end++, models[i].lists->pass[0]);
        }
    }
    SET_LIGHTS(view_now);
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
    Mtx unused;
    s32 i;

    ModelRowSetUp(models);
    SET_LIGHTS(models);
    for (i = 0; i < models->count; i++) {
        if (models[i].lists->pass[1] != NULL) {
            ModelRowMemberSetUp(models, i);
            gSPDisplayList(draw_list_end++, models[i].lists->pass[1]);
        }
    }
    SET_LIGHTS(view_now);
}
