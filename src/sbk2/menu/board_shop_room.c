/* The picture behind the board shop. */
#include "sbk2.h"

#define PICTURE_SIZE 0x14410

typedef struct {
    /* 0x00 */ u8 header[0x2C]; /* what the picture drawer makes of it */
    /* 0x2C */ void *picture;
} Room;

extern u8 board_shop_picture[]; /* in the cartridge */
extern u8 board_shop_picture_end[];

void TileMapDraw();
void TileMapInit(Room *room, void *picture);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void BoardShopRoomReady();
void BoardShopRoomDraw();
void BoardShopRoomEnd();

/*
 * @routine 8002F9C4 BoardShopRoomLoad
 * WHAT IT DOES: Loads the picture behind the board shop.
 * HOW: Asks for it; the task goes on when it is there.
 * Entry: the task. Exit: nothing.
 */
void BoardShopRoomLoad(Room *r) {
    r->picture = LoadPacked(board_shop_picture, board_shop_picture_end, PICTURE_SIZE);
    TaskSetEnd(BoardShopRoomEnd);
    TaskSetStep(BoardShopRoomReady);
}

/*
 * @routine 8002FA1C BoardShopRoomReady
 * WHAT IT DOES: Gets the picture ready to be drawn.
 * HOW: Makes the drawer's record from it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopRoomReady(Room *r) {
    TileMapInit(r, r->picture);
    TaskSetStep(BoardShopRoomDraw);
}

/*
 * @routine 8002FA44 BoardShopRoomDraw
 * WHAT IT DOES: Draws the picture behind the board shop.
 * HOW: Behind everything else.
 * Entry: the task. Exit: nothing.
 */
void BoardShopRoomDraw(Room *r) {
    DrawAdd(1, 0, TileMapDraw, r);
}

/*
 * @routine 8002FA70 BoardShopRoomEnd
 * WHAT IT DOES: Gives back the file the picture used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopRoomEnd(Room *r) {
    r->picture = BlockFree(r->picture);
}
