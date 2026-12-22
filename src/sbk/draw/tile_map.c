/* The tiled pictures that lie behind the menus: a map of small tiles, drawn as
 * far as its window lets it show, and wrapped round in both directions. */
#include "sbk.h"

#define CI 2                   /* a texture of palette indexes */
#define CLAMP 2

#define HELD_UP 8              /* the yellow buttons */
#define HELD_DOWN 4
#define HELD_LEFT 2
#define HELD_RIGHT 1

#define WORLD_WIDTH 320        /* where the hand-moved map starts over */
#define WORLD_HEIGHT 2496

/* what a place of the map shows */
typedef struct Tile {
    s16 picture;  /* from 1 */
    u8 palette;
    u8 turn;      /* which of the four ways round, into tile_turns */
} Tile;

typedef struct TileMap {
    s16 x;            /* 0x00: the place of the map at the window's corner */
    s16 y;
    s16 tile_width;   /* 0x04: 16 or 32 */
    s16 tile_height;
    s16 columns;      /* 0x08 */
    s16 rows;
    s16 window_x;     /* 0x0C: from the middle of the view */
    s16 window_y;
    s16 window_width; /* 0x10 */
    s16 window_height;
    u16 *texels;      /* 0x14 */
    s16 *map;         /* 0x18: which tile lies at each place, 0 for none */
    Tile *tiles;      /* 0x1C */
    u16 *palettes;    /* 0x20 */
    s16 unread; /* 0x24: set to -1 and never read */
} TileMap;

/* a map moved about by hand */
typedef struct MapViewer {
    OBJECT_HEAD(MapViewer);
    TileMap map; /* 0x18 */
} MapViewer;

extern s16 tile_turns[8];     /* for each way round the step across, then down */
extern s32 buttons_held[4];    /* the buttons held */
extern Gfx *gfx_next;      /* where the display list goes on */
extern void *front_draw_list;     /* what is to be drawn in front this frame */
extern s16 view_width;       /* the view's width */
extern s16 view_height;       /* its height */
extern s16 view_middle_x;       /* its middle on the screen */
extern s16 view_middle_y;

void MapViewerUpdate(MapViewer *o);
void MapViewerDraw(TileMap *map);
void TileMapDraw(TileMap *map, u8 full_palette, s16 columns, s16 rows);
void DrawQueueAdd();
void ObjectSetUpdate();

/*
 * @routine 80011C18 MapViewerInit
 * WHAT IT DOES: Starts the object that moves a tile map by hand. Nothing is
 *   known to reach it.
 * HOW: Goes on with MapViewerUpdate from the next frame.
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
        o->map.y++;
    }
    if (buttons_held[0] & HELD_DOWN) {
        o->map.y--;
    }
    if (buttons_held[0] & HELD_RIGHT) {
        o->map.x++;
    }
    if (buttons_held[0] & HELD_LEFT) {
        o->map.x--;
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
 * HOW: Says that the map has no columns and no rows, by which TileMapDraw
 *   divides.
 * Entry: the map. Exit: nothing.
 */
void MapViewerDraw(TileMap *map) {
    TileMapDraw(map, 0, 0, 0);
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
 * @routine 80011D74 TileMapDraw
 * WHAT IT DOES: Draws a tile map in its window.
 * HOW: The window is cut to the view, the place moving along when its top or
 *   left is cut. Then row by row, from the tile that holds the place; the map
 *   starts over at its last column and row. Each tile is a rectangle with its
 *   own palette and picture loaded, cut at the window's edges, and mirrored
 *   by a texture step of -1 from the far end. Tile 0 is not drawn.
 * Entry: the map, 1 when its tiles have 256 colours and 0 for 16, the columns
 *   and rows it starts over at. Exit: nothing.
 */
void TileMapDraw(TileMap *drawn, u8 full_palette, s16 columns, s16 rows) {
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
    s16 place;      /* in the map, then the tile's picture */
    s16 number;
    s16 column;
    s16 row;
    u32 palette;
    s16 *places;
    u16 *texels;
    s32 inside_x;
    TileMap *map;
    s16 start_x;
    Tile *tiles;
    u8 *palettes;

    map = drawn;
    places = map->map;
    texels = map->texels;
    tiles = map->tiles;
    palettes = (u8 *)map->palettes;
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
            number = places[place];
            palette = tiles[number].palette;
            place = tiles[number].picture;
            if (number != 0) {
                step_s = tile_turns[tiles[number].turn * 2];
                step_t = tile_turns[tiles[number].turn * 2 + 1];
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
                    if (full_palette == 0) {
                        gDPLoadTLUT_pal16(gfx_next++, palette, palettes + palette * 32);
                        gDPLoadTextureTile_4b(gfx_next++, texels + (place - 1) * map->tile_width * map->tile_height / 4, CI, map->tile_width, map->tile_height, 0, 0, map->tile_width, map->tile_height, palette, CLAMP, CLAMP, 0, 0, 0, 0);
                    } else {
                        gDPLoadTLUT_pal256(gfx_next++, palettes + palette * 32);
                        gDPLoadTextureTile_8b(gfx_next++, texels + (place - 1) * map->tile_width * map->tile_height / 2, CI, map->tile_width, map->tile_height, 0, 0, map->tile_width, map->tile_height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
                    }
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
