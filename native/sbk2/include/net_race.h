/* net_race.h: what the machines of a network agree on, beside the pads (system/net_play.c), and
 * what the screens that lead to a race share (menu/net_flow.c, net_menu.c, net_lobby.c). */
#ifndef SBK2_NET_RACE_H
#define SBK2_NET_RACE_H
#include "types.h"
#include "net.h"

enum { NET_RIDERS = 9, NET_BOARDS = 18, NET_COURSES = 15 };      /* all that can be chosen: nobody's saved game is asked */

/* what the host has chosen, for all to see (NetView.setup), and as it was when the race began (race_setup) */
typedef struct NetChoice {
    u8 course;
    u8 laps;
    u8 seeds[2];            /* where the race's random numbers begin */
    u8 no_coins;            /* the host's options */
    u8 no_shops;
    u8 choosing;            /* 1: the host is at the choice of the course */
    u8 seated;              /* the places whose rider is told below, a bit each */
    u8 riders[NET_PLACES];  /* who rides for each place, nobody twice */
    u8 wins[NET_PLACES];    /* races won since he came */
    u8 boards[NET_PLACES];
    u8 ready;               /* the places that are ready for the next race, a bit each */
} NetChoice;

/* what a player tells the others (NetView.block) */
typedef struct NetWish {
    u8 told;                /* 1: he has. (Before that a place is all 0) */
    u8 rider;               /* whom he would like to be */
    u8 board;               /* what he rides on: any, also one that another has */
    u8 ready;               /* 1: he is ready */
    u8 round;               /* for the race after this one (NetView.round): what he said before the last counts no more */
} NetWish;

/* how a screen ended, for the scene that made it */
enum { NET_WENT_ON = 1, NET_TO_COURSES = 2, NET_TO_RACE = 3, NET_TO_BOARDS = 4, NET_WENT_BACK = 0xFF };

u8 NetBoardDesign(u8 board);
void NetRaceEnter(const NetView *view);          /* system/net_play.c */

#endif
