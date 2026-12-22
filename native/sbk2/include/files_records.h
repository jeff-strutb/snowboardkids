/* files_records.h: the native records of the files that are neither models, their pictures
 * nor sound. files.h includes it; LoadPlain and LoadPacked give these records. Some stand
 * beside what they are for: a course's ground, the race's corners and the intro's cuts in
 * race.h (GroundFile, RaceCorners, RiderSnapshots), the computer riders' ways and the
 * recorded inputs in player.h (CourseWays; a row of RecordedInput).
 *
 * Every record comes from the pack and is const. What the game writes in play (a coin that
 * was taken, a script's events) the task copies to memory of its own. Rows that had a mark
 * at their end on the cartridge have a count here instead. */
#ifndef SBK2_FILES_RECORDS_H
#define SBK2_FILES_RECORDS_H
#include "types.h"
#include "gbi.h"

/* ---- sprite sheets ------------------------------------------------------------------ */

/* A picture of a sheet. Its image holds one column and one row more than the picture is
 * wide and high, the texels that lie there on the cartridge (the next row's first, the
 * next picture's): the game reads them at the edge when it scales. */
typedef struct SheetPicture {
    const SbkImage *image;
    u16 palette;                /* its own palette in the sheet, from 0 */
    u16 width;
    u16 height;
    u8 wide;                    /* 1: it has 256 colours */
} SheetPicture;

typedef struct SpriteSheet {
    s32 count;
    s32 palette_count;
    const SheetPicture *pictures;
    const SbkPalette *palettes; /* each of 16 colours */
    const SbkPalette *wide;     /* the 256 colours that start at each palette; NULL when no picture has 256 */
    const SbkImage *shade;      /* picture 0 read as brightness, in the riders' shared pictures: their shadow; else NULL */
} SpriteSheet;

/* ---- tiled pictures ------------------------------------------------------------------ */

/* what a place of a tiled picture shows */
typedef struct Tile {
    u16 picture;                /* from 1; 0 for nothing */
    u8 palette;                 /* from 0 */
    u8 turn;                    /* which of the ways round */
} Tile;

typedef struct TileMapFile {
    u16 columns;
    u16 rows;
    u16 tile_width;
    u16 tile_height;
    u8 wide;                    /* 1: its tiles have 256 colours */
    s32 picture_count;
    const SbkImage *const *pictures; /* pictures[n - 1] is picture n; a column and a row more, as a SheetPicture's */
    s32 palette_count;
    const SbkPalette *palettes; /* each of 16 colours, or of 256 when wide, one starting every 16 */
    s32 tile_count;
    const Tile *tiles;
    const u16 *map;             /* columns * rows: which tile lies at each place */
} TileMapFile;

/* ---- texts --------------------------------------------------------------------------- */

/* A text is a row of codes. The low 12 bits are a letter's picture in the letters' sheet,
 * the high 4 its width (0 for 12). From TEXT_CODES on it is no letter. */
enum {
    TEXT_CODES = 0xFFF0,
    TEXT_SKIP = 0xFFF0,         /* three numbers follow that are not for the writer */
    TEXT_NOTHING = 0xFFF1,
    TEXT_THIN_SPACE = 0xFFFB,
    TEXT_COLOUR = 0xFFFC,       /* the next code is the palette */
    TEXT_NEW_LINE = 0xFFFD,
    TEXT_SPACE = 0xFFFE,
    TEXT_END = 0xFFFF
};

typedef struct MessageGroup {
    s32 count;
    const u16 *const *texts;
} MessageGroup;

typedef struct MessageFile {
    s32 count;
    const MessageGroup *groups;
} MessageFile;

/* the lessons' words */
typedef struct TextFile {
    s32 count;
    const u16 *const *texts;
} TextFile;

/* the words of the credits' song, a line for each time they are shown */
typedef struct SongLine {
    s16 frame;                  /* when it comes */
    s16 length;                 /* its letters */
    const u8 *times;            /* one for each letter; NULL: all at once */
} SongLine;

typedef struct SongWordsFile {
    s32 count;
    const SongLine *lines;
} SongWordsFile;

/* ---- what stands on a course ----------------------------------------------------------- */

typedef struct CoinPlace {
    s8 shown;
    s8 seen;
    s16 wait;
    Vec3i at;
} CoinPlace;

typedef struct CoinsFile {
    s32 count;
    const CoinPlace *places;    /* the game writes in it: copy it */
} CoinsFile;

typedef struct ItemBoxPlace {
    s16 kind;                   /* 0 shots, 1 items */
    u16 turn;
    Vec3i at;
} ItemBoxPlace;

typedef struct ItemBoxesFile {
    s32 count;
    const ItemBoxPlace *places;
} ItemBoxesFile;

typedef struct LyingItemPlace {
    s8 shown;
    s8 kind;
    s16 item;
    Vec3i at;
} LyingItemPlace;

typedef struct LyingItemsFile {
    s32 count;
    const LyingItemPlace *places; /* the game writes in it: copy it */
} LyingItemsFile;

typedef struct TargetBoardPlace {
    s8 state;
    Vec3i at;
} TargetBoardPlace;

typedef struct TargetBoardsFile {
    s32 count;
    const TargetBoardPlace *places; /* the game writes in it: copy it */
} TargetBoardsFile;

typedef struct PictureBoardPlace {
    s16 picture;
    u16 frames;                 /* how many pictures it goes through; 0 for one that stays */
    u16 shape;                  /* its four corners start at corners[shape * 4] */
    u16 bulk;
    Vec3i at;
} PictureBoardPlace;

typedef struct PictureBoardsFile {
    s32 shape_count;
    const Vtx *corners;         /* four a shape */
    s32 count;
    const PictureBoardPlace *places;
} PictureBoardsFile;

/* ---- corners (the race's, RaceCorners, stand in race.h) ----------------------------------- */

/* a file of corners alone: the flashes' (four for each of nine kinds), the bursting
 * boxes' (24 for each of eight steps) */
typedef struct CornersFile {
    s32 count;
    const Vtx *corners;
} CornersFile;

/* ---- motions ------------------------------------------------------------------------------ */

#define PART_NO_PARENT 0xFF

/* a part of a body and the part it hangs on (PART_NO_PARENT: the body itself), in the
 * order they are put together */
typedef struct PartLink {
    u8 part;
    u8 parent;
} PartLink;

/* how a part is turned and where it sits at a time */
typedef struct MotionKey {
    u16 time;                   /* 0 in the last */
    s16 axis_x;
    s16 axis_y;
    s16 angle;
    u16 place;                  /* into the file's places */
} MotionKey;

/* one whole motion of a body */
typedef struct BodyMotion {
    s32 bone_count;
    const PartLink *links;      /* one a bone */
    const MotionKey *const *keys; /* the first key of each bone */
} BodyMotion;

typedef struct MotionFile {
    s32 count;
    const BodyMotion *motions;
    s32 place_count;
    const Vec3s *places;
} MotionFile;

/* ---- the town ----------------------------------------------------------------------------------- */

/* the ways people walk: each a row of numbers, how many points it has, then x and z of
 * each in whole units */
typedef struct TownPaths {
    s32 count;
    const s16 *const *paths;
} TownPaths;

/* ---- the scenes of the story ------------------------------------------------------------------------ */

enum { CUTSCENE_TRACKS = 16, CUTSCENE_EVENTS = 480, CUTSCENE_NO_EVENT = 0xFFFF };

typedef struct CutsceneTrack {
    u16 first;                  /* its first event */
    u16 pad02;
    s16 model;                  /* below 0: none */
    s8 unk6;
    s8 unk7;
    s8 unk8;
    s8 unk9;
} CutsceneTrack;

/* An event: a command and what it is given, a record of the command's own. */
typedef struct CutsceneEvent {
    union {
        u8 bytes[0x38];
        s32 words[14];
    } data;
    u16 next;
    u16 prev;
    u16 frame;
    u8 group;
    u8 command;
} CutsceneEvent;

/* The game works on a copy of it. */
typedef struct CutsceneScript {
    s32 unk0;
    char mark[8];
    u16 free_first;
    u16 free_last;
    u16 used;
    u8 data_size;
    u8 tracks_used;
    u16 unk14;
    u16 events_size;
    s16 set;
    s16 length;
    u8 title;
    u8 pad1D[3];
    CutsceneTrack tracks[CUTSCENE_TRACKS];
    CutsceneEvent events[CUTSCENE_EVENTS];
} CutsceneScript;

#endif
