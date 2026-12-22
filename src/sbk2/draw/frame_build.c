/* Building a picture: the views' lists become one display list and one or more
 * tasks for the graphics processor. Two display lists are used by turns and three
 * framebuffers; after a picture comes a small task that clears the depths and the
 * next framebuffer. */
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

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define FRAMEBUFFERS 3
#define FLAT 0
#define STACK_SIZE 0x400
#define OUTPUT_SIZE 0x10000
#define YIELD_SIZE 0xC00
#define MICROCODE_DATA_SIZE 0x800
#define TASK_GRAPHICS 1
#define FARTHEST 0xFFFCFFFC      /* two dots of the depth buffer */
#define BLACK 0x00010001         /* two dots of a framebuffer */
#define COUNTER_BITS 0x0FFFFFFF
#define ENVIRONMENT_COMBINE_0 0x62EAC5
#define ENVIRONMENT_COMBINE_1 0xFFD7FFFF

enum { SHOW_FRAME = 1, CLEAR_FRAME = 2 };

typedef struct FrameTask {
    /* 0x00 */ OSTask list;
    /* 0x40 */ OSMesgQueue *queue;   /* told when it is done */
    /* 0x44 */ OSMesg message;
    /* 0x48 */ void *framebuffer;
    /* 0x4C */ s16 due;              /* not to be shown before this retrace */
    /* 0x4E */ u16 flags;            /* SHOW_FRAME: the last task of a picture */
} FrameTask; /* 0x50 */

/* The task that clears, and its list. */
typedef struct ClearTask {
    /* 0x00 */ FrameTask task;
    /* 0x50 */ Gfx list[32];
} ClearTask; /* 0x150 */

/* What the main thread is sent. */
typedef union RetraceMessage {
    struct {
        u16 type;
        u16 count;
    } part;
    OSMesg word;
} RetraceMessage; /* 4 */

/* What a drawn view leaves for the routines that draw in it. */
typedef struct Edges {
    s16 left, top, right, bottom;
} Edges; /* 8 */

typedef struct Middle {
    s16 x, y;
} Middle; /* 4 */

typedef struct Microcode {
    u64 *code;
    u64 *data;
} Microcode; /* 8 */

extern u16 depth_buffer[SCREEN_HEIGHT][SCREEN_WIDTH];                 /* the depths */
extern u16 framebuffers[FRAMEBUFFERS][SCREEN_HEIGHT * SCREEN_WIDTH];  /* the framebuffers */
extern u8 boot_program[];             /* the graphics processor's boot program */
extern u8 boot_program_end[];             /* its end */
extern Gfx draw_list_first[];               /* sets the drawing unit up, once after the start */
extern Gfx draw_list_start[];               /* what every list begins with */
extern Gfx draw_list_fade[];               /* sets up for a rectangle of the primitive colour */
extern s32 draw_list_now;                 /* which of the two display lists is built */
extern s32 framebuffer_now;                 /* which framebuffer is drawn into */
extern s32 picture_wait;                 /* rounds until a picture is built again */
extern s32 picture_rate;                 /* rounds left out after each picture */
extern Microcode view_microcodes[2];        /* for each kind of view */
extern u8 draw_first_time;                  /* 1 until the first list is built */
extern u64 *graphics_stack;                /* the graphics processor's stack */
extern u64 *graphics_output;                /* its commands on their way to the drawing unit */
extern u64 *graphics_yield;                /* where it keeps its state when it is stopped */
extern View view_screen;                /* the whole screen */
extern s32 draw_list_busy[2];              /* 1: the display list is still being drawn */
extern s32 draw_list_frame[2];              /* the count of pictures when it was built */
extern u8 picture_waiting;                  /* 1: a picture is built and waits for its turn */
extern ClearTask *clear_tasks;          /* one for each framebuffer */
extern Gfx *draw_list_end;                /* the end of the display list being built */
extern Mtx *view_turn_matrix;                /* the drawn view's camera, the turn alone */
extern s16 drawn_last;                 /* what the display list is set up for, -1 for nothing yet */
extern s32 frame_made;                 /* pictures sent off, in 28 bits */
extern View *view_now;               /* the view being drawn */
extern s32 frame_drawn;                 /* the count of the last picture that is done */
extern s32 draw_count;                 /* how many things were drawn */
extern OSMesgQueue main_queue;         /* the main thread's messages */
extern s16 draw_layer;                 /* the layer being drawn */
extern Edges clip_edges;               /* the drawn view's */
extern Middle clip_middle_x;
extern s16 view_now_kind;                 /* its kind */

void *BlockGet(s32 owner, u32 size, s32 *found);
void PictureMemoryTake(void);
void PictureMemoryEmpty(s32 which);
void *PictureAlloc(u32 size);
void NodeMemoryTake(void);
void NodeMemoryEmpty(void);
void DrawListMemoryTake(void);
void DrawListBegin(s32 which);
s32 DrawListFull(void);
void ViewReset(void);
void ViewPlaceAll(void);
void ViewEmpty(View *view);
void SchedulerSendPicture(FrameTask *task);

/* A turn's places moved up from 3.13 to 16.16: the whole parts and the fractions of
 * two of them, or of one with a 0 behind it. */
#define HIGH 0xFFFF0000
#define LOW 0xFFFF
#define WHOLES(a, b) ((((a) << 3) & HIGH) + (((b) >> 13) & LOW))
#define FRACTIONS(a, b) ((((a) << 19) & HIGH) + (((b) << 3) & LOW))
#define WHOLE(a) (((a) << 3) & HIGH)
#define FRACTION(a) (((a) << 19) & HIGH)

/* Lays a view's fade colour over a view's part of the screen. */
#define FADE_RECTANGLE(view)                                                                                  \
    gSPTextureRectangle(draw_list_end++, (view)->clip_left << 2, (view)->clip_top << 2, (view)->clip_right << 2, \
                        (view)->clip_bottom << 2, 0, 0, 0, 0x400, 0x400)

/*
 * @routine 8006DC40 PictureInit
 * WHAT IT DOES: Gets the drawing of pictures ready when the game starts.
 * HOW: Takes the memory for lists, nodes and matrices and the graphics
 *   processor's own, makes the first view and three tasks, one for each
 *   framebuffer, that fill the depths with the farthest and the framebuffer
 *   with black.
 * Entry: nothing. Exit: the globals of the display lists.
 */
void PictureInit(void) {
    s32 found;
    s32 i;
    ClearTask *clear;
    Gfx *list;

    DrawListMemoryTake();
    NodeMemoryTake();
    PictureMemoryTake();
    graphics_stack = BlockGet(0, STACK_SIZE, &found);
    graphics_output = BlockGet(0, OUTPUT_SIZE, &found);
    graphics_yield = BlockGet(0, YIELD_SIZE, &found);
    ViewReset();
    draw_list_busy[0] = 0;
    draw_list_busy[1] = 0;
    frame_made = 1;
    frame_drawn = 0;
    picture_wait = 0;
    picture_rate = 0;
    picture_waiting = 0;
    clear = clear_tasks = BlockGet(0, FRAMEBUFFERS * sizeof(ClearTask), &found);
    for (i = 0; i < FRAMEBUFFERS; i++) {
        list = clear->list;
        gSPSegment(list++, 0, 0);
        gSPDisplayList(list++, draw_list_start);
        gDPSetScissor(list++, G_SC_NON_INTERLACE, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
        gDPSetCycleType(list++, G_CYC_FILL);
        gDPSetRenderMode(list++, 0, 0);
        gDPSetColorImage(list++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, depth_buffer);
        gDPSetFillColor(list++, FARTHEST);
        gDPFillRectangle(list++, 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1);
        gDPPipeSync(list++);
        gDPSetColorImage(list++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, framebuffers[i]);
        gDPSetFillColor(list++, BLACK);
        gDPFillRectangle(list++, 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1);
        gDPPipeSync(list++);
        gDPFullSync(list++);
        gSPEndDisplayList(list++);
        clear->task.framebuffer = framebuffers[i];
        clear->task.due = 0;
        clear->task.flags = CLEAR_FRAME;
        clear->task.list.t.data_ptr = (u64 *)clear->list;
        clear->task.list.t.data_size = (list - clear->list) * sizeof(Gfx);
        clear->task.list.t.type = TASK_GRAPHICS;
        clear->task.list.t.flags = 0;
        clear->task.list.t.ucode_boot = (u64 *)boot_program;
        clear->task.list.t.ucode_boot_size = boot_program_end - boot_program;
        clear->task.list.t.ucode = view_microcodes[1].code;
        clear->task.list.t.ucode_data = view_microcodes[1].data;
        clear->task.list.t.ucode_data_size = MICROCODE_DATA_SIZE;
        clear->task.list.t.dram_stack = graphics_stack;
        clear->task.list.t.dram_stack_size = STACK_SIZE;
        clear->task.list.t.output_buff = graphics_output;
        clear->task.list.t.output_buff_size = (u64 *)((u8 *)graphics_output + OUTPUT_SIZE);
        clear->task.list.t.yield_data_ptr = graphics_yield;
        clear->task.list.t.yield_data_size = YIELD_SIZE;
        clear++;
    }
}

/*
 * @routine 8006DEE4 PictureSend
 * WHAT IT DOES: Sends a picture that is built to the scheduler and changes
 *   over to the next display list and framebuffer.
 * HOW: Every view that has a task sends it. The task that clears the next
 *   framebuffer goes last.
 * Entry: nothing. Exit: draw_list_busy, frame_made, draw_list_now and framebuffer_now are
 *   moved on.
 */
void PictureSend(void) {
    View *view;
    View *first;

    picture_waiting = 0;
    first = view_screen.draw_next;
    if (first == NULL) {
        first = &view_screen;
    }
    for (view = first; view != NULL; view = view->draw_next) {
        if (view->task != NULL) {
            draw_list_busy[draw_list_now] = 1;
            SchedulerSendPicture(view->task);
        }
    }
    frame_made = (frame_made + 1) & COUNTER_BITS;
    draw_list_now = (draw_list_now + 1) & 1;
    framebuffer_now++;
    if (framebuffer_now >= FRAMEBUFFERS) {
        framebuffer_now = 0;
    }
    SchedulerSendPicture(&clear_tasks[framebuffer_now].task);
}

/*
 * @routine 8006E000 PictureDone
 * WHAT IT DOES: A picture is done: its display list is free again.
 * HOW: Keeps the count the picture had, by which others know which memory is
 *   no longer drawn from.
 * Entry: the display list, from the message. Exit: draw_list_busy, frame_drawn.
 */
void PictureDone(s32 list) {
    list &= 0xF;
    draw_list_busy[list] = 0;
    frame_drawn = draw_list_frame[list];
}

/*
 * @routine 8006E02C PictureSendWaiting
 * WHAT IT DOES: Sends off the picture that waits, if there is one.
 * HOW: A picture waits when it was built while the other display list was
 *   still being drawn.
 * Entry: nothing. Exit: nothing.
 */
void PictureSendWaiting(void) {
    if (picture_waiting != 0) {
        PictureSend();
    }
}

/*
 * @routine 8006E054 PictureBuild
 * WHAT IT DOES: Builds the picture from the lists of all views and sends it
 *   off, or keeps it until the picture before is done.
 * HOW: First the fades go on by a step. When the display list is still being
 *   drawn from, or rounds are to be left out, the lists are only emptied.
 *   Else the views are taken by priority. Neighbours of the same kind share a
 *   task, which stands in the last of them; in front of its commands lies a
 *   call that is filled in when they are done, so that a task of which
 *   nothing came to be drawn does nothing. Each view sets its edges, clears,
 *   sets its camera, lights and fog if it has depth, has everything on its
 *   list drawn and lays its fade over it. The whole screen's own list is
 *   drawn only when there is no other view, but its fade is laid over the
 *   last view. When there is room for only 860 more commands nothing more is
 *   drawn. A slip: the last task's message has a half that is never set;
 *   nobody reads it.
 * Entry: the count of retraces. The picture is to be shown 3 retraces later,
 *   or 2 more for each round left out. Exit: the lists are empty.
 */
void PictureBuild(s32 now) {
    View *view;
    View *first;
    View *next;
    DrawNode *node;
    Gfx *start;
    Gfx *end;
    Vp *viewport;
    Mtx *projection;
    Mtx *matrices;
    Light *lights;
    RetraceMessage message;
    s32 due;
    s32 fresh;
    s32 i;
    u8 kind;
    Xform camera; /* not used: only its room is in the original */

    for (view = &view_screen; view != NULL; view = view->draw_next) {
        if (view->fade_steps != 0) {
            i = view->fade_target - view->fade;
            i /= view->fade_steps;
            view->fade += i;
            view->fade_steps--;
        }
    }
    if (draw_list_busy[draw_list_now] != 0 || picture_wait != 0) {
        if (picture_wait != 0) {
            picture_wait--;
        }
        for (view = &view_screen; view != NULL; view = view->draw_next) {
            ViewEmpty(view);
        }
    } else {
        PictureMemoryEmpty(draw_list_now);
        DrawListBegin(draw_list_now);
        picture_wait = picture_rate;
        draw_list_frame[draw_list_now] = frame_made;
        ViewPlaceAll();
        first = view_screen.draw_next;
        if (first == NULL) {
            first = &view_screen;
        }
        for (view = first; view != NULL; view = view->draw_next) {
            kind = view->kind;
            while (view->draw_next != NULL) {
                next = view->draw_next;
                view->task = NULL;
                if (next->kind != kind) {
                    break;
                }
                view = next;
            }
            view->task = PictureAlloc(sizeof(FrameTask));
            start = draw_list_end;
            gSPSegment(draw_list_end++, 0, 0);
            view->link = draw_list_end;
            gDPPipeSync(draw_list_end++);
            gDPPipeSync(draw_list_end++);
            gDPFullSync(draw_list_end++);
            gSPEndDisplayList(draw_list_end++);
            end = draw_list_end;
            if (view->draw_next == NULL) {
                view->task->flags = SHOW_FRAME;
                view->task->queue = &main_queue;
                message.part.type = draw_list_now;
                view->task->message = message.word;
            } else {
                view->task->flags = 0;
            }
            view->task->framebuffer = framebuffers[framebuffer_now];
            due = now + 3;
            view->task->due = due + picture_rate * 2;
            view->task->list.t.data_ptr = (u64 *)start;
            view->task->list.t.data_size = (u8 *)end - (u8 *)start;
            view->task->list.t.type = TASK_GRAPHICS;
            view->task->list.t.flags = 0;
            view->task->list.t.ucode_boot = (u64 *)boot_program;
            view->task->list.t.ucode_boot_size = boot_program_end - boot_program;
            view->task->list.t.ucode = view_microcodes[kind].code;
            view->task->list.t.ucode_data = view_microcodes[kind].data;
            view->task->list.t.ucode_data_size = MICROCODE_DATA_SIZE;
            view->task->list.t.dram_stack = graphics_stack;
            view->task->list.t.dram_stack_size = STACK_SIZE;
            view->task->list.t.output_buff = graphics_output;
            view->task->list.t.output_buff_size = (u64 *)((u8 *)graphics_output + OUTPUT_SIZE);
            view->task->list.t.yield_data_ptr = graphics_yield;
            view->task->list.t.yield_data_size = YIELD_SIZE;
        }
        fresh = 1;
        for (view = first; view != NULL; view = view->draw_next) {
            view_now = view;
            if (DrawListFull() == 0 && view->clip_left < view->clip_right && view->clip_top < view->clip_bottom) {
                if (fresh != 0) {
                    start = draw_list_end;
                    if (draw_first_time != 0) {
                        draw_first_time = 0;
                        gSPDisplayList(draw_list_end++, draw_list_first);
                    }
                    gSPDisplayList(draw_list_end++, draw_list_start);
                } else {
                    gDPPipeSync(draw_list_end++);
                }
                gDPSetScissor(draw_list_end++, G_SC_NON_INTERLACE, view->clip_left, view->clip_top, view->clip_right,
                              view->clip_bottom);
                if (view->clears & CLEAR_DEPTH) {
                    gDPSetCycleType(draw_list_end++, G_CYC_FILL);
                    gDPSetRenderMode(draw_list_end++, 0, 0);
                    gDPSetColorImage(draw_list_end++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, depth_buffer);
                    gDPSetFillColor(draw_list_end++, FARTHEST);
                    gDPFillRectangle(draw_list_end++, view->clip_left, view->clip_top, view->clip_right, view->clip_bottom);
                    fresh = 1;
                }
                if (view->clears & CLEAR_COLOUR) {
                    gDPPipeSync(draw_list_end++);
                    gDPSetColorImage(draw_list_end++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, framebuffers[framebuffer_now]);
                    gDPSetCycleType(draw_list_end++, G_CYC_1CYCLE);
                    gDPSetEnvColor(draw_list_end++, view->clear_red, view->clear_green, view->clear_blue, 0xFF);
                    gDPSetCombine(draw_list_end++, ENVIRONMENT_COMBINE_0, ENVIRONMENT_COMBINE_1);
                    gDPSetRenderMode(draw_list_end++, G_RM_OPA_SURF, G_RM_OPA_SURF2);
                    gDPFillRectangle(draw_list_end++, view->clip_left, view->clip_top, view->clip_right + 1,
                                     view->clip_bottom + 1);
                    gDPPipeSync(draw_list_end++);
                    gDPSetDepthImage(draw_list_end++, depth_buffer);
                    fresh = 0;
                }
                if (fresh != 0) {
                    fresh = 0;
                    gDPPipeSync(draw_list_end++);
                    gDPSetColorImage(draw_list_end++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, framebuffers[framebuffer_now]);
                    gDPSetDepthImage(draw_list_end++, depth_buffer);
                }
                clip_edges.left = view->clip_left;
                clip_edges.top = view->clip_top;
                clip_edges.right = view->clip_right;
                clip_edges.bottom = view->clip_bottom;
                clip_middle_x.x = view->center_x;
                clip_middle_x.y = view->center_y;
                view_now_kind = view->kind;
                drawn_last = -1;
                if (view->kind == FLAT) {
                    gDPSetColorDither(draw_list_end++, G_CD_DISABLE);
                    for (node = view->layers; node != NULL; node = node->next) {
                        if (node->draw != NULL) {
                            if (DrawListFull() != 0) {
                                break;
                            }
                            draw_layer = node->layer;
                            node->draw(node->arg);
                            draw_count++;
                        }
                    }
                    if (view->fade != 0) {
                        gSPDisplayList(draw_list_end++, draw_list_fade);
                        gDPSetPrimColor(draw_list_end++, 0, 0, view->fade_red, view->fade_green, view->fade_blue, view->fade);
                        FADE_RECTANGLE(view);
                        gDPPipeSync(draw_list_end++);
                    }
                } else {
                    viewport = PictureAlloc(sizeof(Vp));
                    projection = PictureAlloc(sizeof(Mtx));
                    matrices = PictureAlloc(3 * sizeof(Mtx));
                    if (view->light_count != 0) {
                        lights = PictureAlloc((view->light_count + 1) * sizeof(Light));
                        if (lights == NULL) {
                            goto lay_fade;
                        }
                        for (i = 0; i < view->light_count; i++) {
                            lights[i] = view->lights[i];
                            gSPLight(draw_list_end++, &lights[i], i + 1);
                        }
                        lights[i] = view->lights[i];
                        gSPLight(draw_list_end++, &lights[i], i + 1);
                        gSPNumLights(draw_list_end++, view->light_count);
                    }
                    if (matrices != NULL) {
                        *viewport = view->viewport;
                        *projection = view->projection;
                        /* the world turned as the camera sees it */
                        matrices[0].m[0] = WHOLES(view->camera.m[0][0], view->camera.m[1][0]);
                        matrices[0].m[1] = WHOLE(view->camera.m[2][0]);
                        matrices[0].m[2] = WHOLES(view->camera.m[0][1], view->camera.m[1][1]);
                        matrices[0].m[3] = WHOLE(view->camera.m[2][1]);
                        matrices[0].m[4] = WHOLES(view->camera.m[0][2], view->camera.m[1][2]);
                        matrices[0].m[5] = WHOLE(view->camera.m[2][2]);
                        matrices[0].m[6] = 0;
                        matrices[0].m[7] = 1;
                        matrices[0].m[8] = FRACTIONS(view->camera.m[0][0], view->camera.m[1][0]);
                        matrices[0].m[9] = FRACTION(view->camera.m[2][0]);
                        matrices[0].m[10] = FRACTIONS(view->camera.m[0][1], view->camera.m[1][1]);
                        matrices[0].m[11] = FRACTION(view->camera.m[2][1]);
                        matrices[0].m[12] = FRACTIONS(view->camera.m[0][2], view->camera.m[1][2]);
                        matrices[0].m[13] = FRACTION(view->camera.m[2][2]);
                        matrices[0].m[14] = 0;
                        matrices[0].m[15] = 0;
                        /* moved so that the camera is at 0 */
                        matrices[1].m[0] = 0x10000;
                        matrices[1].m[1] = 0;
                        matrices[1].m[2] = 1;
                        matrices[1].m[3] = 0;
                        matrices[1].m[4] = 0;
                        matrices[1].m[5] = 0x10000;
                        matrices[1].m[6] = (-view->camera.t.x & HIGH) + ((-view->camera.t.y >> 16) & LOW);
                        matrices[1].m[7] = (-view->camera.t.z & HIGH) + 1;
                        matrices[1].m[8] = 0;
                        matrices[1].m[9] = 0;
                        matrices[1].m[10] = 0;
                        matrices[1].m[11] = 0;
                        matrices[1].m[12] = 0;
                        matrices[1].m[13] = 0;
                        matrices[1].m[14] = (-view->camera.t.x << 16) + (-view->camera.t.y & LOW);
                        matrices[1].m[15] = -view->camera.t.z << 16;
                        /* the camera's own turn, for what always faces it */
                        matrices[2].m[0] = WHOLES(view->camera.m[0][0], view->camera.m[0][1]);
                        matrices[2].m[1] = WHOLE(view->camera.m[0][2]);
                        matrices[2].m[2] = WHOLES(view->camera.m[1][0], view->camera.m[1][1]);
                        matrices[2].m[3] = WHOLE(view->camera.m[1][2]);
                        matrices[2].m[4] = WHOLES(view->camera.m[2][0], view->camera.m[2][1]);
                        matrices[2].m[5] = WHOLE(view->camera.m[2][2]);
                        matrices[2].m[6] = 0;
                        matrices[2].m[7] = 1;
                        matrices[2].m[8] = FRACTIONS(view->camera.m[0][0], view->camera.m[0][1]);
                        matrices[2].m[9] = FRACTION(view->camera.m[0][2]);
                        matrices[2].m[10] = FRACTIONS(view->camera.m[1][0], view->camera.m[1][1]);
                        matrices[2].m[11] = FRACTION(view->camera.m[1][2]);
                        matrices[2].m[12] = FRACTIONS(view->camera.m[2][0], view->camera.m[2][1]);
                        matrices[2].m[13] = FRACTION(view->camera.m[2][2]);
                        matrices[2].m[14] = 0;
                        matrices[2].m[15] = 0;
                        view_turn_matrix = &matrices[2];
                        gSPViewport(draw_list_end++, viewport);
                        gSPPerspNormalize(draw_list_end++, view->persp_norm);
                        gSPMatrix(draw_list_end++, projection, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_PROJECTION);
                        gSPMatrix(draw_list_end++, &matrices[0], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION);
                        gSPMatrix(draw_list_end++, &matrices[1], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_PROJECTION);
                        gSPFogPosition(draw_list_end++, view->fog_near, view->fog_far);
                        gDPSetFogColor(draw_list_end++, view->fog_red, view->fog_green, view->fog_blue, view->fog_alpha);
                        for (node = view->layers; node != NULL; node = node->next) {
                            if (node->draw != NULL) {
                                if (DrawListFull() != 0) {
                                    break;
                                }
                                draw_layer = node->layer;
                                node->draw(node->arg);
                                draw_count++;
                            }
                        }
                    }
                lay_fade:
                    if (view->fade != 0) {
                        gSPDisplayList(draw_list_end++, draw_list_fade);
                        gDPSetPrimColor(draw_list_end++, 0, 0, view->fade_red, view->fade_green, view->fade_blue, view->fade);
                        FADE_RECTANGLE(view);
                        gDPPipeSync(draw_list_end++);
                        gDPSetColorDither(draw_list_end++, 0);
                    }
                }
            }
            if (view->task != NULL) {
                if (fresh == 0) {
                    if (view_screen.fade != 0 && view->draw_next == NULL) {
                        gSPDisplayList(draw_list_end++, draw_list_fade);
                        gDPSetScissor(draw_list_end++, G_SC_NON_INTERLACE, view_screen.clip_left, view_screen.clip_top,
                                      view_screen.clip_right, view_screen.clip_bottom);
                        gDPSetPrimColor(draw_list_end++, 0, 0, view_screen.fade_red, view_screen.fade_green,
                                        view_screen.fade_blue, view_screen.fade);
                        FADE_RECTANGLE(&view_screen);
                    }
                    gSPEndDisplayList(draw_list_end++);
                    gSPDisplayList(view->link, start);
                }
                fresh = 1;
            }
            ViewEmpty(view);
        }
        if (draw_list_busy[(draw_list_now + 1) & 1] != 0) {
            picture_waiting = 1;
        } else {
            PictureSend();
        }
    }
    NodeMemoryEmpty();
}

/*
 * @routine 8006F4F8 PictureRateSet
 * WHAT IT DOES: Sets how many rounds are left out after each picture.
 * HOW: 0 for a picture in every round.
 * Entry: the number of rounds. Exit: picture_rate.
 */
void PictureRateSet(s32 rounds) {
    picture_rate = rounds;
}
