/* race.h: the memory of the race's scene, which all of it shares, and the records of the
 * courses. player.h has the riders.
 *
 *     Race *race;
 *     race = SceneMemory();
 *
 * Offsets are the console's. */
#ifndef RACE_H
#define RACE_H
#include "types.h"
#include "gbi.h"
#include "draw.h"
#include "player.h"

/* ---------------------------------------------------------------- the ground */

/* The ground is a chain of four-sided cells laid along the course, each split into
 * triangles. A cell's corners a and b stand at side 0, the end nearer the goal, c and d at
 * the side across, side 1; side 2 joins d and b, side 3 a and c. */
typedef struct GroundCell {
    /* 0x00 */ s16 next[4];                 /* the cell behind each side; below 0, a wall */
    /* 0x08 */ s16 pad08;                       /* on the cartridge, never read */
    /* 0x0A */ s16 left;                    /* how many cells it is to the goal */
    /* 0x0C */ u16 floor;                   /* its first triangle, */
    /* 0x0E */ u16 floor_count;             /* and how many */
    /* 0x10 */ u16 roof;                    /* those that hang over it */
    /* 0x12 */ u16 roof_count;
    /* 0x14 */ u16 a;                       /* into the points */
    /* 0x16 */ u16 middle_0;                /* the middle of side 0 */
    /* 0x18 */ u16 b;
    /* 0x1A */ u16 c;
    /* 0x1C */ u16 middle_1;
    /* 0x1E */ u16 d;
    /* 0x20 */ u16 pad20[2];                    /* the same */
} GroundCell; /* 0x24 */

typedef struct GroundTriangle {
    /* 0x00 */ u16 a;
    /* 0x02 */ u16 b;
    /* 0x04 */ u16 c;
    /* 0x06 */ u8 flags;                    /* bits 0 and 1: edge ab, bc was tried with the triangle before; from bit 2 the kind */
    /* 0x07 */ u8 mark;                     /* low half: what the board sounds like there; high half: the shade */
} GroundTriangle; /* 0x08 */

/* a course's ground file */
typedef struct GroundFile {
    s32 point_count;
    const Vec3s *points;
    s32 triangle_count;
    const GroundTriangle *triangles;
    s32 cell_count;
    const GroundCell *cells;
} GroundFile;

/* what the ground's routines work on (course/ground_cells.c) */
typedef struct Ground {
    /* 0x00 */ const GroundFile *file;
    /* 0x04 */ const Vec3s *points;
    /* 0x08 */ const GroundTriangle *triangles;
    /* 0x0C */ const GroundCell *cells;
    /* 0x10 */ u16 cell_count;
} Ground;

/* ---------------------------------------------------------------- the courses */

enum { COURSES = 16 };

/* What is known of a course: course_facts, a table on the cartridge. */
typedef struct CourseFacts {
    /* 0x00 */ s32 end_x;                   /* the end of a lap: the goal's gate, and where the lift takes the riders */
    /* 0x04 */ s32 end_z;
    /* 0x08 */ u16 end_turn;
    /* 0x0A */ u16 pad0A;
    /* 0x0C */ Vec3i top;                   /* where the lift arrives */
    /* 0x18 */ LightSource light;
    /* 0x20 */ u8 shade[4];                 /* the light from all around */
    /* 0x24 */ u8 fog_red;
    /* 0x25 */ u8 fog_green;
    /* 0x26 */ u8 fog_blue;
    /* 0x27 */ u8 pad27;
    /* 0x28 */ s16 music;
    /* 0x2A */ s16 pad2A;
} CourseFacts; /* 0x2C */

/* a place on the ground of something that stands or starts there */
typedef struct FloorSpot {
    s32 x, z;
} FloorSpot;

/* The file all races load: the corners of all flat pictures, four or more for each kind,
 * and places on riders and course things. */
typedef struct RaceCorners {
    s32 corner_count;
    const Vtx *corners;
    s32 spot_count;
    const Vec3i *spots;
} RaceCorners;

/* Race.spots by name; the course's own things have theirs beside their code */
enum {
    SPOT_SHOT = 0,              /* on a rider: where his shot starts, */
    SPOT_SHOT_SPEED = 1,        /* and its speed */
    SPOT_BOSS_SHOT = 8,         /* the same on a boss */
    SPOT_BOSS_SHOT_SPEED = 9,
    SPOT_PUSH = 15,             /* four: what a boost adds to the speed in a step */
    SPOT_STARS = 19,            /* from a rider to where the stars of a blow are shown */
    SPOT_BOSS_BALLS = 20,       /* seven: the balls the first boss is made of */
    SPOT_BOSS_JUMP = 27,
    SPOT_PUSH_ON_GROUND_3 = 39  /* two: as SPOT_PUSH, on the third kind of ground */
};

/* The intro's riders as they were at its cuts, four to a snapshot. Only what lies from
 * place on counts, and in it no pointer. */
typedef struct RiderSnapshots {
    s32 count;                  /* riders in all */
    const Player *riders;
} RiderSnapshots;

/* ---------------------------------------------------------------- the race */

/* Race.mode */
enum {
    MODE_RACE = 0,
    MODE_BOSS_7 = 1,            /* against the boss of course 7, 3 or 11 */
    MODE_BOSS_3 = 2,
    MODE_BOSS_11 = 3,
    MODE_COINS = 4,             /* course 12: all coins in the time */
    MODE_SHOTS = 5,             /* course 13: shoot the boards */
    MODE_TRICKS = 6,            /* course 14 */
    MODE_VERSUS = 8,
    MODE_LESSON = 9,            /* course 15 */
    MODE_DEMO = 10,
    MODE_INTRO = 11
};

/* Race.paused */
enum { PAUSE_NONE = 0, PAUSE_MENU = 1, PAUSE_MESSAGE = 12 };

/* Race.lift */
enum { LIFT_FREE = 0, LIFT_READY = 2, LIFT_TAKEN = 3 };

/* what the scene that made the race is told */
enum {
    RACE_GIVEN_UP = 2, RACE_AGAIN = 1, RACE_WON = 3, RACE_LOST = 4,
    GAME_WON = 5, GAME_LOST = 6, SHOTS_WON_WELL = 7, TRICKS_WON_WELL = 8, COINS_WON_WELL = 9
};

/* the layers of the race's views: ids and groups */
enum {
    VIEW_WORLDS = 0,            /* + the player: the course, */
    VIEW_SKIES = 4,             /* what lies behind it, */
    VIEW_PANELS = 8,            /* and the display */
    VIEW_SCREEN = 12,           /* over the whole window */
    VIEW_GROUP = 100            /* + the player: his course and sky, which one camera looks at */
};

/* The memory of the race's scene. */
typedef struct Race {
    /* 0x00 */ View *screen;                /* the whole window */
    /* 0x04 */ View *panels;                /* one view for each person playing: the display, */
    /* 0x08 */ View *worlds;                /* the course, */
    /* 0x0C */ View *skies;                 /* and what lies behind it */
    /* 0x10 */ Player *riders;              /* rider_count of them, the people first */
    /* 0x14 */ const RiderSnapshots *snapshots;   /* the intro's riders as they were at its cuts */
    /* 0x18 */ const SpriteSheet *panel_sheet;  /* these three are only held, so that they are there at once */
    /* 0x1C */ const void *things_shapes;       /* for the tasks that load them in the race */
    /* 0x20 */ const void *things_pictures;
    /* 0x28 */ const RaceCorners *corners_file;
    /* 0x2C */ HitTarget *targets;          /* what shots can hit in this tick */
    /* 0x30 */ Ground ground;
    /* 0x44 */ Vtx *corners;                /* of all flat pictures (RaceCorners); the file's own: nobody writes there */
    /* 0x48 */ Vec3i *spots;                /* SPOT_ above; the file's own too */
    /* 0x24 */ struct Boards *boards;       /* the boards to shoot (course/target_boards.c) */
    /* 0x4C */ s32 timer;                   /* steps until the scene goes on */
    /* 0x50 */ u32 frame;                   /* steps since the race began */
    /* 0x54 */ s32 time;                    /* what the clock shows, in steps */
    /* 0x58 */ u16 places_left;             /* what the next one at the goal between two laps gets (Player.arrival); it counts down */
    /* 0x5A */ u8 targets_hit;              /* boards shot, or coins taken, in the games */
    /* 0x5B */ u8 free_slots;               /* how many more loose things may lie about */
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    u8 sharers;                          /* people who share the screen: as human_count, but 1 in a race over the network */
    u8 views_shown;                      /* views on the screen: as view_count, but 1 there */
    /* 0x60 */ u8 gates_to_start;           /* goal gates that are not ready yet */
    /* 0x61 */ u8 demo_ends;
    /* 0x63 */ u8 lift;                     /* LIFT_ above */
    /* 0x64 */ u8 order[4];                 /* the riders, first to last */
    /* 0x74 */ u8 last_lap;                 /* one less than the race has */
    /* 0x75 */ u8 goal_rank;                /* what the next one in the goal gets; it counts down */
    /* 0x76 */ u8 paused;                   /* PAUSE_ above */
    /* 0x77 */ u8 choice;                   /* the line of the pause's window the cursor is on */
    /* 0x78 */ s8 message;                  /* 1: a window stands before the race; -1: it was read */
    /* 0x79 */ u8 waiting;                  /* start signals that still count; 0 once the riders may go */
    /* 0x7A */ u8 mode;                     /* MODE_ above */
    /* 0x7B */ u8 over;                     /* the display of the race is to go */
    /* 0x7C */ u8 results;                  /* and what was won is to come */
    /* 0x7D */ u8 lost;                     /* the time of a game is up */
    /* 0x7E */ u8 in_time;                  /* the coins were taken in less than the good time */
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 spinning_up;              /* riders on their way up at the lift that spins them, */
    /* 0x81 */ u8 spinning_down;            /* and down again */
    /* 0x82 */ u8 snapshot;                 /* the intro's next cuts */
    /* 0x85 */ u8 shot;
    /* 0x83 */ u8 no_coins;
    /* 0x84 */ u8 no_boxes;
    /* 0x86 */ u8 again;                    /* the story is played again: opponents and bosses are harder */
} Race;

/* ---------------------------------------------------------------- shots */

/* a shot on its way (src/weapon) */
typedef struct Shot {
    /* 0x00 */ WorldPicture picture;
    /* 0x20 */ const SpriteSheet *sheet;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ Vec3i pull;
    /* 0x3C */ s32 length;                  /* how long its speed is kept */
    /* 0x40 */ u16 cell;                    /* the ground cell it is over */
    /* 0x42 */ s16 owner;                   /* the rider it does not hit, -1 for none */
    /* 0x44 */ s16 way;
    /* 0x46 */ s16 turn_limit;
    /* 0x48 */ s16 life;
    /* 0x4A */ s16 side;
    /* 0x4C */ s16 thrower;                 /* who shouts when it hits */
    /* 0x4E */ s8 ended;
} Shot;

#endif
