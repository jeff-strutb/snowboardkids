/* Three pictures that fade in one after another in a row, stay, and fade out
 * together. */
#include "sbk2.h"

/* What the row and its maker share. */
typedef struct Row {
    /* 0x0 */ s8 ended;     /* the row is gone */
    /* 0x1 */ s8 shown;     /* how many pictures there are */
    /* 0x2 */ s8 left;      /* how many are still to come */
    /* 0x3 */ s8 leaving;   /* tells the pictures to fade out */
} Row;

typedef struct Sprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 picture;
    /* 0x0A */ s16 scale_x;   /* 0x400 for 1 */
    /* 0x0C */ s16 scale_y;
    /* 0x0E */ s16 turn;
    /* 0x10 */ s16 light;
    /* 0x12 */ s8 flip_x;
    /* 0x13 */ s8 flip_y;
    /* 0x14 */ u8 alpha;
} Sprite; /* 0x18 */

typedef struct RowPicture {
    /* 0x00 */ Row *row;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s32 alpha;     /* 0 to 0xFF0000 */
    /* 0x0C */ s16 place;     /* 0 to 2 */
    /* 0x10 */ Sprite sprite;
} RowPicture;

typedef struct RowTask {
    /* 0x0 */ Row *row;
    /* 0x4 */ void *sheet;
    /* 0x8 */ s16 wait;
} RowTask;

extern s8 fading_row_pictures[];   /* the picture of each place */
extern u8 fading_row_sheet_rom[];   /* the sheet in the ROM */
extern u8 fading_row_sheet_rom_end[];

void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void TaskEnd(void);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *work);
void SheetSpriteDrawScaledFaded();

void FadingRowSetUp(RowTask *task);
void FadingRowRun(RowTask *task);
void FadingRowEnd(RowTask *task);
void FadingRowPictureLeave(RowPicture *task);
void FadingRowPictureShow(RowPicture *task);
void FadingRowPictureEnd(RowPicture *task);

/*
 * @routine 860B9020 FadingRowStart
 * WHAT IT DOES: Starts the row of three pictures.
 * HOW: Clears the shared record, sets three to come and makes the task that brings them.
 * Entry: the shared record. Exit: nothing.
 */
void FadingRowStart(Row *row) {
    RowTask *task;

    row->ended = 0;
    row->shown = 0;
    row->left = 3;
    row->leaving = 0;
    task = TaskStart(FadingRowSetUp, 0, 0, 0);
    if (task != NULL) {
        task->row = row;
    }
}

/*
 * @routine 860B9074 FadingRowSheetLoad
 * WHAT IT DOES: Loads the pictures' sheet.
 * HOW: Asks for it from the ROM; its full size is 0x658 bytes.
 * Entry: where to keep it. Exit: nothing.
 */
void FadingRowSheetLoad(void **sheet) {
    *sheet = LoadPacked(fading_row_sheet_rom, fading_row_sheet_rom_end, 0x658);
}

/*
 * @routine 860B90B0 FadingRowSheetFree
 * WHAT IT DOES: Gives the pictures' sheet back.
 * HOW: Frees it and clears its place.
 * Entry: where it is kept. Exit: nothing.
 */
void FadingRowSheetFree(void **sheet) {
    *sheet = BlockFree(*sheet);
}

/*
 * @routine 860B90DC FadingRowPictureSetUp
 * WHAT IT DOES: Sets up one picture of the row.
 * HOW: The places are 32 dots apart, the middle one in the middle; it starts unseen.
 * Entry: the task. Exit: nothing.
 */
void FadingRowPictureSetUp(RowPicture *task) {
    TaskSetEnd(FadingRowPictureEnd);
    FadingRowSheetLoad(&task->sheet);
    task->sprite.x = (task->place - 1) * 32;
    task->sprite.y = 0;
    task->sprite.sheet = task->sheet;
    task->sprite.picture = fading_row_pictures[task->place];
    task->sprite.scale_x = task->sprite.scale_y = 0x400;
    task->sprite.turn = 0;
    task->sprite.light = 0xFF;
    task->sprite.flip_x = 0;
    task->sprite.flip_y = 0;
    task->sprite.alpha = 0;
    task->alpha = 0;
    TaskSetStep(FadingRowPictureShow);
}

/*
 * @routine 860B9180 FadingRowPictureLeave
 * WHAT IT DOES: Fades a picture of the row out.
 * HOW: Takes 10 of 255 a frame and ends once it is unseen.
 * Entry: the task. Exit: nothing.
 */
void FadingRowPictureLeave(RowPicture *task) {
    if (task->alpha <= 0) {
        TaskEnd();
    } else {
        task->alpha -= 0xA0000;
        if (task->alpha < 0) {
            task->alpha = 0;
        }
        task->sprite.alpha = task->alpha >> 16;
        DrawAdd(1, 0, SheetSpriteDrawScaledFaded, &task->sprite);
    }
}

/*
 * @routine 860B91E4 FadingRowPictureShow
 * WHAT IT DOES: Fades a picture of the row in and keeps it until the row leaves.
 * HOW: Adds 10 of 255 a frame; when the shared record says so, it fades out from the next frame on.
 * Entry: the task. Exit: nothing.
 */
void FadingRowPictureShow(RowPicture *task) {
    if (task->row->leaving == 1) {
        TaskSetStep(FadingRowPictureLeave);
    }
    task->alpha += 0xA0000;
    if (task->alpha > 0xFF0000) {
        task->alpha = 0xFF0000;
    }
    task->sprite.alpha = task->alpha >> 16;
    DrawAdd(1, 0, SheetSpriteDrawScaledFaded, &task->sprite);
}

/*
 * @routine 860B9264 FadingRowPictureEnd
 * WHAT IT DOES: Ends a picture of the row.
 * HOW: Counts it out and gives its sheet back.
 * Entry: the task. Exit: nothing.
 */
void FadingRowPictureEnd(RowPicture *task) {
    task->row->shown--;
    FadingRowSheetFree(&task->sheet);
}

/*
 * @routine 860B9290 FadingRowSetUp
 * WHAT IT DOES: Sets up the task that brings the pictures.
 * HOW: Loads the sheet beforehand, so that it is there for all three.
 * Entry: the task. Exit: nothing.
 */
void FadingRowSetUp(RowTask *task) {
    FadingRowSheetLoad(&task->sheet);
    task->wait = 0;
    TaskSetEnd(FadingRowEnd);
    TaskSetStep(FadingRowRun);
}

/*
 * @routine 860B92D4 FadingRowRun
 * WHAT IT DOES: Brings the pictures one by one and sends them away again.
 * HOW: One every 20 frames; 120 frames after the last it lets them fade, and ends when all are gone.
 * Entry: the task. Exit: nothing.
 */
void FadingRowRun(RowTask *task) {
    RowPicture *picture;

    if (task->row->left == 0) {
        if (task->wait == 0) {
            task->row->leaving = 1;
            if (task->row->shown == 0) {
                task->row->ended = 1;
                TaskEnd();
            }
        } else {
            task->wait--;
        }
    } else {
        if (task->wait == 0) {
            picture = TaskStart(FadingRowPictureSetUp, 0, 0, 0);
            if (picture != NULL) {
                picture->row = task->row;
                picture->place = 3 - task->row->left;
                task->row->shown++;
            }
            task->row->left--;
            if (task->row->left != 0) {
                task->wait = 20;
            } else {
                task->wait = 120;
            }
        } else {
            task->wait--;
        }
    }
}

/*
 * @routine 860B93CC FadingRowEnd
 * WHAT IT DOES: Ends the task that brought the pictures.
 * HOW: Gives its sheet back.
 * Entry: the task. Exit: nothing.
 */
void FadingRowEnd(RowTask *task) {
    FadingRowSheetFree(&task->sheet);
}
