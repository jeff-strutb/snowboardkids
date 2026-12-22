/* What the paint shop's keeper says, and the window it stands in. */
#include "sbk2.h"

#define FRAMES shop_frames_sheet, shop_frames_sheet_end, 0x1548 /* the corners and signs of the windows */

typedef struct {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the scene's memory */
typedef struct {
    /* 0x000 */ View views[4];
    /* 0x760 */ u8 pad760[0x1C];
    /* 0x77C */ u16 timer;
    /* 0x77E */ u16 talk;       /* what the shopkeeper has to say, 0 once said */
    /* 0x780 */ s16 top;        /* the part of the board that is still old, from the middle */
    /* 0x782 */ s16 bottom;
    /* 0x784 */ u8 rows[4];     /* the places in designs the list shows */
    /* 0x788 */ u8 designs[17];
    /* 0x799 */ u8 row;         /* the one under the cursor */
    /* 0x79A */ u8 gone;        /* the board has left the picture */
    /* 0x79B */ u8 state;
    /* 0x79C */ u8 scroll;      /* 1 when the next one comes from the right or from above */
    /* 0x79D */ s8 moving;      /* boards that have not yet arrived */
    /* 0x79E */ u8 coming;      /* the board that slides in */
    /* 0x79F */ u8 leaving;     /* the board that slides out */
    /* 0x7A0 */ u8 dropped;     /* the place of the design that leaves the list */
    /* 0x7A1 */ s8 kind;
    /* 0x7A2 */ s8 level;
    /* 0x7A3 */ u8 interrupt;   /* the shopkeeper may be cut short */
    /* 0x7A4 */ u8 words;       /* which of his words are shown, 0 for none */
} PaintShop;

typedef struct {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ s16 alpha;
    /* 0xC */ u8 flip;
    /* 0xD */ u8 palette; /* another one plus 1, 0 for its own */
} Sprite; /* 0x10 */

typedef struct {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ u16 *text;
    /* 0x08 */ void *font;
    /* 0x0C */ s16 shade;
    /* 0x0E */ s16 alpha;
    /* 0x10 */ u8 color;
} Words;

extern u16 paint_shop_first_words[];  /* the first of his words */
extern u16 *paint_shop_words[]; /* all of them */
extern s16 paint_shop_word_places[];  /* where each begins */
extern u8 shop_frames_sheet[], shop_frames_sheet_end[]; /* in the cartridge */

void SheetSpriteDrawLit();
void LettersDrawLine();
void *LettersLoad(u8 which);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void PaintShopWordsDraw();
void PaintShopWordsEnd();
void PaintShopWindowDraw();
void PaintShopWindowEnd();

/*
 * @routine 80032F90 PaintShopWordsStart
 * WHAT IT DOES: Makes the line for the shopkeeper's words.
 * HOW: Loads the font and sets the first text.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWordsStart(Words *w) {
    void *font;

    font = LettersLoad(1);
    TaskSetEnd(PaintShopWordsEnd);
    w->x = paint_shop_word_places[0];
    w->y = -0x60;
    w->text = paint_shop_first_words;
    w->shade = 0xFF;
    w->alpha = 0xFF;
    w->font = font;
    w->color = 5;
    TaskSetStep(PaintShopWordsDraw);
}

/*
 * @routine 80033014 PaintShopWordsDraw
 * WHAT IT DOES: Draws the shopkeeper's words, if there are any.
 * HOW: The scene says which; each has a place of its own to begin.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWordsDraw(Words *w) {
    PaintShop *shop;

    shop = SceneMemory();
    if (shop->words != 0) {
        w->x = paint_shop_word_places[shop->words - 1];
        w->text = paint_shop_words[shop->words - 1];
        DrawAdd(9, 7, LettersDrawLine, w);
    }
}

/*
 * @routine 80033088 PaintShopWordsEnd
 * WHAT IT DOES: Gives back the file the words used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWordsEnd(Words *w) {
    w->font = BlockFree(w->font);
}

/*
 * @routine 800330B4 PaintShopWindowStart
 * WHAT IT DOES: Makes the window round the shopkeeper's words.
 * HOW: Four pieces, two by two.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWindowStart(Sprite *pieces) {
    void *sheet;
    s32 i;

    sheet = LoadPacked(FRAMES);
    TaskSetEnd(PaintShopWindowEnd);
    for (i = 0; i < 4; i++) {
        if (i & 1) {
            pieces[i].x = -0x80;
        } else {
            pieces[i].x = 0;
        }
        pieces[i].y = i / 2 * 0x10 - 0x66;
        pieces[i].sheet = sheet;
        pieces[i].frame = i;
        pieces[i].alpha = 0xFF;
        pieces[i].palette = 0;
        pieces[i].flip = 1;
    }
    TaskSetStep(PaintShopWindowDraw);
}

/*
 * @routine 8003316C PaintShopWindowDraw
 * WHAT IT DOES: Draws the window while the shopkeeper has words to show.
 * HOW: Behind the words.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWindowDraw(Sprite *pieces) {
    PaintShop *shop;
    s32 i;

    shop = SceneMemory();
    if (shop->words != 0) {
        for (i = 0; i < 4; i++) {
            DrawAdd(9, 1, SheetSpriteDrawLit, &pieces[i]);
        }
    }
}

/*
 * @routine 800331CC PaintShopWindowEnd
 * WHAT IT DOES: Gives back the file the window used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWindowEnd(Sprite *pieces) {
    pieces[0].sheet = BlockFree(pieces[0].sheet);
}
