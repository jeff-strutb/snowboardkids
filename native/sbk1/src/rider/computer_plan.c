/* What the computer riders go by: whom to ride against, the marks on the course
 * where something is to be done, and how far to keep to the side. */
#include "sbk.h"

#define NEAR 0x3800000 /* how close the rider aimed at must be */
#define MARK_REACH 0x600000 /* how far before a mark it is acted on */
#define SIDE_STEP 0x60000 /* the most the side offset may change in a console's frame */
#define FIXED_LANES_COURSE 7 /* its lanes are straight */
#define NO_PLAN_MODEL 5

typedef struct PlanMark {
    s16 cell; /* -1 ends the list */
    s16 deed;
} PlanMark;

extern s8 *lane_offsets[];        /* four lanes for each course: the side offset of each cell */
extern PlanMark *computer_marks[];  /* by course */
extern u8 computer_plans_player_first[4];        /* a plan for each computer rider, in order of */
extern u8 computer_plans_player_second[4];        /* place, by the place the player has */
extern u8 computer_plans_player_third[4];
extern u8 computer_plans_player_fourth[4];
extern u8 menu_mode;           /* 0 a race, 1 a skill game, 2 time attack */
extern s16 course;          /* the course */
extern u8 player_count;           /* how many play */

/*
 * @routine 8007B250 ComputerPlanChoose
 * WHAT IT DOES: Tells each computer rider of a race how to ride, by the places
 *   as they stand: plan the plan, plan_target the rider it is about, plan_order the
 *   orders that follow.
 * HOW: Only in whole ticks. Sorts the riders by place. With one player the plan comes from a table by
 *   the player's place; with two the third and fourth rider each take one plan,
 *   about the player further behind; with three the fourth takes plan 1 about
 *   the hindmost of them. Plan 1 gives orders 1 or 2 when the other rider is further than NEAR,
 *   by which of the two leads. Plan 2 gives order 3, but with one player only to
 *   a rider ahead of him.
 * Entry: nothing. Exit: plan, plan_order and plan_target of the riders.
 */
void ComputerPlanChoose(void) {
    s32 i;
    s32 j;
    s32 other;
    s32 order[4];
    s32 n;
    s32 dx;
    s32 dz;

    if (menu_mode == 0 && TICK_WHOLE) {
        order[0] = 0;
        order[1] = 1;
        order[2] = 2;
        order[3] = 3;
        for (i = 0; i < 3; i++) {
            for (j = i; j < 4; j++) {
                if (riders[order[j]].place < riders[order[i]].place) {
                    other = order[i];
                    order[i] = order[j];
                    order[j] = other;
                }
            }
        }
        switch (player_count) {
        case 1:
            i = 0;
            if (riders[0].place == 0) {
                for (n = 0; n < 4; n++) {
                    if (riders[order[n]].by_computer != 0) {
                        riders[order[n]].plan = computer_plans_player_first[i];
                        riders[order[n]].plan_target = 0;
                        i++;
                    }
                }
            }
            i = 0;
            if (riders[0].place == 1) {
                for (n = 0; n < 4; n++) {
                    if (riders[order[n]].by_computer != 0) {
                        riders[order[n]].plan = computer_plans_player_second[i];
                        riders[order[n]].plan_target = 0;
                        i++;
                    }
                }
            }
            i = 0;
            if (riders[0].place == 2) {
                for (n = 0; n < 4; n++) {
                    if (riders[order[n]].by_computer != 0) {
                        riders[order[n]].plan = computer_plans_player_third[i];
                        riders[order[n]].plan_target = 0;
                        i++;
                    }
                }
            }
            i = 0;
            if (riders[0].place == 3) {
                for (n = 0; n < 4; n++) {
                    if (riders[order[n]].by_computer != 0) {
                        riders[order[n]].plan = computer_plans_player_fourth[i];
                        riders[order[n]].plan_target = 0;
                        i++;
                    }
                }
            }
            break;
        case 2:
            if (riders[1].place >= riders[0].place) {
                if (riders[1].place == 3) {
                    if (riders[3].place >= riders[2].place) {
                        riders[2].plan = 2;
                        riders[3].plan = 1;
                    } else {
                        riders[2].plan = 1;
                        riders[3].plan = 2;
                    }
                } else {
                    if (riders[3].place >= riders[2].place) {
                        riders[2].plan = 1;
                        riders[3].plan = 2;
                    } else {
                        riders[2].plan = 2;
                        riders[3].plan = 1;
                    }
                }
                riders[2].plan_target = 1;
                riders[3].plan_target = 1;
            } else {
                if (riders[0].place == 3) {
                    if (riders[3].place >= riders[2].place) {
                        riders[2].plan = 2;
                        riders[3].plan = 1;
                    } else {
                        riders[2].plan = 1;
                        riders[3].plan = 2;
                    }
                } else {
                    if (riders[3].place >= riders[2].place) {
                        riders[2].plan = 1;
                        riders[3].plan = 2;
                    } else {
                        riders[2].plan = 2;
                        riders[3].plan = 1;
                    }
                }
                riders[2].plan_target = 0;
                riders[3].plan_target = 0;
            }
            break;
        case 3:
            riders[3].plan_target = 0;
            riders[3].plan = 1;
            if (riders[riders[3].plan_target].place < riders[1].place) {
                riders[3].plan_target = 1;
            }
            if (riders[riders[3].plan_target].place < riders[2].place) {
                riders[3].plan_target = 2;
            }
            break;
        }
        for (i = 0; i < 4; i++) {
            if (riders[i].by_computer != 0) {
                switch (riders[i].plan) {
                case 0:
                    riders[i].plan_order = 0;
                    break;
                case 1:
                    riders[i].plan_order = 0;
                    dx = riders[riders[i].plan_target].pos.x - riders[i].pos.x;
                    dz = riders[riders[i].plan_target].pos.z - riders[i].pos.z;
                    if (dx >= NEAR || dx <= -NEAR || dz >= NEAR || dz <= -NEAR) {
                        if (riders[riders[i].plan_target].place < riders[i].place) {
                            riders[i].plan_order = 1;
                        } else {
                            riders[i].plan_order = 2;
                        }
                    }
                    break;
                case 2:
                    if (player_count == 1) {
                        if (riders[0].place < riders[i].place) {
                            riders[i].plan_order = 0;
                        } else {
                            riders[i].plan_order = 3;
                        }
                    } else {
                        riders[i].plan_order = 3;
                    }
                    break;
                }
                if (riders[i].character == NO_PLAN_MODEL) {
                    riders[i].plan_order = 0;
                }
            }
        }
    }
}

/*
 * @routine 8007BB08 ComputerMarkCheck
 * WHAT IT DOES: Sees whether a computer rider has come up to a mark on the
 *   course, and tells it what to do there.
 * HOW: Goes through the course's marks. One whose cell the rider is on, or up to
 *   two short of, and that is not done yet, is turned into the mark's own axes; the
 *   rider has reached it when it stands less than MARK_REACH in front. Each mark
 *   is done once: marks_done keeps a bit for it, cleared by bit 12 of flags.
 * Entry: the rider. Exit: mark_reached 1 when a mark was reached, else 0; mark_deed the
 *   deed.
 */
void ComputerMarkCheck(Player *p) {
    PlanMark *mark;
    s32 i;
    s32 x;
    s32 y;
    s32 z;
    s32 sine;
    s32 cosine;
    s16 angle;

    if (p->flags & 0x1000) {
        p->marks_done = 0;
    }
    p->mark_reached = 0;
    mark = computer_marks[course];
    i = 0;
    while (1) {
        if (mark[i].cell == -1) {
            return;
        }
        if (!(p->marks_done & (1 << i)) && mark[i].cell >= p->path_piece && mark[i].cell - 3 < p->path_piece) {
            SegmentCornerGet(mark[i].cell, &x, &y, &z, &angle);
            x = p->pos.x - x;
            y = p->pos.y - y;
            z = p->pos.z - z;
            sine = Sine(-angle);
            cosine = Cosine(-angle);
            z = (-(s64)sine * x + (s64)cosine * z) / 0x1000;
            if (z < MARK_REACH && z > 0) {
                p->marks_done |= 1 << i;
                p->mark_reached = 1;
                p->mark_deed = mark[i].deed;
                break;
            }
        }
        i++;
    }
}

/*
 * @routine 8007BCFC ComputerLaneFollow
 * WHAT IT DOES: Gives how far to the side of the course's middle a computer
 *   rider should keep at a cell, moving there step by step.
 * HOW: Reads the lane's table and lets lane_offset follow by at most SIDE_STEP in two
 *   ticks: it is called in each. Course
 *   7 has four fixed lanes instead.
 * Entry: the lane 0 to 3, the cell, the rider's number. Exit: the offset; lane_offset.
 */
s32 ComputerLaneFollow(s32 lane, s32 cell, s32 player) {
    s32 step;
    s8 *line;

    if (course == FIXED_LANES_COURSE) {
        if (lane == 0) {
            return -0xC0000;
        }
        if (lane == 1) {
            return 0xC0000;
        }
        if (lane == 2) {
            return -0x240000;
        }
        if (lane == 3) {
            return 0x240000;
        }
    }
    line = lane_offsets[course * 4 + lane];
    step = line[cell];
    step <<= 18;
    step -= riders[player].lane_offset;
    if (step > TickStep(SIDE_STEP)) {
        step = TickStep(SIDE_STEP);
    }
    if (step < -TickStep(SIDE_STEP)) {
        step = -TickStep(SIDE_STEP);
    }
    riders[player].lane_offset += step;
    return riders[player].lane_offset;
}

/*
 * @routine 8007BDE4 ComputerLaneOffset
 * WHAT IT DOES: Gives how far to the side of the course's middle a lane lies at
 *   a cell.
 * HOW: As ComputerLaneFollow, at once.
 * Entry: the lane 0 to 3, the cell. Exit: the offset.
 */
s32 ComputerLaneOffset(s32 lane, s32 cell) {
    s8 *line;

    if (course == FIXED_LANES_COURSE) {
        if (lane == 0) {
            return -0xC0000;
        }
        if (lane == 1) {
            return 0xC0000;
        }
        if (lane == 2) {
            return -0x240000;
        }
        if (lane == 3) {
            return 0x240000;
        }
    }
    line = lane_offsets[course * 4 + lane];
    return line[cell] << 18;
}
