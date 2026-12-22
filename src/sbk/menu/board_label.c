/* The label over the board menu for a single player. */
#include "sbk.h"

enum { LABEL_FADE_IN, LABEL_HOLD, LABEL_LEAVE };

#define FLOW_LEAVE 9
#define SHEET_SELECT 0x21
#define SHEET_SHOP 0x27
#define FULL_SIZE 0x20
#define OPAQUE 0x100

typedef struct BoardLabel {
    OBJECT_HEAD(BoardLabel);
    /* 0x18 */ s16 x;
    /* 0x1A */ s16 y;
    /* 0x1C */ s16 alpha;
    /* 0x1E */ u8 state;
} BoardLabel;

typedef struct MenuFlow {
    /* 0x00 */ u8 pad00[0x20];
    /* 0x20 */ s32 step;
} MenuFlow;

extern u8 shop_menu_choice;
extern s16 loaded_blocks[];
extern MenuFlow *current_task;
extern void *front_draw_list;

void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u16 alpha, u8 color);
void BoardMenuPartEnded(s32 part);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));

/*
 * @routine 80027408 BoardLabelDraw
 * WHAT IT DOES: Draws the label.
 * HOW: The shop's second part (shop_menu_choice is 1) has another one, on its own sheet.
 * Entry: the label. Exit: nothing.
 */
void BoardLabelDraw(Object *arg) {
    BoardLabel *o = (BoardLabel *)arg;
    s32 unused;
    u16 sheet;
    u16 n;

    if (shop_menu_choice == 1) {
        n = 1;
        sheet = SHEET_SHOP;
    } else {
        n = 0;
        sheet = SHEET_SELECT;
    }
    SheetSpriteDrawLit(o->x, o->y, MemoryAddress(loaded_blocks[sheet]), n, FULL_SIZE, FULL_SIZE, 0, o->alpha, 0);
}

/*
 * @routine 80027498 BoardLabelUpdate
 * WHAT IT DOES: Fades the label in and moves it out to the right at the end.
 * HOW: Steps by the first rider's menu_stage and the menu's flow.
 * Entry: the label. Exit: nothing.
 */
void BoardLabelUpdate(Object *arg) {
    BoardLabel *o = (BoardLabel *)arg;

    switch (o->state) {
    case LABEL_FADE_IN:
        o->alpha += 0x26;
        if (o->alpha >= OPAQUE) {
            o->alpha = OPAQUE;
            o->state = LABEL_HOLD;
        }
        break;
    case LABEL_HOLD:
        if (riders[0].menu_stage == 3 || current_task->step == FLOW_LEAVE) {
            o->state = LABEL_LEAVE;
        }
        break;
    case LABEL_LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LABEL_LEAVE && o->x >= 0x94) {
        ObjectFree(arg);
        BoardMenuPartEnded(7);
    } else {
        DrawQueueAdd(&front_draw_list, BoardLabelDraw, arg);
    }
}

/*
 * @routine 800275A4 BoardLabelInit
 * WHAT IT DOES: Starts the label, clear.
 * HOW: Sets its place and state and hands it to BoardLabelUpdate.
 * Entry: the object. Exit: nothing.
 */
void BoardLabelInit(Object *arg) {
    BoardLabel *o = (BoardLabel *)arg;

    o->x = -8;
    o->y = -0x5C;
    o->alpha = 0;
    o->state = LABEL_FADE_IN;
    ObjectSetUpdate(arg, BoardLabelUpdate);
}
