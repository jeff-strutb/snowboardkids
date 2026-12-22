/* The picture behind the board shop. */
#include "sbk2.h"
#include "shop.h"

/*
 * @routine 8002F9C4 BoardShopRoomLoad
 * WHAT IT DOES: Loads the picture behind the board shop.
 * HOW: Asks for it; the task goes on when it is there.
 * Entry: the task. Exit: nothing.
 */
void BoardShopRoomLoad(ShopRoom *r) {
    r->picture = LoadPacked(FILE_BOARD_SHOP_BACKDROP);
    TaskSetEnd(BoardShopRoomEnd);
    TaskSetStep(BoardShopRoomReady);
}

/*
 * @routine 8002FA1C BoardShopRoomReady
 * WHAT IT DOES: Gets the picture ready to be drawn.
 * HOW: Makes the drawer's record from it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopRoomReady(ShopRoom *r) {
    TileMapInit(&r->map, r->picture);
    TaskSetStep(BoardShopRoomDraw);
}

/*
 * @routine 8002FA44 BoardShopRoomDraw
 * WHAT IT DOES: Draws the picture behind the board shop.
 * HOW: Behind everything else, over the whole window.
 * Entry: the task. Exit: nothing.
 */
void BoardShopRoomDraw(ShopRoom *r) {
    DrawAdd(1, 0, BackdropPictureDraw, &r->map);
}

/*
 * @routine 8002FA70 BoardShopRoomEnd
 * WHAT IT DOES: Gives back the file the picture used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopRoomEnd(ShopRoom *r) {
    r->picture = BlockFree(r->picture);
}
