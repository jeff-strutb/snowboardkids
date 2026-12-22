/* The player's money. */
#include "sbk2.h"

#define MOST_MONEY 9999999

typedef struct {
    /* 0x00 */ s32 money;
} Game;

extern Game *session;

/*
 * @routine 8002ED30 PlayerMoneyGet
 * WHAT IT DOES: Tells how much money the player has.
 * HOW: Reads it.
 * Entry: nothing. Exit: the money.
 */
s32 PlayerMoneyGet(void) {
    return session->money;
}

/*
 * @routine 8002ED40 PlayerMoneyAdd
 * WHAT IT DOES: Gives the player money or takes some.
 * HOW: Adds and keeps the sum between 0 and 9,999,999.
 * Entry: the amount, below 0 to take. Exit: nothing.
 */
void PlayerMoneyAdd(s32 amount) {
    session->money += amount;
    if (session->money > MOST_MONEY) {
        session->money = MOST_MONEY;
    }
    if (session->money < 0) {
        session->money = 0;
    }
}
