/* The boss of course 11. He has two forms: when his first strength is
 * used up he bursts into a smaller one that fights on. He is a rider like the
 * others, with twelve limbs of his own and fewer states. */
#include "ride.h"

/* what he does, in rider_state */
enum { BOSS_START = 0, BOSS_RACE = 1, BOSS_HIT = 2, BOSS_BEATEN = 3 };
/* rider_state_kind while he races, */
enum { RACE_WAIT = 0, RACE_RIDE = 1, RACE_ROLL_OUT = 2 };
/* and while a hit holds him */
enum { HELD_STAGGERS = 0, HELD_THROWN = 1 };
enum { SHOOTS_ARCS = 2 };           /* rider_state_step while he rides: the shots that follow are arcing ones too */

enum { SECOND_FORM = 0x400000 };    /* rider_flags */

enum { LIMBS = 12, HEAD = 5 };
enum { SOUND_STEP = 0x4A, SOUND_STEP_SECOND = 0x4B, SOUND_BURST = 0x4C };
enum { PAD_L = 0x20 };

#define WEIGHT 0x8000
#define WEIGHT_RIDING 0x10000

extern u16 frame_counter;                        /* counts the steps */
extern s32 pads_pressed[4];                      /* the buttons just pressed */
extern Vec3i two_form_boss_touch_points[];                    /* where he can be touched besides his middle */
extern s32 (*two_form_boss_states[])(Player *rider);    /* his states */
extern Vec3i two_form_boss_middle_first;                      /* his middle, in the first form */
extern Vec3i two_form_boss_middle_second;                      /* and in the second */
extern s32 two_form_boss_starts[];                      /* where each rider starts, along x */
extern s32 (*two_form_boss_race_steps[])(Player *rider);    /* the steps of racing */
extern Vec3i two_form_boss_push;                      /* his push forward */
extern s32 (*two_form_boss_hits[])(Player *rider);    /* the kinds of hits */
extern Vec3i two_form_boss_shadow_first[SHADOW_POINTS];       /* the corners of his shadow in the first form, */
extern Vec3i two_form_boss_shadow_second[SHADOW_POINTS];      /* and in the second */

/* A hit takes one of his strengths, unless the race is over. */
static void TwoFormBossWeaken(Player *rider) {
    if (!(rider->rider_flags & AT_GOAL) && rider->boss_health != 0) {
        rider->boss_health--;
    }
}

/*
 * @routine 8C0BB2B0 TwoFormBossRun
 * WHAT IT DOES: Runs the boss for one tick.
 * HOW: Chooses his top speed by the distance to the first rider, so that he holds back when he is far ahead.
 *   The speed follows by 0x1000 up or 0x80 down a step. A hit that waits puts him in the hit state at the next whole step. His states
 *   then run until one says it is done. At the end his limbs and the places others touch him at are made.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossRun(Player *rider) {
    Race *race;
    Xform all;
    s32 distance;
    s32 speed;

    race = SceneMemory();
    BossSpeedRead(rider);
    distance = LengthOfLine(rider->place.x - race->riders->place.x, rider->place.y - race->riders->place.y, rider->place.z - race->riders->place.z);
    if (rider->rank == 0 && distance > 0xE00000) {
        if (rider->rider_flags & SECOND_FORM) {
            speed = RiderTopSpeed(0, 4) - 0x8000;
        } else if (distance > 0x8C00000) {
            speed = 0x70000;
        } else {
            speed = RiderTopSpeed(0, 0) - 0x8000;
        }
    } else {
        speed = RiderTopSpeed(0, 8) + 0x18000;
    }
    BossTopSpeedSet(rider, speed, 0, 0x1000);
    rider->rider_flags &= ~STRIKES;
    if (TickWhole()) {
        if (rider->rider_state != BOSS_BEATEN && rider->hit_kind == BLOW_BLOWN_AWAY) {
            BossGoTo(rider, BOSS_HIT, (rider->rider_flags & SECOND_FORM) ? HELD_THROWN : HELD_STAGGERS);
        }
        rider->hit_kind = BLOW_NONE;
    }
    while (two_form_boss_states[rider->rider_state](rider) != 0) {
    }
    BossTurnsMake(rider, (rider->rider_flags & SECOND_FORM) ? &two_form_boss_middle_second : &two_form_boss_middle_first, &all);
    TwoFormBossLimbsMake(rider);
    if (rider->rider_flags & SECOND_FORM) {
        PointThroughXform(&two_form_boss_middle_second, &all, &rider->ball_middles[0]);
    } else {
        BossBallPlace(rider, 0, &two_form_boss_touch_points[0], 0);
        BossBallPlace(rider, 1, &two_form_boss_touch_points[1], 2);
        BossBallPlace(rider, 2, &two_form_boss_touch_points[2], 4);
    }
}

/*
 * @routine 8C0BB66C TwoFormBossSetUp
 * WHAT IT DOES: Puts the boss at the start of the course.
 * HOW: Takes his column from a table by his number and the row from the first piece of ground, clears his
 *   transforms, gives his 12 limbs their models and sets the first pose, his sizes and his strength of 10 hits.
 * Entry: the rider. Exit: 1, so that racing begins in the same tick.
 */
s32 TwoFormBossSetUp(Player *rider) {
    Race *race;
    s32 i;

    race = SceneMemory();
    BossPutAtStart(rider, two_form_boss_starts[rider->rider_number], LIMBS);
    rider->pose = 0;
    rider->limb_count = MotionBoneCount(rider->motions, 0);
    for (i = 0; i < rider->limb_count; i++) {
        BoneMotionStart(rider->motions, rider->pose, i, &rider->bones[i]);
    }
    rider->rider_state = BOSS_RACE;
    rider->rider_state_kind = RACE_WAIT;
    rider->ball_radii[0] = 0x240000;
    rider->ball_radii[1] = 0x11C000;
    rider->ball_radii[2] = 0x11C000;
    rider->ball_count = 3;
    rider->target.at = &rider->place;
    rider->target.radius = 0x150000;
    rider->target.rider = rider->rider_number;
    if (rider->by_computer == 0) {
        ChaseCameraMake(rider->rider_number);
    }
    rider->stat_speed = race->riders->stat_speed - 0x10000;
    rider->boss_health = 10;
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
 *   touched at. Nothing is drawn between the two forms.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossChange(Player *rider) {
    s32 i;

    for (i = 0; i < LIMBS; i++) {
        rider->parts[i].lists = RiderListsFind(rider->body_kind, rider->body_dress) + LIMBS + i;
    }
    rider->ball_radius = 0x100000;
    rider->ball_radii[0] = 0x100000;
    rider->ball_count = 1;
    rider->rider_flags |= SECOND_FORM;
    DrawCutRange(rider, sizeof(*rider));
}

/*
 * @routine 8C0BB998 TwoFormBossWait
 * WHAT IT DOES: Keeps the boss at the start until the race begins.
 * HOW: Loses an eighth of his speed a step, with his weight on; goes over to racing when the riders may go.
 * Entry: the rider. Exit: 1 when racing begins, else 0.
 */
s32 TwoFormBossWait(Player *rider) {
    Race *race;

    race = SceneMemory();
    if (TickWhole() && race->waiting == 0) {
        RiderSetPart(rider, RACE_RIDE);
        return 1;
    }
    BossRollOn(rider);
    RiderMoveRepeat(rider, (rider->rider_flags & SECOND_FORM) ? 2 : 0);
    return 0;
}

/* He throws a shot, and it lights up on his back when there was one left. */
static void TwoFormBossShoot(Player *rider, Shot *(*throw)(s32 owner)) {
    if (throw(rider->rider_number) != NULL) {
        BackLightMake(rider);
    }
}

/* The wait after his last shot. */
static void TwoFormBossRest(Player *rider, s32 again, s32 wait) {
    if (again) {
        rider->state_wait = (RandomNext() & 0xF) + 8;
    } else {
        rider->state_wait = (RandomNext() >> 1) + wait;
    }
}

/* The shooting of the first form, once a step. */
static void TwoFormBossFight(Player *rider) {
    Race *race;
    s32 distance;

    race = SceneMemory();
    if (race->riders->hurt_flags != 0) {
        return;
    }
    if (rider->state_wait != 0) {
        rider->state_wait--;
        return;
    }
    if (rider->rider_state_part != 0) {
        rider->rider_state_part--;
        if (rider->rider_state_step == SHOOTS_ARCS) {
            TwoFormBossShoot(rider, ArcingShotThrow);
        } else {
            TwoFormBossShoot(rider, RandomShotThrow);
        }
        if (rider->rider_state_part != 0) {
            rider->state_wait = 10;
        } else {
            TwoFormBossRest(rider, rider->rider_state_step == SHOOTS_ARCS && race->again != 0, 30);
        }
        return;
    }
    distance = LengthOfLine(rider->place.x - race->riders->place.x, rider->place.y - race->riders->place.y, rider->place.z - race->riders->place.z);
    if (distance >= 0 && distance < 0xE00000) {
        TwoFormBossShoot(rider, ArcingShotThrow);
        rider->rider_state_part = RandomNext() & 3;
        if (rider->rider_state_part != 0) {
            rider->rider_state_step = SHOOTS_ARCS;
            rider->state_wait = 10;
            return;
        }
    } else {
        TwoFormBossShoot(rider, RandomShotThrow);
    }
    TwoFormBossRest(rider, race->again != 0, 60);
}

/*
 * @routine 8C0BBA54 TwoFormBossRide
 * WHAT IT DOES: Lets the boss race and attack.
 * HOW: Turns by at most 0x38 a step to the point he makes for. On the ground he drops all speed to the side and gets
 *   his push along his own axes; in the air he loses a 16th. His head follows the first rider. In the second form he
 *   drops rocks when his wait is over. In the first he shoots one way at a rider within 0xE00000 and another way at
 *   one further off; a near rider may get up to three more shots, 10 steps apart. A button of the second pad gives
 *   him the second form at once, a thing left over from testing.
 * Entry: the rider. Exit: 1 when another state shall run at once, else 0.
 */
s32 TwoFormBossRide(Player *rider) {
    Race *race;
    Vec3i seen;
    s32 round_over;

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
        if (pads_pressed[1] & PAD_L) {
            TwoFormBossChange(rider);
        }
        if (rider->rider_state_step == 0) {
            rider->rider_state_step++;
            if (race->frame < 30) {
                rider->state_wait = (RandomNext() >> 2) + 90;
            } else if (rider->rider_flags & SECOND_FORM) {
                rider->state_wait = RandomNext() & 0xF;
            } else {
                rider->state_wait = RandomNext() >> 1;
            }
            rider->boss_time = 0;
        }
    }
    rider->rider_flags |= STRIKES;
    ComputerAim(rider);
    BossRideOn(rider, &two_form_boss_push, WEIGHT_RIDING);
    TwoFormBossLimbsMake(rider);
    PointSeenFrom(&race->riders->place, &rider->parts[HEAD].at, &seen);
    rider->turret_turn += BossTurnPart(DirectionOfLine(-seen.x, -seen.z), 0x80);
    round_over = RiderMoveRepeat(rider, (rider->rider_flags & SECOND_FORM) ? 3 : 1);
    if (!TickLast()) {
        return 0;
    }
    if (round_over) {
        rider->boss_time = 0;
    }
    rider->boss_time++;
    if (rider->rider_flags & SECOND_FORM) {
        if (rider->boss_time == 4) {
            rider->boss_time = 0;
            SoundAt(&rider->place, SOUND_STEP_SECOND);
        }
        if (rider->state_wait == 0) {
            BossRockMake(rider);
            if (race->again != 0) {
                rider->state_wait = (RandomNext() >> 1) + 30;
            } else {
                rider->state_wait = RandomNext() + 60;
            }
        } else {
            rider->state_wait--;
        }
    } else {
        if (rider->boss_time == 4 || rider->boss_time == 12) {
            SoundAt(&rider->place, SOUND_STEP);
        }
        TwoFormBossFight(rider);
    }
    return 0;
}

/*
 * @routine 8C0BC008 TwoFormBossRollOut
 * WHAT IT DOES: Lets the boss roll out behind the goal.
 * HOW: Loses an eighth of his speed a step, with his weight on.
 * Entry: the rider. Exit: 0.
 */
s32 TwoFormBossRollOut(Player *rider) {
    BossRollOn(rider);
    RiderMoveRepeat(rider, (rider->rider_flags & SECOND_FORM) ? 2 : 0);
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
 * HOW: The hit takes one of his 10 strengths. In steps 5 and 15 four pieces fly off. He steers and moves as when he
 *   races. When the pose has run out he races on; if his strength is gone 30 pieces fly and the second form begins
 *   with a strength of 3.
 * Entry: the rider. Exit: 0.
 */
s32 TwoFormBossStagger(Player *rider) {
    Vec3i at;
    s32 i;

    if (TickWhole()) {
        if (rider->rider_state_step == 0) {
            rider->pose = NEW_POSE;
            rider->state_wait = 0;
            rider->rider_state_step++;
            TwoFormBossWeaken(rider);
            if (!(rider->rider_flags & AT_GOAL) && rider->boss_health == 0) {
                SoundAt(&rider->place, SOUND_BURST);
            }
        }
        rider->state_wait++;
        if (rider->state_wait == 5 || rider->state_wait == 15) {
            for (i = 0; i < 4; i++) {
                BossPieceMake(rider);
            }
        }
    }
    rider->hurt_flags = HURT_BLOWN;
    ComputerAim(rider);
    BossRideOn(rider, &two_form_boss_push, WEIGHT_RIDING);
    if (RiderMoveOnce(rider, 4) != 0) {
        rider->hurt_flags = 0;
        BossGoTo(rider, BOSS_RACE, RACE_RIDE);
        if (rider->boss_health == 0) {
            for (i = 0; i < 30; i++) {
                BossPieceMake(rider);
            }
            at = rider->place;
            at.y += 0x300000;
            BlastBoomMakeForOwner(&at, rider->rider_number);
            TwoFormBossChange(rider);
            rider->boss_health = 3;
            RiderMoveRepeat(rider, 2);
        }
    }
    return 0;
}

/*
 * @routine 8C0BC3B8 TwoFormBossThrown
 * WHAT IT DOES: A hit in the second form throws him up.
 * HOW: Goes straight up at 0x80000 and falls with his weight, dropping a rock every 16 steps. Back on the ground he
 *   races on, or is beaten if his strength is gone.
 * Entry: the rider. Exit: 0.
 */
s32 TwoFormBossThrown(Player *rider) {
    if (TickWhole() && rider->rider_state_step == 0) {
        rider->rider_state_step++;
        rider->speed.y = 0x80000 - FallLead(WEIGHT);
        TwoFormBossWeaken(rider);
    }
    rider->hurt_flags = HURT_BLOWN;
    rider->speed.x = 0;
    rider->speed.z = 0;
    rider->speed.y -= TickPart(WEIGHT);
    RiderMove(rider);
    RiderMoveRepeat(rider, 5);
    if (!TickLast()) {
        return 0;
    }
    if ((frame_counter & 0xF) == 0) {
        BossRockMake(rider);
    }
    if (rider->speed.y < 0 && !(rider->rider_flags & AIRBORNE)) {
        rider->hurt_flags = 0;
        BossGoTo(rider, BOSS_RACE, RACE_RIDE);
        if (rider->boss_health == 0) {
            rider->rider_flags |= KNOCKED_OUT;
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
    rider->speed.y -= TickPart(WEIGHT);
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
    BossSettle(rider);
}

/*
 * @routine 8C0BC61C TwoFormBossLimbsMake
 * WHAT IT DOES: Makes the places of the boss's limbs.
 * HOW: Goes down the list of joints of his pose: each limb's turn is taken on the limb it hangs on. Limbs that hang on
 *   the body itself are pressed flat while he is squashed. At the end his head is turned by turret_turn.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossLimbsMake(Player *rider) {
    Xform before;
    Xform turn;

    BossBodyMake(rider);
    before = rider->parts[HEAD].at;
    TurnY(&turn, rider->turret_turn);
    TurnJoin(&turn, &before, &rider->parts[HEAD].at);
}

/*
 * @routine 8C0BC7A8 TwoFormBossDraw
 * WHAT IT DOES: Draws the boss in the four views.
 * HOW: Makes the limbs' places; when the ground gives him a tint he is drawn in its two colours.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossDraw(Player *rider) {
    TwoFormBossLimbsMake(rider);
    BossPartsShow(rider, 0, rider->limb_count);
}

/*
 * @routine 8C0BC89C TwoFormBossShadow
 * WHAT IT DOES: Lays the boss's shadow on the ground and draws it in the four views.
 * HOW: Nine points round him are each set to the height of the ground below them; each form has its own nine.
 * Entry: the rider. Exit: nothing.
 */
void TwoFormBossShadow(Player *rider) {
    BossShadowPlace(rider, (rider->rider_flags & SECOND_FORM) ? two_form_boss_shadow_second : two_form_boss_shadow_first);
}
