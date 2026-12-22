/* What the paint shop's keeper says, and the window it stands in. */
#include "sbk2.h"
#include "shop.h"

extern u16 paint_shop_first_words[];  /* the first of his words */
extern u16 *paint_shop_words[]; /* all of them */
extern s16 paint_shop_word_places[];  /* where each begins */

/*
 * @routine 80032F90 PaintShopWordsStart
 * WHAT IT DOES: Makes the line for the shopkeeper's words.
 * HOW: Loads the font and sets the first text.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWordsStart(Letters *w) {
    const SpriteSheet *font;

    font = LettersLoad(1);
    TaskSetEnd(PaintShopWordsEnd);
    w->x = paint_shop_word_places[0];
    w->y = -0x60;
    w->text = paint_shop_first_words;
    w->bright = 0xFF;
    w->alpha = 0xFF;
    w->sheet = font;
    w->palette = 5;
    TaskSetStep(PaintShopWordsDraw);
}

/*
 * @routine 80033014 PaintShopWordsDraw
 * WHAT IT DOES: Draws the shopkeeper's words, if there are any.
 * HOW: The scene says which; each has a place of its own to begin.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWordsDraw(Letters *w) {
    PaintShop *shop;

    shop = SceneMemory();
    if (shop->words != 0) {
        if (w->text != paint_shop_words[shop->words - 1]) {
            DrawCut(w);
        }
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
void PaintShopWordsEnd(Letters *w) {
    w->sheet = BlockFree(w->sheet);
}

/*
 * @routine 800330B4 PaintShopWindowStart
 * WHAT IT DOES: Makes the window round the shopkeeper's words.
 * HOW: Four pieces, two by two.
 * Entry: the task. Exit: nothing.
 */
void PaintShopWindowStart(LitSprite *pieces) {
    const SpriteSheet *sheet;
    s32 i;

    sheet = LoadPacked(FILE_SHOP_FRAMES);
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
        pieces[i].bright = 0xFF;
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
void PaintShopWindowDraw(LitSprite *pieces) {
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
void PaintShopWindowEnd(LitSprite *pieces) {
    pieces[0].sheet = BlockFree(pieces[0].sheet);
}
