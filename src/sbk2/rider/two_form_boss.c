/* The boss of course 11. He has two forms: when his first strength is
 * used up he bursts into a smaller one that fights on. He is a rider like the
 * others, with twelve limbs of his own and fewer states. */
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
    SECOND_FORM = 0x400000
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

/* Which limb hangs on which. */
typedef struct Joint {
    /* 0x0 */ u8 limb;
    /* 0x1 */ u8 parent;   /* 0xFF for the rider himself */
} Joint;

enum { LIMBS = 12, HEAD = 5 };

/* the pose he takes is a u16 where he sets it */
#define POSE(rider) (*(u16 *)&(rider)->pose)

extern Xform identity_matrix;                      /* no turn, no move */
extern u16 frame_counter;                        /* counts the frames */
extern s32 second_pad_pressed;                        /* what the second pad's buttons just did */
extern Tint rider_shades[];                     /* the tints of the light on the ground */
extern Vec3i two_form_boss_touch_points[];                    /* where he can be touched besides his middle */
extern s32 (*two_form_boss_states[])(Player *rider);    /* his states */
extern Vec3i two_form_boss_middle_first;                      /* his middle, in the first form */
extern Vec3i two_form_boss_middle_second;                      /* and in the second */
extern s32 two_form_boss_starts[];                      /* where each rider starts, along x */
extern s32 (*two_form_boss_race_steps[])(Player *rider);    /* the steps of racing */
extern Vec3i two_form_boss_push;                      /* his push forward */
extern s32 (*two_form_boss_hits[])(Player *rider);    /* the kinds of hits */
extern Vec3i two_form_boss_shadow_first[18];                  /* the corners of his shadow: nine for the first form, nine for the second */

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
s32 RiderMoveRepeat(Player *rider, s32 pose);
s32 RiderMoveOnce(Player *rider, s32 pose);
void BoneMotionStart(s32 poses, s16 pose, s16 limb, Bone *bone);
Joint *MotionLinksFind(s32 poses, s16 pose);
s32 MotionBoneCount(s32 poses, s16 pose);
void BlastBoomMakeForOwner(Vec3i *at, s32 owner);
void BossPieceMake(Player *rider);
void BossRockMake(Player *rider);
void BackLightMake(Player *rider);
s32 ArcingShotThrow(s32 rider);
s32 RandomShotThrow(s32 rider);
void TwoFormBossLimbsMake(Player *rider);

/*
 * @routine 8C0BB2B0 TwoFormBossRun
 * WHAT IT DOES: Runs the boss for one frame.
 * HOW: Chooses his top speed by the distance to the first rider, so that he holds back when he is far ahead.
 *   The speed follows by 0x1000 up or 0x80 down a frame. A hit that waits puts him in the hit state. His states
 *   then run until one says it is done. At the end his limbs and the places others touch him at are made.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossRun(Player *rider) {
    Race *race;
    Xform tilt;
    Xform all;
    s32 distance;
    s32 change;

    race = SceneMemory();
    rider->speed_x = rider->place_x - rider->last_place_x;
    rider->speed_y = rider->place_y - rider->last_place_y;
    rider->speed_z = rider->place_z - rider->last_place_z;
    *VEC(rider->last_place_x) = *VEC(rider->place_x);
    distance = LengthOfLine(rider->place_x - race->riders->place_x, rider->place_y - race->riders->place_y, rider->place_z - race->riders->place_z);
    if (rider->rank == 0 && distance > 0xE00000) {
        if (rider->rider_flags & SECOND_FORM) {
            rider->top_speed_goal = RiderTopSpeed(0, 4) - 0x8000;
        } else if (distance > 0x8C00000) {
            rider->top_speed_goal = 0x70000;
        } else {
            rider->top_speed_goal = RiderTopSpeed(0, 0) - 0x8000;
        }
    } else {
        rider->top_speed_goal = RiderTopSpeed(0, 8) + 0x18000;
    }
    if (rider->top_speed_goal > 0x180000) {
        rider->top_speed_goal = 0x180000;
    }
    change = rider->top_speed_goal - rider->top_speed;
    if (change > 0x1000) {
        change = 0x1000;
    }
    if (change < -0x80) {
        change = -0x80;
    }
    rider->top_speed += change;
    rider->rider_flags &= ~0x40000;
    if (rider->rider_state != BOSS_BEATEN && rider->hit_kind != HIT_NONE) {
        if (rider->hit_kind == HIT_THROWN) {
            rider->rider_state = BOSS_HIT;
            rider->rider_state_kind = 0;
            rider->rider_state_step = 0;
            rider->rider_state_part = 0;
            if (rider->rider_flags & SECOND_FORM) {
                rider->rider_state_kind = 1;
            }
        }
    }
    rider->hit_kind = HIT_NONE;
    while (two_form_boss_states[rider->rider_state](rider) != 0) {
    }
    TurnZ(&RECORD(rider)->roll, rider->roll);
    TurnXY(&RECORD(rider)->slope, rider->pitch_angle, rider->board_tilt);
    TurnY(&RECORD(rider)->heading, rider->turn);
    XformJoin(&RECORD(rider)->roll, &RECORD(rider)->slope, &tilt);
    XformJoin(&tilt, &RECORD(rider)->heading, &all);
    all.t.x -= rider->drawn_place_x;
    all.t.y -= rider->drawn_place_y;
    all.t.z -= rider->drawn_place_z;
    if (rider->rider_flags & SECOND_FORM) {
        PointThroughXform(&two_form_boss_middle_second, &all, VEC(rider->body_middle_x));
    } else {
        PointThroughXform(&two_form_boss_middle_first, &all, VEC(rider->body_middle_x));
    }
    RECORD(rider)->touch_at = *VEC(rider->body_middle_x);
    TouchAddTarget(RECORD(rider)->touch);
    TwoFormBossLimbsMake(rider);
    if (rider->rider_flags & SECOND_FORM) {
        PointThroughXform(&two_form_boss_middle_second, &all, VEC(rider->first_ball_x));
    } else {
        PointThroughXform(&two_form_boss_touch_points[0], &RECORD(rider)->limbs[0].place, VEC(rider->first_ball_x));
        rider->first_ball_x -= rider->drawn_place_x;
        rider->first_ball_y -= rider->drawn_place_y;
        rider->first_ball_z -= rider->drawn_place_z;
        PointThroughXform(&two_form_boss_touch_points[1], &RECORD(rider)->limbs[2].place, VEC(rider->second_ball_x));
        rider->second_ball_x -= rider->drawn_place_x;
        rider->second_ball_y -= rider->drawn_place_y;
        rider->second_ball_z -= rider->drawn_place_z;
        PointThroughXform(&two_form_boss_touch_points[2], &RECORD(rider)->limbs[4].place, VEC(rider->third_ball_x));
        rider->third_ball_x -= rider->drawn_place_x;
        rider->third_ball_y -= rider->drawn_place_y;
        rider->third_ball_z -= rider->drawn_place_z;
    }
}

/*
 * @routine 8C0BB66C TwoFormBossSetUp
 * WHAT IT DOES: Puts the boss at the start of the course.
 * HOW: Takes his column from a table by his number and the row from the first piece of ground, clears his
 *   transforms, gives his 12 limbs their models and sets the first pose, his sizes and his strength of 10 hits.
 * Entry: the rider. Exit: 1, so that racing begins in the same frame.
 */
s32 TwoFormBossSetUp(Player *rider) {
    Race *race;
    Vec3i left;
    Vec3i right;
    s32 i;

    race = SceneMemory();
    RECORD(rider)->heading = identity_matrix;
    TurnY(&RECORD(rider)->heading, rider->turn);
    RECORD(rider)->slope = identity_matrix;
    RECORD(rider)->roll = identity_matrix;
    rider->place_x = two_form_boss_starts[rider->rider_number];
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
    rider->pose = 0;
    rider->limb_count = MotionBoneCount(rider->motions, 0);
    for (i = 0; i < rider->limb_count; i++) {
        BoneMotionStart(rider->motions, rider->pose, i, &RECORD(rider)->bones[i]);
    }
    rider->rider_state = BOSS_RACE;
    rider->rider_state_kind = 0;
    rider->first_ball_radius = 0x240000;
    rider->second_ball_radius = 0x11C000;
    rider->third_ball_radius = 0x11C000;
    rider->ball_count = 3;
    rider->target_place = (s32)&rider->place_x;
    rider->target_radius = 0x150000;
    rider->target_rider = rider->rider_number;
    if (rider->by_computer == 0) {
        ChaseCameraMake(rider->rider_number);
    }
    rider->stat_speed = race->riders->stat_speed - 0x10000;
    if (rider->course_ways != 0) {
        rider->own_ways = rider->course_ways + ((s32 *)rider->course_ways)[rider->rider_number];
    }
    rider->hits_left = 10;
    return 1;
}

/*
 * @routine 8C0BB8E0 TwoFormBossRace
 * WHAT IT DOES: Runs the boss's step while he races.
 * HOW: Waiting, racing or rolling out, by rider_state_kind.
 * Entry: the rider. Exit: 1 when his next state shall run at once.
 */
s32 TwoFormBossRace(Player *rider) {
    return two_form_boss_race_steps[rider->rider_state_kind](rider);
}

/*
 * @routine 8C0BB910 TwoFormBossChange
 * WHAT IT DOES: Gives the boss his second form.
 * HOW: The models of the second form follow the twelve of the first. He gets smaller and has two places less to be
 *   touched at.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossChange(Player *rider) {
    u8 *models;
    s32 i;

    for (i = 0; i < LIMBS; i++) {
        models = RiderListsFind(rider->body_kind, rider->body_dress);
        RECORD(rider)->limbs[i].model = models + i * 16 + LIMBS * 16;
    }
    rider->ball_radius = 0x100000;
    rider->first_ball_radius = 0x100000;
    rider->ball_count = 1;
    rider->rider_flags |= SECOND_FORM;
}

/*
 * @routine 8C0BB998 TwoFormBossWait
 * WHAT IT DOES: Keeps the boss at the start until the race begins.
 * HOW: Loses an eighth of his speed a frame, with his weight on; goes over to racing when the riders may go.
 * Entry: the rider. Exit: 1 when racing begins, else 0.
 */
s32 TwoFormBossWait(Player *rider) {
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
    if (rider->rider_flags & SECOND_FORM) {
        RiderMoveRepeat(rider, 2);
    } else {
        RiderMoveRepeat(rider, 0);
    }
    return 0;
}

/*
 * @routine 8C0BBA54 TwoFormBossRide
 * WHAT IT DOES: Lets the boss race and attack.
 * HOW: Turns by at most 0x38 a frame to the point he makes for. On the ground he drops all speed to the side and gets
 *   his push along his own axes; in the air he loses a 16th. His head follows the first rider. In the second form he
 *   drops rocks when his wait is over. In the first he shoots one way at a rider within 0xE00000 and another way at
 *   one further off; a near rider may get up to three more shots, 10 frames apart. A button of the second pad gives
 *   him the second form at once, a thing left over from testing.
 * Entry: the rider. Exit: 1 when another state shall run at once, else 0.
 */
s32 TwoFormBossRide(Player *rider) {
    Race *race;
    Xform slope;
    Vec3i own;
    Vec3i seen;
    s32 distance;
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
    if (second_pad_pressed & 0x20) {
        TwoFormBossChange(rider);
    }
    if (rider->rider_state_step == 0) {
        rider->rider_state_step++;
        if (race->frames < 30) {
            rider->state_wait = (RandomNext() >> 2) + 90;
        } else if (rider->rider_flags & SECOND_FORM) {
            rider->state_wait = RandomNext() & 0xF;
        } else {
            rider->state_wait = RandomNext() >> 1;
        }
        rider->step_sound_frame = 0;
    }
    rider->rider_flags |= 0x40000;
    ComputerAim(rider);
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
        PointTurn(&two_form_boss_push, &slope, &own);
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
    rider->speed_y -= 0x10000;
    RiderMove(rider);
    TwoFormBossLimbsMake(rider);
    PointSeenFrom(VEC(race->riders->place_x), &RECORD(rider)->limbs[HEAD].place, &seen);
    turn = DirectionOfLine(-seen.x, -seen.z) & 0x1FFF;
    if (turn >= 0x1000) {
        turn |= 0xE000;
    }
    if (turn > 0x80) {
        turn = 0x80;
    }
    if (turn < -0x80) {
        turn = -0x80;
    }
    rider->upper_turn += turn;
    if (rider->rider_flags & SECOND_FORM) {
        if (RiderMoveRepeat(rider, 3) != 0) {
            rider->step_sound_frame = 0;
        }
        rider->step_sound_frame++;
        if (rider->step_sound_frame == 4) {
            rider->step_sound_frame = 0;
            SoundAt(VEC(rider->place_x), 0x4B);
        }
        if (rider->state_wait == 0) {
            BossRockMake(rider);
            if (race->hard != 0) {
                rider->state_wait = (RandomNext() >> 1) + 30;
            } else {
                rider->state_wait = RandomNext() + 60;
            }
        } else {
            rider->state_wait--;
        }
    } else {
        if (RiderMoveRepeat(rider, 1) != 0) {
            rider->step_sound_frame = 0;
        }
        rider->step_sound_frame++;
        if (rider->step_sound_frame == 4 || rider->step_sound_frame == 12) {
            SoundAt(VEC(rider->place_x), 0x4A);
        }
        if (race->riders->hurt_flags == 0) {
            if (rider->state_wait == 0) {
                if (rider->rider_state_part != 0) {
                    if (rider->rider_state_step == 2) {
                        rider->rider_state_part--;
                        if (ArcingShotThrow(rider->rider_number) != 0) {
                            BackLightMake(rider);
                        }
                        if (rider->rider_state_part != 0) {
                            rider->state_wait = 10;
                        } else if (race->hard != 0) {
                            rider->state_wait = (RandomNext() & 0xF) + 8;
                        } else {
                            rider->state_wait = (RandomNext() >> 1) + 30;
                        }
                    } else {
                        rider->rider_state_part--;
                        if (RandomShotThrow(rider->rider_number) != 0) {
                            BackLightMake(rider);
                        }
                        if (rider->rider_state_part == 0) {
                            rider->state_wait = (RandomNext() >> 1) + 30;
                        } else {
                            rider->state_wait = 10;
                        }
                    }
                } else {
                    distance = LengthOfLine(rider->place_x - race->riders->place_x, rider->place_y - race->riders->place_y, rider->place_z - race->riders->place_z);
                    if (distance >= 0 && distance < 0xE00000) {
                        if (ArcingShotThrow(rider->rider_number) != 0) {
                            BackLightMake(rider);
                        }
                        rider->rider_state_part = RandomNext() & 3;
                        if (rider->rider_state_part != 0) {
                            rider->rider_state_step = 2;
                            rider->state_wait = 10;
                        } else if (race->hard != 0) {
                            rider->state_wait = (RandomNext() & 0xF) + 8;
                        } else {
                            rider->state_wait = (RandomNext() >> 1) + 60;
                        }
                    } else {
                        if (RandomShotThrow(rider->rider_number) != 0) {
                            BackLightMake(rider);
                        }
                        if (race->hard != 0) {
                            rider->state_wait = (RandomNext() & 0xF) + 8;
                        } else {
                            rider->state_wait = (RandomNext() >> 1) + 60;
                        }
                    }
                }
            } else {
                rider->state_wait--;
            }
        }
    }
    return 0;
}

/*
 * @routine 8C0BC008 TwoFormBossRollOut
 * WHAT IT DOES: Lets the boss roll out behind the goal.
 * HOW: Loses an eighth of his speed a frame, with his weight on.
 * Entry: the rider. Exit: 0.
 */
s32 TwoFormBossRollOut(Player *rider) {
    Vec3i unused;

    SceneMemory();
    rider->speed_x -= rider->speed_x / 8;
    rider->speed_z -= rider->speed_z / 8;
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    if (rider->rider_flags & SECOND_FORM) {
        RiderMoveRepeat(rider, 2);
    } else {
        RiderMoveRepeat(rider, 0);
    }
    return 0;
}

/*
 * @routine 8C0BC0A8 TwoFormBossHit
 * WHAT IT DOES: Runs the boss's step while a hit holds him.
 * HOW: One for each form, by rider_state_kind.
 * Entry: the rider. Exit: 1 when his next state shall run at once.
 */
s32 TwoFormBossHit(Player *rider) {
    return two_form_boss_hits[rider->rider_state_kind](rider);
}

/*
 * @routine 8C0BC0D8 TwoFormBossStagger
 * WHAT IT DOES: A hit in the first form: he staggers on, loses pieces and may burst into the second form.
 * HOW: The hit takes one of his 10 strengths. In frames 5 and 15 four pieces fly off. He steers and moves as when he
 *   races. When the pose has run out he races on; if his strength is gone 30 pieces fly and the second form begins
 *   with a strength of 3.
 * Entry: the rider. Exit: 0.
 */
s32 TwoFormBossStagger(Player *rider) {
    Xform slope;
    Vec3i own;
    Vec3i unused;
    s32 i;
    s16 turn;

    SceneMemory();
    if (rider->rider_state_step == 0) {
        POSE(rider) = 0xFFFF;
        rider->state_wait = 0;
        rider->rider_state_step++;
        if ((rider->rider_flags & FINISHED) == 0) {
            if (rider->hits_left != 0) {
                rider->hits_left--;
            }
            if (rider->hits_left == 0) {
                SoundAt(VEC(rider->place_x), 0x4C);
            }
        }
    }
    rider->state_wait++;
    if (rider->state_wait == 5 || rider->state_wait == 15) {
        BossPieceMake(rider);
        BossPieceMake(rider);
        BossPieceMake(rider);
        BossPieceMake(rider);
    }
    rider->hurt_flags = 0x200;
    ComputerAim(rider);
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
        PointTurn(&two_form_boss_push, &slope, &own);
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
    rider->speed_y -= 0x10000;
    RiderMove(rider);
    if (RiderMoveOnce(rider, 4) != 0) {
        rider->hurt_flags = 0;
        rider->rider_state = BOSS_RACE;
        rider->rider_state_kind = 1;
        rider->rider_state_step = 0;
        rider->rider_state_part = 0;
        if (rider->hits_left == 0) {
            for (i = 0; i < 30; i++) {
                BossPieceMake(rider);
            }
            own = *VEC(rider->place_x);
            own.y += 0x300000;
            BlastBoomMakeForOwner(&own, rider->rider_number);
            TwoFormBossChange(rider);
            rider->hits_left = 3;
            RiderMoveRepeat(rider, 2);
        }
    }
    return 0;
}

/*
 * @routine 8C0BC3B8 TwoFormBossThrown
 * WHAT IT DOES: A hit in the second form throws him up.
 * HOW: Goes straight up at 0x80000 and falls with his weight, dropping a rock every 16 frames. Back on the ground he
 *   races on, or is beaten if his strength is gone.
 * Entry: the rider. Exit: 0.
 */
s32 TwoFormBossThrown(Player *rider) {
    if (rider->rider_state_step == 0) {
        rider->rider_state_step++;
        rider->speed_y = 0x80000;
        if ((rider->rider_flags & FINISHED) == 0) {
            if (rider->hits_left != 0) {
                rider->hits_left--;
            }
        }
    }
    rider->hurt_flags = 0x200;
    rider->speed_x = 0;
    rider->speed_z = 0;
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    RiderMoveRepeat(rider, 5);
    if ((frame_counter & 0xF) == 0) {
        BossRockMake(rider);
    }
    if (rider->speed_y < 0 && (rider->rider_flags & IN_AIR) == 0) {
        rider->hurt_flags = 0;
        rider->rider_state = BOSS_RACE;
        rider->rider_state_kind = 1;
        rider->rider_state_step = 0;
        rider->rider_state_part = 0;
        if (rider->hits_left == 0) {
            rider->rider_flags |= BEATEN;
        }
    }
    return 0;
}

/*
 * @routine 8C0BC4AC TwoFormBossBeaten
 * WHAT IT DOES: The boss is beaten.
 * HOW: Falls down once and then keeps lying.
 * Entry: the rider. Exit: 0.
 */
s32 TwoFormBossBeaten(Player *rider) {
    Vec3i unused;

    SceneMemory();
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    if (rider->rider_state_step == 0) {
        if (RiderMoveOnce(rider, 6) != 0) {
            rider->rider_state_step++;
        }
    } else {
        RiderMoveRepeat(rider, 7);
    }
    return 0;
}

/*
 * @routine 8C0BC520 TwoFormBossPlaceSettle
 * WHAT IT DOES: Sets the boss's place against the course after all riders have moved.
 * HOW: Keeps the place he is drawn at, finds his piece of ground, lets the walls push him back and reads the surface and
 *   the light he is on.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossPlaceSettle(Player *rider) {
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
 * @routine 8C0BC61C TwoFormBossLimbsMake
 * WHAT IT DOES: Makes the places of the boss's limbs.
 * HOW: Goes down the list of joints of his pose: each limb's turn is taken on the limb it hangs on. Limbs that hang on
 *   the body itself are pressed flat while he is squashed. At the end his head is turned by upper_turn.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossLimbsMake(Player *rider) {
    Xform before;
    Xform flat;
    Joint *joints;
    s32 i;

    joints = MotionLinksFind(rider->motions, rider->pose);
    XformJoin(&RECORD(rider)->slope, &RECORD(rider)->heading, &RECORD(rider)->stance);
    XformJoin(&RECORD(rider)->roll, &RECORD(rider)->stance, &RECORD(rider)->whole);
    for (i = 0; i < rider->limb_count; i++) {
        if (joints[i].parent == 0xFF) {
            if (rider->hurt_flags & 0x10) {
                flat = identity_matrix;
                flat.m[1][1] = rider->squash_height;
                XformJoin(&RECORD(rider)->bones[joints[i].limb].place, &flat, &before);
                XformJoin(&before, &RECORD(rider)->whole, &RECORD(rider)->limbs[joints[i].limb].place);
            } else {
                XformJoin(&RECORD(rider)->bones[joints[i].limb].place, &RECORD(rider)->whole, &RECORD(rider)->limbs[joints[i].limb].place);
            }
        } else {
            XformJoin(&RECORD(rider)->bones[joints[i].limb].place, &RECORD(rider)->limbs[joints[i].parent].place, &RECORD(rider)->limbs[joints[i].limb].place);
        }
    }
    before = RECORD(rider)->limbs[HEAD].place;
    TurnY(&flat, rider->upper_turn);
    TurnJoin(&flat, &before, &RECORD(rider)->limbs[HEAD].place);
}

/*
 * @routine 8C0BC7A8 TwoFormBossDraw
 * WHAT IT DOES: Draws the boss in the four views.
 * HOW: Makes the limbs' places; when the ground gives him a tint he is drawn in its two colours.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossDraw(Player *rider) {
    Xform unused_turns[4];
    Vec3i unused_place;
    s32 tint;
    s32 i;

    SceneMemory();
    TwoFormBossLimbsMake(rider);
    tint = rider->ground_tint >> 4;
    if (tint == 0) {
        for (i = 0; i < 4; i++) {
            ModelRowShow(i, RECORD(rider)->limbs, rider->limb_count);
        }
    } else {
        rider->body_light_red = rider_shades[tint].lit_red;
        rider->body_light_green = rider_shades[tint].lit_green;
        rider->body_light_blue = rider_shades[tint].lit_blue;
        rider->body_shade_red = rider_shades[tint].dark_red;
        rider->body_shade_green = rider_shades[tint].dark_green;
        rider->body_shade_blue = rider_shades[tint].dark_blue;
        for (i = 0; i < 4; i++) {
            LitModelShow(i, RECORD(rider)->limbs, rider->limb_count);
        }
    }
}

/*
 * @routine 8C0BC89C TwoFormBossShadow
 * WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
 * HOW: Nine points round him are each set to the height of the ground below them; each form has its own nine.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossShadow(Player *rider) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < 9; i++) {
        if (rider->rider_flags & SECOND_FORM) {
            RECORD(rider)->shadow[i].x = rider->drawn_place_x + two_form_boss_shadow_first[i + 9].x;
            RECORD(rider)->shadow[i].z = rider->drawn_place_z + two_form_boss_shadow_first[i + 9].z;
        } else {
            RECORD(rider)->shadow[i].x = rider->drawn_place_x + two_form_boss_shadow_first[i].x;
            RECORD(rider)->shadow[i].z = rider->drawn_place_z + two_form_boss_shadow_first[i].z;
        }
        RECORD(rider)->shadow[i].y = GroundHeightGet(race->ground, GroundFindCell(rider, race->ground, rider->ground_cell, &RECORD(rider)->shadow[i]), &RECORD(rider)->shadow[i], 0x100000);
    }
    rider->shadow_is_new = 1;
    for (i = 0; i < 4; i++) {
        DrawAdd(i, 1, RiderShadowDraw, rider);
    }
}
