/* The boss who races on his own course: how he starts, chooses his speed,
 * hops after the racing line, takes hits and is drawn. He is a rider like the
 * others, with 17 limbs of his own and fewer states. */
#include "sbk2.h"

/* how a hit is told to him, in hit_kind */
enum { HIT_NONE = 0, HIT_THROWN = 0x3D, HIT_SQUASHED = 0x3E };

/* what he does, in rider_state */
enum { BOSS_START = 0, BOSS_RACE = 1, BOSS_HIT = 2, BOSS_AWAY = 3 };

enum { LIMBS = 17 };

/* transforms and places that lie in the rider's record */
#define TRANSFORM(rider, offset) ((Xform *)((u8 *)(rider) + (offset)))
#define PLACE(rider, offset) ((Vec3i *)((u8 *)(rider) + (offset)))
#define BODIES(rider) ((Body *)((u8 *)(rider) + 0x38))
#define BONES(rider) ((Bone *)((u8 *)(rider) + 0x488))
/* the pose he takes is a u16 where he sets it */
#define POSE(rider) (*(u16 *)&(rider)->pose)

/* A model that stands somewhere, as the course's drawing takes it. */
typedef struct Body {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *model;
    /* 0x24 */ void *shapes;    /* the model's file */
    /* 0x28 */ void *pictures;  /* its textures' file */
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;      /* made when it is first drawn in a frame */
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Body; /* 0x3C */

/* One limb's turn and its way there. */
typedef struct Bone {
    /* 0x00 */ u8 pad00[0x20];
    /* 0x20 */ Xform place;    /* from the limb it hangs on */
    /* 0x40 */ u8 pad40[8];
} Bone; /* 0x48 */

/* Which limb hangs on which. */
typedef struct Joint {
    /* 0x0 */ u8 limb;
    /* 0x1 */ u8 parent;   /* 0xFF for the rider himself */
} Joint;

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ s32 ground[5];
    /* 0x44 */ u8 pad44[4];
    /* 0x48 */ Vec3i *spots;     /* places on riders and course things */
    /* 0x4C */ u8 pad4C[4];
    /* 0x50 */ u32 frames;       /* since the race began */
    /* 0x54 */ u8 pad54[0x25];
    /* 0x79 */ u8 waiting;       /* 0 once the riders may go */
    /* 0x7A */ u8 pad7A[0xC];
    /* 0x86 */ u8 hard;          /* the boss is quicker and shoots more */
} Race;

typedef struct Squash {
    /* 0x0 */ s16 frames;
    /* 0x2 */ u16 height;    /* 0x2000 for his full one */
} Squash;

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

extern Xform identity_matrix;                      /* no turn, no move */
extern Tint rider_shades[];                     /* the tints of a rider under a spell */
extern s32 (*course_boss_states[])(Player *rider);    /* his states */
extern s32 course_boss_columns[];                      /* where each rider starts, along x */
extern s32 (*course_boss_race_steps[])(Player *rider);    /* the steps of racing */
extern s32 (*course_boss_hits[])(Player *rider);    /* the kinds of hits */
extern Squash course_boss_squash[];                   /* how he springs back up */
extern Vec3i course_boss_shadow[9];                   /* the corners of his shadow */

void ChaseCameraMake(s32 rider);
void BossBombMake(Player *rider);
void SoundAt(Vec3i *at, s32 sound);
s32 RiderTopSpeed(s32 first, s32 second);
u16 GroundFindCell(Player *rider, void *ground, u16 cell, Vec3i *at);
void TouchAddTarget(void *touch);
void BossLayOnGround(Player *rider);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
void GroundKindGet(void *ground, u16 cell, Vec3i *at, u8 *surface, u8 *tint);
s32 RiderMoveRepeat(Player *rider, s32 pose);
u8 *RiderListsFind(s16 body, s16 dress);
void BoneMotionStart(s32 poses, s16 pose, s16 limb, Bone *bone);
Joint *MotionLinksFind(s32 poses, s16 pose);
s32 MotionBoneCount(s32 poses, s16 pose);
s32 GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
void GroundCellEnds(void *ground, u16 cell, Vec3i *left, Vec3i *right);
void ModelRowShow(s32 view, Body *limbs, s32 count);
void LitModelShow(s32 view, Body *limbs, s32 count);
void TurnY(Xform *m, u16 turn);
void TurnZ(Xform *m, u16 turn);
void TurnXY(Xform *m, u16 pitch, u16 turn);
void XformJoin(Xform *first, Xform *then, Xform *out);
void PointThroughXform(Vec3i *in, Xform *m, Vec3i *out);
void PointTurn(Vec3i *in, Xform *m, Vec3i *out);
void PointTurnBack(Vec3i *in, Xform *m, Vec3i *out);
void TurnJoin(Xform *first, Xform *then, Xform *out);
s32 LengthOfLine(s32 x, s32 y, s32 z);
s16 DirectionBetween(s32 x, s32 z, s32 from_x, s32 from_z);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *work);
u8 RandomNext(void);
void RiderSetPart(Player *rider, s32 what);
void RiderMove(Player *rider);
void RiderShadowDraw();
void ComputerAim(Player *rider);

void CourseBossLimbsMake(Player *rider);

/*
 * @routine 880BB2B0 CourseBossRun
 * WHAT IT DOES: Runs the boss for one frame.
 * HOW: Chooses his top speed: full at the start of the course; after that by the distance to the first rider, so that he holds back when he is far ahead. Every coin or item in ghost_count takes a quarter off. The top speed follows by 0x100 up or 0x80 down a frame. A hit that waits puts him in a hit state. His states then run until one says it is done. At the end the matrices of his limbs and the places others touch him at are made.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossRun(Player *rider) {
    Race *race;
    Xform tilt;
    Xform all;
    s32 distance;
    s32 change;
    s32 i;

    race = SceneMemory();
    ComputerAim(rider);
    rider->speed_x = rider->place_x - rider->last_place_x;
    rider->speed_y = rider->place_y - rider->last_place_y;
    rider->speed_z = rider->place_z - rider->last_place_z;
    memcpy(&rider->last_place_x, &rider->place_x, sizeof(Vec3i));
    if (rider->ground_cell < 0x16) {
        rider->top_speed_goal = 0x180000;
    } else {
        distance = LengthOfLine(rider->place_x - race->riders->place_x, rider->place_y - race->riders->place_y, rider->place_z - race->riders->place_z);
        if (race->hard != 0) {
            if (rider->rank == 0 && distance > 0xE00000) {
                rider->top_speed_goal = RiderTopSpeed(0, 8) + 0x40000;
            } else {
                rider->top_speed_goal = 0x180000;
            }
        } else {
            if (rider->rank == 0 && distance > 0xE00000) {
                rider->top_speed_goal = RiderTopSpeed(0, 6) - 0x8000;
            } else {
                rider->top_speed_goal = RiderTopSpeed(0, 6) + 0x18000;
            }
        }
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
    if (rider->rider_state != BOSS_AWAY && rider->hit_kind != HIT_NONE) {
        switch (rider->hit_kind) {
        case HIT_SQUASHED:
            rider->rider_state = BOSS_HIT;
            rider->rider_state_kind = 0;
            rider->rider_state_step = 0;
            rider->rider_state_part = 0;
            break;
        case HIT_THROWN:
            rider->rider_state = BOSS_HIT;
            rider->rider_state_kind = 1;
            rider->rider_state_step = 0;
            rider->rider_state_part = 0;
            break;
        }
    }
    rider->hit_kind = HIT_NONE;
    while (course_boss_states[rider->rider_state](rider) != 0) {
    }
    TurnZ(TRANSFORM(rider, 0x9B0), rider->roll);
    TurnXY(TRANSFORM(rider, 0x990), rider->pitch_angle, rider->board_tilt);
    TurnY(TRANSFORM(rider, 0x970), rider->turn);
    XformJoin(TRANSFORM(rider, 0x9B0), TRANSFORM(rider, 0x990), &tilt);
    XformJoin(&tilt, TRANSFORM(rider, 0x970), &all);
    all.t.x -= rider->drawn_place_x;
    all.t.y -= rider->drawn_place_y;
    all.t.z -= rider->drawn_place_z;
    PointThroughXform(&race->spots[20], &all, (Vec3i *)&rider->body_middle_x);
    memcpy(PLACE(rider, 0xB58), &rider->body_middle_x, sizeof(Vec3i));
    TouchAddTarget(PLACE(rider, 0xB50));
    CourseBossLimbsMake(rider);
    PointThroughXform(&race->spots[21], TRANSFORM(rider, 0x38), (Vec3i *)&rider->first_ball_x);
    rider->first_ball_x -= rider->drawn_place_x;
    rider->first_ball_y -= rider->drawn_place_y;
    rider->first_ball_z -= rider->drawn_place_z;
    PointThroughXform(&race->spots[22], TRANSFORM(rider, 0x344), (Vec3i *)&rider->second_ball_x);
    rider->second_ball_x -= rider->drawn_place_x;
    rider->second_ball_y -= rider->drawn_place_y;
    rider->second_ball_z -= rider->drawn_place_z;
    PointThroughXform(&race->spots[23], TRANSFORM(rider, 0x380), (Vec3i *)&rider->third_ball_x);
    rider->third_ball_x -= rider->drawn_place_x;
    rider->third_ball_y -= rider->drawn_place_y;
    rider->third_ball_z -= rider->drawn_place_z;
    PointThroughXform(&race->spots[24], TRANSFORM(rider, 0x3BC), (Vec3i *)&rider->fourth_ball_x);
    rider->fourth_ball_x -= rider->drawn_place_x;
    rider->fourth_ball_y -= rider->drawn_place_y;
    rider->fourth_ball_z -= rider->drawn_place_z;
    PointThroughXform(&race->spots[25], TRANSFORM(rider, 0xEC), (Vec3i *)&rider->fifth_ball_x);
    rider->fifth_ball_x -= rider->drawn_place_x;
    rider->fifth_ball_y -= rider->drawn_place_y;
    rider->fifth_ball_z -= rider->drawn_place_z;
    PointThroughXform(&race->spots[26], TRANSFORM(rider, 0x1A0), (Vec3i *)&rider->sixth_ball_x);
    rider->sixth_ball_x -= rider->drawn_place_x;
    rider->sixth_ball_y -= rider->drawn_place_y;
    rider->sixth_ball_z -= rider->drawn_place_z;
}

/*
 * @routine 880BB754 CourseBossSetUp
 * WHAT IT DOES: Puts the boss at the start of the course.
 * HOW: Takes his column from a table by his number and the row from the first ground cell, clears his transforms, gives his 17 limbs their models, sets the first pose, his sizes and his weight.
 * Entry: the rider. Exit: 1, so that racing begins in the same frame.
 */
s32 CourseBossSetUp(Player *rider) {
    Race *race;
    Vec3i left;
    Vec3i right;
    s32 i;

    race = SceneMemory();
    memcpy(TRANSFORM(rider, 0x970), &identity_matrix, sizeof(Xform));
    TurnY(TRANSFORM(rider, 0x970), rider->turn);
    memcpy(TRANSFORM(rider, 0x990), &identity_matrix, sizeof(Xform));
    memcpy(TRANSFORM(rider, 0x9B0), &identity_matrix, sizeof(Xform));
    rider->place_x = course_boss_columns[rider->rider_number];
    GroundCellEnds(race->ground, 0, &left, &right);
    rider->place_z = left.z + 0x200000;
    rider->ground_cell = GroundFindCell(rider, race->ground, 0, (Vec3i *)&rider->place_x);
    rider->place_y = GroundHeightGet(race->ground, rider->ground_cell, (Vec3i *)&rider->place_x, 0x100000);
    memcpy(&rider->last_place_x, &rider->place_x, sizeof(Vec3i));
    rider->speed_x = 0;
    rider->speed_y = 0;
    rider->speed_z = 0;
    rider->turn = 0x1000;
    for (i = 0; i < LIMBS; i++) {
        BODIES(rider)[i].place = identity_matrix;
        BODIES(rider)[i].shapes = (void *)rider->body_shapes;
        BODIES(rider)[i].pictures = (void *)rider->body_pictures;
        BODIES(rider)[i].more_pictures = 0;
        BODIES(rider)[i].model = RiderListsFind(rider->body_kind, rider->body_dress) + i * 16;
    }
    rider->pose = 0;
    rider->limb_count = MotionBoneCount(rider->motions, 0);
    for (i = 0; i < rider->limb_count; i++) {
        BoneMotionStart(rider->motions, rider->pose, i, &BONES(rider)[i]);
    }
    rider->rider_state = BOSS_RACE;
    rider->rider_state_kind = 0;
    rider->ball_radius = 0xA0000;
    rider->first_ball_radius = 0x240000;
    rider->second_ball_radius = 0x174000;
    rider->third_ball_radius = 0xDC000;
    rider->fourth_ball_radius = 0xDC000;
    rider->fifth_ball_radius = 0x148000;
    rider->sixth_ball_radius = 0x148000;
    rider->ball_count = 6;
    rider->target_place = (s32)&rider->place_x;
    rider->target_radius = 0x15E000;
    rider->target_rider = rider->rider_number;
    if (rider->by_computer == 0) {
        ChaseCameraMake(rider->rider_number);
    }
    rider->stat_speed = race->riders->stat_speed - 0x10000;
    if (rider->course_ways != 0) {
        rider->own_ways = rider->course_ways + ((s32 *)rider->course_ways)[rider->rider_number];
    }
    return 1;
}

/*
 * @routine 880BB9E8 CourseBossRace
 * WHAT IT DOES: Runs the boss's step while he races.
 * HOW: Waiting, racing or rolling out, by rider_state_kind.
 * Entry: the rider. Exit: 1 when his next state shall run at once.
 */
s32 CourseBossRace(Player *rider) {
    return course_boss_race_steps[rider->rider_state_kind](rider);
}

/*
 * @routine 880BBA18 CourseBossWait
 * WHAT IT DOES: Keeps the boss at the start until the race begins.
 * HOW: Loses an eighth of his speed a frame, with his weight on; goes over to racing when the riders may go.
 * Entry: the rider. Exit: 1 when racing begins, else 0.
 */
s32 CourseBossWait(Player *rider) {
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
    RiderMoveRepeat(rider, 0);
    return 0;
}

/*
 * @routine 880BBAB8 CourseBossRide
 * WHAT IT DOES: Lets the boss race.
 * HOW: Turns by at most 0x38 a frame to the point he makes for. On the ground he drops all speed to the side, as his own axes show it, and gets his push from a place of the course's list; in the air he loses a 16th. His weight is 0x10000 a frame. He is heard twice in each round of his pose, and shoots when his wait is over, more often when the race is hard.
 * Entry: the rider. Exit: 1 when he goes over to rolling out, else 0.
 */
s32 CourseBossRide(Player *rider) {
    Race *race;
    Xform slope;
    Vec3i own;
    s16 turn;

    race = SceneMemory();
    if (rider->goal_place != 0) {
        RiderSetPart(rider, 2);
        return 1;
    }
    rider->rider_flags |= 0x40000;
    if (rider->rider_state_step == 0) {
        if (race->frames < 30) {
            rider->state_wait = (RandomNext() >> 2) + 90;
        } else {
            rider->state_wait += RandomNext() >> 1;
        }
        rider->step_sound_frame = 0;
        POSE(rider) = 0xFFFF;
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
    if ((rider->rider_flags & 1) == 0) {
        TurnY(TRANSFORM(rider, 0x970), rider->turn);
        TurnJoin(TRANSFORM(rider, 0x990), TRANSFORM(rider, 0x970), &slope);
        PointTurnBack((Vec3i *)&rider->speed_x, &slope, &own);
        own.x = 0;
        PointTurn(&own, &slope, (Vec3i *)&rider->speed_x);
        PointTurn(&race->spots[27], &slope, &own);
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
    if (RiderMoveRepeat(rider, 1) != 0) {
        rider->step_sound_frame = 0;
    }
    rider->step_sound_frame++;
    if (rider->step_sound_frame == 4 || rider->step_sound_frame == 12) {
        SoundAt((Vec3i *)&rider->place_x, 0x49);
    }
    if (rider->state_wait == 0) {
        BossBombMake(rider);
        if (race->hard != 0) {
            rider->state_wait += (RandomNext() >> 4) + 15;
        } else {
            rider->state_wait += (RandomNext() >> 2) + 15;
        }
    } else {
        rider->state_wait--;
    }
    return 0;
}

/*
 * @routine 880BBD98 CourseBossRollOut
 * WHAT IT DOES: Lets the boss roll out behind the goal.
 * HOW: Loses an eighth of his speed a frame, with his weight on.
 * Entry: the rider. Exit: 0.
 */
s32 CourseBossRollOut(Player *rider) {
    Vec3i unused;

    SceneMemory();
    rider->speed_x -= rider->speed_x / 8;
    rider->speed_z -= rider->speed_z / 8;
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    RiderMoveRepeat(rider, 0);
    return 0;
}

/*
 * @routine 880BBE1C CourseBossHit
 * WHAT IT DOES: Runs the boss's step while a hit holds him.
 * HOW: Squashed or thrown, by rider_state_kind.
 * Entry: the rider. Exit: 1 when his next state shall run at once.
 */
s32 CourseBossHit(Player *rider) {
    return course_boss_hits[rider->rider_state_kind](rider);
}

/*
 * @routine 880BBE4C CourseBossSquashed
 * WHAT IT DOES: Holds the boss while he is squashed flat.
 * HOW: Stands still for 60 frames at a 16th of his height and comes up to half of it in three steps. Then he races on.
 * Entry: the rider. Exit: 0.
 */
s32 CourseBossSquashed(Player *rider) {
    if (rider->rider_state_step == 0) {
        rider->rider_state_step++;
        rider->state_wait = 1;
        if (rider->speed_y > 0) {
            rider->speed_y = 0;
        }
        SoundAt((Vec3i *)&rider->place_x, 0x21);
    }
    rider->state_wait--;
    if (rider->state_wait == 0) {
        rider->state_wait = course_boss_squash[rider->rider_state_part].frames;
        rider->squash_height = course_boss_squash[rider->rider_state_part].height;
        rider->rider_state_part++;
    }
    rider->hurt_flags = 0x10;
    rider->speed_x = 0;
    rider->speed_z = 0;
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    if (rider->state_wait == -1) {
        rider->hurt_flags = 0;
        rider->rider_state = 1;
        rider->rider_state_kind = 1;
        rider->rider_state_step = 0;
        rider->rider_state_part = 0;
    }
    return 0;
}

/*
 * @routine 880BBF3C CourseBossThrown
 * WHAT IT DOES: Throws the boss up after a hit.
 * HOW: Goes straight up at 0x80000 and falls with his weight; when he is on the ground again he races on.
 * Entry: the rider. Exit: 0.
 */
s32 CourseBossThrown(Player *rider) {
    if (rider->rider_state_step == 0) {
        POSE(rider) = 0xFFFF;
        rider->speed_y = 0x80000;
        rider->rider_state_step++;
        SoundAt((Vec3i *)&rider->place_x, 0x21);
    }
    rider->hurt_flags = 0x200;
    rider->speed_x = 0;
    rider->speed_z = 0;
    rider->speed_y -= 0x8000;
    RiderMove(rider);
    RiderMoveRepeat(rider, 2);
    if ((rider->rider_flags & 1) == 0) {
        rider->hurt_flags = 0;
        rider->rider_state = 1;
        rider->rider_state_kind = 1;
        rider->rider_state_step = 0;
        rider->rider_state_part = 0;
    }
    return 0;
}

/*
 * @routine 880BBFEC CourseBossPlaceSettle
 * WHAT IT DOES: Sets the boss's place against the course after all riders have moved.
 * HOW: Keeps the place he is drawn at, finds his ground cell, lets the walls push him back and reads the surface and the light he is on.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossPlaceSettle(Player *rider) {
    Race *race;
    Xform unused_turn;
    Vec3i push;
    Xform unused_tilt;

    race = SceneMemory();
    memcpy(&rider->drawn_place_x, &rider->place_x, sizeof(Vec3i));
    rider->ground_cell = GroundFindCell(rider, race->ground, rider->ground_cell, (Vec3i *)&rider->place_x);
    GroundWallsPush(race->ground, rider->ground_cell, (Vec3i *)&rider->place_x, 0x187000, &push);
    rider->place_x += push.x;
    rider->place_z += push.z;
    BossLayOnGround(rider);
    if (rider->rider_flags & 0x10000) {
        rider->ground_kind = 0;
    } else {
        GroundKindGet(race->ground, rider->ground_cell, (Vec3i *)&rider->place_x, &rider->ground_kind, &rider->ground_tint);
        rider->ground_echo = rider->ground_kind >> 4;
        rider->ground_kind &= 0xF;
    }
}

/*
 * @routine 880BC0E8 CourseBossLimbsMake
 * WHAT IT DOES: Makes the matrices of the boss's limbs.
 * HOW: Goes down the list of joints of his pose: each limb's turn is taken on the limb it hangs on. Limbs that hang on the body itself are pressed flat while he is squashed.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossLimbsMake(Player *rider) {
    Xform flat_limb;
    Xform flat;
    Joint *joints;
    s32 i;

    joints = MotionLinksFind(rider->motions, rider->pose);
    XformJoin(TRANSFORM(rider, 0x990), TRANSFORM(rider, 0x970), TRANSFORM(rider, 0x9F0));
    XformJoin(TRANSFORM(rider, 0x9B0), TRANSFORM(rider, 0x9F0), TRANSFORM(rider, 0x950));
    for (i = 0; i < rider->limb_count; i++) {
        if (joints[i].parent == 0xFF) {
            if (rider->hurt_flags & 0x10) {
                flat = identity_matrix;
                flat.m[1][1] = rider->squash_height;
                XformJoin(&BONES(rider)[joints[i].limb].place, &flat, &flat_limb);
                XformJoin(&flat_limb, TRANSFORM(rider, 0x950), &BODIES(rider)[joints[i].limb].place);
            } else {
                XformJoin(&BONES(rider)[joints[i].limb].place, TRANSFORM(rider, 0x950), &BODIES(rider)[joints[i].limb].place);
            }
        } else {
            XformJoin(&BONES(rider)[joints[i].limb].place, &BODIES(rider)[joints[i].parent].place, &BODIES(rider)[joints[i].limb].place);
        }
    }
}

/*
 * @routine 880BC23C CourseBossDraw
 * WHAT IT DOES: Draws the boss in the four views.
 * HOW: Makes the limbs' matrices; when the ground gives him a tint he is drawn in its two colours.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossDraw(Player *rider) {
    Xform unused_turns[4];
    Vec3i unused_place;
    s32 tint;
    s32 i;

    SceneMemory();
    CourseBossLimbsMake(rider);
    tint = rider->ground_tint >> 4;
    if (tint == 0) {
        for (i = 0; i < 4; i++) {
            ModelRowShow(i, BODIES(rider), rider->limb_count);
        }
    } else {
        rider->body_light_red = rider_shades[tint].lit_red;
        rider->body_light_green = rider_shades[tint].lit_green;
        rider->body_light_blue = rider_shades[tint].lit_blue;
        rider->body_shade_red = rider_shades[tint].dark_red;
        rider->body_shade_green = rider_shades[tint].dark_green;
        rider->body_shade_blue = rider_shades[tint].dark_blue;
        for (i = 0; i < 4; i++) {
            LitModelShow(i, BODIES(rider), rider->limb_count);
        }
    }
}

/*
 * @routine 880BC330 CourseBossShadow
 * WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
 * HOW: Nine points round him are each set to the height of the ground below them.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossShadow(Player *rider) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < 9; i++) {
        ((Vec3i *)&rider->shadow_points)[i].x = rider->drawn_place_x + course_boss_shadow[i].x;
        ((Vec3i *)&rider->shadow_points)[i].z = rider->drawn_place_z + course_boss_shadow[i].z;
        ((Vec3i *)&rider->shadow_points)[i].y = GroundHeightGet(race->ground, GroundFindCell(rider, race->ground, rider->ground_cell, &((Vec3i *)&rider->shadow_points)[i]), &((Vec3i *)&rider->shadow_points)[i], 0x100000);
    }
    rider->shadow_is_new = 1;
    for (i = 0; i < 4; i++) {
        DrawAdd(i, 1, RiderShadowDraw, rider);
    }
}
