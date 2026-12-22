/* Who rides where: how far each rider is down the course, the order they are in,
 * and the end of the race for each. */
#include "sbk.h"

#define FINISHED 0x40
#define ON_BRANCH 0x4000000

/* What is fixed for each course; only its first field is used here. */
typedef struct CourseInfo {
    s16 end_segment;
    u8 pad02[0x46];
} CourseInfo; /* 0x48 */

/* Whether a player's camera is shown: byte 0xAC of each, so the rest of this
 * record lies in the next camera. */
typedef struct ShownFlag {
    s8 shown;
    u8 pad01[0xAF];
} ShownFlag; /* 0xB0 */

extern CourseInfo course_info[];
extern u8 menu_mode;           /* the kind of race */
extern ShownFlag camera_shown[];
extern s16 course;          /* the course being raced */
extern s16 lap_count;          /* laps to ride */
extern s8 rider_count;           /* riders in the race */
extern u8 replay_on;           /* a replay is running */
extern u8 race_order[4];        /* the riders, first to last */
extern s32 scene_signal;          /* the race's flags */

void ViewSignInit(Object *o);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);

/*
 * @routine 80087600 RaceAlongGet
 * WHAT IT DOES: Says how far down the course a rider is, so that riders on a
 *   side way can be told apart from those on the main one.
 * HOW: Eight steps to a segment. Side ways have segments of their own at the end
 *   of the list; course by course they are laid beside the stretch of the main
 *   way they pass, scaled to its length. A piece that lies across the start is
 *   counted backwards, and then the second number changes sign.
 * Entry: rider; at, where to put the distance; side, the finer number beside it.
 *   Exit: nothing.
 */
void RaceAlongGet(s32 rider, s32 *at, s32 *side) {
    *at = riders[rider].path_piece * 8;
    *side = riders[rider].piece_along;
    switch (course) {
    case 0:
        if (*at >= 0x580) {
            *at = 0x598 - *at;
            *side = -*side;
        }
        break;
    case 1:
        if (*at >= 0x4A8) {
            *at = 0x4A8 - *at;
            *side = -*side;
        }
        break;
    case 2:
        if (*at >= 0x490 && *at <= 0x4B8) {
            *at = 0x490 - *at;
            *side = -*side;
        } else if (*at >= 0x4C0 && *at <= 0x4D0) {
            *at = (*at - 0x4C0) * 0x38 / 0x10 + 0x80;
        } else if (*at >= 0x4D8 && *at <= 0x5C0) {
            *at = (*at - 0x4D8) * 0x120 / 0xE8 + 0x188;
        } else if (*at >= 0x5C8 && *at <= 0x620) {
            *at = (*at - 0x5C8) * 0x58 / 0x58 + 0x290;
        }
        break;
    case 3:
        if (*at >= 0x628 && *at <= 0x648) {
            *at = 0x628 - *at;
            *side = -*side;
        } else if (*at >= 0x650 && *at <= 0x7D0) {
            *at = (*at - 0x650) * 0x138 / 0x180 + 0x60;
        } else if (*at >= 0x7D8 && *at <= 0x8E0) {
            *at = (*at - 0x7D8) * 0xB8 / 0x108 + 0x2F0;
        } else if (*at >= 0x8E8 && *at <= 0x920) {
            *at = (*at - 0x8E8) * 0x68 / 0x38 + 0x520;
        }
        break;
    case 4:
        if (*at >= 0x618 && *at <= 0x640) {
            *at = 0x618 - *at;
            *side = -*side;
        }
        if (*at >= 0x648 && *at <= 0x698) {
            *at = (*at - 0x648) * 0x70 / 0x50 + 0x380;
        }
        break;
    case 5:
        if (*at >= 0x6D0 && *at <= 0x6F8) {
            *at = 0x6F8 - *at;
            *side = -*side;
        }
        if (*at >= 0x700 && *at <= 0x7E8) {
            *at = (*at - 0x700) * 0xD0 / 0xE8 + 0x1A0;
        } else if (*at >= 0x7F0 && *at <= 0xA00) {
            *at = (*at - 0x7F0) * 0x280 / 0x210 + 0x2C8;
        } else if (*at >= 0xA08 && *at <= 0xA38) {
            *at = (*at - 0xA08) * 0x48 / 0x30 + 0x550;
        }
        break;
    case 6:
        if (*at >= 0x7B8 && *at <= 0x7E0) {
            *at = 0x7F8 - *at;
            *side = -*side;
        }
        break;
    case 8:
        if (*at >= 0x1F0 && *at <= 0x218) {
            *at = 0x1F0 - *at;
            *side = -*side;
        }
        break;
    }
}

/*
 * @routine 80087AFC RaceOrderSort
 * WHAT IT DOES: Puts the riders in order, first to last.
 * HOW: Sorts them by last frame's order, then by laps, distance and the finer
 *   number, so that equals keep their places; one who has finished keeps his.
 *   Before the start they stand in the order they were made.
 * Entry: nothing. Exit: nothing; race_order lists the riders and place is each
 *   one's place, 0 for the first.
 */
void RaceOrderSort(void) {
    s8 order[4];
    s32 at[4];
    s32 side[4];
    s32 i;
    s32 j;
    s32 kept;

    if (menu_mode != 2) {
        if (scene_signal & 1) {
            race_order[0] = 0;
            race_order[1] = 1;
            race_order[2] = 2;
            race_order[3] = 3;
        } else {
            order[0] = 0;
            order[1] = 1;
            order[2] = 2;
            order[3] = 3;
            for (i = 0; i < rider_count; i++) {
                RaceAlongGet(i, &at[i], &side[i]);
                if (riders[i].flags & ON_BRANCH) {
                    at[i] += riders[i].lift_lead;
                }
            }
            for (i = 0; i < rider_count - 1; i++) {
                for (j = i + 1; j < rider_count; j++) {
                    if (riders[order[j]].place < riders[order[i]].place) {
                        kept = order[i];
                        order[i] = order[j];
                        order[j] = kept;
                    }
                }
            }
            for (i = 0; i < rider_count - 1; i++) {
                for (j = i + 1; j < rider_count; j++) {
                    if (!(riders[order[i]].flags & FINISHED) && !(riders[order[j]].flags & FINISHED)) {
                        if (riders[order[i]].lap < riders[order[j]].lap) {
                            kept = order[i];
                            order[i] = order[j];
                            order[j] = kept;
                        } else if (riders[order[i]].lap == riders[order[j]].lap) {
                            if (at[order[i]] < at[order[j]]) {
                                kept = order[i];
                                order[i] = order[j];
                                order[j] = kept;
                            } else if (at[order[i]] == at[order[j]]) {
                                if (side[order[i]] < side[order[j]]) {
                                    kept = order[i];
                                    order[i] = order[j];
                                    order[j] = kept;
                                }
                            }
                        }
                    }
                }
            }
            for (i = 0; i < rider_count; i++) {
                riders[order[i]].place = i;
                race_order[i] = riders[order[i]].number;
            }
        }
    }
}

/*
 * @routine 80087E14 RaceFinishCheck
 * WHAT IT DOES: Ends the race for a rider who crosses the line on his last lap.
 * HOW: On the last lap, in the course's end segment and not down (flag 0x1000),
 *   he gets the flag FINISHED; outside a replay some players get an object too.
 * Entry: the rider. Exit: nothing.
 */
void RaceFinishCheck(Player *p) {
    Object *o;

    if (!(p->flags & FINISHED) && p->lap >= lap_count - 1 && p->path_piece == course_info[course].end_segment && !(p->flags & 0x1000)) {
        p->flags |= FINISHED;
        if (replay_on == 0 && camera_shown[p->number].shown != 0) {
            o = ObjectMake(ViewSignInit, 6, 100);
            if (o != NULL) {
                o->arg = p->number;
            }
        }
    }
}
