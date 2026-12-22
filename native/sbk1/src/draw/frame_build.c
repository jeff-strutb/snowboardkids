/* Building the frame that is drawn. The game's objects hang what they want
 * drawn on lists; here the lists are turned into one display list, view by
 * view, and drawn. There are two frames, built in turn. */
#include "sbk.h"
#include "frame.h"

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define SCENE_LISTS 8
#define MODEL_LIST 5      /* the scene's list that needs the view's own model matrix */
#define FOG_FAR 1000
#define ONE_TO_ONE (1 << 10)
#define BLACK GPACK_RGBA5551(0, 0, 0, 1)

extern u8 view_number;                   /* the view being drawn */
extern u8 first_view_of_frame;                   /* 1 up to the end of a drawn view */
extern s16 frames_built;                  /* frames built, one in each tick that is drawn */
extern u8 fog_red;                   /* the fog's colour */
extern u8 fog_green;
extern u8 fog_blue;
extern s16 fog_start;                  /* where the fog begins, of FOG_FAR */
extern s32 first_frame;                  /* 1 until the first frame is built */
extern u8 screen_fades_white;                   /* 1: the screen fades to white, 0: to black */
extern s16 screen_dark;                  /* how far it has faded, 0 to 255 */
extern Vp screen_viewport;                   /* the whole screen */
extern Gfx scene_dl[];                /* set up for a scene */
extern Gfx background_dl[];                /* for a far background */
extern Gfx flat_dl[];                /* for flat pictures */
extern Gfx fade_dl[];                /* for a fade */

FrameWork *frame_work;
static FrameWork frames[2];
static u8 frame_number;                         /* which of the two is built next */

/*
 * WHAT IT DOES: Makes the whole screen what is drawn on: all of it but its rim.
 */
static void WholeScreen(void) {
    view_width = 288;
    view_height = 208;
    view_middle_x = SCREEN_WIDTH / 2;
    view_middle_y = SCREEN_HEIGHT / 2;
}

/* what a frame's list is made of between the notes, for its marks */
enum { PART_START = 0x100, PART_VIEW, PART_FAR, PART_NEAR, PART_MODEL, PART_FRONT, PART_FADE, PART_LAST, PART_END };

/*
 * WHAT IT DOES: Marks a part of the frame's list that is no note's.
 * Entry: which, PART_*. Exit: nothing.
 */
static void PartMark(s32 part) {
    gxMark(gfx_next++, part << 4 | view_number, NULL);
}

/*
 * WHAT IT DOES: Tells the drawer that what comes next is for the whole screen.
 */
static void WholeScreenSpace(void) {
    gxSpace(gfx_next++, GX_SPACE_SCREEN, 0, 16, 16, 304, 224);
}

/*
 * WHAT IT DOES: Tells the drawer which part of the screen a view has.
 * HOW: Most have the screen, or a share of it when it is split, and fill as much of a
 *   window of another shape. The ones the boards turn in are windows in a menu, which
 *   stays in the middle: 144, 132 or 68 wide on the right. The lessons' is one too, and
 *   opens to the screen in some frames: its viewport grows from 140 lines to 240. The
 *   ending's is a strip over the names, 80 lines high.
 * Entry: the view. Exit: nothing.
 */
static void ViewSpace(const View *v) {
    s32 width = v->right - v->left;
    s32 lines = v->viewport.vp.vscale[1] / 2;
    s32 kind = GX_SPACE_VIEW;
    s32 open = 0;

    if ((width == 144 && v->left == 160) || width == 132 || width == 68 || (width == 288 && v->bottom - v->top == 80)) {
        kind = GX_SPACE_INSET;
    } else if (width >= 264 && width < 288 && v->viewport.vp.vscale[0] == 640) {
        kind = GX_SPACE_OPENING;
        open = (lines - 140) * 255 / 100;
    }
    gxSpace(gfx_next++, kind, open, v->left, v->top, v->right, v->bottom);
}

/*
 * WHAT IT DOES: Lays a colour over what is drawn on.
 * Entry: the colour, how thick it lies, 0 to 255. Exit: nothing.
 */
static void FadeWrite(u8 level, s16 thick) {
    gxPlace(gfx_next++, GX_PLACE_OVER);
    gSPDisplayList(gfx_next++, fade_dl);
    gDPSetPrimColor(gfx_next++, 0, 0, level, level, level, thick);
    gSPTextureRectangle(gfx_next++, (view_middle_x - view_width / 2) << 2, (view_middle_y - view_height / 2) << 2, (view_middle_x + view_width / 2) << 2, (view_middle_y + view_height / 2) << 2, 0, 0, 0, ONE_TO_ONE, ONE_TO_ONE);
}

/*
 * WHAT IT DOES: Writes what a view is seen with: its perspective, its viewport and the
 *   camera's turn and place.
 * Entry: the perspective. Exit: nothing.
 */
static void LookWrite(const Mtx *view) {
    gSPMatrix(gfx_next++, view, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_PROJECTION);
    gSPViewport(gfx_next++, &frame_work->viewport[view_number]);
    gSPMatrix(gfx_next++, &frame_work->turn[view_number], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION);
    gSPMatrix(gfx_next++, &frame_work->place[view_number], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION);
}

/*
 * @routine 80099D10 FrameWriteScene
 * WHAT IT DOES: Writes the frame's display list: the whole screen's
 *   background, each visible view, what lies over everything and the fade.
 * HOW: A view's viewport and matrices are first copied into the frame, where the
 *   list points at them. The view's edges are the
 *   scissor, then come in turn the pictures behind it, the far background with
 *   its deeper perspective, the eight lists of the scene, pictures and text
 *   over it, and a black rectangle when it fades. The camera's turn and place
 *   go in as two projection matrices, so that models need only their own.
 * Entry: nothing. Exit: nothing; the display list is written on at gfx_next,
 *   view_width to view_middle_y end as the whole screen's.
 */
void FrameWriteScene(void) {
    const View *v;
    s32 i;
    s32 any;

    frames_built++;
    WholeScreen();
    gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    gSPViewport(gfx_next++, &screen_viewport);
    if (back_draw_list != NULL) {
        gSPDisplayList(gfx_next++, flat_dl);
        DrawQueueRun(&back_draw_list);
    }
    PartMark(PART_START);
    FogWrite();
    first_view_of_frame = 1;
    for (view_number = 0; view_number < VIEWS; view_number++) {
        v = &views[view_number];
        if (v->visible) {
            frame_work->viewport[view_number] = v->viewport;
            frame_work->near_view[view_number] = v->near_view;
            frame_work->far_view[view_number] = v->far_view;
            view_width = v->right - v->left;
            view_height = v->bottom - v->top;
            view_middle_x = v->left + view_width / 2;
            view_middle_y = v->top + view_height / 2;
            frame_work->model[view_number] = cameras[view_number].facing;
            frame_work->model[view_number].m[3][0] = 0;
            frame_work->model[view_number].m[3][1] = 0;
            frame_work->model[view_number].m[3][2] = 0;
            frame_work->model[view_number].m[3][3] = MTX_ONE;
            billboard_mtx = &frame_work->model[view_number];
            PartMark(PART_VIEW);
            ViewSpace(v);
            gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, v->left, v->top, v->right, v->bottom);
            if (v->clear_depth) {
                gxClearDepth(gfx_next++, v->left, v->top, v->right, v->bottom);
            }
            if (v->clear_colour) {
                gxClearColour(gfx_next++, v->left, v->top, v->right, v->bottom, GPACK_RGBA5551(v->red, v->green, v->blue, 1));
            }
            if (view_back_draw_list != NULL) {
                gSPDisplayList(gfx_next++, flat_dl);
                DrawQueueRun(&view_back_draw_list);
            }
            MatrixSetTurn(&frame_work->turn[view_number], &cameras[view_number].look);
            MatrixSetPlaceFromXform(&cameras[view_number].look, &frame_work->place[view_number]);
            if (background_draw_list != NULL) {
                PartMark(PART_FAR);
                LookWrite(&frame_work->far_view[view_number]);
                gSPDisplayList(gfx_next++, background_dl);
                DrawQueueRun(&background_draw_list);
            }
            any = 0;
            for (i = 0; i < SCENE_LISTS; i++) {
                if (scene_draw_lists[i] != NULL) {
                    any = 1;
                }
            }
            if (any) {
                PartMark(PART_NEAR);
                LookWrite(&frame_work->near_view[view_number]);
                gSPDisplayList(gfx_next++, scene_dl);
                for (i = 0; i < SCENE_LISTS; i++) {
                    if (scene_draw_lists[i] != NULL) {
                        if (i == MODEL_LIST) {
                            PartMark(PART_MODEL);
                            gSPMatrix(gfx_next++, &frame_work->model[view_number], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                        }
                        DrawQueueRun(&scene_draw_lists[i]);
                    }
                }
            }
            if (view_text_list != NULL || view_front_draw_list != NULL) {
                PartMark(PART_FRONT);
                gSPDisplayList(gfx_next++, flat_dl);
                if (view_front_draw_list != NULL) {
                    DrawQueueRun(&view_front_draw_list);
                }
                if (view_text_list != NULL) {
                    SmallLettersBegin();
                    DrawQueueRun(&view_text_list);
                }
            }
            if (v->fade != 0) {
                PartMark(PART_FADE);
                FadeWrite(0, v->fade);
            }
            first_view_of_frame = 0;
        }
    }
    WholeScreen();
    PartMark(PART_LAST);
    WholeScreenSpace();
    if (front_text_list != NULL || front_draw_list != NULL) {
        gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
        gSPDisplayList(gfx_next++, flat_dl);
        if (front_draw_list != NULL) {
            DrawQueueRun(&front_draw_list);
        }
        if (front_text_list != NULL) {
            SmallLettersBegin();
            DrawQueueRun(&front_text_list);
        }
    }
    gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    if (screen_dark != 0) {
        PartMark(PART_END);
        FadeWrite(screen_fades_white ? 0xFF : 0, screen_dark);
    }
}

/*
 * @routine 8009B0E8 DrawListsEmpty
 * WHAT IT DOES: Empties every drawing list, before the tasks of a frame hang
 *   theirs up.
 * HOW: Only the heads are cleared.
 * Entry: nothing. Exit: nothing.
 */
void DrawListsEmpty(void) {
    s32 i;

    front_text_list = NULL;
    view_text_list = NULL;
    for (i = 0; i < SCENE_LISTS; i++) scene_draw_lists[i] = NULL;
    background_draw_list = NULL;
    back_draw_list = NULL;
    view_back_draw_list = NULL;
    view_front_draw_list = NULL;
    front_draw_list = NULL;
}

/*
 * @routine 8009B14C FrameSetUp
 * WHAT IT DOES: Sets both frames up, once.
 * HOW: Each gets matrices that change nothing, of which the views later write
 *   only the parts they need.
 * Entry: nothing. Exit: nothing.
 */
void FrameSetUp(void) {
    s32 i;

    for (i = 0; i < VIEWS; i++) {
        frames[0].turn[i] = mtx_identity;
        frames[0].place[i] = mtx_identity;
        frames[1].turn[i] = mtx_identity;
        frames[1].place[i] = mtx_identity;
    }
    screen_fades_white = 0;
}

/*
 * @routine 8009B58C FogSetThin
 * WHAT IT DOES: Sets the fog's colour, and the fog thin: only what is farthest
 *   takes it.
 * HOW: It begins at 996 of 1000.
 * Entry: red, green, blue. Exit: nothing.
 */
void FogSetThin(u8 red, u8 green, u8 blue) {
    fog_red = red;
    fog_green = green;
    fog_blue = blue;
    fog_start = 996;
}

/*
 * @routine 8009B5C0 FogSetThick
 * WHAT IT DOES: Sets the fog's colour, and the fog thick.
 * HOW: It begins at 950 of 1000.
 * Entry: red, green, blue. Exit: nothing.
 */
void FogSetThick(u8 red, u8 green, u8 blue) {
    fog_red = red;
    fog_green = green;
    fog_blue = blue;
    fog_start = 950;
}

/*
 * @routine 8009B5F4 FogWrite
 * WHAT IT DOES: Writes the fog's place and colour into the display list.
 * HOW: Two commands.
 * Entry: nothing. Exit: nothing.
 */
void FogWrite(void) {
    gSPFogPosition(gfx_next++, fog_start, FOG_FAR);
    gDPSetFogColor(gfx_next++, fog_red, fog_green, fog_blue, 0xFF);
}

/*
 * @routine 8009B704 FrameBuild
 * WHAT IT DOES: Builds a frame and has it drawn.
 * HOW: It starts with a black screen and the depth at its farthest. The first
 *   frame ever puts the colours the drawer keeps to zero; from then on they stay
 *   from one frame to the next.
 *   The two frames take turns, so that what the last list pointed at is still
 *   there in this one.
 * Entry: nothing. Exit: nothing; the frame was drawn.
 */
void FrameBuild(void) {
    MatrixHeapBegin(frame_number);
    frame_work = &frames[frame_number];
    frame_number ^= 1;
    gfx_next = frame_work->list;
    WholeScreenSpace();
    gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    gSPClearGeometryMode(gfx_next++, G_ZBUFFER | G_SHADE | G_SHADING_SMOOTH | G_CULL_BOTH | G_FOG | G_LIGHTING);
    gxClearDepth(gfx_next++, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    gxClearColour(gfx_next++, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT, BLACK);
    if (first_frame) {
        first_frame = 0;
        gDPSetEnvColor(gfx_next++, 0, 0, 0, 0);
        gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, 0);
        gDPSetBlendColor(gfx_next++, 0, 0, 0, 0);
        gDPSetFogColor(gfx_next++, 0, 0, 0, 0);
        gDPSetPrimDepth(gfx_next++, 0, 0);
    }
    gDPSetAlphaCompare(gfx_next++, 0);
    FrameWriteScene();
    ControlsPageWrite();
    gSPEndDisplayList(gfx_next++);
    MachineFrameDraw(frame_work->list);
}
