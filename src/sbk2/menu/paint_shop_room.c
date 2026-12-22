/* The picture behind the paint shop. */
#include "sbk2.h"

#define PICTURE_SIZE 0x14410

typedef struct {
    /* 0x00 */ u8 header[0x2C]; /* what the picture drawer makes of it */
    /* 0x2C */ void *picture;
} Room;

extern u8 paint_shop_picture[]; /* in the cartridge */
extern u8 paint_shop_picture_end[];

void TileMapDraw();
void TileMapInit(Room *room, void *picture);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void PaintShopRoomReady();
void PaintShopRoomDraw();
void PaintShopRoomEnd();

/*
 * @routine 80031C68 PaintShopRoomLoad
 * WHAT IT DOES: Loads the picture behind the paint shop.
 * HOW: Asks for it; the task goes on when it is there.
 * Entry: the task. Exit: nothing.
 */
void PaintShopRoomLoad(Room *r) {
    r->picture = LoadPacked(paint_shop_picture, paint_shop_picture_end, PICTURE_SIZE);
    TaskSetEnd(PaintShopRoomEnd);
    TaskSetStep(PaintShopRoomReady);
}

/*
 * @routine 80031CC0 PaintShopRoomReady
 * WHAT IT DOES: Gets the picture ready to be drawn.
 * HOW: Makes the drawer's record from it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopRoomReady(Room *r) {
    TileMapInit(r, r->picture);
    TaskSetStep(PaintShopRoomDraw);
}

/*
 * @routine 80031CE8 PaintShopRoomDraw
 * WHAT IT DOES: Draws the picture behind the paint shop.
 * HOW: Behind everything else.
 * Entry: the task. Exit: nothing.
 */
void PaintShopRoomDraw(Room *r) {
    DrawAdd(9, 0, TileMapDraw, r);
}

/*
 * @routine 80031D14 PaintShopRoomEnd
 * WHAT IT DOES: Gives back the file the picture used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopRoomEnd(Room *r) {
    r->picture = BlockFree(r->picture);
}
