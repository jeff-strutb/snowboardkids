/* The staff roll of the ending: pages of names that fade in and out while the
 * riders act, and the closing picture after them. */
#include "sbk.h"

#define PAGES 25
#define LETTERS 90
#define LINES_MAX 5
#define TEXT_END 0xFFFF
#define ALPHA_FULL 0x100

enum { PAGE_FADE_IN, PAGE_HOLD, PAGE_FADE_OUT, PAGE_GAP };

typedef struct {
    s16 lines;
    struct {
        s16 x;
        s16 y;
    } at[LINES_MAX];
    s16 pad16;
} PageLayout; /* 0x18 */

typedef struct StaffRoll {
    OBJECT_HEAD(StaffRoll);
    s32 pad18;
    s16 x; /* 0x1C */
    s16 y;
    u16 page; /* 0x20 */
    u16 timer;
    s16 alpha;
    u8 phase; /* 0x26 */
} StaffRoll;

extern u16 staff_roll_text[PAGES][LETTERS];
extern PageLayout staff_roll_layout[PAGES];
extern u16 ending_step; /* the scene's step */
extern s16 menu_sprites_block; /* the ending's pictures, as a memory handle */
extern void *front_draw_list; /* a list of things to draw */

void ObjectSetUpdate();
void DrawQueueAdd();
void *MemoryAddress(s32 handle);
s32 TextDrawColour(s16 x, s16 y, u16 *text, s32 size, s32 alpha, u16 palette);
void SheetSpriteDrawLit(s16 x, s16 y, void *pictures, u16 number, s32 scale_x, s32 scale_y, s32 flip, s32 alpha, s32 last);

/*
 * @routine 8003B7C0 StaffRollDrawPage
 * WHAT IT DOES: Draws one page of the staff roll.
 * HOW: The page's letters stand in one row, each line ended by 0xFFFF; a line is
 *   copied to the stack and written at its place from the layout table. The
 *   palette given to the writer is never set: whatever lies on the stack.
 * Entry: the staff roll. Exit: nothing.
 */
void StaffRollDrawPage(StaffRoll *o) {
    u16 text[42];
    s32 i;
    s32 letter;
    s32 length;
    s32 lines;
    s16 x;
    s16 y;
    u16 palette;

    letter = 0;
    lines = staff_roll_layout[o->page].lines;
    for (i = 0; i < lines; i++) {
        length = 0;
        x = staff_roll_layout[o->page].at[i].x;
        y = staff_roll_layout[o->page].at[i].y;
        while (staff_roll_text[o->page][letter] != TEXT_END) {
            text[length] = staff_roll_text[o->page][letter];
            length++;
            letter++;
        }
        text[length] = TEXT_END;
        letter++;
        TextDrawColour(x, y, text, 0, o->alpha, palette);
    }
}

/*
 * @routine 8003B944 StaffRollDrawClosing
 * WHAT IT DOES: Draws the closing picture.
 * HOW: Two halves side by side, pictures 0x35 and 0x36, as solid as alpha says.
 * Entry: the staff roll. Exit: nothing.
 */
void StaffRollDrawClosing(StaffRoll *o) {
    SheetSpriteDrawLit(o->x, o->y, MemoryAddress(menu_sprites_block), 0x35, 0x20, 0x20, 0, o->alpha, 0);
    SheetSpriteDrawLit(o->x + 0x40, o->y, MemoryAddress(menu_sprites_block), 0x36, 0x20, 0x20, 0, o->alpha, 0);
}

/*
 * @routine 8003B9F8 StaffRollShowClosing
 * WHAT IT DOES: Fades the closing picture in and keeps it.
 * HOW: Nothing is drawn before step 0x43 of the scene, its last.
 * Entry: the staff roll. Exit: nothing.
 */
void StaffRollShowClosing(StaffRoll *o) {
    if (ending_step == 0x43) {
        if (o->alpha != ALPHA_FULL) {
            o->alpha += 0x10;
            if (o->alpha >= ALPHA_FULL) {
                o->alpha = ALPHA_FULL;
            }
        }
        DrawQueueAdd(&front_draw_list, StaffRollDrawClosing, o);
    }
}

/*
 * @routine 8003BA64 StaffRollRun
 * WHAT IT DOES: Runs the staff roll, page after page.
 * HOW: A page fades in, stands for 150 frames, fades out and is followed by a
 *   gap of 32. After the last page the closing picture takes over. The first
 *   page that has gone starts the riders.
 * Entry: the staff roll. Exit: the scene step 1 once the first page is gone.
 */
void StaffRollRun(StaffRoll *o) {
    switch (o->phase) {
    case PAGE_FADE_IN:
        o->alpha += 10;
        if (o->alpha >= ALPHA_FULL) {
            o->alpha = ALPHA_FULL;
            o->phase = PAGE_HOLD;
            o->timer = 0;
        }
        break;
    case PAGE_HOLD:
        o->timer++;
        if (o->timer == 150) {
            o->timer = 0;
            o->phase = PAGE_FADE_OUT;
        }
        break;
    case PAGE_FADE_OUT:
        o->alpha -= 10;
        if (o->alpha <= 0) {
            o->alpha = 0;
            o->phase = PAGE_GAP;
            o->page++;
            if (o->page == PAGES) {
                o->page = 0;
                ObjectSetUpdate(o, StaffRollShowClosing);
            }
            if (ending_step == 0) {
                ending_step = 1;
            }
        }
        break;
    case PAGE_GAP:
        o->timer++;
        if (o->timer >= 32) {
            o->timer = 0;
            o->phase = PAGE_FADE_IN;
        }
        break;
    }
    DrawQueueAdd(&front_draw_list, StaffRollDrawPage, o);
}

/*
 * @routine 8003BBBC StaffRollInit
 * WHAT IT DOES: Starts the staff roll.
 * HOW: Page 0, in the gap before it. The place is the closing picture's. The
 *   timer is left as it was.
 * Entry: the staff roll. Exit: nothing.
 */
void StaffRollInit(StaffRoll *o) {
    o->phase = PAGE_GAP;
    o->page = 0;
    o->x = -0x40;
    o->y = 0x10;
    o->alpha = 0;
    ObjectSetUpdate(o, StaffRollRun);
}
