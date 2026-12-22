/* The glitter that flies off to both sides when a board gets its new colour. */
#include "sbk.h"

#define SPARKS 12   /* six to a side */
#define PICTURES 6  /* a spark's pictures, one after the other */

enum { SHEET_SPARKS = 28 };

typedef struct ColorSparks {
    OBJECT_HEAD(ColorSparks);
    s16 right_x;         /* 0x18 */
    s16 left_x;          /* 0x1A */
    s16 y;               /* 0x1C */
    u16 picture[SPARKS]; /* 0x1E */
} ColorSparks;

extern s16 paint_view_height;    /* twice how far the sparks are from the middle; the menu counts it down */
extern s16 loaded_blocks[];  /* the pictures' sheets as loaded, by number */
extern void *front_draw_list;  /* the frame's list of things to draw */
extern s16 shop_color_spark_places[SPARKS]; /* x and y in turn, for the six of a side */

void ObjectFree();
void ObjectSetUpdate();
void DrawQueueAdd();
void *MemoryAddress(s32 sheet);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 flash);
s32 RandomDraw(void);

/*
 * @routine 8002FC00 ShopColorSparksDraw
 * WHAT IT DOES: Draws the twelve sparks.
 * HOW: Six lie round the point that drifts right, the same six upside down
 *   round the one that drifts left.
 * Entry: o, the object. Exit: nothing.
 */
void ShopColorSparksDraw(ColorSparks *o) {
    s32 i;
    void *sheet;

    for (i = 0; i < SPARKS; i++) {
        if (i < SPARKS / 2) {
            sheet = MemoryAddress(loaded_blocks[SHEET_SPARKS]);
            SheetSpriteDraw(shop_color_spark_places[i * 2] + o->right_x, shop_color_spark_places[i * 2 + 1] + o->y - 8, sheet, o->picture[i] + 0x39, 0x20, 0x20, 0, 0);
        } else {
            sheet = MemoryAddress(loaded_blocks[SHEET_SPARKS]);
            SheetSpriteDraw(shop_color_spark_places[(i - SPARKS / 2) * 2] + o->left_x, (shop_color_spark_places[(i - SPARKS / 2) * 2 + 1] + o->y) * -1 - 8, sheet, o->picture[i] + 0x39, 0x20, 0x20, 0, 0);
        }
    }
}

/*
 * @routine 8002FD70 ShopColorSparksUpdate
 * WHAT IT DOES: Moves the sparks a dot apart each frame and gives each its
 *   next picture.
 * HOW: Their height is half of paint_view_height; when that is 0 they are freed.
 * Entry: o, the object. Exit: nothing.
 */
void ShopColorSparksUpdate(ColorSparks *o) {
    s32 i;

    o->y = paint_view_height / 2;
    o->right_x++;
    o->left_x--;
    for (i = 0; i < SPARKS; i++) {
        o->picture[i] = (o->picture[i] + 1) % PICTURES;
    }
    if (o->y == 0) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ShopColorSparksDraw, o);
    }
}

/*
 * @routine 8002FEF8 ShopColorSparksInit
 * WHAT IT DOES: Starts the sparks round the new colour, each at a random
 *   picture.
 * HOW: Sets the record and hands over to ShopColorSparksUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void ShopColorSparksInit(Object *arg) {
    ColorSparks *o = (ColorSparks *)arg;
    s32 i;

    o->right_x = 5;
    o->left_x = 0x48;
    o->y = paint_view_height / 2;
    for (i = 0; i < SPARKS; i++) {
        o->picture[i] = RandomDraw() % PICTURES;
    }
    ObjectSetUpdate(o, ShopColorSparksUpdate);
}
