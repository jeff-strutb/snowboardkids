/* The ground and the states of a rider: what each state does when he has been
 * settled on the course, the ways off it (over an edge, the lift) and back on it
 * (the landing and its reward). */
#include "sbk.h"

#define FL_FIRST_FRAME 0x8    /* just taken off: this once the ground does not count */
#define FL_OFF_GROUND 0x200
#define FL_UNFINISHED 0x800   /* a trick has not come round yet */
#define FL_CARRIED 0x2000000

#define STATE_RIDING 0
#define STATE_JUMPED 1
#define STATE_LIFT 7
#define STATE_FALL 0xE
#define STATE_DROPPED 0x16   /* in the air without a jump */

#define MODE_RACE 0           /* menu_mode */
#define MODE_SKILL 1
#define GAME_TRICKS 2         /* skill_game */

#define MOST_POINTS 9999
#define ALL_TRICKS 0x3FE      /* a bit for each of the nine kinds */
#define ALL_TRICKS_PAID 0x3FF

extern u16 trick_coins[];      /* coins for a trick */
extern u16 grab_coins[];      /* coins for a grab alone */
extern u16 trick_grab_coins[];      /* coins for a grab in a trick */
extern u8 menu_mode;         /* the mode of play */
extern u8 opening_scene_on;
extern u8 skill_game;         /* which skill game */

/*
 * @routine 80097144 GroundOnly
 * WHAT IT DOES: The ground for a state that it cannot end.
 * HOW: Only settles the rider on the course.
 * Entry: the rider. Exit: nothing.
 */
void GroundOnly(Player *p) {
    RiderGroundSettle(p);
}

/*
 * @routine 80097164 GroundLift
 * WHAT IT DOES: The ground for the lift (state 7).
 * HOW: In steps 0 to 6 the rider is stood on the slope; in step 7, back at the
 *   start in the air, only the point over his board is found and his body set
 *   0x30000 high.
 * Entry: the rider. Exit: nothing.
 */
void GroundLift(Player *p) {
    if (p->state_step < 7) {
        RiderStandOnSlope(p);
    } else {
        p->corner_lift = 0;
        RiderFindPointAbove(p);
        p->height_over_board = 0x30000;
    }
}

/*
 * @routine 800971B8 GroundRiding
 * WHAT IT DOES: The ground for riding (state 0): the rider may run off an edge or
 *   reach the lift.
 * HOW: In the air he goes to state 0x16. The crouch is posed from how far height_over_board
 *   is below 0x60000.
 * Entry: the rider. Exit: nothing.
 */
void GroundRiding(Player *p) {
    if (RiderGroundSettle(p)) {
        p->state = STATE_DROPPED;
        p->state_step = 0;
        p->state_part = 0;
        p->flags |= FL_OFF_GROUND;
    } else if (LiftTake(p->number)) {
        p->state = STATE_LIFT;
        p->state_step = 0;
        p->state_part = 0;
    }
    RiderMotionLowerBlend(p, 0, (0x60000 - p->height_over_board) / 0x600, 0x100);
}

/*
 * @routine 8009724C LandingReward
 * WHAT IT DOES: Pays a rider who has landed for his trick and his grab: coins in a
 *   race, points in the trick game.
 * HOW: trick_kind is the trick, grab_kind the grab, grab_frames how long he held it, which is
 *   added to the coins; the rest of them comes from the tables. Points are 10 for
 *   a trick, 40 from the ninth on, 1 for a grab alone, and 5 or 10 more for a grab
 *   in a trick. trick_points adds the points up, trick_count counts the landings in a row and
 *   trick_count_best keeps the most. Nine different tricks, a bit each in tricks_done, bring 300
 *   more once. The sound is one of five, by how much it was.
 * Entry: the rider. Exit: nothing.
 */
void LandingReward(Player *p) {
    s32 sound;
    s32 trick;
    s32 coins;
    s32 points;

    coins = 0;
    points = 0;
    if (p->trick_kind > 8) {
        p->big_trick_landed = 1;
    }
    if (p->trick_kind != 0 && p->grab_kind != 0) {
        p->big_trick_landed = 1;
    }
    if (p->trick_kind != 0) {
        coins = trick_coins[p->trick_kind];
        if (p->trick_kind < 9) {
            points = 10;
        } else {
            points = 40;
        }
        trick = p->trick_kind;
        if (trick >= 10) {
            trick = 9;
        }
        p->tricks_done |= 1 << trick;
    }
    if (p->grab_kind != 0) {
        if (p->trick_kind != 0) {
            coins += trick_grab_coins[p->grab_kind];
            if (p->grab_kind & 1) {
                points += 5;
            } else {
                points += 10;
            }
        } else {
            coins += grab_coins[p->grab_kind];
            points += 1;
        }
        coins += FRAMES(p->grab_frames);
    }
    if (coins != 0 && menu_mode == MODE_RACE && opening_scene_on == 0) {
        RiderEarnMoney(p, coins);
        if (cameras[p->number].shown != 0) {
            CoinsBannerMake(coins, p->number);
            sound = 0x4D;
            if (coins >= 100) {
                sound = 0x4E;
            }
            if (coins >= 120) {
                sound = 0x4F;
            }
            if (coins >= 200) {
                sound = 0x51;
            }
            if (coins >= 300) {
                sound = 0x50;
            }
            if (ShownHere(p->number)) {
                SoundPlay(sound, 90);
            }
        }
    }
    if (menu_mode == MODE_SKILL && skill_game == GAME_TRICKS && points != 0) {
        sound = 0x4D;
        if (points > MOST_POINTS) {
            points = MOST_POINTS;
        }
        p->trick_points += points;
        p->trick_count++;
        if (p->trick_count >= 100) {
            p->trick_count = 99;
        }
        if (p->trick_count_best < p->trick_count) {
            p->trick_count_best = p->trick_count;
        }
        if (points >= 10) {
            sound = 0x4E;
        }
        if (points >= 15) {
            sound = 0x4F;
        }
        if (points >= 20) {
            sound = 0x51;
        }
        if (points >= 40) {
            sound = 0x50;
        }
        if (p->tricks_done == ALL_TRICKS) {
            p->trick_points += 300;
            p->tricks_done = ALL_TRICKS_PAID;
            sound = 0x51;
            NumberPanelMake(points, 1);
        } else {
            NumberPanelMake(points, 0);
        }
        SoundPlay(sound, 90);
        if (p->trick_points > MOST_POINTS) {
            p->trick_points = MOST_POINTS;
        }
    }
}

/*
 * @routine 8009759C LandingThud
 * WHAT IT DOES: The thud of a landing.
 * HOW: The faster he came down the louder, 0x46 to 0x7F, and over 0x50 the
 *   controller shakes harder. No sound when is_ghost is set.
 * Entry: the rider. Exit: nothing.
 */
void LandingThud(Player *p) {
    s32 volume;

    volume = -p->speed.y >> 13;
    if (volume >= 0x80) {
        volume = 0x7F;
    }
    if (volume < 0x46) {
        volume = 0x46;
    }
    if (volume > 0x50) {
        p->rumble_time = 2;
        p->rumble_pattern = 0;
    } else {
        p->rumble_time = 1;
        p->rumble_pattern = 0;
    }
    if (p->is_ghost == 0) {
        SoundRequestOnce(0x21, &p->pos, volume, 50);
    }
}

/*
 * WHAT IT DOES: Lets the first frame pass in which a rider in the air touches the
 *   ground.
 * HOW: Flag 8 stands from his taking off until the ticks of that frame are over.
 * Entry: the rider, who touches the ground. Exit: 1 when it does not count yet, else 0.
 */
static s32 TouchPasses(Player *p) {
    if (!(p->flags & FL_FIRST_FRAME)) {
        return 0;
    }
    p->touch_ticks++;
    if (p->touch_ticks >= TICKS(1)) {
        p->flags &= ~FL_FIRST_FRAME;
        p->touch_ticks = 0;
    }
    return 1;
}

/*
 * WHAT IT DOES: Puts a landing off to the end of the console's frame.
 * HOW: There the console finds it, and how far he has sunk by then decides how much of his
 *   fall becomes speed. Not when he is down on the board already.
 * Entry: the rider, who touches the ground. Exit: 1 when he flies on for a tick, else 0.
 */
static s32 LandsLater(Player *p) {
    return !TICK_LAST && p->height_over_board > 0;
}

/*
 * @routine 8009762C GroundDropped
 * WHAT IT DOES: The ground for a rider in the air without a jump (state 0x16):
 *   touching it lands him.
 * HOW: Flag 8 lets the first frame of it pass. In an unfinished trick he falls; at the
 *   gate he takes the lift; else he rides on, and is paid unless grab_step is 0.
 * Entry: the rider. Exit: nothing.
 */
void GroundDropped(Player *p) {
    if (RiderGroundSettle(p) == 0) {
        if (TouchPasses(p) || LandsLater(p)) {
            return;
        }
        if (p->flags & FL_UNFINISHED) {
            p->trick_count = 0;
            p->state = STATE_FALL;
            p->state_step = 0;
            p->state_part = 0;
            p->flags &= ~FL_OFF_GROUND;
            RiderShout(p, 2);
        } else {
            p->flags &= ~FL_OFF_GROUND;
            if (LiftTake(p->number)) {
                p->state = STATE_LIFT;
                p->state_step = 0;
                p->state_part = 0;
                LandingReward(p);
                LandingThud(p);
            } else if (p->grab_step == 0) {
                p->state = STATE_RIDING;
                p->state_step = 1;
                p->state_part = 0;
                p->landing_wait = TICKS(2);
                LandingThud(p);
            } else {
                p->state = STATE_RIDING;
                p->state_step = 0;
                p->state_part = 0;
                p->landing_wait = TICKS(2);
                LandingReward(p);
                LandingThud(p);
            }
        }
    }
}

/*
 * @routine 80097744 GroundJumped
 * WHAT IT DOES: The ground for a rider who jumped (state 1) and for the special
 *   tricks: touching it lands him.
 * HOW: As GroundDropped, but he is always paid.
 * Entry: the rider. Exit: nothing.
 */
void GroundJumped(Player *p) {
    if (RiderGroundSettle(p) == 0) {
        if (TouchPasses(p) || LandsLater(p)) {
            return;
        }
        if (p->flags & FL_UNFINISHED) {
            p->trick_count = 0;
            p->state = STATE_FALL;
            p->state_step = 0;
            p->state_part = 0;
            p->flags &= ~FL_OFF_GROUND;
            RiderShout(p, 2);
        } else {
            p->flags &= ~FL_OFF_GROUND;
            if (LiftTake(p->number)) {
                p->state = STATE_LIFT;
                p->state_step = 0;
                p->state_part = 0;
                LandingReward(p);
                LandingThud(p);
            } else {
                p->state = STATE_RIDING;
                p->state_step = 0;
                p->state_part = 0;
                p->landing_wait = TICKS(2);
                LandingReward(p);
                LandingThud(p);
            }
        }
    }
}

/*
 * @routine 8009782C GroundBeforeJump
 * WHAT IT DOES: The ground for a rider bending down to jump (state 2): he may run
 *   off an edge or reach the lift.
 * HOW: The same as GroundRiding.
 * Entry: the rider. Exit: nothing.
 */
void GroundBeforeJump(Player *p) {
    if (RiderGroundSettle(p)) {
        p->state = STATE_DROPPED;
        p->state_step = 0;
        p->state_part = 0;
        p->flags |= FL_OFF_GROUND;
    } else if (LiftTake(p->number)) {
        p->state = STATE_LIFT;
        p->state_step = 0;
        p->state_part = 0;
    }
    RiderMotionLowerBlend(p, 0, (0x60000 - p->height_over_board) / 0x600, 0x100);
}

/*
 * @routine 800978C0 GroundStagger
 * WHAT IT DOES: The ground for a stagger (state 3).
 * HOW: Keeps in flag 0x200 whether he is off it.
 * Entry: the rider. Exit: nothing.
 */
void GroundStagger(Player *p) {
    if (RiderGroundSettle(p)) {
        p->flags |= FL_OFF_GROUND;
    } else {
        p->flags &= ~FL_OFF_GROUND;
    }
}

/*
 * @routine 80097910 GroundBelt
 * WHAT IT DOES: The ground for a slide down a belt (state 0x1D). When it lets go of
 *   the rider he is in the air, and richer: 300 coins in a race, his points
 *   doubled in the trick game.
 * HOW: Ends when flag 0x2000000 is clear once he has been settled.
 * Entry: the rider. Exit: nothing.
 */
void GroundBelt(Player *p) {
    RiderGroundSettle(p);
    if (!(p->flags & FL_CARRIED)) {
        p->state = STATE_JUMPED;
        p->state_step = 0;
        p->state_part = 0;
        if (menu_mode == MODE_SKILL && skill_game == GAME_TRICKS) {
            p->trick_points *= 2;
            if (p->trick_points > MOST_POINTS) {
                p->trick_points = MOST_POINTS;
            }
            ObjectMakeRaw(PicturePanelInit, 0, 0x64);
            SoundPlay(0x51, 50);
        }
        if (menu_mode == MODE_RACE) {
            RiderEarnMoney(p, 300);
            if (cameras[p->number].shown != 0) {
                CoinsBannerMake(300, p->number);
                if (ShownHere(p->number)) {
                    SoundPlay(0x51, 50);
                }
            }
        }
    }
}

/*
 * @routine 80097A14 GroundPastGoal
 * WHAT IT DOES: The ground for a rider past the goal (state 0x1E).
 * HOW: In its first two steps the crouch is posed as in riding.
 * Entry: the rider. Exit: nothing.
 */
void GroundPastGoal(Player *p) {
    RiderGroundSettle(p);
    if (p->state_step < 2) {
        RiderMotionLowerBlend(p, 0, (0x60000 - p->height_over_board) / 0x600, 0x100);
    }
}
