/* shop.h: the shop that sells boards and the one that paints them: the memory of the two
 * scenes and the tasks both have. */
#ifndef SHOP_H
#define SHOP_H
#include "types.h"
#include "draw.h"
#include "actor.h"

#define SHOP_DESIGNS 16

/* The files of the board shop, by their place in Shop.files. */
enum { SHOP_LETTERS = 0, SHOP_MARKS = 1, SHOP_PICTURE = 2, SHOP_FRAMES = 3, SHOP_NUMBERS = 4, SHOP_COIN = 5, SHOP_FILES = 6 };

/* The board shop's memory (src/menu/board_shop_scene.c). */
typedef struct Shop {
    /* 0x000 */ View views[3];
    /* 0x588 */ const void *files[SHOP_FILES];       /* sheets, but for the room, a tiled picture */
    /* 0x5A0 */ Xform turned;               /* the board under the cursor turns round */
    /* 0x5C0 */ u16 timer;
    /* 0x5C2 */ u16 turn;
    /* 0x5C5 */ u8 state;
    /* 0x5C6 */ u8 scroll;                  /* 1 to the left, 2 to the right */
    /* 0x5C7 */ u8 arrived;                 /* how many boards have finished sliding */
    /* 0x5C8 */ s8 cursor;
    /* 0x5C9 */ u8 count;
    /* 0x5CA */ u8 boards[12];              /* the ones for sale, 0x80 added once sold */
    /* 0x5D6 */ u8 talk;                    /* what the shopkeeper has to say, 0 once said */
    /* 0x5D7 */ u8 rows_open;               /* how far the window of the board's strengths is open */
    /* 0x5D8 */ u8 greeting;                /* the shopkeeper's words are shown */
} Shop; /* 0x5E0 */

/* The paint shop's memory (src/menu/board_shop.c). */
typedef struct PaintShop {
    /* 0x000 */ View views[4];
    /* 0x760 */ const SpriteSheet *letters;
    /* 0x764 */ const TileMapFile *picture; /* the room */
    /* 0x768 */ const SpriteSheet *design_sheet;
    /* 0x76C */ const SpriteSheet *frames; /* of its windows */
    /* 0x770 */ const SpriteSheet *number_letters;
    /* 0x774 */ const SpriteSheet *window; /* the letters of the shopkeeper's words */
    /* 0x778 */ const SpriteSheet *coin;
    /* 0x77C */ u16 timer;
    /* 0x77E */ u16 talk;                   /* what the shopkeeper has to say, 0 once said */
    /* 0x780 */ s16 top;                    /* the part of the board that is still old, from the middle */
    /* 0x782 */ s16 bottom;
    /* 0x784 */ u8 rows[4];                 /* the places in designs the list shows */
    /* 0x788 */ u8 designs[SHOP_DESIGNS];
    /* 0x798 */ u8 design_count;
    /* 0x799 */ u8 row;                     /* the one under the cursor, in rows */
    /* 0x79A */ u8 gone;                    /* the scene is left: 1 by the player, 2 once a board is done */
    /* 0x79B */ u8 state;
    /* 0x79C */ u8 scroll;                  /* 1 when the next one comes from the right or from above */
    /* 0x79D */ s8 moving;                  /* boards that have not yet arrived */
    /* 0x79E */ u8 coming;                  /* the board that slides in, of nine */
    /* 0x79F */ u8 leaving;                 /* the board that slides out */
    /* 0x7A0 */ u8 dropped;                 /* the place of the design that leaves the list */
    /* 0x7A1 */ s8 kind;
    /* 0x7A2 */ s8 level;                   /* of the kind's three */
    /* 0x7A3 */ u8 interrupt;               /* the shopkeeper may be cut short */
    /* 0x7A4 */ u8 words;                   /* which of his words are shown, 0 for none */
} PaintShop; /* 0x7A8 */

/* A board on show, a task of either shop. */
typedef struct ShopBoard {
    /* 0x00 */ Model model;
    /* 0x3C */ Xform stand;                 /* where it stands, copied to the model */
    /* 0x5C */ s32 slide;                   /* how far it moves in a step */
    /* 0x60 */ u8 step;
    /* 0x61 */ s8 index;                    /* its place among the ones for sale */
    /* 0x62 */ s8 spot;                     /* 0 to 2, from the left */
} ShopBoard;

/* The two arrows beside what can be scrolled. */
typedef struct ShopArrows {
    /* 0x00 */ LitSprite arrows[2];
    /* 0x20 */ u8 blink;
} ShopArrows;

/* The player's money. */
typedef struct ShopMoney {
    /* 0x00 */ Sprite digits[7];
    /* 0x54 */ Sprite sign;
    /* 0x60 */ u8 text[8];
} ShopMoney;

/* The picture of the room behind. */
typedef struct ShopRoom {
    /* 0x00 */ TileMap map;
    /* 0x2C */ const TileMapFile *picture;
} ShopRoom;

#endif
