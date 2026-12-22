/* What stands before the main menu's pictures and board: the cursor, the text
 * about the mode, the heading and the player's money. */
#include "sbk.h"

#define SPRITES MemoryAddress(loaded_blocks[0x21])   /* the menu's sprite sheet */
#define SHOP 3
#define SHOP_SHUT 5

typedef struct ModeCursor {
    OBJECT_HEAD(ModeCursor);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 alpha;  /* 0x1C: 0x100 is solid */
    u8 state;   /* 0x1E */
    u8 phase;   /* 0x1F: of its pulse, 0 to 0x1F */
} ModeCursor;

/* The text, the heading and the money. */
typedef struct ModePart {
    OBJECT_HEAD(ModePart);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 alpha;  /* 0x1C */
    u8 state;   /* 0x1E */
} ModePart;

/* What the parts of the main menu tell the routine that runs it. */
typedef struct ModeMenu {
    u8 cursor;          /* 0: the cursor's state */
    s16 cursor_alpha;   /* 2 */
    s16 text_alpha;     /* 4 */
} ModeMenu;

enum { FADE_IN, WAIT, SLIDE_OUT, GONE };
enum { CURSOR_FADE_IN, CURSOR_PULSE, CURSOR_CHOSEN, CURSOR_OUT, CURSOR_GONE };

#ifndef G_IM_FMT_I
#define G_IM_FMT_I          4
#endif
#ifndef G_IM_SIZ_4b
#endif
#ifndef G_TX_LOADTILE
#endif
#ifndef G_TX_RENDERTILE
#endif
#ifndef G_TX_CLAMP
#endif
#ifndef G_TT_NONE
#define G_TT_NONE           0
#endif
#ifndef G_RM_XLU_SURF
#endif
#ifndef gDPLoadTextureTile_4b
#endif
/* the texture times the primitive colour, with the primitive's alpha */
#define COMBINE_PRIM_0      0x11FE23
#define COMBINE_PRIM_1      0xFFFFF7FB

extern s16 loaded_blocks[];        /* what each loaded file is known by */
extern u16 mode_texts[][70];    /* the text about each mode */
extern u8 white_texture[];         /* a white texture, 16 by 8 of 4 bits */
extern Gfx flat_dl[];        /* sets drawing back to what sprites need */
extern u8 menu_mode;           /* the mode the cursor is on */
extern ModeMenu mode_menu;
extern Gfx *gfx_next;         /* where the next drawing command goes */
extern void *front_draw_list;        /* the list of things to draw */
extern s16 view_middle_x;          /* the middle of what is drawn to */
extern s16 view_middle_y;

void SheetSpriteDrawLit(s16 x, s16 y, void *sprites, u16 frame, s32 scaleX, s32 scaleY, s32 flip, s32 alpha, s32 colour);
void TextDrawColour(s16 x, s16 y, u16 *text, s32 narrow, s32 alpha, s32 colour);
void AsciiTextDraw(s16 x, s16 y, char *text, u16 colour, s32 alpha);
void *MemoryAddress(s32 file);
void ObjectSetUpdate();
void ObjectFree();
void DrawQueueAdd();
int sprintf(char *out, const char *format, ...);
void MenuShadeBoxDraw(s16 x, s16 y, u16 scaleX, u16 scaleY);

/*
 * @routine 8001B254 ModeCursorDraw
 * WHAT IT DOES: Draws the main menu's cursor behind the name of the mode it is
 *   on.
 * HOW: One sprite, 20 lines a mode, with its own alpha.
 * Entry: the cursor. Exit: nothing.
 */
void ModeCursorDraw(ModeCursor *o) {
    SheetSpriteDrawLit(o->x, o->y + menu_mode * 20, SPRITES, 7, 0x20, 0x20, 0, o->alpha, 0);
}

/*
 * @routine 8001B2D8 ModeCursorUpdate
 * WHAT IT DOES: Runs the main menu's cursor: fades it in, pulses it, holds it
 *   when a mode is chosen, slides it out to the left.
 * HOW: The menu may set state and alpha through mode_menu; the cursor leaves
 *   its state there each frame. The pulse takes 9 from alpha for 16 frames and
 *   gives it back for 16.
 * Entry: the cursor. Exit: nothing; it frees itself when it is gone.
 */
void ModeCursorUpdate(Object *arg) {
    ModeCursor *o = (ModeCursor *)arg;

    if (mode_menu.cursor != o->state) {
        o->state = mode_menu.cursor;
        o->alpha = mode_menu.cursor_alpha;
    }
    switch (o->state) {
    case CURSOR_FADE_IN:
        o->alpha += 0x26;
        if (o->alpha >= 0x100) {
            o->alpha = 0x100;
            o->state = CURSOR_PULSE;
        }
        break;
    case CURSOR_PULSE:
        if (o->phase < 0x10) {
            o->alpha -= 9;
        } else {
            o->alpha += 9;
        }
        o->phase = (o->phase + 1) & 0x1F;
        break;
    case CURSOR_CHOSEN:
        if (riders[0].menu_stage == 1) {
            o->state = CURSOR_OUT;
        }
        break;
    case CURSOR_OUT:
        o->x -= 0x20;
        if (o->x < -0xEF) {
            o->state = CURSOR_GONE;
        }
        break;
    case CURSOR_GONE:
        break;
    }
    mode_menu.cursor = o->state;
    if (o->state == CURSOR_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModeCursorDraw, o);
    }
}

/*
 * @routine 8001B454 ModeCursorInit
 * WHAT IT DOES: Sets up the main menu's cursor on the first name, unseen.
 * HOW: Its place and state, then on as ModeCursorUpdate.
 * Entry: the cursor. Exit: nothing.
 */
void ModeCursorInit(ModeCursor *o) {
    o->x = -0x7C;
    o->y = -0x60;
    o->alpha = 0;
    o->state = CURSOR_FADE_IN;
    o->phase = 0;
    ObjectSetUpdate(o, ModeCursorUpdate);
}

/*
 * @routine 8001B494 ModeTextDraw
 * WHAT IT DOES: Writes the text about the mode under the cursor on the board.
 * HOW: A line of the table for each mode; the board shop has a second one,
 *   for when it is shut (the first rider's chosen_character is 5).
 * Entry: the text. Exit: nothing.
 */
void ModeTextDraw(ModePart *o) {
    u8 text;

    if (menu_mode == SHOP && riders[0].chosen_character == 5) {
        text = SHOP_SHUT;
    } else {
        text = menu_mode;
    }
    TextDrawColour(o->x, o->y, mode_texts[text], 1, o->alpha, 0);
}

/*
 * @routine 8001B520 ModeTextUpdate
 * WHAT IT DOES: Fades the main menu's text in, and slides it out to the left
 *   once a mode is chosen.
 * HOW: Leaves its alpha in mode_menu: the menu takes no buttons before it is
 *   solid.
 * Entry: the text. Exit: nothing; it frees itself when it is gone.
 */
void ModeTextUpdate(ModePart *o) {
    switch (o->state) {
    case FADE_IN:
        o->alpha += 0x26;
        if (o->alpha >= 0x100) {
            o->alpha = 0x100;
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == 1) {
            o->state = SLIDE_OUT;
        }
        break;
    case SLIDE_OUT:
        o->x -= 0x20;
        if (o->x < -0xFF) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    mode_menu.text_alpha = o->alpha;
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModeTextDraw, o);
    }
}

/*
 * @routine 8001B638 ModeTextInit
 * WHAT IT DOES: Sets up the main menu's text on its board, unseen.
 * HOW: Its place and state, then on as ModeTextUpdate.
 * Entry: the text. Exit: nothing.
 */
void ModeTextInit(ModePart *o) {
    o->x = -0x84;
    o->y = 0xC;
    o->alpha = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, ModeTextUpdate);
}

/*
 * @routine 8001B674 ModeHeadingDraw
 * WHAT IT DOES: Draws the main menu's heading.
 * HOW: The sheet's first sprite with its own alpha.
 * Entry: the heading. Exit: nothing.
 */
void ModeHeadingDraw(ModePart *o) {
    SheetSpriteDrawLit(o->x, o->y, SPRITES, 0, 0x20, 0x20, 0, o->alpha, 0);
}

/*
 * @routine 8001B6D8 ModeHeadingUpdate
 * WHAT IT DOES: Fades the main menu's heading in, and slides it out to the
 *   right once a mode is chosen.
 * HOW: 0x26 of alpha, then 0x20 of x a frame.
 * Entry: the heading. Exit: nothing; it frees itself when it is gone.
 */
void ModeHeadingUpdate(ModePart *o) {
    switch (o->state) {
    case FADE_IN:
        o->alpha += 0x26;
        if (o->alpha >= 0x100) {
            o->alpha = 0x100;
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == 1) {
            o->state = SLIDE_OUT;
        }
        break;
    case SLIDE_OUT:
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
        DrawQueueAdd(&front_draw_list, ModeHeadingDraw, o);
    }
}

/*
 * @routine 8001B7D8 ModeHeadingInit
 * WHAT IT DOES: Sets up the main menu's heading, unseen.
 * HOW: Its place and state, then on as ModeHeadingUpdate.
 * Entry: the heading. Exit: nothing.
 */
void ModeHeadingInit(ModePart *o) {
    o->x = -8;
    o->y = -0x5C;
    o->alpha = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, ModeHeadingUpdate);
}

/*
 * @routine 8001B814 ModeMoneyDraw
 * WHAT IT DOES: Draws the first rider's money in the main menu.
 * HOW: A dark box, a label and the sum.
 * Entry: the money. Exit: nothing.
 */
void ModeMoneyDraw(ModePart *o) {
    char text[24];

    MenuShadeBoxDraw(o->x, o->y, 0x5000, 0x4000);
    SheetSpriteDrawLit(o->x + 8, o->y + 4, SPRITES, 0x11, 0x20, 0x20, 0, o->alpha, 0);
    sprintf(text, "%6dG", riders[0].money);
    AsciiTextDraw(o->x + 0x10, o->y + 0x10, text, 0, o->alpha);
}

/*
 * @routine 8001B8F0 ModeMoneyUpdate
 * WHAT IT DOES: Fades the money in, and slides it out to the right once a mode
 *   is chosen.
 * HOW: 0x26 of alpha, then 0x20 of x a frame.
 * Entry: the money. Exit: nothing; it frees itself when it is gone.
 */
void ModeMoneyUpdate(ModePart *o) {
    switch (o->state) {
    case FADE_IN:
        o->alpha += 0x26;
        if (o->alpha >= 0x100) {
            o->alpha = 0x100;
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == 1) {
            o->state = SLIDE_OUT;
        }
        break;
    case SLIDE_OUT:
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
        DrawQueueAdd(&front_draw_list, ModeMoneyDraw, o);
    }
}

/*
 * @routine 8001B9F0 ModeMoneyInit
 * WHAT IT DOES: Sets up the money in the main menu, unseen.
 * HOW: Its place and state, then on as ModeMoneyUpdate.
 * Entry: the money. Exit: nothing.
 */
void ModeMoneyInit(ModePart *o) {
    o->x = 0x30;
    o->y = 0x40;
    o->alpha = 0;
    o->state = FADE_IN;
    ObjectSetUpdate(o, ModeMoneyUpdate);
}

/*
 * @routine 8001BA2C MenuShadeBoxDraw
 * WHAT IT DOES: Draws the dark see-through box menus put behind their figures.
 * HOW: A white texture of 16 by 8 stretched, black at alpha 100; the drawing
 *   state is set back by a list of commands at the end.
 * Entry: the box's place from the middle of the screen; its size as a scale of
 *   16 by 8, 0x1000 is one. Exit: nothing.
 */
void MenuShadeBoxDraw(s16 x, s16 y, u16 scaleX, u16 scaleY) {
    s32 left;
    s32 top;
    s32 width;
    s32 height;
    s32 unused[3];

    gDPPipeSync(gfx_next++);
    gDPSetTextureLUT(gfx_next++, G_TT_NONE);
    gDPSetCombine(gfx_next++, COMBINE_PRIM_0, COMBINE_PRIM_1);
    gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
    gDPLoadTextureTile_4b(gfx_next++, white_texture, G_IM_FMT_I, 16, 8, 0, 0, 16, 8, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, 100);
    width = ((scaleX * 16) << 2) / 0x1000;
    height = ((scaleY * 8) << 2) / 0x1000;
    left = (x + view_middle_x) << 2;
    top = (y + view_middle_y) << 2;
    gSPTextureRectangle(gfx_next++, left, top, width + left, height + top, G_TX_RENDERTILE, 0, 0, (u16)(0x400000 / scaleX), (u16)(0x400000 / scaleY));
    gSPDisplayList(gfx_next++, flat_dl);
}
