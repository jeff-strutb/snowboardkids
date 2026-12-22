/* Changing a board's colour in the shop: two pages of seven colours and the
 * three entries under them, and the picture of the chosen colour. */
#include "sbk.h"

#define FULL_BRIGHT 0x100
#define COLORS 7        /* on a page */
#define PAGES 2
#define ENTRIES 10      /* the colours and three more */
#define LIST_X_OUT (-0x118)

/* codes in a text */
#define CODE_BLANK 0xFFFE
#define CODE_END 0xFFFF

enum { SHEET_COLORS = 13, SHEET_FRAME = 37, SHEET_SHOP = 39 };

/* what current_task says of the menu */
enum { MODE_BACK = 3, MODE_TAKEN = 9 };

enum { LIST_COME_IN, LIST_FADE_IN, LIST_CHOOSE, LIST_PAGE_OUT, LIST_PAGE_IN, LIST_LEAVE, LIST_RESET, LIST_GONE };
enum { PICTURE_COME_IN, PICTURE_STAND, PICTURE_LEAVE, PICTURE_OUT, PICTURE_GONE };

/* the menu's own numbers */
typedef struct {
    u8 pad00[0x1C];
    s32 answer; /* 0x1C: 0 yes, 1 no; 2 more when it was given */
    s32 mode;   /* 0x20 */
} MenuData;

typedef struct ColorList {
    OBJECT_HEAD(ColorList);
    s16 x[ENTRIES]; /* 0x18 */
    s16 y;          /* 0x2C: the first entry's */
    s16 stop_x;     /* 0x2E */
    s16 bright;     /* 0x30: the cursor's */
    u16 phase;      /* 0x32: of its glow */
    u16 timer;      /* 0x34 */
    u16 count;      /* 0x36: entries that have started to come in */
    u8 state;       /* 0x38 */
} ColorList;

typedef struct ColorPicture {
    OBJECT_HEAD(ColorPicture);
    s16 x;    /* 0x18 */
    s16 y;    /* 0x1A */
    u8 state; /* 0x1C */
} ColorPicture;

extern u8 shop_color_list_state;     /* the list's state, shared with the menu */
extern u8 shop_color_cursor;     /* the entry the cursor is on */
extern u8 shop_color_page;     /* the page */
extern u8 shop_color_cursor_hidden;     /* the cursor is hidden */
extern s16 loaded_blocks[];  /* the pictures' sheets as loaded, by number */
extern MenuData *current_task;
extern void *front_draw_list;  /* the frame's list of things to draw */
extern u16 shop_page_colors[PAGES * COLORS]; /* the colours as they lie on the pages */
extern u16 shop_color_entry_pictures[PAGES * COLORS]; /* the pictures of their entries */

void ObjectFree();
void ObjectSetUpdate();
void DrawQueueAdd();
Object *ObjectMake();
void *MemoryAddress(s32 sheet);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 flash);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 bright, s32 palette);
void SheetSpriteDrawPart(s16 x, s16 y, void *sheet, u16 tile, s32 left, s32 top, s32 width, s32 height, s32 scale_x, s32 scale_y);
void TextDraw(s16 x, s16 y, u16 *text, s32 small, s32 bright);
void ShopColorPictureInit();

/*
 * @routine 8002EFFC ShopColorListDraw
 * WHAT IT DOES: Draws the list of colours: seven entries with their numbers,
 *   the three under them, and the cursor.
 * HOW: The numbers run on over the pages, 1 to 14, with a blank for a missing
 *   ten. The entries are 19 dots apart. The cursor follows the first entry
 *   instead of the place where the list stops once the list leaves.
 * Entry: o, the object. Exit: nothing.
 */
void ShopColorListDraw(Object *arg) {
    ColorList *o = (ColorList *)arg;
    s32 i;
    s32 tens;
    s32 x;
    u16 text[4];
    void *sheet;

    for (i = 0; i < COLORS; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
        SheetSpriteDraw(o->x[i], o->y + i * 19, sheet, shop_color_entry_pictures[i + shop_color_page * COLORS], 0x20, 0x20, 0, 0);
        tens = (shop_color_page * COLORS + i + 1) / 10;
        if (tens == 0) {
            text[0] = CODE_BLANK;
        } else {
            text[0] = tens;
        }
        text[1] = (shop_color_page * COLORS + i + 1) % 10;
        text[2] = CODE_END;
        TextDraw(o->x[i] - 0x12, o->y + i * 19, text, 1, FULL_BRIGHT);
    }
    for (i = COLORS; i < ENTRIES; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
        SheetSpriteDraw(o->x[i], o->y + i * 19, sheet, i, 0x20, 0x20, 0, 0);
    }
    if (o->state != LIST_COME_IN && shop_color_cursor_hidden == 0) {
        if (o->state < LIST_LEAVE) {
            x = o->stop_x;
        } else {
            x = o->x[0];
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDrawLit(x, o->y + shop_color_cursor * 19, sheet, 0x12, 0x20, 0x20, 0, o->bright, 0);
    }
}

/*
 * @routine 8002F2C8 ShopColorListUpdate
 * WHAT IT DOES: Runs the list of colours: in, the cursor, turning the page,
 *   out.
 * HOW: Its state is kept in a global too, which the menu sets; a change there
 *   is taken over first. The entries come in one after the other, every
 *   second frame, and the tenth brings the picture of the colour with it. To
 *   turn the page the seven colours go out to the left, the page changes, and
 *   they come back.
 * Entry: o, the object. Exit: nothing.
 */
void ShopColorListUpdate(Object *arg) {
    ColorList *o = (ColorList *)arg;
    s32 i;
    s32 moved;
    s32 j;

    if (shop_color_list_state != o->state) {
        o->state = shop_color_list_state;
    }
    if ((current_task->mode == MODE_BACK || current_task->mode == MODE_TAKEN) && o->state < LIST_LEAVE) {
        o->state = LIST_LEAVE;
        o->bright = FULL_BRIGHT;
    }
    switch (o->state) {
    case LIST_COME_IN:
        moved = 0;
        for (i = 0; i < o->count; i++) {
            if (o->x[i] < o->stop_x) {
                o->x[i] += 0x10;
                moved++;
                if (o->x[i] >= o->stop_x) {
                    o->x[i] = o->stop_x;
                }
            }
        }
        o->timer++;
        if ((o->timer & 1) == 0 && o->count < ENTRIES) {
            o->count++;
            if (o->count == ENTRIES) {
                ObjectMake(ShopColorPictureInit, 0, 0x63);
            }
        }
        if (moved == 0) {
            o->state = LIST_FADE_IN;
        }
        break;
    case LIST_FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = LIST_CHOOSE;
        }
        break;
    case LIST_CHOOSE:
        break;
    case LIST_PAGE_OUT:
        for (j = 0; j < COLORS; j++) {
            o->x[j] -= 0x20;
            if (o->x[j] <= LIST_X_OUT) {
                o->x[j] = LIST_X_OUT;
            }
        }
        if (o->x[0] == LIST_X_OUT) {
            o->state = LIST_PAGE_IN;
            shop_color_page = (shop_color_page + 1) % PAGES;
        }
        break;
    case LIST_PAGE_IN:
        for (j = 0; j < COLORS; j++) {
            o->x[j] += 0x20;
            if (o->x[j] >= o->stop_x) {
                o->x[j] = o->stop_x;
            }
        }
        if (o->x[0] == o->stop_x) {
            o->state = LIST_CHOOSE;
        }
        break;
    case LIST_LEAVE:
        for (j = 0; j < ENTRIES; j++) {
            o->x[j] -= 0x20;
        }
        if (o->x[0] <= LIST_X_OUT) {
            o->state = LIST_GONE;
        }
        break;
    case LIST_RESET:
        o->bright = FULL_BRIGHT;
        o->phase = 0;
        break;
    case LIST_GONE:
        break;
    }
    if (o->state >= LIST_CHOOSE && o->state < LIST_LEAVE) {
        if (o->phase < 0x10) {
            o->bright -= 9;
        } else {
            o->bright += 9;
        }
        o->phase = (o->phase + 1) & 0x1F;
    }
    shop_color_list_state = o->state;
    if (o->state == LIST_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopColorListDraw, o);
    }
}

/*
 * @routine 8002F854 ShopColorListInit
 * WHAT IT DOES: Starts the list of colours, all left of the screen.
 * HOW: Sets the record and hands over to ShopColorListUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopColorListInit(ColorList *o) {
    s32 i;

    for (i = 0; i < ENTRIES; i++) {
        o->x[i] = -0xFC;
    }
    o->stop_x = -0x7C;
    o->y = -0x5C;
    o->phase = 0;
    o->timer = 0;
    o->count = 1;
    o->bright = 0;
    o->state = LIST_COME_IN;
    ObjectSetUpdate(o, ShopColorListUpdate);
}

/*
 * @routine 8002F8DC ShopColorPictureDraw
 * WHAT IT DOES: Draws the picture of the colour the cursor is on, in its
 *   frame.
 * HOW: The picture is 128 by 28 dots, drawn as two halves; below the colours
 *   the last one of the page stays. The right half of the frame is mirrored.
 * Entry: o, the object. Exit: nothing.
 */
void ShopColorPictureDraw(ColorPicture *o) {
    void *sheet;
    u16 tile;

    if (shop_color_cursor < COLORS) {
        tile = shop_page_colors[shop_color_page * COLORS + shop_color_cursor];
    } else {
        tile = shop_page_colors[shop_color_page * COLORS + COLORS - 1];
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_COLORS]);
    SheetSpriteDrawPart(o->x, o->y, sheet, tile, 0, 0, 0x40, 0x1C, 0x20, 0x20);
    sheet = MemoryAddress(loaded_blocks[SHEET_COLORS]);
    SheetSpriteDrawPart(o->x + 0x40, o->y, sheet, tile, 0, 0x1C, 0x40, 0x1C, 0x20, 0x20);
    sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
    SheetSpriteDraw(o->x - 4, o->y - 1, sheet, 0xA, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
    SheetSpriteDraw(o->x + 0x3C, o->y - 1, sheet, 0xB, 0x20, 0x20, 1, 0);
}

/*
 * @routine 8002FAB8 ShopColorPictureUpdate
 * WHAT IT DOES: Moves the colour's picture in from the right and out again.
 * HOW: To x 4, 0x20 a frame. Leaves when a colour was taken or the player
 *   goes back; out of sight it stays one frame more, then is freed.
 * Entry: o, the object. Exit: nothing.
 */
void ShopColorPictureUpdate(ColorPicture *o) {
    if (current_task->mode == MODE_BACK || current_task->mode == MODE_TAKEN) {
        o->state = PICTURE_LEAVE;
    }
    switch (o->state) {
    case PICTURE_COME_IN:
        o->x -= 0x20;
        if (o->x <= 4) {
            o->x = 4;
            o->state = PICTURE_STAND;
        }
        break;
    case PICTURE_STAND:
        break;
    case PICTURE_LEAVE:
        o->x += 0x20;
        if (o->x >= 0x90) {
            o->state = PICTURE_OUT;
        }
        break;
    case PICTURE_OUT:
        o->state = PICTURE_GONE;
        break;
    }
    if (o->state == PICTURE_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopColorPictureDraw, o);
    }
}

/*
 * @routine 8002FBC8 ShopColorPictureInit
 * WHAT IT DOES: Starts the colour's picture, right of the screen.
 * HOW: Sets the record and hands over to ShopColorPictureUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopColorPictureInit(ColorPicture *o) {
    o->x = 0x90;
    o->y = 0x44;
    o->state = PICTURE_COME_IN;
    ObjectSetUpdate(o, ShopColorPictureUpdate);
}
