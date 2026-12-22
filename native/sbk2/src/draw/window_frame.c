/* Filled rectangles, and the frames of the windows: a sheet's corners and
 * middle pieces of 16 dots, with a cursor in the last place if one is wanted. */
#include "sbk2.h"

#define PIECE 16           /* dots of a piece of a window */
#define BLINK 8            /* the cursor's picture changes every 8 steps */
#define WINDOW_COMBINE_0 0x62EAC5
#define WINDOW_COMBINE_1 0xFFD7FFFF

/* The pieces of a window in its sheet; what is on no corner is all one piece. */
enum { TOP_LEFT, TOP_RIGHT, BOTTOM_LEFT, BOTTOM_RIGHT, MIDDLE, CURSOR_LIT, CURSOR_DARK };

extern u16 frame_counter;     /* the steps since the start */

/*
 * WHAT IT DOES: Sets the drawing up for a rectangle of one colour.
 * HOW: The colour is the environment's, set for each rectangle.
 * Entry: the rectangle. Exit: drawn_last.
 */
static void RectFillSetUp(const FillRect *rect) {
    if (drawn_last != DRAWN_FILLS) {
        drawn_last = DRAWN_FILLS;
        gDPSetCycleType(draw_list_end++, G_CYC_1CYCLE);
        gDPSetCombine(draw_list_end++, WINDOW_COMBINE_0, WINDOW_COMBINE_1);
        gDPSetRenderMode(draw_list_end++, G_RM_OPA_SURF, G_RM_OPA_SURF2);
    }
    gDPSetEnvColor(draw_list_end++, rect->red, rect->green, rect->blue, 0xFF);
}

/*
 * @routine 8006D250 RectFill
 * WHAT IT DOES: Fills a rectangle of the view being drawn with a colour.
 * HOW: In a flat view RectFillFlat does it. In a view with depth the
 *   rectangle is one dot wider and higher. What lies outside of the view is
 *   cut off by the scissor.
 * Entry: the rectangle, its place from the view's middle. Exit: draw_list_end
 *   moves on, drawn_last is 0.
 */
void RectFill(FillRect *rect) {
    s32 left;
    s32 top;

    if (view_now_kind == 0) {
        RectFillFlat(rect);
    } else {
        left = rect->x + clip_middle.x;
        top = rect->y + clip_middle.y;
        if (left <= clip_edges.right && top <= clip_edges.bottom && rect->width >= 0 && rect->height >= 0) {
            RectFillSetUp(rect);
            gDPFillRectangle(draw_list_end++, left, top, left + rect->width + 1, top + rect->height + 1);
        }
    }
}

/*
 * @routine 8006D4B8 WindowFrameDrawColour
 * WHAT IT DOES: Draws a window's frame, and a blinking cursor in its last
 *   place, in a colour.
 * HOW: The cursor's picture is chosen by the count of the game's steps. The
 *   window is a grid with one more row and one more column than its size, its
 *   middle pieces all one picture. The colour is made darker by the
 *   brightness, 256 for as it is. A slip: when there is no memory for a piece
 *   the next ones of its row stand one place too far left.
 * Entry: the sheet, the place of the window's inside, its size in pieces of
 *   16 dots, whether it has a cursor, the brightness, the colour, how strong,
 *   the view's number and the layer. Exit: the pieces are on the view's list.
 */
void WindowFrameDrawColour(const SpriteSheet *sheet, s16 x, s16 y, s16 width, s16 height, u8 cursor, u8 brightness, u8 red, u8 green, u8 blue,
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
            if (frame_counter & BLINK) {
                mark->frame = CURSOR_LIT;
            } else {
                mark->frame = CURSOR_DARK;
            }
            DrawAdd(view, layer, SheetSpriteDraw, mark);
        }
    }
    for (row = 0; row <= height; row++) {
        for (column = 0; column <= width; column++) {
            piece = NodeAllocAny(sizeof(BlendedSprite));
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
void WindowFrameDraw(const SpriteSheet *sheet, s16 x, s16 y, s16 width, s16 height, u8 cursor, u8 brightness, u8 alpha, u8 view, u8 layer) {
    WindowFrameDrawColour(sheet, x, y, width, height, cursor, brightness, 0, 0xFF, 0, alpha, view, layer);
}

/*
 * @routine 8006D820 RectFillFlat
 * WHAT IT DOES: Fills a rectangle of a flat view with a colour.
 * HOW: As RectFill, but the right and bottom edges are not taken one
 *   further.
 * Entry: the rectangle, its place from the view's middle. Exit: draw_list_end
 *   moves on, drawn_last is 0.
 */
void RectFillFlat(FillRect *rect) {
    s32 left;
    s32 top;

    left = rect->x + clip_middle.x;
    top = rect->y + clip_middle.y;
    if (left < clip_edges.right && top < clip_edges.bottom && rect->width > 0 && rect->height > 0) {
        RectFillSetUp(rect);
        gDPFillRectangle(draw_list_end++, left, top, left + rect->width, top + rect->height);
    }
}
