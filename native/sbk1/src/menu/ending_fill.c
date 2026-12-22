/* The ending's backdrops and its curtain in a window of another shape than the console's
 * screen. Their pictures were made for a strip 288 wide and 80 high; a wide window sees
 * farther along it, and a high one gets a higher strip (platform/gfx/drawer.c gives it its
 * share of the window). So they go on: the far mountains and the snow as they repeat, the
 * shop at either end with more of its own wall, the curtain with more of its folds, and over
 * the mountains there is more sky. Nothing of the scene is changed by it: all is taken from
 * the places the pictures have. */
#include "sbk.h"
#include "frame.h"

#define TILE 16
#define BANKS 16               /* the palettes of 16 colours a list can have loaded */
#define ROUND 20               /* the scenes' pictures repeat after so many columns, */
#define WHOLE 40               /* and a scene with its shop has so many */
#define ROWS 5                 /* of the strip */
#define STRIP 80               /* its lines, of the 208 the console showed */
#define SHOWN 208
#define TOP 16                 /* its first */

#define STALL_ROW 1            /* where the scenes lie in the picture: the one with the stall, */
#define HOUSE_ROW 16           /* the one with the house */
#define PEAKS_ROW 31           /* and the mountains */
#define PEAKS_ROWS 4
#define SKY_GREEN 139          /* the mountains' sky at the top: this, no red and all of the blue */

#define VALANCE_ROW 1          /* the curtain's rows */
#define FOLDS_ROW 3
#define CURTAIN_COLUMNS 20
#define CURTAIN_ROUND 2        /* its folds repeat after so many columns */

extern s16 tile_turns[8];     /* for each way round the step across, then down */
extern Gfx fade_dl[];         /* for a colour laid over what is there */
extern Gfx flat_dl[];         /* for pictures */

/* what is seen of the strip */
typedef struct Strip {
    s32 left;
    s32 right;
    s32 above;                 /* the lines it is higher than the console's */
    s32 palette;               /* the one loaded last */
} Strip;

/*
 * WHAT IT DOES: Finds how far the strip reaches in this window.
 * HOW: A tile more to each side, for what moves between two frames.
 * Entry: the strip to fill in. Exit: nothing.
 */
static void StripFind(Strip *s) {
    s32 top;
    s32 bottom;

    MachinePictureEdges(&s->left, &top, &s->right, &bottom);
    s->left -= TILE;
    s->right += TILE;
    s->above = (bottom - top) * STRIP / SHOWN - STRIP;
    s->above = s->above > 0 ? s->above + 1 : 0;
    s->palette = -1;
}

/* a place that goes on by one pixel now and then */
typedef struct Creep {
    s32 at;
    s32 moved;                 /* by how much it did last */
    s32 since;                 /* the ticks drawn since */
} Creep;

static Creep peaks_creep;
static Creep curtain_creep;

/*
 * WHAT IT DOES: Finds how far behind its place a thing is drawn, so that it goes evenly.
 * HOW: What moves a pixel every so many ticks is drawn there with the last of them, and comes
 *   that way in even parts. A place that is far from the last one was set.
 * Entry: the thing's record, its place, the ticks for a pixel. Exit: how much to take from
 *   the place, in quarter pixels.
 */
static s32 CreepBehind(Creep *c, s32 at, s32 ticks) {
    if (at != c->at) {
        c->moved = at - c->at;
        if (c->moved != 1 && c->moved != -1) {
            c->moved = 0;
        }
        c->at = at;
        c->since = 0;
    } else if (c->since < ticks) {
        c->since++;
    }
    return c->since < ticks ? c->moved * 4 * (ticks - 1 - c->since) / ticks : 0;
}

/*
 * WHAT IT DOES: a in b, never below 0.
 */
static s32 Within(s32 a, s32 b) {
    a %= b;
    return a < 0 ? a + b : a;
}

/*
 * WHAT IT DOES: Draws one tile of a picture.
 * Entry: the strip, the picture, 1 when its tiles have 256 colours and 0 for 16, the tile's
 *   column and row, where it goes (quarter pixels), 1 to turn it upside down and 2 left to right. Exit: nothing.
 */
static void TileWrite(Strip *s, const TileMap *map, u8 full_palette, s32 column, s32 row, s32 x, s32 y, s32 turn) {
    const TileMapFile *file = map->file;
    const Tile *tile;
    s32 number;
    s32 step_s;
    s32 step_t;
    s32 i;

    if (column < 0 || column >= file->columns || row < 0 || row >= file->rows || gfx_next - frame_work->list > LIST_FULL) {
        return;
    }
    number = file->map[column + row * file->columns];
    tile = &file->tiles[number];
    if (number == 0 || tile->picture < 1 || tile->picture > file->picture_count) {
        return;
    }
    if (tile->palette != s->palette) {
        s->palette = tile->palette;
        if (full_palette == 0) {
            gDPLoadTLUT_pal16(gfx_next++, s->palette & (BANKS - 1), &file->palettes[s->palette]);
        } else {
            for (i = 0; i < BANKS && s->palette + i < file->palette_count; i++) {
                gDPLoadTLUT_pal16(gfx_next++, i, &file->palettes[s->palette + i]);
            }
        }
    }
    step_s = tile_turns[(tile->turn & 3) * 2] * (turn & 2 ? -1 : 1);
    step_t = tile_turns[(tile->turn & 3) * 2 + 1] * (turn & 1 ? -1 : 1);
    gDPLoadTextureTile_4b(gfx_next++, file->pictures[tile->picture - 1], G_IM_FMT_CI, TILE, TILE, 0, 0, TILE, TILE, full_palette == 0 ? tile->palette & (BANKS - 1) : 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gSPTextureRectangle(gfx_next++, x, y, x + (TILE << 2), y + (TILE << 2), 0, step_s == -1 ? (TILE - 1) << 5 : 0, step_t == -1 ? (TILE - 1) << 5 : 0, (u16)(step_s << 10), (u16)(step_t << 10));
}

/*
 * WHAT IT DOES: Lays the sky's colour over lines of the strip.
 * Entry: the strip, the first line and the one after the last, how thick, 0 to 255.
 * Exit: nothing.
 */
static void SkyWrite(const Strip *s, s32 top, s32 bottom, s32 thick) {
    gDPSetPrimColor(gfx_next++, 0, 0, 0, SKY_GREEN, 255, thick);
    gSPTextureRectangle(gfx_next++, s->left << 2, top << 2, s->right << 2, bottom << 2, 0, 0, 0, 1 << 10, 1 << 10);
}

/*
 * WHAT IT DOES: The far mountains, on to the window's sides, and the sky over them.
 * HOW: The picture goes round after 20 columns. Over it its first rows stand upside down,
 *   and turn into plain sky line by line.
 * Entry: the picture. Exit: nothing.
 */
void EndingPeaksFill(TileMap *map) {
    Strip s;
    s32 first_x = view_middle_x + map->window_x - map->x;
    s32 behind = CreepBehind(&peaks_creep, map->x, TICKS(1));
    s32 column;
    s32 row;
    s32 over;
    s32 i;

    StripFind(&s);
    over = s.above == 0 ? 0 : s.above > 2 * TILE ? 2 : 1;
    gxSpace(gfx_next++, GX_SPACE_LINES, 0, 16, TOP, 304, TOP + SHOWN);
    gxScroll(gfx_next++, (map->x << 2) - behind, 0, (ROUND * TILE) << 2, (WHOLE * TILE) << 2);
    if (s.above > over * TILE) {
        gSPDisplayList(gfx_next++, fade_dl);
        SkyWrite(&s, TOP - s.above, TOP - over * TILE, 255);
        gSPDisplayList(gfx_next++, flat_dl);
    }
    for (row = -over; row < PEAKS_ROWS; row++) {
        for (column = (s.left - first_x) / TILE - 1; first_x + column * TILE < s.right; column++) {
            TileWrite(&s, map, 1, Within(column, ROUND), PEAKS_ROW + (row < 0 ? -1 - row : row), ((first_x + column * TILE) << 2) + behind, (TOP + row * TILE) << 2, row < 0);
        }
    }
    if (over != 0) {
        gSPDisplayList(gfx_next++, fade_dl);
        for (i = 0; i < over * TILE; i++) {
            SkyWrite(&s, TOP - 1 - i, TOP - i, 255 * (i + 1) / (over * TILE + 1));
        }
        gSPDisplayList(gfx_next++, flat_dl);
    }
    gxSpace(gfx_next++, GX_SPACE_SCREEN, 0, 16, 16, 304, 224);
}

/*
 * WHAT IT DOES: The near backdrop, on to the window's sides.
 * HOW: The snow and the trees go round after 20 columns. A scene of 40 has its shop at one
 *   end: the stall at the left, whose counter goes on, or the house at the right, whose wall
 *   does; at the other end the snow goes on.
 * Entry: the picture, the columns the scene has. Exit: nothing.
 */
void EndingSceneFill(TileMap *map, s32 columns) {
    Strip s;
    s32 first_x = view_middle_x + map->window_x - map->x;
    s32 first_row = map->y / TILE;
    s32 column;
    s32 from;
    s32 row;
    s32 k;
    s32 turn;

    StripFind(&s);
    gxSpace(gfx_next++, GX_SPACE_LINES, 0, 16, TOP, 304, TOP + SHOWN);
    gxScroll(gfx_next++, map->x << 2, 0, (columns * TILE) << 2, (WHOLE * TILE) << 2);
    for (row = 0; row < ROWS; row++) {
        for (column = (s.left - first_x) / TILE - 1; first_x + column * TILE < s.right; column++) {
            from = column;
            turn = 0;
            if (columns != WHOLE) {
                from = Within(column, columns);
            } else if (first_row == STALL_ROW) {
                if (column < 0) {
                    from = row < 2 ? Within(column, 3) : 0;
                } else if (column >= WHOLE) {
                    from = ROUND + Within(column, ROUND);
                }
            } else if (column < 0) {
                from = Within(column, ROUND);
            } else if (column >= WHOLE) {
                k = Within(column, 2);
                from = row == 0 ? 35 : 35 + k;
                turn = row == 0 && k == 1 ? 2 : 0;
            }
            TileWrite(&s, map, 1, from, first_row + row, (first_x + column * TILE) << 2, (TOP + row * TILE) << 2, turn);
        }
    }
    gxSpace(gfx_next++, GX_SPACE_SCREEN, 0, 16, 16, 304, 224);
}

/*
 * WHAT IT DOES: The curtain, on to the window's sides and as high as the strip.
 * HOW: Its folds repeat after two columns; those beside the console's screen are its first
 *   two, without the writing. In a higher strip there is more of them between its upper edge
 *   and the rows below, and it rises by as much more as it is higher, to be gone when the
 *   console's was.
 * Entry: the picture. Exit: nothing.
 */
void EndingCurtainFill(TileMap *map) {
    Strip s;
    s32 first_x = view_middle_x + map->window_x - map->x;
    s32 risen;                  /* these in quarter pixels */
    s32 upper;
    s32 column;
    s32 from;
    s32 row;
    s32 y;

    StripFind(&s);
    risen = (((map->y - TOP) << 2) - CreepBehind(&curtain_creep, map->y, TICKS(2))) * (STRIP + s.above) / STRIP;
    upper = ((TOP - s.above) << 2) - risen;
    gxSpace(gfx_next++, GX_SPACE_LINES, 0, 16, TOP, 304, TOP + SHOWN);
    gxScroll(gfx_next++, map->x << 2, risen, (CURTAIN_COLUMNS * TILE) << 2, (WHOLE * TILE) << 2);
    for (row = ROWS - 1; row > -ROWS * 100; row--) {
        y = ((TOP + row * TILE) << 2) - risen;
        if (y < upper) {                              /* the upper edge, over the last folds */
            y = upper;
        }
        for (column = (s.left - first_x) / TILE - 1; first_x + column * TILE < s.right; column++) {
            from = column >= 0 && column < CURTAIN_COLUMNS ? column : Within(column, CURTAIN_ROUND);
            TileWrite(&s, map, 0, from, y == upper ? VALANCE_ROW : row < 1 ? FOLDS_ROW : VALANCE_ROW + row, (first_x + column * TILE) << 2, y, 0);
        }
        if (y == upper) {
            break;
        }
    }
    gxSpace(gfx_next++, GX_SPACE_SCREEN, 0, 16, 16, 304, 224);
}
