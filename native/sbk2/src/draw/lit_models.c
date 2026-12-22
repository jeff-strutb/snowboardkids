/* Models of several parts that bring their own lights: the pass for their see-through parts, and what asks for a draw. */
#include "sbk2.h"

enum { HAS_FIRST = 1, HAS_SECOND = 2, HAS_THIRD = 4 };
enum { LAYER_FIRST = 1, LAYER_SECOND = 3, LAYER_THIRD = 5 };

/*
 * @routine 80065670 LitModelDrawThird
 * WHAT IT DOES: Draws the third display list of each part of a model under the model's own lights.
 * HOW: Sets the two light colours to the model's, sets up and calls the list of each part that has one, and puts the
 *   colours of the view back.
 * Entry: the parts. Exit: draw_list_end moves on.
 */
void LitModelDrawThird(Model *parts) {
    s32 i;

    ModelRowSetUp(parts);
    ModelLightsSet(parts->light, parts->shade);
    for (i = 0; i < parts->count; i++) {
        if (parts[i].lists->pass[2] != NULL) {
            ModelRowMemberSetUp(parts, i);
            gSPDisplayList(draw_list_end++, parts[i].lists->pass[2]);
        }
    }
    ModelLightsSet(view_now->lights[0].colour, view_now->lights[1].colour);
}

/*
 * @routine 80065900 LitModelShow
 * WHAT IT DOES: Asks for a model with its own lights to be drawn in a view.
 * HOW: Notes the count of parts, forgets their matrices, and asks for each of the three layers that any part has a list for.
 * Entry: the view, the parts, how many. Exit: nothing.
 */
void LitModelShow(s32 view, Model *parts, s32 count) {
    s32 has;
    s32 i;

    has = 0;
    parts->count = count;
    for (i = 0; i < count; i++) {
        parts[i].matrix = NULL;
        if (parts[i].lists->pass[0] != NULL) {
            has |= HAS_FIRST;
        }
        if (parts[i].lists->pass[1] != NULL) {
            has |= HAS_SECOND;
        }
        if (parts[i].lists->pass[2] != NULL) {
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
