/* The views: the parts of the screen that are drawn by themselves, each with its
 * place, edges, camera, lights, fog, fade and lists of what is to be drawn. The
 * whole screen is the first of them and all the others lie in it. */
#include "sbk2.h"

/* A thing to draw: the view's list of a layer runs through the layers themselves,
 * whose own records draw nothing. */
typedef struct DrawNode {
    /* 0x0 */ struct DrawNode *next;
    /* 0x4 */ void (*draw)(void *arg);
    /* 0x8 */ void *arg;
    /* 0xC */ u8 padC[3];
    /* 0xF */ u8 layer;
} DrawNode; /* 0x10 */

typedef struct Light {
    /* 0x0 */ u8 colour[3];
    /* 0x3 */ u8 pad3;
    /* 0x4 */ u8 colour_copy[3];
    /* 0x7 */ u8 pad7;
    /* 0x8 */ u8 direction[3];
    /* 0xB */ u8 padB[5];
} Light; /* 0x10 */

/* A part of the screen with its own middle, edges, camera, lights and fog. */
typedef struct View {
    /* 0x000 */ struct View *parent;     /* its place and edges are taken from this one */
    /* 0x004 */ struct View *prev;       /* all views, a child after its parent */
    /* 0x008 */ struct View *next;
    /* 0x00C */ struct View *draw_prev;  /* all views as they are drawn, low priority first */
    /* 0x010 */ struct View *draw_next;
    /* 0x014 */ u8 priority;
    /* 0x015 */ u8 kind;                 /* 0 flat, 1 with depth: the microcode too */
    /* 0x016 */ u16 id;
    /* 0x018 */ DrawNode layers[8];
    /* 0x098 */ Gfx *link;               /* where its task's list calls what is drawn */
    /* 0x09C */ struct FrameTask *task;  /* only in the last of views that share one */
    /* 0x0A0 */ s16 x;                   /* its middle, from the parent's */
    /* 0x0A2 */ s16 y;
    /* 0x0A4 */ s16 left;                /* its edges, from its middle */
    /* 0x0A6 */ s16 top;
    /* 0x0A8 */ s16 right;
    /* 0x0AA */ s16 bottom;
    /* 0x0AC */ s16 center_x;            /* the same on the screen, cut to the parent's */
    /* 0x0AE */ s16 center_y;
    /* 0x0B0 */ s16 clip_left;
    /* 0x0B2 */ s16 clip_top;
    /* 0x0B4 */ s16 clip_right;
    /* 0x0B6 */ s16 clip_bottom;
    /* 0x0B8 */ u8 clears;               /* CLEAR_COLOUR, CLEAR_DEPTH */
    /* 0x0B9 */ u8 clear_red;
    /* 0x0BA */ u8 clear_green;
    /* 0x0BB */ u8 clear_blue;
    /* 0x0BC */ u8 fade_red;
    /* 0x0BD */ u8 fade_green;
    /* 0x0BE */ u8 fade_blue;
    /* 0x0BF */ u8 fade;                 /* how much of that colour lies over it */
    /* 0x0C0 */ u8 fade_target;
    /* 0x0C1 */ u8 fade_steps;           /* pictures until it is reached */
    /* 0x0C2 */ u8 padC2[6];
    /* 0x0C8 */ Vp viewport;
    /* 0x0D8 */ u16 persp_norm;
    /* 0x0DA */ u16 group;               /* views that are lit and moved together */
    /* 0x0DC */ u8 padDC[4];
    /* 0x0E0 */ Mtx projection;
    /* 0x120 */ Xform camera;
    /* 0x140 */ u16 light_count;
    /* 0x142 */ u8 pad142[6];
    /* 0x148 */ Light lights[8];         /* after the lights the light from everywhere */
    /* 0x1C8 */ s16 fog_near;
    /* 0x1CA */ s16 fog_far;
    /* 0x1CC */ u8 fog_red;
    /* 0x1CD */ u8 fog_green;
    /* 0x1CE */ u8 fog_blue;
    /* 0x1CF */ u8 fog_alpha;
    /* 0x1D0 */ f32 height;              /* 1 for as high as the screen */
    /* 0x1D4 */ u8 pad1D4[4];
} View; /* 0x1D8 */

enum { CLEAR_COLOUR = 1, CLEAR_DEPTH = 2 };

#define NO_ID 0xFFFF
#define VIEW_COUNT 17
#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define DEPTH_SCALE 511         /* of a viewport */
#define FAR_AWAY 0x0FEA0000     /* what is farther from the camera, along any axis, is not drawn */

/* A light as the game's tables give it. */
typedef struct LightSource {
    /* 0x0 */ u8 colour[3];
    /* 0x3 */ u8 pad3;
    /* 0x4 */ u8 direction[3];
    /* 0x7 */ u8 pad7;
} LightSource; /* 8 */

extern Xform identity_matrix;               /* no turn, no move */
extern View view_screen;                /* the whole screen */
extern View *view_by_id[VIEW_COUNT];   /* the views by their ids */
extern s16 screen_shift_y;                 /* the screen's shift down */
extern View *view_now;               /* the view being drawn */
extern s16 screen_shift_x;                 /* the screen's shift to the right */

void guPerspective(Mtx *matrix, u16 *persp_norm, f32 fov, f32 aspect, f32 near, f32 far, f32 scale);
void NodeMemoryEmpty(void);
void *NodeAlloc(u32 size);
void ScreenShift(void);
void ViewEmpty(View *view);

/*
 * @routine 8006F6F4 ScreenShift
 * WHAT IT DOES: Puts the whole screen at its shift.
 * HOW: Two globals say how far it is moved; they are 0 from the start.
 * Entry: nothing. Exit: the first view's place.
 */
void ScreenShift(void) {
    view_screen.x = screen_shift_x;
    view_screen.y = screen_shift_y;
}

/*
 * @routine 8006F718 ViewReset
 * WHAT IT DOES: Sets up the first view, the whole screen, and leaves no
 *   other.
 * HOW: Its edges are the screen's from the middle. It has no number of its
 *   own: the table of the views by number is emptied.
 * Entry: nothing. Exit: view_screen, view_by_id.
 */
void ViewReset(void) {
    s32 i;

    view_screen.parent = NULL;
    view_screen.prev = NULL;
    view_screen.next = NULL;
    view_screen.draw_prev = NULL;
    view_screen.draw_next = NULL;
    view_screen.priority = 0;
    view_screen.id = NO_ID;
    view_screen.x = 0;
    view_screen.y = 0;
    view_screen.left = -SCREEN_WIDTH / 2;
    view_screen.top = -SCREEN_HEIGHT / 2;
    view_screen.right = SCREEN_WIDTH / 2;
    view_screen.bottom = SCREEN_HEIGHT / 2;
    view_screen.fade_red = 0;
    view_screen.fade_green = 0;
    view_screen.fade_blue = 0;
    view_screen.fade = 0;
    view_screen.fade_steps = 0;
    screen_shift_x = 0;
    screen_shift_y = 0;
    view_screen.clear_red = 0;
    view_screen.clear_green = 0;
    view_screen.clear_blue = 0;
    ViewEmpty(&view_screen);
    NodeMemoryEmpty();
    ScreenShift();
    for (i = VIEW_COUNT - 1; i >= 0; i--) {
        view_by_id[i] = NULL;
    }
}

/*
 * @routine 8006F82C ViewPlaceAll
 * WHAT IT DOES: Works out where every view lies on the screen.
 * HOW: Goes down the list, where a parent stands before its children. A
 *   view's middle is taken from its parent's, its edges from its own middle
 *   and cut to the parent's edges; edges that cross make an empty view. The
 *   viewport's middle, in quarters of a dot, goes with it.
 * Entry: nothing. Exit: the views' centers, clips and viewports.
 */
void ViewPlaceAll(void) {
    View *view;
    s16 center_x;
    s16 center_y;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    center_x = SCREEN_WIDTH / 2;
    center_y = SCREEN_HEIGHT / 2;
    left = 0;
    top = 0;
    right = SCREEN_WIDTH - 1;
    bottom = SCREEN_HEIGHT - 1;
    for (view = &view_screen; view != NULL; view = view->next) {
        if (view->parent != NULL) {
            center_x = view->parent->center_x;
            center_y = view->parent->center_y;
            left = view->parent->clip_left;
            top = view->parent->clip_top;
            right = view->parent->clip_right;
            bottom = view->parent->clip_bottom;
        }
        view->center_x = center_x + view->x;
        view->center_y = center_y + view->y;
        view->viewport.vp.vtrans[0] = view->center_x * 4;
        view->viewport.vp.vtrans[1] = view->center_y * 4;
        view->clip_left = view->center_x + view->left;
        view->clip_top = view->center_y + view->top;
        view->clip_right = view->center_x + view->right;
        view->clip_bottom = view->center_y + view->bottom;
        if (view->clip_left < left) {
            view->clip_left = left;
        }
        if (view->clip_top < top) {
            view->clip_top = top;
        }
        if (view->clip_right > right) {
            view->clip_right = right;
        }
        if (view->clip_bottom > bottom) {
            view->clip_bottom = bottom;
        }
        if (view->clip_right < view->clip_left) {
            view->clip_right = view->clip_left;
        }
        if (view->clip_bottom < view->clip_top) {
            view->clip_bottom = view->clip_top;
        }
    }
}

/*
 * @routine 8006F994 ViewSetPlace
 * WHAT IT DOES: Gives a view its place and its edges.
 * HOW: They count from the next picture on.
 * Entry: the view, its middle from its parent's, its left, top, right and
 *   bottom from its middle. Exit: nothing.
 */
void ViewSetPlace(View *view, s16 x, s16 y, s16 left, s16 top, s16 right, s16 bottom) {
    view->x = x;
    view->y = y;
    view->left = left;
    view->top = top;
    view->right = right;
    view->bottom = bottom;
}

/*
 * @routine 8006F9BC ViewSetScale
 * WHAT IT DOES: Makes what a view shows larger or smaller.
 * HOW: Sets the viewport's scale, in quarters of a dot from the middle; the
 *   height is kept for others to read.
 * Entry: the view, the width and the height, 1 for the whole screen's. Exit:
 *   nothing.
 */
void ViewSetScale(View *view, f32 width, f32 height) {
    view->viewport.vp.vscale[0] = width * 640.0f;
    view->viewport.vp.vscale[1] = height * 480.0f;
    view->height = height;
}

/*
 * @routine 8006FA0C ViewSetLens
 * WHAT IT DOES: Gives a view its lens.
 * HOW: Makes the perspective matrix with a scale of 1.
 * Entry: the view, the angle from top to bottom in degrees, the width by the
 *   height, the near and the far end of what is seen. Exit: nothing.
 */
void ViewSetLens(View *view, f32 fov, f32 aspect, f32 near, f32 far) {
    guPerspective(&view->projection, &view->persp_norm, fov, aspect, near, far, 1.0f);
}

/*
 * @routine 8006FA58 ViewEmpty
 * WHAT IT DOES: Empties a view's lists of what is to be drawn.
 * HOW: Strings its eight layers together, the first in front of the next,
 *   with nothing in them.
 * Entry: the view. Exit: nothing.
 */
void ViewEmpty(View *view) {
    s32 i;

    for (i = 7; i >= 0; i--) {
        view->layers[i].draw = NULL;
    }
    for (i = 1; i < 8; i++) {
        view->layers[i - 1].next = &view->layers[i];
    }
    view->layers[7].next = NULL;
}

/*
 * @routine 8006FAA4 ViewAdd
 * WHAT IT DOES: Makes a view and puts it in the lists.
 * HOW: In the list of all it goes right after its parent, in the order of
 *   drawing before the first of a higher priority. It starts with the
 *   screen's size, no turn of the camera, no light, a lens of 30 degrees,
 *   black fog far away and no fade; its place and edges are left to
 *   ViewSetPlace.
 * Entry: the view's record, its parent or NULL for the whole screen, its
 *   number, its priority, its kind (0 flat, 1 with depth). Exit: view_by_id
 *   has it.
 */
void ViewAdd(View *view, View *parent, u16 id, u8 priority, u8 kind) {
    View *before;
    View *next;

    view_by_id[id] = view;
    if (parent == NULL) {
        view->parent = &view_screen;
        view->prev = &view_screen;
        view->next = view_screen.next;
        if (view->next != NULL) {
            view->next->prev = view;
        }
        view_screen.next = view;
    } else {
        view->parent = parent;
        view->prev = parent;
        view->next = parent->next;
        if (view->next != NULL) {
            view->next->prev = view;
        }
        parent->next = view;
    }
    before = &view_screen;
    while (before->draw_next != NULL) {
        next = before->draw_next;
        if (next->priority > priority) {
            break;
        }
        before = next;
    }
    view->draw_prev = before;
    view->draw_next = before->draw_next;
    before->draw_next = view;
    if (view->draw_next != NULL) {
        view->draw_next->draw_prev = view;
    }
    view->priority = priority;
    view->id = id;
    view->kind = kind;
    view->clears = 0;
    view->group = 0;
    view->light_count = 0;
    view->viewport.vp.vscale[0] = SCREEN_WIDTH * 2;
    view->viewport.vp.vscale[1] = SCREEN_HEIGHT * 2;
    view->viewport.vp.vscale[2] = DEPTH_SCALE;
    view->viewport.vp.vscale[3] = 0;
    view->viewport.vp.vtrans[0] = SCREEN_WIDTH * 2;
    view->viewport.vp.vtrans[1] = SCREEN_HEIGHT * 2;
    view->viewport.vp.vtrans[2] = DEPTH_SCALE;
    view->viewport.vp.vtrans[3] = 0;
    view->camera = identity_matrix;
    guPerspective(&view->projection, &view->persp_norm, 30.0f, 4.0f / 3.0f, 20.0f, 2000.0f, 1.0f);
    view->fog_red = view->fog_green = view->fog_blue = 0;
    view->fog_alpha = 0xFF;
    view->fog_near = 990;
    view->fog_far = 998;
    view->fade_red = 0;
    view->fade_green = 0;
    view->fade_blue = 0;
    view->fade = 0;
    view->fade_steps = 0;
    view->height = 1.0f;
    ViewEmpty(view);
}

/*
 * @routine 8006FC68 ViewNothing
 * WHAT IT DOES: Does nothing. Nothing is known to reach it.
 * HOW: An empty body.
 * Entry: nothing. Exit: nothing.
 */
void ViewNothing(void) {
}

/*
 * @routine 8006FC70 ViewGroupSetLights
 * WHAT IT DOES: Lights all views of a group.
 * HOW: Each view gets its own copy, every colour twice as the graphics chip
 *   wants it; the light from everywhere goes behind the last lamp.
 * Entry: the group, how many lights shine from a side, those lights, the
 *   colour of the light from everywhere. Exit: nothing.
 */
void ViewGroupSetLights(u16 group, u16 count, LightSource *sources, u8 *ambient) {
    View *view;
    s32 i;

    for (view = view_screen.next; view != NULL; view = view->next) {
        if (view->group == group) {
            for (i = 0; i < count; i++) {
                view->lights[i].colour[0] = view->lights[i].colour_copy[0] = sources[i].colour[0];
                view->lights[i].colour[1] = view->lights[i].colour_copy[1] = sources[i].colour[1];
                view->lights[i].colour[2] = view->lights[i].colour_copy[2] = sources[i].colour[2];
                view->lights[i].direction[0] = sources[i].direction[0];
                view->lights[i].direction[1] = sources[i].direction[1];
                view->lights[i].direction[2] = sources[i].direction[2];
            }
            view->lights[i].colour[0] = view->lights[i].colour_copy[0] = ambient[0];
            view->lights[i].colour[1] = view->lights[i].colour_copy[1] = ambient[1];
            view->lights[i].colour[2] = view->lights[i].colour_copy[2] = ambient[2];
            view->light_count = count;
        }
    }
}

/*
 * @routine 8006FD3C ViewGroupSetCamera
 * WHAT IT DOES: Puts the camera of all views of a group somewhere.
 * HOW: Each view gets its own copy.
 * Entry: the group, the camera's turn and place. Exit: nothing.
 */
void ViewGroupSetCamera(u16 group, Xform *camera) {
    View *view;

    for (view = view_screen.next; view != NULL; view = view->next) {
        if (view->group == group) {
            view->camera = *camera;
        }
    }
}

/*
 * @routine 8006FDA0 ViewFade
 * WHAT IT DOES: Has a view fade into its fade colour or out of it.
 * HOW: With no steps the target is reached at once.
 * Entry: the view or NULL for the whole screen, how much of the colour in the
 *   end, in how many pictures. Exit: nothing.
 */
void ViewFade(View *view, u8 target, u8 steps) {
    if (view == NULL) {
        view = &view_screen;
    }
    view->fade_target = target;
    view->fade_steps = steps;
    if (steps == 0) {
        view->fade = target;
    }
}

/*
 * @routine 8006FDC8 ViewFadeById
 * WHAT IT DOES: Has the views with a number fade, as ViewFade does.
 * HOW: Looks at all views as they are drawn, the whole screen too.
 * Entry: the number, how much of the colour in the end, in how many pictures.
 *   Exit: nothing.
 */
void ViewFadeById(u16 id, u8 target, u8 steps) {
    View *view;

    for (view = &view_screen; view != NULL; view = view->draw_next) {
        if (view->id == id) {
            view->fade_target = target;
            view->fade_steps = steps;
            if (steps == 0) {
                view->fade = target;
            }
        }
    }
}

/*
 * @routine 8006FE10 ViewFadeLeft
 * WHAT IT DOES: How many pictures a view's fade still takes.
 * HOW: Reads the count, which PictureBuild lowers.
 * Entry: the view or NULL for the whole screen. Exit: the count, 0 when the
 *   fade is over.
 */
u8 ViewFadeLeft(View *view) {
    if (view == NULL) {
        view = &view_screen;
    }
    return view->fade_steps;
}

/*
 * @routine 8006FE28 ViewSetFadeColour
 * WHAT IT DOES: Sets the colour a view fades into.
 * HOW: How much of it is seen stays as it is.
 * Entry: the view or NULL for the whole screen, the colour. Exit: nothing.
 */
void ViewSetFadeColour(View *view, u8 red, u8 green, u8 blue) {
    if (view == NULL) {
        view = &view_screen;
    }
    view->fade_red = red;
    view->fade_green = green;
    view->fade_blue = blue;
}

/*
 * @routine 8006FE48 ViewGroupSetFog
 * WHAT IT DOES: Sets the fog of all views of a group.
 * HOW: Near and far are places in the depth from 0 to 1000.
 * Entry: the group, where the fog begins, where nothing else is seen any
 *   more, its colour. Exit: nothing.
 */
void ViewGroupSetFog(u16 group, s16 near, s16 far, u8 red, u8 green, u8 blue) {
    View *view;

    for (view = view_screen.next; view != NULL; view = view->next) {
        if (view->group == group) {
            view->fog_near = near;
            view->fog_far = far;
            view->fog_red = red;
            view->fog_green = green;
            view->fog_blue = blue;
        }
    }
}

/*
 * @routine 8006FE94 ViewClearColour
 * WHAT IT DOES: Has a view filled with a colour before it is drawn.
 * HOW: Only notes it; PictureBuild does it for every picture.
 * Entry: the view (nothing happens for NULL), the colour. Exit: nothing.
 */
void ViewClearColour(View *view, u8 red, u8 green, u8 blue) {
    if (view != NULL) {
        view->clears |= CLEAR_COLOUR;
        view->clear_red = red;
        view->clear_green = green;
        view->clear_blue = blue;
    }
}

/*
 * @routine 8006FEBC ViewKeepColour
 * WHAT IT DOES: Has a view no longer filled with a colour.
 * HOW: Takes back ViewClearColour.
 * Entry: the view, nothing happens for NULL. Exit: nothing.
 */
void ViewKeepColour(View *view) {
    if (view != NULL) {
        view->clears &= ~CLEAR_COLOUR;
    }
}

/*
 * @routine 8006FED8 ViewClearDepth
 * WHAT IT DOES: Has a view's depths forgotten before it is drawn.
 * HOW: Only notes it; PictureBuild does it for every picture.
 * Entry: the view. Exit: nothing.
 */
void ViewClearDepth(View *view) {
    view->clears |= CLEAR_DEPTH;
}

/*
 * @routine 8006FEE8 ViewKeepDepth
 * WHAT IT DOES: Has a view keep the depths of the views before it. Nothing is
 *   known to reach it.
 * HOW: Takes back ViewClearDepth.
 * Entry: the view. Exit: nothing.
 */
void ViewKeepDepth(View *view) {
    view->clears &= ~CLEAR_DEPTH;
}

/*
 * @routine 8006FEF8 ViewSetGroup
 * WHAT IT DOES: Puts a view in a group.
 * HOW: Views of a group get their lights, camera and fog together.
 * Entry: the view, the group. Exit: nothing.
 */
void ViewSetGroup(View *view, u16 group) {
    view->group = group;
}

/*
 * @routine 8006FF00 ViewRemove
 * WHAT IT DOES: Takes a view out of the lists.
 * HOW: Its children go to its parent, but a slip leaves out the last view of
 *   the list, which keeps a parent that is gone.
 * Entry: the view. Exit: view_by_id no longer has it.
 */
void ViewRemove(View *view) {
    View *other;

    view_by_id[view->id] = NULL;
    for (other = &view_screen; other->next != NULL; other = other->next) {
        if (other->parent == view) {
            other->parent = view->parent;
        }
    }
    if (view->next != NULL) {
        view->next->prev = view->prev;
    }
    view->prev->next = view->next;
    if (view->draw_next != NULL) {
        view->draw_next->draw_prev = view->draw_prev;
    }
    view->draw_prev->draw_next = view->draw_next;
}

/*
 * @routine 8006FF90 DrawAdd
 * WHAT IT DOES: Has something drawn in this picture: the call nearly
 *   everything that is seen goes through.
 * HOW: Puts a record of the routine and its argument first in the layer, so
 *   what is added last is drawn first. Nothing happens when there is no such
 *   view or no memory. The list is empty again after the picture.
 * Entry: the view's number, the layer from 0 to 7, the routine that adds to
 *   the display list, its argument, which must last until then. Exit:
 *   nothing.
 */
void DrawAdd(u16 id, u8 layer, void (*draw)(void *), void *arg) {
    View *view;
    DrawNode *node;

    view = view_by_id[id];
    if (view != NULL) {
        node = NodeAlloc(sizeof(DrawNode));
        if (node != NULL) {
            node->next = view->layers[layer].next;
            node->draw = draw;
            node->arg = arg;
            node->layer = layer;
            view->layers[layer].next = node;
        }
    }
}

/*
 * @routine 8007001C DrawAddToView
 * WHAT IT DOES: Has something drawn in a given view. Nothing is known to
 *   reach it.
 * HOW: As DrawAdd, without looking the view up.
 * Entry: the view, the layer, the routine, its argument. Exit: nothing.
 */
void DrawAddToView(View *view, u8 layer, void (*draw)(void *), void *arg) {
    DrawNode *node;

    node = NodeAlloc(sizeof(DrawNode));
    if (node != NULL) {
        node->next = view->layers[layer].next;
        node->draw = draw;
        node->arg = arg;
        node->layer = layer;
        view->layers[layer].next = node;
    }
}

/*
 * @routine 80070094 DrawAddToGroup
 * WHAT IT DOES: Has something drawn in all views of a group. Nothing is known
 *   to reach it.
 * HOW: As DrawAdd, with a record for each of the views, the whole
 *   screen too.
 * Entry: the group, the layer, the routine, its argument. Exit: nothing.
 */
void DrawAddToGroup(u16 group, u8 layer, void (*draw)(void *), void *arg) {
    View *view;
    DrawNode *node;

    for (view = &view_screen; view != NULL; view = view->draw_next) {
        if (view->group == group) {
            node = NodeAlloc(sizeof(DrawNode));
            if (node != NULL) {
                node->next = view->layers[layer].next;
                node->draw = draw;
                node->arg = arg;
                node->layer = layer;
                view->layers[layer].next = node;
            }
        }
    }
}

/*
 * @routine 80070140 PlaceTooFar
 * WHAT IT DOES: Whether something is too far from the camera to be drawn.
 * HOW: Looks along each axis by itself; the view is the one being drawn.
 * Entry: the place. Exit: 1 when it is too far, else 0.
 */
s32 PlaceTooFar(Vec3i *place) {
    if ((u32)(view_now->camera.t.x - place->x + FAR_AWAY) > 2 * FAR_AWAY ||
        (u32)(view_now->camera.t.y - place->y + FAR_AWAY) > 2 * FAR_AWAY) {
        return 1;
    }
    return (u32)(view_now->camera.t.z - place->z + FAR_AWAY) > 2 * FAR_AWAY;
}
