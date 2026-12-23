/* draw.h: what is drawn and where: the views of the screen, the models, the pictures
 * that stand in the world and the sprites, tiled pictures and texts on the screen. A
 * routine that shows one of them hands a pointer to its record to DrawAdd; the record
 * must last until the picture is built at the tick's end (PictureBuild), so it lies in
 * a task's or a scene's work, or comes from NodeAlloc. */
#ifndef DRAW_H
#define DRAW_H

#include "files_records.h"      /* sheets, tiled pictures and texts, as the converter makes them */

/* ---- views --------------------------------------------------------------------- */

/* A thing to draw: the view's list of a layer runs through the layers themselves,
 * whose own records draw nothing. */
typedef struct DrawNode {
    struct DrawNode *next;
    void (*draw)(void *arg);
    void *arg;
    u8 layer;
    u8 menu;            /* what it is a part of, drawn larger where it is touched (menu_room.c) */
} DrawNode;

/* A light as the game's tables give it. */
typedef struct LightSource {
    /* 0x0 */ u8 colour[3];
    /* 0x3 */ u8 pad3;
    /* 0x4 */ s8 direction[3];  /* where it comes from, 127 long */
    /* 0x7 */ u8 pad7;
} LightSource; /* 8 */

/* A light as the drawer reads it (gSPLight): the direction stands at 8. */
typedef struct Light {
    /* 0x0 */ u8 colour[3];
    /* 0x3 */ u8 pad3;
    /* 0x4 */ u8 colour_copy[3];
    /* 0x7 */ u8 pad7;
    /* 0x8 */ s8 direction[3];
    /* 0xB */ u8 padB[5];
} Light; /* 0x10 */

/* The two directions a mirroring surface needs (gSPLookAtX, gSPLookAtY). */
typedef struct LookAt {
    Light x;
    Light y;
} LookAt;

/* View.clears */
enum { CLEAR_COLOUR = 1, CLEAR_DEPTH = 2 };

/* A part of the screen with its own middle, edges, camera, lights and fog. What the
 * game sets (x to bottom, the lens) counts in the console's 320 by 240; where it lies
 * on the window (center_x to clip_bottom) is worked out from that (ViewPlace). */
typedef struct View {
    /* 0x000 */ struct View *parent;     /* its place and edges are taken from this one */
    /* 0x004 */ struct View *prev;       /* all views, a child after its parent */
    /* 0x008 */ struct View *next;
    /* 0x00C */ struct View *draw_prev;  /* all views as they are drawn, low priority first */
    /* 0x010 */ struct View *draw_next;
    /* 0x014 */ u8 priority;
    /* 0x015 */ u8 kind;                 /* 0 flat, 1 with depth */
    /* 0x016 */ u16 number;              /* what DrawAdd knows it by */
    /* 0x018 */ DrawNode layers[8];
    /* 0x0A0 */ s16 x;                   /* its middle, from the parent's */
    /* 0x0A2 */ s16 y;
    /* 0x0A4 */ s16 left;                /* its edges, from its middle */
    /* 0x0A6 */ s16 top;
    /* 0x0A8 */ s16 right;
    /* 0x0AA */ s16 bottom;
    /* 0x0AC */ s16 center_x;            /* its middle on the window, */
    /* 0x0AE */ s16 center_y;
    /* 0x0B0 */ s16 clip_left;           /* its edges there, cut to the parent's */
    /* 0x0B2 */ s16 clip_top;
    /* 0x0B4 */ s16 clip_right;
    /* 0x0B6 */ s16 clip_bottom;
    s16 own_center_x;                    /* the same as if the window were the console's screen */
    s16 own_center_y;
    s16 own_left;
    s16 own_top;
    s16 own_right;
    s16 own_bottom;
    /* 0x0B8 */ u8 clears;               /* CLEAR_COLOUR, CLEAR_DEPTH */
    /* 0x0B9 */ u8 clear_red;
    /* 0x0BA */ u8 clear_green;
    /* 0x0BB */ u8 clear_blue;
    /* 0x0BC */ u8 fade_red;
    /* 0x0BD */ u8 fade_green;
    /* 0x0BE */ u8 fade_blue;
    /* 0x0BF */ u8 fade;                 /* how much of that colour lies over it */
    /* 0x0C0 */ u8 fade_target;
    /* 0x0C1 */ u8 fade_steps;           /* whole steps until it is reached */
    s16 fade_step;                       /* what the running one adds */
    /* 0x0C8 */ Vp viewport;             /* its scale, as ViewSetScale has it */
    /* 0x0DA */ u16 group;               /* views that are lit and moved together */
    f32 fov;                             /* the lens (ViewSetLens): from top to bottom, in degrees */
    f32 aspect;                          /* width by height */
    f32 near;
    f32 far;                             /* where the console's view ended */
    f32 wide;                            /* how much more than the lens is seen to the sides, */
    f32 tall;                            /* and above and below; 1 for the lens's own */
    /* 0x120 */ Xform camera;
    /* 0x140 */ u16 light_count;
    /* 0x148 */ Light lights[8];         /* after the lights the light from everywhere */
    /* 0x1C8 */ s16 fog_near;
    /* 0x1CA */ s16 fog_far;
    /* 0x1CC */ u8 fog_red;
    /* 0x1CD */ u8 fog_green;
    /* 0x1CE */ u8 fog_blue;
    /* 0x1CF */ u8 fog_alpha;
    /* 0x1D0 */ f32 height;              /* 1 for as high as the screen */
    u8 goes_near;                        /* 1: in a window higher than wide it looks from nearer (ViewSetLens: 0) */
    f32 nearer;                          /* how much larger things are for that */
    u8 hidden;                           /* 1: nothing of it is drawn: the view of a player at another machine */
    void (*look)(void *look_arg);        /* asks in this tick what the view has in sight, drawn or not (ViewLook) */
    void *look_arg;
} View;

/* The iris: a view that is black but for an opening (draw/iris.c). */
typedef struct Iris {
    /* 0x000 */ View view;
    /* 0x1D8 */ LightSource light;
    /* 0x1E0 */ u8 ambient[4];
    /* 0x1E4 */ Vec3i place;     /* of the opening, and its way there */
    /* 0x1F0 */ Vec3i place_step;
    Vec3i place_end;
    /* 0x1FC */ Vec3s place_time;
    /* 0x204 */ s32 size;        /* 0x10000 is full */
    /* 0x208 */ s32 size_step;   /* what a step adds, */
    s32 size_end;             /* and where the steps end */
    /* 0x20C */ s16 size_time;
    /* 0x20E */ u16 angle;
    /* 0x210 */ s32 flags;
    /* 0x214 */ u8 red;          /* set, but not looked at */
    /* 0x215 */ u8 green;
    /* 0x216 */ u8 blue;
    /* 0x218 */ s8 shape;
} Iris;

/* The drawn view's part of the window, both ends in it, and its middle. */
typedef struct Edges {
    s16 left, top, right, bottom;
} Edges;
typedef struct Middle {
    s16 x, y;
} Middle;

/* ---- models -------------------------------------------------------------------- */

/* A model's display lists, one for each of three passes, or NULL: the solid parts,
 * then the two that are drawn after everything solid. */
typedef struct ModelLists {
    /* 0x0 */ s32 flags;         /* 1: it mirrors its surroundings */
    /* 0x4 */ const Gfx *pass[3];
} ModelLists; /* 0x10 */

/* One model where it stands. A thing of several parts has a row of them. */
typedef struct Model {
    /* 0x00 */ Xform at;
    /* 0x20 */ const ModelLists *lists;
    /* 0x24 */ const void *shapes;    /* the files its lists take from (gxModelFiles); */
    /* 0x28 */ const void *pictures;  /* NULL leaves the one before */
    /* 0x2C */ const void *paint;
    /* 0x30 */ Mtx *matrix;           /* made in the tick it is drawn in */
    /* 0x34 */ u8 light[3];           /* the colour of the light on it */
    /* 0x37 */ u8 count;              /* for a row of models, on the first: how many */
    /* 0x38 */ u8 shade[3];           /* and of the light from all around */
    /* 0x3B */ u8 alpha;
} Model; /* 0x3C */

/* A model whose texture slides over it (draw/sliding_texture.c). */
typedef struct SlidingPart {
    /* 0x00 */ Model part;
    /* 0x3C */ const SpriteSheet *pictures;
    /* 0x40 */ s32 unk40;
    /* 0x44 */ s16 s;            /* where the texture has slid to, in quarters of a texel */
    /* 0x46 */ s16 t;
    /* 0x48 */ s16 step_s;
    /* 0x4A */ s16 step_t;
    /* 0x4C */ s16 picture;
    /* 0x4E */ s16 is_8bit;      /* 256 colours, else 16 */
    /* 0x50 */ s16 palette;
} SlidingPart; /* 0x54 */

/* ---- pictures that stand in the world ------------------------------------------- */

/* What SheetFindPicture finds: a picture of a sheet and the palette it is seen in. */
typedef struct FoundPicture {
    /* 0x0 */ const SbkImage *image;
    /* 0x4 */ const SbkPalette *palette;
    /* 0x8 */ u16 width;
    /* 0xA */ u16 height;
} FoundPicture; /* 0xC */

/* Four corners with a picture of 16 colours on them, facing the viewer
 * (draw/world_pictures.c). */
typedef struct WorldPicture {
    /* 0x00 */ const Vtx *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ const SbkImage *image;
    /* 0x14 */ const SbkPalette *palette;
    /* 0x18 */ u8 width;
    /* 0x19 */ u8 height;
    /* 0x1A */ u8 alpha;
    /* 0x1C */ Mtx *matrix;      /* made in the tick it is drawn in */
} WorldPicture; /* 0x20 */

/* The same with a turn of its own. */
typedef struct TurnedPicture {
    /* 0x00 */ const Vtx *corners;
    /* 0x04 */ Xform at;
    /* 0x24 */ const SbkImage *image;
    /* 0x28 */ const SbkPalette *palette;
    /* 0x2C */ u8 width;
    /* 0x2D */ u8 height;
    /* 0x2E */ u8 alpha;
    /* 0x30 */ Mtx *matrix;
} TurnedPicture; /* 0x34 */

/* A picture of a sheet, of any size, flipped and rolled, facing the viewer
 * (draw/billboard.c). */
typedef struct Billboard {
    /* 0x00 */ const Vtx *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ const SpriteSheet *sheet;
    /* 0x14 */ u16 frame;
    /* 0x16 */ u8 alpha;
    /* 0x17 */ u8 flip;
    /* 0x18 */ Mtx *matrices;    /* four, made in the tick it is drawn in */
    /* 0x28 */ s32 scale_x;      /* 0x1000 is its own size */
    /* 0x2C */ s32 scale_y;
    /* 0x30 */ u16 roll;
    /* 0x32 */ s16 palette;      /* counted from the picture's own */
    /* 0x34 */ Xform turned;     /* the place, for the one that stands turned */
} Billboard;

/* An animation is a row of steps, each a picture and how long it stays. */
typedef struct AnimStep {
    s8 x;                       /* the picture's place, from the sprite's */
    s8 y;
    s16 command;
    s16 picture;
    s16 time;                   /* steps, or the step to go back to */
} AnimStep;
typedef struct Animation {
    AnimStep *steps;
    s16 count;
    u16 way;                    /* how a puff of it behaves (draw/puffs.c) */
} Animation;

/* A sprite that stands in the world and plays an animation of its sheet. */
typedef struct WorldSprite {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ s16 kind;
    /* 0x06 */ u8 flags;
    /* 0x07 */ u8 way;
    /* 0x08 */ Animation *animation;
    /* 0x0C */ AnimStep *steps;
    /* 0x10 */ s16 number;      /* the animation's */
    /* 0x12 */ s16 picture;
    /* 0x14 */ s16 step;
    /* 0x16 */ s16 wait;
    /* 0x18 */ Billboard board;
} WorldSprite; /* 0x4C, without the turned place of its board */

/* ---- sprites on the screen: places are dots from the middle of the view ----------- */

/* a sprite as it is */
typedef struct Sprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ const SpriteSheet *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 palette;       /* looked at by the ...Palette routines only */
} Sprite; /* 0xC */

/* one that can be lit, flipped and recoloured */
typedef struct LitSprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ const SpriteSheet *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ s16 bright;
    /* 0xC */ u8 flip;
    /* 0xD */ u8 palette;       /* from 1; 0 is the frame's own, PALETTE_WHITE + 1 all white */
    /* 0xE */ u8 alpha;
} LitSprite; /* 0x10 */

/* one that fades into a colour */
typedef struct BlendedSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ const SpriteSheet *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ u8 red;
    /* 0x0B */ u8 green;
    /* 0x0C */ u8 blue;
    /* 0x0D */ u8 alpha;
    /* 0x0E */ u8 flip;
    /* 0x0F */ u8 palette;
    /* 0x10 */ u8 blend;
} BlendedSprite; /* 0x14 */

/* one of any size, its place in its middle */
typedef struct ScaledSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ const SpriteSheet *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ u16 scale_x;     /* texels a dot, 0x400 for one: less is bigger */
    /* 0x0C */ u16 scale_y;
    /* 0x0E */ s16 turn;        /* set by some, not looked at */
    /* 0x10 */ s16 bright;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
    /* 0x14 */ u8 alpha;        /* or the row of a sprite of two rows */
} ScaledSprite; /* 0x18 */

/* one of any size of which only the start is shown, its place in its corner */
typedef struct PartSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ const SpriteSheet *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ u16 scale_x;
    /* 0x0C */ u16 scale_y;
    /* 0x0E */ u16 width;       /* how much of it, in texels */
    /* 0x10 */ u16 height;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
} PartSprite; /* 0x14 */

/* a rectangle of one colour */
typedef struct FillRect {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s16 width;
    /* 0x6 */ s16 height;
    /* 0x8 */ u8 red;
    /* 0x9 */ u8 green;
    /* 0xA */ u8 blue;
} FillRect; /* 0xC */

/* A tiled picture and the window it is seen through, whose place counts from the
 * console's screen's corner. */
typedef struct TileMap {
    /* 0x00 */ s16 x;           /* what part of the map the window shows */
    /* 0x02 */ s16 y;
    /* 0x04 */ u16 tile_width;  /* 16 or 32 */
    /* 0x06 */ u16 tile_height;
    /* 0x08 */ u16 columns;
    /* 0x0A */ u16 rows;
    /* 0x0C */ u16 wrap_columns; /* after so many it begins again */
    /* 0x0E */ u16 wrap_rows;
    /* 0x10 */ s16 window_x;
    /* 0x12 */ s16 window_y;
    /* 0x14 */ s16 window_width;
    /* 0x16 */ s16 window_height;
    /* 0x18 */ s16 full_palette; /* 0: 16 colours a tile, else 256 */
    /* 0x1C */ const TileMapFile *file;
} TileMap; /* 0x2C */

/* A sheet of 256 colours with a second palette mixed from its first picture's, for sprites
 * whose palette is TINTED (draw/palette_tint.c). They take &tint->sheet, not the file. */
enum { TINTED = 0x11 };
typedef struct PaletteTint {
    SpriteSheet sheet;          /* the file's, with the palettes below */
    const SbkPalette *own;      /* the first picture's */
    SbkPalette palettes[TINTED];
    u32 tinted[256];
} PaletteTint;

/* ---- texts --------------------------------------------------------------------- */

/* a text in the small letters (draw/small_letters.c) */
typedef struct Label {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ u16 palette;
    /* 0x6 */ u16 bright;       /* 0 to 0xFF; looked at by SmallLettersDrawDark only */
    /* 0x8 */ const char *text;
} Label; /* 0xC */

/* a text in the game's own letters (draw/letters.c) */
typedef struct Letters {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ const u16 *text;
    /* 0x08 */ const SpriteSheet *sheet;
    /* 0x0C */ u16 bright;
    /* 0x0E */ u16 alpha;
    /* 0x10 */ u8 palette;      /* 0 lets the text choose */
    /* 0x11 */ u8 limit;        /* how much of the text LettersDrawLineStart writes */
} Letters; /* 0x14 */

/* ---- the picture being built ------------------------------------------------------ */

enum { PICTURES = 3 };          /* used by turns: one is built, the last two are shown */

extern Gfx *draw_list_end;      /* the end of the display list being built */
extern Gfx *draw_list_memory[PICTURES];
extern s16 drawn_last;          /* what the drawing is set up for, DRAWN_*, -1 for nothing known */
extern s32 frame_made;          /* the pictures that were built, one a tick; what blinks goes by frame_counter */
extern View view_screen;        /* the whole screen, the first of all views */
extern View *view_now;          /* the view being drawn; NULL while tasks run */
extern s16 view_now_kind;       /* its kind */
extern s16 draw_layer;          /* the layer being drawn */
extern Mtx *view_turn_matrix;   /* its camera's own turn, for what always faces it */
extern Edges clip_edges;        /* its edges on the window, */
extern Middle clip_middle;      /* its middle */
extern const SbkPalette white_palette; /* colour 0 clear, all others white */
extern Xform identity_matrix;   /* no turn, no move */
extern Xform unturned_place;    /* no turn; the move is set as needed */

/* What drawn_last says. Whoever sets the drawing up in another way puts a number of his
 * own there, 0x300 and up, or -1. */
enum {
    DRAWN_FILLS = 0, DRAWN_SMALL_LETTERS = 1, DRAWN_MODELS = 3, DRAWN_PICTURES = 6, DRAWN_FADED_PICTURES = 7,
    DRAWN_SPRITES = 0x100, DRAWN_BILLBOARDS = 0x202, DRAWN_FADED_BILLBOARDS = 0x203
};

enum { PALETTE_WHITE = 0xFE };  /* a sprite's palette that is all white */

/* The parts of a view as the owner of matrices. */
enum { VIEW_LENS = 1, VIEW_TURN, VIEW_PLACE, VIEW_FACING };

/* Turns what is drawn next to the viewer: after the matrix of its place. */
#define gSPMatrixFacing(pkt) \
    gSPMatrixOf(pkt, view_turn_matrix, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW, view_now, VIEW_FACING)

/* ---- the window: any shape ------------------------------------------------------- */

/* The console's screen, 320 by 240, stands in the middle of the window as large as it
 * fits; the window reaches further at the sides or above and below. ScreenLeft() and the
 * others (gbi.h) give the real edges in the same dots, of the view being drawn, or of the
 * window while the tasks run. A view that reached the screen's edge, or the dark border
 * round it, reaches the window's; its lens is widened with it (draw/views.c). What stands
 * at an edge of a view is placed with ViewFromLeft and the others. */

/* How many times as far as on the console things are seen; from the console's end on they
 * fade. */
#define SEEN_FARTHER 4

#endif
