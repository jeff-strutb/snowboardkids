/* player.h: a rider's record. Four of them stand in a row at riders.
 *
 * What nothing in the game is known to use stays padding, named after the offset
 * it had on the console. The cartridge holds whole records (the demos' riders), so the
 * record keeps its length and its fields their places: a new one takes padding.
 *
 * Units, at 30 ticks a second and at 60 alike. Speeds, gains of speed and turns are the
 * console's, for a 30th of a second, and are put on with TickStep. What is said to count
 * ticks is set and compared with TICKS(n). RiderStep takes the speed anew in every tick
 * from the way from last_pos to pos, times tick_hz / 30. So what is added to pos outside
 * RiderMove comes back as speed: right for a push out of a wall or off another rider; a
 * thing that adds to pos frame after frame to speed a rider up adds TickGainOfPlace of
 * it; and what puts him somewhere else at once moves last_pos too. */
#ifndef PLAYER_H
#define PLAYER_H

/* One joint of a rider's body. */
typedef struct Joint {
    u8 parent;                  /* the joint it hangs on */
    u8 mirror;                  /* the joint on the body's other side */
    s16 rx, ry, rz;             /* its turn */
    s32 x, y, z;                /* its place, seen from the parent */
} Joint;

/* What a target sees of a shot of the shot game. */
typedef struct ShotNode {
    struct ShotNode *next;      /* the rider's next shot this frame */
    Vec3i pos;
    s32 radius;
    s8 hit;                     /* the target sets it when it is hit */
} ShotNode;

/* The fan on a rider's back. */
typedef struct Fan {
    s16 state;
    Vec3i offset;               /* from the rider */
    Vec3i blade_offset;         /* the blades, from the fan */
    Vec3i place;
    Xform frame;
    Xform blades;
    s16 angle;
    s16 spin;
    Mtx *frame_mtx;
    Mtx *blades_mtx;
    s16 size;                   /* 1 to 16 */
    u8 stale;                   /* 1 when the matrices must be made */
} Fan;

typedef struct Player {
    u16 number;
    u8 pad002[0x2];
    u8 by_computer;
    u8 chosen_character;
    u8 chosen_board;
    u8 chosen_design;
    u8 menu_stage;
    u8 pad009[0x3];
    s32 money;
    u8 character;
    u8 board;
    u8 board_design;
    s8 takes_part;
    s8 is_ghost;
    s8 run_recording;
    s8 run_playing;
    s8 rider_number;
    s16 races_won;
    u8 item_odds;             /* of 256, that a computer rider uses his item */
    u8 shot_odds;             /* and that he fires */
    Vec3i pos;                /* from here on RiderSetUp clears it all */
    Vec3i drawn_pos;          /* where the frame's pictures show him */
    Vec3i last_pos;           /* a tick ago; speed is taken from it */
    Vec3i speed;              /* a 30th of a second's way */
    u8 pad04C[0xC];
    s32 height_over_board;    /* 0x60000, legs straight, is off the ground */
    s32 feet_y;               /* pos.y less 0x60000: the board's height with straight legs */
    s32 stance_height;        /* how high over the board his legs bring him */
    s32 corner_lift;          /* what clears the board's lowest corner */
    s32 body_height;
    s16 trick_pitch;
    s16 trick_yaw;
    s16 trick_roll;
    u8 pad072[0x2];
    s32 rise_limit;           /* the most speed.y may be when it is taken from the place */
    u8 pad078[0x4];
    s32 state_timer;          /* the state's own: ticks, a trick's angle, a jump's strength */
    s32 state_value;          /* a second number of the state */
    u32 pad_held;
    s32 pad_pressed;
    s32 pad_before;
    s8 stick_x;
    s8 stick_y;
    s8 backward_frames;       /* ticks */
    s8 turn_round_steps;      /* ticks left of the six frames of turning the board round */
    Xform part_places[14];
    s32 speed_along;          /* these as speed */
    s32 speed_across;
    s32 top_speed_own;
    s32 gravity;              /* speed lost in a 30th of a second; so are the frictions */
    s32 air_gravity;
    s32 steering;
    s32 turn_circle_sharp;    /* size with the stick pulled back */
    s32 turn_circle_wide;     /* and pushed ahead */
    s32 friction_across;
    s32 friction_ahead;
    s32 friction_back;
    s32 width;
    s32 height;
    s16 drawn_pitch;          /* the board's angles the body is built with */
    s16 drawn_heading;
    s16 drawn_roll;
    u8 pad28E[0x2];
    Vec3i above;              /* the point over the board */
    s32 ground_speed;         /* as speed: how far he came over the ground */
    s16 air_frames;           /* ticks in the air until he grabs */
    s16 grab_kind;
    s16 grab_frames;          /* ticks he held the grab */
    s16 trick_kind;
    s16 run_held[6];          /* runs of the stick: 1 while it is where the last step had it */
    s16 run_step[6];          /* and the step waited for */
    s16 trick_points;
    s8 trick_count_best;
    s8 trick_count;
    u16 tricks_done;
    u16 touches;
    s32 rebound_x;            /* his speed as walls and things threw it back */
    s32 rebound_z;
    u8 pad2D0[0x2];
    s16 hit_by;
    s16 flatten_guard;        /* ticks he cannot be flattened again */
    s16 squash;
    s16 ghost_count;
    s16 fan_time;             /* ticks */
    u8 fan_side;              /* 1 for a rider that rides switched */
    u8 pad2DD[0x1];
    s16 hit_heading;          /* the way the last blow pushed him */
    s32 push_x;
    s32 push_z;
    s16 put_back_piece;
    s16 pitch;
    s16 heading;
    s16 board_roll;
    s16 slope_pitch;
    u8 pad2F2[0x2];
    s16 slope_roll;
    s16 lean_steering;
    s16 turn_sharpness;       /* 0x1F the widest circle, 0x3F the sharpest */
    s16 body_lean;
    s32 flags;
    s16 state;                /* index into rider_states and ground_routines */
    s16 state_step;
    s16 state_part;           /* a step, or ticks where a trick or a bend counts them */
    s16 state_turn;           /* how far a trick has swung; 1 while he brakes across his way */
    s16 grab_step;
    s16 grab_button;
    s16 grab_released;
    s16 grab_spare;           /* cleared, never read */
    s32 speed_target;
    s32 speed_limit;
    s32 place_gain;           /* of speed */
    s16 brake_side;           /* which way he leans as he brakes past the goal */
    s16 brake_heading;
    s16 flicker_timer;        /* ticks */
    u8 pad322[0xE];
    s8 surface;
    s8 last_surface;          /* one of the console's frames ago */
    s16 slide_heading;        /* of the slide that carries him */
    s16 slide_pitch;
    s16 jump_wait;            /* ticks the jump was held low, to TICKS(90) */
    Joint joints[14];
    s16 part_count;
    s16 motion;
    s32 motion_start;         /* places in the file of animations */
    s32 motion_at;
    s16 motion_frames;
    s16 motion_frames_left;
    u8 pad460[0x4];
    s16 motion_frame_time;
    s16 motion_frame_wait;
    Vec3i shadow_corners[4];
    Vtx *shadow_vertices;
    Mtx *shadow_matrix;
    Vec3i board_corners[4];   /* 0 and 1 its one edge, 2 and 3 the other */
    Vec3i last_board_corners[4]; /* a tick ago */
    u8 corners_in_snow;       /* a bit for each corner that touches it */
    u8 pad501[0x1];
    s16 path_piece;
    s32 piece_along;          /* how far down that piece */
    s8 lap;
    s8 place;
    u8 pad50A[0x2];
    ShotNode *shots;          /* the shots he has under way in the shot game */
    s16 shots_left;
    s8 shot;
    s8 shot_new;
    s8 shot_count;
    s8 item;
    s8 item_new;
    s8 hit_other;             /* 1 for a tick after his shot hit another rider */
    u8 rider_random_place;
    u8 start_boost_time;      /* ticks in which a jump pushes him far ahead */
    u8 attack_coming;
    u8 pad51B[0x1];
    s32 marks_done;
    s32 lane_offset;
    s8 mark_reached;
    s8 jump_full;             /* a computer rider springs with full strength */
    u8 pad526[0x1];
    s8 mark_deed;
    s8 computer_steering;     /* smoothed, by 2 a frame at most */
    s8 plan;
    s8 plan_order;
    s8 plan_target;
    s8 item_wait;             /* frames before a computer rider tries again */
    s8 shot_wait;
    u8 pad52E[0x2];
    Mtx *part_matrices[14];   /* one for each of part_places */
    s32 coins;
    s32 coins_earned;         /* in this race, spent or not */
    s16 fans_taken;           /* in the speed game */
    s16 fans_in_all;
    s16 targets_hit;          /* in the shot game */
    s16 targets_in_all;
    s16 slab_grace;           /* ticks in which a slab's ends do not push him */
    s8 landing_wait;          /* ticks before he can jump or fire again */
    s8 big_trick_landed;
    s16 lift_lead;            /* how far the lift puts him ahead of who takes it later */
    s16 marker_y;
    s8 marker_frame;
    s8 touch_ticks;           /* ticks he touched the ground while the first frame of it does not count */
    s16 board_sound_volume;
    s16 board_sound;
    s8 fell;                  /* at 60: 1 he flew until now, 2 he sinks into the snow after it, else 0 */
    u8 pad587[0x1];
    f32 board_sound_pitch;
    Fan fan;
    s16 rumble_time;          /* the console's frames, both: RiderRumbleStep runs in whole ticks */
    s16 rumble_at;
    s8 rumble_pattern;
    s8 springing;             /* the state he springs into, for the second half of the spring; else 0 */
    s16 demo_frame;           /* a demo plays at 30 ticks */
} Player;

extern Player riders[4];

/* How far a rider's legs lift him out of the snow in one of the console's frames at most:
 * a little more than gravity pulls him down. */
#define LEGS_LIFT(p) ((p)->gravity + 0xC00)

/* What a tick adds to a rider's place where the console adds d in each frame, and so
 * speeds him up by d each time: a quarter, for the gain of speed is d / 2 a tick. */
static inline s32 TickGainOfPlace(s32 d) {
    return tick_hz == 30 ? d : TickStep(d >> 1);
}

#endif
