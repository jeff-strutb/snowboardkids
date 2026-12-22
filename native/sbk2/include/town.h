/* town.h: the town between the races: its scene's memory, the walker, the people and
 * the pairs who have a scene of their own there. */
#ifndef TOWN_H
#define TOWN_H
#include "types.h"
#include "draw.h"
#include "actor.h"
#include "files.h"


/* The town's own memory, which the people and the pairs use too. */
typedef struct Town {
    /* 0x000 */ View camera;
    /* 0x1D8 */ View front;                 /* for what is drawn over it */
    /* 0x3B0 */ Xform figure;               /* where the walker stands and how he is turned */
    /* 0x3D0 */ Vec3i figure_at;
    /* 0x3DC */ const SpriteSheet *letters;        /* the sheet of the signs over the doors */
    /* 0x3E0 */ const SpriteSheet *window;         /* the letters of the talk's window */
    /* 0x3E4 */ const TownPaths *paths;        /* the ways the people walk */
    /* 0x3E8 */ s16 cleared_half;            /* set to 0, not read */
    /* 0x3EC */ s32 x;                      /* the walker's place, that people turn to */
    /* 0x3F0 */ s32 z;
    /* 0x3F4 */ s16 turn;                   /* the way round the town, seen from its middle */
    /* 0x3F8 */ s32 radius;                 /* and how far from it */
    /* 0x3FC */ u16 face;
    /* 0x3FE */ s16 body_radius;
    /* 0x400 */ u8 motion;
    /* 0x401 */ u8 motion_done;
    /* 0x402 */ u8 timer;
    /* 0x403 */ u8 look;                    /* the walker's face */
    /* 0x404 */ u8 turning;                 /* he turns about on the spot */
    /* 0x408 */ s32 person_x[2];            /* the people who stand in the way */
    /* 0x410 */ s32 person_z[2];
    /* 0x418 */ s16 person_radius[2];
    /* 0x41C */ s32 person_count;           /* 0 none, 1 a person, 2 a pair */
    /* 0x420 */ u8 person;                  /* who it is */
    /* 0x421 */ u8 heedless;                /* they do not stop for the walker */
    /* 0x422 */ u8 person_gone;             /* they left: the talk is not to begin */
    /* 0x424 */ u8 at_door;
    /* 0x425 */ u8 door;
    /* 0x426 */ u8 speed;
    /* 0x427 */ u8 leaving;                 /* the door and 1, 0xFF for out at one of the two ends */
    /* 0x428 */ u8 cleared_byte;             /* set to 0, not read */
    /* 0x429 */ u8 wait;                    /* everything stands still while it is not 0 */
    /* 0x42A */ u8 talk;                    /* the step of a talk: the walker's side high, the other side low */
    /* 0x42B */ u8 talks_to;                /* which of a pair speaks first */
    /* 0x42C */ u8 duo;                     /* the pair that is there, counted from 1 */
    /* 0x42D */ u8 person_act;              /* what the person does, which chooses the words */
    /* 0x42E */ u8 mark_ends;               /* the mark over a person is to go */
} Town; /* 0x430 */

/* A house's door: which one, and its name for the screen. */
typedef struct TownDoor {
    /* 0x00 */ u8 which;
    /* 0x01 */ u8 unk01;                    /* set to 0, not read */
    /* 0x04 */ s16 x;                       /* a line in the small letters */
    /* 0x06 */ s16 y;
    /* 0x08 */ s16 color;
    /* 0x0C */ char *name;
} TownDoor; /* 0x10 */

/* Between which turns round the town a door is reached. On the cartridge. */
typedef struct DoorRange { s16 end, start; } DoorRange;

/* The walker's task. */
typedef struct TownWalk {
    /* 0x00 */ Xform body;                  /* his own turn */
    /* 0x20 */ Xform orbit;                 /* his place, and the turn about the town */
    /* 0x40 */ const u16 *moves;            /* the movements to come, in a talk */
    /* 0x44 */ s16 face;
    /* 0x46 */ s16 want;                    /* where he turns to */
    /* 0x48 */ s16 turn;                    /* the way round the town */
    /* 0x4C */ s32 radius;                  /* how far from its middle */
    /* 0x50 */ s16 unk50;                   /* set to 0, not read */
    /* 0x54 */ s32 way;                     /* to the door */
    /* 0x5A */ s8 push_x;                   /* how fast he walks along each axis of the stick */
    /* 0x5B */ s8 push_z;
    /* 0x5D */ u8 turns_back;               /* he turns by falling numbers */
    s16 turn_step;                          /* in a talk: how far he turns in this step */
} TownWalk;

/* Where a person walks and how: the part the walking works on by itself. */
typedef struct Walker {
    /* 0x00 */ Xform at;
    /* 0x20 */ s32 speed;
    /* 0x24 */ const s16 *path;
    /* 0x28 */ s16 angle;                   /* the way the model looks */
    /* 0x2A */ s16 heading;                 /* the way it goes; how one of a pair looks in its scene */
    /* 0x2C */ s16 talk_angle;
    /* 0x2E */ s16 talk_target;             /* the way to the walker; on turning back, the step of it */
    /* 0x30 */ s16 start_angle;
    s16 turned;                             /* how far one of a pair turned in this step */
    /* 0x32 */ u8 turns_down;               /* turning goes to the lower angles */
    /* 0x33 */ u8 moved_through;            /* a movement has come to its end */
    /* 0x34 */ u8 forward;
    /* 0x35 */ u8 count;
    /* 0x36 */ u8 next;                     /* the point it goes to */
} Walker; /* 0x38 */

/* A person of the town, alone or one of a pair. */
typedef struct Townsperson {
    /* 0x00 */ Actor *model;
    /* 0x04 */ Walker walk;
    /* 0x3C */ void (*resume)(struct Townsperson *person);   /* what to go on with after a talk */
    /* 0x40 */ Vec3i mark_place;            /* where a mark over it stands */
    /* 0x4C */ const u16 *movements;        /* those of what is being said, 0xFFFF at the end */
    /* 0x50 */ s16 movement;
    /* 0x52 */ s16 shown;                   /* the movement the model has been given */
    /* 0x54 */ s16 before_stop;
    /* 0x56 */ s16 before_talk;             /* what it did when the talk began */
    /* 0x58 */ s16 usual;
    /* 0x5A */ s16 timer;
    /* 0x5C */ u8 who;
    /* 0x5D */ u8 act;
    /* 0x5E */ u8 state;
    /* 0x5F */ u8 state_before_talk;        /* a person's */
    /* 0x5F */ s8 kept_face;                /* the face one of a pair had before the talk */
    /* 0x60 */ u8 unk60;
    /* 0x61 */ u8 last_state;
    /* 0x62 */ s8 rounds;                   /* how often the movement has come to its end */
    u8 leaves;                              /* a person's: in this step it comes to the path's end */
    s16 step_turn;                          /* where it was turned to before this step, */
    Vec3i step_from;                        /* and where it stood (TownPersonShowPart) */
} Townsperson; /* 0x64 */

/* Two riders who have a scene of their own in the town. */
typedef struct Duo {
    /* 0x00 */ Townsperson riders[2];
    /* 0xC8 */ void (*resume)(struct Duo *duo); /* the scene to go on with after the talk */
    /* 0xCC */ u16 timers[2];
    Vec3i moves[2];                         /* how far each goes in this step, on the circles */
    /* 0xD0 */ u8 states[2];
    /* 0xD2 */ u8 step;
    /* 0xD3 */ u8 phase;
    /* 0xD4 */ u8 scene;
    /* 0xD5 */ u8 count;
} Duo;

#endif
