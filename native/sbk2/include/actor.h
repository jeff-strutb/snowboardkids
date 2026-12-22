/* actor.h: the actors, every figure and thing that is shown outside a race: in a menu,
 * the town or a cutscene. src/rider/actor.c makes, plays and draws them. */
#ifndef ACTOR_H
#define ACTOR_H
#include "types.h"
#include "gbi.h"
#include "draw.h"
#include "files.h"

struct BoneStep;                /* one part's movement (rider/bone_motion.c) */

enum { PART_HEAD = 8, PART_BOARD = 16, PART_HELD = 17, PART_MAX = 32 };
enum { ACTOR_LOCKED = 1, ACTOR_FORCED = 2 };                /* Actor.flags */
enum { FACE_DISPLAY = 0, FACE_TEXTURE = 1, FACE_LISTS = 2 };

/* The faces an actor can put on. On the cartridge. */
typedef struct FaceSet {
    /* 0x00 */ RawFile display;
    /* 0x08 */ RawFile texture;             /* packed: its size has only half a word */
    /* 0x10 */ u16 texture_size;
    /* 0x12 */ u8 unk12;
    /* 0x13 */ s8 count;
    /* 0x14 */ ModelLists *lists;
} FaceSet; /* 0x18 */

/* What an actor is made of. On the cartridge. */
typedef struct ActorKind {
    /* 0x00 */ char name[8];
    /* 0x08 */ RawFile display;             /* none: it takes a rider's model */
    /* 0x10 */ PackedFile texture;
    /* 0x1C */ ModelLists *lists;
    /* 0x20 */ s8 part_count;
    /* 0x21 */ s8 rider;                    /* whose model it takes when it has none of its own, or -1 */
    /* 0x22 */ s16 motion_count;
    /* 0x24 */ PackedFile motion;
    /* 0x30 */ s8 motion_set;               /* the riders' motions it plays, or -1 */
    /* 0x31 */ u8 shadow_size;
    /* 0x34 */ PackedFile extra;
    /* 0x40 */ void (*update)(void *task);  /* the routine of its own task, or NULL */
    /* 0x44 */ FaceSet *face_sets;
    /* 0x48 */ s8 face_set_count;
    /* 0x49 */ s8 fades;                    /* 1: drawn see-through */
} ActorKind; /* 0x4C */

/* What an actor may hold. On the cartridge. */
typedef struct HeldKind {
    /* 0x00 */ RawFile display;
    /* 0x08 */ PackedFile texture;
    /* 0x14 */ ModelLists *lists;
} HeldKind; /* 0x18 */

typedef struct Actor {
    /* 0x000 */ Model *parts;               /* PART_MAX of them */
    /* 0x004 */ struct BoneStep *joints;    /* where the last key left each part and where it is now */
    /* 0x008 */ const MotionFile *motions;
    /* 0x00C */ s16 kind;
    /* 0x00E */ s16 part_count;
    /* 0x010 */ View *view;
    /* 0x014 */ s16 last_motion;
    /* 0x016 */ s16 motion;
    /* 0x018 */ Xform at;
    /* 0x038 */ s16 next_motion;            /* what follows the motion once, -1 none */
    /* 0x03A */ s16 way_motion;             /* what leads from the last motion into it, -1 none */
    /* 0x03C */ s8 ended;                   /* its own task is to end */
    /* 0x03D */ s8 signal;                  /* what its own task is told to do */
    /* 0x03E */ s8 times;                   /* how often the motion is still played, -1 for ever */
    /* 0x03F */ s8 shown;
    /* 0x044 */ s32 lift;                   /* how much higher the parts of one without motions stand */
    /* 0x04C */ s16 held;                   /* what it holds, -1 nothing */
    /* 0x04E */ s8 held_shown;
    /* 0x04F */ s8 shadow_size;
    /* 0x088 */ s8 visible;
    /* 0x089 */ u8 flags;                   /* ACTOR_ above */
    /* 0x08A */ s16 last_frames;            /* steps the last whole motion took */
    /* 0x08C */ s16 frames;
    /* 0x08E */ s16 last_of_chain;
    /* 0x090 */ s32 parts_done;             /* a bit for each part whose motion is over */
    /* 0x094 */ s8 face;                    /* -1: the head's own */
    /* 0x095 */ s8 rounds;                  /* how often the motion has come to its end */
    /* 0x096 */ u8 alpha;
    /* 0x097 */ s8 no_shadow;
    /* 0x098 */ Model *face_part;
    /* 0x09C */ const FaceSet *face_set;
    /* 0x0A0 */ const ModelLists *face_lists;
    /* 0x0A4 */ WorldSprite sprite;         /* the pictures actor_sprites.c shows on it */
    /* 0x0F0 */ Xform tilt;                 /* a turn and a move of its own, before at */
    /* 0x110 */ s32 parts_shown;            /* a bit for each part */
    /* 0x114 */ const SpriteSheet *flash_sheet; /* the light of a flash, for its own task */
    /* 0x118 */ const void *flash_corners;
    /* 0x11C */ const void *extra;          /* one more file its own task uses */
    /* 0x120 */ const SpriteSheet *shadow_pictures;
    /* 0x124 */ Billboard shadow;           /* the flat one */
    /* 0x158 */ s32 shadow_y;
    /* 0x15C */ s8 flat_shadow;             /* on level ground at shadow_y, else what the round one falls on */
} Actor; /* 0x160 */

/* How an actor is moved about (src/menu/actor_motion.c). */
typedef struct ActorMover {
    /* 0x00 */ s8 state;
    /* 0x01 */ s8 phase;
    /* 0x02 */ s8 turn_step;                /* show the turning motion while turning */
    /* 0x03 */ s8 ease;                     /* how slowly the speed follows the wished one */
    /* 0x04 */ Xform shape;                 /* what the actor is drawn with */
    /* 0x24 */ Vec3i at;
    /* 0x30 */ Vec3i goal;
    /* 0x3C */ Vec3i speed;
    /* 0x48 */ Vec3i wished_speed;
    /* 0x54 */ Vec3i scale;
    /* 0x60 */ Vec3i scale_goal;
    /* 0x6C */ Vec3i scale_step;
    /* 0x78 */ s16 turn;
    /* 0x7A */ s16 turn_goal;
    /* 0x7C */ s16 spin;                    /* how far it turns in a step */
    /* 0x7E */ s16 wished_spin;
    /* 0x80 */ s16 pitch;
    /* 0x82 */ s16 roll;
    /* 0x84 */ s16 frames;                  /* steps left */
    /* 0x86 */ s16 all_frames;
    /* 0x88 */ s16 last_turn;               /* the way it looks when it has arrived */
    /* 0x8A */ s16 last_spin;
    /* 0x8C */ s16 last_frames;             /* how many steps the last turn takes */
    /* 0x8E */ s16 lean;                    /* of a slide */
    /* 0x90 */ s16 pose;
    /* 0x92 */ s16 circle_mode;
    /* 0x94 */ s32 circle_step;
    /* 0x98 */ s32 radius;
    /* 0x9C */ s32 angle;
    /* 0xA0 */ s32 pull;                    /* added to the climb each step */
    /* 0xA4 */ s8 slowing;                  /* how it slows down when it arrives */
} ActorMover; /* 0xA8 */

#endif
