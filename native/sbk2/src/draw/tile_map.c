/* Drawing a picture made of tiles: a map says which tile stands where, and each
 * tile has a picture, a palette and a way to be turned over. */
#include "sbk2.h"

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240

extern s16 sprite_ways[4][2];    /* for each turn the step across and down */

/*
 * WHAT IT DOES: How many bits a tile's size is.
 */
static s32 TileShift(s32 size) {
    return size == 16 ? 4 : 5;
}

/*
 * WHAT IT DOES: A column or a row of a map that starts over.
 */
static s32 Wrapped(s32 at, s32 count) {
    at %= count;
    return at < 0 ? at + count : at;
}

/*
 * WHAT IT DOES: Draws one tile, cut to a window.
 * HOW: What is cut off at the left or top moves its start in the picture on. One turned over is read
 *   from its far edge backwards. A tile without a picture is left empty.
 * Entry: the map, the tile, its place on the screen, the window's edges. Exit: nothing.
 */
static void TileDraw(const TileMap *map, const Tile *tile, s32 x, s32 y, const Edges *window) {
    const TileMapFile *file;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    s32 step_s;
    s32 step_t;

    file = map->file;
    left = x < window->left ? window->left : x;
    top = y < window->top ? window->top : y;
    right = x + map->tile_width > window->right ? window->right : x + map->tile_width;
    bottom = y + map->tile_height > window->bottom ? window->bottom : y + map->tile_height;
    if (tile->picture == 0 || tile->picture > file->picture_count || tile->palette >= file->palette_count ||
        left >= right || top >= bottom) {
        return;
    }
    step_s = sprite_ways[tile->turn & 3][0];
    step_t = sprite_ways[tile->turn & 3][1];
    s = step_s < 0 ? map->tile_width - 1 - (left - x) : left - x;
    t = step_t < 0 ? map->tile_height - 1 - (top - y) : top - y;
    gDPLoadTextureBlock_4b(draw_list_end++, file->pictures[tile->picture - 1], G_IM_FMT_CI, map->tile_width, map->tile_height,
                           0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    if (file->wide) {
        gDPLoadTLUT_pal256(draw_list_end++, &file->palettes[tile->palette]);
    } else {
        gDPLoadTLUT_pal16(draw_list_end++, 0, &file->palettes[tile->palette]);
    }
    gSPTextureRectangle(draw_list_end++, left * 4, top * 4, right * 4, bottom * 4, 0, s << 5, t << 5, step_s * 1024, step_t * 1024);
}

/*
 * @routine 80038420 TileMapDraw
 * WHAT IT DOES: Draws the part of a tile map that shows in its window.
 * HOW: Goes over the window tile by tile from the one its corner lies in, wrapping round at the map's
 *      edges. A window that does not end with the screen ends a dot before its size. TileDraw cuts the tiles that
 *      stick out.
 * Entry: the map. Exit: nothing.
 */
void TileMapDraw(TileMap *map) {
    const TileMapFile *file;
    Edges window;
    s32 x;
    s32 y;
    s32 column;
    s32 first_column;
    s32 row;

    file = map->file;
    window.left = map->window_x;
    window.top = map->window_y;
    window.right = map->window_x + map->window_width;
    window.bottom = map->window_y + map->window_height;
    if (window.right != SCREEN_WIDTH) {
        window.right--;
    }
    if (window.bottom != SCREEN_HEIGHT) {
        window.bottom--;
    }
    first_column = map->x >> TileShift(map->tile_width);
    row = Wrapped(map->y >> TileShift(map->tile_height), map->wrap_rows);
    SheetSpriteBegin();
    for (y = window.top - (map->y & (map->tile_height - 1)); y < window.bottom; y += map->tile_height) {
        column = Wrapped(first_column, map->wrap_columns);
        for (x = window.left - (map->x & (map->tile_width - 1)); x < window.right; x += map->tile_width) {
            TileDraw(map, &file->tiles[file->map[column + row * map->columns]], x, y, &window);
            column = (column + 1) % map->wrap_columns;
        }
        row = (row + 1) % map->wrap_rows;
    }
}

/*
 * @routine 800394BC TileMapInit
 * WHAT IT DOES: Sets a tile map up from its file.
 * HOW: The window is the whole screen and the map wraps at its own size.
 * Entry: the map, the file. Exit: nothing.
 */
void TileMapInit(TileMap *map, const TileMapFile *file) {
    map->x = 0;
    map->y = 0;
    map->columns = file->columns;
    map->rows = file->rows;
    map->wrap_columns = map->columns;
    map->wrap_rows = map->rows;
    map->tile_width = file->tile_width;
    map->tile_height = file->tile_height;
    map->full_palette = file->wide;
    map->window_x = 0;
    map->window_y = 0;
    map->window_width = SCREEN_WIDTH;
    map->window_height = SCREEN_HEIGHT;
    map->file = file;
}
