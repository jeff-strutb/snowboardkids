/* The menu of the skill games (speed, shot, trick) and the way back: its
 * column of entries and the box under them for the help text. */
#include "sbk.h"

enum { COME_IN, WAIT, LEAVE, GONE };

#define MENU_CLOSING 1 /* what riders[0].menu_stage says when the menu closes */
#define ENTRY_PLACES 5
#define ENTRY_X (-0x7C)      /* where an entry stops */
#define ENTRY_X_OUT (-0x104) /* off the screen */
#define BOX_X (-0x88)

typedef struct MenuEntries {
    OBJECT_HEAD(MenuEntries);
    s16 x[ENTRY_PLACES]; /* 0x18 */
    s16 y;               /* 0x22: the first entry's, the others below it */
    u8 state;            /* 0x24 */
    u8 timer;            /* 0x25 */
    u8 count;            /* 0x26: entries that have started to come in */
} MenuEntries;

typedef struct HelpBox {
    OBJECT_HEAD(HelpBox);
    s16 x;    /* 0x18 */
    s16 y;    /* 0x1A */
    u8 state; /* 0x1C */
} HelpBox;

enum { SHEET_MENU = 33 };

extern u8 choice_blink;     /* frames since the pick, 0 before it */
extern u8 menu_cancelled;     /* the menu is being left without a pick */
extern s16 loaded_blocks[];  /* the pictures' sheets as loaded, by number */
extern void *front_draw_list;  /* the frame's list of things to draw */
extern u8 skill_game;     /* the entry the cursor is on */

void ObjectFree();
void ObjectSetUpdate();
void DrawQueueAdd();
Object *ObjectMake();
void *MemoryAddress(s32 sheet);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 flash);
void SkillMenuFirstPanelInit();
void SkillMenuSecondPanelInit();
void SkillMenuThirdPanelInit();
void SkillMenuBackPanelInit();

/*
 * @routine 80029200 SkillMenuEntriesDraw
 * WHAT IT DOES: Draws the menu's entries, the chosen one flashing after it
 *   was picked.
 * HOW: One picture for each entry that has come in. The chosen
 *   one is lit on every odd frame of the 7 after the pick, unless the menu is
 *   being left.
 * Entry: the object. Exit: nothing.
 */
void SkillMenuEntriesDraw(MenuEntries *arg) {
    MenuEntries *o = arg;
    s32 i;
    s32 flash;
    void *sheet;

    for (i = 0; i < o->count; i++) {
        flash = 0;
        if (choice_blink > 0 && choice_blink < 8 && menu_cancelled == 0 && i == skill_game && (choice_blink & 1)) {
            flash = 0xFF;
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
        SheetSpriteDraw(o->x[i], arg->y + i * 24, sheet, i + 13, 0x20, 0x20, 0, flash);
    }
}

/*
 * @routine 80029344 SkillMenuEntriesUpdate
 * WHAT IT DOES: Moves the menu's entries: in one after the other, and out
 *   together.
 * HOW: Each entry slides 0x10 a frame to x -0x7C. Every second frame another
 *   one starts, up to 4. When none moved, the rest of the menu is made. Once
 *   the menu closes all go left 0x20 a frame. All five places are moved,
 *   though only 4 are used.
 * Entry: the object. Exit: nothing.
 */
void SkillMenuEntriesUpdate(MenuEntries *arg) {
    MenuEntries *o = arg;
    s32 i;
    s32 moved;

    switch (o->state) {
    case COME_IN:
        moved = 0;
        for (i = 0; i < o->count; i++) {
            if (o->x[i] < ENTRY_X) {
                o->x[i] += 0x10;
                moved++;
                if (o->x[i] >= ENTRY_X) {
                    o->x[i] = ENTRY_X;
                }
            }
        }
        o->timer++;
        if ((o->timer & 1) == 0 && o->count < 4) {
            o->count++;
        }
        if (moved == 0) {
            o->state = WAIT;
            ObjectMake(SkillMenuFirstPanelInit, 0, 0x5F);
            ObjectMake(SkillMenuSecondPanelInit, 0, 0x60);
            ObjectMake(SkillMenuThirdPanelInit, 0, 0x61);
            ObjectMake(SkillMenuBackPanelInit, 0, 0x63);
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        for (i = 0; i < ENTRY_PLACES; i++) {
            o->x[i] -= 0x20;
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
        DrawQueueAdd(&front_draw_list, SkillMenuEntriesDraw, arg);
    }
}

/*
 * @routine 80029548 SkillMenuEntriesInit
 * WHAT IT DOES: Starts the skill menu's column of entries, all left of the
 *   screen.
 * HOW: Sets the record and hands over to SkillMenuEntriesUpdate. Only four of the five
 *   places are set, as many as there are entries.
 * Entry: o, a new object. Exit: nothing.
 */
void SkillMenuEntriesInit(MenuEntries *o) {
    s32 i;

    for (i = 0; i < 4; i++) o->x[i] = ENTRY_X_OUT;
    o->y = -0x58;
    o->timer = 0;
    o->count = 1;
    o->state = COME_IN;
    ObjectSetUpdate(o, SkillMenuEntriesUpdate);
}

/*
 * @routine 80029598 SkillMenuHelpBoxDraw
 * WHAT IT DOES: Draws the box the help text stands in.
 * HOW: Four pictures of 64 by 64 dots, two by two.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuHelpBoxDraw(HelpBox *o) {
    void *sheet;

    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDraw(o->x, o->y, sheet, 3, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDraw(o->x + 0x40, o->y, sheet, 4, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDraw(o->x, o->y + 0x40, sheet, 5, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDraw(o->x + 0x40, o->y + 0x40, sheet, 6, 0x20, 0x20, 0, 0);
}

/*
 * @routine 800296D8 SkillMenuHelpBoxUpdate
 * WHAT IT DOES: Moves the help box in from the left and out again.
 * HOW: In by 0x20 a frame to x -0x88, still while the menu is open, out by
 *   0x20 a frame when it closes.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuHelpBoxUpdate(HelpBox *o) {
    switch (o->state) {
    case COME_IN:
        o->x += 0x20;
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
        o->x -= 0x20;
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
        DrawQueueAdd(&front_draw_list, SkillMenuHelpBoxDraw, o);
    }
}

/*
 * @routine 800297D8 SkillMenuHelpBoxInit
 * WHAT IT DOES: Starts the help box of the skill menu left of the screen. Its
 *   state is 0 already: new objects are cleared.
 * HOW: Sets the record and hands over to SkillMenuHelpBoxUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SkillMenuHelpBoxInit(HelpBox *o) {
    o->x = -0x108;
    o->y = 8;
    ObjectSetUpdate(o, SkillMenuHelpBoxUpdate);
}
