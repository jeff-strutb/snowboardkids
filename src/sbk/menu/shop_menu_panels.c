/* The shop menu's pictures. The first stands in a frame and serves the first
 * two entries; the last drops over it when the cursor is on the way out. */
#include "sbk.h"

/* what a panel is doing; the first one has its own 0 */
enum { FIRST_COME_IN, GO_UP, GO_DOWN, REST, LEAVE, OUT, BOUNCE_UP, BOUNCE_DOWN };

/* what riders[0].menu_stage says of the menu */
#define MENU_CLOSING 1
#define MENU_CLOSED 2

#define PANEL_X (-8)
#define PANEL_Y (-0x48)     /* down, in sight */
#define PANEL_Y_UP (-0x140) /* up, out of sight */
#define PANEL_RIGHT 0xA0    /* a panel is cut off here */
#define PANEL_FOOT 0x49

/* the tiles of one panel's picture */
typedef struct {
    u16 body[16]; /* 4 by 4 */
    u16 right[2]; /* down the right side */
    u16 foot[2];  /* along the foot */
    u16 corner;
} PanelTiles; /* 0x2A */

typedef struct FirstPanel {
    OBJECT_HEAD(FirstPanel);
    s16 x;     /* 0x18 */
    s16 y;     /* 0x1A */
    s16 rest_x; /* 0x1C: where it stops; set and never read */
    s16 rest_y; /* 0x1E: set and never read */
    u16 panel; /* 0x20 */
    u8 state;  /* 0x22 */
    u8 timer;  /* 0x23 */
} FirstPanel;

typedef struct LastPanel {
    OBJECT_HEAD(LastPanel);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    u16 panel;  /* 0x1C */
    u16 bounce; /* 0x1E: how far it still bounces */
    u8 state;   /* 0x20 */
    u8 timer; /* 0x21: set and never read */
} LastPanel;

enum { SHEET_FRAME = 37, SHEET_SHOP = 39 };
enum { ENTRY_LEAVE = 2 }; /* the last entry: leave the shop */

extern s16 loaded_blocks[];  /* the pictures' sheets as loaded, by number */
extern s32 scene_signal;    /* how many panels are at rest this frame */
extern void *front_draw_list;  /* the frame's list of things to draw */
extern Object *menu_object_a; /* the cursor */
extern u8 shop_menu_choice;     /* the entry the cursor is on */
extern PanelTiles shop_menu_panel_tiles[2];

void ObjectFree();
void ObjectSetUpdate();
void DrawQueueAdd();
Object *ObjectMake();
void *MemoryAddress(s32 sheet);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 flash);
void SheetSpriteDrawFull(s16 x, s16 y, void *sheet, u16 tile, s32 flip, s32 bright);
void SheetSpriteDrawFullInWindow(s16 x, s16 y, void *sheet, u16 tile, s32 flip, s32 bright, s32 right, s32 foot);
void ShopMenuHelpBoxInit();
void ShopMenuCursorInit();
void ShopMenuWordsInit();
void ShopMenuTitleInit();
void ShopMenuMoneyInit();
void ShopMenuRiderInit();

/*
 * @routine 8002CAD4 ShopMenuFirstPanelDraw
 * WHAT IT DOES: Draws the shop menu's first panel: its picture and the frame
 *   round it.
 * HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
 *   the right side, two along the foot and a corner. The parts of the frame
 *   go round it, the straight ones eight to a side.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuFirstPanelDraw(FirstPanel *o) {
    s32 i;
    void *sheet;

    for (i = 0; i < 16; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
        SheetSpriteDrawFull(o->x + (i & 3) * 32, o->y + i / 4 * 32, sheet, shop_menu_panel_tiles[o->panel].body[i], 0, 0x100);
    }
    for (i = 0; i < 2; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
        SheetSpriteDrawFull(o->x + 0x80, o->y + i * 64, sheet, shop_menu_panel_tiles[o->panel].right[i], 0, 0x100);
        sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
        SheetSpriteDrawFull(o->x + i * 64, o->y + 0x80, sheet, shop_menu_panel_tiles[o->panel].foot[i], 0, 0x100);
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
    SheetSpriteDrawFull(o->x + 0x80, o->y + 0x80, sheet, shop_menu_panel_tiles[o->panel].corner, 0, 0x100);
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDraw(o->x - 4, o->y - 4, sheet, 0x33, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDraw(o->x - 4, o->y + 0x8C, sheet, 0x38, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDraw(o->x + 0x8C, o->y - 4, sheet, 0x35, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDraw(o->x + 0x8C, o->y + 0x8C, sheet, 0x3A, 0x20, 0x20, 0, 0);
    for (i = 0; i < 8; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDraw(o->x + i * 16 + 0xC, o->y - 4, sheet, 0x34, 0x20, 0x20, 0, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDraw(o->x + i * 16 + 0xC, o->y + 0x8C, sheet, 0x39, 0x20, 0x20, 0, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDraw(o->x - 4, o->y + i * 16 + 0xC, sheet, 0x36, 0x20, 0x20, 0, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDraw(o->x + 0x8C, o->y + i * 16 + 0xC, sheet, 0x37, 0x20, 0x20, 0, 0);
    }
}

/*
 * @routine 8002CFAC ShopMenuFirstPanelUpdate
 * WHAT IT DOES: Runs the panel of the first entry, the one with the frame,
 *   and makes the captions when it is in place.
 * HOW: Comes in from the right 0x20 a frame to x -8. As the cursor passes
 *   over its entry it would go up or down, but its number is 0, so it stays
 *   down. At rest it adds to the count that tells the menu everything is
 *   still. It leaves to the right, then marks the menu as closed and frees
 *   itself.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuFirstPanelUpdate(FirstPanel *o) {
    if (shop_menu_choice >= o->panel && o->state != FIRST_COME_IN && o->y != PANEL_Y) {
        o->state = GO_DOWN;
    } else if (shop_menu_choice < o->panel && o->state != FIRST_COME_IN && o->y != PANEL_Y_UP) {
        o->state = GO_UP;
    } else if (o->state != FIRST_COME_IN && o->state < LEAVE) {
        o->state = REST;
    }
    switch (o->state) {
    case FIRST_COME_IN:
        o->x -= 0x20;
        if (o->timer == 0) {
            ObjectMake(ShopMenuHelpBoxInit, 0, 0x63);
        }
        o->timer++;
        if (o->x <= PANEL_X) {
            o->x = PANEL_X;
            o->state = REST;
            ObjectMake(ShopMenuWordsInit, 0, 0x64);
            menu_object_a = ObjectMake(ShopMenuCursorInit, 0, 0x64);
            ObjectMake(ShopMenuTitleInit, 0, 0x64);
            ObjectMake(ShopMenuRiderInit, 0, 0x60);
            ObjectMake(ShopMenuMoneyInit, 0, 0x64);
        }
        break;
    case GO_UP:
        o->y -= 0x24;
        if (o->y <= PANEL_Y_UP) {
            o->y = PANEL_Y_UP;
            o->state = REST;
        }
        break;
    case GO_DOWN:
        o->y += 0x24;
        if (o->y >= PANEL_Y) {
            o->y = PANEL_Y;
            o->state = REST;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = OUT;
        }
        break;
    case OUT:
        riders[0].menu_stage = MENU_CLOSED;
        break;
    }
    if (o->state == OUT && riders[0].menu_stage == MENU_CLOSED) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopMenuFirstPanelDraw, o);
    }
}

/*
 * @routine 8002D294 ShopMenuFirstPanelInit
 * WHAT IT DOES: Starts the first entry's panel, right of the screen.
 * HOW: Sets the record and hands over to ShopMenuFirstPanelUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuFirstPanelInit(FirstPanel *o) {
    o->x = 0x94;
    o->y = PANEL_Y;
    o->rest_x = -8;
    o->rest_y = -0x74;
    o->panel = 0;
    o->timer = 0;
    o->state = FIRST_COME_IN;
    ObjectSetUpdate(o, ShopMenuFirstPanelUpdate);
}

/*
 * @routine 8002D2E4 ShopMenuMiddlePanelDraw
 * WHAT IT DOES: Draws the picture of a panel between the first and the last,
 *   which the shop does not have.
 * HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
 *   the right side, two along the foot and a corner. It is cut off at the
 *   edges of the first panel's place.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuMiddlePanelDraw(LastPanel *o) {
    s32 i;
    void *sheet;

    for (i = 0; i < 16; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + i / 4 * 32, sheet, shop_menu_panel_tiles[o->panel].body[i], 0, 0x100, PANEL_RIGHT, PANEL_FOOT);
    }
    for (i = 0; i < 2; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, sheet, shop_menu_panel_tiles[o->panel].right[i], 0, 0x100, PANEL_RIGHT, PANEL_FOOT);
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, sheet, shop_menu_panel_tiles[o->panel].foot[i], 0, 0x100, PANEL_RIGHT, PANEL_FOOT);
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, sheet, shop_menu_panel_tiles[o->panel].corner, 0, 0x100, PANEL_RIGHT, PANEL_FOOT);
}

/*
 * @routine 8002D558 ShopMenuMiddlePanelUpdate
 * WHAT IT DOES: Runs the panel of a later entry, which lies over the ones
 *   before it.
 * HOW: It is down while the cursor is on its entry or below it, else up out
 *   of sight, moving 0x24 a frame. At rest it adds to the count that tells
 *   the menu everything is still. When the menu closes it goes at once if it
 *   is up, else out to the right.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuMiddlePanelUpdate(LastPanel *o) {
    if (shop_menu_choice >= o->panel && o->y != PANEL_Y) {
        o->state = GO_DOWN;
    } else if (shop_menu_choice < o->panel && o->y != PANEL_Y_UP) {
        o->state = GO_UP;
    } else if (o->state < LEAVE) {
        o->state = REST;
    }
    switch (o->state) {
    case 0:
        break;
    case GO_UP:
        o->y -= 0x24;
        if (o->y <= PANEL_Y_UP) {
            o->y = PANEL_Y_UP;
            o->state = REST;
        }
        break;
    case GO_DOWN:
        o->y += 0x24;
        if (o->y >= PANEL_Y) {
            o->y = PANEL_Y;
            o->state = REST;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == MENU_CLOSING) {
            if (o->y == PANEL_Y_UP) {
                o->state = OUT;
            } else {
                o->state = LEAVE;
            }
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = OUT;
        }
        break;
    case OUT:
        break;
    }
    if (o->state == OUT) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopMenuMiddlePanelDraw, o);
    }
}

/*
 * @routine 8002D734 ShopMenuMiddlePanelInit
 * WHAT IT DOES: Starts a panel for the second entry, out of sight above.
 *   Nothing is known to reach it.
 * HOW: Sets the record and hands over to ShopMenuMiddlePanelUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuMiddlePanelInit(LastPanel *o) {
    o->x = PANEL_X;
    o->y = PANEL_Y_UP;
    o->panel = 1;
    o->timer = 0;
    o->state = 0;
    ObjectSetUpdate(o, ShopMenuMiddlePanelUpdate);
}

/*
 * @routine 8002D778 ShopMenuLeavePanelDraw
 * WHAT IT DOES: Draws the picture of the shop menu's last entry, the way out.
 * HOW: The picture is 144 dots square: 16 tiles of 32 dots, two halves down
 *   the right side, two along the foot and a corner. It is cut off at the
 *   edges of the first panel's place.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuLeavePanelDraw(LastPanel *o) {
    s32 i;
    void *sheet;

    for (i = 0; i < 16; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + i / 4 * 32, sheet, shop_menu_panel_tiles[o->panel - 1].body[i], 0, 0x100, PANEL_RIGHT, PANEL_FOOT);
    }
    for (i = 0; i < 2; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, sheet, shop_menu_panel_tiles[o->panel - 1].right[i], 0, 0x100, PANEL_RIGHT, PANEL_FOOT);
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, sheet, shop_menu_panel_tiles[o->panel - 1].foot[i], 0, 0x100, PANEL_RIGHT, PANEL_FOOT);
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, sheet, shop_menu_panel_tiles[o->panel - 1].corner, 0, 0x100, PANEL_RIGHT, PANEL_FOOT);
}

/*
 * @routine 8002D9EC ShopMenuLeavePanelUpdate
 * WHAT IT DOES: Runs the last entry's panel, a sign that drops and bounces.
 * HOW: Down only while the cursor is on the last entry. When it lands it
 *   jumps 8 up and back, then half as far each time until that is nothing.
 *   When the menu closes it goes right until x is 0x94 and is freed.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuLeavePanelUpdate(LastPanel *o) {
    if (shop_menu_choice == ENTRY_LEAVE && o->y != PANEL_Y && o->state < BOUNCE_UP) {
        o->state = GO_DOWN;
    } else if (shop_menu_choice != ENTRY_LEAVE && o->y != PANEL_Y_UP && o->state < BOUNCE_UP) {
        o->state = GO_UP;
    } else if (o->state < LEAVE) {
        o->state = REST;
    }
    switch (o->state) {
    case 0:
        break;
    case GO_UP:
        o->y -= 0x24;
        if (o->y <= PANEL_Y_UP) {
            o->y = PANEL_Y_UP;
            o->state = REST;
        }
        break;
    case GO_DOWN:
        o->y += 0x24;
        if (o->y >= PANEL_Y) {
            o->y = PANEL_Y;
            o->state = BOUNCE_UP;
            o->bounce = 8;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = OUT;
        }
        break;
    case OUT:
        o->x += 0x20;
        break;
    case BOUNCE_UP:
        o->y -= o->bounce;
        o->state = BOUNCE_DOWN;
        break;
    case BOUNCE_DOWN:
        o->y += o->bounce;
        o->bounce /= 2;
        if (o->bounce == 0) {
            o->state = REST;
        } else {
            o->state = BOUNCE_UP;
        }
        break;
    }
    if (o->state == OUT && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopMenuLeavePanelDraw, o);
    }
}

/*
 * @routine 8002DC14 ShopMenuLeavePanelInit
 * WHAT IT DOES: Starts the last entry's panel, out of sight above.
 * HOW: Sets the record and hands over to ShopMenuLeavePanelUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuLeavePanelInit(LastPanel *o) {
    o->x = PANEL_X;
    o->y = PANEL_Y_UP;
    o->panel = 2;
    o->timer = 0;
    o->state = 0;
    ObjectSetUpdate(o, ShopMenuLeavePanelUpdate);
}
