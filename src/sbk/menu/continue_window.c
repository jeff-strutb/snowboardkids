/* The window that asks "CONTINUE?" with its two answers. */
#include "sbk.h"

#define FULL_SIZE 0x20          /* a tile's width and height at its own size */
#define BRIGHT 0x100
#define DIM 0x60
#define COLUMNS 14
#define ROWS 3

/* places in the table of loaded files */
#define SHEET_ANSWERS 36
#define SHEET_WINDOW 41

/* the window's frame, tile by tile */
enum {
    TOP_LEFT = 2,
    TOP,
    TOP_RIGHT,
    LEFT,
    RIGHT,
    BOTTOM_LEFT,
    BOTTOM,
    BOTTOM_RIGHT,
    MIDDLE = 11
};

/* the answers' tiles */
#define TILE_CURSOR 0x12
#define TILE_FIRST 0x17
#define TILE_SECOND 0x18

enum {
    WINDOW_STILL,
    WINDOW_ASKING,
    WINDOW_ANSWERED,
    WINDOW_CLOSED
};

typedef struct ContinueWindow {
    OBJECT_HEAD(ContinueWindow);
    s16 x;              /* 0x18 */
    s16 y;              /* 0x1A */
    s16 brightness;     /* 0x1C: the cursor's */
    u16 timer;          /* 0x1E */
    s32 cursor;         /* 0x20: 0 the first answer, 1 the second */
    u8 state;           /* 0x24 */
} ContinueWindow;

/* What the screen tells its window. */
typedef struct {
    u16 brightness;
    u8 state;
} ContinueOrder;

/* The running screen's own numbers. */
typedef struct {
    s32 pad00[6];
    s32 wait;           /* 0x18 */
    s32 choice;         /* 0x1C */
} Screen;

extern s16 loaded_blocks[];        /* which loaded file each kind of picture is */
extern ContinueOrder continue_order;
extern Screen *current_task;
extern u16 text_continue[];        /* "CONTINUE?" */
extern void *front_draw_list;        /* the list of things to draw */

void *MemoryAddress(s32 file);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 width, s32 height, s32 flip, s32 palette);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 tile, s32 width, s32 height, s32 flip, s32 brightness, s32 palette);
void TextDrawColour(s16 x, s16 y, u16 *text, s32 small, s32 brightness, s32 palette);
void DrawQueueAdd();
void ObjectSetUpdate();
void ObjectFree();

/*
 * @routine 8002FFD0 ContinueWindowDraw
 * WHAT IT DOES: Draws the "CONTINUE?" window, its two answers and the cursor.
 * HOW: Corners first, then the top and bottom edges column by column, then the
 *   middle row by row. The answer under the cursor is bright, the other dim.
 * Entry: self, the window. Exit: nothing.
 */
void ContinueWindowDraw(ContinueWindow *self) {
    void *sheet;
    s32 i;
    s32 j;
    s32 brightness;

    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDraw(self->x - 4, self->y - 4, sheet, TOP_LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDraw(self->x + 0xD4, self->y - 4, sheet, TOP_RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    for (i = 0; i < COLUMNS; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDraw(self->x + i * 16, self->y - 4, sheet, TOP, FULL_SIZE, FULL_SIZE, 0, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDraw(self->x + i * 16, self->y + 0x24, sheet, BOTTOM, FULL_SIZE, FULL_SIZE, 0, 0);
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDraw(self->x - 4, self->y + 0x24, sheet, BOTTOM_LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDraw(self->x + 0xD4, self->y + 0x24, sheet, BOTTOM_RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    for (i = 0; i < ROWS; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDraw(self->x - 4, self->y + i * 16, sheet, LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDraw(self->x + 0xD4, self->y + i * 16, sheet, RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
        for (j = 0; j < COLUMNS; j++) {
            sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
            SheetSpriteDraw(self->x + j * 16, self->y + i * 16, sheet, MIDDLE, FULL_SIZE, FULL_SIZE, 0, 0);
        }
    }
    TextDrawColour(self->x + 0x30, self->y, text_continue, 0, BRIGHT, 0);
    if (self->cursor == 0) {
        brightness = BRIGHT;
    } else {
        brightness = DIM;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0x4C, self->y + 0x10, sheet, TILE_FIRST, FULL_SIZE, FULL_SIZE, 0, brightness, 0);
    if (brightness == BRIGHT) {
        brightness = DIM;
    } else {
        brightness = BRIGHT;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0x4C, self->y + 0x20, sheet, TILE_SECOND, FULL_SIZE, FULL_SIZE, 0, brightness, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0x4C, self->y + self->cursor * 16 + 0x10, sheet, TILE_CURSOR, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
}

/*
 * @routine 8003048C ContinueWindowRun
 * WHAT IT DOES: Runs the "CONTINUE?" window: follows the screen's choice and
 *   makes the cursor glow while the player chooses.
 * HOW: Takes a new state from continue_order with its brightness. While asking, the
 *   brightness falls for 16 frames and rises for 16. State 3 removes the window.
 * Entry: self, the window. Exit: nothing.
 */
void ContinueWindowRun(ContinueWindow *self) {
    if (continue_order.state != self->state) {
        self->state = continue_order.state;
        self->brightness = continue_order.brightness;
    }
    switch (self->state) {
    case WINDOW_STILL:
        break;
    case WINDOW_ASKING:
        self->cursor = current_task->choice;
        if (self->timer < 16) {
            self->brightness -= 9;
        } else {
            self->brightness += 9;
        }
        self->timer = (self->timer + 1) & 0x1F;
        break;
    case WINDOW_ANSWERED:
        break;
    }
    if (self->state == WINDOW_CLOSED) {
        ObjectFree(self);
    } else {
        DrawQueueAdd(&front_draw_list, ContinueWindowDraw, self);
    }
}

/*
 * @routine 80030570 ContinueWindowInit
 * WHAT IT DOES: Sets the "CONTINUE?" window up.
 * HOW: Its place, the cursor on the first answer, full brightness.
 * Entry: self, the window. Exit: nothing.
 */
void ContinueWindowInit(ContinueWindow *self) {
    self->x = -0x70;
    self->y = -0x28;
    self->cursor = 0;
    self->state = WINDOW_STILL;
    self->brightness = BRIGHT;
    self->timer = 0;
    ObjectSetUpdate(self, ContinueWindowRun);
}
