/* What stands round the skill menu's panels: the cursor, the help text, the
 * title and the money. */
#include "sbk.h"

enum { FADE_IN, WAIT, LEAVE, GONE };

/* what the cursor is doing; another menu routine may set it from outside */
enum { CURSOR_FADE_IN, CURSOR_GLOW, CURSOR_PICKED, CURSOR_LEAVE, CURSOR_GONE };

/* what riders[0].menu_stage says of the menu */
#define MENU_CLOSING 1

#define FULL_BRIGHT 0x100
#define MONEY riders[0].money /* the first rider's, in G */

typedef struct MenuCursor {
    OBJECT_HEAD(MenuCursor);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 bright; /* 0x1C */
    u8 state;   /* 0x1E */
    u8 phase;   /* 0x1F: of the glow, 32 frames long */
} MenuCursor;

/* a caption that fades in and slides out: the help text, the title, the money */
typedef struct Caption {
    OBJECT_HEAD(Caption);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 bright; /* 0x1C */
    u8 state;   /* 0x1E */
} Caption;

enum { SHEET_MENU = 33 };
enum { ENTRY_BACK = 3 }; /* the last entry: return to the game menu */

#define HELP_LENGTH 70

extern struct {
    s16 bright;
    u8 state;
} skill_menu_cursor_brightness;             /* the cursor's state, shared with the menu */
extern s16 loaded_blocks[];  /* the pictures' sheets as loaded, by number */
extern u8 skill_game;     /* the entry the cursor is on */
extern void *front_draw_list;  /* the frame's list of things to draw */
extern u16 skill_menu_help_texts[4][HELP_LENGTH]; /* the help text of each entry */

void ObjectFree();
void ObjectSetUpdate();
void DrawQueueAdd();
void *MemoryAddress(s32 sheet);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 bright, s32 palette);
void MenuShadeBoxDraw(s16 x, s16 y, u16 width, u16 height);
void TextDrawColour(s16 x, s16 y, u16 *text, s32 small, s32 bright, s32 palette);
void AsciiTextDraw(s16 x, s16 y, char *text, u8 palette, s32 bright);
int sprintf(char *out, const char *format, ...);

/*
 * @routine 8002ADB8 SkillMenuCursorDraw
 * WHAT IT DOES: Draws the menu's cursor on the chosen entry.
 * HOW: The entries are 24 dots apart; it is as bright as its glow says.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuCursorDraw(MenuCursor *o) {
    void *sheet;

    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDrawLit(o->x, o->y + skill_game * 24, sheet, 7, 0x20, 0x20, 0, o->bright, 0);
}

/*
 * @routine 8002AE3C SkillMenuCursorUpdate
 * WHAT IT DOES: Runs the menu's cursor: fades it in, lets it glow, takes it
 *   out.
 * HOW: Its state is kept in a global too, which the menu sets when an entry
 *   is picked; a change there is taken over first. The glow goes 9 darker for
 *   16 frames and 9 brighter for 16.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuCursorUpdate(Object *arg) {
    MenuCursor *o = (MenuCursor *)arg;
    if (skill_menu_cursor_brightness.state != o->state) {
        o->state = skill_menu_cursor_brightness.state;
        o->bright = skill_menu_cursor_brightness.bright;
    }
    switch (o->state) {
    case CURSOR_FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = CURSOR_GLOW;
        }
        break;
    case CURSOR_GLOW:
        if (o->phase < 0x10) {
            o->bright -= 9;
        } else {
            o->bright += 9;
        }
        o->phase = (o->phase + 1) & 0x1F;
        break;
    case CURSOR_PICKED:
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = CURSOR_LEAVE;
        }
        break;
    case CURSOR_LEAVE:
        o->x -= 0x20;
        if (o->x <= -0xF0) {
            o->state = CURSOR_GONE;
        }
        break;
    case CURSOR_GONE:
        break;
    }
    skill_menu_cursor_brightness.state = o->state;
    if (o->state == CURSOR_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SkillMenuCursorDraw, o);
    }
}

/*
 * @routine 8002AFB8 SkillMenuCursorInit
 * WHAT IT DOES: Starts the menu's cursor, dark.
 * HOW: Sets the record and hands over to SkillMenuCursorUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SkillMenuCursorInit(MenuCursor *o) {
    o->x = -0x7C;
    o->y = -0x58;
    o->bright = 0;
    o->state = CURSOR_FADE_IN;
    o->phase = 0;
    ObjectSetUpdate(o, SkillMenuCursorUpdate);
}

/*
 * @routine 8002AFF8 SkillMenuHelpTextDraw
 * WHAT IT DOES: Draws the help text of the chosen entry of the skill menu.
 * HOW: From a table of texts, 70 codes for each entry.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuHelpTextDraw(Caption *o) {
    u16 *text;

    text = skill_menu_help_texts[skill_game];
    TextDrawColour(o->x, o->y, text, 1, o->bright, 0);
}

/*
 * @routine 8002B05C SkillMenuHelpTextUpdate
 * WHAT IT DOES: Runs the skill menu's help text.
 * HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
 *   closing, then moves 0x20 a frame until it is off the screen and frees
 *   itself.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuHelpTextUpdate(Caption *o) {
    switch (o->state) {
    case FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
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
        if (o->x <= -0x100) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SkillMenuHelpTextDraw, o);
    }
}

/*
 * @routine 8002B15C SkillMenuHelpTextInit
 * WHAT IT DOES: Starts the skill menu's help text, dark.
 * HOW: Sets the record and hands over to SkillMenuHelpTextUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SkillMenuHelpTextInit(Caption *o) {
    o->x = -0x84;
    o->y = 0xC;
    o->bright = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, SkillMenuHelpTextUpdate);
}

/*
 * @routine 8002B198 SkillMenuTitleDraw
 * WHAT IT DOES: Draws the skill menu's title.
 * HOW: One picture, as bright as the fade says.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuTitleDraw(Caption *o) {
    void *sheet;

    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDrawLit(o->x, o->y, sheet, 2, 0x20, 0x20, 0, o->bright, 0);
}

/*
 * @routine 8002B1FC SkillMenuTitleUpdate
 * WHAT IT DOES: Runs the skill menu's title.
 * HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
 *   closing, then moves 0x20 a frame until it is off the screen and frees
 *   itself.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuTitleUpdate(Caption *o) {
    switch (o->state) {
    case FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SkillMenuTitleDraw, o);
    }
}

/*
 * @routine 8002B2FC SkillMenuTitleInit
 * WHAT IT DOES: Starts the skill menu's title, dark.
 * HOW: Sets the record and hands over to SkillMenuTitleUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SkillMenuTitleInit(Caption *o) {
    o->x = -8;
    o->y = -0x5C;
    o->bright = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, SkillMenuTitleUpdate);
}

/*
 * @routine 8002B338 SkillMenuMoneyDraw
 * WHAT IT DOES: Draws the money the player has.
 * HOW: A dark box, its heading, and the sum in six places with a G. Left out
 *   while the cursor is on the way back.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuMoneyDraw(Caption *o) {
    char text[24];
    void *sheet;

    if (skill_game != ENTRY_BACK) {
        MenuShadeBoxDraw(o->x, o->y, 0x5000, 0x4000);
        sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
        SheetSpriteDrawLit(o->x + 8, o->y + 4, sheet, 0x11, 0x20, 0x20, 0, o->bright, 0);
        sprintf(text, "%6dG", MONEY);
        AsciiTextDraw(o->x + 0x10, o->y + 0x10, text, 0, o->bright);
    }
}

/*
 * @routine 8002B424 SkillMenuMoneyUpdate
 * WHAT IT DOES: Runs the money shown in the skill menu.
 * HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
 *   closing, then moves 0x20 a frame until it is off the screen and frees
 *   itself.
 * Entry: o, the object. Exit: nothing.
 */
void SkillMenuMoneyUpdate(Caption *o) {
    switch (o->state) {
    case FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == MENU_CLOSING) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SkillMenuMoneyDraw, o);
    }
}

/*
 * @routine 8002B524 SkillMenuMoneyInit
 * WHAT IT DOES: Starts the money shown in the skill menu, dark.
 * HOW: Sets the record and hands over to SkillMenuMoneyUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SkillMenuMoneyInit(Caption *o) {
    o->x = 0x30;
    o->y = 0x40;
    o->bright = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, SkillMenuMoneyUpdate);
}
