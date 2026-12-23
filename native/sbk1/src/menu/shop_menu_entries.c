/* The board shop's menu (buy a board, change its colour, leave): its column of
 * entries and the box under them for the help text. */
#include "sbk.h"

enum { COME_IN, WAIT, LEAVE, GONE };

#define MENU_CLOSING 1 /* what riders[0].menu_stage says when the menu closes */
#define ENTRY_PLACES 5
#define ENTRY_X (-0x7C)      /* where an entry stops */
#define ENTRY_X_OUT (-0x104) /* off the screen */
#define BOX_X (-0x88)

typedef struct MenuEntries {
    OBJECT_HEAD(MenuEntries);
    s16 x[ENTRY_PLACES];
    s16 y;               /* the first entry's, the others below it */
    u8 state;
    u8 timer;
    u8 count;            /* entries that have started to come in */
} MenuEntries;
OBJECT_FITS(MenuEntries);

typedef struct HelpBox {
    OBJECT_HEAD(HelpBox);
    s16 x;
    s16 y;
    u8 state;
} HelpBox;
OBJECT_FITS(HelpBox);

enum { SHEET_FRAME = 37, SHEET_SHOP = 39 };

extern u8 choice_blink;     /* ticks since the pick, 0 before it */
extern u8 menu_cancelled;     /* the menu is being left without a pick */
extern u8 shop_welcome_said;    /* the shop has said welcome */
extern u8 shop_greeting_due;    /* 1: its second greeting is due */
extern u8 shop_menu_choice;     /* the entry the cursor is on */
extern s32 scene_signal;    /* how many pictures or panels are at rest this frame */

/*
 * @routine 8002C4E0 ShopMenuEntriesDraw
 * WHAT IT DOES: Draws the menu's entries, the chosen one flashing after it
 *   was picked.
 * HOW: One picture for each entry that has come in. The chosen
 *   one is lit on every odd frame of the 7 after the pick, unless the menu is
 *   being left.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuEntriesDraw(Object *arg) {
    MenuEntries *o = (MenuEntries *)arg;
    s32 i;
    s32 flash;
    s32 tapped;
    void *sheet;

    for (i = 0; i < o->count; i++) {
        flash = 0;
        if (choice_blink > 0 && choice_blink < TICKS(8) && menu_cancelled == 0 && i == shop_menu_choice && (FRAMES(choice_blink) & 1)) {
            flash = 0xFF;
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
        SheetSpriteDraw(o->x[i], o->y + i * 28, sheet, i + 2, 0x20, 0x20, 0, flash);
    }
    if (o->state == WAIT && choice_blink == 0) {
        tapped = TapRows(o->count, shop_menu_choice, ENTRY_X, o->y, 28, 0x68, scene_signal == 2 ? TAP_TAKES : 0);
        if (tapped != shop_menu_choice) {   /* (as when it is moved there, ShopEntriesRun) */
            shop_menu_choice = tapped;
            shop_welcome_said = 1;
            shop_greeting_due = 0;
        }
        MachineTapBack(scene_signal == 2);
    }
}

/*
 * @routine 8002C624 ShopMenuEntriesUpdate
 * WHAT IT DOES: Moves the menu's entries: in one after the other, and out
 *   together.
 * HOW: Each entry slides 0x10 a frame to x -0x7C. Every second frame another
 *   one starts, up to 3. When none moved, the rest of the menu is made. Once
 *   the menu closes all go left 0x20 a frame. All five places are moved,
 *   though only 3 are used.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuEntriesUpdate(Object *arg) {
    MenuEntries *o = (MenuEntries *)arg;
    s32 i;
    s32 moved;

    switch (o->state) {
    case COME_IN:
        moved = 0;
        for (i = 0; i < o->count; i++) {
            if (o->x[i] < ENTRY_X) {
                o->x[i] += TickStep(0x10);
                moved++;
                if (o->x[i] >= ENTRY_X) {
                    o->x[i] = ENTRY_X;
                }
            }
        }
        o->timer++;
        if (o->timer % TICKS(2) == 0 && o->count < 3) {
            o->count++;
        }
        if (moved == 0) {
            o->state = WAIT;
            ObjectMake(ShopMenuFirstPanelInit, 0, 0x5F);
            ObjectMake(ShopMenuLeavePanelInit, 0, 0x61);
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        for (i = 0; i < ENTRY_PLACES; i++) {
            o->x[i] -= TickStep(0x20);
        }
        if (o->x[0] <= ENTRY_X_OUT) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(arg);
    } else {
        DrawQueueAdd(&front_draw_list, ShopMenuEntriesDraw, arg);
    }
}

/*
 * @routine 8002C800 ShopMenuEntriesInit
 * WHAT IT DOES: Starts the shop menu's column of entries, all left of the
 *   screen.
 * HOW: Sets the record and hands over to ShopMenuEntriesUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuEntriesInit(MenuEntries *o) {
    s32 i;

    for (i = 0; i < ENTRY_PLACES; i++) o->x[i] = ENTRY_X_OUT;
    o->y = -0x50;
    o->timer = 0;
    o->count = 1;
    o->state = COME_IN;
    ObjectSetUpdate(o, ShopMenuEntriesUpdate);
}

/*
 * @routine 8002C860 ShopMenuHelpBoxDraw
 * WHAT IT DOES: Draws the box the help text stands in.
 * HOW: Four pictures of 64 by 64 dots, two by two.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuHelpBoxDraw(HelpBox *o) {
    void *sheet;

    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDraw(o->x, o->y, sheet, 3, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDraw(o->x + 0x40, o->y, sheet, 4, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDraw(o->x, o->y + 0x40, sheet, 5, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDraw(o->x + 0x40, o->y + 0x40, sheet, 6, 0x20, 0x20, 0, 0);
}

/*
 * @routine 8002C9A0 ShopMenuHelpBoxUpdate
 * WHAT IT DOES: Moves the help box in from the left and out again.
 * HOW: In by 0x20 a frame to x -0x88, still while the menu is open, out by
 *   0x20 a frame when it closes.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuHelpBoxUpdate(HelpBox *o) {
    switch (o->state) {
    case COME_IN:
        o->x += TickStep(0x20);
        if (o->x >= BOX_X) {
            o->x = BOX_X;
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x -= TickStep(0x20);
        if (o->x <= -0x10E) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopMenuHelpBoxDraw, o);
    }
}

/*
 * @routine 8002CAA0 ShopMenuHelpBoxInit
 * WHAT IT DOES: Starts the help box of the shop menu left of the screen. Its
 *   state is 0 already: new objects are cleared.
 * HOW: Sets the record and hands over to ShopMenuHelpBoxUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuHelpBoxInit(HelpBox *o) {
    o->x = -0x108;
    o->y = 8;
    ObjectSetUpdate(o, ShopMenuHelpBoxUpdate);
}
