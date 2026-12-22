/* A rider's coins and his points. Riders that have reached the goal (goal_place) get
 * no more of either. */
#include "sbk2.h"

#define MOST_COINS 99999
#define MOST_POINTS 9999

/*
 * @routine 80059A48 PurseAddCoins
 * WHAT IT DOES: Gives a rider coins, or takes some.
 * HOW: Keeps the sum between 0 and the most that can be shown.
 * Entry: the rider, how many, below 0 to take. Exit: nothing.
 */
void PurseAddCoins(Player *p, s32 amount) {
    if (p->goal_place == 0) {
        p->coins += amount;
        if (p->coins > MOST_COINS) {
            p->coins = MOST_COINS;
        }
        if (p->coins < 0) {
            p->coins = 0;
        }
    }
}

/*
 * @routine 80059A88 PurseAddPoints
 * WHAT IT DOES: Gives a rider points, or takes some.
 * HOW: Keeps the sum between 0 and the most that can be shown.
 * Entry: the rider, how many, below 0 to take. Exit: nothing.
 */
void PurseAddPoints(Player *p, s32 amount) {
    if (p->goal_place == 0) {
        p->points += amount;
        if (p->points > MOST_POINTS) {
            p->points = MOST_POINTS;
        }
        if (p->points < 0) {
            p->points = 0;
        }
    }
}

/*
 * @routine 80059AC4 PurseCountCoins
 * WHAT IT DOES: Tells how many coins a rider has.
 * HOW: Those of one who has reached the goal do not count.
 * Entry: the rider. Exit: his coins.
 */
s32 PurseCountCoins(Player *p) {
    if (0 == p->goal_place) {
        return p->coins;
    } else {
        return 0;
    }
}
