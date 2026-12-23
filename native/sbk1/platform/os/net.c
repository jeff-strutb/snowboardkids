/* net.c: play over the local network (include/machine.h; the menus are src/menu/net_*.c, the
 * race's part src/race/net_race.c).
 *
 * One machine has the game, the others are its guests, and all of it goes over UDP. There are
 * two parts.
 *
 *   The lobby. The host keeps it: who is there, each one's rider and board, the course. He
 *   sends all of it to every guest 20 times a second, so nothing is lost when a datagram is. A
 *   guest answers each with what he wants, numbered; the host says which number he has seen to,
 *   and until then the guest is shown his own wish.
 *
 *   The race. Every machine runs the whole race by itself, and all of them the same one: from
 *   the same start, in whole numbers, a tick moves on by the four controllers alone. So only
 *   those are sent. What a player presses in tick t counts in tick t + delay. A guest sends his
 *   to the host; when the host has everyone's for a tick he closes it and sends that to all.
 *   Nobody runs a tick he has not got closed, so nobody is ever elsewhere than the others; he
 *   who is ahead waits. Each datagram holds all that the other has not yet said he has, so a
 *   lost one costs a sixtieth of a second. Who leaves or is lost is gone from a tick on that
 *   the host names, in the closed tick itself, and there everyone gives his rider to the
 *   computer. Every 16 ticks a sum of the riders goes along; where two differ the race is
 *   stopped for all, in the same tick. So it is when the host quits it.
 *
 * A game is found by asking: a broadcast, and each address of the own network by itself, a few
 * at a time, for not every system lets an app broadcast (iOS) and not every router passes one
 * on. The host only answers. Telephones close by are asked over Bluetooth too, where no network
 * is needed (near.h): a link to one has an address like any other, and the rest is the same.
 *
 * All of this runs on a thread of its own, which goes on while the game loads or stands still.
 * The game's thread looks at the state and leaves orders, under the one lock.
 *
 *   SBK_NET_ASK=A.B.C.D   ask there too (a game in another network)
 *   SBK_NET_LOSS=N        lose N of 100 datagrams (a test)
 *   SBK_NET_LAG=N         and hold each back so many ms, up to twice that */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "host.h"
#include "machine.h"
#include "near.h"
#include "plat.h"
#include "sbk_syms.h"

#define VERSION 3                   /* of what is sent and of how a race runs: two that differ do not play */
#define MAGIC 0x4E314B53u           /* "SK1N" */
#define PORT 26197
#define PORTS 4                     /* so many games on one machine can be found */

#define MS 1000000ull
#define SAYS (50 * MS)              /* the lobby, this often */
#define RESENDS (15 * MS)           /* the race, when nothing new made it go */
#define JOINS (250 * MS)
#define NO_ANSWER (4000 * MS)
#define LOST (6000 * MS)            /* nothing heard for so long: he is gone */
#define STUCK (10000 * MS)          /* there, but his game does not go on */
#define ASKS (3000 * MS)            /* each address, this often */
#define FORGETS (7000 * MS)         /* a game that no longer answers */
#define NEAR_ASKS (500 * MS)        /* a telephone close by */
#define SWEEP 8                     /* addresses at a time */

#define RING 256                    /* ticks kept; a power of two */
#define AT(t) ((t) & (RING - 1))
#define MOST_TICKS 40               /* in a datagram */
#define SUM_EVERY 16
#define SUMS 16
#define LEAST_DELAY 3
#define MOST_DELAY 9
#define STOP 0x80                   /* in a tick's mask of who is gone: the race stops here */
#define QUIT 0x40                   /* and so it does, because the host wants it to */

enum { SAY_ASK = 1, SAY_GAME, SAY_JOIN, SAY_NO, SAY_LOBBY, SAY_WISH, SAY_PADS, SAY_TICKS, SAY_BYE };
enum { ORDER_NONE, ORDER_HOST, ORDER_SEARCH, ORDER_JOIN, ORDER_LEAVE };

typedef struct Found {
    host_addr at;
    uint32_t session;
    uint64_t heard;
    NetGame game;
} Found;

typedef struct Guest {              /* by his place in the lobby; the host himself has the first */
    host_addr at;
    uint32_t key;
    uint64_t heard;
    uint32_t trip[16];              /* the last times there and back, ms */
    int trips;
    uint16_t wish;                  /* the last one seen to */
    uint16_t raced;                 /* the race he is through with */
} Guest;

typedef struct Pad {
    uint16_t buttons;
    int8_t x, y;
} Pad;

typedef struct Race {
    int on;                         /* there is one, or somebody still needs its ticks */
    int playing;                    /* the game here is in it */
    int players, me, delay;
    NetLobby lobby;                 /* as it was when it began, the same for all */
    Pad pad[RING][NET_PLAYERS];
    uint8_t gone[RING];             /* who is, by bits, and STOP and QUIT */
    uint32_t got[NET_PLAYERS];      /* the ticks there are of each player's */
    uint32_t closed;                /* the ticks that are closed */
    uint32_t has[NET_PLAYERS];      /* host: the closed ticks a guest has. A guest, [0]: those of
                                       his own the host has */
    uint32_t tick;                  /* the game's next */
    uint8_t gone_now;
    struct { uint32_t tick, sum; } sum[NET_PLAYERS][SUMS];
    uint64_t moved;                 /* when a tick was last closed */
    uint64_t sent;
} Race;

static host_mutex *N;
static host_cond *s_news;           /* a tick was closed, or something ended */
static int s_started;
static int s_order;
static int s_state;                 /* NET_* */
static int s_ended;                 /* why it did, NET_WHY_*, until the game has asked */
static int s_host;
static int s_port;
static uint32_t s_session, s_key;

static Found s_found[NET_GAMES];
static int s_founds;
static uint64_t s_asked;            /* when the round of asking began */
static uint64_t s_near_asked;
static uint32_t s_sweep;            /* how far it is */

static host_addr s_server;          /* a guest's */
static uint64_t s_heard, s_joined;
static uint32_t s_last;             /* the number of the last lobby heard */
static uint16_t s_wish, s_wish_done;
static NetPlayer s_wanted;
static uint16_t s_raced;

static NetLobby s_lobby;
static Guest s_guest[NET_PLAYERS];
static uint32_t s_count;            /* the lobby's sayings */
static uint64_t s_said;

static Race R;

/* ---- a datagram ---------------------------------------------------------------------- */
typedef struct Note {
    uint8_t b[1200];
    int n, at;
    int bad;                        /* read past its end */
} Note;

static void put8(Note *m, uint32_t v)
{
    if (m->n < (int)sizeof m->b)
        m->b[m->n++] = (uint8_t)v;
}
static void put16(Note *m, uint32_t v) { put8(m, v); put8(m, v >> 8); }
static void put32(Note *m, uint32_t v) { put16(m, v); put16(m, v >> 16); }
static uint32_t get8(Note *m)
{
    if (m->at >= m->n) {
        m->bad = 1;
        return 0;
    }
    return m->b[m->at++];
}
static uint32_t get16(Note *m) { uint32_t a = get8(m); return a | get8(m) << 8; }
static uint32_t get32(Note *m) { uint32_t a = get16(m); return a | get16(m) << 16; }

static void begin(Note *m, int what)
{
    m->n = m->at = m->bad = 0;
    put32(m, MAGIC);
    put8(m, what);
}

static uint32_t chance(void)
{
    static uint64_t x;
    if (!x)
        x = host_ticks_ns() ^ (uint64_t)time(NULL) << 20 ^ (uint64_t)(uintptr_t)&x ^ 0x9E3779B97F4A7C15ull;
    x ^= x << 13;
    x ^= x >> 7;
    x ^= x << 17;
    return (uint32_t)(x >> 16);
}

/* (a test's bad network) */
typedef struct Held { uint64_t due; host_addr to; int n; uint8_t b[1200]; } Held;
static Held *s_held;
#define HELDS 512
static int s_loss = -1, s_lag;

static void send_now(host_addr to, const uint8_t *b, int n)
{
    if (NEAR_IS(to.ip))
        near_send(NEAR_LINK(to.ip), b[4], b, n);        /* (what kind it is follows MAGIC) */
    else if (!near_alone())
        host_net_send(to, b, n);
}

static void say(host_addr to, const Note *m)
{
    int i;
    if (s_loss < 0) {
        const char *e = getenv("SBK_NET_LOSS");
        s_loss = e ? atoi(e) : 0;
        e = getenv("SBK_NET_LAG");
        s_lag = e ? atoi(e) : 0;
        if (s_lag)
            s_held = (Held *)calloc(HELDS, sizeof *s_held);
    }
    if (s_loss && (int)(chance() % 100) < s_loss)
        return;
    if (s_held) {
        for (i = 0; i < HELDS; i++)
            if (!s_held[i].due) {
                s_held[i].due = host_ticks_ns() + (s_lag + chance() % (s_lag + 1)) * MS;
                s_held[i].to = to;
                s_held[i].n = m->n;
                memcpy(s_held[i].b, m->b, (size_t)m->n);
                break;
            }
        return;
    }
    send_now(to, m->b, m->n);
}

static void held_send(uint64_t now)
{
    int i;
    if (!s_held)
        return;
    for (i = 0; i < HELDS; i++)
        if (s_held[i].due && s_held[i].due <= now) {
            s_held[i].due = 0;
            send_now(s_held[i].to, s_held[i].b, s_held[i].n);
        }
}

static int same(host_addr a, host_addr b) { return a.ip == b.ip && a.port == b.port; }

static int machine_kind(void)
{
#if defined(__ANDROID__)
    return NET_ANDROID;
#elif defined(_WIN32)
    return NET_WINDOWS;
#elif defined(__APPLE__)
    float scale, safe[4];
    return host_touch(&scale, safe) ? NET_IOS : NET_MAC;
#else
    return NET_LINUX;
#endif
}

/* ---- the end of it ------------------------------------------------------------------- */
static void bye(host_addr to, uint32_t key, int why)
{
    Note m;
    int i;
    begin(&m, SAY_BYE);
    put32(&m, s_session);
    put32(&m, key);
    put8(&m, why);
    for (i = 0; i < 3; i++)             /* (nobody asks for it again) */
        send_now(to, m.b, m.n);
}

static void ended(int why)
{
    if (s_state == NET_OFF)
        return;
    sbk_log("net: ended, %d\n", why);
    s_state = NET_OFF;
    s_ended = why;
    memset(&R, 0, sizeof R);
    host_net_close();
    near_close();
    host_cond_broadcast(s_news);
}

static void leave(void)
{
    int i;
    if (s_state == NET_OFF)
        return;
    if (s_host) {
        for (i = 1; i < NET_PLAYERS; i++)
            if (s_guest[i].key)
                bye(s_guest[i].at, s_guest[i].key, NET_WHY_HOST_LEFT);
    } else if (s_state == NET_LOBBY || s_state == NET_RACE || s_state == NET_JOINS) {
        bye(s_server, s_key, NET_WHY_NONE);
    }
    ended(NET_WHY_NONE);
}

/* ---- the race -------------------------------------------------------------------------- */
static void race_make(const NetLobby *lobby)
{
    int i;
    memset(&R, 0, sizeof R);
    R.on = 1;
    R.lobby = *lobby;
    R.players = lobby->players;
    R.me = lobby->me;
    R.delay = lobby->delay;
    for (i = 0; i < NET_PLAYERS; i++)
        R.got[i] = (uint32_t)R.delay;   /* nothing is pressed in the first ones */
    R.has[0] = (uint32_t)R.delay;
    if (s_host)
        for (i = 1; i < NET_PLAYERS; i++)
            R.has[i] = 0;
    R.moved = host_ticks_ns();
    s_state = NET_RACE;
    sbk_log("net: race %d, %d players, I am %d, delay %d\n", lobby->race, R.players, R.me, R.delay);
}

/* a guest's race: what he pressed and the host does not have yet */
static void pads_say(uint64_t now)
{
    Note m;
    uint32_t first = R.has[0], count = R.got[R.me] - first, i;
    uint32_t last = R.tick / SUM_EVERY * SUM_EVERY;
    int k;
    if (count > MOST_TICKS)
        count = MOST_TICKS;
    begin(&m, SAY_PADS);
    put32(&m, s_session);
    put32(&m, s_key);
    put16(&m, R.lobby.race);
    put32(&m, R.closed);
    /* the last two sums, so that one can be lost */
    for (k = 0; k < 2; k++) {
        uint32_t t = last - (uint32_t)k * SUM_EVERY, s = t / SUM_EVERY % SUMS;
        int there = last >= (uint32_t)k * SUM_EVERY && t && R.sum[R.me][s].tick == t;
        put32(&m, there ? t : 0);
        put32(&m, there ? R.sum[R.me][s].sum : 0);
    }
    put32(&m, first);
    put8(&m, count);
    for (i = 0; i < count; i++) {
        const Pad *p = &R.pad[AT(first + i)][R.me];
        put16(&m, p->buttons);
        put8(&m, (uint8_t)p->x);
        put8(&m, (uint8_t)p->y);
    }
    say(s_server, &m);
    R.sent = now;
}

/* the host's: the closed ticks each guest does not have yet */
static void ticks_say(uint64_t now, int all)
{
    int g, k;
    for (g = 1; g < R.players; g++) {
        Note m;
        uint32_t first = R.has[g], count = R.closed - first, i;
        if (!s_guest[g].key || (R.gone_now & (1 << g)) || (!all && !count))
            continue;
        if (count > MOST_TICKS)
            count = MOST_TICKS;
        begin(&m, SAY_TICKS);
        put32(&m, s_session);
        put16(&m, R.lobby.race);
        put32(&m, R.got[g]);
        put32(&m, first);
        put8(&m, count);
        for (i = 0; i < count; i++) {
            put8(&m, R.gone[AT(first + i)]);
            for (k = 0; k < R.players; k++) {
                const Pad *p = &R.pad[AT(first + i)][k];
                put16(&m, p->buttons);
                put8(&m, (uint8_t)p->x);
                put8(&m, (uint8_t)p->y);
            }
        }
        say(s_guest[g].at, &m);
    }
    R.sent = now;
}

/* the host closes every tick he has all of */
static void ticks_close(uint64_t now)
{
    static const Pad rest;
    int any = 0, k;
    while (R.closed < R.tick + RING / 2) {
        uint32_t t = R.closed;
        for (k = 0; k < R.players; k++)
            if (!(R.gone_now & (1 << k)) && R.got[k] <= t)
                break;
        if (k < R.players)
            break;
        for (k = 0; k < NET_PLAYERS; k++)
            if (k >= R.players || (R.gone_now & (1 << k)))
                R.pad[AT(t)][k] = rest;
        R.gone[AT(t)] = R.gone_now;
        R.closed++;
        any = 1;
    }
    if (any) {
        R.moved = now;
        ticks_say(now, 1);
        host_cond_broadcast(s_news);
    }
}

/* the host: a guest's sum of a tick against his own */
static void sums_compare(void)
{
    int g, i;
    for (g = 1; g < R.players; g++)
        for (i = 0; i < SUMS; i++)
            if (R.sum[g][i].tick && R.sum[g][i].tick == R.sum[0][i].tick && !(R.gone_now & (STOP | 1 << g)) &&
                R.sum[g][i].sum != R.sum[0][i].sum) {
                fprintf(stderr, "sbk: net: player %d is out of step in tick %u\n", g + 1, R.sum[g][i].tick);
                R.gone_now |= STOP;
            }
}

/* ---- the host's lobby -------------------------------------------------------------------- */
static void lobby_say(uint64_t now)
{
    /* while they race it is the one they race by */
    const NetLobby *l = s_lobby.racing ? &R.lobby : &s_lobby;
    int g, i;
    s_count++;
    s_said = now;
    for (g = 1; g < NET_PLAYERS; g++) {
        Note m;
        if (!s_guest[g].key)
            continue;
        begin(&m, SAY_LOBBY);
        put32(&m, s_session);
        put32(&m, s_guest[g].key);
        put32(&m, s_count);
        put32(&m, (uint32_t)(now / MS));
        put16(&m, s_guest[g].wish);
        put8(&m, g);
        put8(&m, l->players);
        put16(&m, l->race);
        put8(&m, l->racing | l->choosing << 1 | l->boxes_off << 2 | l->coins_off << 3);
        put8(&m, l->course);
        put8(&m, l->laps);
        put8(&m, l->delay);
        for (i = 0; i < NET_PLAYERS; i++) {
            const NetPlayer *p = &l->player[i];
            put8(&m, p->there | p->ready << 1);
            put8(&m, p->character);
            put8(&m, p->board);
            put8(&m, p->machine);
            put8(&m, p->wins);
        }
        say(s_guest[g].at, &m);
    }
}

/* where the ports begin: for checks SBK_NET_PORT keeps groups on one machine apart */
static int first_port(void)
{
    const char *e = getenv("SBK_NET_PORT");
    int port = e ? atoi(e) : 0;
    return port > 0 && port + PORTS <= 65535 ? port : PORT;
}

static int rider_free(int character, int except)
{
    int i;
    for (i = 0; i < NET_PLAYERS; i++)
        if (i != except && s_lobby.player[i].there && s_lobby.player[i].character == character)
            return 0;
    return 1;
}

s32 MachineNetBoard(s32 character, s32 board)
{
    if (character == 5)
        return board < 12 ? 12 + board % 3 : board;
    return board < 12 ? board : board - 12;
}

static void wish_heed(int place, const NetPlayer *want)
{
    NetPlayer *p = &s_lobby.player[place];
    int ready = want->ready;
    if (want->character != p->character) {
        if (rider_free(want->character, place))
            p->character = want->character;
        else
            ready = 0;
    }
    p->board = (u8)MachineNetBoard(p->character, want->board);
    p->ready = (u8)ready;
}

/* those who went leave no gap: the others move up */
static void places_close(void)
{
    int i, to = 1;
    if (R.on)
        return;                         /* (a race knows them by their places) */
    for (i = 1; i < NET_PLAYERS; i++) {
        if (!s_guest[i].key)
            continue;
        if (i != to) {
            s_guest[to] = s_guest[i];
            s_lobby.player[to] = s_lobby.player[i];
            memset(&s_guest[i], 0, sizeof s_guest[i]);
        }
        to++;
    }
    for (i = to; i < NET_PLAYERS; i++)
        memset(&s_lobby.player[i], 0, sizeof s_lobby.player[i]);
    s_lobby.players = (u8)to;
}

static void guest_gone(int g)
{
    sbk_log("net: player %d is gone\n", g + 1);
    memset(&s_guest[g], 0, sizeof s_guest[g]);
    s_lobby.player[g].there = 0;
    if (R.on)
        R.gone_now |= (uint8_t)(1 << g);
    places_close();
}

/* everyone is back from the last race */
static void race_over_check(void)
{
    int g;
    if (!R.on || R.playing || s_lobby.racing)
        return;
    for (g = 1; g < R.players; g++)
        if (s_guest[g].key && s_guest[g].raced != R.lobby.race)
            return;
    R.on = 0;
    places_close();
}

/* the time a press needs from one guest over the host to another, in ticks, and one or two
 * for the clocks, which do not beat together */
static int delay_find(void)
{
    uint32_t most[2] = { 0, 0 }, t;
    int g, i, d;
    for (g = 1; g < NET_PLAYERS; g++) {
        if (!s_guest[g].key)
            continue;
        for (i = 0, t = 0; i < s_guest[g].trips && i < 16; i++)
            if (s_guest[g].trip[i] > t)
                t = s_guest[g].trip[i];
        if (t > most[0]) {
            most[1] = most[0];
            most[0] = t;
        } else if (t > most[1]) {
            most[1] = t;
        }
    }
    d = 2 + (int)((most[0] + most[1]) * 60 / 2000 + 1);
    return d < LEAST_DELAY ? LEAST_DELAY : d > MOST_DELAY ? MOST_DELAY : d;
}

/* ---- what comes ----------------------------------------------------------------------------- */
static void no(host_addr to, uint32_t key, int why)
{
    Note m;
    begin(&m, SAY_NO);
    put32(&m, s_session);
    put32(&m, key);
    put8(&m, why);
    say(to, &m);
}

static int guest_find(host_addr from, uint32_t key)
{
    int g;
    for (g = 1; g < NET_PLAYERS; g++)
        if (s_guest[g].key && s_guest[g].key == key && same(s_guest[g].at, from))
            return g;
    return 0;
}

static void same_game(Note *m, int *version)
{
    uint32_t v = get16(m), lo = get32(m), hi = get32(m);
    *version = v == VERSION && lo == (uint32_t)sbk_layout_hash && hi == (uint32_t)(sbk_layout_hash >> 32);
}

static void put_version(Note *m)
{
    put16(m, VERSION);
    put32(m, (uint32_t)sbk_layout_hash);
    put32(m, (uint32_t)(sbk_layout_hash >> 32));
}

static int want_get(Note *m, NetPlayer *p)
{
    memset(p, 0, sizeof *p);
    p->there = 1;
    p->character = (u8)get8(m);
    p->board = (u8)get8(m);
    p->ready = get8(m) != 0;
    p->machine = (u8)get8(m);
    return !m->bad && p->character < NET_RIDERS && p->board < NET_BOARDS && p->machine < NET_MACHINES;
}

static void want_put(Note *m, const NetPlayer *p)
{
    put8(m, p->character);
    put8(m, p->board);
    put8(m, p->ready);
    put8(m, p->machine);
}

static void host_hears(host_addr from, int what, Note *m, uint64_t now)
{
    uint32_t key, i;
    NetPlayer want;
    int g, k, fits;
    Note a;
    if (what == SAY_ASK) {
        uint32_t nonce = get32(m);
        if (m->bad)
            return;
        begin(&a, SAY_GAME);
        put32(&a, s_session);
        put32(&a, nonce);
        put_version(&a);
        put8(&a, s_lobby.players);
        put8(&a, s_lobby.racing || R.on);
        put8(&a, s_lobby.player[0].character);
        put8(&a, s_lobby.player[0].machine);
        say(from, &a);
        return;
    }
    if (get32(m) != s_session)
        return;
    key = get32(m);
    if (m->bad || !key)
        return;
    g = guest_find(from, key);
    switch (what) {
    case SAY_JOIN:
        same_game(m, &fits);
        if (g || m->bad)
            return;                     /* (he is in: the next lobby tells him) */
        if (!fits) {
            no(from, key, NET_WHY_VERSION);
            return;
        }
        if (!want_get(m, &want))
            return;
        if (s_lobby.racing || R.on) {
            no(from, key, NET_WHY_RACING);
            return;
        }
        if (s_lobby.players >= NET_PLAYERS) {
            no(from, key, NET_WHY_FULL);
            return;
        }
        g = s_lobby.players++;
        memset(&s_guest[g], 0, sizeof s_guest[g]);
        s_guest[g].at = from;
        s_guest[g].key = key;
        s_guest[g].heard = now;
        s_guest[g].raced = s_lobby.race;
        want.ready = 0;
        for (i = 0; i < NET_RIDERS && !rider_free(want.character, g); i++)
            want.character = (u8)i;
        want.board = (u8)MachineNetBoard(want.character, want.board);
        s_lobby.player[g] = want;
        sbk_log("net: player %d is here\n", g + 1);
        lobby_say(now);
        return;
    case SAY_WISH:
        if (!g) {
            bye(from, key, NET_WHY_LOST);       /* he was given up; he is to know */
            return;
        }
        {
            uint32_t stamp = get32(m);
            uint16_t number = (uint16_t)get16(m), raced = (uint16_t)get16(m);
            if (!want_get(m, &want))
                return;
            s_guest[g].heard = now;
            s_guest[g].trip[s_guest[g].trips++ & 15] = (uint32_t)(now / MS) - stamp > 1000 ? 1000 : (uint32_t)(now / MS) - stamp;
            if (s_guest[g].trips == 32)
                s_guest[g].trips = 16;
            if (raced == s_lobby.race)
                s_guest[g].raced = raced;
            if (!s_lobby.racing && !R.on && (int16_t)(number - s_guest[g].wish) > 0) {
                wish_heed(g, &want);
                s_guest[g].wish = number;
            }
            race_over_check();
        }
        return;
    case SAY_PADS:
        if (!g || !R.on || g >= R.players || (R.gone_now & (1 << g)) || get16(m) != R.lobby.race)
            return;
        {
            uint32_t has = get32(m), first, count, t[2], sum[2];
            for (k = 0; k < 2; k++) {
                t[k] = get32(m);
                sum[k] = get32(m);
            }
            first = get32(m);
            count = get8(m);
            if (m->bad || count > MOST_TICKS || m->n - m->at < (int)count * 4)
                return;
            s_guest[g].heard = now;
            if (has > R.has[g] && has <= R.closed)
                R.has[g] = has;
            for (i = 0; i < count; i++) {
                Pad p;
                p.buttons = (uint16_t)get16(m);
                p.x = (int8_t)get8(m);
                p.y = (int8_t)get8(m);
                if (first + i == R.got[g] && R.got[g] < R.tick + RING / 2) {
                    R.pad[AT(R.got[g])][g] = p;
                    R.got[g]++;
                }
            }
            for (k = 0; k < 2; k++)
                if (t[k] && t[k] % SUM_EVERY == 0) {
                    R.sum[g][t[k] / SUM_EVERY % SUMS].tick = t[k];
                    R.sum[g][t[k] / SUM_EVERY % SUMS].sum = sum[k];
                }
            sums_compare();
            ticks_close(now);
        }
        return;
    case SAY_BYE:
        if (g)
            guest_gone(g);
        return;
    }
}

static void game_hear(host_addr from, Note *m, uint64_t now)
{
    uint32_t session = get32(m), nonce = get32(m);
    int fits, i;
    Found f;
    memset(&f, 0, sizeof f);
    same_game(m, &fits);
    f.at = from;
    f.session = session;
    f.heard = now;
    f.game.players = (u8)get8(m);
    f.game.racing = get8(m) != 0;
    f.game.character = (u8)get8(m);
    f.game.machine = (u8)get8(m);
    f.game.other = !fits;
    if (m->bad || nonce != s_key || f.game.players > NET_PLAYERS || f.game.character >= NET_RIDERS || f.game.machine >= NET_MACHINES)
        return;
    f.game.number = session;
    if (NEAR_IS(from.ip))
        snprintf(f.game.place, sizeof f.game.place, "BLUETOOTH");
    else
        snprintf(f.game.place, sizeof f.game.place, "%u.%u.%u.%u", from.ip >> 24, from.ip >> 16 & 255, from.ip >> 8 & 255, from.ip & 255);
    for (i = 0; i < s_founds; i++)
        if (s_found[i].session == session) {
            /* a network is faster than Bluetooth: it goes first while the host is heard there */
            if (NEAR_IS(from.ip) && !NEAR_IS(s_found[i].at.ip))
                return;
            if (NEAR_IS(s_found[i].at.ip))
                break;
            f.at = s_found[i].at;       /* (it may answer from more than one of its addresses) */
            memcpy(f.game.place, s_found[i].game.place, sizeof f.game.place);
            break;
        }
    if (i == NET_GAMES)
        return;
    if (i == s_founds)
        s_founds++;
    s_found[i] = f;
}

static void lobby_hear(Note *m, uint64_t now)
{
    uint32_t number = get32(m), stamp = get32(m), bits;
    uint16_t done = (uint16_t)get16(m);
    NetLobby l;
    Note a;
    int i;
    memset(&l, 0, sizeof l);
    l.me = (u8)get8(m);
    l.players = (u8)get8(m);
    l.race = (u16)get16(m);
    bits = get8(m);
    l.racing = bits & 1;
    l.choosing = bits >> 1 & 1;
    l.boxes_off = bits >> 2 & 1;
    l.coins_off = bits >> 3 & 1;
    l.course = (u8)get8(m);
    l.laps = (u8)get8(m);
    l.delay = (u8)get8(m);
    for (i = 0; i < NET_PLAYERS; i++) {
        bits = get8(m);
        l.player[i].there = bits & 1;
        l.player[i].ready = bits >> 1 & 1;
        l.player[i].character = (u8)get8(m);
        l.player[i].board = (u8)get8(m);
        l.player[i].machine = (u8)get8(m);
        l.player[i].wins = (u8)get8(m);
        if (l.player[i].character >= NET_RIDERS || l.player[i].board >= NET_BOARDS || l.player[i].machine >= NET_MACHINES)
            return;
    }
    if (m->bad || !l.me || l.me >= NET_PLAYERS || l.players > NET_PLAYERS || l.course >= NET_COURSES || !l.laps || l.laps > 9 ||
        l.delay > MOST_DELAY || (l.racing && (l.players < 2 || l.me >= l.players || l.delay < LEAST_DELAY)))
        return;
    s_heard = now;
    if (s_state == NET_JOINS) {
        s_state = NET_LOBBY;
        s_last = number - 1;
        s_wish = s_wish_done = done;
        s_raced = l.race;
        s_wanted = l.player[l.me];
        sbk_log("net: in, player %d\n", l.me + 1);
    }
    if ((int32_t)(number - s_last) > 0) {
        s_last = number;
        s_wish_done = done;
        s_lobby = l;
        if (s_wish_done == s_wish && l.player[l.me].there)
            s_wanted = l.player[l.me];
        if (!R.on && l.race != s_raced) {
            if (l.racing)
                race_make(&l);
            else
                s_raced = l.race;       /* one that was over before it was heard of here */
        }
    }
    begin(&a, SAY_WISH);
    put32(&a, s_session);
    put32(&a, s_key);
    put32(&a, stamp);
    put16(&a, s_wish);
    put16(&a, s_raced);
    want_put(&a, &s_wanted);
    say(s_server, &a);
}

static void ticks_hear(Note *m, uint64_t now)
{
    uint32_t has, first, count, i;
    int k;
    if (!R.on || get16(m) != R.lobby.race)
        return;
    has = get32(m);
    first = get32(m);
    count = get8(m);
    if (m->bad || count > MOST_TICKS || m->n - m->at < (int)count * (1 + 4 * R.players))
        return;
    s_heard = now;
    if (has > R.has[0] && has <= R.got[R.me])
        R.has[0] = has;
    for (i = 0; i < count; i++) {
        uint32_t t = first + i;
        uint8_t gone = (uint8_t)get8(m);
        int take = t == R.closed && R.closed - R.tick < RING / 2;
        for (k = 0; k < R.players; k++) {
            Pad p;
            p.buttons = (uint16_t)get16(m);
            p.x = (int8_t)get8(m);
            p.y = (int8_t)get8(m);
            /* (his own from t + delay on are there already: they are not touched) */
            if (take)
                R.pad[AT(t)][k] = p;
        }
        if (take) {
            R.gone[AT(t)] = gone;
            R.closed++;
            R.moved = now;
        }
    }
    host_cond_broadcast(s_news);
}

static void hear(host_addr from, Note *m, uint64_t now)
{
    int what;
    if (get32(m) != MAGIC)
        return;
    what = (int)get8(m);
    if (m->bad)
        return;
    if (s_host) {
        host_hears(from, what, m, now);
        return;
    }
    if (what == SAY_GAME) {
        if (s_state == NET_SEARCHES)
            game_hear(from, m, now);
        return;
    }
    /* the rest is from the host whose guest this is, or wants to be */
    if ((s_state != NET_JOINS && s_state != NET_LOBBY && s_state != NET_RACE) || !same(from, s_server) || get32(m) != s_session)
        return;
    if (what == SAY_TICKS) {
        ticks_hear(m, now);
        return;
    }
    if (get32(m) != s_key || m->bad)
        return;
    if (what == SAY_LOBBY) {
        lobby_hear(m, now);
    } else if (what == SAY_NO && s_state == NET_JOINS) {
        ended((int)get8(m));
    } else if (what == SAY_BYE && s_state != NET_JOINS) {
        what = (int)get8(m);
        ended(what > NET_WHY_NONE && what < NET_WHYS ? what : NET_WHY_LOST);
    }
}

/* ---- what is due -------------------------------------------------------------------------------- */
static void ask(uint32_t ip, int port)
{
    host_addr to;
    Note m;
    to.ip = ip;
    to.port = (uint16_t)port;
    begin(&m, SAY_ASK);
    put32(&m, s_key);
    say(to, &m);
}

/* A round: all at once by broadcast and on this machine itself, then every address of the
 * networks it is in, of a large one the 256 around its own */
static void search(uint64_t now)
{
    static host_net_address net[4];
    static int nets;
    const char *e;
    int i, k;
    if (now - s_near_asked >= NEAR_ASKS) {
        int link[NEAR_LINKS], links = near_links(link, NEAR_LINKS);
        s_near_asked = now;
        for (i = 0; i < links; i++)
            ask(NEAR_IP | (uint32_t)link[i], 0);
    }
    if (now - s_asked >= ASKS || !s_asked) {
        s_asked = now;
        s_sweep = 0;
        nets = host_net_addresses(net, 4);
        for (k = 0; k < PORTS; k++) {
            ask(0x7F000001u, first_port() + k);
            ask(0xFFFFFFFFu, first_port() + k);
            for (i = 0; i < nets; i++)
                if (net[i].mask < 0xFFFFFFFEu)
                    ask(net[i].ip | ~net[i].mask, first_port() + k);
        }
        if ((e = getenv("SBK_NET_ASK")) != NULL) {
            unsigned a, b, c, d;
            if (sscanf(e, "%u.%u.%u.%u", &a, &b, &c, &d) == 4)
                for (k = 0; k < PORTS; k++)
                    ask(a << 24 | (b & 255) << 16 | (c & 255) << 8 | (d & 255), first_port() + k);
        }
    }
    for (k = 0; k < SWEEP && s_sweep < 256u * (uint32_t)nets; k++, s_sweep++) {
        const host_net_address *n = &net[s_sweep / 256];
        uint32_t mask = n->mask | 0xFFFFFF00u, ip = (n->ip & mask) | ((s_sweep & 255) & ~mask);
        if ((s_sweep & 255) > ~mask || ip == n->ip || ip == (n->ip & mask) || ip == (n->ip | ~mask))
            continue;
        ask(ip, first_port());
    }
    for (i = 0; i < s_founds; i++)
        if (now - s_found[i].heard > FORGETS) {
            memmove(&s_found[i], &s_found[i + 1], (size_t)(s_founds - i - 1) * sizeof s_found[0]);
            s_founds--;
            i--;
        }
}

static void join_say(uint64_t now)
{
    Note m;
    begin(&m, SAY_JOIN);
    put32(&m, s_session);
    put32(&m, s_key);
    put_version(&m);
    want_put(&m, &s_wanted);
    say(s_server, &m);
    s_asked = now;
}

static void due(uint64_t now)
{
    int g;
    held_send(now);
    switch (s_state) {
    case NET_SEARCHES:
        search(now);
        return;
    case NET_JOINS:
        if (now - s_joined > NO_ANSWER)
            ended(NET_WHY_NO_ANSWER);
        else if (now - s_asked >= JOINS)
            join_say(now);
        return;
    case NET_LOBBY:
    case NET_RACE:
        break;
    default:
        return;
    }
    if (!s_host) {
        if (now - s_heard > LOST || (R.playing && now - R.moved > STUCK + LOST)) {
            bye(s_server, s_key, NET_WHY_NONE);
            ended(NET_WHY_LOST);
        } else if (R.on && now - R.sent >= RESENDS) {
            pads_say(now);
        }
        return;
    }
    for (g = 1; g < NET_PLAYERS; g++)
        if (s_guest[g].key && now - s_guest[g].heard > LOST) {
            bye(s_guest[g].at, s_guest[g].key, NET_WHY_LOST);
            guest_gone(g);
        }
    if (R.on) {
        if (R.playing && now - R.moved > STUCK)
            for (g = 1; g < R.players; g++)
                if (s_guest[g].key && R.got[g] <= R.closed) {
                    bye(s_guest[g].at, s_guest[g].key, NET_WHY_LOST);
                    guest_gone(g);
                }
        if (R.on)
            ticks_close(now);
        if (R.on && now - R.sent >= RESENDS)
            ticks_say(now, 0);
        race_over_check();
    }
    if (now - s_said >= SAYS)
        lobby_say(now);
}

/* ---- the thread ------------------------------------------------------------------------------------ */
static void order_do(uint64_t now)
{
    int order = s_order;
    s_order = ORDER_NONE;
    switch (order) {
    case ORDER_HOST:
        s_port = host_net_open(first_port(), PORTS);
        if (!s_port) {
            ended(NET_WHY_NO_NETWORK);
            break;
        }
        near_open(1);
        s_state = NET_LOBBY;
        s_said = 0;
        sbk_log("net: host at port %d\n", s_port);
        {
            /* a system that asks the player whether the app may use his network asks at the
               first datagram that goes out: now, not when somebody wants to join */
            host_net_address net[4];
            int i, n = host_net_addresses(net, 4);
            for (i = 0; i < n; i++)
                ask((net[i].ip & net[i].mask) + 1, first_port());
        }
        break;
    case ORDER_SEARCH:
        s_port = host_net_open(0, 1);
        if (!s_port) {
            ended(NET_WHY_NO_NETWORK);
            break;
        }
        near_open(0);
        s_asked = 0;
        break;
    case ORDER_JOIN:
        near_only(NEAR_IS(s_server.ip) ? NEAR_LINK(s_server.ip) : 0);
        s_joined = s_heard = now;
        join_say(now);
        break;
    case ORDER_LEAVE:
        leave();
        break;
    }
    host_cond_broadcast(s_news);
}

static void *net_main(void *v)
{
    (void)v;
    host_thread_interactive();
    host_mutex_lock(N);
    for (;;) {
        Note m;
        host_addr from;
        uint64_t now = host_ticks_ns();
        int n, k, link;
        if (s_order)
            order_do(now);
        if (s_state == NET_OFF) {
            host_cond_wait(s_news, N, 200);
            continue;
        }
        for (k = 0, n = 0; k < 200 && s_state != NET_OFF; k++) {
            m.at = m.bad = 0;
            n = host_net_receive(&from, m.b, sizeof m.b);
            if (n <= 0)
                break;
            m.n = n;
            hear(from, &m, now);
        }
        for (k = 0; k < 200 && s_state != NET_OFF; k++) {
            m.at = m.bad = 0;
            m.n = near_receive(&link, m.b, sizeof m.b);
            if (m.n <= 0)
                break;
            from.ip = NEAR_IP | (uint32_t)link;
            from.port = 0;
            hear(from, &m, now);
        }
        if (n < 0 && s_state != NET_OFF) {
            /* the system took it away while the app slept: a search goes on in a new one, and so
               does a guest's game over Bluetooth, which does not need it */
            if ((s_state != NET_SEARCHES && (s_host || !NEAR_IS(s_server.ip))) || !host_net_open(0, 1)) {
                ended(NET_WHY_LOST);
                continue;
            }
            s_asked = 0;
        }
        due(now);
        if (s_state == NET_OFF)
            continue;
        k = R.on || s_held ? 3 : 10;
        host_mutex_unlock(N);
        host_net_wait((uint32_t)k);
        host_mutex_lock(N);
    }
    return NULL;
}

static void started(void)
{
    if (s_started)
        return;
    s_started = 1;
    N = host_mutex_new();
    s_news = host_cond_new();
    host_thread_start(net_main, NULL);
}

static void order(int what)
{
    s_order = what;
    host_cond_broadcast(s_news);
}

int sbk_net_on(void) { return s_started && (s_state == NET_LOBBY || s_state == NET_RACE); }

void sbk_net_end(void)
{
    int i;
    if (!s_started)
        return;
    MachineNetLeave();
    for (i = 0; i < 20 && s_state != NET_OFF; i++)
        host_sleep_ms(10);
}

/* ---- the game's side -------------------------------------------------------------------------------- */
static void anew(int state, int host)
{
    s_state = state;
    s_host = host;
    s_ended = NET_WHY_NONE;
    s_founds = 0;
    s_wish = s_wish_done = 0;
    s_raced = 0;
    s_key = chance() | 1;
    memset(&s_lobby, 0, sizeof s_lobby);
    memset(s_guest, 0, sizeof s_guest);
    memset(&R, 0, sizeof R);
}

/* under the lock: a game that was just left is gone, which the thread sees to at once; else what
 * is begun right behind it would be lost */
static void left_first(void)
{
    int i;
    for (i = 0; i < 20 && s_order == ORDER_LEAVE; i++)
        host_cond_wait(s_news, N, 10);
}

void MachineNetHost(s32 character, s32 board)
{
    started();
    host_mutex_lock(N);
    left_first();
    if (s_state == NET_OFF) {
        anew(NET_OPENS, 1);
        s_session = chance() | 1;
        s_lobby.players = 1;
        s_lobby.laps = 1;
        s_lobby.player[0].there = 1;
        s_lobby.player[0].character = (u8)character;
        s_lobby.player[0].board = (u8)MachineNetBoard(character, board);
        s_lobby.player[0].machine = (u8)machine_kind();
        order(ORDER_HOST);
    }
    host_mutex_unlock(N);
}

void MachineNetSearch(void)
{
    started();
    host_mutex_lock(N);
    left_first();
    if (s_state == NET_OFF) {
        anew(NET_SEARCHES, 0);
        order(ORDER_SEARCH);
    }
    host_mutex_unlock(N);
}

s32 MachineNetNear(void)
{
    _Static_assert((int)NET_NEAR_NONE == (int)NEAR_NONE && (int)NET_NEAR_ON == (int)NEAR_ON &&
                   (int)NET_NEAR_OFF == (int)NEAR_OFF && (int)NET_NEAR_DENIED == (int)NEAR_DENIED, "near.h's");
    return near_state();
}

s32 MachineNetGames(NetGame *games, s32 most)
{
    s32 i, n = 0;
    if (!s_started)
        return 0;
    host_mutex_lock(N);
    if (s_state == NET_SEARCHES)
        for (i = 0; i < s_founds && n < most; i++)
            games[n++] = s_found[i].game;
    host_mutex_unlock(N);
    return n;
}

void MachineNetJoin(u32 number, s32 character, s32 board)
{
    int i;
    if (!s_started)
        return;
    host_mutex_lock(N);
    for (i = 0; i < s_founds && s_state == NET_SEARCHES; i++)
        if (s_found[i].session == number) {
            s_server = s_found[i].at;
            s_session = number;
            memset(&s_wanted, 0, sizeof s_wanted);
            s_wanted.there = 1;
            s_wanted.character = (u8)character;
            s_wanted.board = (u8)board;
            s_wanted.machine = (u8)machine_kind();
            s_state = NET_JOINS;
            order(ORDER_JOIN);
        }
    host_mutex_unlock(N);
}

void MachineNetLeave(void)
{
    if (!s_started)
        return;
    host_mutex_lock(N);
    if (s_state != NET_OFF)
        order(ORDER_LEAVE);
    host_mutex_unlock(N);
}

s32 MachineNetState(void)
{
    s32 r;
    if (!s_started)
        return NET_OFF;
    host_mutex_lock(N);
    /* (one that is told to go is as good as gone) */
    r = s_order == ORDER_LEAVE ? NET_OFF : s_state;
    host_mutex_unlock(N);
    if (sbk_config.headless && r != NET_OFF && !R.playing)
        host_sleep_ms(4);               /* (a run without a window has no other clock, and here others wait) */
    return r;
}

s32 MachineNetWhy(void)
{
    s32 r;
    if (!s_started)
        return NET_WHY_NONE;
    host_mutex_lock(N);
    r = s_ended;
    s_ended = NET_WHY_NONE;
    host_mutex_unlock(N);
    return r;
}

void MachineNetLobby(NetLobby *l)
{
    if (!s_started) {
        memset(l, 0, sizeof *l);
        return;
    }
    host_mutex_lock(N);
    if (s_state == NET_RACE && R.on && (R.playing || s_raced != R.lobby.race)) {
        *l = R.lobby;
    } else {
        *l = s_lobby;
        if (!s_host && s_wish != s_wish_done)
            l->player[l->me] = s_wanted;
    }
    host_mutex_unlock(N);
}

void MachineNetChoose(s32 character, s32 board, s32 ready)
{
    if (!s_started)
        return;
    host_mutex_lock(N);
    if (s_state == NET_LOBBY || (s_state == NET_RACE && !R.playing)) {
        NetPlayer want = s_host ? s_lobby.player[0] : s_wanted;
        want.character = (u8)character;
        want.board = (u8)board;
        want.ready = ready != 0;
        if (s_host) {
            if (!s_lobby.racing)
                wish_heed(0, &want);
        } else if (want.character != s_wanted.character || want.board != s_wanted.board || want.ready != s_wanted.ready) {
            s_wanted = want;
            s_wish++;
        }
    }
    host_mutex_unlock(N);
}

void MachineNetSet(s32 course, s32 laps, s32 boxes_off, s32 coins_off, s32 choosing)
{
    if (!s_started)
        return;
    host_mutex_lock(N);
    if (s_host && !s_lobby.racing) {
        s_lobby.course = (u8)course;
        s_lobby.laps = (u8)laps;
        s_lobby.boxes_off = boxes_off != 0;
        s_lobby.coins_off = coins_off != 0;
        s_lobby.choosing = choosing != 0;
    }
    host_mutex_unlock(N);
}

s32 MachineNetReady(void)
{
    s32 i, r = NET_READY;
    if (!s_started)
        return NET_NOT_READY;
    host_mutex_lock(N);
    if (!s_host || s_lobby.players < 2)
        r = NET_ALONE;
    else if (R.on)
        r = NET_NOT_READY;
    else
        for (i = 0; i < s_lobby.players; i++)
            if (!s_lobby.player[i].ready)
                r = NET_NOT_READY;
    host_mutex_unlock(N);
    return r;
}

s32 MachineNetStart(void)
{
    s32 done = 0;
    if (MachineNetReady() != NET_READY)
        return 0;
    host_mutex_lock(N);
    if (s_state == NET_LOBBY && !R.on) {
        s_lobby.racing = 1;
        s_lobby.choosing = 0;
        s_lobby.me = 0;
        if (++s_lobby.race == 0)
            s_lobby.race = 1;
        s_lobby.delay = (u8)delay_find();
        race_make(&s_lobby);
        lobby_say(host_ticks_ns());
        done = 1;
    }
    host_mutex_unlock(N);
    return done;
}

void MachineNetRaceBegin(void)
{
    if (!s_started)
        return;
    host_mutex_lock(N);
    if (R.on) {
        R.playing = 1;
        R.moved = host_ticks_ns();
    }
    host_mutex_unlock(N);
}

s32 MachineNetRaceTick(const OSContPad *mine, OSContPad pads[4], u32 sum, s32 *gone)
{
    uint64_t now, until;
    s32 r = NET_TICK_GOES;
    int k;
    if (!s_started)
        return NET_TICK_STOPS;
    host_mutex_lock(N);
    now = host_ticks_ns();
    if (s_state != NET_RACE || !R.playing) {
        host_mutex_unlock(N);
        return NET_TICK_STOPS;
    }
    if (R.got[R.me] == R.tick + (uint32_t)R.delay) {
        Pad *p = &R.pad[AT(R.got[R.me])][R.me];
        p->buttons = mine->button;
        p->x = mine->stick_x;
        p->y = mine->stick_y;
        R.got[R.me]++;
        if (R.tick && R.tick % SUM_EVERY == 0) {
            R.sum[R.me][R.tick / SUM_EVERY % SUMS].tick = R.tick;
            R.sum[R.me][R.tick / SUM_EVERY % SUMS].sum = sum;
        }
        if (s_host) {
            sums_compare();
            ticks_close(now);
        } else {
            pads_say(now);
        }
    }
    /* a tick that comes a little late is waited for here: it is better run late than not */
    until = now + (sbk_config.headless ? 1000 : 9) * MS;
    while (s_state == NET_RACE && R.playing && R.closed <= R.tick && now < until && !sbk_os_ending()) {
        host_cond_wait(s_news, N, 2);
        now = host_ticks_ns();
    }
    if (s_state != NET_RACE || !R.playing) {
        r = NET_TICK_STOPS;
    } else if (R.closed <= R.tick) {
        r = NET_TICK_WAITS;
    } else {
        *gone = R.gone[AT(R.tick)] & ~(STOP | QUIT);
        if (R.gone[AT(R.tick)] & (STOP | QUIT))
            r = NET_TICK_STOPS;
        if (R.gone[AT(R.tick)] & STOP)
            s_ended = NET_WHY_OUT_OF_STEP;
        for (k = 0; k < NET_PLAYERS; k++) {
            const Pad *p = &R.pad[AT(R.tick)][k];
            memset(&pads[k], 0, sizeof pads[k]);
            if (k < R.players) {
                pads[k].button = p->buttons;
                pads[k].stick_x = p->x;
                pads[k].stick_y = p->y;
            }
        }
        R.tick++;
    }
    host_mutex_unlock(N);
    return r;
}

void MachineNetRaceEnd(s32 winner)
{
    int i;
    if (!s_started)
        return;
    host_mutex_lock(N);
    if (R.playing) {
        R.playing = 0;
        s_state = NET_LOBBY;
        s_raced = R.lobby.race;
        if (s_host) {
            s_lobby.racing = 0;
            if (winner >= 0 && winner < NET_PLAYERS && s_lobby.player[winner].wins < 99)
                s_lobby.player[winner].wins++;
            for (i = 0; i < NET_PLAYERS; i++)
                s_lobby.player[i].ready = 0;
            race_over_check();
        } else {
            R.on = 0;
            s_wanted.ready = 0;
            s_wish++;
        }
    }
    host_mutex_unlock(N);
}

void MachineNetRaceQuit(void)
{
    if (!s_started)
        return;
    host_mutex_lock(N);
    if (R.playing && s_host) {
        sbk_log("net: the host quits race %d\n", R.lobby.race);
        R.gone_now |= QUIT;
    }
    host_mutex_unlock(N);
}
