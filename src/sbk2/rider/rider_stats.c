/* What a rider can do: his own numbers and his board's, turned into what the
 * ride works with. */
#include "sbk2.h"

typedef struct Race {
    /* 0x00 */ u8 pad00[0x7A];
    /* 0x7A */ u8 mode;
} Race;

#define MODE_ONE_RIDER 11 /* the riders do not count, one row of numbers does */

/* a row: top speed, two of its small numbers, and three from 0 to 100 */
extern u8 board_rider_stats[18][9][6]; /* by board, then by rider */
extern u8 one_rider_stats[][6];

/*
 * @routine 80058690 RiderSetStats
 * WHAT IT DOES: Works out a rider's numbers for the ride.
 * HOW: Each of the four large ones is a base and a share of up to 100 hundredths. A rider the computer plays (by_computer) gets one of them fixed.
 * Entry: the rider. Exit: nothing.
 */
void RiderSetStats(Player *p) {
    Race *race;
    u8 (*table)[6];
    s32 rider;

    race = SceneMemory();
    if (race->mode == MODE_ONE_RIDER) {
        table = one_rider_stats;
        rider = 0;
    } else {
        table = board_rider_stats[p->board];
        rider = p->body_kind;
    }
    p->stat_speed = table[rider][0] * 0x56666 / 100 + 0xEB333;
    p->turn_sharpness = table[rider][1] + 25;
    p->turn_width = table[rider][2] + 1;
    p->friction_across = table[rider][3] * 0x8000 / 100 + 0x1000;
    if (p->by_computer != 0) {
        p->friction_across = 0xC000;
    }
    p->gravity_own = table[rider][4] * 0x4000 / 100 + 0x3000;
    p->jump_strength = table[rider][5] * 0x20000 / 100 + 0x28000;
}

/*
 * @routine 80058804 RiderTopSpeed
 * WHAT IT DOES: Works out the top speed of a rider on a board, for a menu to show.
 * HOW: The first of the numbers RiderSetStats works out, and by the same table.
 * Entry: the rider, the board. Exit: the speed.
 */
s32 RiderTopSpeed(s32 rider, s32 board) {
    Race *race;
    u8 (*table)[6];

    race = SceneMemory();
    if (race->mode == MODE_ONE_RIDER) {
        table = one_rider_stats;
        rider = 0;
    } else {
        table = board_rider_stats[board];
    }
    return table[rider][0] * 0x56666 / 100 + 0xEB333;
}
