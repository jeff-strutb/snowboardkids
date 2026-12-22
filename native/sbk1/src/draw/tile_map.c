/* The tiled pictures that lie behind the menus: a map of small tiles, drawn as
 * far as its window lets it show, and wrapped round in both directions. */
#include "sbk.h"
#include "frame.h"

#define SCREEN_W 320
#define SCREEN_H 240

#define BANKS 16               /* the palettes of 16 colours a list can have loaded */

#define HELD_UP 8              /* the yellow buttons */
#define HELD_DOWN 4
#define HELD_LEFT 2
#define HELD_RIGHT 1

#define WORLD_WIDTH 320        /* where the hand-moved map starts over */
#define WORLD_HEIGHT 2496

/* a map moved about by hand */
typedef struct MapViewer {
    OBJECT_HEAD(MapViewer);
    TileMap map;
} MapViewer;
OBJECT_FITS(MapViewer);

extern s16 tile_turns[8];     /* for each way round the step across, then down */
extern s32 buttons_held[4];    /* the buttons held */

/*
 * @routine 80011C18 MapViewerInit
 * WHAT IT DOES: Starts the object that moves a tile map by hand. Nothing is
 *   known to reach it.
 * HOW: Goes on with MapViewerUpdate from the next tick.
 * Entry: the object. Exit: nothing.
 */
void MapViewerInit(MapViewer *o) {
    ObjectSetUpdate(o, MapViewerUpdate);
}

/*
 * @routine 80011C3C MapViewerUpdate
 * WHAT IT DOES: Moves the map with the yellow buttons and has it drawn.
 * HOW: One step a frame, starting over past either end.
 * Entry: the object. Exit: nothing.
 */
void MapViewerUpdate(MapViewer *o) {
    if (buttons_held[0] & HELD_UP) {
        o->map.y += TickStep(1);
    }
    if (buttons_held[0] & HELD_DOWN) {
        o->map.y -= TickStep(1);
    }
    if (buttons_held[0] & HELD_RIGHT) {
        o->map.x += TickStep(1);
    }
    if (buttons_held[0] & HELD_LEFT) {
        o->map.x -= TickStep(1);
    }
    if (o->map.x > WORLD_WIDTH) {
        o->map.x = 0;
    }
    if (o->map.x < 0) {
        o->map.x = WORLD_WIDTH - 1;
    }
    if (o->map.y > WORLD_HEIGHT) {
        o->map.y = 0;
    }
    if (o->map.y < 0) {
        o->map.y = WORLD_HEIGHT - 1;
    }
    DrawQueueAdd(&front_draw_list, MapViewerDraw, &o->map);
}

/*
 * @routine 80011D44 MapViewerDraw
 * WHAT IT DOES: Draws the map that is moved by hand.
 * HOW: It starts over at its own last column and row. (The game gave none, and
 *   TileMapDraw divides by them.)
 * Entry: the map. Exit: nothing.
 */
void MapViewerDraw(TileMap *map) {
    TileMapDraw(map, 0, map->columns, map->rows);
}

/*
 * @routine 80011D6C MapViewerNothing
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void MapViewerNothing(void) {
}

/*
 * WHAT IT DOES: Loads the colours of a tile.
 * Entry: the file; the tile's palette; 1 for 256 colours, 0 for 16. Exit: nothing.
 */
static void TilePaletteLoad(const TileMapFile *file, s32 palette, u8 full_palette) {
    s32 i;

    if (full_palette == 0) {
        gDPLoadTLUT_pal16(gfx_next++, palette & (BANKS - 1), &file->palettes[palette]);
        return;
    }
    for (i = 0; i < BANKS && palette + i < file->palette_count; i++) {
        gDPLoadTLUT_pal16(gfx_next++, i, &file->palettes[palette + i]);
    }
}

/*
 * WHAT IT DOES: Draws a map that starts over so that it fills a window of any shape.
 * HOW: Whole tiles, from one before the window's left upper edge to one past its right
 *   lower one, so that the drawer may move them by less than a tile between two frames
 *   (GX_SCROLL) and cut them where the window ends. A map no wider than the screen is
 *   one picture, a title or a scene, and stands there once; but across, one that starts
 *   over before its last column was made to run on. Of one the console's lines are
 *   shown and no others: what lies beyond is not part of what is seen.
 * Entry: the map, 1 when its tiles have 256 colours and 0 for 16, the columns and
 *   rows it starts over at, how much farther its place is in quarter pixels, less than a
 *   pixel either way. Exit: nothing.
 */
static void TileMapFill(const TileMap *map, u8 full_palette, s32 columns, s32 rows, s32 more_x, s32 more_y) {
    const TileMapFile *file = map->file;
    const Tile *tile;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 x;
    s32 y;
    s32 column;
    s32 row;
    s32 place;
    s32 number;
    s32 first_x;            /* where the map's first column and row would lie */
    s32 first_y;
    s32 loaded = -1;
    s32 step_s;
    s32 step_t;
    s32 wide = columns * map->tile_width > SCREEN_W;
    s32 across = wide || columns != map->columns;
    s32 lines = rows * map->tile_height;
    s32 down = wide && lines > SCREEN_H && lines < 2 * SCREEN_H;    /* (higher: scenes one below the other) */

    MachinePictureEdges(&left, &top, &right, &bottom);
    first_x = view_middle_x + map->window_x - map->x;
    first_y = view_middle_y + map->window_y - map->y;
    /* the first tile that begins at least one tile before the edge */
    x = first_x + ((left - first_x) / map->tile_width - 2) * map->tile_width;
    y = first_y + ((top - first_y) / map->tile_height - 2) * map->tile_height;
    if (!down) {
        gxSpace(gfx_next++, GX_SPACE_LINES, 0, 16, 16, 304, 224);
    }
    gxScroll(gfx_next++, (map->x << 2) + more_x, (map->y << 2) + more_y, (columns * map->tile_width) << 2, (rows * map->tile_height) << 2);
    for (; y < bottom + map->tile_height; y += map->tile_height) {
        if (!down && (y < first_y || y >= first_y + rows * map->tile_height)) {
            continue;
        }
        row = (y - first_y) / map->tile_height % rows;
        if (row < 0) row += rows;
        for (place = x; place < right + map->tile_width; place += map->tile_width) {
            if (!across && (place < first_x || place >= first_x + columns * map->tile_width)) {
                continue;
            }
            column = (place - first_x) / map->tile_width % columns;
            if (column < 0) column += columns;
            number = 0;
            if (column + row * map->columns < file->columns * file->rows) {
                number = file->map[column + row * map->columns];
            }
            tile = &file->tiles[number];
            if (number == 0 || tile->picture < 1 || tile->picture > file->picture_count || gfx_next - frame_work->list > LIST_FULL) {
                continue;
            }
            if (tile->palette != loaded) {
                loaded = tile->palette;
                TilePaletteLoad(file, loaded, full_palette);
            }
            step_s = tile_turns[(tile->turn & 3) * 2];
            step_t = tile_turns[(tile->turn & 3) * 2 + 1];
            gDPLoadTextureTile_4b(gfx_next++, file->pictures[tile->picture - 1], G_IM_FMT_CI, map->tile_width, map->tile_height, 0, 0, map->tile_width, map->tile_height, full_palette == 0 ? tile->palette & (BANKS - 1) : 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gSPTextureRectangle(gfx_next++, (place << 2) - more_x, (y << 2) - more_y, ((place + map->tile_width) << 2) - more_x, ((y + map->tile_height) << 2) - more_y, 0, step_s == -1 ? (map->tile_width - 1) << 5 : 0, step_t == -1 ? (map->tile_height - 1) << 5 : 0, (u16)(step_s << 10), (u16)(step_t << 10));
        }
    }
    if (!down) {
        gxSpace(gfx_next++, GX_SPACE_SCREEN, 0, 16, 16, 304, 224);
    }
}

/*
 * @routine 80011D74 TileMapDraw
 * WHAT IT DOES: Draws a tile map in its window.
 * HOW: The window is cut to the view, the place moving along when its top or
 *   left is cut. Then row by row, from the tile that holds the place; the map
 *   starts over at its last column and row. Each tile is a rectangle with its
 *   own palette and picture bound, cut at the window's edges, and mirrored
 *   by a texture step of -1 from the far end. Tile 0 is not drawn. A palette of
 *   256 colours is the sixteen of 16 that start at the tile's. When the picture
 *   fills a window of another shape, a map that covers the console's screen and is
 *   larger than it, or runs, is drawn on to the window's edges (TileMapFill).
 * Entry: the map, 1 when its tiles have 256 colours and 0 for 16, the columns
 *   and rows it starts over at. Exit: nothing.
 */
void TileMapDraw(TileMap *map, u8 full_palette, s16 columns, s16 rows) {
    s16 x;
    s16 y;
    u16 shift;
    u16 mask;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;
    s16 screen_x;
    s16 screen_y;
    s16 tiles_across;
    s16 tiles_down;
    s16 i;
    s16 j;
    s16 tile_right;
    s16 tile_bottom;
    s16 draw_x;
    s16 draw_y;
    s16 s;
    s16 t;
    s16 step_s;
    s16 step_t;
    s16 number;
    s16 column;
    s16 row;
    s32 place;      /* in the map */
    s32 loaded;     /* the palette loaded last */
    s32 inside_x;
    s16 start_x;
    const TileMapFile *file;
    const Tile *tile;
    const SbkImage *picture;

    file = map->file;
    if (gx_fills && map->window_width >= view_width && map->window_height >= view_height) {
        TileMapFill(map, full_palette, columns, rows, 0, 0);
        return;
    }
    loaded = -1;
    x = map->x;
    left = map->window_x;
    if (left < -view_width / 2) {
        left = -view_width / 2;
        x = x + left - map->window_x;
    }
    y = map->y;
    top = map->window_y;
    if (top < -view_height / 2) {
        top = -view_height / 2;
        y = y + top - map->window_y;
    }
    right = map->window_x + map->window_width;
    if (right > view_width / 2) {
        right = view_width / 2;
    }
    bottom = map->window_y + map->window_height;
    if (bottom > view_height / 2) {
        bottom = view_height / 2;
    }
    left += view_middle_x;
    right += view_middle_x;
    top += view_middle_y;
    bottom += view_middle_y;
    mask = map->tile_width - 1;
    if (map->tile_width == 16) {
        shift = 4;
    } else {
        shift = 5;
    }
    inside_x = x & mask;
    tiles_across = (right - left + mask - 1) >> shift;
    tiles_down = (bottom - top + mask - 1) >> shift;
    if (inside_x != 0) {
        tiles_across++;
    }
    if ((y & mask) != 0) {
        tiles_down++;
    }
    screen_y = top - (y & mask);
    start_x = left - inside_x;
    row = (y >> shift) % rows;
    for (j = 0; j < tiles_down; j++) {
        screen_x = start_x;
        column = (x >> shift) % columns;
        for (i = 0; i < tiles_across; i++) {
            place = column + row * map->columns;
            number = 0;
            if (place >= 0 && place < file->columns * file->rows) {
                number = file->map[place];
            }
            tile = &file->tiles[number];
            if (number != 0 && tile->picture >= 1 && tile->picture <= file->picture_count) {
                picture = file->pictures[tile->picture - 1];
                step_s = tile_turns[(tile->turn & 3) * 2];
                step_t = tile_turns[(tile->turn & 3) * 2 + 1];
                draw_x = screen_x;
                draw_y = screen_y;
                tile_right = screen_x + map->tile_width;
                tile_bottom = screen_y + map->tile_height;
                s = 0;
                t = 0;
                if (step_s == -1) {
                    s = map->tile_width - 1;
                }
                if (step_t == -1) {
                    t = map->tile_height - 1;
                }
                if (screen_x < right && screen_y < bottom && tile_right >= left && tile_bottom >= top) {
                    if (screen_x < left) {
                        s = left - screen_x;
                        if (step_s == -1) {
                            s = map->tile_width - s - 1;
                        }
                        draw_x = left;
                    }
                    if (screen_y < top) {
                        t = top - screen_y;
                        if (step_t == -1) {
                            t = map->tile_height - t - 1;
                        }
                        draw_y = top;
                    }
                    tile_right = tile_right >= right ? right - 1 : tile_right;
                    tile_bottom = tile_bottom >= bottom ? bottom - 1 : tile_bottom;
                    if (tile->palette != loaded) {
                        loaded = tile->palette;
                        TilePaletteLoad(file, loaded, full_palette);
                    }
                    gDPLoadTextureTile_4b(gfx_next++, picture, G_IM_FMT_CI, map->tile_width, map->tile_height, 0, 0, map->tile_width, map->tile_height, full_palette == 0 ? tile->palette & (BANKS - 1) : 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                    gSPTextureRectangle(gfx_next++, draw_x << 2, draw_y << 2, tile_right << 2, tile_bottom << 2, 0, s << 5, t << 5, (u16)(step_s << 10), (u16)(step_t << 10));
                }
            }
            screen_x += map->tile_width;
            column = (column + 1) % columns;
        }
        screen_y += map->tile_height;
        row = (row + 1) % rows;
    }
}

/*
 * WHAT IT DOES: Draws a tile map that moves by less than a pixel a tick.
 * HOW: A picture that fills the window is laid between the console's pixels, which the
 *   window has more of; the console's own picture knows whole ones only.
 * Entry: as TileMapDraw's; how much farther the map's place is, in quarter pixels, less
 *   than a pixel either way. Exit: nothing.
 */
void TileMapDrawBetween(TileMap *map, u8 full_palette, s16 columns, s16 rows, s32 more_x, s32 more_y) {
    if (gx_fills && map->window_width >= view_width && map->window_height >= view_height) {
        TileMapFill(map, full_palette, columns, rows, more_x, more_y);
    } else {
        TileMapDraw(map, full_palette, columns, rows);
    }
}
