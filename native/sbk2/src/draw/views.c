/* The views: the parts of the screen that are drawn by themselves, each with its
 * place, edges, camera, lights, fog, fade and lists of what is to be drawn. The
 * whole screen is the first of them and all the others lie in it. The game places
 * them on the console's screen; here they are given their part of a window of any
 * shape. */
#include <math.h>
#define SBK_RAW_NAMES
#include "sbk2.h"

#define NO_NUMBER 0xFFFF
#define FLAT 0
#define LARGER(a, b) ((a) > (b) ? (a) : (b))
#define VIEW_COUNT 17
#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define DEPTH_SCALE 511         /* of a viewport */
#define FAR_AWAY 0x0FEA0000     /* what was farther from the camera, along any axis, was not drawn */
#define BORDER 16               /* a view this near to the screen's edge reached it: a television hides the rest */

extern View *view_by_id[VIEW_COUNT];   /* the views by their ids */
extern s16 screen_shift_y;                 /* the screen's shift down */
extern s16 screen_shift_x;                 /* the screen's shift to the right */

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
    view_screen.number = NO_NUMBER;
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
    view_screen.fade_step = 0;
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

/* The window's edges in whole dots, begun ones with them. */
static Edges window_edges = { 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT };

#define NEAREST 1.45f       /* the most a view goes near */

/*
 * WHAT IT DOES: Gives a view what the window shows beyond the edges it reached on the
 *   console's screen.
 * HOW: An edge that lay at the screen's, or no farther from it than the border, goes to the
 *   window's, if the view was no small window in a menu: it must have come to the middle or
 *   the edge across. A view with depth looks through the middle of what it now covers, and
 *   its lens is opened as much as it became wider and higher, so that nothing in it changes
 *   its size. In a flat one the middle stays, for its things count from it; one that lies over
 *   a view with depth has that one's.
 * Entry: the view, placed on the console's screen. Exit: its place in the window.
 */
static void ViewReach(View *view) {
    f32 shape;
    s32 more_left;
    s32 more_top;
    s32 more_right;
    s32 more_bottom;
    s32 before;
    s32 after;
    s32 right;
    s32 bottom;

    more_left = more_top = more_right = more_bottom = 0;
#ifndef CONSOLE_VIEWS       /* (to compare the port with the original the views end where the console's did) */
    if (view->own_left < view->own_right && view->own_top < view->own_bottom) {
        if (view->own_left <= BORDER && view->own_right >= SCREEN_WIDTH / 2 - BORDER) {
            more_left = view->own_left - window_edges.left;
        }
        if (view->own_right >= SCREEN_WIDTH - 1 - BORDER && view->own_left <= SCREEN_WIDTH / 2 + BORDER) {
            more_right = window_edges.right - view->own_right;
        }
        if (view->own_top <= BORDER && view->own_bottom >= SCREEN_HEIGHT / 2 - BORDER) {
            more_top = view->own_top - window_edges.top;
        }
        if (view->own_bottom >= SCREEN_HEIGHT - 1 - BORDER && view->own_top <= SCREEN_HEIGHT / 2 + BORDER) {
            more_bottom = window_edges.bottom - view->own_bottom;
        }
    }
#endif
    view->clip_left = view->own_left - more_left;
    view->clip_top = view->own_top - more_top;
    view->clip_right = view->own_right + more_right;
    view->clip_bottom = view->own_bottom + more_bottom;
    view->center_x = view->own_center_x;
    view->center_y = view->own_center_y;
    view->wide = 1.0f;
    view->tall = 1.0f;
    view->nearer = 1.0f;
    view->viewport.vp.vtrans[0] = view->own_center_x * 4;
    view->viewport.vp.vtrans[1] = view->own_center_y * 4;
    if (view->kind == FLAT) {
        if (view->parent != NULL && view->parent->kind != FLAT && view->parent->own_center_x == view->own_center_x &&
            view->parent->own_center_y == view->own_center_y) {
            view->center_x = view->parent->center_x;
            view->center_y = view->parent->center_y;
        }
        return;
    }
    /* the screen's last column and row are the console's edge: its lens reached one dot farther */
    right = view->own_right;
    if (right == SCREEN_WIDTH - 1 && more_right > 0) {
        right++;
        more_right--;
    }
    bottom = view->own_bottom;
    if (bottom == SCREEN_HEIGHT - 1 && more_bottom > 0) {
        bottom++;
        more_bottom--;
    }
    view->center_x += (more_right - more_left) / 2;
    view->center_y += (more_bottom - more_top) / 2;
    view->viewport.vp.vtrans[0] += (more_right - more_left) * 2;
    view->viewport.vp.vtrans[1] += (more_bottom - more_top) * 2;
    before = LARGER(view->own_center_x - view->own_left, right - view->own_center_x);
    after = LARGER(view->center_x - view->clip_left, view->clip_right - view->center_x);
    if (after > before && before > 0) {
        view->wide = (f32)after / before;
    }
    before = LARGER(view->own_center_y - view->own_top, bottom - view->own_center_y);
    after = LARGER(view->center_y - view->clip_top, view->clip_bottom - view->center_y);
    if (after > before && before > 0) {
        view->tall = (f32)after / before;
    }
    if (view->goes_near) {      /* an upright phone would show a small rider under much sky */
        shape = (f32)(window_edges.bottom - window_edges.top) / (window_edges.right - window_edges.left);
        if (shape > 1.0f) {
            view->nearer = shape < NEAREST ? shape : NEAREST;
        }
    }
}

/*
 * @routine 8006F82C ViewPlaceAll
 * WHAT IT DOES: Works out where every view lies in the window.
 * HOW: Goes down the list, where a parent stands before its children. A
 *   view's middle is taken from its parent's, its edges from its own middle
 *   and cut to the parent's edges; edges that cross make an empty view. That is
 *   its place on the console's screen; ViewReach makes the window's of it.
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

    ScreenRunning(NULL);
    window_edges.left = floorf(ScreenLeft());
    window_edges.top = floorf(ScreenTop());
    window_edges.right = ceilf(ScreenRight());
    window_edges.bottom = ceilf(ScreenBottom());
    center_x = SCREEN_WIDTH / 2;
    center_y = SCREEN_HEIGHT / 2;
    left = 0;
    top = 0;
    right = SCREEN_WIDTH - 1;
    bottom = SCREEN_HEIGHT - 1;
    for (view = &view_screen; view != NULL; view = view->next) {
        if (view->parent != NULL) {
            center_x = view->parent->own_center_x;
            center_y = view->parent->own_center_y;
            left = view->parent->own_left;
            top = view->parent->own_top;
            right = view->parent->own_right;
            bottom = view->parent->own_bottom;
        }
        view->own_center_x = center_x + view->x;
        view->own_center_y = center_y + view->y;
        view->own_left = view->own_center_x + view->left;
        view->own_top = view->own_center_y + view->top;
        view->own_right = view->own_center_x + view->right;
        view->own_bottom = view->own_center_y + view->bottom;
        if (view->own_left < left) {
            view->own_left = left;
        }
        if (view->own_top < top) {
            view->own_top = top;
        }
        if (view->own_right > right) {
            view->own_right = right;
        }
        if (view->own_bottom > bottom) {
            view->own_bottom = bottom;
        }
        if (view->own_right < view->own_left) {
            view->own_right = view->own_left;
        }
        if (view->own_bottom < view->own_top) {
            view->own_bottom = view->own_top;
        }
        ViewReach(view);
    }
}

/*
 * WHAT IT DOES: Finds a view by its number, where it lies in the window now.
 * Entry: the number. Exit: the view, the whole screen for a number without one.
 */
static const View *ViewPlaced(u16 number) {
    if (view_now == NULL) {
        ViewPlaceAll();
    }
    return number < VIEW_COUNT && view_by_id[number] != NULL ? view_by_id[number] : &view_screen;
}

/*
 * WHAT IT DOES: Tells where a view's middle, from which its sprites count, lies on the console's screen.
 * Entry: the view's number. Exit: the two places.
 */
void ViewMiddle(u16 number, s32 *x, s32 *y) {
    const View *view;

    view = ViewPlaced(number);
    *x = view->center_x;
    *y = view->center_y;
}

/*
 * WHAT IT DOES: Places something at the left of a view in a window of any shape.
 * HOW: It comes as far from the view's real left edge as it stood from the edge on the
 *   console's screen. The three that follow do the same for the other edges.
 * Entry: the view's number (0xFFFF for the whole screen); the place on the console's
 *   screen, counted from the view's middle as sprites count. Exit: the place to draw it at.
 */
s32 ViewFromLeft(u16 number, s32 x) {
    const View *view;

    view = ViewPlaced(number);
    return x + (view->clip_left - view->center_x) - (view->own_left - view->own_center_x);
}

/*
 * WHAT IT DOES: ViewFromLeft for the right edge.
 */
s32 ViewFromRight(u16 number, s32 x) {
    const View *view;
    s32 edge;

    view = ViewPlaced(number);
    edge = view->own_right;
    if (edge == SCREEN_WIDTH - 1 && view->clip_right > edge) {
        edge++;     /* the console left the screen's last column out */
    }
    return x + (view->clip_right - view->center_x) - (edge - view->own_center_x);
}

/*
 * WHAT IT DOES: ViewFromLeft for the upper edge.
 */
s32 ViewFromTop(u16 number, s32 y) {
    const View *view;

    view = ViewPlaced(number);
    return y + (view->clip_top - view->center_y) - (view->own_top - view->own_center_y);
}

/*
 * WHAT IT DOES: ViewFromLeft for the lower edge.
 */
s32 ViewFromBottom(u16 number, s32 y) {
    const View *view;
    s32 edge;

    view = ViewPlaced(number);
    edge = view->own_bottom;
    if (edge == SCREEN_HEIGHT - 1 && view->clip_bottom > edge) {
        edge++;     /* and the last row */
    }
    return y + (view->clip_bottom - view->center_y) - (edge - view->own_center_y);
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
    view->viewport.vp.vscale[0] = (s16)(s32)(width * 640.0f);
    view->viewport.vp.vscale[1] = (s16)(s32)(height * 480.0f);
    view->height = height;
}

/*
 * @routine 8006FA0C ViewSetLens
 * WHAT IT DOES: Gives a view its lens.
 * HOW: Notes it; PictureBuild makes the matrix, for the window's shape goes into it. It does not go near
 *   in a high window: who wants that sets goes_near after this.
 * Entry: the view, the angle from top to bottom in degrees, the width by the
 *   height, the near and the far end of what is seen. Exit: nothing.
 */
void ViewSetLens(View *view, f32 fov, f32 aspect, f32 near, f32 far) {
    view->fov = fov;
    view->aspect = aspect;
    view->near = near;
    view->far = far;
    view->goes_near = 0;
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
void ViewAdd(View *view, View *parent, u16 number, u8 priority, u8 kind) {
    View *before;
    View *next;

    view_by_id[number] = view;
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
    view->number = number;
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
    ViewSetLens(view, 30.0f, 4.0f / 3.0f, 20.0f, 2000.0f);
    view->fog_red = view->fog_green = view->fog_blue = 0;
    view->fog_alpha = 0xFF;
    view->fog_near = 990;
    view->fog_far = 998;
    view->fade_red = 0;
    view->fade_green = 0;
    view->fade_blue = 0;
    view->fade = 0;
    view->fade_steps = 0;
    view->fade_step = 0;
    view->height = 1.0f;
    view->hidden = 0;
    view->look = NULL;
    ViewEmpty(view);
    DrawCut(view);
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
 * HOW: Each view gets its own copy, every colour twice as a light
 *   holds it; the light from everywhere goes behind the last lamp.
 * Entry: the group, how many lights shine from a side, those lights, the
 *   colour of the light from everywhere. Exit: nothing.
 */
void ViewGroupSetLights(u16 group, u16 count, const LightSource *sources, const u8 *ambient) {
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
 * HOW: Each view gets its own copy. Between two ticks the camera glides from the one place
 *   to the other; who has it jump says DrawCut for the view.
 * Entry: the group, the camera's turn and place. Exit: nothing.
 */
void ViewGroupSetCamera(u16 group, const Xform *camera) {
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
 *   end, in how many steps. Exit: nothing.
 */
void ViewFade(View *view, u8 target, u8 steps) {
    if (view == NULL) {
        view = &view_screen;
    }
    view->fade_target = target;
    view->fade_steps = steps;
    view->fade_step = 0;
    if (steps == 0) {
        view->fade = target;
    }
}

/*
 * @routine 8006FDC8 ViewFadeById
 * WHAT IT DOES: Has the views with a number fade, as ViewFade does.
 * HOW: Looks at all views as they are drawn, the whole screen too.
 * Entry: the number, how much of the colour in the end, in how many steps.
 *   Exit: nothing.
 */
void ViewFadeById(u16 number, u8 target, u8 steps) {
    View *view;

    for (view = &view_screen; view != NULL; view = view->draw_next) {
        if (view->number == number) {
            view->fade_target = target;
            view->fade_steps = steps;
            view->fade_step = 0;
            if (steps == 0) {
                view->fade = target;
            }
        }
    }
}

/*
 * @routine 8006FE10 ViewFadeLeft
 * WHAT IT DOES: How many steps a view's fade still takes.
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

    view_by_id[view->number] = NULL;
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
void DrawAdd(u16 number, u8 layer, void (*draw)(void *), void *arg) {
    View *view;
    DrawNode *node;

    view = view_by_id[number];
    if (view != NULL && !view->hidden) {
        node = NodeAlloc(sizeof(DrawNode));
        if (node != NULL) {
            node->next = view->layers[layer].next;
            node->draw = draw;
            node->arg = arg;
            node->layer = layer;
            node->menu = MenuRoomNow();
            view->layers[layer].next = node;
        }
    }
}

/*
 * WHAT IT DOES: Has something asked of a view in this tick that the game itself goes by: what is in sight there.
 * HOW: The routine is called before the views are drawn, with view_now set, also for a view that is hidden. One a tick
 *   for each view.
 * Entry: the view's number, the routine, its argument. Exit: nothing.
 */
void ViewLook(u16 number, void (*look)(void *), void *arg) {
    View *view;

    view = view_by_id[number];
    if (view != NULL) {
        view->look = look;
        view->look_arg = arg;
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
        node->menu = MenuRoomNow();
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
                node->menu = MenuRoomNow();
                view->layers[layer].next = node;
            }
        }
    }
}

/*
 * WHAT IT DOES: How far something is from the camera, along the axis on which it is farthest.
 * Entry: the place. Exit: the distance.
 */
static s64 PlaceAway(const Vec3i *place) {
    s64 x;
    s64 y;
    s64 z;

    x = (s64)view_now->camera.t.x - place->x;
    y = (s64)view_now->camera.t.y - place->y;
    z = (s64)view_now->camera.t.z - place->z;
    x = x < 0 ? -x : x;
    y = y < 0 ? -y : y;
    z = z < 0 ? -z : z;
    return LARGER(x, LARGER(y, z));
}

/*
 * @routine 80070140 PlaceTooFar
 * WHAT IT DOES: Whether something is too far from the camera to be drawn.
 * HOW: Looks along each axis by itself; the view is the one being drawn. Things are seen
 *   four times as far as the console showed them, and fade on the way. What the game itself goes
 *   by must ask PlaceWasTooFar.
 * Entry: the place. Exit: 1 when it is too far, else 0.
 */
s32 PlaceTooFar(const Vec3i *place) {
    return PlaceAway(place) > (s64)FAR_AWAY * SEEN_FARTHER;
}

/*
 * WHAT IT DOES: Whether something was too far from the camera for the console to draw it.
 * Entry: the place. Exit: 1 when it was, else 0.
 */
s32 PlaceWasTooFar(const Vec3i *place) {
    return PlaceAway(place) > FAR_AWAY;
}
