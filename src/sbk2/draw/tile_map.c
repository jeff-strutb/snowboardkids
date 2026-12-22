/* Drawing a picture made of tiles: a map says which tile stands where, and each
 * tile has a picture, a palette and a way to be turned over. */
/* @flags -O0: unlike the rest of the game this file was compiled without optimising */
#include "sbk2.h"

/* One of the tiles the map is made of; number 0 is left empty. */
typedef struct {
    /* 0x0 */ u16 picture; /* from 1 */
    /* 0x2 */ u8 palette;
    /* 0x3 */ u8 turn;     /* a row of sprite_ways */
} Tile; /* 0x4 */

/* A tile map as the cartridge has it. */
typedef struct {
    /* 0x00 */ u16 columns;
    /* 0x02 */ u16 rows;
    /* 0x04 */ u8 tile_width;
    /* 0x05 */ u8 tile_height;
    /* 0x06 */ u16 full_palette;
    /* 0x08 */ u16 unk8;
    /* 0x0A */ u16 places;   /* where its parts start */
    /* 0x0C */ u16 palettes;
    /* 0x0E */ u16 texels;
    /* 0x10 */ Tile tiles[1];
} TileFile;

/* What is drawn: the map and the window it is seen through. */
typedef struct {
    /* 0x00 */ s16 x, y;           /* what part of the map the window shows */
    /* 0x04 */ u16 tile_width;     /* 16 or 32 */
    /* 0x06 */ u16 tile_height;
    /* 0x08 */ u16 columns;
    /* 0x0A */ u16 rows;
    /* 0x0C */ u16 wrap_columns;   /* after so many it begins again */
    /* 0x0E */ u16 wrap_rows;
    /* 0x10 */ s16 window_x;
    /* 0x12 */ s16 window_y;
    /* 0x14 */ s16 window_width;
    /* 0x16 */ s16 window_height;
    /* 0x18 */ s16 full_palette;   /* 0: 16 colours a tile, else 256 */
    /* 0x1C */ u16 *texels;
    /* 0x20 */ u16 *places;
    /* 0x24 */ Tile *tiles;
    /* 0x28 */ u16 (*palettes)[16];
} TileMap; /* 0x2C */

extern s16 sprite_ways[];  /* for each turn the step across and down */
extern Gfx sprite_setup_list[];  /* sets the drawing up for sprites */
extern Gfx *draw_list_end;   /* the end of the display list being built */
extern s16 clip_edges;    /* the view's edges: left, top, right, bottom */
extern s16 clip_top;
extern s16 clip_right;
extern s16 clip_bottom;

void *PictureAlloc(s32 size);

/*
 * @routine 80038420 TileMapDraw
 * WHAT IT DOES: Draws the part of a tile map that shows in its window.
 * HOW: Goes over the window tile by tile from the one its corner lies in, wrapping round at the map's
 *      edges. A tile that sticks out at the left or top is cut and its texture started further in, one
 *      that sticks out at the right or bottom ends a dot before the edge. A tile turned over is read
 *      from its far edge backwards. Palette and picture are loaded when they change. A list of its own
 *      is taken from the frame's memory and called at the end, though nothing is ever put in it.
 * Entry: the map. Exit: nothing.
 */
void TileMapDraw(TileMap *map) {
    s16 x;
    s16 y;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;
    s16 start_x;
    s16 start_y;
    s16 tiles_across;
    s16 tiles_down;
    s16 i;
    s16 j;
    s16 screen_x;
    s16 screen_y;
    s16 draw_x;
    s16 draw_y;
    s16 tile_right;
    s16 tile_bottom;
    s16 s;
    s16 t;
    s16 place;
    s16 number;
    s16 last_place;
    s16 column;
    s16 row;
    s32 palette;
    u16 *places;
    u16 *texels;
    s16 step_s;
    s16 step_t;
    u16 mask;
    u16 shift;
    s32 unused;
    s32 count;
    Gfx *list;
    Gfx *start;
    Tile *tiles;
    u16 (*palettes)[16];
    u16 (*loaded)[16];

    places = map->places;
    texels = map->texels;
    tiles = map->tiles;
    palettes = map->palettes;
    loaded = NULL;
    count = 0;
    last_place = -1;
    left = map->window_x;
    x = map->x;
    if ((list = PictureAlloc(0x1B30)) != NULL) {
        start = list;
        if (left < clip_edges) {
            left = clip_edges;
            x += left - map->window_x;
        }
        top = map->window_y;
        y = map->y;
        if (top < clip_top) {
            top = clip_top;
            y += top - map->window_y;
        }
        right = map->window_x + map->window_width;
        if (right > clip_right) {
            right = clip_right;
        }
        bottom = map->window_y + map->window_height;
        if (bottom > clip_bottom) {
            bottom = clip_bottom;
        }
        mask = map->tile_width - 1;
        if (map->tile_width == 16) {
            shift = 4;
        } else {
            shift = 5;
        }
        start_x = left - (x & mask);
        start_y = top - (y & mask);
        tiles_across = (right - left + (mask - 1)) >> shift;
        tiles_down = (bottom - top + (mask - 1)) >> shift;
        if ((x & mask) != 0) {
            tiles_across++;
        }
        if ((y & mask) != 0) {
            tiles_down++;
        }
        screen_y = start_y;
        row = (y >> shift) % map->wrap_rows;
        if (row < 0) {
            row += map->wrap_rows;
        }
        gSPDisplayList(draw_list_end++, sprite_setup_list);
        for (j = 0; j < tiles_down; j++) {
            screen_x = start_x;
            column = (x >> shift) % map->wrap_columns;
            if (column < 0) {
                column += map->wrap_columns;
            }
            for (i = 0; i < tiles_across; i++) {
                place = column + row * map->columns;
                number = places[place];
                palette = tiles[number].palette;
                place = tiles[number].picture;
                if (number != 0) {
                    count++;
                    step_s = sprite_ways[tiles[number].turn * 2];
                    step_t = sprite_ways[tiles[number].turn * 2 + 1];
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
                    if (draw_x < right && draw_y < bottom && tile_right >= left && tile_bottom >= top) {
                        if (draw_x < left) {
                            s = left - draw_x;
                            if (step_s == -1) {
                                s = map->tile_width - 1 - s;
                            }
                            draw_x = left;
                        }
                        if (draw_y < top) {
                            t = top - draw_y;
                            if (step_t == -1) {
                                t = map->tile_height - 1 - t;
                            }
                            draw_y = top;
                        }
                        if (tile_right >= right) {
                            tile_right = right - 1;
                        }
                        if (tile_bottom >= bottom) {
                            tile_bottom = bottom - 1;
                        }
                        if (map->full_palette == 0) {
                            if (palettes + palette != loaded) {
                                gDPLoadTLUT_pal16(draw_list_end++, 0, palettes + palette);
                                loaded = palettes + palette;
                            }
                            if (place - 1 != last_place) {
                                gDPLoadTextureTile_4b(draw_list_end++,
                                                      texels + (place - 1) * map->tile_width * map->tile_height / 4,
                                                      G_IM_FMT_CI, map->tile_width, map->tile_height, 0, 0,
                                                      map->tile_width - 1, map->tile_height - 1, 0, G_TX_CLAMP,
                                                      G_TX_CLAMP, 0, 0, 0, 0);
                                last_place = place - 1;
                            }
                        } else {
                            if (palettes + palette != loaded) {
                                gDPLoadTLUT_pal256(draw_list_end++, palettes + palette);
                                loaded = palettes + palette;
                            }
                            if (place - 1 != last_place) {
                                gDPLoadTextureTile_8b(draw_list_end++,
                                                      texels + (place - 1) * map->tile_width * map->tile_height / 2,
                                                      G_IM_FMT_CI, map->tile_width, map->tile_height, 0, 0,
                                                      map->tile_width - 1, map->tile_height - 1, 0, G_TX_CLAMP,
                                                      G_TX_CLAMP, 0, 0, 0, 0);
                                last_place = place - 1;
                            }
                        }
                        gSPTextureRectangle(draw_list_end++, draw_x << 2, draw_y << 2, tile_right << 2,
                                            tile_bottom << 2, 0, s << 5, t << 5, step_s << 10, step_t << 10);
                    }
                }
                screen_x += map->tile_width;
                column = (column + 1) % map->wrap_columns;
            }
            screen_y += map->tile_height;
            row = (row + 1) % map->wrap_rows;
        }
        gSPEndDisplayList(list++);
        gSPDisplayList(draw_list_end++, start);
    }
}

/*
 * @routine 800394BC TileMapInit
 * WHAT IT DOES: Sets a tile map up from its file.
 * HOW: The window is the whole screen and the map wraps at its own size; its parts are found from the
 *      distances at the file's start.
 * Entry: the map, the file. Exit: nothing.
 */
void TileMapInit(TileMap *map, TileFile *file) {
    u8 *base = (u8 *)file;
    s32 unused[2];

    map->x = 0;
    map->y = 0;
    map->columns = file->columns;
    map->rows = file->rows;
    map->wrap_columns = map->columns;
    map->wrap_rows = map->rows;
    map->tile_width = file->tile_width;
    map->tile_height = file->tile_height;
    map->full_palette = file->full_palette;
    map->window_x = 0;
    map->window_y = 0;
    map->window_width = 320;
    map->window_height = 240;
    map->places = (u16 *)(base + file->places);
    map->texels = (u16 *)(base + file->texels);
    map->tiles = file->tiles;
    map->palettes = (u16 (*)[16])(base + file->palettes);
}
