/* Models of several parts that bring their own lights: the pass for their see-through parts, and what asks for a draw. */
#include "sbk2.h"

enum { HAS_FIRST = 1, HAS_SECOND = 2, HAS_THIRD = 4 };
enum { LAYER_FIRST = 1, LAYER_SECOND = 3, LAYER_THIRD = 5 };

#define COLOUR(c) ((c)[0] << 24 | (c)[1] << 16 | (c)[2] << 8)

/* what a model's file starts with */
typedef struct ModelFile {
    /* 0x0 */ s32 flags;
    /* 0x4 */ Gfx *first;      /* a display list for each of three layers, or NULL */
    /* 0x8 */ Gfx *second;
    /* 0xC */ Gfx *third;
} ModelFile;

/* one part of a model; the parts lie in a row, and the first holds what they share */
typedef struct ModelPart {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelFile *file;
    /* 0x24 */ void *segment1;
    /* 0x28 */ void *segment2;
    /* 0x2C */ void *segment3;
    /* 0x30 */ Mtx *matrix;    /* made in the frame it is drawn in */
    /* 0x34 */ u8 light[3];
    /* 0x37 */ u8 count;
    /* 0x38 */ u8 ambient[3];
    /* 0x3B */ u8 pad3B;
} ModelPart; /* 0x3C */

typedef struct Light {
    /* 0x0 */ u8 colour[3];
    /* 0x3 */ u8 pad3[0xD];
} Light; /* 0x10 */

/* a view of the frame */
typedef struct View {
    /* 0x000 */ u8 pad000[0x120];
    /* 0x120 */ Xform eye;
    /* 0x140 */ u8 pad140[8];
    /* 0x148 */ Light lights[2];
} View;

extern Gfx *draw_list_end;  /* the end of the display list being built */
extern View *view_now; /* the view being drawn */

void ModelRowSetUp(ModelPart *parts);
void ModelRowMemberSetUp(ModelPart *parts, s32 part);
void LitModelDrawFirst(ModelPart *parts);
void LitModelDrawSecond(ModelPart *parts);
void DrawAdd(u16 view, u8 layer, void *draw, void *arg);

/*
 * @routine 80065670 LitModelDrawThird
 * WHAT IT DOES: Draws the third display list of each part of a model under the model's own lights.
 * HOW: Sets the two light colours to the model's, sets up and calls the list of each part that has one, and puts the
 *   colours of the view back.
 * Entry: the parts. Exit: draw_list_end moves on.
 */
void LitModelDrawThird(ModelPart *parts) {
    Mtx unused;
    s32 i;

    ModelRowSetUp(parts);
    gSPLightColor(draw_list_end++, 1, COLOUR(parts->light));
    gSPLightColor(draw_list_end++, 2, COLOUR(parts->ambient));
    for (i = 0; i < parts->count; i++) {
        if (parts[i].file->third != NULL) {
            ModelRowMemberSetUp(parts, i);
            gSPDisplayList(draw_list_end++, parts[i].file->third);
        }
    }
    gSPLightColor(draw_list_end++, 1, COLOUR(view_now->lights[0].colour));
    gSPLightColor(draw_list_end++, 2, COLOUR(view_now->lights[1].colour));
}

/*
 * @routine 80065900 LitModelShow
 * WHAT IT DOES: Asks for a model with its own lights to be drawn in a view.
 * HOW: Notes the count of parts, forgets their matrices, and asks for each of the three layers that any part has a list for.
 * Entry: the view, the parts, how many. Exit: nothing.
 */
void LitModelShow(s32 view, ModelPart *parts, s32 count) {
    s32 has;
    s32 i;

    has = 0;
    parts->count = count;
    for (i = 0; i < count; i++) {
        parts[i].matrix = NULL;
        if (parts[i].file->first != NULL) {
            has |= HAS_FIRST;
        }
        if (parts[i].file->second != NULL) {
            has |= HAS_SECOND;
        }
        if (parts[i].file->third != NULL) {
            has |= HAS_THIRD;
        }
    }
    if (has & HAS_FIRST) {
        DrawAdd(view, LAYER_FIRST, LitModelDrawFirst, parts);
    }
    if (has & HAS_SECOND) {
        DrawAdd(view, LAYER_SECOND, LitModelDrawSecond, parts);
    }
    if (has & HAS_THIRD) {
        DrawAdd(view, LAYER_THIRD, LitModelDrawThird, parts);
    }
}
