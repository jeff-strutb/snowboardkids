/* net.c: a game over the local network (net.h).
 *
 * UDP, one socket. A thread of its own listens, answers and sends again, so that nothing
 * waits for the game; what the game asks (net.h) looks at and changes the same state, under
 * one lock.
 *
 * Finding a game: one who looks asks every address of his own network, 254 at most around
 * his own, one by one and again every second and a half, and a host answers. (No multicast:
 * a phone's system allows it to few programs, and many a router does not pass it on.)
 * Telephones close by are asked over Bluetooth too, where no network is needed (near.h): a link
 * to one has an address like any other, and the rest is the same.
 *
 * In a game the host's packets go to every guest, the guests' to the host alone. Nothing is
 * told once: each side repeats its whole state 20 times a second (STATE, GUEST), and the pads
 * until the other says how far it has them (PADS, FRAMES). So a packet that is lost, doubled
 * or late does no harm.
 *
 * SBK_NET_PORT      another port
 * SBK_NET_ONLY      an address (a.b.c.d): only it is asked
 * SBK_NET_WORSE     "loss,lag": a bad network for tests: so many packets of a hundred are lost, and
 *                   the others leave up to so many ms late */
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#ifndef _WIN32_WINNT
#define _WIN32_WINNT 0x0A00
#endif
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iphlpapi.h>
typedef SOCKET Sock;
typedef int SockLen;
#define NO_SOCK INVALID_SOCKET
#else
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <ifaddrs.h>
#include <net/if.h>
#include <netinet/in.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>
#ifdef __APPLE__
#include <sys/sysctl.h>
#endif
#ifdef __ANDROID__
#include <sys/system_properties.h>
#endif
typedef int Sock;
typedef socklen_t SockLen;
#define NO_SOCK (-1)
#endif
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "host.h"
#include "near.h"
#include "net.h"

#define PROTOCOL 1u             /* of the packets below */
#define PACKET 1200
#define PORTS 4                 /* on one machine a second host takes the next port */
#define KEPT 256                /* ticks of pads that are kept */
#define PAD_BYTES 4
#define FRAME_BYTES (1 + NET_PLACES * PAD_BYTES)
#define MOST_AT_ONCE 60         /* ticks in a packet */
#define SUMS 16                 /* the last sums are kept */
#define NONE 0xFFFFFFFFu

/* ms */
#define STATE_EVERY 50
#define AGAIN_EVERY 15          /* pads that were not confirmed */
#define JOIN_EVERY 200
#define SWEEP_EVERY 1500
#define NEAR_EVERY 500          /* telephones close by are asked */
#define GAME_FORGOTTEN 5000     /* one that does not answer any more */
#define GIVEN_UP 5000           /* a player nothing is heard of */
#define PADS_GIVEN_UP 10000     /* one that is heard of but does not play on */
#define TICK_US 16667

enum { PROBE = 1, GAME, JOIN, REFUSE, STATE, GUEST, PADS, FRAMES, BYE };

typedef struct Net {            /* an interface's address and its network */
    uint32_t address, mask;
} Net;

typedef struct Found {
    NetGame game;
    struct sockaddr_in at;
    uint64_t heard;
} Found;

typedef struct Frame {          /* the pads of a tick */
    uint8_t there;
    NetPad pad[NET_PLACES];
} Frame;

typedef struct Peer {           /* the host's: a guest; [0] is a guest's: the host */
    uint32_t token;             /* the number the guest goes by; 0: nobody */
    struct sockaddr_in at;
    uint64_t heard, sent_state, sent_pads;
    uint32_t seen;              /* the number of its newest state */
    uint32_t over;              /* the last race it has finished */
    float rtt, jitter;          /* ms */
    uint32_t have;              /* host: his pads are here up to this tick */
    uint32_t confirmed;         /* he has what goes to him up to this tick */
    uint64_t have_since;        /* since when nothing was added to have */
    float slack, his_slack;     /* ticks that lie ready when one is played: here, there */
    int slack_known;
    uint32_t sum_tick, sum;     /* the last sum he told */
} Peer;

static host_mutex *L;           /* all that follows */
static host_cond *s_news;       /* a tick's pads are complete, or the state changed */
static uint32_t s_game, s_version;
static int s_port;
static Sock s_sock = NO_SOCK, s_old = NO_SOCK;      /* the thread closes the old one */
static NetView V;
static int s_hosting;
static uint32_t s_session;      /* the host's number of the game */
static uint32_t s_my_token;
static uint32_t s_seq;          /* of the states sent */
static Peer P[NET_PLACES];
static uint8_t s_delay;
static uint64_t s_began;        /* when the joining, or the race, began */

static Found s_found[NET_GAMES];
static int s_founds;
static Net s_nets[4];
static int s_nets_n;
static uint32_t s_sweep;        /* where the asking has come to */
static uint64_t s_sweep_at, s_near_at;

static Frame s_frame[KEPT];     /* the race's ticks, up to s_frames */
static uint32_t s_frames;
static NetPad s_pads[NET_PLACES][KEPT];     /* the host's: what has come, up to Peer.have; one's own at one's place */
static uint32_t s_mine;         /* one's own are put in up to this tick */
static uint32_t s_sum_tick[SUMS], s_sum[SUMS];
static uint32_t s_sum_last_tick, s_sum_last;
static uint64_t s_waits_since;
static int s_ahead_rest;        /* ticks until the lead is looked at again */

static int s_loss, s_lag;       /* SBK_NET_WORSE */

static uint64_t now_ms(void) { return host_ticks_ns() / 1000000u; }

static uint32_t any_number(void)
{
    static uint64_t x;
    uint64_t z;
    x += 0x9E3779B97F4A7C15ull + host_ticks_ns() + ((uint64_t)time(NULL) << 32) + (uintptr_t)&z;
    z = (x ^ x >> 30) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ z >> 27) * 0x94D049BB133111EBull;
    z ^= z >> 31;
    return (uint32_t)z ? (uint32_t)z : 1;
}

/* ---- a packet's bytes: the low one first ------------------------------------------- */
typedef struct Packet {
    uint8_t b[PACKET];
    int n;                      /* its length */
    int at;                     /* read up to here */
    int bad;                    /* it was too short */
    struct sockaddr_in from;
} Packet;

static void put8(Packet *p, unsigned v)
{
    if (p->n < PACKET)
        p->b[p->n++] = (uint8_t)v;
}
static void put16(Packet *p, unsigned v) { put8(p, v); put8(p, v >> 8); }
static void put32(Packet *p, uint32_t v) { put16(p, v & 0xFFFF); put16(p, v >> 16); }
static void put_bytes(Packet *p, const void *from, int size)
{
    const uint8_t *b = from;
    while (size-- > 0)
        put8(p, *b++);
}
static unsigned get8(Packet *p)
{
    if (p->at < p->n)
        return p->b[p->at++];
    p->bad = 1;
    return 0;
}
static unsigned get16(Packet *p) { unsigned v = get8(p); return v | get8(p) << 8; }
static uint32_t get32(Packet *p) { uint32_t v = get16(p); return v | (uint32_t)get16(p) << 16; }
static void get_bytes(Packet *p, void *to, int size)
{
    uint8_t *b = to;
    while (size-- > 0)
        *b++ = (uint8_t)get8(p);
}
static void get_name(Packet *p, char *name)
{
    int i;
    get_bytes(p, name, NET_NAME);
    name[NET_NAME - 1] = 0;
    for (i = 0; name[i]; i++)
        if (name[i] < ' ' || name[i] > '~')
            name[i] = '?';
}
static void put_pad(Packet *p, NetPad pad) { put16(p, pad.buttons); put8(p, (uint8_t)pad.x); put8(p, (uint8_t)pad.y); }
static NetPad get_pad(Packet *p)
{
    NetPad pad;
    pad.buttons = (unsigned short)get16(p);
    pad.x = (signed char)get8(p);
    pad.y = (signed char)get8(p);
    return pad;
}

static void begin(Packet *p, int kind)
{
    p->n = 0;
    put32(p, s_game);
    put8(p, PROTOCOL);
    put8(p, (unsigned)kind);
}

/* ---- the socket --------------------------------------------------------------------- */
static void sock_close(Sock s)
{
#ifdef _WIN32
    closesocket(s);
#else
    close(s);
#endif
}

static int sock_ready(void)
{
#ifdef _WIN32
    static int on;
    WSADATA data;
    if (!on)
        on = WSAStartup(MAKEWORD(2, 2), &data) == 0;
    return on;
#else
    return 1;
#endif
}

/* a socket at a port (0: any); NO_SOCK when there is none */
static Sock sock_open(int port)
{
    struct sockaddr_in a;
    Sock s;
    if (!sock_ready())
        return NO_SOCK;
    s = socket(AF_INET, SOCK_DGRAM, 0);
    if (s == NO_SOCK)
        return NO_SOCK;
#ifdef _WIN32
    {
        u_long on = 1;
        DWORD got = 0;
        BOOL off = FALSE, yes = TRUE;
        ioctlsocket(s, FIONBIO, &on);
        /* (else a guest that is gone makes the next receive fail) */
        WSAIoctl(s, _WSAIOW(IOC_VENDOR, 12), &off, sizeof off, NULL, 0, &got, NULL, NULL);
        setsockopt(s, SOL_SOCKET, SO_EXCLUSIVEADDRUSE, (const char *)&yes, sizeof yes);
    }
#else
    fcntl(s, F_SETFL, fcntl(s, F_GETFL, 0) | O_NONBLOCK);
    fcntl(s, F_SETFD, FD_CLOEXEC);
#endif
    memset(&a, 0, sizeof a);
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(INADDR_ANY);
    a.sin_port = htons((uint16_t)port);
    if (bind(s, (struct sockaddr *)&a, sizeof a) != 0) {
        sock_close(s);
        return NO_SOCK;
    }
    return s;
}

static struct sockaddr_in near_address(int link)
{
    struct sockaddr_in a;
    memset(&a, 0, sizeof a);
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(NEAR_IP | (uint32_t)link);
    return a;
}

/* the link an address is that of, 0 for one of a network */
static int near_link(const struct sockaddr_in *a)
{
    uint32_t ip = ntohl(a->sin_addr.s_addr);
    return NEAR_IS(ip) ? NEAR_LINK(ip) : 0;
}

static void send_now(const uint8_t *b, int n, const struct sockaddr_in *to)
{
    if (near_link(to)) {
        near_send(near_link(to), b[5], b, n);           /* (its kind: begin) */
        return;
    }
    /* (what the system does not take now is as good as lost, and is sent again) */
    if (s_sock != NO_SOCK && !near_alone())
        (void)!sendto(s_sock, (const char *)b, (size_t)n, 0, (const struct sockaddr *)to, sizeof *to);
}

/* SBK_NET_WORSE's packets that are still under way */
#define LATE 512
static struct Late {
    uint64_t at;
    int n;
    struct sockaddr_in to;
    uint8_t b[PACKET];
} *s_late;

static void late_send(void)
{
    int i;
    uint64_t now;
    if (!s_late)
        return;
    now = now_ms();
    for (i = 0; i < LATE; i++)
        if (s_late[i].n && s_late[i].at <= now) {
            send_now(s_late[i].b, s_late[i].n, &s_late[i].to);
            s_late[i].n = 0;
        }
}

static void send_to(const Packet *p, const struct sockaddr_in *to)
{
    int i;
    if (s_loss && (int)(any_number() % 100) < s_loss)
        return;
    if (s_lag) {
        if (!s_late)
            s_late = calloc(LATE, sizeof *s_late);
        for (i = 0; s_late && i < LATE; i++)
            if (!s_late[i].n) {
                s_late[i].at = now_ms() + any_number() % (unsigned)(s_lag + 1);
                s_late[i].n = p->n;
                s_late[i].to = *to;
                memcpy(s_late[i].b, p->b, (size_t)p->n);
                return;
            }
    }
    send_now(p->b, p->n, to);
}

static int same_address(const struct sockaddr_in *a, const struct sockaddr_in *b)
{
    return a->sin_addr.s_addr == b->sin_addr.s_addr && a->sin_port == b->sin_port;
}

/* ---- this machine: its name and its networks ------------------------------------------ */
static void my_name(char *name)
{
    char text[256] = "";
    int i;
    sock_ready();
    gethostname(text, sizeof text - 1);
#ifdef __ANDROID__
    {
        char model[PROP_VALUE_MAX] = "";
        if (__system_property_get("ro.product.model", model) > 0)
            snprintf(text, sizeof text, "%s", model);
    }
#elif defined(__APPLE__)
    {
        char model[64] = "";
        size_t size = sizeof model;
        if (sysctlbyname("hw.machine", model, &size, NULL, 0) == 0) {
            if (!strncmp(model, "iPhone", 6))
                strcpy(text, "iPhone");
            else if (!strncmp(model, "iPad", 4))
                strcpy(text, "iPad");
        }
    }
#endif
    for (i = 0; text[i] && text[i] != '.' && i < NET_NAME - 1; i++)
        name[i] = text[i] < ' ' || text[i] > '~' ? '?' : text[i] == '-' || text[i] == '_' ? ' ' : text[i];
    name[i] = 0;
    if (!i)
        strcpy(name, "Player");
}

/* an address that belongs to a house's or an office's own network (host order) */
static int is_local(uint32_t a)
{
    return a >> 24 == 10 || a >> 20 == 0xAC1 || a >> 16 == 0xC0A8 || a >> 16 == 0xA9FE;
}

static void net_add(uint32_t address, uint32_t mask)
{
    int i;
    if (!is_local(address) || s_nets_n == (int)(sizeof s_nets / sizeof s_nets[0]))
        return;
    for (i = 0; i < s_nets_n; i++)
        if (s_nets[i].address == address)
            return;
    s_nets[s_nets_n].address = address;
    s_nets[s_nets_n++].mask = mask;
}

static void nets_find(void)
{
    s_nets_n = 0;
#ifdef _WIN32
    {
        ULONG size = 32768;
        IP_ADAPTER_ADDRESSES *all = malloc(size), *a;
        IP_ADAPTER_UNICAST_ADDRESS *u;
        ULONG skip = GAA_FLAG_SKIP_ANYCAST | GAA_FLAG_SKIP_MULTICAST | GAA_FLAG_SKIP_DNS_SERVER;
        ULONG r = all ? GetAdaptersAddresses(AF_INET, skip, NULL, all, &size) : 1;
        if (r == ERROR_BUFFER_OVERFLOW) {
            free(all);
            all = malloc(size);
            r = all ? GetAdaptersAddresses(AF_INET, skip, NULL, all, &size) : 1;
        }
        if (r == NO_ERROR)
            for (a = all; a; a = a->Next) {
                if (a->OperStatus != IfOperStatusUp || a->IfType == IF_TYPE_SOFTWARE_LOOPBACK
                    || a->IfType == IF_TYPE_TUNNEL || a->IfType == IF_TYPE_PPP)
                    continue;
                for (u = a->FirstUnicastAddress; u; u = u->Next) {
                    int bits = u->OnLinkPrefixLength;
                    if (u->Address.lpSockaddr->sa_family == AF_INET)
                        net_add(ntohl(((struct sockaddr_in *)u->Address.lpSockaddr)->sin_addr.s_addr),
                                bits <= 0 ? 0 : bits > 31 ? NONE : ~(NONE >> bits));
                }
            }
        free(all);
    }
#else
    {
        struct ifaddrs *all = NULL, *a;
        if (getifaddrs(&all) != 0)
            return;
        for (a = all; a; a = a->ifa_next) {
            if (!a->ifa_addr || !a->ifa_netmask || a->ifa_addr->sa_family != AF_INET || !(a->ifa_flags & IFF_UP)
                || a->ifa_flags & (IFF_LOOPBACK | IFF_POINTOPOINT))
                continue;
            /* (the telephone's own network is nobody's house) */
            if (!strncmp(a->ifa_name, "rmnet", 5) || !strncmp(a->ifa_name, "ccmni", 5) || !strncmp(a->ifa_name, "pdp_ip", 6))
                continue;
            net_add(ntohl(((struct sockaddr_in *)a->ifa_addr)->sin_addr.s_addr),
                    ntohl(((struct sockaddr_in *)a->ifa_netmask)->sin_addr.s_addr));
        }
        freeifaddrs(all);
    }
#endif
}

/* ---- the end of it -------------------------------------------------------------------- */
static void race_clear(void)
{
    int i;
    s_frames = s_mine = 0;
    memset(s_frame, 0, sizeof s_frame);
    memset(s_pads, 0, sizeof s_pads);
    for (i = 0; i < SUMS; i++)
        s_sum_tick[i] = NONE;
    s_sum_last_tick = NONE;
    s_waits_since = 0;
    s_ahead_rest = 60;
    for (i = 0; i < NET_PLACES; i++) {
        P[i].have = P[i].confirmed = 0;
        P[i].have_since = now_ms();
        P[i].slack = P[i].his_slack = 0;
        P[i].slack_known = 0;
        P[i].sum_tick = NONE;
        P[i].sent_pads = 0;
    }
}

static void turn_off(int why)
{
    if (s_sock != NO_SOCK) {
        if (s_old != NO_SOCK)
            sock_close(s_old);
        s_old = s_sock;
    }
    s_sock = NO_SOCK;
    near_close();
    memset(&V, 0, sizeof V);
    V.phase = NET_OFF;
    V.why = (uint8_t)why;
    memset(P, 0, sizeof P);
    s_hosting = 0;
    s_session = 0;
    s_founds = 0;
    race_clear();
    host_cond_broadcast(s_news);
}

static void send_bye(const struct sockaddr_in *to, uint32_t token)
{
    Packet p;
    int i;
    begin(&p, BYE);
    put32(&p, s_session);
    put32(&p, token);
    for (i = 0; i < 3; i++)             /* (nobody says that he has it) */
        send_now(p.b, p.n, to);
}

/* ---- the host --------------------------------------------------------------------------- */
static uint8_t who_is_back(void)
{
    uint8_t back = 0;
    int i;
    for (i = 0; i < NET_PLACES; i++)
        if (V.there >> i & 1 && P[i].over == V.round)
            back |= (uint8_t)(1 << i);
    return back;
}

static void send_state(int i)
{
    Packet p;
    int k;
    begin(&p, STATE);
    put32(&p, s_session);
    put32(&p, P[i].token);
    put32(&p, ++s_seq);
    put32(&p, (uint32_t)now_ms());
    put8(&p, (unsigned)i);
    put8(&p, V.there);
    put8(&p, V.back);
    put8(&p, V.racing);
    put8(&p, V.started);
    put8(&p, V.apart);
    put8(&p, s_delay);
    put32(&p, V.round);
    for (k = 0; k < NET_PLACES; k++) {
        put_bytes(&p, V.name[k], NET_NAME);
        put_bytes(&p, V.block[k], NET_BLOCK);
    }
    put_bytes(&p, V.setup, NET_SETUP);
    put_bytes(&p, V.race_setup, NET_SETUP);
    send_to(&p, &P[i].at);
    P[i].sent_state = now_ms();
}

static void tell_all(void)
{
    int i;
    V.back = who_is_back();
    for (i = 1; i < NET_PLACES; i++)
        if (P[i].token)
            send_state(i);
    host_cond_broadcast(s_news);
}

static int16_t as_sent(float slack) { return (int16_t)(slack * 256.0f); }

static void send_frames(int i)
{
    Packet p;
    uint32_t t, first = P[i].confirmed, count;
    int k;
    if (first + KEPT < s_frames || P[i].over == V.round)    /* (he is out of the race already) */
        return;
    count = s_frames - first;
    if (count > MOST_AT_ONCE)
        count = MOST_AT_ONCE;
    begin(&p, FRAMES);
    put32(&p, s_session);
    put32(&p, P[i].token);
    put32(&p, V.round);
    put32(&p, P[i].have);
    put16(&p, (uint16_t)as_sent(P[0].over == V.round ? 0 : P[i].slack));    /* (nobody runs ahead of a host who is out) */
    put32(&p, first);
    put8(&p, count);
    for (t = first; t < first + count; t++) {
        put8(&p, s_frame[t % KEPT].there);
        for (k = 0; k < NET_PLACES; k++)
            put_pad(&p, s_frame[t % KEPT].pad[k]);
    }
    send_to(&p, &P[i].at);
    P[i].sent_pads = now_ms();
}

/* the ticks all pads have come for are put together and sent */
static void frames_make(void)
{
    uint32_t before = s_frames;
    int i, left = 0;
    while (V.racing) {
        Frame *f = &s_frame[s_frames % KEPT];
        for (i = 0; i < NET_PLACES; i++)
            if (V.racing >> i & 1 && P[i].have <= s_frames) {
                if (P[i].over != V.round)
                    break;
                V.racing &= (uint8_t)~(1 << i);     /* he has left the race and what he pressed is used up */
                left = 1;
            }
        if (i < NET_PLACES || !V.racing)
            break;
        memset(f, 0, sizeof *f);
        f->there = V.racing;
        for (i = 0; i < NET_PLACES; i++)
            if (V.racing >> i & 1)
                f->pad[i] = s_pads[i][s_frames % KEPT];
        s_frames++;
    }
    if (left)
        tell_all();
    if (s_frames == before)
        return;
    for (i = 1; i < NET_PLACES; i++)
        if (V.racing >> i & 1)
            send_frames(i);
    host_cond_broadcast(s_news);
}

static void sums_compare(void)
{
    int i, k;
    if (V.apart || !V.racing)
        return;
    for (i = 1; i < NET_PLACES; i++)
        if (V.racing >> i & 1 && P[i].sum_tick != NONE)
            for (k = 0; k < SUMS; k++)
                if (s_sum_tick[k] == P[i].sum_tick && s_sum[k] != P[i].sum) {
                    fprintf(stderr, "net: player %d has another race since tick %u\n", i + 1, P[i].sum_tick);
                    V.apart = 1;
                    V.racing = 0;
                    tell_all();
                    return;
                }
}

/* a guest is gone: his place is free, and the race goes on without him */
static void peer_drop(int i)
{
    memset(&P[i], 0, sizeof P[i]);
    P[i].sum_tick = NONE;
    V.there &= (uint8_t)~(1 << i);
    V.racing &= (uint8_t)~(1 << i);
    memset(V.name[i], 0, NET_NAME);
    memset(V.block[i], 0, NET_BLOCK);
    tell_all();
    frames_make();
}

static void host_join(Packet *p)
{
    uint32_t version = get32(p), token = get32(p);
    char name[NET_NAME];
    int i, free_place = 0;
    Packet r;
    get_name(p, name);
    if (p->bad || !token)
        return;
    for (i = 1; i < NET_PLACES; i++) {
        if (P[i].token == token) {          /* (the answer was lost) */
            send_state(i);
            return;
        }
        if (!P[i].token && !free_place)
            free_place = i;
    }
    if (version != s_version || !free_place) {
        begin(&r, REFUSE);
        put32(&r, token);
        put8(&r, version != s_version ? NET_WHY_VERSION : NET_WHY_FULL);
        send_to(&r, &p->from);
        return;
    }
    i = free_place;
    memset(&P[i], 0, sizeof P[i]);
    P[i].token = token;
    P[i].at = p->from;
    P[i].heard = now_ms();
    P[i].over = V.round;
    P[i].sum_tick = NONE;
    V.there |= (uint8_t)(1 << i);
    memcpy(V.name[i], name, NET_NAME);
    memset(V.block[i], 0, NET_BLOCK);
    tell_all();
}

/* the guest a packet is from, 0 for a stranger */
static int peer_of(Packet *p)
{
    uint32_t session = get32(p), token = get32(p);
    int i;
    if (p->bad || session != s_session || !token)
        return 0;
    for (i = 1; i < NET_PLACES; i++)
        if (P[i].token == token && same_address(&P[i].at, &p->from)) {
            P[i].heard = now_ms();
            return i;
        }
    return 0;
}

static void host_guest(Packet *p)
{
    uint8_t block[NET_BLOCK];
    int i = peer_of(p);
    uint32_t seq = get32(p), stamp = get32(p), over = get32(p);
    get_bytes(p, block, NET_BLOCK);
    if (!i || p->bad)
        return;
    if (stamp) {
        float ms = (float)((uint32_t)now_ms() - stamp), off;
        if (ms >= 0 && ms < 2000) {
            if (P[i].rtt == 0)
                P[i].rtt = ms;
            off = ms > P[i].rtt ? ms - P[i].rtt : P[i].rtt - ms;
            P[i].jitter += (off - P[i].jitter) / 8;
            P[i].rtt += (ms - P[i].rtt) / 8;
        }
    }
    if ((int32_t)(seq - P[i].seen) <= 0)
        return;
    P[i].seen = seq;
    if (P[i].over != over || memcmp(block, V.block[i], NET_BLOCK)) {
        P[i].over = over;
        memcpy(V.block[i], block, NET_BLOCK);
        tell_all();
        frames_make();
    }
}

static void host_pads(Packet *p)
{
    int i = peer_of(p);
    uint32_t round = get32(p), confirmed = get32(p), sum_tick, sum, first, t;
    float slack = (int16_t)get16(p) / 256.0f;
    unsigned count, k;
    sum_tick = get32(p);
    sum = get32(p);
    first = get32(p);
    count = get8(p);
    if (!i || p->bad || round != V.round || !(V.racing >> i & 1) || first > P[i].have)
        return;
    if (confirmed > P[i].confirmed && confirmed <= s_frames)
        P[i].confirmed = confirmed;
    P[i].his_slack = slack;
    for (k = 0, t = first; k < count; k++, t++) {
        NetPad pad = get_pad(p);
        if (p->bad)
            return;
        if (t == P[i].have && t < s_frames + KEPT) {
            s_pads[i][t % KEPT] = pad;
            P[i].have++;
            P[i].have_since = now_ms();
        }
    }
    if (sum_tick != NONE && (P[i].sum_tick == NONE || sum_tick > P[i].sum_tick)) {
        P[i].sum_tick = sum_tick;
        P[i].sum = sum;
        sums_compare();
    }
    frames_make();
}

static void host_probe(Packet *p)
{
    Packet r;
    uint32_t nonce = get32(p);
    int i, players = 0;
    if (p->bad)
        return;
    for (i = 0; i < NET_PLACES; i++)
        players += V.there >> i & 1;
    begin(&r, GAME);
    put32(&r, nonce);
    put32(&r, s_version);
    put32(&r, s_session);
    put8(&r, (unsigned)players);
    put8(&r, V.back != V.there);
    put_bytes(&r, V.name[0], NET_NAME);
    send_to(&r, &p->from);
}

static void host_turn(uint64_t now)
{
    int i, lost;
    for (i = 1; i < NET_PLACES; i++) {
        if (!P[i].token)
            continue;
        lost = now - P[i].heard > GIVEN_UP;
        if (V.racing >> i & 1 && P[i].have <= s_frames && now - P[i].have_since > PADS_GIVEN_UP) {
            int others = 0, k;          /* (only if it is he whom all wait for) */
            for (k = 0; k < NET_PLACES; k++)
                others |= k != i && V.racing >> k & 1 && P[k].have <= s_frames;
            lost |= !others;
        }
        if (lost) {
            send_bye(&P[i].at, P[i].token);
            peer_drop(i);
            continue;
        }
        if (now - P[i].sent_state >= STATE_EVERY)
            send_state(i);
        if (V.racing >> i & 1 && P[i].confirmed < s_frames && now - P[i].sent_pads >= AGAIN_EVERY)
            send_frames(i);
    }
}

/* ---- a guest -------------------------------------------------------------------------------- */
static void send_guest(uint32_t stamp)
{
    Packet p;
    begin(&p, GUEST);
    put32(&p, s_session);
    put32(&p, s_my_token);
    put32(&p, ++s_seq);
    put32(&p, stamp);
    put32(&p, P[0].over);
    put_bytes(&p, V.block[V.me], NET_BLOCK);
    send_to(&p, &P[0].at);
    P[0].sent_state = now_ms();
}

static void send_pads(void)
{
    Packet p;
    uint32_t first = P[0].confirmed, count = s_mine - first, t;
    if (count > MOST_AT_ONCE)
        count = MOST_AT_ONCE;
    begin(&p, PADS);
    put32(&p, s_session);
    put32(&p, s_my_token);
    put32(&p, V.round);
    put32(&p, s_frames);
    put16(&p, (uint16_t)as_sent(P[0].slack));
    put32(&p, s_sum_last_tick);
    put32(&p, s_sum_last);
    put32(&p, first);
    put8(&p, count);
    for (t = first; t < first + count; t++)
        put_pad(&p, s_pads[V.me][t % KEPT]);
    send_to(&p, &P[0].at);
    P[0].sent_pads = now_ms();
}

/* 1 when a packet is the host's and for this guest */
static int from_host(Packet *p)
{
    uint32_t session = get32(p), token = get32(p);
    if (p->bad || token != s_my_token || !same_address(&P[0].at, &p->from))
        return 0;
    if (V.phase == NET_JOIN ? s_session && session != s_session : session != s_session)
        return 0;
    P[0].heard = now_ms();
    return 1;
}

static void guest_state(Packet *p)
{
    NetView n;
    uint32_t session, seq, stamp;
    uint8_t delay;
    int k;
    if (!from_host(p))
        return;
    p->at -= 8;
    session = get32(p);
    get32(p);
    seq = get32(p);
    stamp = get32(p);
    n = V;
    n.phase = NET_IN;
    n.why = 0;
    n.me = (uint8_t)get8(p);
    n.there = (uint8_t)get8(p);
    n.back = (uint8_t)get8(p);
    n.racing = (uint8_t)get8(p);
    n.started = (uint8_t)get8(p);
    n.apart = (uint8_t)get8(p);
    delay = (uint8_t)get8(p);
    n.round = get32(p);
    for (k = 0; k < NET_PLACES; k++) {
        get_name(p, n.name[k]);
        get_bytes(p, n.block[k], NET_BLOCK);
    }
    get_bytes(p, n.setup, NET_SETUP);
    get_bytes(p, n.race_setup, NET_SETUP);
    if (p->bad || n.me < 1 || n.me >= NET_PLACES || !(n.there >> n.me & 1))
        return;
    if (V.phase == NET_JOIN) {
        s_session = session;
        P[0].over = n.round;            /* (a race that is on already is not his) */
        memcpy(n.block[n.me], V.block[V.me], NET_BLOCK);
    } else {
        if ((int32_t)(seq - P[0].seen) <= 0)
            return;
        memcpy(n.block[n.me], V.block[n.me], NET_BLOCK);        /* (one's own is known better here) */
        if (n.round != V.round)
            race_clear();
    }
    P[0].seen = seq;
    s_delay = delay;
    V = n;
    send_guest(stamp);
    host_cond_broadcast(s_news);
}

static void guest_frames(Packet *p)
{
    uint32_t round, confirmed, first, t;
    float slack;
    unsigned count, k, i;
    int more = 0;
    if (V.phase != NET_IN || !from_host(p))
        return;
    round = get32(p);
    confirmed = get32(p);
    slack = (int16_t)get16(p) / 256.0f;
    first = get32(p);
    count = get8(p);
    if (p->bad || round != V.round || first > s_frames)
        return;
    if (confirmed > P[0].confirmed && confirmed <= s_mine)
        P[0].confirmed = confirmed;
    P[0].his_slack = slack;
    for (k = 0, t = first; k < count; k++, t++) {
        Frame f;
        f.there = (uint8_t)get8(p);
        for (i = 0; i < NET_PLACES; i++)
            f.pad[i] = get_pad(p);
        if (p->bad)
            return;
        if (t == s_frames) {
            s_frame[t % KEPT] = f;
            s_frames++;
            more = 1;
        }
    }
    if (more)
        host_cond_broadcast(s_news);
}

static void send_join(void)
{
    Packet p;
    begin(&p, JOIN);
    put32(&p, s_version);
    put32(&p, s_my_token);
    put_bytes(&p, V.name[0], NET_NAME);         /* (one's own, until the host says who is there) */
    send_to(&p, &P[0].at);
    P[0].sent_state = now_ms();
}

static void guest_turn(uint64_t now)
{
    if (V.phase == NET_JOIN) {
        if (now - s_began > GIVEN_UP)
            turn_off(NET_WHY_NO_ANSWER);
        else if (now - P[0].sent_state >= JOIN_EVERY)
            send_join();
        return;
    }
    if (now - P[0].heard > GIVEN_UP) {
        send_bye(&P[0].at, s_my_token);
        turn_off(NET_WHY_LOST);
        return;
    }
    if (now - P[0].sent_state >= 2 * STATE_EVERY)
        send_guest(0);
    /* (what the host has not confirmed, and that one has his. After the race another may still
       wait for the last of them) */
    if (V.racing >> V.me & 1 && s_mine && now - P[0].sent_pads >= (P[0].over == V.round ? STATE_EVERY : AGAIN_EVERY))
        send_pads();
}

/* ---- looking for games ---------------------------------------------------------------------- */
static void send_probe(uint32_t address, int port)
{
    struct sockaddr_in to;
    Packet p;
    memset(&to, 0, sizeof to);
    to.sin_family = AF_INET;
    to.sin_addr.s_addr = htonl(address);
    to.sin_port = htons((uint16_t)port);
    begin(&p, PROBE);
    put32(&p, s_my_token);
    send_to(&p, &to);
}

static void search_turn(uint64_t now)
{
    const char *only = getenv("SBK_NET_ONLY");
    struct in_addr one;
    int i, k;
    for (i = 0; i < s_founds; i++)
        if (now - s_found[i].heard > GAME_FORGOTTEN) {
            memmove(&s_found[i], &s_found[i + 1], (size_t)(s_founds - i - 1) * sizeof s_found[0]);
            s_founds--;
            i--;
        }
    if (now - s_near_at >= NEAR_EVERY) {
        int link[NEAR_LINKS], links = near_links(link, NEAR_LINKS);
        s_near_at = now;
        for (i = 0; i < links; i++)
            send_probe(NEAR_IP | (uint32_t)link[i], 0);
    }
    if (s_sweep == 0) {
        if (s_sweep_at && now - s_sweep_at < SWEEP_EVERY)
            return;
        s_sweep_at = now;
        nets_find();                    /* (one may have come or gone) */
        for (k = 0; k < PORTS; k++) {
            if (only && inet_pton(AF_INET, only, &one) == 1) {
                send_probe(ntohl(one.s_addr), s_port + k);
                continue;
            }
            send_probe(0x7F000001, s_port + k);
        }
        if (only)
            return;
        s_sweep = 1;
    }
    /* a few at a time: each address is looked up on the network first */
    for (k = 0; k < 8 && s_sweep <= 254; k++, s_sweep++)
        for (i = 0; i < s_nets_n; i++) {
            uint32_t a = (s_nets[i].address & 0xFFFFFF00u) | s_sweep;
            if (((a ^ s_nets[i].address) & s_nets[i].mask) == 0 && a != s_nets[i].address)
                send_probe(a, s_port);
        }
    if (s_sweep > 254)
        s_sweep = 0;
}

static void search_game(Packet *p)
{
    uint32_t nonce = get32(p), version = get32(p), session = get32(p);
    Found f;
    int i;
    memset(&f, 0, sizeof f);
    f.game.players = (uint8_t)get8(p);
    f.game.racing = (uint8_t)get8(p);
    get_name(p, f.game.name);
    if (p->bad || nonce != s_my_token)
        return;
    f.game.fits = version == s_version;
    f.at = p->from;
    f.heard = now_ms();
    f.game.key = session;
    for (i = 0; i < s_founds && s_found[i].game.key != session; i++)
        ;
    if (i == NET_GAMES)
        return;
    /* a network is faster than Bluetooth: it goes first while the host is heard there */
    if (i < s_founds && near_link(&f.at) && !near_link(&s_found[i].at))
        return;
    if (i == s_founds)
        s_founds++;
    else if (!near_link(&s_found[i].at) && ntohl(s_found[i].at.sin_addr.s_addr) != 0x7F000001)
        f.at = s_found[i].at;           /* (one that answers from two addresses keeps its first) */
    s_found[i] = f;
}

/* ---- the thread ------------------------------------------------------------------------------- */
static void packet_take(Packet *p)
{
    int kind;
    if (get32(p) != s_game || get8(p) != PROTOCOL)
        return;
    kind = (int)get8(p);
    if (p->bad)
        return;
    if (V.phase == NET_SEARCH) {
        if (kind == GAME)
            search_game(p);
    } else if (s_hosting) {
        switch (kind) {
        case PROBE: host_probe(p); break;
        case JOIN:  host_join(p); break;
        case GUEST: host_guest(p); break;
        case PADS:  host_pads(p); break;
        case BYE: {
            int i = peer_of(p);
            if (i)
                peer_drop(i);
            break;
        }
        }
    } else if (V.phase == NET_JOIN || V.phase == NET_IN) {
        switch (kind) {
        case STATE:  guest_state(p); break;
        case FRAMES: guest_frames(p); break;
        case REFUSE:
            if (V.phase == NET_JOIN && get32(p) == s_my_token && same_address(&P[0].at, &p->from))
                turn_off((int)get8(p));
            break;
        case BYE:
            if (V.phase == NET_IN && from_host(p))
                turn_off(NET_WHY_HOST_LEFT);
            break;
        }
    }
}

#ifndef _WIN32
/* a phone takes a sleeping app's socket away. A search goes on with a new one, and so does a guest's
 * game over Bluetooth, which does not need it; any other game is lost */
static void sock_lost(void)
{
    sock_close(s_sock);
    s_sock = NO_SOCK;
    if (V.phase == NET_SEARCH || (!s_hosting && V.phase != NET_OFF && near_link(&P[0].at)))
        s_sock = sock_open(0);
    if (s_sock == NO_SOCK)
        turn_off(NET_WHY_LOST);
}
#endif

static void *net_main(void *v)
{
    static Packet p;
    (void)v;
    host_thread_interactive();
    host_mutex_lock(L);
    for (;;) {
        Sock s;
        fd_set set;
        struct timeval wait;
        int i, most, link;
        uint64_t now;
        if (s_old != NO_SOCK) {
            sock_close(s_old);
            s_old = NO_SOCK;
            host_cond_broadcast(s_news);
        }
        s = s_sock;
        if (s == NO_SOCK) {
            host_cond_wait(s_news, L, 0xFFFFFFFFu);
            continue;
        }
        host_mutex_unlock(L);
        FD_ZERO(&set);
        FD_SET(s, &set);
        most = (int)s;
        if (near_wake_fd() >= 0) {
            FD_SET(near_wake_fd(), &set);
            most = near_wake_fd() > most ? near_wake_fd() : most;
        }
        wait.tv_sec = 0;
        wait.tv_usec = 5000;
        if (select(most + 1, &set, NULL, NULL, &wait) < 0)
            host_sleep_ms(5);
        host_mutex_lock(L);
        for (i = 0; i < 256 && s == s_sock; i++) {
            SockLen size = sizeof p.from;
            p.n = (int)recvfrom(s, (char *)p.b, PACKET, 0, (struct sockaddr *)&p.from, &size);
            if (p.n < 0) {
#ifdef _WIN32
                if (WSAGetLastError() != WSAEWOULDBLOCK)
                    continue;           /* (about a packet that did not get there) */
#else
                if (errno == EBADF || errno == ENOTCONN || errno == ENOTSOCK)
                    sock_lost();
#endif
                break;
            }
            p.at = p.bad = 0;
            packet_take(&p);
        }
        for (i = 0; i < 256 && s == s_sock; i++) {
            p.n = near_receive(&link, p.b, PACKET);
            if (p.n <= 0)
                break;
            p.from = near_address(link);
            p.at = p.bad = 0;
            packet_take(&p);
        }
        if (s != s_sock)
            continue;
        late_send();
        now = now_ms();
        if (V.phase == NET_SEARCH)
            search_turn(now);
        else if (s_hosting)
            host_turn(now);
        else if (V.phase != NET_OFF)
            guest_turn(now);
    }
    return NULL;
}

/* ---- what the game asks --------------------------------------------------------------------------- */
void NetSetUp(unsigned int game, unsigned int version, int port)
{
    const char *e;
    if (L)
        return;
    L = host_mutex_new();
    s_news = host_cond_new();
    s_game = game;
    s_version = version;
    s_port = port;
    if ((e = getenv("SBK_NET_PORT")) && atoi(e) > 0)
        s_port = atoi(e);
    if ((e = getenv("SBK_NET_WORSE")))
        sscanf(e, "%d,%d", &s_loss, &s_lag);
    race_clear();
    host_thread_start(net_main, NULL);
}

/* under the lock: out of what was, and a socket for what comes */
static int open_anew(int first, int ports)
{
    int k;
    NetLeave();
    for (k = 0; k < 20 && s_old != NO_SOCK; k++)
        host_cond_wait(s_news, L, 10);
    for (k = 0; k < ports && s_sock == NO_SOCK; k++)
        s_sock = sock_open(first ? first + k : 0);
    if (s_sock == NO_SOCK) {
        V.why = NET_WHY_NO_NETWORK;
        return 0;
    }
    return 1;
}

int NetHost(void)
{
    int done;
    host_mutex_lock(L);
    done = open_anew(s_port, PORTS);
    if (done) {
        near_open(1);
        s_hosting = 1;
        s_session = any_number();
        V.phase = NET_IN;
        V.there = V.back = 1;
        my_name(V.name[0]);
        host_cond_broadcast(s_news);
    }
    host_mutex_unlock(L);
    return done;
}

int NetSearch(void)
{
    int done;
    host_mutex_lock(L);
    done = open_anew(0, 1);
    if (done) {
        near_open(0);
        V.phase = NET_SEARCH;
        s_my_token = any_number();
        s_sweep = 0;
        s_sweep_at = 0;
        host_cond_broadcast(s_news);
    }
    host_mutex_unlock(L);
    return done;
}

int NetNear(void)
{
    _Static_assert((int)NET_NEAR_NONE == (int)NEAR_NONE && (int)NET_NEAR_ON == (int)NEAR_ON &&
                   (int)NET_NEAR_OFF == (int)NEAR_OFF && (int)NET_NEAR_DENIED == (int)NEAR_DENIED, "near.h's");
    return near_state();
}

int NetGames(NetGame *games, int most)
{
    int i;
    host_mutex_lock(L);
    for (i = 0; i < s_founds && i < most; i++)
        games[i] = s_found[i].game;
    host_mutex_unlock(L);
    return i;
}

int NetJoin(unsigned int key)
{
    int i, done = 0;
    host_mutex_lock(L);
    for (i = 0; i < s_founds && s_found[i].game.key != key; i++)
        ;
    if (V.phase == NET_SEARCH && i < s_founds) {
        memset(P, 0, sizeof P);
        P[0].at = s_found[i].at;
        near_only(near_link(&P[0].at));
        s_session = key;
        V.phase = NET_JOIN;
        V.me = 1;                       /* (until the host says) */
        my_name(V.name[0]);
        s_began = now_ms();
        send_join();
        done = 1;
    }
    host_mutex_unlock(L);
    return done;
}

void NetLeave(void)
{
    int i;
    host_mutex_lock(L);
    if (V.phase != NET_OFF) {
        if (s_hosting) {
            for (i = 1; i < NET_PLACES; i++)
                if (P[i].token)
                    send_bye(&P[i].at, P[i].token);
        } else if (V.phase != NET_SEARCH)
            send_bye(&P[0].at, s_my_token);
        turn_off(NET_WHY_LEFT);
    }
    V.why = NET_WHY_LEFT;
    host_mutex_unlock(L);
}

void NetLook(NetView *view)
{
    if (!L) {                           /* (NetSetUp was not called yet) */
        memset(view, 0, sizeof *view);
        return;
    }
    host_mutex_lock(L);
    *view = V;
    view->called = V.phase == NET_IN && V.racing >> V.me & 1 && P[0].over != V.round;
    host_mutex_unlock(L);
}

void NetBlockSet(const void *bytes, int size)
{
    uint8_t b[NET_BLOCK] = { 0 };
    host_mutex_lock(L);
    memcpy(b, bytes, (size_t)(size < NET_BLOCK ? size : NET_BLOCK));
    if (V.phase == NET_IN && memcmp(b, V.block[V.me], NET_BLOCK)) {
        memcpy(V.block[V.me], b, NET_BLOCK);
        if (s_hosting)
            tell_all();
        else
            send_guest(0);
    }
    host_mutex_unlock(L);
}

void NetSetupSet(const void *bytes, int size)
{
    uint8_t b[NET_SETUP] = { 0 };
    host_mutex_lock(L);
    memcpy(b, bytes, (size_t)(size < NET_SETUP ? size : NET_SETUP));
    if (s_hosting && memcmp(b, V.setup, NET_SETUP)) {
        memcpy(V.setup, b, NET_SETUP);
        tell_all();
    }
    host_mutex_unlock(L);
}

int NetStart(unsigned char who)
{
    float worst = 0;
    int i, ticks;
    host_mutex_lock(L);
    if (!s_hosting || who_is_back() != V.there || !(who & 1)) {
        host_mutex_unlock(L);
        return 0;
    }
    for (i = 1; i < NET_PLACES; i++)
        if (P[i].token && P[i].rtt + 2 * P[i].jitter > worst)
            worst = P[i].rtt + 2 * P[i].jitter;
    ticks = (int)(worst * 1000 / TICK_US) + 2;
    s_delay = (uint8_t)(ticks < 2 ? 2 : ticks > 10 ? 10 : ticks);
    race_clear();
    V.round++;
    V.apart = 0;
    V.started = who;
    V.racing = who & V.there;       /* (one may have gone just now) */
    memcpy(V.race_setup, V.setup, NET_SETUP);
    tell_all();
    host_mutex_unlock(L);
    return 1;
}

int NetDelay(void)
{
    int delay;
    host_mutex_lock(L);
    delay = s_delay;
    host_mutex_unlock(L);
    return delay;
}

void NetPadPut(unsigned int tick, NetPad pad)
{
    host_mutex_lock(L);
    if (V.phase == NET_IN && tick == s_mine && V.racing >> V.me & 1) {
        s_pads[V.me][tick % KEPT] = pad;
        s_mine++;
        if (s_hosting) {
            P[0].have = s_mine;
            frames_make();
        } else
            send_pads();
    }
    host_mutex_unlock(L);
}

/* how much lies ready as a tick is played, evened out over some of them */
static void slack_add(Peer *peer, float ready)
{
    if (!peer->slack_known)
        peer->slack = ready;
    peer->slack_known = 1;
    peer->slack += (ready - peer->slack) / 16;
}

int NetPadsTake(unsigned int tick, NetPad pads[NET_PLACES], unsigned char *there, int wait_ms)
{
    uint64_t until = now_ms() + (uint64_t)wait_ms, now;
    uint32_t round;
    int i, got = 0;
    host_mutex_lock(L);
    round = V.round;
    for (;;) {
        if (V.phase != NET_IN || V.round != round || V.apart)
            break;
        if (tick < s_frames) {
            got = 1;
            break;
        }
        now = now_ms();
        if (!s_waits_since)
            s_waits_since = now;
        if (now >= until)
            break;
        host_cond_wait(s_news, L, (uint32_t)(until - now));
    }
    if (got) {
        const Frame *f = &s_frame[tick % KEPT];
        memcpy(pads, f->pad, sizeof f->pad);
        *there = f->there;
        s_waits_since = 0;
        if (s_hosting) {
            for (i = 1; i < NET_PLACES; i++)
                if (V.racing >> i & 1)
                    slack_add(&P[i], (float)(int32_t)(P[i].have - tick - 1));
        } else
            slack_add(&P[0], (float)(int32_t)(s_frames - tick - 1));
    }
    host_mutex_unlock(L);
    return got;
}

/* Of two machines the one that is ahead finds little ready when it plays a tick and the other
 * much: a tick ahead is a difference of two. */
int NetAhead(void)
{
    int i, ahead = 0;
    host_mutex_lock(L);
    if (s_ahead_rest > 0)
        s_ahead_rest--;
    else
        for (i = 0; i < NET_PLACES; i++) {
            if (s_hosting ? i == 0 || !(V.racing >> i & 1) : i != 0)
                continue;
            if (P[i].slack_known && P[i].his_slack - P[i].slack > 2.5f)
                ahead = 1;
        }
    if (ahead) {
        s_ahead_rest = 45;
        for (i = 0; i < NET_PLACES; i++)
            P[i].slack += 1;
    }
    host_mutex_unlock(L);
    return ahead;
}

void NetCheck(unsigned int tick, unsigned int sum)
{
    static int at;
    host_mutex_lock(L);
    s_sum_tick[at] = tick;
    s_sum[at] = sum;
    at = (at + 1) % SUMS;
    s_sum_last_tick = tick;
    s_sum_last = sum;
    if (s_hosting)
        sums_compare();
    host_mutex_unlock(L);
}

int NetWaiting(void)
{
    int ms;
    host_mutex_lock(L);
    ms = s_waits_since ? (int)(now_ms() - s_waits_since) : 0;
    host_mutex_unlock(L);
    return ms;
}

void NetRaceOver(void)
{
    host_mutex_lock(L);
    if (V.phase == NET_IN && P[0].over != V.round) {
        P[0].over = V.round;
        if (s_hosting) {
            tell_all();
            frames_make();
        } else
            send_guest(0);
    }
    host_mutex_unlock(L);
}

void NetRaceStop(void)
{
    host_mutex_lock(L);
    if (s_hosting && V.racing) {
        V.apart = 1;
        V.racing = 0;
        tell_all();
    }
    host_mutex_unlock(L);
}
