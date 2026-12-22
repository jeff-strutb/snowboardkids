/* records.h: the records and variables several of the game's files share: the
 * lists of things to draw, the views and their cameras, the loaded blocks, the
 * tiled pictures. A record that holds a pointer is declared once, here or in the
 * one file that uses it. */
#ifndef RECORDS_H
#define RECORDS_H

/* TickTake where the console shifts: d >> shift of a distance d each frame. */
static inline s32 TickTakeShift(s32 d, s32 shift) {
    return tick_hz == 30 ? d >> shift : TickTake(d, 1, 1 << shift);
}

/* A note of something to draw this frame; a list is a pointer to its first. */
typedef struct DrawNote {
    struct DrawNote *next;
    void (*draw)(void *);
    void *arg;
} DrawNote;

extern DrawNote *background_draw_list;  /* a view's far background */
extern DrawNote *scene_draw_lists[8];   /* a view's scene, in this order */
#define scene_draw_list_1 scene_draw_lists[1]
#define scene_draw_list_2 scene_draw_lists[2]
#define scene_draw_list_3 scene_draw_lists[3]
#define scene_draw_list_4 scene_draw_lists[4]
#define scene_draw_list_5 scene_draw_lists[5]
#define scene_draw_list_6 scene_draw_lists[6]
#define scene_draw_list_7 scene_draw_lists[7]
extern DrawNote *view_back_draw_list;   /* in a view, before its scene */
extern DrawNote *view_front_draw_list;  /* in a view, over its scene */
extern DrawNote *view_text_list;        /* in a view, text over its scene */
extern DrawNote *back_draw_list;        /* on the whole screen, before the views */
extern DrawNote *front_draw_list;       /* on the whole screen, over the views */
extern DrawNote *front_text_list;       /* on the whole screen, text over all */

extern Gfx *gfx_next;                   /* the end of the display list being built */
extern Mtx mtx_identity;                /* no change */
extern Mtx *billboard_mtx;              /* turns a flat picture to the view being drawn */
extern s16 loaded_blocks[64];           /* the block in each slot, -1 for none */

/* A view of the split screen: where it is and how it is cleared. */
typedef struct View {
    s8 active;
    u8 visible;                         /* some of it lies on the screen */
    u8 clear_depth;
    u8 clear_colour;                    /* with the colour that follows */
    u8 red;
    u8 green;
    u8 blue;
    s16 fade;                           /* how black it is, 0 to 255 */
    Vp viewport;
    Mtx near_view;                      /* the perspective of the scene */
    Mtx far_view;                       /* the same, seeing farther */
    s16 left;                           /* the part of the screen it may draw on */
    s16 top;
    s16 right;
    s16 bottom;
} View;

/* What a view is seen from. */
typedef struct Camera {
    u16 rider;
    u16 mode;
    s16 pitch;
    s16 yaw;
    s16 roll;
    Vec3i target;
    Vec3i eye;
    s32 nearer;
    s32 raise;
    void (*update)(void);
    Xform look;                         /* the turn and the place of the world before it */
    Mtx facing;                         /* turns a flat picture to it */
    s16 angle;
    Vec3i ear;                          /* where it hears from */
    s16 timer;                          /* ticks; in the ride over the snow an angle */
    s32 speed;                          /* a console's frame */
    s32 height;
    s8 shown;
    Vec3i seen;                         /* where the rider it follows was a tick ago */
} Camera;

extern View views[4];
extern Camera cameras[4];
extern Camera *current_camera;          /* the camera being run */
extern Camera *view_now;                /* the camera being worked on */

/* A tiled picture on the screen, as TileMapOpen sets it up. */
typedef struct TileMap {
    s16 x;                              /* the place of the map at the window's corner */
    s16 y;
    s16 tile_width;                     /* 16 or 32 */
    s16 tile_height;
    s16 columns;
    s16 rows;
    s16 window_x;                       /* from the middle of the view */
    s16 window_y;
    s16 window_width;
    s16 window_height;
    const TileMapFile *file;
    s16 unread;
} TileMap;

#define RUN_FRAMES 0x1194   /* 2 minutes 30 seconds, 30 to a second */
#define RUN_TICKS (2 * RUN_FRAMES)      /* the same at 60 */

/* A rider's whole run as it is recorded: his inputs, an array for each kind, one of each
 * for every tick. It is full at RUN_FRAMES * hz / 30. The race it is played in runs at its rate. */
typedef struct Run {
    s32 hz;                             /* the ticks a second it was recorded at, 30 or 60 */
    s32 frame;                          /* the tick to read or write */
    s32 length;                         /* in ticks */
    s8 good;                            /* 0 when the run did not fit */
    s8 course;
    s8 character;
    s8 board;
    s8 design;
    s8 stick_x[RUN_TICKS];
    s8 stick_y[RUN_TICKS];
    u8 buttons[RUN_TICKS];
} Run;

#define DEMO_FRAMES 2400    /* 1 minute 20 seconds */

/* The recorded inputs of a demo, a lesson or the opening scene, one run for each
 * rider: what the files of inputs are. The frame is each rider's demo_frame. */
typedef struct DemoFrame {
    u8 buttons;
    s8 stick_x;
    s8 stick_y;
} DemoFrame;
typedef struct DemoInputs {
    DemoFrame frame[4][DEMO_FRAMES];
} DemoInputs;

/* What the game knows of a course: the one record of course_info in every file. */
typedef struct Course {
    s16 end_segment;                    /* the piece the goal and the lift stand on */
    s16 laps;                           /* the laps it has by itself */
    s16 first_segment;                  /* the piece a lap starts on */
    s16 pad06;
    Vec3i start;                        /* where the lift sets a rider down */
    s16 start_heading;
    s16 lift_heading;
    s32 lift_x;                         /* the lift's gate */
    s32 lift_z;
    Vec3i seat;                         /* where the lift's seat comes from */
    Vec3i eye;                          /* where the camera goes for the start */
    s16 slow_first;                     /* from here to slow_last riders look less far ahead */
    s16 slow_last;
    s16 lap_length;
    s16 last_cell;
    s32 goal_x;                         /* where riders on the last piece are turned to */
    s32 goal_z;
} Course;

extern Course course_info[];

/* The task that runs a race, from its setting up to its end. */
typedef struct RaceTask {
    TASK_HEAD;
    s32 frames;                         /* ticks */
    s32 stage;                          /* the winner's view, or how far a step has come, in ticks */
    s32 hold;                           /* ticks */
} RaceTask;
TASK_FITS(RaceTask);

/* The ghost a rider sets on another: weapon/ghost_curse.c raises it, then
 * race/circling_ghost.c runs the same object round the rider it went to. */
typedef struct CirclingGhost {
    OBJECT_HEAD(CirclingGhost);
    Vec3i pos;
    Mtx *mtx;
    s16 angle;                          /* round the rider, 0x1000 is a full turn */
    const SbkPalette *palettes[4];
    const SbkImage *texels[4];
    s32 height;                         /* over the rider's middle, while it rises */
    s16 alpha;
    s16 alpha_step;                     /* a console's frame, as TickStep takes it */
    s16 life;                           /* ticks it still waits or circles */
    s16 size;                           /* 0x1000 is full size */
    u8 moved;                           /* the matrix is to be made */
    u8 player;                          /* the rider it is over */
    u8 frame;                           /* which of the four pictures */
} CirclingGhost;
OBJECT_FITS(CirclingGhost);

/* The boards a menu turns about, one for each player (menu/board_models.c). */
typedef struct BoardModels {
    OBJECT_HEAD(BoardModels);
    Mtx *matrix;
    Xform view;
    Xform model[4];
    Vec3i place[4];
    u16 turn[4];
    s16 shown[4];                       /* the board that moves in */
    u8 blink[4];
    u8 state[4];
} BoardModels;
OBJECT_FITS(BoardModels);

#endif
