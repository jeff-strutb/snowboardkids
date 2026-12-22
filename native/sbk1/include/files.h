/* files.h: the game's files as it has them in memory: native records made from
 * the cartridge's once, by the build (convert/), and never written to. Loading
 * one puts its record in a slot (FileLoad); MemoryAddress(loaded_blocks[slot])
 * is then the record. */
#ifndef FILES_H
#define FILES_H

/* The files, by number. Convert/files.c says where each lies on the cartridge. */
typedef enum FileId {
    FILE_NONE,
    /* a model with its lists, and the pictures on it: ModelFile and PicturesFile */
    FILE_COURSE_0_MODEL,        /* to course 9 */
    FILE_REWARD_STAND_MODEL = FILE_COURSE_0_MODEL + 10,
    FILE_TITLE_SCENERY_MODEL,
    FILE_COURSE_THINGS_MODEL,
    FILE_BOARD_MODELS,          /* their pictures are FILE_BOARD_DESIGNS, a sheet */
    FILE_RIDER_0_MODEL,         /* to rider 5 */
    FILE_COURSE_0_PICTURES = FILE_RIDER_0_MODEL + 6,    /* to course 9 */
    FILE_COURSE_THINGS_PICTURES = FILE_COURSE_0_PICTURES + 10,
    FILE_REWARD_STAND_PICTURES,
    FILE_TITLE_SCENERY_PICTURES,
    FILE_RIDER_0_PICTURES,      /* to rider 5 */
    /* sprite sheets: SpriteSheet */
    FILE_REWARD_WORDS = FILE_RIDER_0_PICTURES + 6,
    FILE_EFFECT_SPRITES,
    FILE_COURSE_0_SPRITES,      /* to course 9; course 7 has none */
    FILE_BOARD_DESIGNS = FILE_COURSE_0_SPRITES + 10,
    FILE_OPTION_LABELS,
    FILE_SMALL_LETTERS,
    FILE_SHOT_SPRITES,
    FILE_PANEL_SPRITES,
    FILE_BIG_LETTERS,
    FILE_NARROW_LETTERS,
    FILE_MENU_WINDOWS,
    FILE_MAIN_MENU_SPRITES,
    FILE_BOARD_MENU_SPRITES,
    FILE_SKILL_MENU_PICTURES,
    FILE_SHOP_SPRITES,
    FILE_SNOWFLAKE_SPRITES,
    FILE_TITLE_SPRITES,
    FILE_PAK_NOTES_SPRITES,
    FILE_FIRST_LOGO,
    FILE_SECOND_LOGO,
    FILE_ENDING_SPRITES,
    FILE_MESSAGE_WINDOW,
    /* tiled pictures: TileMapFile (the two logos above are of this kind too) */
    FILE_MENU_BACKGROUND,
    FILE_TITLE_BACKGROUND,
    FILE_PAK_NOTES_BACKGROUND,
    FILE_ENDING_BACKDROP,
    FILE_ENDING_FRONT,
    /* motions: MotionFile */
    FILE_RIDER_0_MOTIONS,       /* to rider 5 */
    FILE_FIGURE_MOTIONS = FILE_RIDER_0_MOTIONS + 6,
    FILE_ENDING_MOTIONS,
    /* the ground of a course: GroundFile */
    FILE_COURSE_0_GROUND,       /* to course 9 */
    /* recorded inputs: DemoInputs (records.h) */
    FILE_OPENING_SCENE_INPUTS = FILE_COURSE_0_GROUND + 10,
    FILE_DEMO_RACE_0_INPUTS,    /* to demo 4 */
    FILE_LESSON_0_INPUTS = FILE_DEMO_RACE_0_INPUTS + 5, /* to lesson 11; lesson 0 has none */
    /* sound (sound/sound_data.h) */
    FILE_WAVE_BANK = FILE_LESSON_0_INPUTS + 12, /* the bank with its waves */
    FILE_SONG_0,                /* to song 18 */
    FILE_WAVES = FILE_SONG_0 + 19, /* the waves' bytes, for the build alone (conv_file) */
    FILES
} FileId;

/* A sprite. Its image holds one column and one row more than the sprite is wide and
 * high, the texels that lie there on the cartridge (the next row's first, the next
 * picture's): the game reads them at the edge when it scales. */
typedef struct Sprite {
    const SbkImage *image;
    u16 palette;                /* its own palette in the sheet */
    u8 width;
    u8 height;
} Sprite;

typedef struct SpriteSheet {
    s32 count;
    s32 palette_count;
    const Sprite *sprites;
    const SbkPalette *palettes; /* each of 16 colours */
    const SbkPalette *wide;     /* the 256 colours that start at each palette, for sprites of 256 */
} SpriteSheet;

/* what a place of a tiled picture shows */
typedef struct Tile {
    s16 picture;                /* from 1 */
    u8 palette;
    u8 turn;                    /* which of the ways round, into tile_turns */
} Tile;

typedef struct TileMapFile {
    s16 columns;
    s16 rows;
    s16 tile_width;             /* 16 or 32 */
    s16 tile_height;
    s32 picture_count;
    const SbkImage *const *pictures; /* pictures[n - 1] is picture n; one column and row more, as a Sprite's */
    s32 palette_count;
    const SbkPalette *palettes; /* each of 16 colours; a tile of 256 has the sixteen from its own on */
    const s16 *map;             /* which tile lies at each place, 0 for none */
    const Tile *tiles;
} TileMapFile;

/* A model file: its lists, found by name through models.h. The records are there
 * for the slot to hold; nothing in play looks inside. */
typedef struct ModelFile {
    s32 list_count;
    const Gfx *const *lists;
} ModelFile;
typedef struct PicturesFile {
    s32 image_count;
    const SbkImage *const *images;
} PicturesFile;

/* A file of motions: a table of where each starts, in halfwords from the table, then
 * the motions; a number a halfword, in the host's order. In the riders' files the table
 * has one halfword for each motion, in the figures' (FILE_FIGURE_MOTIONS and
 * FILE_ENDING_MOTIONS) two, the high one first. */
typedef struct MotionFile {
    s32 count;                  /* halfwords in all */
    const s16 *data;
} MotionFile;

typedef struct GroundTriangle {
    u16 a;
    u16 b;
    u16 c;
    s8 kind;
    u8 second;                  /* the other half of a pair: only one side need be tried */
} GroundTriangle;

/* A cell's corners stand 0 1 on one end and 2 3 on the other: side 0 joins corners
 * 0 and 1, side 1 joins 2 and 3, side 2 joins 1 and 3, side 3 joins 0 and 2. */
typedef struct GroundCell {
    s16 next[4];                /* the cell behind each side; below 0, a wall */
    s16 corner[4];              /* into the points */
    s16 way_corner;             /* the point the way down the course is measured from */
    s16 angle;                  /* the way it runs there */
    u16 first;                  /* its triangles, */
    u16 end;                    /* up to but without this one */
    u16 pad18;
    u16 posts;                  /* bit n: the walls end at corner n, which is round */
} GroundCell;

typedef struct GroundFile {
    s32 point_count;
    const Vec3s *points;
    s32 triangle_count;
    const GroundTriangle *triangles;
    s32 cell_count;
    const GroundCell *cells;
} GroundFile;

#endif
