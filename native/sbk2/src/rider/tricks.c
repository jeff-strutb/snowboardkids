/* Tricks: the eight spins and flips of a jump, the grabs that go with them, and
 * the points for both. */
#include "ride.h"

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

extern u16 spin_coins[SPIN_KINDS]; /* coins for the first spin of a jump, the second, ... */
extern u16 spin_points[SPIN_KINDS]; /* points for them */

/* No more than the display can show. What is won counts with a sign here. */
static void TrickLimit(Player *p) {
    if ((s16)p->jump_coins > COINS_MAX) {
        p->jump_coins = COINS_MAX;
    }
    if ((s16)p->jump_points > POINTS_MAX) {
        p->jump_points = POINTS_MAX;
    }
}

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
    TrickLimit(p);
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
    if (p->jump_grabs == 0) {
        p->jump_grabs |= 1 << kind;
    } else {
        if (((p->jump_grabs >> kind) & 1) == 0) {
            p->jump_coins += 20;
            p->jump_points += 1;
        }
        p->jump_grabs |= 1 << kind;
        if (p->jump_grabs == ALL_GRABS) {
            p->jump_coins += 20;
            p->jump_points += 3;
            p->jump_grabs |= ALL_GRABS_PAID;
        }
    }
    TrickLimit(p);
}

/*
 * @routine 820B2A3C JumpLeaveGround
 * WHAT IT DOES: Waits for a rider that has jumped to leave the ground.
 * HOW: It has three steps. In the air the chosen spin begins, or the free flight without one. In the air at the very first of them,
 *   the jump counts as riding off an edge. Still on the ground after them, the rider rides on.
 * Entry: the rider. Exit: true when another step is to run in this step.
 */
s32 JumpLeaveGround(Player *p) {
    if (TickWhole() && (p->rider_flags & AIRBORNE)) {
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
    p->speed.y -= TickPart(p->gravity);
    BodyStraighten(p);
    BoardFriction(p, 0x200, 0x200, p->friction_across);
    RiderMoveBoosted(p);
    if (TickLast()) {
        p->rider_state_part--;
        if (p->rider_state_part == 0) {
            RiderSetPart(p, RIDE_ON_SNOW);
        }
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
    if (!(p->rider_flags & IN_TRICK)) {
        if (p->is_computer != 0) {
            ComputerAim(p);
            p->turn += StepTurnTo(DirectionBetween(p->aim.x, p->aim.z, p->place.x, p->place.z), p->turn, 0x40);
        } else {
            p->turn -= TickPart(p->stick_across * 4);
        }
        ItemUseUpdate(p);
    } else if ((p->rider_flags & IN_FLIP) && TickWhole()) {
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
    s16 coins;
    s16 points;

    race = SceneMemory();
    if (!TickWhole() || (p->rider_flags & AIRBORNE)) {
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
        coins = p->jump_coins;
        points = p->jump_points;
        if (coins != 0) {
            PurseAddCoins(p, coins);
            if (p->by_computer == 0) {
                CoinBannerMake(p->rider_number, coins);
                sound = 0x11C;
                if (coins >= 150) {
                    sound = 0x11D;
                }
                if (coins >= 300) {
                    sound = 0x11E;
                }
                if (coins >= 400) {
                    sound = 0x11F;
                }
                if (coins >= 500) {
                    sound = 0x120;
                }
                if (coins >= 3000) {
                    sound = 0x121;
                }
                SoundOnceFullEcho(sound, 6);
            }
        }
        if (race->mode == MODE_TRICKS && points != 0) {
            TrickBannerMake(points);
            PurseAddPoints(p, points);
            sound = 0x11C;
            if (points >= 15) {
                sound = 0x11D;
            }
            if (points >= 30) {
                sound = 0x11E;
            }
            if (points >= 55) {
                sound = 0x11F;
            }
            if (points >= 95) {
                sound = 0x120;
            }
            if (points >= 999) {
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
    StepFly(p, 7, p->gravity);
    BodyStraightenInAir(p);
    RiderMoveBoosted(p);
}

/*
 * @routine 820B2E38 JumpFly
 * WHAT IT DOES: Flies a rider through a jump without a spin.
 * HOW: The end of the jump, the way, the grabs, the steering.
 * Entry: the rider. Exit: true when another part is to run in this step.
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
    p->spare_angle = 0;
    p->next_spin = NO_TRICK;
    p->rider_state_part++;
    p->rider_flags |= IN_FLIP;
    RiderNothing();
    SoundAt(&p->place, 0xB);
}

/*
 * @routine 820B2EE4 SpinListen
 * WHAT IT DOES: Begins a spin and listens for the next one.
 * HOW: Letting go and pressing A again opens the choice; releasing it once more takes what the stick says, as long as the spin
 *   still has its full speed. A computer rider chooses in every step.
 * Entry: the rider, the kind of spin. Exit: nothing.
 */
void SpinListen(Player *p, s32 kind) {
    if (!TickWhole()) {
        return;
    }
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

/* A tick of any of the eight: over and round say which way it flips and spins, 1, -1 or not at all.
 * How far it is goes by the flip, or by the spin where there is no flip. */
static s32 SpinTick(Player *p, s32 kind, s32 over, s32 round) {
    s32 gone;

    if (JumpEnd(p)) {
        return 1;
    }
    SpinListen(p, kind);
    JumpMove(p);
    if (p->state_wait != 0) {
        gone = over != 0 ? p->flip_angle * over : (s16)p->spin_angle * round;
        if (TickWhole() && gone > HALF_TURN && p->next_spin == NO_TRICK) {
            p->state_wait -= SPIN_SLOWER;
        }
        p->flip_angle += TickPart(p->state_wait * over);
        p->spin_angle += TickPart(p->state_wait * round);
        gone = over != 0 ? p->flip_angle * over : (s16)p->spin_angle * round;
        if (gone < FULL_TURN) {
            BodyTumble(p);
        } else if (TickLast()) {
            p->state_wait = 0;
            if (p->next_spin < 0) {
                p->rider_flags &= ~IN_FLIP;
            } else {
                p->rider_state_step = p->next_spin + STEP_FIRST_SPIN;
                p->rider_state_part = 0;
            }
        }
    }
    GrabRun(p);
    JumpSteer(p);
    return 0;
}

/*
 * @routine 820B2FD0 SpinFlip
 * WHAT IT DOES: Turns a rider through spin 1 of a jump, a flip about the axis across the board.
 * HOW: One full turn. Past the half it slows down when no other spin is chosen; at the end the chosen one begins at once.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 SpinFlip(Player *p) {
    return SpinTick(p, 0, 1, 0);
}

/*
 * @routine 820B30B0 SpinFlipBack
 * WHAT IT DOES: Turns a rider through spin 2 of a jump, the same flip the other way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 SpinFlipBack(Player *p) {
    return SpinTick(p, 1, -1, 0);
}

/*
 * @routine 820B3190 SpinTurn
 * WHAT IT DOES: Turns a rider through spin 3 of a jump, a spin about the upright axis.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 SpinTurn(Player *p) {
    return SpinTick(p, 2, 0, -1);
}

/*
 * @routine 820B3270 SpinTurnBack
 * WHAT IT DOES: Turns a rider through spin 4 of a jump, the same spin the other way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 SpinTurnBack(Player *p) {
    return SpinTick(p, 3, 0, 1);
}

/*
 * @routine 820B3350 SpinBoth
 * WHAT IT DOES: Turns a rider through spin 5 of a jump, flip and spin at once.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 SpinBoth(Player *p) {
    return SpinTick(p, 4, 1, -1);
}

/*
 * @routine 820B3438 SpinBothSecond
 * WHAT IT DOES: Turns a rider through spin 6 of a jump, flip and spin at once, the second way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 SpinBothSecond(Player *p) {
    return SpinTick(p, 5, 1, 1);
}

/*
 * @routine 820B3520 SpinBothThird
 * WHAT IT DOES: Turns a rider through spin 7 of a jump, flip and spin at once, the third way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 SpinBothThird(Player *p) {
    return SpinTick(p, 6, -1, -1);
}

/*
 * @routine 820B3608 SpinBothFourth
 * WHAT IT DOES: Turns a rider through spin 8 of a jump, flip and spin at once, the fourth way.
 * HOW: As SpinFlip, with its own axes.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 SpinBothFourth(Player *p) {
    return SpinTick(p, 7, -1, 1);
}

/*
 * @routine 820B36F0 GrabAsked
 * WHAT IT DOES: Tells which grab a rider begins.
 * HOW: By the trick button just pressed, once a step; left and right change over when the board goes backwards. A computer rider's wish is
 *   one kind only and is taken once.
 * Entry: the rider. Exit: the grab's motion, 0 for none.
 */
s32 GrabAsked(Player *p) {
    s32 grab;

    grab = 0;
    if (!TickWhole()) {
        return grab;
    }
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
        /* fallthrough */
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
