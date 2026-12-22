/* What stands behind and in front of a scene that tells the story: its place,
 * and rows of pictures that roll by as the camera turns. */
#include "sbk2.h"
#include "cutscene.h"

enum { ROW_PICTURES = 4, ROW_WIDTH = 128 };   /* so many cover the console's screen */

typedef struct RowKind {
    /* 0x00 */ PackedFile *files;
    /* 0x04 */ u8 *order;       /* which picture comes after which */
    /* 0x08 */ u8 file_count;
    /* 0x09 */ u8 order_count;
} RowKind; /* 0x0C */

/* the tasks */
typedef struct PlaceTask {
    /* 0x00 */ CutscenePlayer *stage;
    /* 0x04 */ Backdrop *place;
} PlaceTask;
TASK_FITS(PlaceTask);

/* one picture of a row: a wide window shows more of them than the console's four */
typedef struct RolledPicture {
    TileMap map;
    s32 number;              /* which one of the endless row it is */
} RolledPicture;

typedef struct PictureRow {
    /* 0x00 */ CutscenePlayer *stage;
    /* 0x04 */ const TileMapFile **files;
    /* 0x08 */ s32 speed;
    /* 0x0C */ s32 x;
    /* 0x10 */ s32 y;
    /* 0x14 */ RolledPicture *pictures;
    s32 room;                /* for how many there is room */
    /* 0xC4 */ u8 kind;
    /* 0xC5 */ s8 state;
} PictureRow;
TASK_FITS(PictureRow);

extern RowKind picture_row_kinds[];

/*
 * @routine 80002F80 PlaceDrawTaskMake
 * WHAT IT DOES: Makes the task that draws a stage's place.
 * HOW: Late in the order of tasks, so that all has moved by then.
 * Entry: the stage, its place. Exit: nothing.
 */
void PlaceDrawTaskMake(CutscenePlayer *stage, Backdrop *place) {
    PlaceTask *t;

    t = TaskStart(PlaceDrawTaskUpdate, 2, 0, 240);
    if (t != NULL) {
        t->stage = stage;
        t->place = place;
    }
}

/*
 * @routine 80002FD4 PlaceDrawTaskUpdate
 * WHAT IT DOES: Draws a stage's place in every tick.
 * HOW: Only while the stage is shown.
 * Entry: the task. Exit: nothing.
 */
void PlaceDrawTaskUpdate(PlaceTask *t) {
    if (t->stage->display) {
        PlaceDraw(t->place);
    }
}

/*
 * @routine 80003000 PictureRowsMake
 * WHAT IT DOES: Makes the two rows of pictures of a stage.
 * HOW: The second one named is made first and lies behind.
 * Entry: the stage, the near row's kind and speed, the far row's kind and speed. Exit: nothing.
 */
void PictureRowsMake(CutscenePlayer *stage, u8 kind, s32 speed, u8 far_kind, s32 far_speed) {
    PictureRow *row;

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
void PictureRowStart(PictureRow *row) {
    RowKind *kind;
    PackedFile *files;
    s32 i;

    kind = &picture_row_kinds[row->kind];
    files = kind->files;
    TaskSetEnd(PictureRowEnd);
    row->x = row->y = 0;
    row->pictures = NULL;
    row->room = 0;
    row->files = TaskGetBlock(kind->file_count * sizeof(void *));
    for (i = 0; i < kind->file_count; i++) {
        row->files[i] = LoadPacked(files[i].file);
    }
    TaskSetStep(PictureRowUpdate);
}

/*
 * @routine 80003184 PictureRowUpdate
 * WHAT IT DOES: Rolls a row of pictures as the camera turns and draws it.
 * HOW: State 0 only waits for a step. Later the camera's turn times the row's speed says how far it has rolled;
 *   each 128 dots the next picture of the order comes in.
 *   There are as many as reach from one edge of the window to the other. Each keeps its record while it is seen,
 *   so that it glides between the ticks.
 * Entry: the task. Exit: nothing.
 */
void PictureRowUpdate(PictureRow *row) {
    RowKind *kind;
    RolledPicture *picture;
    s32 first;
    s32 last;
    s32 count;
    s32 i;
    s32 number;
    s32 slot;
    s32 left;
    s32 x;
    s32 turn;
    s32 file;

    kind = &picture_row_kinds[row->kind];
    if (row->state == 0) {
        if (TickLast()) {
            row->state = 1;
        }
        return;
    }
    row->x = (row->stage->camera->x >> 8) * (row->speed >> 8) >> 16;
    row->y = 68;
    x = (~row->x & (ROW_WIDTH - 1)) - ROW_WIDTH;
    first = 0;
    while (x + first * ROW_WIDTH > ScreenLeft()) {
        first--;
    }
    last = ROW_PICTURES - 1;
    while (x + (last + 1) * ROW_WIDTH < ScreenRight()) {
        last++;
    }
    count = last - first + 1;
    if (count > row->room) {
        row->pictures = BlockFree(row->pictures);
        row->room = count + 1;
        row->pictures = TaskGetBlock(row->room * sizeof(RolledPicture));
    }
    for (i = first; i <= last; i++) {
        left = i * ROW_WIDTH;
        if (i >= 0) {
            turn = (u32)(row->x + left) / ROW_WIDTH % kind->order_count;
        } else {
            turn = ((s32)((u32)row->x / ROW_WIDTH % kind->order_count) + i) % kind->order_count;
            if (turn < 0) {
                turn += kind->order_count;
            }
        }
        file = kind->order[turn];
        number = (row->x >> 7) + i;
        slot = number % row->room;
        if (slot < 0) {
            slot += row->room;
        }
        picture = &row->pictures[slot];
        if (picture->number != number) {
            picture->number = number;
            DrawCut(&picture->map);
        }
        TileMapInit(&picture->map, row->files[file % kind->file_count]);
        picture->map.window_width = 0x81;
        picture->map.window_height = 0x81;
        picture->map.window_x = x + left;
        picture->map.window_y = row->y;
        if (row->stage->display && row->stage->set.shown) {
            DrawAdd(3, 2, TileMapDraw, &picture->map);
        }
    }
}

/*
 * @routine 800033AC PictureRowEnd
 * WHAT IT DOES: Gives a row's memory back.
 * HOW: Frees the pictures, every file and then the list of them.
 * Entry: the task. Exit: nothing.
 */
void PictureRowEnd(PictureRow *row) {
    RowKind *kind;
    s32 i;

    kind = &picture_row_kinds[row->kind];
    row->pictures = BlockFree(row->pictures);
    for (i = 0; i < kind->file_count; i++) {
        row->files[i] = BlockFree(row->files[i]);
    }
    row->files = BlockFree(row->files);
}
