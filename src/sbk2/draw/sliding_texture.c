/* Models whose texture slides over them, as running water or a beam of light:
 * they load their own picture before they are drawn. There are two sets of the
 * routines, for plain models and for see-through ones. */
#include "sbk2.h"

#define TLUT_RGBA16 (2 << 14)

/* a whole picture of 8 bits a dot */
#define TXL2WORDS_8b(w)     MAX(1, (w) / 8)
#define CALC_DXT_8b(w)      (((1 << 11) + TXL2WORDS_8b(w) - 1) / TXL2WORDS_8b(w))
#define gDPLoadTextureBlock_8b(pkt, timg, fmt, width, height, pal, cms, cmt, masks, maskt, shifts, shiftt) \
{ \
    gDPSetTextureImage(pkt, fmt, G_IM_SIZ_16b, 1, timg); \
    gDPSetTile(pkt, fmt, G_IM_SIZ_16b, 0, 0, G_TX_LOADTILE, 0, cmt, maskt, shiftt, cms, masks, shifts); \
    gDPLoadSync(pkt); \
    gDPLoadBlock(pkt, G_TX_LOADTILE, 0, 0, (((width) * (height) + 1) >> 1) - 1, CALC_DXT_8b(width)); \
    gDPPipeSync(pkt); \
    gDPSetTile(pkt, fmt, G_IM_SIZ_8b, (((width) + 7) >> 3), 0, G_TX_RENDERTILE, pal, cmt, maskt, shiftt, cms, masks, shifts); \
    gDPSetTileSize(pkt, G_TX_RENDERTILE, 0, 0, ((width) - 1) << 2, ((height) - 1) << 2); \
}

/* A model's display lists, by the order they are drawn in. */
typedef struct ModelLists {
    s32 unk0;
    void *solid;
    void *clear;
    void *over;
} ModelLists;

typedef struct ModelPart {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelLists *lists;
    /* 0x24 */ void *display;
    /* 0x28 */ void *texture;
    /* 0x2C */ void *palette;
    /* 0x30 */ void *matrix;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} ModelPart; /* 0x3C */

/* A model whose texture slides over it. */
typedef struct SlidingPart {
    /* 0x00 */ ModelPart part;
    /* 0x3C */ void *pictures;
    /* 0x40 */ s32 pad40;
    /* 0x44 */ s16 s;
    /* 0x46 */ s16 t;
    /* 0x48 */ s16 step_s;
    /* 0x4A */ s16 step_t;
    /* 0x4C */ s16 picture;
    /* 0x4E */ s16 is_8bit;
    /* 0x50 */ s16 palette;
} SlidingPart; /* 0x54 */

typedef struct Texture {
    void *image;
    u16 *palette;
    u16 width;
    u16 height;
} Texture;

extern Gfx *draw_list_end;  /* where the next drawing command goes */
extern s16 drawn_last;   /* what the drawing is set for, -1 nothing known */

void SheetFindPicture(void *pictures, u16 picture, Texture *to);
void ModelDrawFirst(ModelPart *part);
void ModelDrawSecond(ModelPart *part);
void ModelDrawThird(ModelPart *part);
void FadedModelDrawFirst(ModelPart *part);
void FadedModelDrawSecond(ModelPart *part);
void FadedModelDrawThird(ModelPart *part);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *what);

/*
 * @routine 80004920 SlidingTextureLoad
 * WHAT IT DOES: Loads the picture of a model whose texture slides, at the place it has slid to.
 * HOW: Pictures have 16 or 256 colours. The tile starts at the texture's place and is as large as the picture, so the picture wraps around; how many bits wide it is comes from its size, which is a power of two.
 * Entry: the model. Exit: nothing.
 */
void SlidingTextureLoad(SlidingPart *m) {
    Texture texture;
    u16 *palette;
    s32 size;
    s32 masks;
    s32 maskt;

    gDPPipeSync(draw_list_end++);
    gDPSetTextureLUT(draw_list_end++, TLUT_RGBA16);
    drawn_last = -1;
    SheetFindPicture(m->pictures, m->picture, &texture);
    size = texture.width;
    for (masks = 0; masks < 16; masks++) {
        if (size & 1) {
            break;
        }
        size >>= 1;
    }
    size = texture.height;
    for (maskt = 0; maskt < 16; maskt++) {
        if (size & 1) {
            break;
        }
        size >>= 1;
    }
    if (m->is_8bit == 0) {
        palette = texture.palette + m->palette * 16;
        gDPLoadTextureBlock_4b(draw_list_end++, texture.image, G_IM_FMT_CI, texture.width, texture.height, 0, G_TX_WRAP, G_TX_WRAP, masks, maskt, 0, 0);
        gDPSetTileSize(draw_list_end++, G_TX_RENDERTILE, m->s, m->t, (texture.width + m->s - 1) << 2, (texture.height + m->t - 1) << 2);
        gDPLoadTLUT_pal16(draw_list_end++, 0, palette);
    } else {
        gDPLoadTextureBlock_8b(draw_list_end++, texture.image, G_IM_FMT_CI, texture.width, texture.height, 0, G_TX_WRAP, G_TX_WRAP, masks, maskt, 0, 0);
        gDPSetTileSize(draw_list_end++, G_TX_RENDERTILE, m->s, m->t, (texture.width + m->s - 1) << 2, (texture.height + m->t - 1) << 2);
        gDPLoadTLUT_pal256(draw_list_end++, texture.palette);
    }
}

/*
 * @routine 80004F74 SlidingDrawSolid
 * WHAT IT DOES: Draws the solid part of such a model.
 * HOW: Loads its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingDrawSolid(SlidingPart *m) {
    SlidingTextureLoad(m);
    ModelDrawFirst(&m->part);
}

/*
 * @routine 80004FA0 SlidingDrawClear
 * WHAT IT DOES: Draws the clear part of such a model.
 * HOW: Loads its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingDrawClear(SlidingPart *m) {
    SlidingTextureLoad(m);
    ModelDrawSecond(&m->part);
}

/*
 * @routine 80004FCC SlidingDrawLast
 * WHAT IT DOES: Draws the last part of such a model.
 * HOW: Loads its picture first, then draws it as any other.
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
    if (m->part.lists->solid != NULL) {
        DrawAdd(view, 1, SlidingDrawSolid, m);
    }
    if (m->part.lists->clear != NULL) {
        DrawAdd(view, 3, SlidingDrawClear, m);
    }
    if (m->part.lists->over != NULL) {
        DrawAdd(view, 5, SlidingDrawLast, m);
    }
}

/*
 * @routine 80005094 SlidingFadedTextureLoad
 * WHAT IT DOES: Loads the picture of a model whose texture slides, at the place it has slid to.
 * HOW: The same as SlidingTextureLoad, for the other set of routines. Pictures have 16 or 256 colours. The tile starts at the texture's place and is as large as the picture, so the picture wraps around; how many bits wide it is comes from its size, which is a power of two.
 * Entry: the model. Exit: nothing.
 */
void SlidingFadedTextureLoad(SlidingPart *m) {
    Texture texture;
    u16 *palette;
    s32 size;
    s32 masks;
    s32 maskt;

    gDPPipeSync(draw_list_end++);
    gDPSetTextureLUT(draw_list_end++, TLUT_RGBA16);
    drawn_last = -1;
    SheetFindPicture(m->pictures, m->picture, &texture);
    size = texture.width;
    for (masks = 0; masks < 16; masks++) {
        if (size & 1) {
            break;
        }
        size >>= 1;
    }
    size = texture.height;
    for (maskt = 0; maskt < 16; maskt++) {
        if (size & 1) {
            break;
        }
        size >>= 1;
    }
    if (m->is_8bit == 0) {
        palette = texture.palette + m->palette * 16;
        gDPLoadTextureBlock_4b(draw_list_end++, texture.image, G_IM_FMT_CI, texture.width, texture.height, 0, G_TX_WRAP, G_TX_WRAP, masks, maskt, 0, 0);
        gDPSetTileSize(draw_list_end++, G_TX_RENDERTILE, m->s, m->t, (texture.width + m->s - 1) << 2, (texture.height + m->t - 1) << 2);
        gDPLoadTLUT_pal16(draw_list_end++, 0, palette);
    } else {
        gDPLoadTextureBlock_8b(draw_list_end++, texture.image, G_IM_FMT_CI, texture.width, texture.height, 0, G_TX_WRAP, G_TX_WRAP, masks, maskt, 0, 0);
        gDPSetTileSize(draw_list_end++, G_TX_RENDERTILE, m->s, m->t, (texture.width + m->s - 1) << 2, (texture.height + m->t - 1) << 2);
        gDPLoadTLUT_pal256(draw_list_end++, texture.palette);
    }
}

/*
 * @routine 800056E8 SlidingFadedDrawSolid
 * WHAT IT DOES: Draws the solid part of such a model.
 * HOW: Loads its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingFadedDrawSolid(SlidingPart *m) {
    SlidingFadedTextureLoad(m);
    FadedModelDrawFirst(&m->part);
}

/*
 * @routine 80005714 SlidingFadedDrawClear
 * WHAT IT DOES: Draws the clear part of such a model.
 * HOW: Loads its picture first, then draws it as any other.
 * Entry: the model. Exit: nothing.
 */
void SlidingFadedDrawClear(SlidingPart *m) {
    SlidingFadedTextureLoad(m);
    FadedModelDrawSecond(&m->part);
}

/*
 * @routine 80005740 SlidingFadedDrawLast
 * WHAT IT DOES: Draws the last part of such a model.
 * HOW: Loads its picture first, then draws it as any other.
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
    if (m->part.lists->solid != NULL) {
        DrawAdd(view, 1, SlidingFadedDrawSolid, m);
    }
    if (m->part.lists->clear != NULL) {
        DrawAdd(view, 3, SlidingFadedDrawClear, m);
    }
    if (m->part.lists->over != NULL) {
        DrawAdd(view, 5, SlidingFadedDrawLast, m);
    }
}
