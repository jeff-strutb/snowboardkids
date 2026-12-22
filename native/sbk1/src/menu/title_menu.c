/* The title screen's background, its choices, and the mark beside them: the cartridge's three,
 * and under them the way to play over the network (net_menu.c). */
#include "menu.h"

#define FULL_SIZE 0x20          /* a tile's width and height at its own size */
#define BRIGHT 0x100
#define CHOICES 3
#define NETWORK_X (-0x38)

/* places in the table of loaded files */
#define SHEET_TITLE 33
#define SHEET_BACKDROP 37

/* the sheet's tiles */
#define TILE_MARK 3
#define TILE_CHOICE 4           /* each choice has two: chosen, then not chosen */
#define TILE_LINE_FIRST 10
#define TILE_LINE_SECOND 11

typedef struct Backdrop {
    OBJECT_HEAD(Backdrop);
    s16 columns;
    s16 rows;
    TileMap map;
} Backdrop;
OBJECT_FITS(Backdrop);

typedef struct TitleChoices {
    OBJECT_HEAD(TitleChoices);
    s16 x;
    s16 second_x; /* the second choice's place; set and never read */
    s16 y;
    s16 second_y; /* set and never read */
    u16 choice;
    u16 timer;          /* ticks */
    s16 glow;           /* kept up and not drawn with */
} TitleChoices;
OBJECT_FITS(TitleChoices);

typedef struct ChoiceMark {
    OBJECT_HEAD(ChoiceMark);
    s16 x;
    s16 y;
} ChoiceMark;
OBJECT_FITS(ChoiceMark);

extern u8 controller_count;           /* not 0 while the choices are on show */
extern MenuTask *current_task;

/*
 * WHAT IT DOES: How many choices the title has.
 * HOW: A game that is held to the cartridge's rate has the cartridge's three: a race over the
 *   network is run at 60.
 */
s32 TitleRows(void) {
    return tick_most == 60 ? CHOICES + 1 : CHOICES;
}

/*
 * WHAT IT DOES: The height of the first: with four they begin a row further up.
 */
s32 TitleRowsTop(void) {
    return TitleRows() == CHOICES ? 0x20 : 0x10;
}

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
 * WHAT IT DOES: Has the title screen's background drawn each tick.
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
 * WHAT IT DOES: Draws the title screen's choices and the lines that are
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
        if (TitleRows() > CHOICES) {
            /* (its word is not among the tiles: it is written with the game's letters) */
            NetTextDraw(NETWORK_X, self->y + CHOICES * 16, "NETWORK", 0, self->choice == CHOICES ? BRIGHT : 0x60, self->choice == CHOICES ? NET_COLOUR_TITLE_ON : NET_COLOUR_TITLE_OFF);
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
 * HOW: Also keeps a glow that starts anew with each choice, falls for 16 of the
 *   console's frames and rises for 16; the drawing does not use it.
 * Entry: self, the choices. Exit: nothing.
 */
void TitleChoicesRun(TitleChoices *self) {
    if (self->choice != current_task->cursor) {
        self->glow = BRIGHT;
        self->timer = 0;
        self->choice = current_task->cursor;
    }
    if (self->timer < TICKS(16)) {
        self->glow -= TickStep(9);
    } else {
        self->glow += TickStep(9);
    }
    self->timer = (self->timer + 1) % TICKS(32);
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
    self->y = TitleRowsTop();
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
 * HOW: 16 down for each choice; the second one is wider, so the mark stands 8
 *   further left there, and the fourth wider still.
 * Entry: self, the mark. Exit: nothing.
 */
void TitleMarkRun(ChoiceMark *self) {
    if (current_task->cursor == CHOICES) {
        self->x = NETWORK_X - 24;
    } else if (current_task->cursor != 1) {
        self->x = -0x34;
    } else {
        self->x = -0x3C;
    }
    self->y = current_task->cursor * 16 + TitleRowsTop();
    DrawQueueAdd(&front_draw_list, TitleMarkDraw, self);
}

/*
 * @routine 80032A50 TitleMarkInit
 * WHAT IT DOES: Sets the mark up beside the first choice.
 * HOW: Only its height; the rest is set each tick.
 * Entry: self, the mark. Exit: nothing.
 */
void TitleMarkInit(ChoiceMark *self) {
    self->y = TitleRowsTop();
    ObjectSetUpdate(self, TitleMarkRun);
}
