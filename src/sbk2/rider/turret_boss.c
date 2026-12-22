/* The boss of course 3. He rides in a vehicle of three parts whose
 * upper part turns to the first rider and shoots. When he is beaten the lower
 * part bursts and the rest drops down. */
#include "sbk2.h"

/* the kinds of hits, in hit_kind */
enum { HIT_NONE = 0, HIT_THROWN = 0x3D, HIT_SQUASHED = 0x3E };

/* what he does, in rider_state */
enum { BOSS_START = 0, BOSS_RACE = 1, BOSS_HIT = 2, BOSS_BEATEN = 3 };

/* what rider_flags says of him */
enum {
    IN_AIR = 0x1,
    FINISHED = 0x80000,
    BEATEN = 0x100000,
    LOWER_GONE = 0x200000
};

/* A model that stands somewhere, as the drawing routines take it. */
typedef struct Limb {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *model;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;
    /* 0x34 */ u8 light[4];
    /* 0x38 */ u8 dark[4];
} Limb; /* 0x3C */

/* One limb's turn and its way there. */
typedef struct Bone {
    /* 0x00 */ u8 pad00[0x20];
    /* 0x20 */ Xform place;    /* from the limb it hangs on */
    /* 0x40 */ u8 pad40[8];
} Bone; /* 0x48 */

/* What a boss keeps in a rider's record. */
typedef struct BossRecord {
    /* 0x000 */ u8 pad000[0x38];
    /* 0x038 */ Limb limbs[12];
    /* 0x308 */ u8 pad308[0x180];
    /* 0x488 */ Bone bones[17];
    /* 0x950 */ Xform whole;       /* all his turns together */
    /* 0x970 */ Xform heading;
    /* 0x990 */ Xform slope;
    /* 0x9B0 */ Xform roll;
    /* 0x9D0 */ u8 pad9D0[0x20];
    /* 0x9F0 */ Xform stance;      /* slope and heading */
    /* 0xA10 */ Vec3i shadow[9];
    /* 0xA7C */ u8 padA7C[0xD4];
    /* 0xB50 */ u8 touch[8];       /* how others touch him */
    /* 0xB58 */ Vec3i touch_at;
} BossRecord;

#define RECORD(rider) ((BossRecord *)(rider))
#define VEC(field) ((Vec3i *)&(field))

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ s32 ground[8];     /* what the ground routines work on */
    /* 0x50 */ u32 frames;        /* since the race began */
    /* 0x54 */ u8 pad54[0x22];
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[2];
    /* 0x79 */ u8 waiting;        /* 0 once the riders may go */
    /* 0x7A */ u8 pad7A[0xC];
    /* 0x86 */ u8 hard;           /* the boss shoots more */
} Race;

/* Two colours, the lit one and the shaded one. */
typedef struct Tint {
    /* 0x0 */ u8 lit_red;
    /* 0x1 */ u8 lit_green;
    /* 0x2 */ u8 lit_blue;
    /* 0x3 */ u8 unk3;
    /* 0x4 */ u8 dark_red;
    /* 0x5 */ u8 dark_green;
    /* 0x6 */ u8 dark_blue;
    /* 0x7 */ u8 unk7;
} Tint;

typedef struct Squash {
    /* 0x0 */ s16 frames;
    /* 0x2 */ u16 height;    /* 0x2000 for his full one */
} Squash;

enum { LIMBS = 3, LOWER = 0, UPPER = 1, TOP = 2 };

extern Xform identity_matrix;                      /* no turn, no move */
extern Xform unturned_place;                      /* no turn, to be moved to a place */
extern s8 pads_stick_y[];                       /* the pads' sticks, up and down */
extern s8 pads_stick_x[];                       /* left and right */
extern s32 pads_held[];                      /* the pads' buttons */
extern Tint rider_shades[];                     /* the tints of the light on the ground */
extern s32 (*turret_boss_states[])(Player *rider);    /* his states */
extern Vec3i turret_boss_middle;                      /* his middle */
extern Vec3i turret_boss_touch_points[];                    /* where else he can be touched */
extern s32 turret_boss_starts[];                      /* where each rider starts, along x */
extern s32 (*turret_boss_race_steps[])(Player *rider);    /* the steps of racing */
extern Vec3i turret_boss_push;                      /* his push forward */
extern s32 (*turret_boss_hits[])(Player *rider);    /* the kinds of hits */
extern Squash turret_boss_spring_back[];                   /* how he springs back up */
extern Vec3i turret_boss_drops[];                    /* how far he drops, and where the five bursts are */
extern Vec3i turret_boss_shadow_points[9];                   /* the corners of his shadow */

void ChaseCameraMake(s32 rider);
void SoundAt(Vec3i *at, s32 sound);
s32 RiderTopSpeed(s32 first, s32 second);
u16 GroundFindCell(Player *rider, void *ground, u16 cell, Vec3i *at);
void TouchAddTarget(void *touch);
void BossLayOnGround(Player *rider);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
void GroundKindGet(void *ground, u16 cell, Vec3i *at, u8 *surface, u8 *tint);
u8 *RiderListsFind(s16 body, s16 dress);
s32 GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
void GroundCellEnds(void *ground, u16 cell, Vec3i *left, Vec3i *right);
void ModelRowShow(s32 view, Limb *limbs, s32 count);
void LitModelShow(s32 view, Limb *limbs, s32 count);
void TurnY(Xform *m, u16 turn);
void TurnZ(Xform *m, u16 turn);
void TurnXY(Xform *m, u16 pitch, u16 turn);
void XformJoin(Xform *first, Xform *then, Xform *out);
void PointThroughXform(Vec3i *in, Xform *m, Vec3i *out);
void PointTurn(Vec3i *in, Xform *m, Vec3i *out);
void PointTurnBack(Vec3i *in, Xform *m, Vec3i *out);
void PointSeenFrom(Vec3i *in, Xform *m, Vec3i *out);
void TurnJoin(Xform *first, Xform *then, Xform *out);
s32 LengthOfLine(s32 x, s32 y, s32 z);
s16 DirectionOfLine(s32 x, s32 z);
s16 DirectionBetween(s32 x, s32 z, s32 from_x, s32 from_z);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *work);
u8 RandomNext(void);
void RiderSetState(Player *rider, s32 state);
void RiderSetPart(Player *rider, s32 step);
void RiderMove(Player *rider);
void RiderShadowDraw();
void ComputerAim(Player *rider);
void BurstMakeSmoke(Vec3i *at);
void LongPuffsMake(Vec3i *left, Vec3i *right, Vec3i *speed, s32 kind);
s32 WeaponShotThrow(s32 weapon, s32 rider, s32 way);
void SoundAtPitchedWithVolume(void *at, s32 sound, f32 pitch, s32 pad0C, s32 rider, s32 volume);
void MusicStopChannel(s32 rider, s32 volume);
void PointTurnY(Vec3i *in, s16 turn, Vec3i *out);
s32 SquareRootLong(s64 square);
s32 LengthFlat(s32 x, s32 z);
void TurretBossPartsMake(Player *rider);

/*
 * @routine 8F0BB2B0 TurretBossRun
 * WHAT IT DOES: Runs the boss for one frame.
 * HOW: A player may ride him; then stick and buttons are read here. Chooses his top speed by the distance to the first
 *   rider, so that he holds back when he is far ahead; every ghost that hangs on to him takes a quarter off. The speed
 *   follows by 0x100 up or 0x80 down a frame. A hit that waits puts him in the hit state. His states then run until one
 *   says it is done. At the end his parts and the places others touch him at are made.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossRun(Player *rider) {
    Race *race;
    Xform tilt;
    Xform all;
    s32 distance;
    s32 change;
    s32 i;

    race = SceneMemory();
    if (rider->by_computer != 0) {
        ComputerAim(rider);
    } else {
        rider->stick_across = pads_stick_x[rider->rider_number] / 4;
        rider->stick_along = pads_stick_y[rider->rider_number] / 4;
        rider->buttons_last = rider->buttons_held;
        rider->buttons_held = pads_held[rider->rider_number];
        rider->buttons_pressed = rider->buttons_held & ~rider->buttons_last;
    }
    rider->speed_x = rider->place_x - rider->last_place_x;
    rider->speed_y = rider->place_y - rider->last_place_y;
    rider->speed_z = rider->place_z - rider->last_place_z;
    *VEC(rider->last_place_x) = *VEC(rider->place_x);
    distance = LengthOfLine(rider->place_x - race->riders->place_x, rider->place_y - race->riders->place_y, rider->place_z - race->riders->place_z);
    if (rider->rank == 0 && distance > 0x1000000) {
        rider->top_speed_goal = RiderTopSpeed(0, 0) - 0x40000;
    } else {
        rider->top_speed_goal = RiderTopSpeed(0, 0) + 0x180000;
    }
    if (rider->top_speed_goal > 0x180000) {
        rider->top_speed_goal = 0x180000;
    }
    for (i = 0; i < rider->ghost_count; i++) {
        rider->top_speed_goal -= rider->top_speed_goal >> 2;
    }
    change = rider->top_speed_goal - rider->top_speed;
    if (change > 0x100) {
        change = 0x100;
    }
    if (change < -0x80) {
        change = -0x80;
    }
    rider->top_speed += change;
    rider->rider_flags &= ~0x40000;
    if (rider->rider_state != BOSS_BEATEN && rider->hit_kind != HIT_NONE) {
        switch (rider->hit_kind) {
        case HIT_SQUASHED:
            rider->rider_state = BOSS_HIT;
            rider->rider_state_kind = 0;
            rider->rider_state_step = 0;
            rider->rider_state_part = 0;
            rider->state_height = 0;
            break;
        case HIT_THROWN:
            rider->rider_state = BOSS_HIT;
            rider->rider_state_kind = 1;
            rider->rider_state_step = 0;
            rider->rider_state_part = 0;
            rider->state_height = 0;
            break;
        }
    }
    rider->hit_kind = HIT_NONE;
    while (turret_boss_states[rider->rider_state](rider) != 0) {
    }
    TurnZ(&RECORD(rider)->roll, rider->roll);
    TurnXY(&RECORD(rider)->slope, rider->pitch_angle, rider->board_tilt);
    TurnY(&RECORD(rider)->heading, rider->turn);
    XformJoin(&RECORD(rider)->roll, &RECORD(rider)->slope, &tilt);
    XformJoin(&tilt, &RECORD(rider)->heading, &all);
    all.t.x -= rider->drawn_place_x;
    all.t.y -= rider->drawn_place_y;
    all.t.z -= rider->drawn_place_z;
    PointThroughXform(&turret_boss_middle, &all, VEC(rider->body_middle_x));
    RECORD(rider)->touch_at = *VEC(rider->body_middle_x);
    TouchAddTarget(RECORD(rider)->touch);
    TurretBossPartsMake(rider);
    PointThroughXform(&turret_boss_touch_points[0], &RECORD(rider)->limbs[LOWER].place, VEC(rider->first_ball_x));
    rider->first_ball_x -= rider->drawn_place_x;
    rider->first_ball_y -= rider->drawn_place_y;
    rider->first_ball_z -= rider->drawn_place_z;
    PointThroughXform(&turret_boss_touch_points[1], &RECORD(rider)->limbs[UPPER].place, VEC(rider->second_ball_x));
    rider->second_ball_x -= rider->drawn_place_x;
    rider->second_ball_y -= rider->drawn_place_y;
    rider->second_ball_z -= rider->drawn_place_z;
}

/*
 * @routine 8F0BB66C TurretBossSetUp
 * WHAT IT DOES: Puts the boss at the start of the course.
 * HOW: Takes his column from a table by his number and the row from the first piece of ground, clears his transforms,
 *   gives his three parts their models and sets his sizes and his strength of 10 hits.
 * Entry: the rider. Exit: 1, so that racing begins in the same frame.
 */
s32 TurretBossSetUp(Player *rider) {
    Race *race;
    Vec3i left;
    Vec3i right;
    s32 i;

    race = SceneMemory();
    RECORD(rider)->heading = identity_matrix;
    TurnY(&RECORD(rider)->heading, rider->turn);
    RECORD(rider)->slope = identity_matrix;
    RECORD(rider)->roll = identity_matrix;
    rider->place_x = turret_boss_starts[rider->rider_number];
    GroundCellEnds(race->ground, 0, &left, &right);
    rider->place_z = left.z + 0x200000;
    rider->ground_cell = GroundFindCell(rider, race->ground, 0, VEC(rider->place_x));
    rider->place_y = GroundHeightGet(race->ground, rider->ground_cell, VEC(rider->place_x), 0x100000);
    *VEC(rider->last_place_x) = *VEC(rider->place_x);
    rider->speed_x = 0;
    rider->speed_y = 0;
    rider->speed_z = 0;
    rider->turn = 0x1000;
    for (i = 0; i < LIMBS; i++) {
        RECORD(rider)->limbs[i].place = identity_matrix;
        RECORD(rider)->limbs[i].shapes = (void *)rider->body_shapes;
        RECORD(rider)->limbs[i].pictures = (void *)rider->body_pictures;
        RECORD(rider)->limbs[i].more_pictures = 0;
        RECORD(rider)->limbs[i].model = RiderListsFind(rider->body_kind, rider->body_dress) + i * 16;
    }
    rider->rider_state = BOSS_RACE;
    rider->rider_state_kind = 0;
    rider->first_ball_radius = 0x1EC000;
    rider->ball_radius = 0x1EC000;
    rider->second_ball_radius = 0x180000;
    rider->ball_count = 2;
    rider->target_place = (s32)&rider->place_x;
    rider->target_radius = 0x1EC000;
    rider->target_rider = rider->rider_number;
    if (rider->by_computer == 0) {
        ChaseCameraMake(rider->rider_number);
    }
    rider->hits_left = 10;
    if (rider->course_ways != 0) {
        rider->own_ways = rider->course_ways + ((s32 *)rider->course_ways)[rider->rider_number];
    }
    return 1;
}

/*
 * @routine 8F0BB86C TurretBossRace
 * WHAT IT DOES: Runs the boss's step while he races.
 * HOW: Waiting, racing or rolling out, by rider_state_kind.
 * Entry: the rider. Exit: 1 when his next state shall run at once.
 */
s32 TurretBossRace(Player *rider) {
    return turret_boss_race_steps[rider->rider_state_kind](rider);
}

/*
 * @routine 8F0BB89C TurretBossWait
 * WHAT IT DOES: Keeps the boss at the start until the race begins.
 * HOW: Loses an eighth of his speed a frame, with his weight on; goes over to racing when the riders may go.
 * Entry: the rider. Exit: 1 when racing begins, else 0.
 */
s32 TurretBossWait(Player *rider) {
    Race *race;
    Vec3i unused;

    race = SceneMemory();
    if (race->waiting == 0) {
        RiderSetPart(rider, 1);
        return 1;
    }
    rider->speed_x -= rider->speed_x / 8;
    rider->speed_z -= rider->speed_z / 8;
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    return 0;
}

/*
 * @routine 8F0BB930 TurretBossRide
 * WHAT IT DOES: Lets the boss race and shoot.
 * HOW: Turns by at most 0x38 a frame to the point he makes for. On the ground he drops all speed to the side and gets
 *   his push along his own axes; in the air he loses a 16th. rider_state_part is the step of his shooting: in 0 the upper part
 *   follows the first rider in both directions and waits; then come three shots, 4 frames apart, with a swing to the
 *   side between them, or one time in four a full swing of 32 frames with a shot every 4.
 * Entry: the rider. Exit: 1 when another state shall run at once, else 0.
 */
s32 TurretBossRide(Player *rider) {
    Race *race;
    Xform slope;
    Vec3i own;
    s16 turn;

    race = SceneMemory();
    if (rider->rider_flags & BEATEN) {
        RiderSetState(rider, BOSS_BEATEN);
        return 1;
    }
    if (rider->rider_flags & FINISHED) {
        RiderSetPart(rider, 2);
        return 1;
    }
    if (rider->rider_state_step == 0) {
        if (race->frames < 30) {
            rider->state_wait = (RandomNext() >> 2) + 105;
        } else {
            rider->state_wait = RandomNext() >> 1;
        }
        rider->rider_state_step++;
    }
    turn = (DirectionBetween(rider->aim_x, rider->aim_z, rider->place_x, rider->place_z) - rider->turn) & 0x1FFF;
    if (turn > 0x1000) {
        turn |= 0xE000;
    }
    if (turn > 0x38) {
        turn = 0x38;
    }
    if (turn < -0x38) {
        turn = -0x38;
    }
    rider->turn += turn;
    if ((rider->rider_flags & IN_AIR) == 0) {
        TurnY(&RECORD(rider)->heading, rider->turn);
        TurnJoin(&RECORD(rider)->slope, &RECORD(rider)->heading, &slope);
        PointTurnBack(VEC(rider->speed_x), &slope, &own);
        own.x = 0;
        PointTurn(&own, &slope, VEC(rider->speed_x));
        PointTurn(&turret_boss_push, &slope, &own);
        if (own.y > 0) {
            own.y = 0;
        }
        rider->speed_x += own.x;
        rider->speed_y += own.y;
        rider->speed_z += own.z;
    } else {
        rider->speed_x -= rider->speed_x / 16;
        rider->speed_z -= rider->speed_z / 16;
    }
    if (rider->speed_y > 0) {
        rider->speed_y = 0;
    }
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    switch (rider->rider_state_part) {
    case 0:
        TurretBossPartsMake(rider);
        PointSeenFrom(VEC(race->riders->place_x), &RECORD(rider)->limbs[UPPER].place, &own);
        turn = DirectionOfLine(-own.x, -own.z) & 0x1FFF;
        if (turn >= 0x1000) {
            turn |= 0xE000;
        }
        if (turn > 0x80) {
            turn = 0x80;
        }
        if (turn < -0x80) {
            turn = -0x80;
        }
        rider->upper_turn = (rider->upper_turn + turn) & 0x1FFF;
        turn = DirectionOfLine(own.y, -LengthFlat(own.x, own.z)) & 0x1FFF;
        if (turn >= 0x1000) {
            turn |= 0xE000;
        }
        if (turn > 0x40) {
            turn = 0x40;
        }
        if (turn < -0x40) {
            turn = -0x40;
        }
        rider->upper_pitch = (rider->upper_pitch + turn) & 0x1FFF;
        if (rider->upper_pitch >= 0x1000) {
            rider->upper_pitch -= 0x2000;
        }
        if (rider->upper_pitch > 0x200) {
            rider->upper_pitch = 0x200;
        }
        if (rider->upper_pitch < -0x200) {
            rider->upper_pitch = -0x200;
        }
        if (rider->state_wait == 0) {
            if (race->riders->hurt_flags == 0) {
                if ((RandomNext() & 3) == 0) {
                    rider->state_wait = 32;
                    rider->rider_state_part = 5;
                } else {
                    rider->state_wait = 4;
                    rider->rider_state_part = 1;
                }
            }
        } else {
            rider->state_wait--;
        }
        break;
    case 1:
        rider->upper_turn -= 0x100;
        rider->state_wait--;
        if (rider->state_wait == 0) {
            WeaponShotThrow(2, rider->rider_number, 0);
            rider->state_wait = 4;
            rider->rider_state_part++;
        }
        break;
    case 2:
        rider->upper_turn += 0x100;
        rider->state_wait--;
        if (rider->state_wait == 0) {
            rider->state_wait = 4;
            rider->rider_state_part++;
            WeaponShotThrow(3, rider->rider_number, 0);
        }
        break;
    case 3:
        rider->upper_turn += 0x100;
        rider->state_wait--;
        if (rider->state_wait == 0) {
            WeaponShotThrow(2, rider->rider_number, 0);
            rider->rider_state_part = 0;
            if (race->hard != 0) {
                rider->state_wait = (RandomNext() & 0xF) + 8;
            } else {
                rider->state_wait = (RandomNext() >> 2) + 60;
            }
        }
        break;
    case 5:
        if ((rider->state_wait & 3) == 0) {
            WeaponShotThrow(3, rider->rider_number, 0);
        }
        rider->upper_turn -= 0x100;
        rider->state_wait--;
        if (rider->state_wait == 0) {
            rider->rider_state_part = 0;
            if (race->hard != 0) {
                rider->state_wait = (RandomNext() & 0xF) + 8;
            } else {
                rider->state_wait = (RandomNext() >> 2) + 90;
            }
        }
        break;
    }
    return 0;
}

/*
 * @routine 8F0BBE68 TurretBossLevel
 * WHAT IT DOES: Brings the boss's upper part back to level.
 * HOW: By at most 0x80 a frame.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossLevel(Player *rider) {
    s16 turn;

    turn = -rider->upper_pitch;
    if (turn >= 0x1000) {
        turn -= 0x2000;
    }
    if (turn > 0x80) {
        turn = 0x80;
    }
    if (turn < -0x80) {
        turn = -0x80;
    }
    rider->upper_pitch += turn;
}

/*
 * @routine 8F0BBEBC TurretBossRollOut
 * WHAT IT DOES: Lets the boss roll out behind the goal.
 * HOW: Loses an eighth of his speed a frame, with his weight on, while his upper part goes round.
 * Entry: the rider. Exit: 0.
 */
s32 TurretBossRollOut(Player *rider) {
    Vec3i unused;

    TurretBossLevel(rider);
    rider->upper_turn -= 0x100;
    rider->speed_x -= rider->speed_x / 8;
    rider->speed_z -= rider->speed_z / 8;
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    return 0;
}

/*
 * @routine 8F0BBF40 TurretBossHit
 * WHAT IT DOES: Runs the boss's step while a hit holds him.
 * HOW: Squashed or thrown, by rider_state_kind.
 * Entry: the rider. Exit: 1 when his next state shall run at once.
 */
s32 TurretBossHit(Player *rider) {
    return turret_boss_hits[rider->rider_state_kind](rider);
}

/*
 * @routine 8F0BBF70 TurretBossSquashed
 * WHAT IT DOES: Holds the boss while he is squashed flat.
 * HOW: The hit takes one of his 10 strengths. He stands still while a table of times and heights brings him up again.
 *   Then he races on, or is beaten if his strength is gone.
 * Entry: the rider. Exit: 0.
 */
s32 TurretBossSquashed(Player *rider) {
    if (rider->rider_state_step == 0) {
        rider->rider_state_step++;
        rider->state_wait = 1;
        if (rider->speed_y > 0) {
            rider->speed_y = 0;
        }
        if ((rider->rider_flags & FINISHED) == 0) {
            if (rider->hits_left != 0) {
                rider->hits_left--;
            }
        }
    }
    rider->state_wait--;
    if (rider->state_wait == 0) {
        rider->state_wait = turret_boss_spring_back[rider->rider_state_part].frames;
        rider->squash_height = turret_boss_spring_back[rider->rider_state_part].height;
        rider->rider_state_part++;
    }
    rider->hurt_flags = 0x10;
    rider->speed_x = 0;
    rider->speed_z = 0;
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    if (rider->state_wait == -1) {
        rider->hurt_flags = 0;
        rider->rider_state = BOSS_RACE;
        rider->rider_state_kind = 1;
        rider->rider_state_step = 0;
        rider->rider_state_part = 0;
        rider->state_height = 0;
        if (rider->hits_left == 0) {
            rider->rider_flags |= BEATEN;
        }
    }
    return 0;
}

/*
 * @routine 8F0BC094 TurretBossThrown
 * WHAT IT DOES: A hit throws the boss's upper part up.
 * HOW: The hit takes one of his 10 strengths. The part goes up at 0x80000 and falls by 0x8000 a frame, going round and
 *   shooting every 5 frames. When it is back in its place he races on, or is beaten if his strength is gone.
 * Entry: the rider. Exit: 0.
 */
s32 TurretBossThrown(Player *rider) {
    if (rider->rider_state_step == 0) {
        rider->rider_state_step++;
        rider->state_speed = 0x80000;
        rider->state_wait = 4;
        if ((rider->rider_flags & FINISHED) == 0) {
            if (rider->hits_left != 0) {
                rider->hits_left--;
            }
        }
    }
    rider->hurt_flags = 0x200;
    rider->speed_y -= 0x8000;
    rider->state_speed -= 0x8000;
    TurretBossLevel(rider);
    rider->speed_x = 0;
    rider->speed_z = 0;
    rider->upper_turn = (rider->upper_turn + 0x100) & 0x1FFF;
    if (rider->state_wait == 0) {
        WeaponShotThrow((RandomNext() & 1) + 2, rider->rider_number, 0);
        rider->state_wait = 4;
    } else {
        rider->state_wait--;
    }
    RiderMove(rider);
    rider->state_height += rider->state_speed;
    if (rider->state_height == 0) {
        rider->hurt_flags = 0;
        rider->rider_state = BOSS_RACE;
        rider->rider_state_kind = 1;
        rider->rider_state_step = 0;
        rider->rider_state_part = 0;
        rider->state_height = 0;
        if (rider->hits_left == 0) {
            rider->rider_flags |= BEATEN;
        }
    }
    return 0;
}

/*
 * @routine 8F0BC1C0 TurretBossBeaten
 * WHAT IT DOES: The boss is beaten and the lower part of his vehicle bursts.
 * HOW: Drops him by the height of the lower part, starts five bursts round it and lets the rest spin slower and slower.
 * Entry: the rider. Exit: 0.
 */
s32 TurretBossBeaten(Player *rider) {
    Vec3i drop;
    Vec3i burst;

    SceneMemory();
    if (rider->rider_state_kind == 0) {
        rider->rider_state_kind++;
        PointTurn(&turret_boss_drops[0], &RECORD(rider)->limbs[LOWER].place, &drop);
        rider->place_x += drop.x;
        rider->place_y += drop.y;
        rider->place_z += drop.z;
        *VEC(rider->last_place_x) = *VEC(rider->place_x);
        rider->rider_flags |= LOWER_GONE;
        PointThroughXform(&turret_boss_drops[1], &RECORD(rider)->limbs[LOWER].place, &burst);
        BurstMakeSmoke(&burst);
        PointThroughXform(&turret_boss_drops[2], &RECORD(rider)->limbs[LOWER].place, &burst);
        BurstMakeSmoke(&burst);
        PointThroughXform(&turret_boss_drops[3], &RECORD(rider)->limbs[LOWER].place, &burst);
        BurstMakeSmoke(&burst);
        PointThroughXform(&turret_boss_drops[4], &RECORD(rider)->limbs[LOWER].place, &burst);
        BurstMakeSmoke(&burst);
        PointThroughXform(&turret_boss_drops[5], &RECORD(rider)->limbs[LOWER].place, &burst);
        BurstMakeSmoke(&burst);
        rider->state_speed = 0x100;
    }
    rider->speed_x -= rider->speed_x / 8;
    rider->speed_z -= rider->speed_z / 8;
    rider->speed_y -= 0x8000;
    TurretBossLevel(rider);
    rider->upper_turn += rider->state_speed;
    if (rider->state_speed != 0) {
        rider->state_speed -= 2;
    }
    RiderMove(rider);
    return 0;
}

/*
 * @routine 8F0BC378 TurretBossPlaceSettle
 * WHAT IT DOES: Sets the boss's place against the course after all riders have moved.
 * HOW: Keeps the place he is drawn at, finds his piece of ground, lets the walls push him back and reads the surface and
 *   the light he is on.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossPlaceSettle(Player *rider) {
    Race *race;
    Xform unused_turn;
    Vec3i push;
    Xform unused_tilt;

    race = SceneMemory();
    *VEC(rider->drawn_place_x) = *VEC(rider->place_x);
    rider->ground_cell = GroundFindCell(rider, race->ground, rider->ground_cell, VEC(rider->place_x));
    GroundWallsPush(race->ground, rider->ground_cell, VEC(rider->place_x), 0x187000, &push);
    rider->place_x += push.x;
    rider->place_z += push.z;
    BossLayOnGround(rider);
    if (rider->rider_flags & 0x10000) {
        rider->ground_kind = 0;
    } else {
        GroundKindGet(race->ground, rider->ground_cell, VEC(rider->place_x), &rider->ground_kind, &rider->ground_tint);
        rider->ground_echo = rider->ground_kind >> 4;
        rider->ground_kind &= 0xF;
    }
}

/*
 * @routine 8F0BC474 TurretBossPartsMake
 * WHAT IT DOES: Makes the places of the boss's three parts.
 * HOW: The lower part has his own turn, pressed flat while he is squashed. The upper part sits on it, turned by upper_pitch
 *   and upper_turn and lifted by state_height, lower down when the lower part is gone. The third sits on the upper one.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossPartsMake(Player *rider) {
    Xform unused_turn;
    Xform flat;
    Xform upper;
    Vec3i unused_place;

    XformJoin(&RECORD(rider)->slope, &RECORD(rider)->heading, &RECORD(rider)->stance);
    XformJoin(&RECORD(rider)->roll, &RECORD(rider)->stance, &RECORD(rider)->whole);
    if (rider->hurt_flags & 0x10) {
        flat = identity_matrix;
        flat.m[1][1] = rider->squash_height;
        XformJoin(&flat, &RECORD(rider)->whole, &RECORD(rider)->limbs[LOWER].place);
    } else {
        RECORD(rider)->limbs[LOWER].place = RECORD(rider)->whole;
    }
    TurnXY(&upper, rider->upper_pitch, rider->upper_turn);
    upper.t.x = 0;
    upper.t.z = 0;
    if (rider->rider_flags & LOWER_GONE) {
        upper.t.y = 0x140000;
    } else {
        upper.t.y = 0x3A0000;
    }
    XformJoin(&upper, &RECORD(rider)->limbs[LOWER].place, &RECORD(rider)->limbs[UPPER].place);
    RECORD(rider)->limbs[UPPER].place.t.y += rider->state_height;
    unturned_place.t.x = 0;
    unturned_place.t.y = 0x140000;
    unturned_place.t.z = 0;
    XformJoin(&unturned_place, &RECORD(rider)->limbs[UPPER].place, &RECORD(rider)->limbs[TOP].place);
}

/*
 * @routine 8F0BC5A8 TurretBossDraw
 * WHAT IT DOES: Draws the boss in the four views, runs the sound of his motor and throws up snow behind him.
 * HOW: The lower part is left out once it is gone; on tinted ground he is drawn in the two colours of the light. The
 *   motor is as loud as he is quick; it is silent while rider_flags has 0x10000 and while the race is paused. On the ground,
 *   when he is quicker than 0x40000, snow comes up on both sides by a width of chance, on the first two kinds of
 *   ground only.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossDraw(Player *rider) {
    Xform unused_turns[2];
    Vec3i side;
    Vec3i left;
    Vec3i right;
    Race *race;
    s32 tint;
    s32 speed;
    s32 i;
    s16 turn;

    race = SceneMemory();
    TurretBossPartsMake(rider);
    tint = rider->ground_tint >> 4;
    if (tint == 0) {
        if (rider->rider_flags & LOWER_GONE) {
            for (i = 0; i < 4; i++) {
                ModelRowShow(i, &RECORD(rider)->limbs[UPPER], 2);
            }
        } else {
            for (i = 0; i < 4; i++) {
                ModelRowShow(i, &RECORD(rider)->limbs[LOWER], 3);
            }
        }
    } else {
        if (rider->rider_flags & LOWER_GONE) {
            rider->upper_light_red = rider_shades[tint].lit_red;
            rider->upper_light_green = rider_shades[tint].lit_green;
            rider->upper_light_blue = rider_shades[tint].lit_blue;
            rider->upper_shade_red = rider_shades[tint].dark_red;
            rider->upper_shade_green = rider_shades[tint].dark_green;
            rider->upper_shade_blue = rider_shades[tint].dark_blue;
            for (i = 0; i < 4; i++) {
                LitModelShow(i, &RECORD(rider)->limbs[UPPER], 2);
            }
        } else {
            rider->body_light_red = rider_shades[tint].lit_red;
            rider->body_light_green = rider_shades[tint].lit_green;
            rider->body_light_blue = rider_shades[tint].lit_blue;
            rider->body_shade_red = rider_shades[tint].dark_red;
            rider->body_shade_green = rider_shades[tint].dark_green;
            rider->body_shade_blue = rider_shades[tint].dark_blue;
            for (i = 0; i < 4; i++) {
                LitModelShow(i, &RECORD(rider)->limbs[LOWER], 3);
            }
        }
    }
    if (race->paused != 0) {
        MusicStopChannel(rider->rider_number, 0);
    } else {
        if ((rider->rider_flags & 0x10000) == 0) {
            speed = SquareRootLong((s64)rider->speed_x * rider->speed_x + (s64)rider->speed_y * rider->speed_y + (s64)rider->speed_z * rider->speed_z) >> 12;
            if (speed > 0x80) {
                speed = 0x80;
            }
            SoundAtPitchedWithVolume(&rider->place_x, 1, 0.0f, 2, rider->rider_number, speed);
        } else {
            MusicStopChannel(rider->rider_number, 0);
        }
        if ((rider->rider_flags & IN_AIR) == 0) {
            if (SquareRootLong((s64)rider->speed_x * rider->speed_x + (s64)rider->speed_y * rider->speed_y + (s64)rider->speed_z * rider->speed_z) > 0x40000) {
                turn = DirectionOfLine(-rider->speed_x, -rider->speed_z);
                side.x = RandomNext() << 13;
                side.z = 0;
                side.y = 0;
                PointTurnY(&side, turn, &left);
                side.x = -RandomNext() << 13;
                PointTurnY(&side, turn, &right);
                left.x += rider->place_x;
                left.y += rider->place_y;
                left.z += rider->place_z;
                right.x += rider->place_x;
                right.y += rider->place_y;
                right.z += rider->place_z;
                switch (rider->ground_tint & 0xF) {
                case 0:
                case 1:
                    LongPuffsMake(&left, &right, VEC(rider->speed_x), 0);
                    break;
                case 2:
                    break;
                }
            }
        }
    }
}

/*
 * @routine 8F0BCA10 TurretBossShadow
 * WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
 * HOW: Nine points round him are each set to the height of the ground below them.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossShadow(Player *rider) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < 9; i++) {
        RECORD(rider)->shadow[i].x = rider->drawn_place_x + turret_boss_shadow_points[i].x;
        RECORD(rider)->shadow[i].z = rider->drawn_place_z + turret_boss_shadow_points[i].z;
        RECORD(rider)->shadow[i].y = GroundHeightGet(race->ground, GroundFindCell(rider, race->ground, rider->ground_cell, &RECORD(rider)->shadow[i]), &RECORD(rider)->shadow[i], 0x100000);
    }
    rider->shadow_is_new = 1;
    for (i = 0; i < 4; i++) {
        DrawAdd(i, 1, RiderShadowDraw, rider);
    }
}
