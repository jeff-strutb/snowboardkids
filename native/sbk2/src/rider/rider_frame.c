/* One tick of all the riders once their states have moved them: the ground, the
 * pictures, the order they ride in, who has reached the goal, and the
 * controllers' shaking. */
#include "sbk2.h"

#define REACHED_GOAL 0x80000 /* rider_flags */
#define KNOCKED_OUT 0x100000
#define WINS_MOST 99
#define NO_PATTERN -1

/* what is written over a player's picture at the end */
enum { SIGN_GOAL = 0, SIGN_WIN = 1, SIGN_LOSE = 2, SIGN_OVER = 3 };
extern u16 rumble_patterns[]; /* the patterns: a bit for each step the motor runs in */

/*
 * @routine 820B7B7C RidersFinishFrame
 * WHAT IT DOES: Finishes the tick for every rider: puts him on the ground and draws him, sorts the riders into their order, sees who has
 *   reached the goal and what that means in this kind of race, and runs the controllers' shaking.
 * HOW: Four sets of routines, by boss, for the riders and three bosses. The order goes by the place already won, then laps, the stretch of
 *   the lap reached, the way that is left, and the finer number beside it. A rider is in the goal in his last lap with no way left; he then
 *   gets goal_rank as his place, and a sign and a winner's or loser's scene by the mode. The shaking is a row of bits, one for each step.
 *   Who is in the goal is seen, and the shaking goes on, in whole steps.
 *   While the race stands still riders are only drawn, and all shaking stops.
 * Entry: nothing. Exit: nothing.
 */
void RidersFinishFrame(void *task) {
    Race *race;
    Player *p;
    s32 i;
    s32 j;
    s32 first;
    s32 second;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        switch (race->riders[i].boss) {
        case KIND_RIDER:
            if (race->paused == 0) {
                RiderSettle(&race->riders[i]);
            }
            RiderBuildBody(&race->riders[i]);
            RiderShadowPlace(&race->riders[i]);
            break;
        case KIND_BOSS_7:
            if (race->paused == 0) {
                CourseBossPlaceSettle(&race->riders[i]);
            }
            CourseBossDraw(&race->riders[i]);
            CourseBossShadow(&race->riders[i]);
            break;
        case KIND_BOSS_3:
            if (race->paused == 0) {
                TurretBossPlaceSettle(&race->riders[i]);
            }
            TurretBossDraw(&race->riders[i]);
            TurretBossShadow(&race->riders[i]);
            break;
        case KIND_BOSS_11:
            if (race->paused == 0) {
                TwoFormBossPlaceSettle(&race->riders[i]);
            }
            TwoFormBossDraw(&race->riders[i]);
            TwoFormBossShadow(&race->riders[i]);
            break;
        }
    }
    if (race->paused == 0) {
        for (i = 0; i < race->rider_count; i++) {
            p = &race->riders[i];
            p->cell_along = GroundCellAlong(&race->ground, p->ground_cell, &p->place);
            p->course_left = GroundCellNumber(&race->ground, p->ground_cell);
        }
        if (!TickWhole()) {
            return;
        }
        for (i = 0; i < race->rider_count - 1; i++) {
            for (j = i + 1; j < race->rider_count; j++) {
                first = race->order[i];
                second = race->order[j];
                if (race->riders[first].goal_place < race->riders[second].goal_place) {
                    race->order[i] = second;
                    race->order[j] = first;
                } else if (race->riders[first].goal_place == race->riders[second].goal_place) {
                    if (race->riders[first].lap < race->riders[second].lap) {
                        race->order[i] = second;
                        race->order[j] = first;
                    } else if (race->riders[first].lap == race->riders[second].lap) {
                        if (race->riders[first].arrival < race->riders[second].arrival) {
                            race->order[i] = second;
                            race->order[j] = first;
                        } else if (race->riders[first].arrival == race->riders[second].arrival) {
                            if (race->riders[first].course_left > race->riders[second].course_left) {
                                race->order[i] = second;
                                race->order[j] = first;
                            } else if (race->riders[first].course_left == race->riders[second].course_left) {
                                if (race->riders[first].cell_along < race->riders[second].cell_along) {
                                    race->order[i] = second;
                                    race->order[j] = first;
                                }
                            }
                        }
                    }
                }
            }
        }
        switch (race->mode) {
        case MODE_BOSS_3:
            if (!(race->riders[1].rider_flags & REACHED_GOAL)) {
                if (race->riders[1].rider_flags & KNOCKED_OUT) {
                    StillBannerMake(0, SIGN_WIN);
                    FallingPictureMakerMake(0, 0);
                    race->riders[0].rider_flags |= REACHED_GOAL;
                    race->riders[1].rider_flags |= REACHED_GOAL;
                }
            }
            break;
        case MODE_BOSS_11:
            if (!(race->riders[1].rider_flags & REACHED_GOAL)) {
                if (race->riders[1].rider_flags & KNOCKED_OUT) {
                    StillBannerMake(0, SIGN_WIN);
                    FallingPictureMakerMake(0, 0);
                    race->riders[0].rider_flags |= REACHED_GOAL;
                    race->riders[1].rider_flags |= REACHED_GOAL;
                }
            }
            break;
        case MODE_COINS:
            if (race->lost != 0 && !(race->riders[0].rider_flags & REACHED_GOAL)) {
                race->riders[0].rider_flags |= REACHED_GOAL;
                StillBannerMake(0, SIGN_OVER);
            }
            break;
        case MODE_SHOTS:
            if (race->lost != 0 && !(race->riders[0].rider_flags & REACHED_GOAL)) {
                race->riders[0].rider_flags |= REACHED_GOAL;
                StillBannerMake(0, SIGN_OVER);
            }
            break;
        case MODE_TRICKS:
            if (race->lost != 0 && !(race->riders[0].rider_flags & REACHED_GOAL)) {
                race->riders[0].rider_flags |= REACHED_GOAL;
                StillBannerMake(0, SIGN_OVER);
            }
            break;
        }
        for (i = 0; i < race->rider_count; i++) {
            p = &race->riders[race->order[i]];
            p->rank = i;
            if (p->lap == race->last_lap && p->course_left == 0 && p->goal_place == 0) {
                switch (race->mode) {
                case MODE_RACE:
                    if (p->by_computer == 0) {
                        StillBannerMake(p->rider_number, SIGN_GOAL);
                    }
                    p->rider_flags |= REACHED_GOAL;
                    p->goal_place = race->goal_rank;
                    race->goal_rank--;
                    break;
                case MODE_BOSS_7:
                    if (p->rank == 0) {
                        if (p->by_computer == 0) {
                            StillBannerMake(0, SIGN_WIN);
                            FallingPictureMakerMake(0, 0);
                        } else {
                            StillBannerMake(0, SIGN_LOSE);
                            race->riders[0].rider_flags |= REACHED_GOAL;
                        }
                    }
                    p->rider_flags |= REACHED_GOAL;
                    p->goal_place = race->goal_rank;
                    race->goal_rank--;
                    break;
                case MODE_BOSS_3:
                    if (!(p->rider_flags & REACHED_GOAL) && p->by_computer != 0) {
                        StillBannerMake(0, SIGN_LOSE);
                        race->riders[0].rider_flags |= REACHED_GOAL;
                        p->rider_flags |= REACHED_GOAL;
                    }
                    break;
                case MODE_BOSS_11:
                    if (!(p->rider_flags & REACHED_GOAL) && p->by_computer != 0) {
                        StillBannerMake(0, SIGN_LOSE);
                        race->riders[0].rider_flags |= REACHED_GOAL;
                        p->rider_flags |= REACHED_GOAL;
                    }
                    break;
                case MODE_VERSUS:
                    if (p->by_computer == 0) {
                        if (p->rank == 0) {
                            session->wins[p->rider_number]++;
                            if (session->wins[p->rider_number] > WINS_MOST) {
                                session->wins[p->rider_number] = WINS_MOST;
                            }
                            StillBannerMake(p->rider_number, SIGN_WIN);
                            if (race->views_shown == 1) {
                                FallingPictureMakerMake(p->rider_number, 0);
                            } else {
                                FallingPictureMakerMake(p->rider_number, 1);
                            }
                        } else {
                            StillBannerMake(p->rider_number, SIGN_LOSE);
                        }
                        RoundsWonMake(p);
                    }
                    p->rider_flags |= REACHED_GOAL;
                    p->goal_place = race->goal_rank;
                    race->goal_rank--;
                    break;
                case MODE_LESSON:
                    if (p->by_computer == 0) {
                        if (p->rank == 0) {
                            StillBannerMake(p->rider_number, SIGN_WIN);
                            if (race->views_shown == 1) {
                                FallingPictureMakerMake(p->rider_number, 0);
                            } else {
                                FallingPictureMakerMake(p->rider_number, 1);
                            }
                        } else {
                            StillBannerMake(p->rider_number, SIGN_LOSE);
                        }
                    }
                    p->rider_flags |= REACHED_GOAL;
                    p->goal_place = race->goal_rank;
                    race->goal_rank--;
                    break;
                case MODE_COINS:
                    if (!(p->rider_flags & REACHED_GOAL)) {
                        p->rider_flags |= REACHED_GOAL;
                        p->goal_place = race->goal_rank;
                        race->goal_rank--;
                        StillBannerMake(p->rider_number, SIGN_GOAL);
                    }
                    break;
                case MODE_SHOTS:
                    if (!(p->rider_flags & REACHED_GOAL)) {
                        p->rider_flags |= REACHED_GOAL;
                        p->goal_place = race->goal_rank;
                        race->goal_rank--;
                        StillBannerMake(p->rider_number, SIGN_GOAL);
                    }
                    break;
                case MODE_TRICKS:
                    if (!(p->rider_flags & REACHED_GOAL)) {
                        p->rider_flags |= REACHED_GOAL;
                        p->goal_place = race->goal_rank;
                        race->goal_rank--;
                        StillBannerMake(p->rider_number, SIGN_GOAL);
                    }
                    break;
                }
            }
        }
        for (i = 0; i < race->human_count; i++) {
            p = &race->riders[i];
            if (p->rumble_pattern != p->rumble_running) {
                p->rumble_running = p->rumble_pattern;
                p->rumble_frame = 0;
            }
            if (p->rumble_pattern != NO_PATTERN) {
                if ((rumble_patterns[p->rumble_pattern] >> (u8)p->rumble_frame) & 1) {
                    RumbleAsk(p->rider_number);
                }
                p->rumble_frame++;
                if ((u8)p->rumble_frame >= (u8)p->rumble_length) {
                    p->rumble_pattern = NO_PATTERN;
                    p->rumble_running = NO_PATTERN;
                }
            }
        }
    } else {
        for (i = 0; i < race->human_count; i++) {
            p = &race->riders[i];
            p->rumble_pattern = NO_PATTERN;
            p->rumble_running = NO_PATTERN;
            p->rumble_length = 0;
            p->rumble_frame = 0;
        }
        RumbleStopAll();
    }
}
