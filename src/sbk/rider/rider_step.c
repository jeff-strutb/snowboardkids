/* One frame of every rider: where it moved, how fast it may go, what it is
 * doing, and the sound of its board. */
#include "sbk.h"

#define SURFACE_SLIDE 0xB
#define SURFACE_BELT 0x11         /* the eight belts, 0x200 apart in direction */
#define SURFACE_BELT_END 0x19
#define FALL_LIMIT 0x400000

typedef struct Course {
    s16 end_segment;                /* the piece the goal lies on */
    u8 pad02[0x3E];
    s32 goal_x;
    s32 goal_z;
} Course; /* 0x48 */

typedef struct ScreenView {
    u8 pad00[8];
    s16 fade;
    u8 pad0A[0xA6];
} ScreenView; /* 0xB0 */

extern Course course_info[];
extern void (*rider_states[])(Player *);    /* what a rider does, by state */
extern s32 place_speed_gain[4];                 /* speed gained, by place */
extern u8 menu_mode;
extern ScreenView views[4];
extern s16 course;
extern s16 lap_count;
extern s8 rider_count;
extern u8 race_paused;
extern u8 skill_game;
extern s32 scene_signal;

s32 DirectionOfLine(s32 x, s32 y);
s32 GroundSprayKind(s32 surface);
void ComputerPlanChoose(void);
void ComputerMarkCheck(Player *p);
s32 GroundKind(s32 path, s32 x, s32 z);
s32 SegmentAlongGet(s32 path, s32 x, s32 z);
void SegmentCornerGet(s32 path, s32 *x, s32 *y, s32 *z, s16 *angle);
void RiderInputRead(Player *p);
void HitsSettle(Player *p);
void RaceOrderSort(void);
void RidersPushApart(void);
void TurnY(Xform *m, s16 angle);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);
s32 SquareRoot(s64 square);
void RiderStep(Player *p);

/*
 * @routine 8008C704 RidersStep
 * WHAT IT DOES: Runs all riders for a frame.
 * HOW: Silences the boards. Unless the race stands still: reads the four
 *   riders' input, runs each rider that races, then lets them bump and ranks them.
 * Entry: nothing. Exit: nothing.
 */
void RidersStep(void) {
    s32 i;

    riders[0].board_sound_volume = 0;
    riders[1].board_sound_volume = 0;
    riders[2].board_sound_volume = 0;
    riders[3].board_sound_volume = 0;
    if (race_paused == 0) {
        RiderInputRead(&riders[0]);
        RiderInputRead(&riders[1]);
        RiderInputRead(&riders[2]);
        RiderInputRead(&riders[3]);
        ComputerPlanChoose();
        for (i = 0; i < rider_count; i++) {
            RiderStep(&riders[i]);
        }
        RidersPushApart();
        RaceOrderSort();
    }
}

/*
 * @routine 8008C7D0 RiderStep
 * WHAT IT DOES: Runs one rider for a frame.
 * HOW: Finds the surface underneath and lets a belt carry the rider along. Takes
 *   the speed from the place it had a frame ago, and moves the old places of
 *   the body down one. Works out the top speed: the rider's own, more for
 *   a computer rider, less for each hit, more on a boost, then what its place in
 *   the race or the computer's plan adds, and nothing extra close before the
 *   goal. The speed limit follows it by 0xE00 a frame. Then runs what the rider
 *   is doing (state) and counts its timers down.
 * Entry: the rider. Exit: nothing.
 */
void RiderStep(Player *p) {
    s32 i;
    s32 gain;
    s32 change;
    s32 belt_x;
    s32 belt_y;
    s32 belt_z;
    s32 unused[2];
    s32 dx;
    s32 dz;
    s16 angle;
    Vec3i pull;
    Vec3i carry;
    Xform turn;

    p->last_surface = p->surface;
    p->shots = 0;
    p->surface = GroundKind(p->path_piece, p->pos.x, p->pos.z);
    if (p->flags & 0x2000000) {
        p->surface = SURFACE_SLIDE;
    }
    if (p->surface >= SURFACE_BELT && p->surface < SURFACE_BELT_END && !(p->flags & 0x200)) {
        pull.x = 0;
        pull.y = 0;
        pull.z = -0x2000;
        SegmentCornerGet(p->path_piece, &belt_x, &belt_y, &belt_z, &angle);
        angle -= (p->surface - SURFACE_BELT) * 0x200;
        TurnY(&turn, angle);
        TurnPoint(&turn, &pull, &carry);
        p->pos.x += carry.x;
        p->pos.y += carry.y;
        p->pos.z += carry.z;
    }
    p->piece_along = -SegmentAlongGet(p->path_piece, p->pos.x, p->pos.z);
    p->speed.x = p->pos.x - p->last_pos.x;
    p->speed.y = p->pos.y - p->last_pos.y;
    p->speed.z = p->pos.z - p->last_pos.z;
    if (p->rise_limit < p->speed.y) {
        p->speed.y = p->rise_limit;
    }
    if (p->speed.y < -FALL_LIMIT) {
        p->speed.y = -FALL_LIMIT;
    }
    if (p->speed.y > FALL_LIMIT) {
        p->speed.y = FALL_LIMIT;
    }
    p->last_pos = p->pos;
    p->rise_limit = 0x7FFFFFFF;
    p->last_board_corners[0] = p->board_corners[0];
    p->last_board_corners[1] = p->board_corners[1];
    p->last_board_corners[2] = p->board_corners[2];
    p->last_board_corners[3] = p->board_corners[3];
    p->speed_target = p->top_speed_own;
    if (p->by_computer != 0) {
        p->speed_target += 0x6000;
    }
    for (i = 0; i < p->ghost_count; i++) {
        p->speed_target -= p->speed_target >> 2;
    }
    if (p->touches == 0 && p->surface == 1 && p->speed_target > 0x50000) {
        p->speed_target = 0x50000;
    }
    if (p->fan_time != 0) {
        if (menu_mode == 1 && skill_game == 0) {
            p->speed_target += 0x40000;
        } else {
            p->speed_target += 0x30000;
        }
    }
    HitsSettle(p);
    if (p->by_computer == 0 || p->plan_order == 0) {
        change = place_speed_gain[p->place];
        gain = change - p->place_gain;
        if (gain > 0x20) {
            gain = 0x20;
        }
        if (gain < -0x30) {
            gain = -0x30;
        }
        p->place_gain += gain;
        p->speed_target += p->place_gain;
    } else {
        if (p->plan_order == 1) {
            p->speed_target += 0x70000;
        }
        if (p->plan_order == 2) {
            p->speed_target /= 3;
        }
        if (p->plan_order == 3 && p->place != 3) {
            p->speed_target -= p->speed_target >> 4;
        }
    }
    if (p->by_computer != 0 && p->lap >= lap_count - 1) {
        if (course_info[course].end_segment - 0x14 < p->path_piece && p->path_piece < course_info[course].end_segment) {
            p->speed_target = p->top_speed_own;
        }
    }
    change = p->speed_target - p->speed_limit;
    if (change > 0xE00) {
        change = 0xE00;
    }
    if (change < -0xE00) {
        change = -0xE00;
    }
    p->speed_limit += change;
    p->flags &= ~0x800;
    if (p->by_computer != 0) {
        ComputerMarkCheck(p);
    }
    if (p->slab_grace != 0) {
        p->slab_grace--;
    }
    rider_states[p->state](p);
    p->hit_other = 0;
    p->big_trick_landed = 0;
    p->attack_coming = 0;
    p->flags &= ~0x2000000;
    if (p->flags & 2) {
        p->flags &= ~2;
    } else {
        p->trick_pitch = 0;
        p->trick_yaw = 0;
        p->trick_roll = 0;
    }
    if (p->flags & 0x80000) {
        views[p->number].fade += 0x10;
        if (views[p->number].fade > 0xFF) {
            views[p->number].fade = 0xFF;
        }
    } else {
        views[p->number].fade -= 0x10;
        if (views[p->number].fade < 0) {
            views[p->number].fade = 0;
        }
    }
    dx = p->pos.x - p->last_pos.x;
    dz = p->pos.z - p->last_pos.z;
    p->ground_speed = SquareRoot((s64)dx * dx + (s64)dz * dz);
    p->rebound_x = p->speed.x;
    p->rebound_z = p->speed.z;
    p->feet_y = p->pos.y - 0x60000;
    if (p->flatten_guard != 0) {
        p->flatten_guard--;
    }
    if (p->fan_time != 0) {
        p->board_sound = 7;
        p->board_sound_volume = 0x7F;
        p->board_sound_pitch = 0.0f;
        if (p->fan_time > 0xDC) {
            p->rumble_time = 2;
            p->rumble_pattern = 0;
        }
    }
    if (p->flicker_timer != 0) {
        p->flicker_timer--;
    }
    if (p->flags & 0x403040) {
        p->flicker_timer = 0;
    }
    if (!(scene_signal & 1)) {
        if (p->start_boost_time != 0) {
            p->start_boost_time--;
        }
    }
}

/*
 * @routine 8008CF10 RiderBoardSound
 * WHAT IT DOES: Chooses the sound of the board on the ground.
 * HOW: The more the board stands across the way it moves, the lower the pitch;
 *   the faster, the louder. The kind of ground picks the sound; some kinds set
 *   the volume and pitch themselves, and one shakes the controller at speed.
 * Entry: the rider. Exit: board_sound the sound, board_sound_volume its volume, board_sound_pitch its pitch,
 *   rumble_time and rumble_pattern a shake.
 */
void RiderBoardSound(Player *p) {
    s16 angle;
    s32 ground;
    s32 dx;
    s32 dz;

    dx = p->pos.x - p->last_pos.x;
    dz = p->pos.z - p->last_pos.z;
    angle = (DirectionOfLine(dx, dz) - p->heading) & 0xFFF;
    if (angle > 0x800) {
        angle = 0x1000 - angle;
    }
    if (angle > 0x400) {
        angle = 0x800 - angle;
    }
    p->board_sound_pitch = (f32)-angle / 171.0;
    p->board_sound_volume = p->ground_speed >> 12;
    if (p->board_sound_volume > 0x7F) {
        p->board_sound_volume = 0x7F;
    }
    ground = GroundSprayKind(p->surface);
    p->board_sound = 3;
    if (ground == 1) {
        p->board_sound = 0x1E;
        p->board_sound_volume = 0x7F;
        p->board_sound_pitch = 0.0f;
    }
    if (ground == 2) {
        p->board_sound = 4;
    }
    if (ground == 3) {
        p->board_sound = 5;
    }
    if (ground == 4) {
        p->board_sound = 4;
        if (p->surface == 0xD) {
            p->board_sound = 6;
            if (p->board_sound_volume > 0x50) {
                p->rumble_time = 2;
                p->rumble_pattern = 1;
            }
        }
        p->board_sound_pitch = 0.0f;
    }
    if (p->flags & 0x2000000) {
        p->board_sound = 4;
    }
}
