/* The title screen's background, its three choices, and the mark beside them. */
#include "sbk.h"

#define FULL_SIZE 0x20          /* a tile's width and height at its own size */
#define BRIGHT 0x100
#define CHOICES 3

/* places in the table of loaded files */
#define SHEET_TITLE 33
#define SHEET_BACKDROP 37

/* the sheet's tiles */
#define TILE_MARK 3
#define TILE_CHOICE 4           /* each choice has two: chosen, then not chosen */
#define TILE_LINE_FIRST 10
#define TILE_LINE_SECOND 11

/* A picture laid out in tiles, as TileMapOpen sets it up. */
typedef struct {
    s16 x;              /* 0x00 */
    s16 y;              /* 0x02 */
    s16 tile_width;     /* 0x04 */
    s16 tile_height;    /* 0x06 */
    s16 columns;        /* 0x08 */
    s16 rows;           /* 0x0A */
    s16 window_x;           /* 0x0C: the part of the screen it may fill */
    s16 window_y;            /* 0x0E */
    s16 window_width;          /* 0x10 */
    s16 window_height;         /* 0x12 */
    void *texels;
    void *map;
    void *tiles;
    void *palettes;
    s16 unread;
} TileMap; /* 0x28 */

typedef struct Backdrop {
    OBJECT_HEAD(Backdrop);
    s16 columns;        /* 0x18 */
    s16 rows;           /* 0x1A */
    TileMap map;        /* 0x1C */
} Backdrop;

typedef struct TitleChoices {
    OBJECT_HEAD(TitleChoices);
    s16 x;              /* 0x18 */
    s16 second_x; /* 0x1A: the second choice's place; set and never read */
    s16 y;              /* 0x1C */
    s16 second_y; /* 0x1E: set and never read */
    u16 choice;         /* 0x20 */
    u16 timer;          /* 0x22 */
    s16 glow;           /* 0x24: kept up and not drawn with */
} TitleChoices;

typedef struct ChoiceMark {
    OBJECT_HEAD(ChoiceMark);
    s16 x;              /* 0x18 */
    s16 y;              /* 0x1A */
} ChoiceMark;

/* The running screen's own numbers. */
typedef struct {
    s32 pad00[6];
    s32 wait;           /* 0x18 */
    s32 choice;         /* 0x1C */
} Screen;

extern s16 loaded_blocks[];        /* which loaded file each kind of picture is */
extern u8 controller_count;           /* not 0 while the choices are on show */
extern Screen *current_task;
extern void *front_draw_list;        /* the list of things to draw */

void *MemoryAddress(s32 file);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 width, s32 height, s32 flip, s32 palette);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 tile, s32 width, s32 height, s32 flip, s32 brightness, s32 palette);
void TileMapDraw(TileMap *map, u8 solid, s16 columns, s16 rows);
void AsciiTextDraw(s16 x, s16 y, char *text, u16 palette, s32 brightness);
void TileMapOpen(TileMap *map, void *file);
void DrawQueueAdd();
void ObjectSetUpdate();

/*
 * @routine 80032620 TitleBackdropDraw
 * WHAT IT DOES: Draws the title screen's background.
 * HOW: Hands its tiles to TileMapDraw.
 * Entry: self, the background. Exit: nothing.
 */
void TitleBackdropDraw(Backdrop *self) {
    TileMapDraw(&self->map, 1, self->columns, self->rows);
}

/*
 * @routine 80032654 TitleBackdropRun
 * WHAT IT DOES: Has the title screen's background drawn each frame.
 * HOW: Puts it on the drawing list.
 * Entry: self, the background. Exit: nothing.
 */
void TitleBackdropRun(Backdrop *self) {
    DrawQueueAdd(&front_draw_list, TitleBackdropDraw, self);
}

/*
 * @routine 80032684 TitleBackdropInit
 * WHAT IT DOES: Sets the title screen's background up.
 * HOW: Reads the loaded picture's layout and moves it 16 across and down.
 * Entry: self, the background. Exit: nothing.
 */
void TitleBackdropInit(Backdrop *self) {
    TileMapOpen(&self->map, MemoryAddress(loaded_blocks[SHEET_BACKDROP]));
    self->map.x = 16;
    self->map.y = 16;
    self->columns = self->map.columns;
    self->rows = self->map.rows;
    ObjectSetUpdate(self, TitleBackdropRun);
}

/*
 * @routine 800326EC TitleChoicesDraw
 * WHAT IT DOES: Draws the title screen's three choices and the lines that are
 *   always there: two pictures at the bottom and the "TM" of the logo.
 * HOW: Each choice has a tile and a palette for chosen and one for not chosen.
 *   They are left out while controller_count is 0.
 * Entry: self, the choices. Exit: nothing.
 */
void TitleChoicesDraw(TitleChoices *self) {
    void *sheet;
    u32 i;
    u16 tile;
    s32 palette;

    if (controller_count != 0) {
        for (i = 0; i < CHOICES; i++) {
            if (i == self->choice) {
                tile = i * 2 + TILE_CHOICE;
                palette = 2;
            } else {
                tile = i * 2 + TILE_CHOICE + 1;
                palette = 3;
            }
            sheet = MemoryAddress(loaded_blocks[SHEET_TITLE]);
            SheetSpriteDrawLit(self->x, self->y + i * 16, sheet, tile, FULL_SIZE, FULL_SIZE, 0, BRIGHT, palette + 1);
        }
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_TITLE]);
    SheetSpriteDraw(-0x48, 0x4F, sheet, TILE_LINE_FIRST, FULL_SIZE, FULL_SIZE, 0, 0);
    AsciiTextDraw(0x68, -0x1A, "TM", 0, BRIGHT);
    sheet = MemoryAddress(loaded_blocks[SHEET_TITLE]);
    SheetSpriteDraw(-0x48, 0x5A, sheet, TILE_LINE_SECOND, FULL_SIZE, FULL_SIZE, 0, 0);
}

/*
 * @routine 8003288C TitleChoicesRun
 * WHAT IT DOES: Runs the title screen's choices: follows the screen's choice.
 * HOW: Also keeps a glow that starts anew with each choice, falls for 16 frames
 *   and rises for 16; the drawing does not use it.
 * Entry: self, the choices. Exit: nothing.
 */
void TitleChoicesRun(TitleChoices *self) {
    if (self->choice != current_task->choice) {
        self->glow = BRIGHT;
        self->timer = 0;
        self->choice = current_task->choice;
    }
    if (self->timer < 16) {
        self->glow -= 9;
    } else {
        self->glow += 9;
    }
    self->timer = (self->timer + 1) & 0x1F;
    DrawQueueAdd(&front_draw_list, TitleChoicesDraw, self);
}

/*
 * @routine 80032934 TitleChoicesInit
 * WHAT IT DOES: Sets the title screen's choices up.
 * HOW: Their place, the first one chosen, full brightness.
 * Entry: self, the choices. Exit: nothing.
 */
void TitleChoicesInit(TitleChoices *self) {
    self->x = -0x2C;
    self->second_x = -0x2C;
    self->y = 0x20;
    self->second_y = 0x30;
    self->choice = 0;
    self->timer = 0;
    self->glow = BRIGHT;
    ObjectSetUpdate(self, TitleChoicesRun);
}

/*
 * @routine 80032984 TitleMarkDraw
 * WHAT IT DOES: Draws the mark beside the title screen's choice.
 * HOW: One tile of the title's sheet.
 * Entry: self, the mark. Exit: nothing.
 */
void TitleMarkDraw(ChoiceMark *self) {
    void *sheet;

    sheet = MemoryAddress(loaded_blocks[SHEET_TITLE]);
    SheetSpriteDraw(self->x, self->y, sheet, TILE_MARK, FULL_SIZE, FULL_SIZE, 0, 0);
}

/*
 * @routine 800329E0 TitleMarkRun
 * WHAT IT DOES: Runs the mark: keeps it beside the choice.
 * HOW: 16 down for each choice; the middle one is wider, so the mark stands 8
 *   further left there.
 * Entry: self, the mark. Exit: nothing.
 */
void TitleMarkRun(ChoiceMark *self) {
    if (current_task->choice != 1) {
        self->x = -0x34;
    } else {
        self->x = -0x3C;
    }
    self->y = current_task->choice * 16 + 0x20;
    DrawQueueAdd(&front_draw_list, TitleMarkDraw, self);
}

/*
 * @routine 80032A50 TitleMarkInit
 * WHAT IT DOES: Sets the mark up beside the first choice.
 * HOW: Only its height; the rest is set each frame.
 * Entry: self, the mark. Exit: nothing.
 */
void TitleMarkInit(ChoiceMark *self) {
    self->y = 0x20;
    ObjectSetUpdate(self, TitleMarkRun);
}
