/* The picture behind the paint shop. */
#include "sbk2.h"
#include "shop.h"

/*
 * @routine 80031C68 PaintShopRoomLoad
 * WHAT IT DOES: Loads the picture behind the paint shop.
 * HOW: Asks for it; the task goes on when it is there.
 * Entry: the task. Exit: nothing.
 */
void PaintShopRoomLoad(ShopRoom *r) {
    r->picture = LoadPacked(FILE_PAINT_SHOP_BACKDROP);
    TaskSetEnd(PaintShopRoomEnd);
    TaskSetStep(PaintShopRoomReady);
}

/*
 * @routine 80031CC0 PaintShopRoomReady
 * WHAT IT DOES: Gets the picture ready to be drawn.
 * HOW: Makes the drawer's record from it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopRoomReady(ShopRoom *r) {
    TileMapInit(&r->map, r->picture);
    TaskSetStep(PaintShopRoomDraw);
}

/*
 * @routine 80031CE8 PaintShopRoomDraw
 * WHAT IT DOES: Draws the picture behind the paint shop.
 * HOW: Behind everything else, over the whole window.
 * Entry: the task. Exit: nothing.
 */
void PaintShopRoomDraw(ShopRoom *r) {
    DrawAdd(9, 0, BackdropPictureDraw, &r->map);
}

/*
 * @routine 80031D14 PaintShopRoomEnd
 * WHAT IT DOES: Gives back the file the picture used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopRoomEnd(ShopRoom *r) {
    r->picture = BlockFree(r->picture);
}
