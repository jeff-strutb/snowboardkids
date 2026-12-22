/* The boss who races on his own course: how he starts, chooses his speed,
 * hops after the racing line, takes hits and is drawn. He is a rider like the
 * others, with 17 limbs of his own and fewer states. */
#include "ride.h"

/* what he does, in rider_state */
enum { BOSS_START = 0, BOSS_RACE = 1, BOSS_HIT = 2, BOSS_AWAY = 3 };
/* rider_state_kind while he races, */
enum { RACE_WAIT = 0, RACE_RIDE = 1, RACE_ROLL_OUT = 2 };
/* and while a hit holds him */
enum { HELD_SQUASHED = 0, HELD_THROWN = 1 };

enum { LIMBS = 17 };
enum { SOUND_STEP = 0x49, SOUND_HIT = 0x21 };

#define WEIGHT 0x8000

typedef struct Squash {
    /* 0x0 */ s16 steps;
    /* 0x2 */ u16 height;    /* 0x2000 for his full one */
} Squash;

extern s32 (*course_boss_states[])(Player *rider);    /* his states */
extern s32 course_boss_columns[];                      /* where each rider starts, along x */
extern s32 (*course_boss_race_steps[])(Player *rider);    /* the steps of racing */
extern s32 (*course_boss_hits[])(Player *rider);    /* the kinds of hits */
extern Squash course_boss_squash[];                   /* how he springs back up */
extern Vec3i course_boss_shadow[SHADOW_POINTS];       /* the corners of his shadow */

/* the part each of his balls goes with, from SPOT_BOSS_BALLS + 1 on */
static const u8 ball_parts[BOSS_BALLS] = { 0, 13, 14, 15, 3, 6 };

/*
 * @routine 880BB2B0 CourseBossRun
 * WHAT IT DOES: Runs the boss for one tick.
 * HOW: Chooses his top speed: full at the start of the course; after that by the distance to the first rider, so that he holds back when he is far ahead. Every coin or item in ghost_count takes a quarter off. The top speed follows by 0x100 up or 0x80 down a step. A hit that waits puts him in a hit state at the next whole step. His states then run until one says it is done. At the end the matrices of his limbs and the places others touch him at are made.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossRun(Player *rider) {
    Race *race;
    Xform all;
    s32 distance;
    s32 speed;
    s32 i;

    race = SceneMemory();
    ComputerAim(rider);
    BossSpeedRead(rider);
    speed = 0x180000;
    if (rider->ground_cell >= 0x16) {
        distance = LengthOfLine(rider->place.x - race->riders->place.x, rider->place.y - race->riders->place.y, rider->place.z - race->riders->place.z);
        if (race->again != 0) {
            if (rider->rank == 0 && distance > 0xE00000) {
                speed = RiderTopSpeed(0, 8) + 0x40000;
            }
        } else if (rider->rank == 0 && distance > 0xE00000) {
            speed = RiderTopSpeed(0, 6) - 0x8000;
        } else {
            speed = RiderTopSpeed(0, 6) + 0x18000;
        }
    }
    BossTopSpeedSet(rider, speed, rider->ghost_count, 0x100);
    rider->rider_flags &= ~STRIKES;
    if (TickWhole()) {
        if (rider->rider_state != BOSS_AWAY) {
            switch (rider->hit_kind) {
            case BLOW_FLATTENED:
                BossGoTo(rider, BOSS_HIT, HELD_SQUASHED);
                break;
            case BLOW_BLOWN_AWAY:
                BossGoTo(rider, BOSS_HIT, HELD_THROWN);
                break;
            }
        }
        rider->hit_kind = BLOW_NONE;
    }
    while (course_boss_states[rider->rider_state](rider) != 0) {
    }
    BossTurnsMake(rider, &race->spots[SPOT_BOSS_BALLS], &all);
    CourseBossLimbsMake(rider);
    for (i = 0; i < BOSS_BALLS; i++) {
        BossBallPlace(rider, i, &race->spots[SPOT_BOSS_BALLS + 1 + i], ball_parts[i]);
    }
}

/*
 * @routine 880BB754 CourseBossSetUp
 * WHAT IT DOES: Puts the boss at the start of the course.
 * HOW: Takes his column from a table by his number and the row from the first ground cell, clears his transforms, gives his 17 limbs their models, sets the first pose, his sizes and his weight.
 * Entry: the rider. Exit: 1, so that racing begins in the same tick.
 */
s32 CourseBossSetUp(Player *rider) {
    Race *race;
    s32 i;

    race = SceneMemory();
    BossPutAtStart(rider, course_boss_columns[rider->rider_number], LIMBS);
    rider->pose = 0;
    rider->limb_count = MotionBoneCount(rider->motions, 0);
    for (i = 0; i < rider->limb_count; i++) {
        BoneMotionStart(rider->motions, rider->pose, i, &rider->bones[i]);
    }
    rider->rider_state = BOSS_RACE;
    rider->rider_state_kind = RACE_WAIT;
    rider->ball_radius = 0xA0000;
    rider->ball_radii[0] = 0x240000;
    rider->ball_radii[1] = 0x174000;
    rider->ball_radii[2] = 0xDC000;
    rider->ball_radii[3] = 0xDC000;
    rider->ball_radii[4] = 0x148000;
    rider->ball_radii[5] = 0x148000;
    rider->ball_count = 6;
    rider->target.at = &rider->place;
    rider->target.radius = 0x15E000;
    rider->target.rider = rider->rider_number;
    if (rider->by_computer == 0) {
        ChaseCameraMake(rider->rider_number);
    }
    rider->stat_speed = race->riders->stat_speed - 0x10000;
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
 * HOW: Loses an eighth of his speed a step, with his weight on; goes over to racing when the riders may go.
 * Entry: the rider. Exit: 1 when racing begins, else 0.
 */
s32 CourseBossWait(Player *rider) {
    Race *race;

    race = SceneMemory();
    if (TickWhole() && race->waiting == 0) {
        RiderSetPart(rider, RACE_RIDE);
        return 1;
    }
    BossRollOn(rider);
    RiderMoveRepeat(rider, 0);
    return 0;
}

/*
 * @routine 880BBAB8 CourseBossRide
 * WHAT IT DOES: Lets the boss race.
 * HOW: Turns by at most 0x38 a step to the point he makes for. On the ground he drops all speed to the side, as his own axes show it, and gets his push from a place of the course's list; in the air he loses a 16th. His weight is 0x10000 a step. He is heard twice in each round of his pose, and shoots when his wait is over, more often when he is raced again.
 * Entry: the rider. Exit: 1 when he goes over to rolling out, else 0.
 */
s32 CourseBossRide(Player *rider) {
    Race *race;
    s32 round_over;

    race = SceneMemory();
    if (TickWhole()) {
        if (rider->goal_place != 0) {
            RiderSetPart(rider, RACE_ROLL_OUT);
            return 1;
        }
        if (rider->rider_state_step == 0) {
            if (race->frame < 30) {
                rider->state_wait = (RandomNext() >> 2) + 90;
            } else {
                rider->state_wait += RandomNext() >> 1;
            }
            rider->boss_time = 0;
            rider->pose = NEW_POSE;
            rider->rider_state_step++;
        }
    }
    rider->rider_flags |= STRIKES;
    BossRideOn(rider, &race->spots[SPOT_BOSS_JUMP], 0x10000);
    round_over = RiderMoveRepeat(rider, 1);
    if (!TickLast()) {
        return 0;
    }
    if (round_over) {
        rider->boss_time = 0;
    }
    rider->boss_time++;
    if (rider->boss_time == 4 || rider->boss_time == 12) {
        SoundAt(&rider->place, SOUND_STEP);
    }
    if (rider->state_wait == 0) {
        BossBombMake(rider);
        if (race->again != 0) {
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
 * HOW: Loses an eighth of his speed a step, with his weight on.
 * Entry: the rider. Exit: 0.
 */
s32 CourseBossRollOut(Player *rider) {
    BossRollOn(rider);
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
 * HOW: Stands still for 60 steps at a 16th of his height and comes up to half of it by the table. Then he races on.
 * Entry: the rider. Exit: 0.
 */
s32 CourseBossSquashed(Player *rider) {
    if (TickWhole()) {
        if (rider->rider_state_step == 0) {
            rider->rider_state_step++;
            rider->state_wait = 1;
            if (rider->speed.y > 0) {
                rider->speed.y = 0;
            }
            SoundAt(&rider->place, SOUND_HIT);
        }
        rider->state_wait--;
        if (rider->state_wait == 0) {
            rider->state_wait = course_boss_squash[rider->rider_state_part].steps;
            rider->squash_height = course_boss_squash[rider->rider_state_part].height;
            rider->rider_state_part++;
        }
    }
    rider->hurt_flags = HURT_FLAT;
    rider->speed.x = 0;
    rider->speed.z = 0;
    rider->speed.y -= TickPart(WEIGHT);
    RiderMove(rider);
    if (TickLast() && rider->state_wait == -1) {
        rider->hurt_flags = 0;
        BossGoTo(rider, BOSS_RACE, RACE_RIDE);
    }
    return 0;
}

/*
 * @routine 880BBF3C CourseBossThrown
 * WHAT IT DOES: Throws the boss up after a hit.
 * HOW: Goes straight up at 0x80000 and falls with his weight; when he is on the ground again he races on. Whether he is counts as it was before the step: hit on the ground he
 *   makes one small hop.
 * Entry: the rider. Exit: 0.
 */
s32 CourseBossThrown(Player *rider) {
    if (TickWhole()) {
        if (rider->rider_state_step == 0) {
            rider->pose = NEW_POSE;
            rider->speed.y = 0x80000 - FallLead(WEIGHT);
            rider->rider_state_step++;
            SoundAt(&rider->place, SOUND_HIT);
        }
        rider->rider_state_part = !(rider->rider_flags & AIRBORNE);
    }
    rider->hurt_flags = HURT_BLOWN;
    rider->speed.x = 0;
    rider->speed.z = 0;
    rider->speed.y -= TickPart(WEIGHT);
    RiderMove(rider);
    RiderMoveRepeat(rider, 2);
    if (TickLast() && rider->rider_state_part) {
        rider->hurt_flags = 0;
        BossGoTo(rider, BOSS_RACE, RACE_RIDE);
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
    BossSettle(rider);
}

/*
 * @routine 880BC0E8 CourseBossLimbsMake
 * WHAT IT DOES: Makes the matrices of the boss's limbs.
 * HOW: Goes down the list of joints of his pose: each limb's turn is taken on the limb it hangs on. Limbs that hang on the body itself are pressed flat while he is squashed.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossLimbsMake(Player *rider) {
    BossBodyMake(rider);
}

/*
 * @routine 880BC23C CourseBossDraw
 * WHAT IT DOES: Draws the boss in the four views.
 * HOW: Makes the limbs' matrices; when the ground gives him a tint he is drawn in its two colours.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossDraw(Player *rider) {
    CourseBossLimbsMake(rider);
    BossPartsShow(rider, 0, rider->limb_count);
}

/*
 * @routine 880BC330 CourseBossShadow
 * WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
 * HOW: Nine points round him are each set to the height of the ground below them.
 * Entry: the rider. Exit: nothing.
 */
void CourseBossShadow(Player *rider) {
    BossShadowPlace(rider, course_boss_shadow);
}
