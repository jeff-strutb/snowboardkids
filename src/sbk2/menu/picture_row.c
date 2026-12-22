/* What stands behind and in front of a scene that tells the story: its place,
 * and rows of pictures that roll by as the camera turns. */
#include "sbk2.h"

enum { ROW_PICTURES = 4, ROW_WIDTH = 128 };

typedef struct Place {
    u8 pad00[0x87];
    /* 0x87 */ s8 shown;
} Place; /* 0x88 */

typedef struct Camera {
    u8 pad00[0x34];
    /* 0x34 */ s32 turn;
} Camera;

typedef struct Stage {
    u8 pad000[0xC];
    /* 0x00C */ Camera *camera;
    /* 0x010 */ Place place;
    u8 pad098[0xF5D];
    /* 0xFF5 */ s8 shown;
} Stage;

typedef struct RomFile {
    s32 start;
    s32 end;
    s32 size;
} RomFile;

typedef struct RowKind {
    /* 0x00 */ RomFile *files;
    /* 0x04 */ u8 *order;       /* which picture comes after which */
    /* 0x08 */ u8 file_count;
    /* 0x09 */ u8 order_count;
} RowKind; /* 0x0C */

typedef struct Picture {
    u8 pad00[0x10];
    /* 0x10 */ s16 x;
    /* 0x12 */ s16 y;
    /* 0x14 */ s16 window_width;
    /* 0x16 */ s16 window_height;
    u8 pad18[0x14];
} Picture; /* 0x2C */

/* the tasks */
typedef struct PlaceTask {
    /* 0x00 */ Stage *stage;
    /* 0x04 */ Place *place;
} PlaceTask;

typedef struct Row {
    /* 0x00 */ Stage *stage;
    /* 0x04 */ void **files;
    /* 0x08 */ s32 speed;
    /* 0x0C */ s32 x;
    /* 0x10 */ s32 y;
    /* 0x14 */ Picture pictures[ROW_PICTURES];
    /* 0xC4 */ u8 kind;
    /* 0xC5 */ s8 state;
} Row;

extern RowKind picture_row_kinds[];

void PlaceDraw(Place *place);
void TileMapDraw();
void TileMapInit(Picture *picture, void *file);
void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 view, s32 list, void (*draw)(), void *what);

void PlaceDrawTaskUpdate();
void PictureRowStart();
void PictureRowUpdate();
void PictureRowEnd();

/*
 * @routine 80002F80 PlaceDrawTaskMake
 * WHAT IT DOES: Makes the task that draws a stage's place.
 * HOW: Late in the order of tasks, so that all has moved by then.
 * Entry: the stage, its place. Exit: nothing.
 */
void PlaceDrawTaskMake(Stage *stage, Place *place) {
    PlaceTask *t;

    t = TaskStart(PlaceDrawTaskUpdate, 2, 0, 240);
    if (t != NULL) {
        t->stage = stage;
        t->place = place;
    }
}

/*
 * @routine 80002FD4 PlaceDrawTaskUpdate
 * WHAT IT DOES: Draws a stage's place in each frame.
 * HOW: Only while the stage is shown.
 * Entry: the task. Exit: nothing.
 */
void PlaceDrawTaskUpdate(PlaceTask *t) {
    if (t->stage->shown) {
        PlaceDraw(t->place);
    }
}

/*
 * @routine 80003000 PictureRowsMake
 * WHAT IT DOES: Makes the two rows of pictures of a stage.
 * HOW: The second one named is made first and lies behind.
 * Entry: the stage, the near row's kind and speed, the far row's kind and speed. Exit: nothing.
 */
void PictureRowsMake(Stage *stage, u8 kind, s32 speed, u8 far_kind, s32 far_speed) {
    Row *row;

    row = TaskStart(PictureRowStart, 3, 0, 0);
    if (row != NULL) {
        row->stage = stage;
        row->kind = far_kind;
        row->speed = far_speed;
        row->state = 0;
    }
    row = TaskStart(PictureRowStart, 3, 0, 0);
    if (row != NULL) {
        row->stage = stage;
        row->kind = kind;
        row->speed = speed;
        row->state = 0;
    }
}

/*
 * @routine 800030B4 PictureRowStart
 * WHAT IT DOES: Starts a row of pictures.
 * HOW: Loads every file its kind names.
 * Entry: the task. Exit: nothing.
 */
void PictureRowStart(Row *row) {
    RowKind *kind;
    RomFile *files;
    s32 i;

    kind = &picture_row_kinds[row->kind];
    files = kind->files;
    TaskSetEnd(PictureRowEnd);
    row->x = row->y = 0;
    row->files = TaskGetBlock(kind->file_count * sizeof(void *));
    for (i = 0; i < kind->file_count; i++) {
        row->files[i] = LoadPacked(files[i].start, files[i].end, files[i].size);
    }
    TaskSetStep(PictureRowUpdate);
}

/*
 * @routine 80003184 PictureRowUpdate
 * WHAT IT DOES: Rolls a row of pictures as the camera turns and draws it.
 * HOW: State 0 only fills the four pictures in. Later the camera's turn times the row's speed says how far it has rolled; each 128 dots the next picture of the order comes in.
 * Entry: the task. Exit: nothing.
 */
void PictureRowUpdate(Row *row) {
    RowKind *kind;
    s32 i;
    s32 left;
    s32 x;
    s32 file;

    kind = &picture_row_kinds[row->kind];
    if (row->state == 0) {
        for (i = 0; i < ROW_PICTURES; i++) {
            TileMapInit(&row->pictures[i], row->files[i % kind->file_count]);
            row->pictures[i].window_width = 0x81;
            row->pictures[i].window_height = 0x81;
        }
        row->state = 1;
    } else {
        row->x = (row->stage->camera->turn >> 8) * (row->speed >> 8) >> 16;
        row->y = 68;
        for (i = 0; i < ROW_PICTURES; i++) {
            left = i * ROW_WIDTH;
            file = kind->order[(u32)(row->x + left) / ROW_WIDTH % kind->order_count];
            TileMapInit(&row->pictures[i], row->files[file % kind->file_count]);
            row->pictures[i].window_width = 0x81;
            row->pictures[i].window_height = 0x81;
            x = (~row->x & (ROW_WIDTH - 1)) - ROW_WIDTH;
            row->pictures[i].x = x + left;
            row->pictures[i].y = row->y;
            if (row->stage->shown && row->stage->place.shown) {
                DrawAdd(3, 2, TileMapDraw, &row->pictures[i]);
            }
        }
    }
}

/*
 * @routine 800033AC PictureRowEnd
 * WHAT IT DOES: Gives a row's memory back.
 * HOW: Frees every file and then the list of them.
 * Entry: the task. Exit: nothing.
 */
void PictureRowEnd(Row *row) {
    RowKind *kind;
    s32 i;

    kind = &picture_row_kinds[row->kind];
    for (i = 0; i < kind->file_count; i++) {
        row->files[i] = BlockFree(row->files[i]);
    }
    row->files = BlockFree(row->files);
}
