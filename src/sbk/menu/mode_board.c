/* The main menu's board: the panel the text about a mode is written on. */
#include "sbk.h"

#define SPRITES MemoryAddress(loaded_blocks[0x21])   /* the menu's sprite sheet */

typedef struct ModeBoard {
    OBJECT_HEAD(ModeBoard);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    u8 state;   /* 0x1C */
} ModeBoard;

enum { SLIDE_IN, WAIT, SLIDE_OUT, GONE };

extern s16 loaded_blocks[];    /* what each loaded file is known by */
extern void *front_draw_list;    /* the list of things to draw */

void SheetSpriteDraw(s16 x, s16 y, void *sprites, u16 frame, s32 scaleX, s32 scaleY, s32 flip, s32 colour);
void *MemoryAddress(s32 file);
void ObjectSetUpdate();
void ObjectFree();
void DrawQueueAdd();

/*
 * @routine 8001958C ModeBoardDraw
 * WHAT IT DOES: Draws the board under the main menu's text.
 * HOW: Four sprites, 0x40 apart.
 * Entry: the board. Exit: nothing.
 */
void ModeBoardDraw(ModeBoard *o) {
    SheetSpriteDraw(o->x, o->y, SPRITES, 3, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0x40, o->y, SPRITES, 4, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x, o->y + 0x40, SPRITES, 5, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0x40, o->y + 0x40, SPRITES, 6, 0x20, 0x20, 0, 0);
}

/*
 * @routine 800196CC ModeBoardUpdate
 * WHAT IT DOES: Slides the main menu's board in from the left, and out again
 *   when a mode has been chosen.
 * HOW: 0x20 a frame both ways.
 * Entry: the board. Exit: nothing; it frees itself when it is gone.
 */
void ModeBoardUpdate(ModeBoard *o) {
    switch (o->state) {
    case SLIDE_IN:
        o->x += 0x20;
        if (o->x >= -0x88) {
            o->x = -0x88;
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
        if (o->x < -0x10D) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModeBoardDraw, o);
    }
}

/*
 * @routine 800197CC ModeBoardInit
 * WHAT IT DOES: Sets up the main menu's board, left of the screen.
 * HOW: Its place; the state is 0 already in a new object.
 * Entry: the board. Exit: nothing.
 */
void ModeBoardInit(ModeBoard *o) {
    o->x = -0x108;
    o->y = 8;
    ObjectSetUpdate(o, ModeBoardUpdate);
}
