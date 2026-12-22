/* The small drawer that opens under a menu's entry, with two lines to choose
 * from. */
#include "sbk.h"

enum { DRAWER_SHUT, DRAWER_OPENING, DRAWER_OPEN = 3, DRAWER_OPEN_LOW, DRAWER_CLOSING };

#define SHEET_WINDOW 0x24
#define FULL_SIZE 0x20
#define OPAQUE 0x100
#define HALF_SEEN 0x60

typedef struct OptionDrawer {
    OBJECT_HEAD(OptionDrawer);
    /* 0x18 */ s16 x;
    /* 0x1A */ s16 upper_y;
    /* 0x1C */ s16 lower_y;
    /* 0x1E */ s16 opened;
    /* 0x20 */ u16 glow;
    /* 0x22 */ u16 tick;
} OptionDrawer;

extern s16 menu_question_step[4];
extern s16 loaded_blocks[];
extern void *front_draw_list;

void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u16 alpha, u8 color);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));

/*
 * @routine 800224A0 OptionDrawerDraw
 * WHAT IT DOES: Draws the drawer's two lines, the chosen one full, the other
 *   half seen, and the glowing frame on the chosen one.
 * HOW: menu_question_step[0] holds the drawer's step; while it is open its lowest bit is the
 *   line. The object is freed here once the drawer has shut.
 * Entry: the drawer. Exit: nothing.
 */
void OptionDrawerDraw(Object *arg) {
    OptionDrawer *o = (OptionDrawer *)arg;
    s32 unused;
    u16 alpha;

    if (menu_question_step[0] != DRAWER_SHUT) {
        if (!(menu_question_step[0] & 1)) {
            alpha = OPAQUE;
        } else {
            alpha = HALF_SEEN;
        }
        SheetSpriteDrawLit(o->x, o->lower_y, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 0x18, FULL_SIZE, FULL_SIZE, 0, alpha, 0);
        if (alpha == OPAQUE) {
            alpha = HALF_SEEN;
        } else {
            alpha = OPAQUE;
        }
        SheetSpriteDrawLit(o->x, o->upper_y, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 0x17, FULL_SIZE, FULL_SIZE, 0, alpha, 0);
        if (menu_question_step[0] == DRAWER_OPEN || menu_question_step[0] == DRAWER_OPEN_LOW) {
            SheetSpriteDrawLit(o->x, o->upper_y + menu_question_step[0] * 0x10 - 0x30, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 0x12, FULL_SIZE, FULL_SIZE, 0, o->glow, 0);
        }
    }
    if (menu_question_step[0] >= DRAWER_CLOSING && o->opened == 0) {
        ObjectFree(arg);
    }
}

/*
 * @routine 8002262C OptionDrawerUpdate
 * WHAT IT DOES: Opens and closes the drawer and makes its frame glow.
 * HOW: It moves 8 a frame over 0x20; the upper line sets off after the lower one
 *   and stops with it. At 0x20 the step goes on by two, to the first line.
 * Entry: the drawer. Exit: nothing; menu_question_step[0] is set when it is open.
 */
void OptionDrawerUpdate(Object *arg) {
    OptionDrawer *o = (OptionDrawer *)arg;
    s32 dir;
    s32 step;

    if (menu_question_step[0] != DRAWER_SHUT && menu_question_step[0] != DRAWER_OPEN && menu_question_step[0] != DRAWER_OPEN_LOW) {
        if (menu_question_step[0] < DRAWER_CLOSING) {
            dir = 1;
        } else {
            dir = -1;
        }
        step = dir * 8;
        o->opened += step;
        if (o->opened == 0x20) {
            menu_question_step[0] += 2;
            o->tick = 0;
            o->glow = OPAQUE;
        }
        if (step == 8) {
            if (o->opened < 0x18) {
                o->upper_y += 8;
            }
            o->lower_y += 8;
        } else {
            if (o->opened < 0x10) {
                o->upper_y -= 8;
            }
            o->lower_y -= 8;
        }
    }
    if (menu_question_step[0] == DRAWER_OPEN || menu_question_step[0] == DRAWER_OPEN_LOW) {
        if (o->tick < 0x10) {
            o->glow -= 9;
        } else {
            o->glow += 9;
        }
        o->tick = (o->tick + 1) & 0x1F;
    }
    DrawQueueAdd(&front_draw_list, OptionDrawerDraw, arg);
}

/*
 * @routine 800227A0 OptionDrawerInit
 * WHAT IT DOES: Starts the drawer, shut.
 * HOW: Both lines lie at one height.
 * Entry: the object. Exit: nothing.
 */
void OptionDrawerInit(Object *arg) {
    OptionDrawer *o = (OptionDrawer *)arg;

    o->x = -0x74;
    o->upper_y = 0x2F;
    o->lower_y = 0x2F;
    ObjectSetUpdate(arg, OptionDrawerUpdate);
}
