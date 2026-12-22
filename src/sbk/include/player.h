/* player.h: a rider's record. Four of them stand in a row at riders.
 *
 * What nothing in the game is known to use stays padding, named after its
 * offset. */
#ifndef PLAYER_H
#define PLAYER_H

/* One joint of a rider's body. */
typedef struct Joint {
    u8 parent;                  /* 0x00: the joint it hangs on */
    u8 mirror;                  /* 0x01: the joint on the body's other side */
    s16 rx, ry, rz;             /* 0x02: its turn */
    s32 x, y, z;                /* 0x08: its place, seen from the parent */
} Joint; /* 0x14 */

/* What a target sees of a shot of the shot game. */
typedef struct ShotNode {
    struct ShotNode *next;      /* 0x00: the rider's next shot this frame */
    Vec3i pos;                  /* 0x04 */
    s32 radius;                 /* 0x10 */
    s8 hit;                     /* 0x14: the target sets it when it is hit */
} ShotNode; /* 0x18 */

/* The fan on a rider's back. */
typedef struct Fan {
    s16 state;                  /* 0x00 */
    Vec3i offset;               /* 0x04: from the rider */
    Vec3i blade_offset;         /* 0x10: the blades, from the fan */
    Vec3i place;                /* 0x1C */
    Xform frame;                /* 0x28 */
    Xform blades;               /* 0x48 */
    s16 angle;                  /* 0x68 */
    s16 spin;                   /* 0x6A */
    Mtx *frame_mtx;             /* 0x6C */
    Mtx *blades_mtx;            /* 0x70 */
    s16 size;                   /* 0x74: 1 to 16 */
    u8 stale;                   /* 0x76: 1 when the matrices must be made */
} Fan; /* 0x78 */

typedef struct Player {
    /* 0x000 */ u16 number;
    u8 pad002[0x2];
    /* 0x004 */ u8 by_computer;
    /* 0x005 */ u8 chosen_character;
    /* 0x006 */ u8 chosen_board;
    /* 0x007 */ u8 chosen_design;
    /* 0x008 */ u8 menu_stage;
    u8 pad009[0x3];
    /* 0x00C */ s32 money;
    /* 0x010 */ u8 character;
    /* 0x011 */ u8 board;
    /* 0x012 */ u8 board_design;
    /* 0x013 */ s8 takes_part;
    /* 0x014 */ s8 is_ghost;
    /* 0x015 */ s8 run_recording;
    /* 0x016 */ s8 run_playing;
    /* 0x017 */ s8 rider_number;
    /* 0x018 */ s16 races_won;
    /* 0x01A */ u8 item_odds;             /* of 256, that a computer rider uses his item */
    /* 0x01B */ u8 shot_odds;             /* and that he fires */
    /* 0x01C */ Vec3i pos;                /* from here on RiderSetUp clears it all */
    /* 0x028 */ Vec3i drawn_pos;          /* where the frame's pictures show him */
    /* 0x034 */ Vec3i last_pos;           /* a frame ago */
    /* 0x040 */ Vec3i speed;
    u8 pad04C[0xC];
    /* 0x058 */ s32 height_over_board;    /* 0x60000, legs straight, is off the ground */
    /* 0x05C */ s32 feet_y;               /* pos.y less 0x60000: the board's height with straight legs */
    /* 0x060 */ s32 stance_height;        /* how high over the board his legs bring him */
    /* 0x064 */ s32 corner_lift;          /* what clears the board's lowest corner */
    /* 0x068 */ s32 body_height;
    /* 0x06C */ s16 trick_pitch;
    /* 0x06E */ s16 trick_yaw;
    /* 0x070 */ s16 trick_roll;
    u8 pad072[0x2];
    /* 0x074 */ s32 rise_limit;
    u8 pad078[0x4];
    /* 0x07C */ s32 state_timer;
    /* 0x080 */ s32 state_value;          /* a second number of the state */
    /* 0x084 */ u32 pad_held;
    /* 0x088 */ s32 pad_pressed;
    /* 0x08C */ s32 pad_before;
    /* 0x090 */ s8 stick_x;
    /* 0x091 */ s8 stick_y;
    /* 0x092 */ s8 backward_frames;
    /* 0x093 */ s8 turn_round_steps;
    /* 0x094 */ Xform part_places[14];
    /* 0x254 */ s32 speed_along;
    /* 0x258 */ s32 speed_across;
    /* 0x25C */ s32 top_speed_own;
    /* 0x260 */ s32 gravity;
    /* 0x264 */ s32 air_gravity;
    /* 0x268 */ s32 steering;
    /* 0x26C */ s32 turn_circle_sharp;    /* size with the stick pulled back */
    /* 0x270 */ s32 turn_circle_wide;     /* and pushed ahead */
    /* 0x274 */ s32 friction_across;
    /* 0x278 */ s32 friction_ahead;
    /* 0x27C */ s32 friction_back;
    /* 0x280 */ s32 width;
    /* 0x284 */ s32 height;
    /* 0x288 */ s16 drawn_pitch;          /* the board's angles the body is built with */
    /* 0x28A */ s16 drawn_heading;
    /* 0x28C */ s16 drawn_roll;
    u8 pad28E[0x2];
    /* 0x290 */ Vec3i above;              /* the point over the board */
    /* 0x29C */ s32 ground_speed;
    /* 0x2A0 */ s16 air_frames;
    /* 0x2A2 */ s16 grab_kind;
    /* 0x2A4 */ s16 grab_frames;
    /* 0x2A6 */ s16 trick_kind;
    /* 0x2A8 */ s16 run_held[6];          /* runs of the stick: 1 while it is where the last step had it */
    /* 0x2B4 */ s16 run_step[6];          /* and the step waited for */
    /* 0x2C0 */ s16 trick_points;
    /* 0x2C2 */ s8 trick_count_best;
    /* 0x2C3 */ s8 trick_count;
    /* 0x2C4 */ u16 tricks_done;
    /* 0x2C6 */ u16 touches;
    /* 0x2C8 */ s32 rebound_x;            /* his speed as walls and things threw it back */
    /* 0x2CC */ s32 rebound_z;
    u8 pad2D0[0x2];
    /* 0x2D2 */ s16 hit_by;
    /* 0x2D4 */ s16 flatten_guard;        /* frames he cannot be flattened again */
    /* 0x2D6 */ s16 squash;
    /* 0x2D8 */ s16 ghost_count;
    /* 0x2DA */ s16 fan_time;
    /* 0x2DC */ u8 fan_side;              /* 1 for a rider that rides switched */
    u8 pad2DD[0x1];
    /* 0x2DE */ s16 hit_heading;          /* the way the last blow pushed him */
    /* 0x2E0 */ s32 push_x;
    /* 0x2E4 */ s32 push_z;
    /* 0x2E8 */ s16 put_back_piece;
    /* 0x2EA */ s16 pitch;
    /* 0x2EC */ s16 heading;
    /* 0x2EE */ s16 board_roll;
    /* 0x2F0 */ s16 slope_pitch;
    u8 pad2F2[0x2];
    /* 0x2F4 */ s16 slope_roll;
    /* 0x2F6 */ s16 lean_steering;
    /* 0x2F8 */ s16 turn_sharpness;       /* 0x1F the widest circle, 0x3F the sharpest */
    /* 0x2FA */ s16 body_lean;
    /* 0x2FC */ s32 flags;
    /* 0x300 */ s16 state;                /* index into rider_states and ground_routines */
    /* 0x302 */ s16 state_step;
    /* 0x304 */ s16 state_part;
    /* 0x306 */ s16 state_turn;           /* how far a trick has swung; 1 while he brakes across his way */
    /* 0x308 */ s16 grab_step;
    /* 0x30A */ s16 grab_button;
    /* 0x30C */ s16 grab_released;
    /* 0x30E */ s16 grab_spare;           /* cleared, never read */
    /* 0x310 */ s32 speed_target;
    /* 0x314 */ s32 speed_limit;
    /* 0x318 */ s32 place_gain;
    /* 0x31C */ s16 brake_side;           /* which way he leans as he brakes past the goal */
    /* 0x31E */ s16 brake_heading;
    /* 0x320 */ s16 flicker_timer;
    u8 pad322[0xE];
    /* 0x330 */ s8 surface;
    /* 0x331 */ s8 last_surface;
    /* 0x332 */ s16 slide_heading;        /* of the slide that carries him */
    /* 0x334 */ s16 slide_pitch;
    /* 0x336 */ s16 jump_wait;
    /* 0x338 */ Joint joints[14];
    /* 0x450 */ s16 part_count;
    /* 0x452 */ s16 motion;
    /* 0x454 */ s32 motion_start;         /* places in the file of animations */
    /* 0x458 */ s32 motion_at;
    /* 0x45C */ s16 motion_frames;
    /* 0x45E */ s16 motion_frames_left;
    u8 pad460[0x4];
    /* 0x464 */ s16 motion_frame_time;
    /* 0x466 */ s16 motion_frame_wait;
    /* 0x468 */ Vec3i shadow_corners[4];
    /* 0x498 */ Vtx *shadow_vertices;
    /* 0x49C */ Mtx *shadow_matrix;
    /* 0x4A0 */ Vec3i board_corners[4];   /* 0 and 1 its one edge, 2 and 3 the other */
    /* 0x4D0 */ Vec3i last_board_corners[4]; /* a frame ago */
    /* 0x500 */ u8 corners_in_snow;       /* a bit for each corner that touches it */
    u8 pad501[0x1];
    /* 0x502 */ s16 path_piece;
    /* 0x504 */ s32 piece_along;          /* how far down that piece */
    /* 0x508 */ s8 lap;
    /* 0x509 */ s8 place;
    u8 pad50A[0x2];
    /* 0x50C */ ShotNode *shots;          /* the shots he has under way in the shot game */
    /* 0x510 */ s16 shots_left;
    /* 0x512 */ s8 shot;
    /* 0x513 */ s8 shot_new;
    /* 0x514 */ s8 shot_count;
    /* 0x515 */ s8 item;
    /* 0x516 */ s8 item_new;
    /* 0x517 */ s8 hit_other;             /* 1 for a frame after his shot hit another rider */
    /* 0x518 */ u8 rider_random_place;
    /* 0x519 */ u8 start_boost_time;      /* frames in which a jump pushes him far ahead */
    /* 0x51A */ u8 attack_coming;
    u8 pad51B[0x1];
    /* 0x51C */ s32 marks_done;
    /* 0x520 */ s32 lane_offset;
    /* 0x524 */ s8 mark_reached;
    /* 0x525 */ s8 jump_full;             /* a computer rider springs with full strength */
    u8 pad526[0x1];
    /* 0x527 */ s8 mark_deed;
    /* 0x528 */ s8 computer_steering;     /* smoothed */
    /* 0x529 */ s8 plan;
    /* 0x52A */ s8 plan_order;
    /* 0x52B */ s8 plan_target;
    /* 0x52C */ s8 item_wait;             /* frames before a computer rider tries again */
    /* 0x52D */ s8 shot_wait;
    u8 pad52E[0x2];
    /* 0x530 */ Mtx *part_matrices[14];   /* one for each of part_places */
    /* 0x568 */ s32 coins;
    /* 0x56C */ s32 coins_earned;         /* in this race, spent or not */
    /* 0x570 */ s16 fans_taken;           /* in the speed game */
    /* 0x572 */ s16 fans_in_all;
    /* 0x574 */ s16 targets_hit;          /* in the shot game */
    /* 0x576 */ s16 targets_in_all;
    /* 0x578 */ s16 slab_grace;           /* frames in which a slab's ends do not push him */
    /* 0x57A */ s8 landing_wait;          /* frames before he can jump or fire again */
    /* 0x57B */ s8 big_trick_landed;
    /* 0x57C */ s16 lift_lead;            /* how far the lift puts him ahead of who takes it later */
    /* 0x57E */ s16 marker_y;
    /* 0x580 */ s8 marker_frame;
    u8 pad581[0x1];
    /* 0x582 */ s16 board_sound_volume;
    /* 0x584 */ s16 board_sound;
    u8 pad586[0x2];
    /* 0x588 */ f32 board_sound_pitch;
    /* 0x58C */ Fan fan;
    /* 0x604 */ s16 rumble_time;
    /* 0x606 */ s16 rumble_at;
    /* 0x608 */ s8 rumble_pattern;
    u8 pad609[0x1];
    /* 0x60A */ s16 demo_frame;
} Player; /* 0x60C */

extern Player riders[4];

#endif
