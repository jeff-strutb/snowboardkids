/* Tricks: the eight spins and flips of a jump, the grabs that go with them, and
 * the points for both. */
#include "sbk2.h"

/* what lies ready for a race; only the pushes are used here */
typedef struct RaceData {
    /* 0x000 */ u8 pad000[0xB4];
    /* 0x0B4 */ Vec3i push[4];     /* what a boost adds to the speed in a frame */
    /* 0x0E4 */ Vec3i in_front;    /* from a rider to where the stars of a blow are shown */
    /* 0x0F0 */ u8 pad0F0[0xE4];
    /* 0x1D4 */ Vec3i ground_push[2]; /* as push, on the third kind of ground */
} RaceData;

typedef struct Ground { void *parts[5]; } Ground;

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 pad14[0x18];
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ Ground ground;
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ RaceData *data;
    /* 0x4C */ u8 pad4C[0xE];
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[4];
    /* 0x63 */ u8 lift;            /* counts down while a rider keeps the lift */
    /* 0x64 */ u8 order[4];        /* the riders by place */
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[2];
    /* 0x79 */ u8 waiting;         /* the start signal is not out yet */
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 pad7C;
    /* 0x7D */ u8 lost;
} Race;

enum {
    MODE_RACE = 0, MODE_BOSS_7 = 1, MODE_BOSS_3 = 2, MODE_BOSS_11 = 3, MODE_COINS = 4, MODE_SHOTS = 5,
    MODE_TRICKS = 6, MODE_VERSUS = 8, MODE_LESSON = 9, MODE_DEMO = 0xA, MODE_INTRO = 0xB
};

/* a rider's field read with the sign it has here */
#define S8(field) (*(s8 *)&(field))
#define S16(field) (*(s16 *)&(field))
#define U16(field) (*(u16 *)&(field))

/* rider_flags */
#define AIRBORNE 0x1
#define BACKWARDS 0x2             /* rides with the other end of the board ahead */
#define HALF_SPEED 0x10
#define NEAR_WALLS 0x20           /* the walls let it come closer for a while */
#define ON_SLOPE 0x40             /* is tilted as the ground is in this frame */
#define ON_LIFT 0x180             /* does not touch the others, nor the course */
#define TUMBLES 0x800             /* the body is turned by a flip */
#define IN_TRICK 0x1000
#define IN_FLIP 0x4000
#define IN_GRAB 0x8000
#define WAS_AIRBORNE 0x10000
#define ON_WALL 0x20000
#define AT_GOAL 0x80000
#define SPECIAL_WON 0x100000
#define FAR_BEHIND 0x1000000

#define FULL_TURN 0x2000
#define HALF_TURN 0x1000
#define TURN_MASK 0x1FFF

/* buttons_held, buttons_pressed */
#define BUTTON_A 0x8000
#define BUTTON_B 0x4000
#define BUTTON_UP 0x8
#define BUTTON_DOWN 0x4
#define BUTTON_LEFT 0x2
#define BUTTON_RIGHT 0x1

/* rider_state_kind while rider_state says that the rider rides */
enum {
    RIDE_ON_SNOW = 0, RIDE_IN_AIR = 1, RIDE_TURN_ROUND = 2, RIDE_LAND = 3, RIDE_JUMP = 4, RIDE_AT_START = 5,
    RIDE_ON_WALL = 6, RIDE_PAST_GOAL = 7
};

enum { STEP_FIRST_SPIN = 6 };     /* of RIDE_JUMP */
enum { NO_TRICK = -1 };           /* next_spin: the next spin */
enum { SPIN_SPEED = 0x200, SPIN_SLOWER = 0x22 };
enum { SPIN_KINDS = 8, ALL_SPINS = 0xFF, ALL_SPINS_PAID = 0x100, ALL_GRABS = 0xF, ALL_GRABS_PAID = 0x10 };
enum { COINS_MAX = 9999, POINTS_MAX = 999 };
enum { ANIM_CROUCH = 3, ANIM_IN_AIR = 4 };

/* the motions of the grabs; the way back is always the next one */
enum { GRAB_RIGHT = 0x13, GRAB_LEFT = 0x15, GRAB_UP = 0x17, GRAB_DOWN = 0x19 };

/* grab_step */
enum { GRAB_NEW = 0, GRAB_NONE = 1, GRAB_OUT = 2, GRAB_BACK = 3 };

#define POS(p) ((Vec3i *)&(p)->place_x)

/* what is won in the jump so far; jump_points and jump_coins count with a sign */
#define COINS(p) S16((p)->jump_coins)
#define POINTS(p) S16((p)->jump_points)
#define GRABS(p) S8((p)->jump_grabs)

extern u16 spin_coins[SPIN_KINDS]; /* coins for the first spin of a jump, the second, ... */
extern u16 spin_points[SPIN_KINDS]; /* points for them */

void CoinBannerMake(s32 rider, s32 coins);
void TrickBannerMake(s32 points);
void BoardLightsMake(Player *p);
void SoundAt(Vec3i *at, s32 sound);
void SoundOnceFullEcho(s32 sound, s32 priority);
void ItemUseUpdate(Player *p);
void PurseAddCoins(Player *p, s32 coins);
void PurseAddPoints(Player *p, s32 points);
void VoiceOneOfThree(Player *p);
void VoiceWhenFreeFourth(Player *p);
s32 RiderMoveOnce(Player *p, s32 motion);
void RiderFaceSet(Player *p, s32 face, s32 frames);
void RiderNothing(Player *p);
s16 RiderTrickDirection(Player *p);
s16 DirectionBetween(s32 x, s32 z, s32 to_x, s32 to_z);
void RiderSetPart(Player *p, s32 part);
void RiderMoveBoosted(Player *p);
void TrickCountSpin(Player *p, s8 kind);
void TrickCountGrab(Player *p, s8 kind);
void GrabRun(Player *p);
void BodyTumble(Player *p);
void BodyStraighten(Player *p);
void BodyStraightenInAir(Player *p);
s32 BoardFriction(Player *p, s32 ahead, s32 back, s32 across);
void HurtByTrick(Player *p);
void ComputerAim(Player *p);

/*
 * @routine 820B27FC TrickClear
 * WHAT IT DOES: Forgets what a rider has won in its last jump.
 * HOW: Clears the coins, the points, the kinds done and the count of spins, and the grab.
 * Entry: the rider. Exit: nothing.
 */
void TrickClear(Player *p) {
    p->jump_coins = 0;
    p->jump_points = 0;
    p->jump_spins = 0;
    p->jump_spin_count = 0;
    p->grab_step = 0;
    p->jump_grabs = 0;
}

/*
 * @routine 820B2818 TrickCountSpin
 * WHAT IT DOES: Counts a spin.
 * HOW: Each spin of a jump is worth more than the one before, up to the eighth. A kind not yet done in this jump is worth a little more,
 *   and all eight kinds a lot, once.
 * Entry: the rider, the kind. Exit: nothing.
 */
void TrickCountSpin(Player *p, s8 kind) {
    p->jump_coins += spin_coins[p->jump_spin_count];
    p->jump_points += spin_points[p->jump_spin_count];
    if (p->jump_spins == 0) {
        p->jump_spins |= 1 << kind;
    } else {
        if (((p->jump_spins >> kind) & 1) == 0) {
            p->jump_coins += 100;
            p->jump_points += 10;
        }
        p->jump_spins |= 1 << kind;
        if (p->jump_spins == ALL_SPINS) {
            p->jump_coins += 1300;
            p->jump_points += 565;
            p->jump_spins |= ALL_SPINS_PAID;
        }
    }
    p->jump_spin_count++;
    if (p->jump_spin_count > SPIN_KINDS - 1) {
        p->jump_spin_count = SPIN_KINDS - 1;
    }
    if (COINS(p) > COINS_MAX) {
        p->jump_coins = COINS_MAX;
    }
    if (POINTS(p) > POINTS_MAX) {
        p->jump_points = POINTS_MAX;
    }
}

/*
 * @routine 820B2950 TrickCountGrab
 * WHAT IT DOES: Counts a grab.
 * HOW: As a spin, with four kinds and the same worth for each.
 * Entry: the rider, the kind. Exit: nothing.
 */
void TrickCountGrab(Player *p, s8 kind) {
    p->jump_coins += 30;
    p->jump_points += 1;
    if (GRABS(p) == 0) {
        GRABS(p) |= 1 << kind;
    } else {
        if (((GRABS(p) >> kind) & 1) == 0) {
            p->jump_coins += 20;
            p->jump_points += 1;
        }
        GRABS(p) |= 1 << kind;
        if (GRABS(p) == ALL_GRABS) {
            p->jump_coins += 20;
            p->jump_points += 3;
            GRABS(p) |= ALL_GRABS_PAID;
        }
    }
    if (COINS(p) > COINS_MAX) {
        p->jump_coins = COINS_MAX;
    }
    if (POINTS(p) > POINTS_MAX) {
        p->jump_points = POINTS_MAX;
    }
}

/*
 * @routine 820B2A3C JumpLeaveGround
 * WHAT IT DOES: Waits for a rider that has jumped to leave the ground.
 * HOW: It has three frames. In the air the chosen spin begins, or the free flight without one. In the air at the very first of them,
 *   the jump counts as riding off an edge. Still on the ground after them, the rider rides on.
 * Entry: the rider. Exit: true when another step is to run in this frame.
 */
s32 JumpLeaveGround(Player *p) {
    s32 unused[0x10];

    if (p->rider_flags & AIRBORNE) {
        if (p->rider_state_part < 3) {
            TrickClear(p);
            if (p->next_spin < 0) {
                p->rider_state_part = 0;
                p->rider_state_step++;
                return 1;
            }
            p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
            p->rider_state_part = 0;
            VoiceOneOfThree(p);
            return 1;
        }
        RiderSetPart(p, RIDE_IN_AIR);
        return 1;
    }
    p->speed_y -= p->gravity;
    BodyStraighten(p);
    BoardFriction(p, 0x200, 0x200, p->friction_across);
    RiderMoveBoosted(p);
    p->rider_state_part--;
    if (p->rider_state_part == 0) {
        RiderSetPart(p, RIDE_ON_SNOW);
    }
    RiderMoveOnce(p, ANIM_CROUCH);
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B2B3C JumpSteer
 * WHAT IT DOES: Steers a rider in the air and lets it use its weapons.
 * HOW: Only outside of tricks: the stick turns the heading, a computer rider turns to its next point. In a spin it leaves a trail instead.
 * Entry: the rider. Exit: nothing.
 */
void JumpSteer(Player *p) {
    s16 turn;

    if (!(p->rider_flags & IN_TRICK)) {
        if (p->is_computer != 0) {
            ComputerAim(p);
            turn = DirectionBetween(p->aim_x, p->aim_z, p->place_x, p->place_z);
            turn = (turn - p->turn) & TURN_MASK;
            if (turn > HALF_TURN) {
                turn -= FULL_TURN;
            }
            if (turn > 0x40) {
                turn = 0x40;
            }
            if (turn < -0x40) {
                turn = -0x40;
            }
            p->turn += turn;
        } else {
            p->turn -= S8(p->stick_across) * 4;
        }
        ItemUseUpdate(p);
    } else if (p->rider_flags & IN_FLIP) {
        BoardLightsMake(p);
    }
}

/*
 * @routine 820B2C18 JumpEnd
 * WHAT IT DOES: Ends a jump when the rider is on the ground.
 * HOW: In the middle of a trick it falls. Otherwise it gets the coins, shown and with a sound that goes with their number, and in the game of tricks
 *   the points too. Modes without coins pay none, and past the goal nobody is paid.
 * Entry: the rider. Exit: 1 when the jump is over, else 0.
 */
s32 JumpEnd(Player *p) {
    Race *race;
    s32 sound;

    race = SceneMemory();
    if (p->rider_flags & AIRBORNE) {
        return 0;
    }
    if (p->rider_flags & IN_TRICK) {
        HurtByTrick(p);
        return 1;
    }
    if (!(p->rider_flags & AT_GOAL)) {
        if ((race->mode != MODE_RACE && race->mode != MODE_VERSUS) && (race->mode != MODE_LESSON && race->mode != MODE_DEMO)) {
            p->jump_coins = 0;
        }
        if (COINS(p) != 0) {
            PurseAddCoins(p, COINS(p));
            if (p->by_computer == 0) {
                CoinBannerMake(p->rider_number, COINS(p));
                sound = 0x11C;
                if (COINS(p) >= 150) {
                    sound = 0x11D;
                }
                if (COINS(p) >= 300) {
                    sound = 0x11E;
                }
                if (COINS(p) >= 400) {
                    sound = 0x11F;
                }
                if (COINS(p) >= 500) {
                    sound = 0x120;
                }
                if (COINS(p) >= 3000) {
                    sound = 0x121;
                }
                SoundOnceFullEcho(sound, 6);
            }
        }
        if (race->mode == MODE_TRICKS && POINTS(p) != 0) {
            TrickBannerMake(POINTS(p));
            PurseAddPoints(p, POINTS(p));
            sound = 0x11C;
            if (POINTS(p) >= 15) {
                sound = 0x11D;
            }
            if (POINTS(p) >= 30) {
                sound = 0x11E;
            }
            if (POINTS(p) >= 55) {
                sound = 0x11F;
            }
            if (POINTS(p) >= 95) {
                sound = 0x120;
            }
            if (POINTS(p) >= 999) {
                sound = 0x121;
            }
            SoundOnceFullEcho(sound, 6);
        }
    }
    if (p->jump_spins != 0) {
        VoiceWhenFreeFourth(p);
        RiderFaceSet(p, 1, 15);
    }
    RiderSetPart(p, RIDE_LAND);
    return 1;
}

/*
 * @routine 820B2DDC JumpMove
 * WHAT IT DOES: Moves a rider through a jump.
 * HOW: The air takes one part in 128 of the way on, the pull its share of the way up, and the board straightens out.
 * Entry: the rider. Exit: nothing.
 */
void JumpMove(Player *p) {
    p->speed_x -= p->speed_x >> 7;
    p->speed_y -= p->gravity;
    p->speed_z -= p->speed_z >> 7;
    BodyStraightenInAir(p);
    RiderMoveBoosted(p);
}

/*
 * @routine 820B2E38 JumpFly
 * WHAT IT DOES: Flies a rider through a jump without a spin.
 * HOW: The end of the jump, the way, the grabs, the steering.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 JumpFly(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    JumpMove(p);
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B2E80 SpinBegin
 * WHAT IT DOES: Begins a spin.
 * HOW: From no turn at all at full speed, with a sound.
 * Entry: the rider. Exit: nothing.
 */
void SpinBegin(Player *p) {
    p->state_wait = SPIN_SPEED;
    p->flip_angle = 0;
    p->spin_angle = 0;
    p->spin_spare = 0;
    p->next_spin = NO_TRICK;
    p->rider_state_part++;
    p->rider_flags |= IN_FLIP;
    RiderNothing(p);
    SoundAt(POS(p), 0xB);
}

/*
 * @routine 820B2EE4 SpinListen
 * WHAT IT DOES: Begins a spin and listens for the next one.
 * HOW: Letting go and pressing A again opens the choice; releasing it once more takes what the stick says, as long as the spin
 *   still has its full speed. A computer rider chooses in every frame.
 * Entry: the rider, the kind of spin. Exit: nothing.
 */
void SpinListen(Player *p, s32 kind) {
    switch (p->rider_state_part) {
    case 0:
        SpinBegin(p);
        TrickCountSpin(p, kind);
        break;
    case 1:
        if (p->is_computer != 0 || (p->buttons_held & BUTTON_A)) {
            p->rider_state_part++;
        }
        break;
    case 2:
        if (p->is_computer != 0) {
            p->next_spin = RiderTrickDirection(p);
        } else if (!(p->buttons_held & BUTTON_A)) {
            if (p->state_wait == SPIN_SPEED) {
                p->next_spin = RiderTrickDirection(p);
            }
        } else {
            RiderTrickDirection(p);
        }
        break;
    }
}

/*
 * @routine 820B2FD0 SpinFlip
 * WHAT IT DOES: Turns a rider through spin 1 of a jump, a flip about the axis across the board.
 * HOW: One full turn. Past the half it slows down when no other spin is chosen; at the end the chosen one begins at once.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 SpinFlip(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, 0);
    JumpMove(p);
    if (p->state_wait != 0) {
        if (p->flip_angle > HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->flip_angle += p->state_wait;
        if (p->flip_angle >= FULL_TURN) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        } else {
            BodyTumble(p);
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B30B0 SpinFlipBack
 * WHAT IT DOES: Turns a rider through spin 2 of a jump, the same flip the other way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 SpinFlipBack(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, 1);
    JumpMove(p);
    if (p->state_wait != 0) {
        if (p->flip_angle < -HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->flip_angle -= p->state_wait;
        if (p->flip_angle <= -FULL_TURN) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        } else {
            BodyTumble(p);
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B3190 SpinTurn
 * WHAT IT DOES: Turns a rider through spin 3 of a jump, a spin about the upright axis.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 SpinTurn(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, 2);
    JumpMove(p);
    if (p->state_wait != 0) {
        if (S16(p->spin_angle) < -HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->spin_angle -= p->state_wait;
        if (S16(p->spin_angle) <= -FULL_TURN) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        } else {
            BodyTumble(p);
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B3270 SpinTurnBack
 * WHAT IT DOES: Turns a rider through spin 4 of a jump, the same spin the other way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 SpinTurnBack(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, 3);
    JumpMove(p);
    if (p->state_wait != 0) {
        if (S16(p->spin_angle) > HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->spin_angle += p->state_wait;
        if (S16(p->spin_angle) >= FULL_TURN) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        } else {
            BodyTumble(p);
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B3350 SpinBoth
 * WHAT IT DOES: Turns a rider through spin 5 of a jump, flip and spin at once.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 SpinBoth(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, 4);
    JumpMove(p);
    if (p->state_wait != 0) {
        if (p->flip_angle > HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->flip_angle += p->state_wait;
        p->spin_angle -= p->state_wait;
        if (p->flip_angle >= FULL_TURN) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        } else {
            BodyTumble(p);
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B3438 SpinBothSecond
 * WHAT IT DOES: Turns a rider through spin 6 of a jump, flip and spin at once, the second way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 SpinBothSecond(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, 5);
    JumpMove(p);
    if (p->state_wait != 0) {
        if (p->flip_angle > HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->flip_angle += p->state_wait;
        p->spin_angle += p->state_wait;
        if (p->flip_angle >= FULL_TURN) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        } else {
            BodyTumble(p);
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B3520 SpinBothThird
 * WHAT IT DOES: Turns a rider through spin 7 of a jump, flip and spin at once, the third way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 SpinBothThird(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, 6);
    JumpMove(p);
    if (p->state_wait != 0) {
        if (p->flip_angle < -HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->flip_angle -= p->state_wait;
        p->spin_angle -= p->state_wait;
        if (p->flip_angle <= -FULL_TURN) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        } else {
            BodyTumble(p);
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B3608 SpinBothFourth
 * WHAT IT DOES: Turns a rider through spin 8 of a jump, flip and spin at once, the fourth way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 SpinBothFourth(Player *p) {
    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, 7);
    JumpMove(p);
    if (p->state_wait != 0) {
        if (p->flip_angle < -HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->flip_angle -= p->state_wait;
        p->spin_angle += p->state_wait;
        if (p->flip_angle <= -FULL_TURN) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        } else {
            BodyTumble(p);
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B36F0 GrabAsked
 * WHAT IT DOES: Tells which grab a rider begins.
 * HOW: By the trick button pressed in this frame; left and right change over when the board goes backwards. A computer rider's wish is
 *   one kind only and is taken once.
 * Entry: the rider. Exit: the grab's motion, 0 for none.
 */
s32 GrabAsked(Player *p) {
    s32 grab;

    grab = 0;
    if (p->buttons_pressed & BUTTON_UP) {
        grab = GRAB_UP;
    }
    if (p->buttons_pressed & BUTTON_DOWN) {
        grab = GRAB_DOWN;
    }
    if (p->buttons_pressed & BUTTON_RIGHT) {
        if (p->rider_flags & BACKWARDS) {
            grab = GRAB_RIGHT;
        } else {
            grab = GRAB_LEFT;
        }
    }
    if (p->buttons_pressed & BUTTON_LEFT) {
        if (p->rider_flags & BACKWARDS) {
            grab = GRAB_LEFT;
        } else {
            grab = GRAB_RIGHT;
        }
    }
    if (p->is_computer != 0 && (p->computer_trick & 8)) {
        p->computer_trick &= ~8;
        grab = GRAB_LEFT;
    }
    return grab;
}

/*
 * @routine 820B3784 GrabRun
 * WHAT IT DOES: Runs the grabs of a jump.
 * HOW: The hand goes to the board, which counts when it is there, and back again. A grab asked for meanwhile follows. While a grab
 *   or a spin goes on, the rider is marked as in a trick, and landing then is a fall.
 * Entry: the rider. Exit: nothing.
 */
void GrabRun(Player *p) {
    s32 grab;

    switch (p->grab_step) {
    case GRAB_NEW:
        p->grab_step++;
        p->grab_motion = ANIM_IN_AIR;
        /* and on */
    case GRAB_NONE:
        grab = GrabAsked(p);
        if (grab != 0) {
            p->grab_motion = grab;
            p->grab_next = 0;
            p->grab_step++;
            p->rider_flags |= IN_GRAB;
        }
        RiderMoveOnce(p, p->grab_motion);
        break;
    case GRAB_OUT:
        if (RiderMoveOnce(p, p->grab_motion)) {
            if (p->grab_motion == GRAB_UP) {
                TrickCountGrab(p, 0);
            }
            if (p->grab_motion == GRAB_DOWN) {
                TrickCountGrab(p, 1);
            }
            if (p->grab_motion == GRAB_LEFT) {
                TrickCountGrab(p, 2);
            }
            if (p->grab_motion == GRAB_RIGHT) {
                TrickCountGrab(p, 3);
            }
            p->grab_step++;
            p->grab_motion++;
        }
        grab = GrabAsked(p);
        if (grab != 0) {
            p->grab_next = grab;
        }
        break;
    case GRAB_BACK:
        if (RiderMoveOnce(p, p->grab_motion)) {
            if (p->grab_next != 0) {
                p->grab_step = GRAB_OUT;
                p->grab_motion = p->grab_next;
                p->grab_next = 0;
                break;
            }
            p->grab_step = GRAB_NONE;
            p->rider_flags &= ~IN_GRAB;
        }
        grab = GrabAsked(p);
        if (grab != 0) {
            p->grab_next = grab;
        }
        break;
    }
    if (p->rider_flags & (IN_FLIP | IN_GRAB)) {
        p->rider_flags |= IN_TRICK;
    } else {
        p->rider_flags &= ~IN_TRICK;
    }
}
