/* player.h: a rider's whole record: his files, his body as it is drawn, his ride, his
 * race. The race keeps them in a row (Race.riders).
 *
 * Offsets are the console's. From place on the order is the console's too: the
 * snapshots of the intro (RiderSnapshots, race.h) are put over that part of the record. */
#ifndef PLAYER_H
#define PLAYER_H
#include "types.h"
#include "gbi.h"
#include "draw.h"
#include "files_records.h"

enum { BODY_PARTS = 17, BODY_BOARD = 16, BODY_HEAD = 8, SHADOW_POINTS = 9, BOSS_BALLS = 6 };

/* How one bone moves (rider/bone_motion.c). An actor's joints and a rider's bones are the
 * same record under two names. */
typedef struct BoneStep {
    Xform from;                 /* as it was when the key began */
    Xform now;
    u16 left;                   /* steps of the key still to come */
    u16 angle_left;             /* of its turn */
    u16 key;                    /* which of keys it goes to */
    u8 half;                    /* what the first tick of this step has done (bone_motion.c) */
    Vec3i rest;                 /* what is still to come of this step's way */
    const MotionKey *keys;      /* the bone's keys in the motion it was last moved by, */
    const Vec3s *places;        /* and the places of that file */
} BoneStep;
typedef BoneStep BoneMotion;

/* A rider as what shots can hit; they hang in a list, Race.targets. */
typedef struct HitTarget {
    struct HitTarget *next;
    const Vec3i *at;
    Vec3i offset;
    s32 radius;
    u8 rider;
} HitTarget;

/* the tints of a rider's light and shadow, by the ground he is on (rider_shades) */
typedef struct RiderShade {
    u8 light[3];
    u8 pad03;
    u8 dark[3];
    u8 pad07;
} RiderShade;

/* one step of a pad as a demo has it; its file is a row of them */
typedef struct RecordedInput {
    s8 stick_x;
    s8 stick_y;
    s16 buttons;
} RecordedInput;

/* What a computer rider does in a cell of the ground: which side he leaves it by, where
 * across its ends he aims, and what he does there. A course's file has a row for each
 * rider, one way for each cell (rider/computer_aim.c). */
typedef struct CourseWay {
    s8 way;
    s8 start_lane;
    s8 end_lane;
    s8 deed;
} CourseWay;

typedef struct CourseWays {
    const CourseWay *riders[4];         /* by rider number */
} CourseWays;

/* Player.boss: what he is */
enum { KIND_RIDER = 0, KIND_BOSS_7 = 1, KIND_BOSS_3 = 2, KIND_BOSS_11 = 3 };
/* Player.input_kind: where his input comes from */
enum { INPUT_PLAYER = 0, INPUT_REPLAY = 1, INPUT_RECORD = 2 };
/* Player.goods_new */
enum { GOODS_NEW_SHOT = 1, GOODS_NEW_ITEM = 2 };

typedef struct Player {
    /* 0x000 */ const MotionFile *motions;             /* his files: how he moves, */
    /* 0x004 */ const void *body_shapes;               /* his models and their pictures, */
    /* 0x008 */ const void *body_pictures;
    /* 0x00C */ const void *board_shapes;              /* his board's, with its paint */
    /* 0x010 */ const void *board_pictures;
    /* 0x014 */ const void *board_paint;
    /* 0x018 */ const SpriteSheet *effect_pictures;    /* what all riders' effects are drawn from */
    /* 0x01C */ const CourseWays *course_ways;         /* the ways of this course for computer riders, or NULL */
    /* 0x020 */ const void *face_shapes;               /* his heads with other faces, NULL for riders without */
    /* 0x024 */ const void *face_pictures;
    /* 0x028 */ const CourseWay *ways;                 /* his own of course_ways, one for each cell of the ground, or NULL */
    /* 0x02C */ const RecordedInput *replay_input;     /* what he does in a demo */
    /* 0x030 */ Vtx *shadow_corners;                   /* the shadow as it is drawn in this tick */
    /* 0x034 */ Mtx *shadow_matrix;
    /* 0x038 */ Model parts[BODY_PARTS];               /* his body as it is drawn; the board is BODY_BOARD */
    /* 0x434 */ Vec3i place;                           /* where he stands */
    /* 0x440 */ Vec3i last_place;                      /* and stood before he moved */
    /* 0x44C */ Vec3i speed;                           /* the way of one whole step */
    /* 0x458 */ Vec3i ground_normal;
    /* 0x464 */ Vec3i step_speed;                      /* what the steps of a state work with: a speed, */
    /* 0x470 */ Vec3i step_place;                      /* a place, */
    /* 0x47C */ Vec3i step_offset;                     /* and a way from it */
    /* 0x488 */ BoneMotion bones[BODY_PARTS];          /* how each part is turned against the one it hangs on */
    /* 0x950 */ Xform whole;                           /* all his turns and his place in one */
    /* 0x970 */ Xform heading;                         /* the way he looks; its t is the place he is drawn at */
    /* 0x990 */ Xform slope;                           /* how the ground tips him; its t.x is the body's sway over the board */
    /* 0x9B0 */ Xform lean;                            /* to the sides */
    /* 0x9D0 */ Xform flip;                            /* and head over heels */
    /* 0x9F0 */ Xform stance;                          /* slope and heading in one */
    /* 0xA10 */ Vec3i shadow[SHADOW_POINTS];           /* the first is the one under him */
    /* 0xA7C */ Vec3i aim;                             /* where a computer rider steers to; y is not used */
    /* 0xA88 */ s32 padA88;                                     /* never used */
    /* 0xA8C */ s16 pose;                              /* the motion he plays */
    /* 0xA8E */ u16 pitch_angle;
    /* 0xA90 */ u16 board_tilt;
    /* 0xA92 */ s16 roll;
    /* 0xA94 */ u16 turn;
    /* 0xA96 */ s16 flip_angle;
    /* 0xA98 */ u16 spin_angle;
    /* 0xA9A */ s16 spare_angle;                       /* set to 0 when a spin begins, never read */
    /* 0xA9C */ s16 turret_pitch;                      /* the turret boss: how far his upper part looks up */
    /* 0xA9E */ u16 turret_turn;                       /* and round; the two form boss's head */
    /* 0xAA0 */ s32 stat_speed;                        /* what his own numbers and his board give him (RiderSetStats): the top speed, */
    /* 0xAA4 */ s32 top_speed_goal;                    /* what the top speed goes to in this step */
    /* 0xAA8 */ s32 top_speed;
    /* 0xAAC */ s32 place_gain;                        /* what his place in the race adds */
    /* 0xAB0 */ s32 friction_across;
    /* 0xAB4 */ s32 gravity_own;
    /* 0xAB8 */ s32 gravity;
    /* 0xABC */ s32 jump_strength;
    /* 0xAC0 */ u8 stat_steer;                         /* how sharply he turns, in 125ths */
    /* 0xAC1 */ u8 stat_grip;                          /* how wide his circles are */
    /* 0xAC2 */ s16 hit_kind;                          /* the blow asked for in this step (hit_requests.c), 0 for none */
    /* 0xAC4 */ u16 asked_way;                         /* and which way it goes */
    /* 0xAC8 */ Vec3i asked_push;                      /* and how hard */
    /* 0xAD4 */ Vec3i body_middle;                     /* his body as a ball that touches others, from his place */
    /* 0xAE0 */ s32 ball_radius;
    /* 0xAE4 */ Vec3i ball_middles[BOSS_BALLS];        /* a boss is several: ball_count of these */
    /* 0xB2C */ s32 ball_radii[BOSS_BALLS];
    /* 0xB44 */ Vec3i lift_place;                      /* where the one who carries him up holds him */
    /* 0xB50 */ HitTarget target;                      /* what shots and things look for */
    /* 0xB6C */ s32 coins;
    /* 0xB70 */ s32 points;
    /* 0xB74 */ u16 lift_pitch;
    /* 0xB76 */ s16 weapon_wait;
    /* 0xB78 */ s16 item_wait;
    /* 0xB7A */ s8 stick_across;
    /* 0xB7B */ s8 stick_along;
    /* 0xB7C */ s16 buttons_held;
    /* 0xB7E */ u16 buttons_pressed;
    /* 0xB80 */ s8 stick_across_last;
    /* 0xB81 */ s8 stick_along_last;
    /* 0xB82 */ u16 buttons_last;
    /* 0xB84 */ s32 rider_flags;
    /* 0xB88 */ s32 hurt_flags;
    /* 0xB8C */ s32 state_wait;
    /* 0xB90 */ s32 boss_time;                         /* steps since a boss's motion began again: his feet are heard at 4, and some at 12 */
    /* 0xB94 */ u16 ground_cell;
    /* 0xB96 */ s16 cell_along;                        /* how far along his cell he is */
    /* 0xB98 */ s16 course_left;                       /* the number of his cell: how many are left to the goal */
    /* 0xB9A */ s16 helper_time;
    /* 0xB9C */ u16 arrival;                           /* Race.places_left when he came to the goal between two laps, so the first has the highest; 0 before that and from the lift's end on */
    /* 0xB9E */ u16 squash_height;
    /* 0xBA0 */ u16 stretch_width;                     /* a rider pulled out of shape: 0x2000 for 1 */
    /* 0xBA2 */ u16 stretch_height;
    /* 0xBA4 */ u16 unseen_time;                       /* steps he cannot be hit or seen */
    /* 0xBA6 */ u16 long_helper_time;
    /* 0xBA8 */ u16 replay_frame;
    /* 0xBAA */ u16 jump_points;
    /* 0xBAC */ u16 jump_coins;
    /* 0xBAE */ s16 jump_spins;
    /* 0xBB0 */ u16 slab_pitch;
    /* 0xBB2 */ u16 slab_turn;
    /* 0xBB4 */ s8 ball_count;
    /* 0xBB5 */ s8 jump_spin_count;
    /* 0xBB6 */ u8 jump_grabs;
    /* 0xBB7 */ u8 limb_count;
    /* 0xBB8 */ u8 rider_number;
    /* 0xBB9 */ u8 body_kind;
    /* 0xBBA */ u8 body_dress;
    /* 0xBBB */ u8 board;
    /* 0xBBC */ u8 board_colour;
    /* 0xBBD */ u8 rider_state;
    /* 0xBBE */ u8 rider_state_kind;
    /* 0xBBF */ u8 rider_state_step;
    /* 0xBC0 */ u8 rider_state_part;
    /* 0xBC1 */ u8 shadow_is_new;
    /* 0xBC2 */ u8 turn_round_wait;
    /* 0xBC3 */ s8 camera_reset;
    /* 0xBC4 */ u8 rank;                               /* his place, from 0 */
    /* 0xBC5 */ u8 lap;                                /* from 0 */
    /* 0xBC6 */ u8 goal_place;                         /* 0x7F for the first in the goal, one less for each after him; 0 before */
    /* 0xBC7 */ u8 by_computer;                        /* he is not one of the people */
    /* 0xBC8 */ u8 wall_room_steps;
    /* 0xBC9 */ u8 ground_kind;
    /* 0xBCA */ s8 in_tunnel;                          /* the high half of his ground's kind byte; not 0 where sounds echo, as under a roof */
    /* 0xBCB */ u8 ground_1_steps;                     /* steps in a row on ground of kind 1; at 3 he falls */
    /* 0xBCC */ u8 ground_tint;
    /* 0xBCD */ s8 next_spin;
    /* 0xBCE */ u8 shell_touched;
    /* 0xBCF */ u8 ghost_count;
    /* 0xBD0 */ u8 back_helper;
    /* 0xBD1 */ u8 long_helper;
    /* 0xBD2 */ u8 weapon;
    /* 0xBD3 */ u8 weapon_shots;
    /* 0xBD4 */ u8 item;
    /* 0xBD5 */ u8 grab_step;
    /* 0xBD6 */ u8 grab_motion;
    /* 0xBD7 */ u8 grab_next;
    /* 0xBD8 */ u8 goods_new;                          /* GOODS_ above: just got, for the display */
    /* 0xBD9 */ u8 boss;                               /* KIND_ above */
    /* 0xBDA */ u8 is_computer;                        /* the computer steers him */
    /* 0xBDB */ u8 boss_health;                        /* the hits a boss still stands */
    /* 0xBDC */ u8 computer_trick;
    /* 0xBDD */ u8 use_odds_row;
    /* 0xBDE */ u8 warnings;
    /* 0xBDF */ s8 rumble_pattern;
    /* 0xBE0 */ s8 rumble_running;
    /* 0xBE1 */ s8 rumble_length;
    /* 0xBE2 */ s8 rumble_frame;
    /* 0xBE3 */ u8 input_kind;                         /* INPUT_ above */
    /* 0xBE4 */ u8 replay_number;
    /* 0xBE5 */ u8 item_decided;
    /* 0xBE6 */ u8 face;                               /* which of his faces he makes, 0 for the plain one */
    /* 0xBE7 */ u8 face_time;                          /* steps it is still kept */
    u8 sinks;                                          /* on a parachute: he comes down, and is pulled down less (hurt_states.c) */
    u8 step_in_air;                                    /* he was AIRBORNE when the step before this one began (RiderSpeedFind, riders_run.c) */
    Vec3i first_way;                                   /* how far he came in the first tick of a step */
} Player;

#endif
