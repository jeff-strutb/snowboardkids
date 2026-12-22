/* panels.h: the race's display: the records its files share, and where a panel stands in
 * a view of any size. */
#ifndef RACE_PANELS_H
#define RACE_PANELS_H
#include "sbk2.h"

/* The panels' places are written down for the console's views, whose edges lay 160 dots
 * to the sides and 120 above and below the middle, 52 for two people, 72 and 52 for more.
 * A view reaches further here. Each panel says at which side it stands, and is moved out as
 * far as that side (race/panel_places.c). */
enum { PANEL_LEFT = -1, PANEL_MIDDLE = 0, PANEL_RIGHT = 1, PANEL_TOP = -1, PANEL_BOTTOM = 1 };
enum { PANEL_SCREEN = -1 };             /* for a player: the whole window */

enum { REACHED_GOAL = 0x80000 };        /* in Player.rider_flags */

/* a sheet's pictures by number: the race's panel sheet (CourseThingsLoadLargeFile) */
enum { PICTURE_COINS_WON = 20, PICTURE_COIN_TOTAL = 21, PICTURE_ROUNDS_WON = 22, PICTURE_SIGN = 30, PICTURE_CLOCK = 35, PICTURE_BONUS = 36 };

/* the sign that shows a rider's place */
typedef struct PlacePanel {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ Player *rider;
    /* 0x10 */ s32 who;
} PlacePanel;

/* what a rider holds, and how many shots he has left */
typedef struct ItemPanel {
    /* 0x00 */ Sprite shot;
    /* 0x0C */ Sprite item;
    /* 0x18 */ Sprite count;
    /* 0x24 */ Label line;
    /* 0x30 */ char digits[4];
    /* 0x34 */ Player *rider;
    /* 0x38 */ s32 who;
} ItemPanel;

typedef struct LapPanel {
    /* 0x00 */ Sprite sign;
    /* 0x0C */ Sprite lap;
    /* 0x18 */ Sprite slash;
    /* 0x24 */ Sprite laps;
    /* 0x30 */ Label line;
    /* 0x3C */ char text[8];
    /* 0x44 */ Player *rider;
    /* 0x48 */ s32 who;
} LapPanel;

typedef struct CoinPanel {
    /* 0x00 */ const SpriteSheet *letters;
    /* 0x04 */ s16 x, y;
    /* 0x08 */ Sprite coin;
    /* 0x14 */ Label line;
    /* 0x20 */ char text[8];
    /* 0x28 */ Player *rider;
    /* 0x2C */ s16 who;
    /* 0x2E */ s16 step;
} CoinPanel;

/* how much a boss can still take */
typedef struct BossGauge {
    /* 0x00 */ Sprite marks[10];
    /* 0x78 */ s16 character;           /* whose pictures */
    /* 0x7A */ s16 full;                /* how many marks are lit */
    /* 0x7C */ s16 wait;
} BossGauge;

/* the box with the item a rider holds, alone */
typedef struct GoodsPanel {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ Player *rider;
    /* 0x10 */ s32 who;
} GoodsPanel;

/* A panel that comes up out of nothing: a picture that can be seen through, and a number. */
typedef struct PrizePanel {
    /* 0x00 */ LitSprite sign;
    /* 0x10 */ const SpriteSheet *letters;
    /* 0x14 */ s32 seen;                /* how much of it is seen, up to 0xFF */
    /* 0x18 */ s32 amount;
    /* 0x18 */ Player *rider;
} PrizePanel;

#endif
