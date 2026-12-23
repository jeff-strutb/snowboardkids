/* Building a picture: the views' lists become one display list a tick, which goes to the
 * display with all it points at. The display draws between the last two, so the memory of
 * three is used by turns. */
#include "sbk2.h"
#include "menu.h"

#define FLAT 0
#define TURN_UP 3                /* from 3.13 to 16.16 */

extern Gfx draw_list_first[];               /* sets the drawing up, */
extern Gfx draw_list_start[];               /* and again for each view */
extern Gfx draw_list_fade[];               /* sets up for a rectangle of the primitive colour */
extern s32 draw_list_now;                 /* which of the pictures' memory is used */
extern View *view_by_id[];
extern s32 draw_count;                 /* how many things were drawn */

/* the last picture of the game, for the pause menu to stand on */
static struct {
    s32 list;                   /* which of the pictures' memory it is in */
    s32 length;                 /* its commands, without the lines over it */
    float seen[4];              /* the window's shape it was made for */
} picture_last;

Edges clip_edges;
Middle clip_middle;
s16 view_now_kind;

/*
 * @routine 8006DC40 PictureInit
 * WHAT IT DOES: Gets the drawing of pictures ready when the game starts.
 * HOW: Takes the memory for lists, nodes and matrices and makes the first view.
 * Entry: nothing. Exit: the globals of the display lists.
 */
void PictureInit(void) {
    DrawListMemoryTake();
    NodeMemoryTake();
    PictureMemoryTake();
    ViewReset();
    draw_list_now = 0;
    frame_made = 1;
    view_now = NULL;
}

/*
 * WHAT IT DOES: Has the views' fades go on.
 * HOW: What a whole step adds is worked out in its first tick and shared out over its ticks.
 * Entry: nothing. Exit: the views' fades.
 */
static void ViewsFade(void) {
    View *view;

    for (view = &view_screen; view != NULL; view = view->draw_next) {
        if (TickWhole()) {
            view->fade_step = 0;
            if (view->fade_steps != 0) {
                view->fade_step = (view->fade_target - view->fade) / view->fade_steps;
                view->fade_steps--;
            }
        }
        view->fade += TickPart(view->fade_step);
    }
}

/*
 * WHAT IT DOES: Lays a view's fade colour over its part of the window.
 * Entry: the view. Exit: nothing.
 */
static void ViewLayFade(const View *view) {
    if (view->fade != 0) {
        gSPDisplayList(draw_list_end++, draw_list_fade);
        gDPSetScissor(draw_list_end++, G_SC_NON_INTERLACE, view->clip_left, view->clip_top, view->clip_right, view->clip_bottom);
        gxSpriteOf(draw_list_end++, view, 0);
        gDPSetPrimColor(draw_list_end++, 0, 0, view->fade_red, view->fade_green, view->fade_blue, view->fade);
        gSPTextureRectangle(draw_list_end++, view->clip_left << 2, view->clip_top << 2, view->clip_right << 2,
                            view->clip_bottom << 2, 0, 0, 0, 0x400, 0x400);
    }
}

/*
 * WHAT IT DOES: Draws what is on a view's list.
 * HOW: Each thing is told apart by its record and its layer, for the pictures between two
 *   ticks; what lies in the nodes' own memory is nobody's.
 * Entry: the view. Exit: nothing.
 */
static void ViewDrawNodes(View *view) {
    DrawNode *node;

    for (node = view->layers; node != NULL; node = node->next) {
        if (node->draw != NULL) {
            if (DrawListFull()) {
                break;
            }
            draw_layer = node->layer;
            gxSpriteOf(draw_list_end++, DrawOwner(node->arg), (node->layer + 1) << 16);
            MenuRoomDraw(node->menu, 1);
            node->draw(node->arg);
            MenuRoomDraw(node->menu, 0);
            draw_count++;
        }
    }
}

/*
 * WHAT IT DOES: Sets up a view with depth: its lights, viewport, lens, camera and fog.
 * HOW: The world is first moved so that the camera is at 0, then turned as the camera sees
 *   it. The lens and the viewport are opened as far as the view reaches in the window. Its far end is where the
 *   console's was, for the fog and the depths count from it, but things fade from there on instead of
 *   being cut off.
 * Entry: the view. Exit: 0 when there is no memory; view_turn_matrix.
 */
static s32 ViewSetUpDepth(const View *view) {
    Vp *viewport;
    Mtx *lens;
    Mtx *turn;
    Mtx *place;
    Light *lights;
    s32 i;
    s32 j;

    viewport = PictureAlloc(sizeof(Vp));
    lens = PictureAlloc(4 * sizeof(Mtx));
    if (viewport == NULL || lens == NULL) {
        return 0;
    }
    if (view->light_count != 0) {
        lights = PictureAlloc((view->light_count + 1) * sizeof(Light));
        if (lights == NULL) {
            return 0;
        }
        for (i = 0; i <= view->light_count; i++) {
            lights[i] = view->lights[i];
            gSPLight(draw_list_end++, &lights[i], i + 1);
        }
        gSPNumLights(draw_list_end++, view->light_count);
    }
    turn = &lens[1];
    place = &lens[2];
    view_turn_matrix = &lens[3];
    *viewport = view->viewport;
    viewport->vp.vscale[0] = (s16)(s32)(view->viewport.vp.vscale[0] * view->wide + 0.5f);
    viewport->vp.vscale[1] = (s16)(s32)(view->viewport.vp.vscale[1] * view->tall + 0.5f);
    PerspectiveMake(lens, view->fov, view->aspect, view->near, view->far, view->wide / view->nearer,
                    view->tall / view->nearer);
    memset(turn, 0, 3 * sizeof(Mtx));
    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            turn->m[i][j] = view->camera.m[j][i] << TURN_UP;
            view_turn_matrix->m[i][j] = view->camera.m[i][j] << TURN_UP;
        }
        place->m[i][i] = MTX_ONE;
    }
    turn->m[3][3] = MTX_ONE;
    view_turn_matrix->m[3][3] = MTX_ONE;
    place->m[3][0] = -view->camera.t.x;
    place->m[3][1] = -view->camera.t.y;
    place->m[3][2] = -view->camera.t.z;
    place->m[3][3] = MTX_ONE;
    gSPViewport(draw_list_end++, viewport);
    gSPMatrixOf(draw_list_end++, lens, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_PROJECTION, view, VIEW_LENS);
    gSPMatrixOf(draw_list_end++, turn, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION, view, VIEW_TURN);
    gSPMatrixOf(draw_list_end++, place, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION, view, VIEW_PLACE);
    gSPFogPosition(draw_list_end++, view->fog_near, view->fog_far);
    gDPSetFogColor(draw_list_end++, view->fog_red, view->fog_green, view->fog_blue, view->fog_alpha);
    gxFarLimit(draw_list_end++, 0);
    gxFarFade(draw_list_end++, (s32)view->far, (s32)view->far * SEEN_FARTHER);
    return 1;
}

/*
 * WHAT IT DOES: Draws one view.
 * HOW: Sets its edges, clears what is to be cleared, sets it up for depth if it has any, has
 *   everything on its list drawn and lays its fade over it.
 * Entry: the view. Exit: clip_edges, clip_middle, view_now_kind, drawn_last.
 */
static void ViewDraw(View *view) {
    float edges[4];

    gxViewOf(draw_list_end++, view);
    gSPDisplayList(draw_list_end++, draw_list_start);
    gDPSetScissor(draw_list_end++, G_SC_NON_INTERLACE, view->clip_left, view->clip_top, view->clip_right, view->clip_bottom);
    if (view->clears & CLEAR_DEPTH) {
        gxClearDepth(draw_list_end++, view->clip_left, view->clip_top, view->clip_right, view->clip_bottom);
    }
    if (view->clears & CLEAR_COLOUR) {
        gxClearColour(draw_list_end++, view->clip_left, view->clip_top, view->clip_right, view->clip_bottom,
                      view->clear_red, view->clear_green, view->clear_blue);
    }
    edges[0] = clip_edges.left = view->clip_left;
    edges[1] = clip_edges.top = view->clip_top;
    edges[2] = clip_edges.right = view->clip_right;
    edges[3] = clip_edges.bottom = view->clip_bottom;
    clip_middle.x = view->center_x;
    clip_middle.y = view->center_y;
    view_now_kind = view->kind;
    drawn_last = -1;
    ScreenRunning(edges);
    if (view->kind == FLAT || ViewSetUpDepth(view)) {
        ViewDrawNodes(view);
    }
    ScreenRunning(NULL);
    ViewLayFade(view);
}

/*
 * WHAT IT DOES: Has the views asked what they have in sight (ViewLook).
 * Entry: nothing. Exit: nothing.
 */
static void ViewsLook(void) {
    View *view;

    for (view = view_screen.draw_next; view != NULL; view = view->draw_next) {
        if (view->look != NULL) {
            view_now = view;
            view->look(view->look_arg);
            view->look = NULL;
        }
    }
}

/*
 * WHAT IT DOES: Ends the picture's list with the lines over it, hands it to the display and goes on to the next memory.
 */
static void PictureEnd(void) {
    PadNotesDraw();
    gSPEndDisplayList(draw_list_end++);
    MachineFrameDraw(draw_list_memory[draw_list_now]);
    draw_list_now = (draw_list_now + 1) % PICTURES;
    frame_made = (frame_made + 1) & 0x0FFFFFFF;
    NodeMemoryEmpty();
}

/*
 * @routine 8006E054 PictureBuild
 * WHAT IT DOES: Builds the picture from the lists of all views and hands it to the display.
 * HOW: First the fades go on. Then the views are drawn by priority into one list. The whole
 *   screen's own list is drawn only when there is no other view, but its fade is laid over the
 *   last view. When the list is nearly full nothing more is drawn.
 * Entry: nothing. Exit: the lists are empty.
 */
void PictureBuild(void) {
    View *view;
    View *first;

    ViewsFade();
    PictureMemoryEmpty(draw_list_now);
    DrawListBegin(draw_list_now);
    ViewPlaceAll();
    gSPDisplayList(draw_list_end++, draw_list_first);
    ViewsLook();
    first = view_screen.draw_next;
    if (first == NULL) {
        first = &view_screen;
    }
    for (view = first; view != NULL; view = view->draw_next) {
        view_now = view;
        if (!DrawListFull() && !view->hidden && view->clip_left < view->clip_right && view->clip_top < view->clip_bottom) {
            ViewDraw(view);
        }
        ViewEmpty(view);
    }
    ViewEmpty(&view_screen);
    if (first != &view_screen) {
        ViewLayFade(&view_screen);
    }
    view_now = NULL;
    picture_last.list = draw_list_now;
    picture_last.length = draw_list_end - draw_list_memory[draw_list_now];
    MachinePictureShape(picture_last.seen);
    PictureEnd();
}

/*
 * WHAT IT DOES: Builds a picture while the pause menu holds the game: the game's last one again, and the menu over it.
 * HOW: Its commands are copied; what they point at stays as it is, for the game does not run and its memory is left out
 *   when the pictures take turns. When the window has another shape by now the old picture is made to fill it (gxShape).
 * Entry: nothing. Exit: the menu's list is empty.
 */
void PictureBuildPaused(void) {
    float seen[4];
    View *view;

    if (draw_list_now == picture_last.list) {
        draw_list_now = (draw_list_now + 1) % PICTURES;
    }
    PictureMemoryEmpty(draw_list_now);
    DrawListBegin(draw_list_now);
    ViewPlaceAll();
    MachinePictureShape(seen);
    if (memcmp(seen, picture_last.seen, sizeof(seen)) != 0) {
        union {
            f32 value;
            u32 bits;
        } across, down;

        across.value = picture_last.seen[2] - picture_last.seen[0];
        down.value = picture_last.seen[3] - picture_last.seen[1];
        gxShape(draw_list_end++, across.bits, down.bits);
    }
    memcpy(draw_list_end, draw_list_memory[picture_last.list], picture_last.length * sizeof(Gfx));
    draw_list_end += picture_last.length;
    gxShape(draw_list_end++, 0, 0);
    view = view_by_id[PAUSE_VIEW];
    if (view != NULL) {
        view_now = view;
        ViewDraw(view);
        ViewEmpty(view);
        view_now = NULL;
    }
    PictureEnd();
}
