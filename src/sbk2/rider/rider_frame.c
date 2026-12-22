/* One frame of all the riders once their states have moved them: the ground, the
 * pictures, the order they ride in, who has reached the goal, and the
 * controllers' shaking. */
#include "sbk2.h"

#define REACHED_GOAL 0x80000 /* rider_flags */
#define KNOCKED_OUT 0x100000
#define WINS_MOST 99
#define NO_PATTERN -1

/* Race.mode */
enum {
    MODE_RACE = 0, MODE_BOSS_7 = 1, MODE_BOSS_3 = 2, MODE_BOSS_11 = 3, MODE_COINS = 4, MODE_SHOTS = 5, MODE_TRICKS = 6,
    MODE_VERSUS = 8, MODE_LESSON = 9
};
/* what is written over a player's picture at the end */
enum { SIGN_GOAL = 0, SIGN_WIN = 1, SIGN_LOSE = 2, SIGN_OVER = 3 };
/* Player.boss: whose routines move and draw him */
enum { BODY_RIDER = 0, BODY_BOSS_7 = 1, BODY_BOSS_3 = 2, BODY_BOSS_11 = 3 };

/* the scene of the race, as far as it is used here */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ s32 ground[5];
    /* 0x44 */ u8 pad44[0x18];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60[4];
    /* 0x64 */ u8 order[4];      /* the riders, first to last */
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 goal_rank;     /* what the next one in the goal gets; it counts down */
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[3];
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 pad7B[2];
    /* 0x7D */ u8 lost;
} Race;

/* what the menus chose */
typedef struct Settings {
    /* 0x00 */ u8 pad00[0x1A];
    /* 0x1A */ u8 wins[4];
} Settings;

extern Settings *session;
extern u16 rumble_patterns[]; /* the patterns: a bit for each frame the motor runs in */

void RiderSettle();
void RiderBuildBody();
void RiderShadowPlace();
void CourseBossPlaceSettle();
void CourseBossDraw();
void CourseBossShadow();
void TurretBossPlaceSettle();
void TurretBossDraw();
void TurretBossShadow();
void TwoFormBossPlaceSettle();
void TwoFormBossDraw();
void TwoFormBossShadow();
s32 GroundCellAlong();
s32 GroundCellNumber();
void StillBannerMake();
void FallingPictureMakerMake();
void RoundsWonMake();
void RumbleAsk();
void RumbleStopAll();

/*
 * @routine 820B7B7C RidersFinishFrame
 * WHAT IT DOES: Finishes the frame for every rider: puts him on the ground and draws him, sorts the riders into their order, sees who has
 *   reached the goal and what that means in this kind of race, and runs the controllers' shaking.
 * HOW: Four sets of routines, by boss, for the riders and three bosses. The order goes by the place already won, then laps, the stretch of
 *   the lap reached, the way that is left, and the finer number beside it. A rider is in the goal in his last lap with no way left; he then
 *   gets goal_rank as his place, and a sign and a winner's or loser's scene by the mode. The shaking is a row of bits, one for each frame.
 *   While the race stands still riders are only drawn, and all shaking stops.
 * Entry: nothing. Exit: nothing.
 */
void RidersFinishFrame(void) {
    Race *race;
    Player *p;
    s32 i;
    s32 j;
    s32 first;
    s32 second;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        switch (race->players[i].boss) {
        case BODY_RIDER:
            if (race->paused == 0) {
                RiderSettle(&race->players[i]);
            }
            RiderBuildBody(&race->players[i]);
            RiderShadowPlace(&race->players[i]);
            break;
        case BODY_BOSS_7:
            if (race->paused == 0) {
                CourseBossPlaceSettle(&race->players[i]);
            }
            CourseBossDraw(&race->players[i]);
            CourseBossShadow(&race->players[i]);
            break;
        case BODY_BOSS_3:
            if (race->paused == 0) {
                TurretBossPlaceSettle(&race->players[i]);
            }
            TurretBossDraw(&race->players[i]);
            TurretBossShadow(&race->players[i]);
            break;
        case BODY_BOSS_11:
            if (race->paused == 0) {
                TwoFormBossPlaceSettle(&race->players[i]);
            }
            TwoFormBossDraw(&race->players[i]);
            TwoFormBossShadow(&race->players[i]);
            break;
        }
    }
    if (race->paused == 0) {
        for (i = 0; i < race->rider_count; i++) {
            p = &race->players[i];
            *(s16 *)p->way_in_cell = GroundCellAlong(race->ground, p->ground_cell, &p->place_x);
            p->course_left = GroundCellNumber(race->ground, p->ground_cell);
        }
        for (i = 0; i < race->rider_count - 1; i++) {
            for (j = i + 1; j < race->rider_count; j++) {
                first = race->order[i];
                second = race->order[j];
                if (race->players[first].goal_place < race->players[second].goal_place) {
                    race->order[i] = second;
                    race->order[j] = first;
                } else if (race->players[first].goal_place == race->players[second].goal_place) {
                    if (race->players[first].lap < race->players[second].lap) {
                        race->order[i] = second;
                        race->order[j] = first;
                    } else if (race->players[first].lap == race->players[second].lap) {
                        if ((u16)race->players[first].lap_goal_order < (u16)race->players[second].lap_goal_order) {
                            race->order[i] = second;
                            race->order[j] = first;
                        } else if ((u16)race->players[first].lap_goal_order == (u16)race->players[second].lap_goal_order) {
                            if (race->players[first].course_left > race->players[second].course_left) {
                                race->order[i] = second;
                                race->order[j] = first;
                            } else if (race->players[first].course_left == race->players[second].course_left) {
                                if (*(s16 *)race->players[first].way_in_cell < *(s16 *)race->players[second].way_in_cell) {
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
            if (!(race->players[1].rider_flags & REACHED_GOAL)) {
                if (race->players[1].rider_flags & KNOCKED_OUT) {
                    StillBannerMake(0, SIGN_WIN);
                    FallingPictureMakerMake(0, 0);
                    race->players[0].rider_flags |= REACHED_GOAL;
                    race->players[1].rider_flags |= REACHED_GOAL;
                }
            }
            break;
        case MODE_BOSS_11:
            if (!(race->players[1].rider_flags & REACHED_GOAL)) {
                if (race->players[1].rider_flags & KNOCKED_OUT) {
                    StillBannerMake(0, SIGN_WIN);
                    FallingPictureMakerMake(0, 0);
                    race->players[0].rider_flags |= REACHED_GOAL;
                    race->players[1].rider_flags |= REACHED_GOAL;
                }
            }
            break;
        case MODE_COINS:
            if (race->lost != 0 && !(race->players[0].rider_flags & REACHED_GOAL)) {
                race->players[0].rider_flags |= REACHED_GOAL;
                StillBannerMake(0, SIGN_OVER);
            }
            break;
        case MODE_SHOTS:
            if (race->lost != 0 && !(race->players[0].rider_flags & REACHED_GOAL)) {
                race->players[0].rider_flags |= REACHED_GOAL;
                StillBannerMake(0, SIGN_OVER);
            }
            break;
        case MODE_TRICKS:
            if (race->lost != 0 && !(race->players[0].rider_flags & REACHED_GOAL)) {
                race->players[0].rider_flags |= REACHED_GOAL;
                StillBannerMake(0, SIGN_OVER);
            }
            break;
        }
        for (i = 0; i < race->rider_count; i++) {
            p = &race->players[race->order[i]];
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
                            race->players[0].rider_flags |= REACHED_GOAL;
                        }
                    }
                    p->rider_flags |= REACHED_GOAL;
                    p->goal_place = race->goal_rank;
                    race->goal_rank--;
                    break;
                case MODE_BOSS_3:
                    if (!(p->rider_flags & REACHED_GOAL) && p->by_computer != 0) {
                        StillBannerMake(0, SIGN_LOSE);
                        race->players[0].rider_flags |= REACHED_GOAL;
                        p->rider_flags |= REACHED_GOAL;
                    }
                    break;
                case MODE_BOSS_11:
                    if (!(p->rider_flags & REACHED_GOAL) && p->by_computer != 0) {
                        StillBannerMake(0, SIGN_LOSE);
                        race->players[0].rider_flags |= REACHED_GOAL;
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
                            if (race->view_count == 1) {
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
                            if (race->view_count == 1) {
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
            p = &race->players[i];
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
            p = &race->players[i];
            p->rumble_pattern = NO_PATTERN;
            p->rumble_running = NO_PATTERN;
            p->rumble_length = 0;
            p->rumble_frame = 0;
        }
        RumbleStopAll();
    }
}
