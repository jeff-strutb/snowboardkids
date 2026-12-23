/* The shop: the rider who stands in its menu, and buying a board: its price,
 * how the money goes, and "IS THIS OK?". */
#include "menu.h"
#include "save.h"

#define FULL_BRIGHT 0x100
#define MONEY riders[0].money /* the first rider's, in G */

/* what riders[0].menu_stage says of the menu */
#define MENU_CLOSING 1
#define BOARDS_CLOSING 3

#define A_BUTTON 0x8000

#define NOT_OWNED (-1)
#define NEW_COLOR 9      /* the colour a board is sold in */

/* the spending goes in steps, a console's frame each */
#define SPEND 500
#define SPEND_FAST 5000  /* with A held */

enum { SHEET_CONFIRM = 36, SHEET_SHOP = 39 };

enum { RIDER_COME_IN, RIDER_STAND, RIDER_GONE };
enum { PRICE_FADE_IN, PRICE_ASK, PRICE_PAY, PRICE_PAID, PRICE_WAIT, PRICE_LEAVE, PRICE_GONE };

typedef struct {
    s16 x;
    s16 y;
} Place;

typedef struct ShopRider {
    OBJECT_HEAD(ShopRider);
    s16 x;
    s16 y;
    s16 stop_x;    /* where it stands */
    u16 character;
    u16 tile;
    s16 bright;
    u8 state;
} ShopRider;
OBJECT_FITS(ShopRider);

typedef struct BoardPrice {
    OBJECT_HEAD(BoardPrice);
    s16 x;
    s16 y;
    s16 bright;
    u32 left;   /* what is still to pay */
    u8 state;
    u8 timer;
} BoardPrice;
OBJECT_FITS(BoardPrice);

typedef struct BuyConfirm {
    OBJECT_HEAD(BuyConfirm);
    s16 x;
    s16 y;
    s16 bright; /* the cursor's */
    u16 phase;  /* of its glow */
    s32 answer;
} BuyConfirm;
OBJECT_FITS(BuyConfirm);

extern s16 menu_question_step[4];  /* what each player's half of the shop is at */
extern s32 scene_signal;    /* 1: the question is to go */
extern Scene *current_task;
extern s32 buttons_held[4];  /* the buttons held on each pad */
extern u32 board_prices[12];  /* the boards' prices */
extern u16 shop_confirm_text[];  /* "IS THIS OK?" */
extern Place shop_rider_tile_places[][13];     /* where a rider's tiles lie; x -1 ends them */
extern s16 shop_rider_pictures[]; /* each rider's place, across and down, and the first of its tiles */

/*
 * @routine 8002E5A4 ShopMenuRiderDraw
 * WHAT IT DOES: Draws the rider's picture in the shop menu.
 * HOW: Tile after tile at the places of a list; the end mark is x -1.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuRiderDraw(Object *arg) {
    ShopRider *o = (ShopRider *)arg;
    s32 i;
    void *sheet;

    for (i = 0; shop_rider_tile_places[o->character][i].x != -1; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
        SheetSpriteDrawFull(shop_rider_tile_places[o->character][i].x + o->x, shop_rider_tile_places[o->character][i].y + o->y, sheet, o->tile + i, 0, o->bright);
    }
}

/*
 * @routine 8002E6E4 ShopMenuRiderUpdate
 * WHAT IT DOES: Moves the rider into the shop menu.
 * HOW: From the right 0x20 a frame to its place. Freed when the menu closes,
 *   without a way out.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuRiderUpdate(ShopRider *o) {
    switch (o->state) {
    case RIDER_COME_IN:
        o->x -= TickStep(0x20);
        if (o->x <= o->stop_x) {
            o->x = o->stop_x;
            o->state = RIDER_STAND;
        }
        break;
    case RIDER_STAND:
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = RIDER_GONE;
        }
        break;
    }
    if (o->state == RIDER_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopMenuRiderDraw, o);
    }
}

/*
 * @routine 8002E798 ShopMenuRiderInit
 * WHAT IT DOES: Starts the first player's rider for the shop menu, right of
 *   the screen.
 * HOW: Sets the record and hands over to ShopMenuRiderUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuRiderInit(ShopRider *o) {
    o->character = riders[0].chosen_character;
    o->stop_x = shop_rider_pictures[o->character * 3];
    o->x = 0x94;
    o->y = shop_rider_pictures[o->character * 3 + 1];
    o->tile = shop_rider_pictures[o->character * 3 + 2];
    o->bright = FULL_BRIGHT;
    o->state = RIDER_COME_IN;
    ObjectSetUpdate(o, ShopMenuRiderUpdate);
}

/*
 * @routine 8002E810 ShopPriceDraw
 * WHAT IT DOES: Draws the price of the board in view, or a sign when it is
 *   owned.
 * HOW: The box is as wide as the sum: over 100000, over 10000 or less. The
 *   sum is in another colour when the money is too short, but not while it is
 *   being paid. The sum shown is what is left to pay.
 * Entry: o, the object. Exit: nothing.
 */
void ShopPriceDraw(BoardPrice *o) {
    char text[12];
    u16 width;
    u16 indent;
    void *sheet;
    s32 palette;

    if (save_records[0].boards[riders[0].chosen_board] == NOT_OWNED) {
        if (board_prices[riders[0].chosen_board] >= 100000) {
            width = 0x4000;
            indent = 0;
            sprintf(text, "%6dG", o->left);
        } else if (board_prices[riders[0].chosen_board] >= 10000) {
            width = 0x3800;
            indent = 4;
            sprintf(text, "%5dG", o->left);
        } else {
            width = 0x3000;
            indent = 8;
            sprintf(text, "%4dG", o->left);
        }
        MenuShadeBoxDraw(o->x + indent, o->y, width, 0x2000);
        if (MONEY < board_prices[riders[0].chosen_board]) {
            palette = 1;
        } else {
            palette = 0;
        }
        if (o->state == PRICE_PAY) {
            palette = 0;
        }
        AsciiTextDraw(o->x + indent + 4, o->y + 4, text, palette, o->bright);
    } else {
        sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
        SheetSpriteDrawLit(o->x, o->y, sheet, 6, 0x20, 0x20, 0, o->bright, 0);
    }
}

/*
 * @routine 8002E9E4 ShopPriceUpdate
 * WHAT IT DOES: Runs the price: fades it in, takes the money when the answer
 *   is yes, hands over the board.
 * HOW: 500 G a frame go from the money and from what is left, 5000 with A
 *   held, and the rest at once when it is under 100. Bug: with A not held a
 *   rest between 100 and 499 is overpaid, and the sum left wraps below 0;
 *   every price is a multiple of 500. 20 frames after the last G the menu is
 *   told. A case without a break: while it waits for the close it moves out
 *   already. Freed too when the player's half of the shop is left (5 or more,
 *   but 9).
 * Entry: o, the object. Exit: the money, the board's colour, the answer.
 */
void ShopPriceUpdate(BoardPrice *o) {
    u16 spend;

    switch (o->state) {
    case PRICE_FADE_IN:
        o->bright += TickStep(0x26);
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = PRICE_ASK;
        }
        break;
    case PRICE_ASK:
        o->left = board_prices[riders[0].chosen_board];
        if (current_task->count >= 2) {
            o->state = PRICE_PAY;
        }
        break;
    case PRICE_PAY:
        if (o->left < 100) {
            spend = o->left;
        } else if (buttons_held[0] & A_BUTTON) {
            if (o->left < SPEND_FAST) {
                spend = o->left;
            } else {
                spend = TickStep(SPEND_FAST);
            }
        } else {
            spend = TickStep(SPEND);
        }
        o->left -= spend;
        MONEY -= spend;
        if (o->left == 0) {
            o->state = PRICE_PAID;
            save_records[0].boards[riders[0].chosen_board] = NEW_COLOR;
        }
        break;
    case PRICE_PAID:
        o->timer++;
        if (o->timer >= TICKS(20)) {
            o->timer = 0;
            o->state = PRICE_WAIT;
            current_task->count += 2;
        }
        break;
    case PRICE_WAIT:
        if (riders[0].menu_stage == BOARDS_CLOSING) {
            o->state = PRICE_LEAVE;
        }
        /* no break */
    case PRICE_LEAVE:
        o->x += TickStep(0x20);
        if (o->x >= 0x94) {
            o->state = PRICE_GONE;
        }
        break;
    }
    if ((menu_question_step[0] >= 5 && menu_question_step[0] != 9) || o->state == PRICE_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopPriceDraw, o);
    }
}

/*
 * @routine 8002EC04 ShopPriceInit
 * WHAT IT DOES: Starts the price of the board in view, dark.
 * HOW: Sets the record and hands over to ShopPriceUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopPriceInit(BoardPrice *o) {
    o->x = 0x20;
    o->y = -8;
    o->left = board_prices[riders[0].chosen_board];
    o->bright = 0;
    o->state = PRICE_FADE_IN;
    ObjectSetUpdate(o, ShopPriceUpdate);
}

/*
 * @routine 8002EC5C ShopConfirmDraw
 * WHAT IT DOES: Draws the question "IS THIS OK?" with yes, no and the cursor.
 * HOW: Four pictures make the box. The answer the cursor is on is full
 *   bright, the other dark.
 * Entry: o, the object. Exit: nothing.
 */
void ShopConfirmDraw(BuyConfirm *o) {
    void *sheet;
    u16 bright;

    sheet = MemoryAddress(loaded_blocks[SHEET_CONFIRM]);
    SheetSpriteDraw(o->x, o->y, sheet, 0, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_CONFIRM]);
    SheetSpriteDraw(o->x + 0x40, o->y, sheet, 1, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_CONFIRM]);
    SheetSpriteDraw(o->x + 0x78, o->y, sheet, 1, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_CONFIRM]);
    SheetSpriteDraw(o->x + 0xB0, o->y, sheet, 2, 0x20, 0x20, 0, 0);
    TextDrawColour(o->x + 0x30, o->y + 4, shop_confirm_text, 0, FULL_BRIGHT, 0);
    MenuAnswersBegin(o->x, 0xE0, o->x + 0x50, o->y + 0x14, 0x50, 16);
    TapRowsTell(2, o->answer, o->x + 0x50, o->y + 0x14, 16, 0x40, TAP_TAKES);
    MachineTapBack(1);
    if (o->answer == 0) {
        bright = FULL_BRIGHT;
    } else {
        bright = 0x60;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_CONFIRM]);
    SheetSpriteDrawLit(o->x + 0x50, o->y + 0x14, sheet, 0x17, 0x20, 0x20, 0, bright, 0);
    if (bright == FULL_BRIGHT) {
        bright = 0x60;
    } else {
        bright = FULL_BRIGHT;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_CONFIRM]);
    SheetSpriteDrawLit(o->x + 0x50, o->y + 0x24, sheet, 0x18, 0x20, 0x20, 0, bright, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_CONFIRM]);
    SheetSpriteDrawLit(o->x + 0x50, o->y + o->answer * 16 + 0x14, sheet, 0x12, 0x20, 0x20, 0, o->bright, 0);
    MenuAnswersEnd();
}

/*
 * @routine 8002EF14 ShopConfirmUpdate
 * WHAT IT DOES: Runs the question: takes over the answer the cursor is on and
 *   lets the cursor glow.
 * HOW: Goes when scene_signal is 1, and sets that back to 0.
 * Entry: o, the object. Exit: nothing.
 */
void ShopConfirmUpdate(BuyConfirm *o) {
    if (current_task->count < 2) {      /* (else it is answered) */
        current_task->count = TapGoes(0, 2, current_task->count, TAP_TAKES);
    }
    o->answer = current_task->count;
    if (o->phase < TICKS(0x10)) {
        o->bright -= TickStep(9);
    } else {
        o->bright += TickStep(9);
    }
    o->phase = (o->phase + 1) % TICKS(32);
    if (scene_signal == 1) {
        ObjectFree(o);
        scene_signal = 0;
    } else {
        DrawQueueAdd(&front_draw_list, ShopConfirmDraw, o);
    }
}

/*
 * @routine 8002EFB8 ShopConfirmInit
 * WHAT IT DOES: Starts the question "IS THIS OK?".
 * HOW: Sets the record and hands over to ShopConfirmUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopConfirmInit(BuyConfirm *o) {
    o->x = -0x76;
    o->y = -0x40;
    o->answer = 0;
    o->bright = FULL_BRIGHT;
    o->phase = 0;
    ObjectSetUpdate(o, ShopConfirmUpdate);
}
