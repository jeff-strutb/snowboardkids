/* nettest.c: the network's layer (platform/net/net.c) without the game: several of it play races of made-up pads.
 *   nettest host PLAYERS RACES TICKS     nettest join RACES TICKS [DIES_AT]
 *   env: BAD=TICK  this one's sum is wrong from there on; SBK_NET_WORSE as in net.c
 * All must end each race with the same sum.
 *   clang -fsanitize=address,undefined -Inative/sbk2/platform/net -Inative/sbk2/platform/host \
 *       -Inative/sbk2/platform/include native/sbk2/platform/net/net.c native/sbk2/platform/net/near.c \
 *       native/sbk2/tools/nettest.c native/sbk2/platform/host/posix/host_posix.c -o nettest */
#include "net.h"
#include "host.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned sum;
static int badsum = -1;
static uint64_t ms(void) { return host_ticks_ns() / 1000000; }
static int race(NetView *v, int ticks, int die, const char *who)
{
    int d = NetDelay(), t, beats = 0, skips = 0, miss = 0, worst = 0;
    uint64_t t0 = ms(), next = host_ticks_ns();
    unsigned round = v->round;
    NetPad none = {0};
    sum = v->race_setup[0];
    for (t = 0; t < d; t++)
        NetPadPut(t, none);
    int took = 0;
    for (t = 0; t < ticks;) {
        next += 16666667;
        while (host_ticks_ns() < next)
            host_sleep_ms(1);
        beats++;
        if (NetAhead()) {
            skips++;
            continue;
        }
        if (took == t) {
            NetPad p = {(unsigned short)(rand()), (signed char)(rand() % 80), (signed char)t};
            NetPadPut(t + d, p);
            took++;
        }
        NetPad q[4];
        unsigned char there;
        if (!NetPadsTake(t, q, &there, 14)) {
            NetLook(v);
            miss++;
            if (NetWaiting() > worst)
                worst = NetWaiting();
            if (v->phase != NET_IN || v->apart) {
                printf("%s out phase %d why %d apart %d tick %d\n", who, v->phase, v->why, v->apart, t);
                NetRaceOver();
                return 0;
            }
            continue;
        }
        for (int i = 0; i < 4; i++)
            sum = (sum * 31 + q[i].buttons) * 31 + (unsigned char)q[i].x + q[i].y + there * 7;
        if (t == badsum)
            sum++;
        if (t % 30 == 0)
            NetCheck(t, sum);
        t++;
        if (die && t == die) {
            printf("%s dies\n", who);
            fflush(stdout);
            _Exit(0);
        }
    }
    NetRaceOver();
    printf("%s round %u me %d delay %d sum %08x there %x: %d ticks %d beats %d skipped %d missed, worst wait %d, %.2f s\n", who,
           round, v->me, d, sum, v->racing, ticks, beats, skips, miss, worst, (ms() - t0) / 1000.);
    fflush(stdout);
    return 1;
}
int main(int c, char **a)
{
    NetView v;
    int host = !strcmp(a[1], "host"), n = host ? atoi(a[2]) : 0, k = host ? 3 : 2, rounds = atoi(a[k]), ticks = atoi(a[k + 1]),
        die = c > k + 2 ? atoi(a[k + 2]) : 0;
    char who[32];
    if (getenv("BAD"))
        badsum = atoi(getenv("BAD"));
    srand((unsigned)host_ticks_ns());
    NetSetUp(0x1234, 1, 45671);
    snprintf(who, 32, "%s", host ? "host" : "guest");
    if (host) {
        if (!NetHost()) {
            puts("no host");
            return 1;
        }
    } else {
        NetGame g[8];
        uint64_t t0 = ms();
        if (!NetSearch())
            return 1;
        int m;
        while (!(m = NetGames(g, 8)) && ms() - t0 < 8000)
            host_sleep_ms(20);
        if (!m) {
            puts("none found");
            return 1;
        }
        printf("found %s %d in %d ms\n", g[0].name, g[0].players, (int)(ms() - t0));
        NetJoin(g[0].key);
    }
    unsigned done = 0;
    uint64_t t0 = ms();
    while (done < (unsigned)rounds && ms() - t0 < 120000) {
        host_sleep_ms(16);
        NetLook(&v);
        if (v.phase == NET_OFF) {
            printf("%s off why %d\n", who, v.why);
            return 0;
        }
        unsigned char b[2] = {(unsigned char)(v.me + 1), 7};
        NetBlockSet(b, 2);
        if (host) {
            unsigned char s = (unsigned char)(done + 5);
            NetSetupSet(&s, 1);
            int p = 0, ready = 1;
            for (int i = 0; i < 4; i++)
                if (v.there >> i & 1) {
                    p++;
                    ready &= v.block[i][0] == i + 1;
                }
            if ((p >= n || done) && ready && v.round == done)
                NetStart(v.there), NetLook(&v);
        }
        if (v.phase == NET_IN && v.round != done && (v.racing >> v.me & 1)) {
            snprintf(who, 32, "%s%d", host ? "host" : "guest", v.me);
            race(&v, ticks, die, who);
            done = v.round;
        }
    }
    host_sleep_ms(300);
    NetLeave();
    host_sleep_ms(50);
    return 0;
}
