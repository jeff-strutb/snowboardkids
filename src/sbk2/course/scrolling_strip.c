/* Parts of a course whose picture moves over them all the time, such as water. */
#include "sbk2.h"

/* a list of drawings for a model: solid, cut out, see-through */
typedef struct ModelParts {
    s32 pad00;
    Gfx *solid;
    Gfx *cut_out;
    Gfx *clear;
} ModelParts; /* 0x10 */

/* one piece of a model, as the drawing routines take it */
typedef struct Model {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ u8 pad34[8];
} Model; /* 0x3C */

typedef struct Image {
    void *image;
    void *palette;
    u16 width;
    u16 height;
} Image; /* 0xC */

typedef struct ScrollingStrip {
    /* 0x00 */ Model strip;
    /* 0x3C */ void *pictures;
    /* 0x40 */ s32 pad40;
    /* 0x44 */ s16 s;           /* how far the picture has moved, in quarter dots */
    /* 0x46 */ s16 t;
    /* 0x48 */ s16 course;
    /* 0x4A */ s16 speed_s;
    /* 0x4C */ s16 speed_t;
    /* 0x4E */ s16 picture;
    /* 0x50 */ s16 many_colors; /* 256 instead of 16 */
} ScrollingStrip;

extern Xform identity_matrix;     /* the identity */
extern Gfx *draw_list_end;      /* where the display list goes on */
extern s16 drawn_last;       /* the last picture loaded */

#define G_TT_RGBA16         (2 << G_MDSFT_TEXTLUT)
/* a whole picture of 8 bits a dot */
#define TXL2WORDS_8b(w)     MAX(1, (w) / 8)
#define CALC_DXT_8b(w)      (((1 << 11) + TXL2WORDS_8b(w) - 1) / TXL2WORDS_8b(w))
#define gDPLoadTextureBlock_8b(pkt, timg, fmt, width, height, pal, cms, cmt, masks, maskt, shifts, shiftt) \
{                                                                       \
    gDPSetTextureImage(pkt, fmt, G_IM_SIZ_16b, 1, timg);                \
    gDPSetTile(pkt, fmt, G_IM_SIZ_16b, 0, 0, G_TX_LOADTILE, 0, cmt, maskt, shiftt, cms, masks, shifts); \
    gDPLoadSync(pkt);                                                   \
    gDPLoadBlock(pkt, G_TX_LOADTILE, 0, 0, (((width) * (height) + 1) >> 1) - 1, CALC_DXT_8b(width)); \
    gDPPipeSync(pkt);                                                   \
    gDPSetTile(pkt, fmt, G_IM_SIZ_8b, (((width) + 7) >> 3), 0, G_TX_RENDERTILE, pal, cmt, maskt, shiftt, cms, masks, shifts); \
    gDPSetTileSize(pkt, G_TX_RENDERTILE, 0, 0, ((width) - 1) << 2, ((height) - 1) << 2); \
}

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *CourseLoadSecondFile(s32 course);
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *o);
void SheetFindPicture(void *bank, u16 index, Image *found);
void FullModelDrawFirst(ScrollingStrip *o);
void FullModelDrawSecond(ScrollingStrip *o);
void FullModelDrawThird(ScrollingStrip *o);
void ScrollingStripRun(ScrollingStrip *o);
void ScrollingStripFree(ScrollingStrip *o);
void ScrollingStripDrawSolid(ScrollingStrip *o);
void ScrollingStripDrawCutOut(ScrollingStrip *o);
void ScrollingStripDrawClear(ScrollingStrip *o);

/*
 * @routine 800465A8 ScrollingStripLoad
 * WHAT IT DOES: Loads what a scrolling strip needs.
 * HOW: The course's model files and its pictures.
 * Entry: the task, filled in by its maker. Exit: nothing.
 */
void ScrollingStripLoad(ScrollingStrip *o) {
    o->strip.shapes = CourseLoadPlainFile(o->course);
    o->strip.pictures = CourseLoadThirdFile(o->course);
    o->strip.more_pictures = 0;
    o->strip.at = identity_matrix;
    o->pictures = CourseLoadSecondFile(o->course);
    o->s = 0;
    o->t = 0;
    TaskSetEnd(ScrollingStripFree);
    TaskSetStep(ScrollingStripRun);
}

/*
 * @routine 80046628 ScrollingStripRun
 * WHAT IT DOES: Moves the picture on and has the strip drawn in every view.
 * HOW: The place goes round at 256; each of the three lists of the model that is there goes to its own drawing list.
 * Entry: the task. Exit: nothing.
 */
void ScrollingStripRun(ScrollingStrip *o) {
    s32 i;

    o->s += o->speed_s;
    o->t += o->speed_t;
    o->s &= 0xFF;
    o->t &= 0xFF;
    o->strip.mtx = NULL;
    for (i = 0; i < 4; i++) {
        if (o->strip.parts->solid != NULL) {
            DrawAdd(i, 1, ScrollingStripDrawSolid, o);
        }
        if (o->strip.parts->cut_out != NULL) {
            DrawAdd(i, 3, ScrollingStripDrawCutOut, o);
        }
        if (o->strip.parts->clear != NULL) {
            DrawAdd(i, 5, ScrollingStripDrawClear, o);
        }
    }
}

/*
 * @routine 80046708 ScrollingStripFree
 * WHAT IT DOES: Gives back what a scrolling strip had loaded.
 * HOW: Frees the three files.
 * Entry: the task. Exit: nothing.
 */
void ScrollingStripFree(ScrollingStrip *o) {
    o->strip.shapes = BlockFree(o->strip.shapes);
    o->strip.pictures = BlockFree(o->strip.pictures);
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8004674C ScrollingStripPicture
 * WHAT IT DOES: Loads the strip's picture, moved to where it is now.
 * HOW: Finds the powers of two in its width and height so that it repeats, and sets the tile's window a second time
 *   with the place added.
 * Entry: the task. Exit: nothing.
 */
void ScrollingStripPicture(ScrollingStrip *o) {
    Image image;
    s32 mask_s;
    s32 mask_t;
    s32 size;

    gDPPipeSync(draw_list_end++);
    gDPSetTextureLUT(draw_list_end++, G_TT_RGBA16);
    drawn_last = -1;
    SheetFindPicture(o->pictures, o->picture, &image);
    size = image.width;
    for (mask_s = 0; mask_s < 16; mask_s++) {
        if (size & 1) {
            break;
        }
        size >>= 1;
    }
    size = image.height;
    for (mask_t = 0; mask_t < 16; mask_t++) {
        if (size & 1) {
            break;
        }
        size >>= 1;
    }
    if (o->many_colors == 0) {
        gDPLoadTextureBlock_4b(draw_list_end++, image.image, G_IM_FMT_CI, image.width, image.height, 0, G_TX_WRAP, G_TX_WRAP, mask_s, mask_t, 0, 0);
        gDPSetTileSize(draw_list_end++, G_TX_RENDERTILE, o->s, o->t, (image.width + o->s - 1) << 2, (image.height + o->t - 1) << 2);
        gDPLoadTLUT_pal16(draw_list_end++, 0, image.palette);
    } else {
        gDPLoadTextureBlock_8b(draw_list_end++, image.image, G_IM_FMT_CI, image.width, image.height, 0, G_TX_WRAP, G_TX_WRAP, mask_s, mask_t, 0, 0);
        gDPSetTileSize(draw_list_end++, G_TX_RENDERTILE, o->s, o->t, (image.width + o->s - 1) << 2, (image.height + o->t - 1) << 2);
        gDPLoadTLUT_pal256(draw_list_end++, image.palette);
    }
}

/*
 * @routine 80046CB4 ScrollingStripDrawSolid
 * WHAT IT DOES: Draws the solid part of a scrolling strip.
 * HOW: Loads its picture, then draws the model's list.
 * Entry: the task. Exit: nothing.
 */
void ScrollingStripDrawSolid(ScrollingStrip *o) {
    ScrollingStripPicture(o);
    FullModelDrawFirst(o);
}

/*
 * @routine 80046CE0 ScrollingStripDrawCutOut
 * WHAT IT DOES: Draws the cut out part of a scrolling strip.
 * HOW: Loads its picture, then draws the model's list.
 * Entry: the task. Exit: nothing.
 */
void ScrollingStripDrawCutOut(ScrollingStrip *o) {
    ScrollingStripPicture(o);
    FullModelDrawSecond(o);
}

/*
 * @routine 80046D0C ScrollingStripDrawClear
 * WHAT IT DOES: Draws the see-through part of a scrolling strip.
 * HOW: Loads its picture, then draws the model's list.
 * Entry: the task. Exit: nothing.
 */
void ScrollingStripDrawClear(ScrollingStrip *o) {
    ScrollingStripPicture(o);
    FullModelDrawThird(o);
}

/*
 * @routine 80046D38 ScrollingStripMake
 * WHAT IT DOES: Puts a scrolling strip on the course.
 * HOW: Makes its task.
 * Entry: the model's lists, the course, the speed both ways, the picture, whether it has 256 colors. Exit: nothing.
 */
void ScrollingStripMake(ModelParts *parts, s32 course, s32 speed_s, s32 speed_t, s32 picture, s32 many_colors) {
    ScrollingStrip *o;

    o = TaskStart(ScrollingStripLoad, 0, 0, 0xD2);
    if (o != NULL) {
        o->strip.parts = parts;
        o->course = course;
        o->speed_s = speed_s;
        o->speed_t = speed_t;
        o->picture = picture;
        o->many_colors = many_colors;
    }
}
