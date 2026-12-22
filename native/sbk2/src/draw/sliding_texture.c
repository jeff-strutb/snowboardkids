/* Models whose texture slides over them, as running water or a beam of light:
 * they bind their own picture before they are drawn. There are two sets of the
 * routines, for plain models and for see-through ones. */
#include "sbk2.h"

/*
 * @routine 80004920 SlidingTextureLoad
 * WHAT IT DOES: Binds the picture of a model whose texture slides, at the place it has slid to.
 * HOW: Pictures have 16 or 256 colours. The window on the picture starts at the texture's place and is as large as
 *   the picture, so the picture wraps around; how many bits wide it is comes from its size, which is a power of two.
 * Entry: the model. Exit: nothing.
 */
void SlidingTextureLoad(SlidingPart *m) {
    const SheetPicture *picture;
    s32 masks;
    s32 maskt;

    gDPSetTextureLUT(draw_list_end++, G_TT_RGBA16);
    drawn_last = -1;
    picture = &m->pictures->pictures[m->picture];
    for (masks = 0; masks < 16 && !(picture->width >> masks & 1); masks++) {
    }
    for (maskt = 0; maskt < 16 && !(picture->height >> maskt & 1); maskt++) {
    }
    gxBindTexture(draw_list_end++, G_TX_RENDERTILE, picture->image, 0, 0, 0, G_TX_WRAP, G_TX_WRAP, masks, maskt, 0, 0,
                  m->s, m->t, picture->width, picture->height);
    if (m->is_8bit == 0) {
        gDPLoadTLUT_pal16(draw_list_end++, 0, SheetPalette(m->pictures, picture, picture->palette + m->palette));
    } else {
        gDPLoadTLUT_pal256(draw_list_end++, SheetPalette(m->pictures, picture, picture->palette));
    }
}

/*
 * @routine 80004F74 SlidingDrawSolid
 * WHAT IT DOES: Draws the solid part of such a model.
 * HOW: Binds its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingDrawSolid(SlidingPart *m) {
    SlidingTextureLoad(m);
    ModelDrawFirst(&m->part);
}

/*
 * @routine 80004FA0 SlidingDrawClear
 * WHAT IT DOES: Draws the clear part of such a model.
 * HOW: Binds its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingDrawClear(SlidingPart *m) {
    SlidingTextureLoad(m);
    ModelDrawSecond(&m->part);
}

/*
 * @routine 80004FCC SlidingDrawLast
 * WHAT IT DOES: Draws the last part of such a model.
 * HOW: Binds its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingDrawLast(SlidingPart *m) {
    SlidingTextureLoad(m);
    ModelDrawThird(&m->part);
}

/*
 * @routine 80004FF8 SlidingAdd
 * WHAT IT DOES: Asks for a model whose texture slides to be drawn.
 * HOW: Puts each of its three lists into the view's order of drawing, if the model has it.
 * Entry: the view's number, the model. Exit: nothing.
 */
void SlidingAdd(u16 view, SlidingPart *m) {
    m->part.matrix = NULL;
    if (m->part.lists->pass[0] != NULL) {
        DrawAdd(view, 1, SlidingDrawSolid, m);
    }
    if (m->part.lists->pass[1] != NULL) {
        DrawAdd(view, 3, SlidingDrawClear, m);
    }
    if (m->part.lists->pass[2] != NULL) {
        DrawAdd(view, 5, SlidingDrawLast, m);
    }
}

/*
 * @routine 80005094 SlidingFadedTextureLoad
 * WHAT IT DOES: Binds the picture of a model whose texture slides, at the place it has slid to.
 * HOW: The same as SlidingTextureLoad, for the other set of routines.
 * Entry: the model. Exit: nothing.
 */
void SlidingFadedTextureLoad(SlidingPart *m) {
    SlidingTextureLoad(m);
}

/*
 * @routine 800056E8 SlidingFadedDrawSolid
 * WHAT IT DOES: Draws the solid part of such a model.
 * HOW: Binds its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingFadedDrawSolid(SlidingPart *m) {
    SlidingFadedTextureLoad(m);
    FadedModelDrawFirst(&m->part);
}

/*
 * @routine 80005714 SlidingFadedDrawClear
 * WHAT IT DOES: Draws the clear part of such a model.
 * HOW: Binds its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingFadedDrawClear(SlidingPart *m) {
    SlidingFadedTextureLoad(m);
    FadedModelDrawSecond(&m->part);
}

/*
 * @routine 80005740 SlidingFadedDrawLast
 * WHAT IT DOES: Draws the last part of such a model.
 * HOW: Binds its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingFadedDrawLast(SlidingPart *m) {
    SlidingFadedTextureLoad(m);
    FadedModelDrawThird(&m->part);
}

/*
 * @routine 8000576C SlidingFadedAdd
 * WHAT IT DOES: Asks for a see-through model whose texture slides to be drawn.
 * HOW: As SlidingAdd, with the other set of routines.
 * Entry: the view's number, the model. Exit: nothing.
 */
void SlidingFadedAdd(u16 view, SlidingPart *m) {
    m->part.matrix = NULL;
    if (m->part.lists->pass[0] != NULL) {
        DrawAdd(view, 1, SlidingFadedDrawSolid, m);
    }
    if (m->part.lists->pass[1] != NULL) {
        DrawAdd(view, 3, SlidingFadedDrawClear, m);
    }
    if (m->part.lists->pass[2] != NULL) {
        DrawAdd(view, 5, SlidingFadedDrawLast, m);
    }
}
