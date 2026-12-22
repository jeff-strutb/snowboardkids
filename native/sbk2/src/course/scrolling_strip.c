/* Parts of a course whose picture moves over them all the time, such as water. */
#include "course_things.h"

typedef struct ScrollingStrip {
    /* 0x00 */ Model strip;
    /* 0x3C */ const SpriteSheet *pictures;
    /* 0x44 */ s16 s;           /* how far the picture has moved, in quarter dots */
    /* 0x46 */ s16 t;
    /* 0x48 */ s16 course;
    /* 0x4A */ s16 speed_s;
    /* 0x4C */ s16 speed_t;
    /* 0x4E */ s16 picture;
    /* 0x50 */ s16 many_colors; /* 256 instead of 16 */
} ScrollingStrip;
TASK_FITS(ScrollingStrip);

enum { STRIP_PICTURE = 1 };     /* its picture, as the owner of what moves */

/*
 * @routine 800465A8 ScrollingStripLoad
 * WHAT IT DOES: Loads what a scrolling strip needs.
 * HOW: The course's model files and its pictures.
 * Entry: the task, filled in by its maker. Exit: nothing.
 */
void ScrollingStripLoad(ScrollingStrip *o) {
    o->strip.shapes = CourseLoadPlainFile(o->course);
    o->strip.pictures = CourseLoadThirdFile(o->course);
    o->strip.paint = NULL;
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

    o->s += TickPart(o->speed_s);
    o->t += TickPart(o->speed_t);
    if (((o->s | o->t) & ~0xFF) != 0) {     /* it goes round: it is the same picture, but not moved there */
        o->s &= 0xFF;
        o->t &= 0xFF;
        DrawCut(&o->s);
    }
    o->strip.matrix = NULL;
    for (i = 0; i < VIEWS; i++) {
        if (o->strip.lists->pass[0] != NULL) {
            DrawAdd(i, 1, ScrollingStripDrawSolid, o);
        }
        if (o->strip.lists->pass[1] != NULL) {
            DrawAdd(i, 3, ScrollingStripDrawCutOut, o);
        }
        if (o->strip.lists->pass[2] != NULL) {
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
    FoundPicture image;
    s32 mask_s;
    s32 mask_t;

    gDPPipeSync(draw_list_end++);
    gDPSetTextureLUT(draw_list_end++, G_TT_RGBA16);
    drawn_last = -1;
    SheetFindPicture(o->pictures, o->picture, &image);
    mask_s = SideBits(image.width);
    mask_t = SideBits(image.height);
    gxSpriteOf(draw_list_end++, &o->s, STRIP_PICTURE);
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
    FullModelDrawFirst(&o->strip);
}

/*
 * @routine 80046CE0 ScrollingStripDrawCutOut
 * WHAT IT DOES: Draws the cut out part of a scrolling strip.
 * HOW: Loads its picture, then draws the model's list.
 * Entry: the task. Exit: nothing.
 */
void ScrollingStripDrawCutOut(ScrollingStrip *o) {
    ScrollingStripPicture(o);
    FullModelDrawSecond(&o->strip);
}

/*
 * @routine 80046D0C ScrollingStripDrawClear
 * WHAT IT DOES: Draws the see-through part of a scrolling strip.
 * HOW: Loads its picture, then draws the model's list.
 * Entry: the task. Exit: nothing.
 */
void ScrollingStripDrawClear(ScrollingStrip *o) {
    ScrollingStripPicture(o);
    FullModelDrawThird(&o->strip);
}

/*
 * @routine 80046D38 ScrollingStripMake
 * WHAT IT DOES: Puts a scrolling strip on the course.
 * HOW: Makes its task.
 * Entry: the model's lists, the course, the speed both ways, the picture, whether it has 256 colors. Exit: nothing.
 */
void ScrollingStripMake(const ModelLists *lists, s32 course, s32 speed_s, s32 speed_t, s32 picture, s32 many_colors) {
    ScrollingStrip *o;

    o = TaskStart(ScrollingStripLoad, 0, 0, 0xD2);
    if (o != NULL) {
        o->strip.lists = lists;
        o->course = course;
        o->speed_s = speed_s;
        o->speed_t = speed_t;
        o->picture = picture;
        o->many_colors = many_colors;
    }
}
