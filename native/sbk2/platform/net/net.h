/* net.h: a game over the local network, for up to four machines.
 *
 * One machine is the host: it opens a game, the others find it and join, and it gives each a
 * place, 0 to 3 (its own is 0). Everybody sees who is there and a few bytes that each has set
 * for the others (his character, say), and what the host has set for all (the course).
 *
 * A race is played in step: every machine works out the whole of it by itself, from the same
 * start and the same controllers. So nothing is sent but what the players press: each puts
 * his controller in for a tick a little ahead (NetDelay ticks), the host puts the four of a
 * tick together, and a machine makes a tick only once it has them (NetPadsTake). Whether all
 * still have the same race is compared by a sum of it now and then (NetCheck).
 *
 * This file and net.c know nothing of the game and are the same for both of the Snowboard
 * Kids. They use host.h's clock, thread and lock and the system's sockets (BSD, Winsock):
 * nothing else, and nothing of the internet: only addresses of the network at hand. Telephones
 * play without a network too, over Bluetooth (near.h). */
#ifndef SBK_NET_H
#define SBK_NET_H

#ifdef __cplusplus
extern "C" {
#endif

#define NET_PLACES 4
#define NET_NAME 20             /* a machine's name, with its closing 0 */
#define NET_BLOCK 16            /* bytes a player sets for the others */
#define NET_SETUP 64            /* bytes the host sets for all */
#define NET_GAMES 16            /* so many games are listed */

typedef struct NetPad {
    unsigned short buttons;
    signed char x, y;
} NetPad;

/* a game that was found */
typedef struct NetGame {
    unsigned int key;           /* its number, for NetJoin; stays its own while it is listed */
    char name[NET_NAME];        /* its host's */
    unsigned char players;
    unsigned char racing;       /* a race is on: one who joins waits for the next */
    unsigned char fits;         /* 0: another version of the game, which cannot be joined */
} NetGame;

enum {                          /* NetView.phase */
    NET_OFF,
    NET_SEARCH,                 /* looks for games */
    NET_JOIN,                   /* waits for the host's answer */
    NET_IN                      /* in a game, as its host or a guest */
};

enum {                          /* NetView.why: how it came to NET_OFF */
    NET_WHY_LEFT,               /* one left it oneself, or it never began */
    NET_WHY_NO_NETWORK,         /* no socket, or its port is taken */
    NET_WHY_NO_ANSWER,          /* the host did not answer */
    NET_WHY_FULL,
    NET_WHY_VERSION,
    NET_WHY_HOST_LEFT,
    NET_WHY_LOST                /* nothing heard of the host any more */
};

/* all there is to see, as it is now. A mask has a bit for each place */
typedef struct NetView {
    unsigned char phase;
    unsigned char why;
    unsigned char me;           /* one's own place */
    unsigned char there;        /* who is in the game */
    unsigned char back;         /* who of them is not in a race (NetRaceOver) */
    unsigned char racing;       /* who takes part in the race and has not left it */
    unsigned char started;      /* who took part when it began */
    unsigned char apart;        /* 1: the race is over for all: the machines no longer have the same one, or the host has stopped it */
    unsigned char called;       /* 1: a race has begun that this machine takes part in and has not left */
    unsigned int round;         /* counts the races */
    char name[NET_PLACES][NET_NAME];
    unsigned char block[NET_PLACES][NET_BLOCK];
    unsigned char setup[NET_SETUP];         /* as the host has it now */
    unsigned char race_setup[NET_SETUP];    /* as it was when the race began */
} NetView;

/* Once, before anything else: the game's own number, the version (only the same play
 * together) and the port the host listens at. */
void NetSetUp(unsigned int game, unsigned int version, int port);

int  NetHost(void);                         /* open a game; 0 when there is no network */
int  NetSearch(void);                       /* look for games, until NetJoin or NetLeave */
enum { NET_NEAR_NONE, NET_NEAR_ON, NET_NEAR_OFF, NET_NEAR_DENIED };
/* play without a network, over Bluetooth, which the telephones have among each other. NET_NEAR_NONE:
 * not here; _OFF: it is switched off; _DENIED: the player does not allow it */
int  NetNear(void);
int  NetGames(NetGame *games, int most);    /* those there are now: how many */
int  NetJoin(unsigned int key);             /* ask to join one: NET_JOIN, then NET_IN or NET_OFF */
void NetLeave(void);                        /* out of whatever it is, the others are told */
void NetLook(NetView *view);

void NetBlockSet(const void *bytes, int size);      /* one's own, for the others */
void NetSetupSet(const void *bytes, int size);      /* the host's, for all */
/* the host begins a race for these places (race_setup is what it has set for them); 0 while one of
 * those who are there is not back from the last */
int  NetStart(unsigned char who);

/* ---- in a race ---- */
int  NetDelay(void);                        /* so many ticks ahead a pad is put in */
/* one's own pad for a tick, each once and in turn, from tick 0 on. (The ticks before
 * NetDelay are put in like any other: at rest) */
void NetPadPut(unsigned int tick, NetPad pad);
/* the four pads of a tick, and whose they are; waits for them so long at most. 0: they have
 * not come yet */
int  NetPadsTake(unsigned int tick, NetPad pads[NET_PLACES], unsigned char *there, int wait_ms);
/* 1: this machine runs ahead of the others and should leave this beat out */
int  NetAhead(void);
void NetCheck(unsigned int tick, unsigned int sum);     /* the race's sum after a tick, the same ticks everywhere */
int  NetWaiting(void);                      /* ms since a tick's pads were first waited for in vain */
void NetRaceOver(void);                     /* this machine has left the race: it goes on without it */
void NetRaceStop(void);                     /* the host's: the race is over for all (NetView.apart) */

#ifdef __cplusplus
}
#endif
#endif
