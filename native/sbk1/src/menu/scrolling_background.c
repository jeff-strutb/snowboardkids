/* The tiled picture that slides past behind the menus. */
#include "sbk.h"

#define SLOT_BACKGROUND 0x26
#define MAP_WIDTH 768          /* in pixels, where the place starts over */
#define MAP_HEIGHT 512

typedef struct Background {
    OBJECT_HEAD(Background);
    s16 columns;
    s16 rows;
    TileMap map;
} Background;
OBJECT_FITS(Background);

/*
 * @routine 80017078 MenuBackgroundDraw
 * WHAT IT DOES: Draws the background.
 * HOW: Tiles of 16 colours; it starts over at its own last column and row. Its place moves a
 *   whole pixel in the second of a frame's two ticks; in the first it is drawn half of one
 *   on already.
 * Entry: the object. Exit: nothing.
 */
void MenuBackgroundDraw(Background *o) {
    s32 half = TICK_LAST ? 0 : 2;       /* in quarter pixels */

    TileMapDrawBetween(&o->map, 0, o->columns, o->rows, -half, half);
}

/*
 * @routine 800170AC MenuBackgroundUpdate
 * WHAT IT DOES: Slides the background right and up, a pixel each 30th of a second.
 * HOW: The place goes left and down on a map of 768 by 512 pixels.
 * Entry: the object. Exit: nothing.
 */
void MenuBackgroundUpdate(Background *o) {
    TileMap *map = &o->map;

    o->map.x -= TickStep(1);
    if (o->map.x < 0) {
        o->map.x = MAP_WIDTH - 1;
    }
    map->y = (map->y + TickStep(1)) & (MAP_HEIGHT - 1);
    DrawQueueAdd(&back_draw_list, MenuBackgroundDraw, o);
}

/*
 * @routine 8001710C MenuBackgroundInit
 * WHAT IT DOES: Sets the background up from the file in slot 0x26.
 * HOW: Goes on with MenuBackgroundUpdate from the next tick.
 * Entry: the object. Exit: nothing.
 */
void MenuBackgroundInit(Background *o) {
    TileMapOpen(&o->map, MemoryAddress(loaded_blocks[SLOT_BACKGROUND]));
    o->columns = o->map.columns;
    o->rows = o->map.rows;
    ObjectSetUpdate(o, MenuBackgroundUpdate);
}

/*
 * @routine 80017168 TileMapOpen
 * WHAT IT DOES: Makes a tile map ready to draw from its file.
 * HOW: The sizes are copied, and the window is a little under the whole
 *   screen.
 * Entry: the map to fill in, the file. Exit: nothing.
 */
void TileMapOpen(TileMap *map, const TileMapFile *file) {
    map->x = 0;
    map->y = 0;
    map->columns = file->columns;
    map->rows = file->rows;
    map->tile_width = file->tile_width;
    map->tile_height = file->tile_height;
    map->window_x = -144;
    map->window_y = -104;
    map->window_width = 288;
    map->window_height = 208;
    map->file = file;
    map->unread = -1;
}

/*
 * @routine 800171E8 MenuBackgroundNothing
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: a number it does not use. Exit: nothing.
 */
void MenuBackgroundNothing(s16 unused) {
}
