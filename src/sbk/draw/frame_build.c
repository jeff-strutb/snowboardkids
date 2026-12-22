/* Building the frame that is drawn. The game's objects hang what they want
 * drawn on lists; here the lists are turned into one display list, view by
 * view, and handed to the scheduler. There are two frames, built in turn, and
 * three framebuffers: while one is drawn the next is already cleared. */
#include "sbk.h"

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define VIEWS 4
#define SCENE_LISTS 8
#define MODEL_LIST 5      /* the scene's list that needs the view's own model matrix */
#define FRAMEBUFFERS 3
#define FOG_FAR 1000
#define FIFO_SIZE 0x8000
#define TASK_GRAPHICS 1
#define PROGRAM_DATA_SIZE 0x800
#define NEEDS_SWAP 0x40   /* the scheduler shows the frame when it is done */
#define FRAME_DUE 3       /* retraces from the game's last one until it may be shown */

#define G_MDSFT_COMBKEY 8
#define G_SETKEYGB 0xea
#define G_SETKEYR 0xeb
#define G_SETCONVERT 0xec
#define G_ZBUFFER 0x1
#define G_SHADE 0x4
#define G_SHADING_SMOOTH 0x200
#define G_CULL_BOTH 0x3000
#define G_FOG 0x10000
#define G_LIGHTING 0x20000
#define gDPSetCombineKey(pkt, type) gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_COMBKEY, 1, type)
/* the next three only ever as all zeroes */
#define gDPClearConvert(pkt) gDPSetColor(pkt, G_SETCONVERT, 0)
#define gDPClearKeyR(pkt) gDPSetColor(pkt, G_SETKEYR, 0)
#define gDPClearKeyGB(pkt) gDPSetColor(pkt, G_SETKEYGB, 0)

#define PHYSICAL(address) ((u32)((u8 *)(address) - 0x80000000))
#define BLACK (GPACK_RGBA5551(0, 0, 0, 1) << 16 | GPACK_RGBA5551(0, 0, 0, 1))
#define FARTHEST (GPACK_ZDZ(G_MAXFBZ, 0) << 16 | GPACK_ZDZ(G_MAXFBZ, 0))

/* A list of things to draw. The head has the shape of an entry, and only its
 * next is used. */
typedef struct DrawEntry {
    struct DrawEntry *next;
    void (*draw)(void *arg);
    void *arg;
} DrawEntry; /* 0xC */

/* A view of the split screen. */
typedef struct View {
    /* 0x00 */ s8 active;
    /* 0x01 */ u8 visible;
    /* 0x02 */ u8 clear_depth;
    /* 0x03 */ u8 clear_colour; /* with the colour that follows */
    /* 0x04 */ u8 red;
    /* 0x05 */ u8 green;
    /* 0x06 */ u8 blue;
    /* 0x07 */ u8 pad07;
    /* 0x08 */ s16 fade;        /* how black it is, 0 to 255 */
    /* 0x0A */ s16 pad0A[3];
    /* 0x10 */ Vp viewport;
    /* 0x20 */ u16 near_norm;
    /* 0x22 */ u16 far_norm;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ Mtx near_view;
    /* 0x68 */ Mtx far_view;
    /* 0xA8 */ s16 left;
    /* 0xAA */ s16 top;
    /* 0xAC */ s16 right;
    /* 0xAE */ s16 bottom;
} View; /* 0xB0 */

/* What each view is seen from. */
typedef struct Camera {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ Xform look; /* the turn and the place of the world before it */
    /* 0x50 */ Mtx model;
    /* 0x90 */ u8 pad90[0x20];
} Camera; /* 0xB0 */

/* What a frame's display list needs beside it, one of each for every view. */
typedef struct FrameWork {
    /* 0x000 */ u8 pad000[0x78];
    /* 0x078 */ Vp viewport[VIEWS];
    /* 0x0B8 */ Mtx near_view[VIEWS];
    /* 0x1B8 */ Mtx far_view[VIEWS];
    /* 0x2B8 */ Mtx turn[VIEWS];
    /* 0x3B8 */ Mtx place[VIEWS];
    /* 0x4B8 */ Mtx model[VIEWS];
    /* 0x5B8 */ Gfx list[0x3000];
} FrameWork; /* 0x185B8 */

/* What the scheduler is given to run. */
typedef struct ScheduledTask {
    /* 0x00 */ struct ScheduledTask *next;
    /* 0x04 */ s32 state;
    /* 0x08 */ u32 flags;
    /* 0x0C */ void *framebuffer;
    /* 0x10 */ OSTask list;
    /* 0x50 */ OSMesgQueue *queue; /* told when it is done */
    /* 0x54 */ OSMesg message;
    /* 0x58 */ s16 due;            /* not to be shown before this retrace */
} ScheduledTask; /* 0x60 */

typedef struct FrameMessage {
    /* 0x00 */ s16 type; /* 5 and 6 */
    /* 0x02 */ u8 busy;
} FrameMessage; /* 4 */

typedef struct Frame {
    /* 0x00 */ ScheduledTask task;
    /* 0x60 */ void *framebuffer;
    /* 0x64 */ FrameMessage message;
    /* 0x68 */ FrameWork work;
} Frame; /* 0x18620 */

/* The task that clears the depth and the next framebuffer. */
typedef struct ClearTask {
    /* 0x00 */ ScheduledTask task;
    /* 0x60 */ Gfx list[0x100];
} ClearTask; /* 0x860 */

typedef struct Scheduler {
    u8 data[0x778];
} Scheduler;

extern Gfx *gfx_next;                 /* the end of the display list */
extern u8 framebuffer_number;                   /* the framebuffer being built for */
extern DrawEntry back_draw_list;            /* on the whole screen, before the views */
extern DrawEntry view_back_draw_list;            /* in a view, before its scene */
extern DrawEntry front_text_list;            /* on the whole screen, text over all */
extern DrawEntry front_draw_list;            /* on the whole screen, over the views */
extern DrawEntry view_front_draw_list;            /* in a view, over its scene */
extern DrawEntry view_text_list;            /* in a view, text over its scene */
extern DrawEntry scene_draw_lists[SCENE_LISTS]; /* a view's scene */
extern DrawEntry background_draw_list;            /* a view's far background */
extern FrameWork *frame_work;           /* the work of the frame being built */
extern Frame frames[2];
extern ClearTask clear_tasks[2];
extern u8 view_number;                   /* the view being drawn */
extern u8 first_view_of_frame;                   /* 1 up to the end of a drawn view */
extern s16 view_width;                  /* what is being drawn on: its width */
extern s16 view_height;                  /* its height */
extern s16 view_middle_x;                  /* its middle */
extern s16 view_middle_y;
extern s16 frames_built;                  /* frames built */
extern Mtx *billboard_mtx;                 /* the view's model matrix */
extern u8 fog_red;                   /* the fog's colour */
extern u8 fog_green;
extern u8 fog_blue;
extern s16 fog_start;                  /* where the fog begins, of FOG_FAR */
extern s32 first_frame;                  /* 1 until the first frame is built */
extern Mtx mtx_identity;                  /* no change */
extern u8 screen_fades_white;                   /* 1: the screen fades to white, 0: to black */
extern s16 screen_dark;                  /* how far it has faded, 0 to 255 */
extern Vp screen_viewport;                   /* the whole screen */
extern Gfx scene_dl[];                /* set up for a scene */
extern Gfx background_dl[];                /* for a far background */
extern Gfx flat_dl[];                /* for flat pictures */
extern Gfx fade_dl[];                /* for a fade */
extern View views[VIEWS];
extern Camera cameras[VIEWS];
extern OSMesgQueue frame_done_queue;          /* the game is told here when a frame is done */
extern Scheduler main_scheduler;
extern u16 game_retrace_count;                  /* the retrace counter at the game's last retrace */
extern u64 rsp_boot_code[];                /* the graphics processor's boot code */
extern u64 rsp_boot_code_end[];                /* its end */
extern u64 rsp_picture_program[];                /* its program */
extern u64 rsp_picture_data[];                /* the program's data */
extern u64 rsp_fifo[FIFO_SIZE / 8];   /* commands on their way to the rasteriser */
extern u64 rsp_yield_data[0xC00 / 8];       /* where a stopped task is kept */
extern u64 rsp_stack[0x400 / 8];       /* the program's stack */
extern u16 depth_buffer[SCREEN_HEIGHT][SCREEN_WIDTH]; /* the depth */
extern u16 framebuffers[FRAMEBUFFERS][SCREEN_HEIGHT][SCREEN_WIDTH];

void osViSetSpecialFeatures(u32 features);

void SmallLettersBegin(void);
void DrawQueueRun(DrawEntry *list);
void MatrixHeapBegin(s32 number);
void FogWrite(void);
OSMesgQueue *SchedulerPictureQueue(Scheduler *scheduler);

/*
 * @routine 80099D10 FrameWriteScene
 * WHAT IT DOES: Writes the frame's display list: the whole screen's
 *   background, each visible view, what lies over everything and the fade.
 * HOW: A view's viewport and matrices are first copied into the frame, since
 *   the game goes on changing its own. The view's edges are cleared to the
 *   scissor, then come in turn the pictures behind it, the far background with
 *   its deeper perspective, the eight lists of the scene, pictures and text
 *   over it, and a black rectangle when it fades. The camera's turn and place
 *   go in as two projection matrices, so that models need only their own.
 * Entry: number, the frame that is built. Exit: nothing; the display list is
 *   written on at gfx_next, view_width to view_middle_y end as the whole
 *   screen's.
 */
void FrameWriteScene(u8 number) {
    s32 i;
    s32 any;

    frames_built++;
    view_width = 288;
    view_height = 208;
    view_middle_x = SCREEN_WIDTH / 2;
    view_middle_y = SCREEN_HEIGHT / 2;
    gDPPipeSync(gfx_next++);
    gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    gSPViewport(gfx_next++, &screen_viewport);
    if (back_draw_list.next != NULL) {
        gSPDisplayList(gfx_next++, flat_dl);
        DrawQueueRun(&back_draw_list);
    }
    FogWrite();
    first_view_of_frame = 1;
    for (view_number = 0; view_number < VIEWS; view_number++) {
        if (views[view_number].visible) {
            frame_work->viewport[view_number] = views[view_number].viewport;
            frame_work->near_view[view_number] = views[view_number].near_view;
            frame_work->far_view[view_number] = views[view_number].far_view;
            view_width = views[view_number].right - views[view_number].left;
            view_height = views[view_number].bottom - views[view_number].top;
            view_middle_x = views[view_number].left + view_width / 2;
            view_middle_y = views[view_number].top + view_height / 2;
            frame_work->model[view_number] = cameras[view_number].model;
            frame_work->model[view_number].m[6] = 0;
            frame_work->model[view_number].m[7] = 1;
            frame_work->model[view_number].m[14] = 0;
            frame_work->model[view_number].m[15] = 0;
            billboard_mtx = &frame_work->model[view_number];
            gDPPipeSync(gfx_next++);
            any = 0;
            gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, views[view_number].left, views[view_number].top, views[view_number].right, views[view_number].bottom);
            if (views[view_number].clear_depth) {
                gDPPipeSync(gfx_next++);
                gDPSetCycleType(gfx_next++, G_CYC_FILL);
                gDPSetRenderMode(gfx_next++, 0, 0);
                gDPSetColorImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, depth_buffer);
                gDPSetFillColor(gfx_next++, FARTHEST);
                gDPFillRectangle(gfx_next++, views[view_number].left, views[view_number].top, views[view_number].right - 1, views[view_number].bottom - 1);
                gDPPipeSync(gfx_next++);
                gDPSetColorImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, frames[number].framebuffer);
            }
            if (views[view_number].clear_colour) {
                gDPPipeSync(gfx_next++);
                gDPSetCycleType(gfx_next++, G_CYC_FILL);
                gDPSetRenderMode(gfx_next++, 0, 0);
                gDPSetColorImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, frames[number].framebuffer);
                gDPSetFillColor(gfx_next++, GPACK_RGBA5551(views[view_number].red, views[view_number].green, views[view_number].blue, 1) << 16 | GPACK_RGBA5551(views[view_number].red, views[view_number].green, views[view_number].blue, 1));
                gDPFillRectangle(gfx_next++, views[view_number].left, views[view_number].top, views[view_number].right - 1, views[view_number].bottom - 1);
            }
            if (view_back_draw_list.next != NULL) {
                gSPDisplayList(gfx_next++, flat_dl);
                DrawQueueRun(&view_back_draw_list);
            }
            frame_work->turn[view_number].m[0] = ((cameras[view_number].look.m[0][0] << 4) & 0xFFFF0000) | ((cameras[view_number].look.m[0][1] >> 12) & 0xFFFF);
            frame_work->turn[view_number].m[1] = (cameras[view_number].look.m[0][2] << 4) & 0xFFFF0000;
            frame_work->turn[view_number].m[2] = ((cameras[view_number].look.m[1][0] << 4) & 0xFFFF0000) | ((cameras[view_number].look.m[1][1] >> 12) & 0xFFFF);
            frame_work->turn[view_number].m[3] = (cameras[view_number].look.m[1][2] << 4) & 0xFFFF0000;
            frame_work->turn[view_number].m[4] = ((cameras[view_number].look.m[2][0] << 4) & 0xFFFF0000) | ((cameras[view_number].look.m[2][1] >> 12) & 0xFFFF);
            frame_work->turn[view_number].m[5] = (cameras[view_number].look.m[2][2] << 4) & 0xFFFF0000;
            frame_work->place[view_number].m[6] = (cameras[view_number].look.x & 0xFFFF0000) | ((cameras[view_number].look.y >> 16) & 0xFFFF);
            frame_work->place[view_number].m[7] = (cameras[view_number].look.z & 0xFFFF0000) | 1;
            frame_work->turn[view_number].m[8] = ((cameras[view_number].look.m[0][0] << 20) & 0xFFFF0000) | ((cameras[view_number].look.m[0][1] << 4) & 0xFFFF);
            frame_work->turn[view_number].m[9] = (cameras[view_number].look.m[0][2] << 20) & 0xFFFF0000;
            frame_work->turn[view_number].m[10] = ((cameras[view_number].look.m[1][0] << 20) & 0xFFFF0000) | ((cameras[view_number].look.m[1][1] << 4) & 0xFFFF);
            frame_work->turn[view_number].m[11] = (cameras[view_number].look.m[1][2] << 20) & 0xFFFF0000;
            frame_work->turn[view_number].m[12] = ((cameras[view_number].look.m[2][0] << 20) & 0xFFFF0000) | ((cameras[view_number].look.m[2][1] << 4) & 0xFFFF);
            frame_work->turn[view_number].m[13] = (cameras[view_number].look.m[2][2] << 20) & 0xFFFF0000;
            frame_work->place[view_number].m[14] = ((cameras[view_number].look.x << 16) & 0xFFFF0000) | (cameras[view_number].look.y & 0xFFFF);
            frame_work->place[view_number].m[15] = (cameras[view_number].look.z << 16) & 0xFFFF0000;
            if (background_draw_list.next != NULL) {
                gSPPerspNormalize(gfx_next++, views[view_number].far_norm);
                gSPMatrix(gfx_next++, &frame_work->far_view[view_number], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_PROJECTION);
                gSPViewport(gfx_next++, &frame_work->viewport[view_number]);
                gSPMatrix(gfx_next++, &frame_work->turn[view_number], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION);
                gSPMatrix(gfx_next++, &frame_work->place[view_number], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION);
                gSPDisplayList(gfx_next++, background_dl);
                DrawQueueRun(&background_draw_list);
            }
            for (i = 0; i < SCENE_LISTS; i++) {
                if (scene_draw_lists[i].next != NULL) {
                    any = 1;
                }
            }
            if (any) {
                gSPPerspNormalize(gfx_next++, views[view_number].near_norm);
                gSPMatrix(gfx_next++, &frame_work->near_view[view_number], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_PROJECTION);
                gSPViewport(gfx_next++, &frame_work->viewport[view_number]);
                gSPMatrix(gfx_next++, &frame_work->turn[view_number], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION);
                gSPMatrix(gfx_next++, &frame_work->place[view_number], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION);
                gSPDisplayList(gfx_next++, scene_dl);
                for (i = 0; i < SCENE_LISTS; i++) {
                    if (scene_draw_lists[i].next != NULL) {
                        if (i == MODEL_LIST) {
                            gSPMatrix(gfx_next++, &frame_work->model[view_number], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                        }
                        DrawQueueRun(&scene_draw_lists[i]);
                    }
                }
            }
            if (view_text_list.next != NULL || view_front_draw_list.next != NULL) {
                gSPDisplayList(gfx_next++, flat_dl);
                if (view_front_draw_list.next != NULL) {
                    DrawQueueRun(&view_front_draw_list);
                }
                if (view_text_list.next != NULL) {
                    SmallLettersBegin();
                    DrawQueueRun(&view_text_list);
                }
            }
            if (views[view_number].fade != 0) {
                gSPDisplayList(gfx_next++, fade_dl);
                gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, views[view_number].fade);
                gSPTextureRectangle(gfx_next++, (view_middle_x - view_width / 2) << 2, (view_middle_y - view_height / 2) << 2, (view_middle_x + view_width / 2) << 2, (view_middle_y + view_height / 2) << 2, 0, 0, 0, 1 << 10, 1 << 10);
            }
            first_view_of_frame = 0;
        }
    }
    view_width = 288;
    view_height = 208;
    view_middle_x = SCREEN_WIDTH / 2;
    view_middle_y = SCREEN_HEIGHT / 2;
    if (front_text_list.next != NULL || front_draw_list.next != NULL) {
        gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
        gSPDisplayList(gfx_next++, flat_dl);
        if (front_draw_list.next != NULL) {
            DrawQueueRun(&front_draw_list);
        }
        if (front_text_list.next != NULL) {
            SmallLettersBegin();
            DrawQueueRun(&front_text_list);
        }
    }
    gDPPipeSync(gfx_next++);
    gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    if (screen_dark != 0) {
        gSPDisplayList(gfx_next++, fade_dl);
        if (screen_fades_white) {
            gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, screen_dark);
        } else {
            gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, screen_dark);
        }
        gSPTextureRectangle(gfx_next++, (view_middle_x - view_width / 2) << 2, (view_middle_y - view_height / 2) << 2, (view_middle_x + view_width / 2) << 2, (view_middle_y + view_height / 2) << 2, 0, 0, 0, 1 << 10, 1 << 10);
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

    front_text_list.next = NULL;
    view_text_list.next = NULL;
    for (i = 0; i < SCENE_LISTS; i++) scene_draw_lists[i].next = NULL;
    background_draw_list.next = NULL;
    back_draw_list.next = NULL;
    view_back_draw_list.next = NULL;
    view_front_draw_list.next = NULL;
    front_draw_list.next = NULL;
}

/*
 * @routine 8009B14C FrameSetUp
 * WHAT IT DOES: Sets both frames up, once.
 * HOW: Each gets the message its end is told by, a framebuffer and matrices
 *   that change nothing, of which the views later write only the parts they
 *   need. The video's gamma and divot filters go off, its dither filter on.
 * Entry: nothing. Exit: nothing.
 */
void FrameSetUp(void) {
    frames[0].message.type = 5;
    frames[0].framebuffer = framebuffers[0];
    frames[1].message.type = 6;
    frames[1].framebuffer = framebuffers[1];
    osViSetSpecialFeatures(0x6A);
    frames[0].message.busy = 0;
    frames[1].message.busy = 0;
    framebuffer_number = 0;
    frames[0].work.turn[0] = mtx_identity;
    frames[0].work.turn[1] = mtx_identity;
    frames[0].work.turn[2] = mtx_identity;
    frames[0].work.turn[3] = mtx_identity;
    frames[0].work.place[0] = mtx_identity;
    frames[0].work.place[1] = mtx_identity;
    frames[0].work.place[2] = mtx_identity;
    frames[0].work.place[3] = mtx_identity;
    frames[1].work.turn[0] = mtx_identity;
    frames[1].work.turn[1] = mtx_identity;
    frames[1].work.turn[2] = mtx_identity;
    frames[1].work.turn[3] = mtx_identity;
    frames[1].work.place[0] = mtx_identity;
    frames[1].work.place[1] = mtx_identity;
    frames[1].work.place[2] = mtx_identity;
    frames[1].work.place[3] = mtx_identity;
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
 * WHAT IT DOES: Builds a frame and hands it to the scheduler, and after it a
 *   task that clears the depth and the framebuffer of the frame to come.
 * HOW: The framebuffers go round, three of them. The first frame ever clears
 *   for itself and puts the rasteriser's every setting to zero. The frame may
 *   be shown three retraces after the last the game heard of. The clearing
 *   list is the one with the other number.
 * Entry: number, which frame to build. Exit: nothing; the frame is busy.
 */
void FrameBuild(u8 number) {
    s32 next;
    ScheduledTask *task; /* the frame's, then the one that clears */

    framebuffer_number++;
    if (framebuffer_number >= FRAMEBUFFERS) {
        framebuffer_number = 0;
    }
    frames[number].framebuffer = framebuffers[framebuffer_number];
    MatrixHeapBegin(number);
    gfx_next = frames[number].work.list;
    frame_work = &frames[number].work;
    task = &frames[number].task;
    gSPSegment(gfx_next++, 0, 0);
    gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    gSPClearGeometryMode(gfx_next++, G_ZBUFFER | G_SHADE | G_SHADING_SMOOTH | G_CULL_BOTH | G_FOG | G_LIGHTING);
    gSPClipRatio(gfx_next++, 1);
    gDPPipelineMode(gfx_next++, 0);
    gDPSetTextureImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, PHYSICAL(depth_buffer));
    if (first_frame) {
        first_frame = 0;
        gDPSetCycleType(gfx_next++, G_CYC_FILL);
        gDPSetRenderMode(gfx_next++, 0, 0);
        gDPSetColorImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, depth_buffer);
        gDPSetFillColor(gfx_next++, FARTHEST);
        gDPFillRectangle(gfx_next++, 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1);
        gDPSetDepthImage(gfx_next++, depth_buffer);
        gDPPipeSync(gfx_next++);
        gDPSetColorImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, frames[number].framebuffer);
        gDPSetFillColor(gfx_next++, BLACK);
        gDPFillRectangle(gfx_next++, 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1);
        gDPSetEnvColor(gfx_next++, 0, 0, 0, 0);
        gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, 0);
        gDPSetBlendColor(gfx_next++, 0, 0, 0, 0);
        gDPSetFogColor(gfx_next++, 0, 0, 0, 0);
        gDPSetFillColor(gfx_next++, 0);
        gDPSetPrimDepth(gfx_next++, 0, 0);
        gDPClearConvert(gfx_next++);
        gDPClearKeyR(gfx_next++);
        gDPClearKeyGB(gfx_next++);
        gDPSetCombineKey(gfx_next++, 0);
        gDPNoOp(gfx_next++);
        gDPSetTileSize(gfx_next++, 0, 0, 0, 0, 0);
        gDPSetTileSize(gfx_next++, 1, 0, 0, 0, 0);
        gDPSetTileSize(gfx_next++, 2, 0, 0, 0, 0);
        gDPSetTileSize(gfx_next++, 3, 0, 0, 0, 0);
        gDPSetTileSize(gfx_next++, 4, 0, 0, 0, 0);
        gDPSetTileSize(gfx_next++, 5, 0, 0, 0, 0);
        gDPSetTileSize(gfx_next++, 6, 0, 0, 0, 0);
        gDPSetTileSize(gfx_next++, 7, 0, 0, 0, 0);
        gDPSetTile(gfx_next++, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
        gDPSetTile(gfx_next++, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0);
        gDPSetTile(gfx_next++, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0);
        gDPSetTile(gfx_next++, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0);
        gDPSetTile(gfx_next++, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0);
        gDPSetTile(gfx_next++, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0);
        gDPSetTile(gfx_next++, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0);
        gDPSetTile(gfx_next++, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0);
    } else {
        gDPSetDepthImage(gfx_next++, depth_buffer);
        gDPSetColorImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, frames[number].framebuffer);
    }
    gDPSetAlphaCompare(gfx_next++, 0);
    FrameWriteScene(number);
    gDPFullSync(gfx_next++);
    gSPEndDisplayList(gfx_next++);
    task->list.t.data_ptr = (u64 *)frame_work->list;
    task->list.t.data_size = (gfx_next - frame_work->list) * sizeof(Gfx);
    task->list.t.type = TASK_GRAPHICS;
    task->list.t.flags = 0;
    task->list.t.ucode_boot = rsp_boot_code;
    task->list.t.ucode_boot_size = (u8 *)rsp_boot_code_end - (u8 *)rsp_boot_code;
    task->list.t.ucode = rsp_picture_program;
    task->list.t.ucode_data = rsp_picture_data;
    task->list.t.ucode_data_size = PROGRAM_DATA_SIZE;
    task->list.t.dram_stack = rsp_stack;
    task->list.t.dram_stack_size = 0x400;
    task->list.t.output_buff = rsp_fifo;
    task->list.t.output_buff_size = (u64 *)((u64)rsp_fifo + FIFO_SIZE);
    task->list.t.yield_data_ptr = rsp_yield_data;
    task->list.t.yield_data_size = 0xC00;
    task->next = NULL;
    task->flags = NEEDS_SWAP;
    task->queue = &frame_done_queue;
    task->message = &frames[number].message;
    task->framebuffer = frames[number].framebuffer;
    task->due = (game_retrace_count + FRAME_DUE) & 0xFFF;
    frames[number].message.busy |= 1;
    osSendMesg(SchedulerPictureQueue(&main_scheduler), task, OS_MESG_BLOCK);
    number = (number + 1) & 1;
    next = framebuffer_number;
    next++;
    if (next >= FRAMEBUFFERS) {
        next = 0;
    }
    task = &clear_tasks[number].task;
    gfx_next = clear_tasks[number].list;
    gSPSegment(gfx_next++, 0, 0);
    gDPSetScissor(gfx_next++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    gSPClearGeometryMode(gfx_next++, G_ZBUFFER | G_SHADE | G_SHADING_SMOOTH | G_CULL_BOTH | G_FOG | G_LIGHTING);
    gSPClipRatio(gfx_next++, 1);
    gDPPipelineMode(gfx_next++, 0);
    gDPSetTextureImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, PHYSICAL(depth_buffer));
    gDPSetCycleType(gfx_next++, G_CYC_FILL);
    gDPSetRenderMode(gfx_next++, 0, 0);
    gDPSetColorImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, depth_buffer);
    gDPSetFillColor(gfx_next++, FARTHEST);
    gDPFillRectangle(gfx_next++, 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1);
    gDPSetDepthImage(gfx_next++, depth_buffer);
    gDPPipeSync(gfx_next++);
    gDPSetColorImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, framebuffers[next]);
    gDPSetFillColor(gfx_next++, BLACK);
    gDPFillRectangle(gfx_next++, 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1);
    gDPFullSync(gfx_next++);
    gSPEndDisplayList(gfx_next++);
    task->list.t.data_ptr = (u64 *)clear_tasks[number].list;
    task->list.t.data_size = (gfx_next - clear_tasks[number].list) * sizeof(Gfx);
    task->list.t.type = TASK_GRAPHICS;
    task->list.t.ucode_boot = rsp_boot_code;
    task->list.t.ucode_boot_size = (u8 *)rsp_boot_code_end - (u8 *)rsp_boot_code;
    task->list.t.ucode = rsp_picture_program;
    task->list.t.ucode_data = rsp_picture_data;
    task->list.t.ucode_data_size = PROGRAM_DATA_SIZE;
    task->list.t.dram_stack = rsp_stack;
    task->list.t.dram_stack_size = 0x400;
    task->list.t.output_buff = rsp_fifo;
    task->list.t.output_buff_size = (u64 *)((u64)rsp_fifo + FIFO_SIZE);
    task->list.t.yield_data_ptr = rsp_yield_data;
    task->list.t.yield_data_size = 0xC00;
    task->next = NULL;
    task->flags = 0;
    task->queue = &frame_done_queue;
    task->message = NULL;
    task->framebuffer = framebuffers[next];
    osSendMesg(SchedulerPictureQueue(&main_scheduler), task, OS_MESG_BLOCK);
}
