/* The window the board menu's text stands in, for a single player. */
#include "menu.h"

enum { BANNER_ENTER, BANNER_HOLD, BANNER_LEAVE, BANNER_GONE, BANNER_AWAY, BANNER_RETURN, BANNER_BACK, BANNER_READY };
enum { FLOW_STAY, FLOW_TO_SHOP, FLOW_AWAY, FLOW_RETURN, FLOW_BACK, FLOW_READY, FLOW_LEAVE = 9 };

#define MODE_SHOP 3
#define SHEET_BANNER 0x25
#define FULL_SIZE 0x20
#define HOME_X -0x88

typedef struct BoardBanner {
    OBJECT_HEAD(BoardBanner);
    s16 x;
    s16 y;
    u8 state;
} BoardBanner;
OBJECT_FITS(BoardBanner);

extern u8 menu_mode;
extern u8 shop_menu_choice;
extern MenuFlow *current_task;

/*
 * @routine 80025FA8 BoardBannerDraw
 * WHAT IT DOES: Draws the text's window from four pieces.
 * HOW: Two by two, 0x40 dots apart.
 * Entry: the window. Exit: nothing.
 */
void BoardBannerDraw(Object *arg) {
    BoardBanner *o = (BoardBanner *)arg;

    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[SHEET_BANNER]), 3, FULL_SIZE, FULL_SIZE, 0, 0);
    SheetSpriteDraw(o->x + 0x40, o->y, MemoryAddress(loaded_blocks[SHEET_BANNER]), 4, FULL_SIZE, FULL_SIZE, 0, 0);
    SheetSpriteDraw(o->x, o->y + 0x40, MemoryAddress(loaded_blocks[SHEET_BANNER]), 5, FULL_SIZE, FULL_SIZE, 0, 0);
    SheetSpriteDraw(o->x + 0x40, o->y + 0x40, MemoryAddress(loaded_blocks[SHEET_BANNER]), 6, FULL_SIZE, FULL_SIZE, 0, 0);
}

/*
 * @routine 800260E8 BoardBannerUpdate
 * WHAT IT DOES: Moves the text's window in and out, and makes the text, the
 *   frame on the list, the label and the marks once it stands.
 * HOW: The menu's flow sends it out and calls it back; its own steps 2, 4 and 5
 *   answer the flow. In the shop's board part one more object is made.
 * Entry: the window. Exit: nothing; the flow's step is moved on.
 */
void BoardBannerUpdate(Object *arg) {
    BoardBanner *o = (BoardBanner *)arg;

    if (current_task->flow == FLOW_TO_SHOP) {
        o->state = BANNER_LEAVE;
    }
    if (current_task->flow == FLOW_RETURN && o->state < BANNER_RETURN) {
        o->state = BANNER_RETURN;
    }
    switch (o->state) {
    case BANNER_ENTER:
        o->x += TickStep(0x20);
        if (o->x >= HOME_X) {
            o->x = HOME_X;
            o->state = BANNER_HOLD;
            menu_object_a = ObjectMake(BoardCursorInit, 0, 0x64);
            ObjectMake(BoardLabelInit, 0, 0x63);
            ObjectMake(BoardTextInit, 0, 0x61);
            ObjectMake(BoardStatsInit, 0, 0x64);
            if (menu_mode == MODE_SHOP && shop_menu_choice == 0) {
                ObjectMake(ShopBoardsMoneyInit, 0, 0x63);
            }
        }
        break;
    case BANNER_HOLD:
        if (riders[0].menu_stage == 3) {
            o->state = BANNER_LEAVE;
        }
        break;
    case BANNER_LEAVE:
        o->x -= TickStep(0x20);
        if (o->x <= -0x10E) {
            if (current_task->flow != FLOW_STAY) {
                o->state = BANNER_AWAY;
                current_task->flow = FLOW_AWAY;
            } else {
                o->state = BANNER_GONE;
            }
        }
        break;
    case BANNER_GONE:
        break;
    case BANNER_AWAY:
        if (current_task->flow == FLOW_LEAVE) {
            o->state = BANNER_GONE;
        }
        break;
    case BANNER_RETURN:
        o->x += TickStep(0x20);
        if (o->x >= HOME_X) {
            o->x = HOME_X;
            o->state = BANNER_BACK;
        }
        break;
    case BANNER_BACK:
        current_task->flow = FLOW_BACK;
        o->state = BANNER_READY;
        break;
    case BANNER_READY:
        current_task->flow = FLOW_READY;
        o->state = BANNER_HOLD;
        break;
    }
    if (o->state == BANNER_GONE) {
        ObjectFree(arg);
        BoardMenuPartEnded(4);
    } else {
        DrawQueueAdd(&front_draw_list, BoardBannerDraw, arg);
    }
}

/*
 * @routine 800263A4 BoardBannerInit
 * WHAT IT DOES: Starts the text's window, out at the left.
 * HOW: Sets its place; its state is 0 already.
 * Entry: the object. Exit: nothing.
 */
void BoardBannerInit(Object *arg) {
    BoardBanner *o = (BoardBanner *)arg;

    o->x = -0x108;
    o->y = 8;
    ObjectSetUpdate(arg, BoardBannerUpdate);
}
