/* The boss of course 3. He rides in a vehicle of three parts whose
 * upper part turns to the first rider and shoots. When he is beaten the lower
 * part bursts and the rest drops down. */
#include "ride.h"

/* what he does, in rider_state */
enum { BOSS_START = 0, BOSS_RACE = 1, BOSS_HIT = 2, BOSS_BEATEN = 3 };
/* rider_state_kind while he races, */
enum { RACE_WAIT = 0, RACE_RIDE = 1, RACE_ROLL_OUT = 2 };
/* and while a hit holds him */
enum { HELD_SQUASHED = 0, HELD_THROWN = 1 };
/* rider_state_part while he rides: how he shoots */
enum { GUN_AIMS = 0, GUN_LEFT = 1, GUN_BACK = 2, GUN_RIGHT = 3, GUN_ROUND = 5 };

enum { LOWER_GONE = 0x200000 };     /* rider_flags */

enum { LIMBS = 3, LOWER = 0, UPPER = 1, TOP = 2 };

#define WEIGHT 0x8000
#define TURRET_TURN 0x100   /* the upper part goes round by this in a step */
#define PITCH_MOST 0x200

typedef struct Squash {
    /* 0x0 */ s16 steps;
    /* 0x2 */ u16 height;    /* 0x2000 for his full one */
} Squash;

extern Xform identity_matrix;                      /* no turn, no move */
extern s8 pads_stick_y[4];                      /* the pads' sticks, up and down */
extern s8 pads_stick_x[4];                      /* left and right */
extern s32 pads_held[4];                        /* the pads' buttons */
extern s32 pads_pressed[4];                     /* the buttons just pressed */
extern s32 (*turret_boss_states[])(Player *rider);    /* his states */
extern Vec3i turret_boss_middle;                      /* his middle */
extern Vec3i turret_boss_touch_points[];                    /* where else he can be touched */
extern s32 turret_boss_starts[];                      /* where each rider starts, along x */
extern s32 (*turret_boss_race_steps[])(Player *rider);    /* the steps of racing */
extern Vec3i turret_boss_push;                      /* his push forward */
extern s32 (*turret_boss_hits[])(Player *rider);    /* the kinds of hits */
extern Squash turret_boss_spring_back[];                   /* how he springs back up */
extern Vec3i turret_boss_drops[];                    /* how far he drops, and where the five bursts are */
extern Vec3i turret_boss_shadow_points[SHADOW_POINTS];       /* the corners of his shadow */

/* A hit takes one of his strengths, unless the race is over. */
static void TurretBossWeaken(Player *rider) {
    if (!(rider->rider_flags & AT_GOAL) && rider->boss_health != 0) {
        rider->boss_health--;
    }
}

/* A hit is over: he races on, or is beaten if his strength is gone. */
static void TurretBossGoOn(Player *rider) {
    rider->hurt_flags = 0;
    BossGoTo(rider, BOSS_RACE, RACE_RIDE);
    rider->step_place.y = 0;
    if (rider->boss_health == 0) {
        rider->rider_flags |= KNOCKED_OUT;
    }
}

/*
 * @routine 8F0BB2B0 TurretBossRun
 * WHAT IT DOES: Runs the boss for one tick.
 * HOW: A player may ride him; then stick and buttons are read here. Chooses his top speed by the distance to the first
 *   rider, so that he holds back when he is far ahead; every ghost that hangs on to him takes a quarter off. The speed
 *   follows by 0x100 up or 0x80 down a step. A hit that waits puts him in the hit state at the next whole
 *   step. His states then run until one
 *   says it is done. At the end his parts and the places others touch him at are made.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossRun(Player *rider) {
    Race *race;
    Xform all;
    s32 distance;
    s32 speed;

    race = SceneMemory();
    if (rider->by_computer != 0) {
        ComputerAim(rider);
    } else {
        rider->stick_across = pads_stick_x[rider->rider_number] / 4;
        rider->stick_along = pads_stick_y[rider->rider_number] / 4;
        if (TickWhole()) {
            rider->buttons_last = rider->buttons_held;
        }
        rider->buttons_held = pads_held[rider->rider_number];
        rider->buttons_pressed = 0;
        if (TickWhole()) {
            rider->buttons_pressed = rider->buttons_held & ~rider->buttons_last;
            if (tick_rate != 1) {
                /* what was pressed and let go again between two steps */
                rider->buttons_pressed |= pads_pressed[rider->rider_number];
            }
        }
    }
    BossSpeedRead(rider);
    distance = LengthOfLine(rider->place.x - race->riders->place.x, rider->place.y - race->riders->place.y, rider->place.z - race->riders->place.z);
    if (rider->rank == 0 && distance > 0x1000000) {
        speed = RiderTopSpeed(0, 0) - 0x40000;
    } else {
        speed = RiderTopSpeed(0, 0) + 0x180000;
    }
    BossTopSpeedSet(rider, speed, rider->ghost_count, 0x100);
    rider->rider_flags &= ~STRIKES;
    if (TickWhole()) {
        if (rider->rider_state != BOSS_BEATEN) {
            switch (rider->hit_kind) {
            case BLOW_FLATTENED:
                BossGoTo(rider, BOSS_HIT, HELD_SQUASHED);
                rider->step_place.y = 0;
                break;
            case BLOW_BLOWN_AWAY:
                BossGoTo(rider, BOSS_HIT, HELD_THROWN);
                rider->step_place.y = 0;
                break;
            }
        }
        rider->hit_kind = BLOW_NONE;
    }
    while (turret_boss_states[rider->rider_state](rider) != 0) {
    }
    BossTurnsMake(rider, &turret_boss_middle, &all);
    TurretBossPartsMake(rider);
    BossBallPlace(rider, 0, &turret_boss_touch_points[0], LOWER);
    BossBallPlace(rider, 1, &turret_boss_touch_points[1], UPPER);
}

/*
 * @routine 8F0BB66C TurretBossSetUp
 * WHAT IT DOES: Puts the boss at the start of the course.
 * HOW: Takes his column from a table by his number and the row from the first piece of ground, clears his transforms,
 *   gives his three parts their models and sets his sizes and his strength of 10 hits.
 * Entry: the rider. Exit: 1, so that racing begins in the same tick.
 */
s32 TurretBossSetUp(Player *rider) {
    BossPutAtStart(rider, turret_boss_starts[rider->rider_number], LIMBS);
    rider->rider_state = BOSS_RACE;
    rider->rider_state_kind = RACE_WAIT;
    rider->ball_radii[0] = 0x1EC000;
    rider->ball_radius = 0x1EC000;
    rider->ball_radii[1] = 0x180000;
    rider->ball_count = 2;
    rider->target.at = &rider->place;
    rider->target.radius = 0x1EC000;
    rider->target.rider = rider->rider_number;
    if (rider->by_computer == 0) {
        ChaseCameraMake(rider->rider_number);
    }
    rider->boss_health = 10;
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
 * HOW: Loses an eighth of his speed a step, with his weight on; goes over to racing when the riders may go.
 * Entry: the rider. Exit: 1 when racing begins, else 0.
 */
s32 TurretBossWait(Player *rider) {
    Race *race;

    race = SceneMemory();
    if (TickWhole() && race->waiting == 0) {
        RiderSetPart(rider, RACE_RIDE);
        return 1;
    }
    BossRollOn(rider);
    return 0;
}

/* The upper part turns to the first rider and looks up or down at him. */
static void TurretBossAim(Player *rider, const Vec3i *at) {
    Vec3i seen;

    TurretBossPartsMake(rider);
    PointSeenFrom(at, &rider->parts[UPPER].at, &seen);
    rider->turret_turn = (rider->turret_turn + BossTurnPart(DirectionOfLine(-seen.x, -seen.z), 0x80)) & TURN_MASK;
    rider->turret_pitch = (rider->turret_pitch + BossTurnPart(DirectionOfLine(seen.y, -LengthFlat(seen.x, seen.z)), 0x40)) & TURN_MASK;
    if (rider->turret_pitch >= HALF_TURN) {
        rider->turret_pitch -= FULL_TURN;
    }
    if (rider->turret_pitch > PITCH_MOST) {
        rider->turret_pitch = PITCH_MOST;
    }
    if (rider->turret_pitch < -PITCH_MOST) {
        rider->turret_pitch = -PITCH_MOST;
    }
}

/* The shooting is over; how long he waits before the next. */
static void TurretBossRest(Player *rider, s32 again, s32 wait) {
    rider->rider_state_part = GUN_AIMS;
    if (again) {
        rider->state_wait = (RandomNext() & 0xF) + 8;
    } else {
        rider->state_wait = (RandomNext() >> 2) + wait;
    }
}

/*
 * @routine 8F0BB930 TurretBossRide
 * WHAT IT DOES: Lets the boss race and shoot.
 * HOW: Turns by at most 0x38 a step to the point he makes for. On the ground he drops all speed to the side and gets
 *   his push along his own axes; in the air he loses a 16th. rider_state_part is the step of his shooting: in 0 the upper part
 *   follows the first rider in both directions and waits; then come three shots, 4 steps apart, with a swing to the
 *   side between them, or one time in four a full swing of 32 steps with a shot every 4.
 * Entry: the rider. Exit: 1 when another state shall run at once, else 0.
 */
s32 TurretBossRide(Player *rider) {
    Race *race;

    race = SceneMemory();
    if (TickWhole()) {
        if (rider->rider_flags & KNOCKED_OUT) {
            RiderSetState(rider, BOSS_BEATEN);
            return 1;
        }
        if (rider->rider_flags & AT_GOAL) {
            RiderSetPart(rider, RACE_ROLL_OUT);
            return 1;
        }
        if (rider->rider_state_step == 0) {
            if (race->frame < 30) {
                rider->state_wait = (RandomNext() >> 2) + 105;
            } else {
                rider->state_wait = RandomNext() >> 1;
            }
            rider->rider_state_step++;
        }
    }
    BossRideOn(rider, &turret_boss_push, WEIGHT);
    switch (rider->rider_state_part) {
    case GUN_AIMS:
        TurretBossAim(rider, &race->riders->place);
        if (!TickLast()) {
            break;
        }
        if (rider->state_wait != 0) {
            rider->state_wait--;
        } else if (race->riders->hurt_flags == 0) {
            if ((RandomNext() & 3) == 0) {
                rider->state_wait = 32;
                rider->rider_state_part = GUN_ROUND;
            } else {
                rider->state_wait = 4;
                rider->rider_state_part = GUN_LEFT;
            }
        }
        break;
    case GUN_LEFT:
        rider->turret_turn -= TickPart(TURRET_TURN);
        if (TickLast() && --rider->state_wait == 0) {
            WeaponShotThrow(2, rider->rider_number, 0);
            rider->state_wait = 4;
            rider->rider_state_part = GUN_BACK;
        }
        break;
    case GUN_BACK:
        rider->turret_turn += TickPart(TURRET_TURN);
        if (TickLast() && --rider->state_wait == 0) {
            rider->state_wait = 4;
            rider->rider_state_part = GUN_RIGHT;
            WeaponShotThrow(3, rider->rider_number, 0);
        }
        break;
    case GUN_RIGHT:
        rider->turret_turn += TickPart(TURRET_TURN);
        if (TickLast() && --rider->state_wait == 0) {
            WeaponShotThrow(2, rider->rider_number, 0);
            TurretBossRest(rider, race->again, 60);
        }
        break;
    case GUN_ROUND:
        if (TickWhole() && (rider->state_wait & 3) == 0) {
            WeaponShotThrow(3, rider->rider_number, 0);
        }
        rider->turret_turn -= TickPart(TURRET_TURN);
        if (TickLast() && --rider->state_wait == 0) {
            TurretBossRest(rider, race->again, 90);
        }
        break;
    }
    return 0;
}

/*
 * @routine 8F0BBE68 TurretBossLevel
 * WHAT IT DOES: Brings the boss's upper part back to level.
 * HOW: By at most 0x80 a step.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossLevel(Player *rider) {
    s16 turn;

    turn = -rider->turret_pitch;
    if (turn >= HALF_TURN) {
        turn -= FULL_TURN;
    }
    rider->turret_pitch += StepToward(turn, 0x80, 0x80);
}

/*
 * @routine 8F0BBEBC TurretBossRollOut
 * WHAT IT DOES: Lets the boss roll out behind the goal.
 * HOW: Loses an eighth of his speed a step, with his weight on, while his upper part goes round.
 * Entry: the rider. Exit: 0.
 */
s32 TurretBossRollOut(Player *rider) {
    TurretBossLevel(rider);
    rider->turret_turn -= TickPart(TURRET_TURN);
    BossRollOn(rider);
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
    if (TickWhole()) {
        if (rider->rider_state_step == 0) {
            rider->rider_state_step++;
            rider->state_wait = 1;
            if (rider->speed.y > 0) {
                rider->speed.y = 0;
            }
            TurretBossWeaken(rider);
        }
        rider->state_wait--;
        if (rider->state_wait == 0) {
            rider->state_wait = turret_boss_spring_back[rider->rider_state_part].steps;
            rider->squash_height = turret_boss_spring_back[rider->rider_state_part].height;
            rider->rider_state_part++;
        }
    }
    rider->hurt_flags = HURT_FLAT;
    rider->speed.x = 0;
    rider->speed.z = 0;
    rider->speed.y -= TickPart(WEIGHT);
    RiderMove(rider);
    if (TickLast() && rider->state_wait == -1) {
        TurretBossGoOn(rider);
    }
    return 0;
}

/*
 * @routine 8F0BC094 TurretBossThrown
 * WHAT IT DOES: A hit throws the boss's upper part up.
 * HOW: The hit takes one of his 10 strengths. The part goes up at 0x80000 and falls by 0x8000 a step, going round and
 *   shooting every 5 steps. When it is back in its place he races on, or is beaten if his strength is gone.
 * Entry: the rider. Exit: 0.
 */
s32 TurretBossThrown(Player *rider) {
    if (TickWhole() && rider->rider_state_step == 0) {
        rider->rider_state_step++;
        rider->step_speed.y = 0x80000 - FallLead(WEIGHT);
        rider->state_wait = 4;
        TurretBossWeaken(rider);
    }
    rider->hurt_flags = HURT_BLOWN;
    rider->speed.y -= TickPart(WEIGHT);
    rider->step_speed.y -= TickPart(WEIGHT);
    TurretBossLevel(rider);
    rider->speed.x = 0;
    rider->speed.z = 0;
    rider->turret_turn = (rider->turret_turn + TickPart(TURRET_TURN)) & TURN_MASK;
    if (TickWhole()) {
        if (rider->state_wait == 0) {
            WeaponShotThrow((RandomNext() & 1) + 2, rider->rider_number, 0);
            rider->state_wait = 4;
        } else {
            rider->state_wait--;
        }
    }
    RiderMove(rider);
    rider->step_place.y += TickPart(rider->step_speed.y);
    if (TickLast() && rider->step_place.y == 0) {
        TurretBossGoOn(rider);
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
    s32 i;

    if (rider->rider_state_kind == 0) {
        rider->rider_state_kind++;
        PointTurn(&turret_boss_drops[0], &rider->parts[LOWER].at, &drop);
        rider->place.x += drop.x;
        rider->place.y += drop.y;
        rider->place.z += drop.z;
        rider->last_place = rider->place;
        rider->rider_flags |= LOWER_GONE;
        for (i = 1; i <= 5; i++) {
            PointThroughXform(&turret_boss_drops[i], &rider->parts[LOWER].at, &burst);
            BurstMakeSmoke(&burst);
        }
        rider->step_speed.y = TURRET_TURN;
        DrawCut(&rider->parts[LOWER]);
        DrawCut(rider->shadow);
    }
    TurretBossLevel(rider);
    rider->turret_turn += TickPart(rider->step_speed.y);
    if (TickLast() && rider->step_speed.y != 0) {
        rider->step_speed.y -= 2;
    }
    BossRollOn(rider);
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
    BossSettle(rider);
}

/*
 * @routine 8F0BC474 TurretBossPartsMake
 * WHAT IT DOES: Makes the places of the boss's three parts.
 * HOW: The lower part has his own turn, pressed flat while he is squashed. The upper part sits on it, turned by turret_pitch
 *   and turret_turn and lifted by step_place.y, lower down when the lower part is gone. The third sits on the upper one.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossPartsMake(Player *rider) {
    Xform flat;
    Xform upper;

    XformJoin(&rider->slope, &rider->heading, &rider->stance);
    XformJoin(&rider->lean, &rider->stance, &rider->whole);
    if (rider->hurt_flags & HURT_FLAT) {
        flat = identity_matrix;
        flat.m[1][1] = rider->squash_height;
        XformJoin(&flat, &rider->whole, &rider->parts[LOWER].at);
    } else {
        rider->parts[LOWER].at = rider->whole;
    }
    TurnXY(&upper, rider->turret_pitch, rider->turret_turn);
    upper.t.x = 0;
    upper.t.z = 0;
    if (rider->rider_flags & LOWER_GONE) {
        upper.t.y = 0x140000;
    } else {
        upper.t.y = 0x3A0000;
    }
    XformJoin(&upper, &rider->parts[LOWER].at, &rider->parts[UPPER].at);
    rider->parts[UPPER].at.t.y += rider->step_place.y;
    unturned_place.t.x = 0;
    unturned_place.t.y = 0x140000;
    unturned_place.t.z = 0;
    XformJoin(&unturned_place, &rider->parts[UPPER].at, &rider->parts[TOP].at);
}

/* Snow behind him on both sides, by a width of chance, on the first two kinds of ground. */
static void TurretBossThrowSnow(Player *rider) {
    Vec3i side;
    Vec3i left;
    Vec3i right;
    s16 turn;

    turn = DirectionOfLine(-rider->speed.x, -rider->speed.z);
    side.x = RandomNext() << 13;
    side.z = 0;
    side.y = 0;
    PointTurnY(&side, turn, &left);
    side.x = -RandomNext() << 13;
    PointTurnY(&side, turn, &right);
    left.x += rider->place.x;
    left.y += rider->place.y;
    left.z += rider->place.z;
    right.x += rider->place.x;
    right.y += rider->place.y;
    right.z += rider->place.z;
    switch (rider->ground_tint & 0xF) {
    case 0:
    case 1:
        LongPuffsMake(&left, &right, &rider->speed, 0);
        break;
    }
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
    Race *race;
    s32 speed;
    s32 volume;

    race = SceneMemory();
    TurretBossPartsMake(rider);
    if (rider->rider_flags & LOWER_GONE) {
        BossPartsShow(rider, UPPER, LIMBS - 1);
    } else {
        BossPartsShow(rider, LOWER, LIMBS);
    }
    if (race->paused != 0) {
        MusicStopChannel(rider->rider_number, 0);
        return;
    }
    speed = SquareRootLong((s64)rider->speed.x * rider->speed.x + (s64)rider->speed.y * rider->speed.y + (s64)rider->speed.z * rider->speed.z);
    if (!(rider->rider_flags & WAS_AIRBORNE)) {
        volume = speed >> 12;
        if (volume > 0x80) {
            volume = 0x80;
        }
        SoundAtPitchedWithVolume(&rider->place, 1, 0.0f, 2, rider->rider_number, volume);
    } else {
        MusicStopChannel(rider->rider_number, 0);
    }
    if (TickWhole() && !(rider->rider_flags & AIRBORNE) && speed > 0x40000) {
        TurretBossThrowSnow(rider);
    }
}

/*
 * @routine 8F0BCA10 TurretBossShadow
 * WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
 * HOW: Nine points round him are each set to the height of the ground below them.
 * Entry: the rider. Exit: nothing.
 */
void TurretBossShadow(Player *rider) {
    BossShadowPlace(rider, turret_boss_shadow_points);
}
