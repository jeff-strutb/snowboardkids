/* Filled rectangles, and the frames of the windows: a sheet's corners and
 * middle pieces of 16 dots, with a cursor in the last place if one is wanted. */
#include "sbk2.h"

#define PIECE 16           /* dots of a piece of a window */
#define BLINK 8            /* the cursor's picture changes every 8 frames */
#define WINDOW_COMBINE_0 0x62EAC5
#define WINDOW_COMBINE_1 0xFFD7FFFF

/* The pieces of a window in its sheet; what is on no corner is all one piece. */
enum { TOP_LEFT, TOP_RIGHT, BOTTOM_LEFT, BOTTOM_RIGHT, MIDDLE, CURSOR_LIT, CURSOR_DARK };

typedef struct FillRect {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s16 width;
    /* 0x6 */ s16 height;
    /* 0x8 */ u8 red;
    /* 0x9 */ u8 green;
    /* 0xA */ u8 blue;
} FillRect; /* 0xC */

typedef struct Sprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 palette;
} Sprite; /* 0xC */

/* a sprite that fades into a colour */
typedef struct BlendedSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ u8 red;
    /* 0x0B */ u8 green;
    /* 0x0C */ u8 blue;
    /* 0x0D */ u8 alpha;
    /* 0x0E */ u8 flip;
    /* 0x0F */ u8 palette;
    /* 0x10 */ u8 blend;
} BlendedSprite; /* 0x14 as it is asked for */

extern Gfx *draw_list_end;    /* the end of the display list being built */
extern s16 drawn_last;     /* what the display list is set up for, 0 for filling */
extern u32 frame_made;     /* pictures drawn */
extern s16 clip_edges;     /* the drawn view's edges: left, top, right, bottom */
extern s16 clip_top;
extern s16 clip_right;
extern s16 clip_bottom;
extern s16 clip_middle_x;     /* its middle */
extern s16 clip_middle_y;
extern s16 view_now_kind;     /* its kind, 0 for a flat one */

void SheetSpriteDraw(void *arg);
void SheetSpriteDrawBlended(void *arg);
void RectFillFlat(FillRect *rect);
void *NodeAllocAny(u32 size);
void DrawAdd(u16 id, u8 layer, void (*draw)(void *), void *arg);

/*
 * @routine 8006D250 RectFill
 * WHAT IT DOES: Fills a rectangle of the view being drawn with a colour.
 * HOW: In a flat view RectFillFlat does it. In a view with depth the
 *   rectangle is cut to the view's edges and drawn with the colour as the
 *   environment's, for which the drawing unit is set up if it was set up for
 *   something else.
 * Entry: the rectangle, its place from the view's middle. Exit: draw_list_end
 *   moves on, drawn_last is 0.
 */
void RectFill(FillRect *rect) {
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    if (view_now_kind == 0) {
        RectFillFlat(rect);
    } else {
        left = rect->x + clip_middle_x;
        top = rect->y + clip_middle_y;
        right = clip_middle_x + (rect->x + rect->width);
        bottom = clip_middle_y + (rect->y + rect->height);
        if (left < clip_edges) {
            left = clip_edges;
        }
        if (top < clip_top) {
            top = clip_top;
        }
        if (right > clip_right) {
            right = clip_right;
        }
        if (bottom > clip_bottom) {
            bottom = clip_bottom;
        }
        if (left <= right) {
            if (top <= bottom) {
                gDPPipeSync(draw_list_end++);
                if (drawn_last != 0) {
                    drawn_last = 0;
                    gDPPipeSync(draw_list_end++);
                    gDPSetCycleType(draw_list_end++, G_CYC_1CYCLE);
                    gDPSetEnvColor(draw_list_end++, rect->red, rect->green, rect->blue, 0xFF);
                    gDPSetCombine(draw_list_end++, WINDOW_COMBINE_0, WINDOW_COMBINE_1);
                    gDPSetRenderMode(draw_list_end++, G_RM_OPA_SURF, G_RM_OPA_SURF2);
                }
                gDPFillRectangle(draw_list_end++, left, top, right + 1, bottom + 1);
            }
        }
    }
}

/*
 * @routine 8006D4B8 WindowFrameDrawColour
 * WHAT IT DOES: Draws a window's frame, and a blinking cursor in its last
 *   place, in a colour.
 * HOW: The cursor's picture is chosen by the count of pictures drawn. The
 *   window is a grid with one more row and one more column than its size, its
 *   middle pieces all one picture. The colour is made darker by the
 *   brightness, 256 for as it is. A slip: when there is no memory for a piece
 *   the next ones of its row stand one place too far left.
 * Entry: the sheet, the place of the window's inside, its size in pieces of
 *   16 dots, whether it has a cursor, the brightness, the colour, how strong,
 *   the view's number and the layer. Exit: the pieces are on the view's list.
 */
void WindowFrameDrawColour(void *sheet, s16 x, s16 y, s16 width, s16 height, u8 cursor, u8 brightness, u8 red, u8 green, u8 blue,
                   u8 alpha, u8 view, u8 layer) {
    s16 row;
    s16 column;
    s16 left;
    s16 top;
    Sprite *mark;
    BlendedSprite *piece;

    left = x - PIECE / 2;
    top = y - PIECE / 2;
    if (cursor != 0) {
        mark = NodeAllocAny(sizeof(Sprite));
        if (mark != NULL) {
            mark->x = x + (width - 1) * PIECE;
            mark->y = y + (height - 1) * PIECE;
            mark->sheet = sheet;
            if (frame_made & BLINK) {
                mark->frame = CURSOR_LIT;
            } else {
                mark->frame = CURSOR_DARK;
            }
            DrawAdd(view, layer, SheetSpriteDraw, mark);
        }
    }
    for (row = 0; row <= height; row++) {
        for (column = 0; column <= width; column++) {
            piece = NodeAllocAny(0x14);
            if (piece != NULL) {
                piece->flip = 0;
                piece->palette = 0;
                piece->alpha = alpha;
                piece->red = red * brightness / 256;
                piece->green = green * brightness / 256;
                piece->blue = blue * brightness / 256;
                piece->x = left;
                left += PIECE;
                piece->sheet = sheet;
                piece->blend = 0xFF;
                piece->frame = MIDDLE;
                piece->y = top;
                if (row == 0 && column == 0) {
                    piece->frame = TOP_LEFT;
                }
                if (row == 0 && column == width) {
                    piece->frame = TOP_RIGHT;
                }
                if (row == height && column == 0) {
                    piece->frame = BOTTOM_LEFT;
                }
                if (row == height && column == width) {
                    piece->frame = BOTTOM_RIGHT;
                }
                DrawAdd(view, layer, SheetSpriteDrawBlended, piece);
            }
        }
        left = x - PIECE / 2;
        top += PIECE;
    }
}

/*
 * @routine 8006D7B0 WindowFrameDraw
 * WHAT IT DOES: Draws a window's frame in green, the usual one.
 * HOW: WindowFrameDrawColour with that colour.
 * Entry: the sheet, the place, the size in pieces of 16 dots, whether it has
 *   a cursor, the brightness, how strong, the view's number and the layer.
 *   Exit: the pieces are on the view's list.
 */
void WindowFrameDraw(void *sheet, s16 x, s16 y, s16 width, s16 height, u8 cursor, u8 brightness, u8 alpha, u8 view, u8 layer) {
    WindowFrameDrawColour(sheet, x, y, width, height, cursor, brightness, 0, 0xFF, 0, alpha, view, layer);
}

/*
 * @routine 8006D820 RectFillFlat
 * WHAT IT DOES: Fills a rectangle of a flat view with a colour.
 * HOW: Cuts it to the view's edges and has the drawing unit fill it, two dots
 *   at a time; the unit is set up for that if it was set up for something
 *   else. The right and bottom edges are not taken one further, as they are
 *   in RectFill.
 * Entry: the rectangle, its place from the view's middle. Exit: draw_list_end
 *   moves on, drawn_last is 0.
 */
void RectFillFlat(FillRect *rect) {
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    left = rect->x + clip_middle_x;
    top = rect->y + clip_middle_y;
    right = clip_middle_x + (rect->x + rect->width);
    bottom = clip_middle_y + (rect->y + rect->height);
    if (left < clip_edges) {
        left = clip_edges;
    }
    if (top < clip_top) {
        top = clip_top;
    }
    if (right > clip_right) {
        right = clip_right;
    }
    if (bottom > clip_bottom) {
        bottom = clip_bottom;
    }
    if (left < right) {
        if (top < bottom) {
            gDPPipeSync(draw_list_end++);
            if (drawn_last != 0) {
                drawn_last = 0;
                gDPSetCycleType(draw_list_end++, G_CYC_FILL);
                gDPSetRenderMode(draw_list_end++, 0, 0);
            }
            gDPSetFillColor(draw_list_end++, (GPACK_RGBA5551(rect->red, rect->green, rect->blue, 1) << 16 |
                                           GPACK_RGBA5551(rect->red, rect->green, rect->blue, 1)));
            gDPFillRectangle(draw_list_end++, left, top, right, bottom);
        }
    }
}
