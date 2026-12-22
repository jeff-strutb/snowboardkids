/* The tiled picture that slides past behind the menus. */
#include "sbk.h"

#define SLOT_BACKGROUND 0x26
#define MAP_WIDTH 768          /* in pixels, where the place starts over */
#define MAP_HEIGHT 512

typedef struct Tile {
    s16 picture;
    u8 palette;
    u8 turn;
} Tile;

typedef struct TileMap {
    s16 x;            /* 0x00: the place of the map at the window's corner */
    s16 y;
    s16 tile_width;   /* 0x04 */
    s16 tile_height;
    s16 columns;      /* 0x08 */
    s16 rows;
    s16 window_x;     /* 0x0C: from the middle of the view */
    s16 window_y;
    s16 window_width; /* 0x10 */
    s16 window_height;
    u16 *texels;      /* 0x14 */
    s16 *map;         /* 0x18 */
    Tile *tiles;      /* 0x1C */
    u16 *palettes;    /* 0x20 */
    s16 unread; /* 0x24: set to -1 and never read */
} TileMap;

/* the head of a tile map's file */
typedef struct TileMapFile {
    u16 columns;
    u16 rows;
    u16 tile_width;
    u16 tile_height;
    u16 pad8;
    u16 map;          /* these three from the file's start */
    u16 palettes;
    u16 texels;
    Tile tiles[1];    /* 0x10 */
} TileMapFile;

typedef struct Background {
    OBJECT_HEAD(Background);
    s16 columns;      /* 0x18 */
    s16 rows;
    TileMap map;      /* 0x1C */
} Background;

extern s16 loaded_blocks[];     /* what each loaded file is known by */
extern void *back_draw_list;     /* what is to be drawn behind this frame */

void TileMapDraw(TileMap *map, u8 full_palette, s16 columns, s16 rows);
void TileMapOpen(TileMap *map, TileMapFile *file);
void *MemoryAddress(s32 file);
void DrawQueueAdd();
void ObjectSetUpdate();

/*
 * @routine 80017078 MenuBackgroundDraw
 * WHAT IT DOES: Draws the background.
 * HOW: Tiles of 16 colours; it starts over at its own last column and row.
 * Entry: the object. Exit: nothing.
 */
void MenuBackgroundDraw(Background *o) {
    TileMapDraw(&o->map, 0, o->columns, o->rows);
}

/*
 * @routine 800170AC MenuBackgroundUpdate
 * WHAT IT DOES: Slides the background one pixel right and one up.
 * HOW: The place goes left and down on a map of 768 by 512 pixels.
 * Entry: the object. Exit: nothing.
 */
void MenuBackgroundUpdate(Background *o) {
    TileMap *map = &o->map;

    o->map.x--;
    if (o->map.x < 0) {
        o->map.x = MAP_WIDTH - 1;
    }
    map->y = (map->y + 1) & (MAP_HEIGHT - 1);
    DrawQueueAdd(&back_draw_list, MenuBackgroundDraw, o);
}

/*
 * @routine 8001710C MenuBackgroundInit
 * WHAT IT DOES: Sets the background up from the file in slot 0x26.
 * HOW: Goes on with MenuBackgroundUpdate from the next frame.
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
 * HOW: The sizes are copied, the three places in the file become pointers,
 *   and the window is a little under the whole screen.
 * Entry: the map to fill in, the file. Exit: nothing.
 */
void TileMapOpen(TileMap *map, TileMapFile *file) {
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
    map->map = (s16 *)(file->map + (s32)file);
    map->texels = (u16 *)(file->texels + (s32)file);
    map->tiles = file->tiles;
    map->palettes = (u16 *)(file->palettes + (s32)file);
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
