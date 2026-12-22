/* What stands round the shop menu's panels: the cursor, the shop's words, the
 * title and the money. */
#include "sbk.h"

enum { FADE_IN, WAIT, LEAVE, GONE };

/* what the cursor is doing; another menu routine may set it from outside */
enum { CURSOR_FADE_IN, CURSOR_GLOW, CURSOR_PICKED, CURSOR_LEAVE, CURSOR_GONE, CURSOR_HIDDEN };

/* what riders[0].menu_stage says of the menu */
#define MENU_CLOSING 1
#define BOARDS_CLOSING 3 /* when it is the choice of boards that closes */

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

enum { SHEET_FRAME = 37, SHEET_SHOP = 39 };

#define WORDS_LENGTH 70
enum { WORDS_WELCOME = 3, WORDS_GREETING = 4 }; /* 0 to 2: about the entries */

extern struct {
    u8 pad00[0x28];
    u8 state;             /* 0x28 */
    u8 pad29;
    s16 bright;           /* 0x2A */
    s16 phase;            /* 0x2C */
} board_menu;             /* the cursor's state, shared with the menu */
extern u8 shop_menu_cursor_state;     /* board_menu.state */
extern u8 shop_welcome_said;     /* the shop has said welcome */
extern u8 shop_greeting_due;     /* 1: the shop's second greeting is due */
extern s16 loaded_blocks[];  /* the pictures' sheets as loaded, by number */
extern u8 shop_menu_choice;     /* the entry the cursor is on */
extern void *front_draw_list;  /* the frame's list of things to draw */
extern u16 shop_menu_texts[5][WORDS_LENGTH];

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
 * @routine 8002DC58 ShopMenuCursorDraw
 * WHAT IT DOES: Draws the menu's cursor on the chosen entry.
 * HOW: The entries are 28 dots apart; it is as bright as its glow says. Not
 *   drawn while hidden.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuCursorDraw(MenuCursor *o) {
    void *sheet;

    if (o->state != CURSOR_HIDDEN) {
        sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
        SheetSpriteDrawLit(o->x, o->y + shop_menu_choice * 28, sheet, 7, 0x20, 0x20, 0, o->bright, 0);
    }
}

/*
 * @routine 8002DCE8 ShopMenuCursorUpdate
 * WHAT IT DOES: Runs the menu's cursor: fades it in, lets it glow, takes it
 *   out.
 * HOW: Its state is kept in a global too, which the menu sets when an entry
 *   is picked; a change there is taken over first. The glow goes 9 darker for
 *   16 frames and 9 brighter for 16.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuCursorUpdate(MenuCursor *o) {
    if (board_menu.state != o->state) {
        o->state = board_menu.state;
        o->bright = board_menu.bright;
        o->phase = board_menu.phase;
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
    case CURSOR_HIDDEN:
        break;
    }
    shop_menu_cursor_state = o->state;
    if (o->state == CURSOR_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopMenuCursorDraw, o);
    }
}

/*
 * @routine 8002DE6C ShopMenuCursorInit
 * WHAT IT DOES: Starts the menu's cursor, dark.
 * HOW: Sets the record and hands over to ShopMenuCursorUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuCursorInit(MenuCursor *o) {
    o->x = -0x7C;
    o->y = -0x50;
    o->bright = 0;
    o->state = CURSOR_FADE_IN;
    o->phase = 0;
    ObjectSetUpdate(o, ShopMenuCursorUpdate);
}

/*
 * @routine 8002DEAC ShopMenuWordsDraw
 * WHAT IT DOES: Draws what the shop says: welcome, the greeting after it, or
 *   about the chosen entry.
 * HOW: Welcome until the first move of the cursor or the first visit to the
 *   menu is over, then the greeting while it is due, else the text of the
 *   entry, 70 codes each.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuWordsDraw(Caption *o) {
    s32 words;

    if (shop_welcome_said == 0) {
        words = WORDS_WELCOME;
    } else if (shop_greeting_due == 1) {
        words = WORDS_GREETING;
    } else {
        words = shop_menu_choice;
    }
    TextDrawColour(o->x, o->y, shop_menu_texts[words], 1, o->bright, 0);
}

/*
 * @routine 8002DF40 ShopMenuWordsUpdate
 * WHAT IT DOES: Runs the shop's words.
 * HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
 *   closing, then moves 0x20 a frame until it is off the screen and frees
 *   itself.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuWordsUpdate(Caption *o) {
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
        if (shop_welcome_said == 0) {
            shop_welcome_said = 1;
        }
        if (shop_greeting_due == 1) {
            shop_greeting_due = 0;
        }
    } else {
        DrawQueueAdd(&front_draw_list, ShopMenuWordsDraw, o);
    }
}

/*
 * @routine 8002E074 ShopMenuWordsInit
 * WHAT IT DOES: Starts the shop's words, dark.
 * HOW: Sets the record and hands over to ShopMenuWordsUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuWordsInit(Caption *o) {
    o->x = -0x84;
    o->y = 0xC;
    o->bright = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, ShopMenuWordsUpdate);
}

/*
 * @routine 8002E0B0 ShopMenuTitleDraw
 * WHAT IT DOES: Draws the shop menu's title.
 * HOW: One picture, as bright as the fade says.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuTitleDraw(Caption *o) {
    void *sheet;

    sheet = MemoryAddress(loaded_blocks[SHEET_SHOP]);
    SheetSpriteDrawLit(o->x, o->y, sheet, 0, 0x20, 0x20, 0, o->bright, 0);
}

/*
 * @routine 8002E114 ShopMenuTitleUpdate
 * WHAT IT DOES: Runs the shop menu's title.
 * HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
 *   closing, then moves 0x20 a frame until it is off the screen and frees
 *   itself.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuTitleUpdate(Caption *o) {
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
        DrawQueueAdd(&front_draw_list, ShopMenuTitleDraw, o);
    }
}

/*
 * @routine 8002E214 ShopMenuTitleInit
 * WHAT IT DOES: Starts the shop menu's title, dark.
 * HOW: Sets the record and hands over to ShopMenuTitleUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuTitleInit(Caption *o) {
    o->x = -8;
    o->y = -0x5C;
    o->bright = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, ShopMenuTitleUpdate);
}

/*
 * @routine 8002E250 ShopMoneyDraw
 * WHAT IT DOES: Draws the money the player has.
 * HOW: A dark box, its heading, and the sum in six places with a G.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMoneyDraw(Caption *o) {
    char text[24];
    void *sheet;

    MenuShadeBoxDraw(o->x, o->y, 0x5000, 0x4000);
    sheet = MemoryAddress(loaded_blocks[SHEET_FRAME]);
    SheetSpriteDrawLit(o->x + 8, o->y + 4, sheet, 0x11, 0x20, 0x20, 0, o->bright, 0);
    sprintf(text, "%6dG", MONEY);
    AsciiTextDraw(o->x + 0x10, o->y + 0x10, text, 0, o->bright);
}

/*
 * @routine 8002E32C ShopMenuMoneyUpdate
 * WHAT IT DOES: Runs the money shown in the shop's menu.
 * HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu says it is
 *   closing, then moves 0x20 a frame until it is off the screen and frees
 *   itself.
 * Entry: o, the object. Exit: nothing.
 */
void ShopMenuMoneyUpdate(Caption *o) {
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
        DrawQueueAdd(&front_draw_list, ShopMoneyDraw, o);
    }
}

/*
 * @routine 8002E42C ShopMenuMoneyInit
 * WHAT IT DOES: Starts the money shown in the shop's menu, dark.
 * HOW: Sets the record and hands over to ShopMenuMoneyUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopMenuMoneyInit(Caption *o) {
    o->x = 0x30;
    o->y = 0x40;
    o->bright = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, ShopMenuMoneyUpdate);
}

/*
 * @routine 8002E468 ShopBoardsMoneyUpdate
 * WHAT IT DOES: Runs the money shown while a board is chosen.
 * HOW: Brightens by 0x26 a frame up to 0x100, waits until the menu's state is
 *   3, then moves 0x20 a frame until it is off the screen and frees itself.
 * Entry: o, the object. Exit: nothing.
 */
void ShopBoardsMoneyUpdate(Caption *o) {
    switch (o->state) {
    case FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == BOARDS_CLOSING) {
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
        DrawQueueAdd(&front_draw_list, ShopMoneyDraw, o);
    }
}

/*
 * @routine 8002E568 ShopBoardsMoneyInit
 * WHAT IT DOES: Starts the money shown while a board is chosen, dark.
 * HOW: Sets the record and hands over to ShopBoardsMoneyUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopBoardsMoneyInit(Caption *o) {
    o->x = 0x30;
    o->y = 0x40;
    o->bright = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, ShopBoardsMoneyUpdate);
}
