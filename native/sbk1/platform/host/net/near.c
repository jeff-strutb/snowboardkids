/* near.c: the packets of the links to telephones close by (near.h), for every system.
 *
 * A link is a stream of bytes that loses nothing and keeps the order, but it is slow, and the
 * system takes far more than the air has carried: what is written lies there and grows old. So
 * no more than WINDOW packets are under way, by the other side's count of them, and what waits
 * waits here, one of each kind, the newest.
 *
 * Over Wi-Fi a packet goes at once. Bluetooth stays beside it, and is used too while nothing has
 * been heard over Wi-Fi for QUIET_MS; a link is gone when both are.
 *
 * The systems without Bluetooth play have a stand-in for checks, which tries all of this without
 * a radio: SBK_NEAR_TEST=PORT links the runs on one machine over TCP, and nothing else is used. */
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef __APPLE__
#include <TargetConditionals.h>
#endif
#ifndef _WIN32
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#endif
#include "host.h"
#include "near.h"

#if defined(NEAR_STANDIN)               /* (a check of a system's Wi-Fi without its Bluetooth) */
#define NEAR_TEST 1
#elif defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
#define NEAR_SYSTEM 1
#elif !defined(_WIN32)
#define NEAR_TEST 1
#endif

#if defined(NEAR_SYSTEM) || defined(NEAR_TEST)

#define WINDOW 6
#define BOXES 8                 /* kinds that wait at a time */
#define CAME 64                 /* packets for net.c */
#define CLOSES_MS 400           /* so long what was sent last may take */
#define QUIET_MS 400            /* Wi-Fi that is not heard for so long is not relied on */
#define SILENT_MS 3000          /* and alone, without Bluetooth, for so long: gone */
#define TOP 0x8000              /* of a length: the packet is near.c's own */
enum { WANT = 0x101, INVITE };  /* kinds of these; the first byte is the low one */

typedef struct Box {
    int kind, size;             /* size 0: empty */
    uint32_t turn;              /* the one that waits longest goes first */
    uint8_t b[NEAR_PACKET];
} Box;

typedef struct Link {
    int number;                 /* 0: none */
    int radio;                  /* its channel is there */
    int closing;
    uint64_t closes;
    uint8_t sent, confirmed;    /* packets, going round */
    uint8_t got, told;
    Box box[BOXES];
    uint8_t in[NEAR_FRAME];     /* what has come of the next frame */
    int in_n;
    uint32_t token;             /* its number over Wi-Fi, 0: not yet */
    int wants;                  /* the host's: this guest can be invited */
    int wifi;                   /* there is somewhere to send to */
    uint64_t to, heard;         /* where; when something came from there */
} Link;

typedef struct Came {
    int link, size;
    uint8_t b[NEAR_PACKET];
} Came;

static host_mutex *M;
static host_cond *s_more;
static Link s_link[NEAR_LINKS];
static Came s_came[CAME];
static unsigned s_first, s_last;
static int s_on, s_number;
static uint32_t s_turn;
static int s_pipe[2] = { -1, -1 };
static uint8_t s_invite[NEAR_INVITE];   /* the host's Wi-Fi, once it is ready */
static int s_invite_n, s_wifi;          /* s_wifi: it was asked for */

/* (net.c's thread and the game's come here one at a time, under net.c's lock; the system only
 * after near_open) */
static void near_ready(void)
{
    int i;
    if (M)
        return;
    s_more = host_cond_new();
    if (pipe(s_pipe) == 0) {
        for (i = 0; i < 2; i++) {
            fcntl(s_pipe[i], F_SETFL, fcntl(s_pipe[i], F_GETFL, 0) | O_NONBLOCK);
            fcntl(s_pipe[i], F_SETFD, FD_CLOEXEC);
        }
    } else {
        s_pipe[0] = s_pipe[1] = -1;
    }
    M = host_mutex_new();
}

static Link *link_of(int number)
{
    int i;
    for (i = 0; number && i < NEAR_LINKS; i++)
        if (s_link[i].number == number)
            return &s_link[i];
    return NULL;
}

static int wifi_heard(const Link *l, uint64_t now, int ms) { return l->wifi && l->heard && now - l->heard < ms * 1000000ull; }

/* those whose channel has ended and whose Wi-Fi is silent */
static void links_look(uint64_t now)
{
    int i;
    for (i = 0; i < NEAR_LINKS; i++)
        if (s_link[i].number && !s_link[i].radio && !wifi_heard(&s_link[i], now, SILENT_MS)) {
            fprintf(stderr, "near: link %d has ended\n", s_link[i].number);
            s_link[i].number = 0;
        }
}

/* into the channel's boxes */
static void box_put(Link *l, int kind, const void *data, int size)
{
    Box *b;
    int i;
    for (i = 0; i < BOXES && !(l->box[i].size && l->box[i].kind == kind); i++)
        ;
    if (i < BOXES) {
        b = &l->box[i];         /* (it keeps its turn) */
    } else {                    /* an empty one, or the one that has waited longest */
        b = &l->box[0];
        for (i = 1; i < BOXES && b->size; i++)
            if (!l->box[i].size || (int32_t)(l->box[i].turn - b->turn) < 0)
                b = &l->box[i];
        b->turn = ++s_turn;
    }
    b->kind = kind;
    b->size = size;
    memcpy(b->b, data, (size_t)size);
    host_cond_broadcast(s_more);
}

static void put32(uint8_t *b, uint32_t v)
{
    int i;
    for (i = 0; i < 4; i++)
        b[i] = (uint8_t)(v >> i * 8);
}
static uint32_t get32(const uint8_t *b) { return b[0] | b[1] << 8 | b[2] << 16 | (uint32_t)b[3] << 24; }

/* the host's: to one who wants it, once there is something to say */
static int invite(Link *l)
{
    uint8_t b[6 + NEAR_INVITE];
    uint64_t x = host_ticks_ns() * 0x9E3779B97F4A7C15ull + (uintptr_t)l;
    if (!l->wants || !s_invite_n || !l->radio || l->closing)
        return 0;
    if (!l->token)
        l->token = (uint32_t)(x ^ x >> 31) | 1;
    b[0] = (uint8_t)INVITE;
    b[1] = (uint8_t)near_sys_wifi();
    put32(b + 2, l->token);
    memcpy(b + 6, s_invite, (size_t)s_invite_n);
    box_put(l, INVITE, b, 6 + s_invite_n);
    return 1;
}

static void link_close(Link *l)
{
    if (!l->radio)
        l->number = 0;
    if (l->closing)
        return;
    l->closing = 1;
    l->closes = host_ticks_ns() + CLOSES_MS * 1000000ull;
}

/* all links but one; near_sys_write for each is the caller's, without the lock: the numbers */
static int links_close(int except, int *number)
{
    int i, n = 0;
    for (i = 0; i < NEAR_LINKS; i++)
        if (s_link[i].number && s_link[i].number != except) {
            number[n++] = s_link[i].number;
            link_close(&s_link[i]);
        }
    host_cond_broadcast(s_more);
    return n;
}

/* ---- for net.c -------------------------------------------------------------------------- */
int near_state(void)
{
    static uint64_t asked;
    static int state;
    uint64_t now = host_ticks_ns();
    if (!asked || now - asked > 250000000u) {   /* (a menu asks for each picture) */
        asked = now;
        state = near_sys_state();
    }
    return state;
}

int near_wake_fd(void) { return s_pipe[0]; }

void near_open(int hosts)
{
    if (near_sys_state() == NEAR_NONE)
        return;
    near_ready();
    near_close();
    host_mutex_lock(M);
    s_on = 1;
    s_first = s_last = 0;
    s_invite_n = 0;
    host_mutex_unlock(M);
    near_sys_open(hosts);
}

void near_close(void)
{
    int number[NEAR_LINKS], n, i, wifi;
    if (!M)
        return;
    host_mutex_lock(M);
    i = s_on;
    s_on = 0;
    n = links_close(0, number);
    wifi = s_wifi;
    s_wifi = s_invite_n = 0;
    host_mutex_unlock(M);
    if (i)
        near_sys_close();
    if (wifi)
        near_sys_wifi_end();
    for (i = 0; i < n; i++)
        near_sys_write(number[i]);
}

void near_only(int link)
{
    int number[NEAR_LINKS], n, i, kind = near_sys_wifi();
    uint8_t want[2] = { (uint8_t)WANT, (uint8_t)kind };
    Link *l;
    if (!M)
        return;
    host_mutex_lock(M);
    i = s_on;
    s_on = 0;                   /* (one that is just being made comes too late) */
    n = links_close(link, number);
    if (kind != NEAR_WIFI_NONE && (l = link_of(link)) != NULL && !l->closing) {
        box_put(l, WANT, want, sizeof want);
        number[n++] = link;
    }
    host_mutex_unlock(M);
    if (i)
        near_sys_only();
    for (i = 0; i < n; i++)
        near_sys_write(number[i]);
}

int near_links(int *link, int most)
{
    int i, n = 0;
    if (!M)
        return 0;
    host_mutex_lock(M);
    links_look(host_ticks_ns());
    for (i = 0; i < NEAR_LINKS && n < most; i++)
        if (s_link[i].number && !s_link[i].closing)
            link[n++] = s_link[i].number;
    host_mutex_unlock(M);
    return n;
}

void near_send(int link, int kind, const void *data, int size)
{
    uint8_t b[4 + NEAR_PACKET];
    uint64_t now = host_ticks_ns(), to = 0;
    int wifi = 0, radio = 0;
    Link *l;
    if (!M || size <= 0 || size > NEAR_PACKET)
        return;
    host_mutex_lock(M);
    links_look(now);
    l = link_of(link);
    if (l && !l->closing) {
        wifi = l->wifi;
        to = l->to;
        put32(b, l->token);
        radio = l->radio && !wifi_heard(l, now, QUIET_MS);
        if (radio)
            box_put(l, kind, data, size);
    }
    host_mutex_unlock(M);
    if (wifi) {
        memcpy(b + 4, data, (size_t)size);
        near_sys_wifi_send(to, b, 4 + size);
    }
    if (radio)
        near_sys_write(link);
}

int near_receive(int *link, void *data, int size)
{
    int n = 0;
    uint8_t drop[64];
    if (!M)
        return 0;
    host_mutex_lock(M);
    if (s_first != s_last) {
        const Came *c = &s_came[s_first++ % CAME];
        n = c->size < size ? c->size : size;
        *link = c->link;
        memcpy(data, c->b, (size_t)n);
    }
    if (s_first == s_last)
        while (s_pipe[0] >= 0 && read(s_pipe[0], drop, sizeof drop) > 0)
            ;
    host_mutex_unlock(M);
    return n;
}

/* ---- for the system ----------------------------------------------------------------------- */
int near_linked(void)
{
    int i, number = 0;
    host_mutex_lock(M);
    for (i = 0; s_on && i < NEAR_LINKS; i++)
        if (!s_link[i].number) {
            memset(&s_link[i], 0, sizeof s_link[i]);
            s_number = s_number % 0xFFFF + 1;
            number = s_link[i].number = s_number;
            s_link[i].radio = 1;
            fprintf(stderr, "near: link %d\n", number);
            break;
        }
    host_mutex_unlock(M);
    return number;
}

void near_unlinked(int link)
{
    Link *l;
    host_mutex_lock(M);
    if ((l = link_of(link)) != NULL) {
        l->radio = 0;
        if (l->closing)
            l->heard = 0;
        links_look(host_ticks_ns());
        if (l->number)
            fprintf(stderr, "near: link %d goes on over Wi-Fi alone\n", link);
    }
    host_cond_broadcast(s_more);
    host_mutex_unlock(M);
}

/* a packet for net.c */
static void packet_add(int link, const uint8_t *b, int size)
{
    Came *c;
    if (s_last - s_first >= CAME)       /* (it is lost, as others are) */
        return;
    c = &s_came[s_last++ % CAME];
    c->link = link;
    c->size = size;
    memcpy(c->b, b, (size_t)size);
    if (s_pipe[1] >= 0 && write(s_pipe[1], "", 1) < 0) { /* (it is full: awake already) */ }
}

/* WANT and INVITE. What the system is to do for it is the caller's, without the lock */
static int own_take(Link *l, const uint8_t *b, int size)
{
    if (size < 2 || b[1] != near_sys_wifi() || b[1] == NEAR_WIFI_NONE || l->closing)
        return 0;
    if (b[0] == (uint8_t)WANT) {
        l->wants = 1;
        if (!invite(l) && !s_wifi) {
            s_wifi = 1;
            return WANT;
        }
    } else if (b[0] == (uint8_t)INVITE && size > 6 && size <= 6 + NEAR_INVITE && !l->wifi) {
        l->token = get32(b + 2);
        l->wifi = s_wifi = 1;
        return INVITE;
    }
    return 0;
}

void near_wifi_ready(const void *bytes, int size)
{
    int number[NEAR_LINKS], n = 0, i;
    if (size <= 0 || size > NEAR_INVITE)
        return;
    host_mutex_lock(M);
    if (s_wifi) {
        memcpy(s_invite, bytes, (size_t)size);
        s_invite_n = size;
        for (i = 0; i < NEAR_LINKS; i++)
            if (s_link[i].number && invite(&s_link[i]))
                number[n++] = s_link[i].number;
    }
    host_mutex_unlock(M);
    for (i = 0; i < n; i++)
        near_sys_write(number[i]);
}

void near_wifi_came(uint64_t from, const void *bytes, int size)
{
    const uint8_t *b = bytes;
    int i;
    if (size <= 4 || size > 4 + NEAR_PACKET)
        return;
    host_mutex_lock(M);
    for (i = 0; i < NEAR_LINKS; i++) {
        Link *l = &s_link[i];
        if (!l->number || l->closing || !l->token || l->token != get32(b))
            continue;
        if (!l->heard)
            fprintf(stderr, "near: link %d has Wi-Fi\n", l->number);
        l->wifi = 1;
        l->to = from;
        l->heard = host_ticks_ns();
        packet_add(l->number, b + 4, size - 4);
        break;
    }
    host_mutex_unlock(M);
}

int near_came(int link, const void *bytes, int size)
{
    const uint8_t *b = bytes;
    uint8_t own[6 + NEAR_INVITE];
    int ok = 1, writes = 0, own_n = 0, todo = 0;
    Link *l;
    host_mutex_lock(M);
    l = link_of(link);
    while (l && ok && size > 0) {
        int whole = l->in_n < 3 ? 3 : 3 + ((l->in[0] | l->in[1] << 8) & ~TOP), n;
        if (whole > NEAR_FRAME) {
            ok = 0;
            break;
        }
        n = whole - l->in_n < size ? whole - l->in_n : size;
        memcpy(l->in + l->in_n, b, (size_t)n);
        l->in_n += n;
        b += n;
        size -= n;
        if (l->in_n < 3 || l->in_n < 3 + ((l->in[0] | l->in[1] << 8) & ~TOP))
            continue;
        if ((uint8_t)(l->in[2] - l->confirmed) <= (uint8_t)(l->sent - l->confirmed))
            l->confirmed = l->in[2];
        writes = 1;
        if (l->in_n > 3) {
            l->got++;
            if (!(l->in[1] & TOP >> 8)) {
                packet_add(link, l->in + 3, l->in_n - 3);
            } else if ((n = own_take(l, l->in + 3, l->in_n - 3)) != 0) {
                todo = n;
                own_n = l->in_n - 3;
                memcpy(own, l->in + 3, (size_t)own_n);
            }
        }
        l->in_n = 0;
    }
    if (writes)
        host_cond_broadcast(s_more);
    host_mutex_unlock(M);
    if (writes)
        near_sys_write(link);
    if (todo == WANT)
        near_sys_wifi_host();
    else if (todo == INVITE)
        near_sys_wifi_join(own + 6, own_n - 6);
    return ok;
}

int near_next(int link, void *bytes, int wait_ms)
{
    uint8_t *out = bytes;
    uint64_t now = host_ticks_ns(), until = now + (uint64_t)wait_ms * 1000000u;
    int n = 0;
    host_mutex_lock(M);
    for (;;) {
        Link *l = link_of(link);
        Box *b = NULL;
        int i;
        if (!l || !l->radio) {
            n = -1;
            break;
        }
        for (i = 0; i < BOXES; i++)
            if (l->box[i].size && (!b || (int32_t)(l->box[i].turn - b->turn) < 0))
                b = &l->box[i];
        if (l->closing && (!b || now >= l->closes)) {
            n = -1;
            break;
        }
        if (b && !l->closing && (uint8_t)(l->sent - l->confirmed) >= WINDOW)
            b = NULL;
        if (b || l->got != l->told) {
            n = b ? b->size : 0;
            out[0] = (uint8_t)n;
            out[1] = (uint8_t)((n | (b && b->kind >= WANT ? TOP : 0)) >> 8);
            out[2] = l->told = l->got;
            if (b) {
                memcpy(out + 3, b->b, (size_t)n);
                b->size = 0;
                l->sent++;
            }
            n += 3;
            break;
        }
        if (now >= until)
            break;
        host_cond_wait(s_more, M, (uint32_t)((until - now) / 1000000u + 1));
        now = host_ticks_ns();
    }
    host_mutex_unlock(M);
    return n;
}

#else
int  near_state(void) { return NEAR_NONE; }
void near_open(int hosts) { (void)hosts; }
void near_close(void) { }
void near_only(int link) { (void)link; }
int  near_links(int *link, int most) { (void)link; (void)most; return 0; }
void near_send(int link, int kind, const void *data, int size) { (void)link; (void)kind; (void)data; (void)size; }
int  near_receive(int *link, void *data, int size) { (void)link; (void)data; (void)size; return 0; }
int  near_wake_fd(void) { return -1; }
#endif

#ifndef NEAR_TEST
int near_alone(void) { return 0; }
#else
/* ---- the stand-in: a host listens at PORT or one of the next three, who looks tries them all ---- */
#include <arpa/inet.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <poll.h>
#include <sys/socket.h>

#define TEST_PORTS 4
static int s_test_hosts = -1;           /* -1: neither */
static unsigned s_test_run;
typedef struct Test { int fd, link, port; } Test;
static int s_test_to[TEST_PORTS];       /* a link to it is there */

static int test_port(void)
{
    const char *e = getenv("SBK_NEAR_TEST");
    return e ? atoi(e) : 0;
}

int near_sys_state(void) { return test_port() ? NEAR_ON : NEAR_NONE; }
int near_alone(void) { return test_port() != 0; }

static void *test_writes(void *v)
{
    Test *t = v;
    uint8_t b[NEAR_FRAME];
    int n, at, k;
    while ((n = near_next(t->link, b, 1000)) >= 0)
        for (at = 0; at < n; at += k)
            if ((k = (int)send(t->fd, b + at, (size_t)(n - at), 0)) <= 0)
                goto end;
end:
    shutdown(t->fd, SHUT_RDWR);
    return NULL;
}

static void *test_link(void *v)
{
    Test *t = v;
    uint8_t b[512];
    int n, on = 1;
#ifdef SO_NOSIGPIPE
    setsockopt(t->fd, SOL_SOCKET, SO_NOSIGPIPE, &on, sizeof on);
#endif
    setsockopt(t->fd, IPPROTO_TCP, TCP_NODELAY, &on, sizeof on);
    t->link = near_linked();
    if (t->link) {
        host_thread_start(test_writes, t);
        while ((n = (int)recv(t->fd, b, sizeof b, 0)) > 0) {
            host_sleep_ms(15);          /* (as slow as the air) */
            if (!near_came(t->link, b, n))
                break;
        }
        near_unlinked(t->link);
        host_sleep_ms(1500);            /* (test_writes is through by then) */
    }
    close(t->fd);
    if (t->port >= 0)
        s_test_to[t->port] = 0;
    free(t);
    return NULL;
}

static void test_begin(int fd, int port)
{
    Test *t = calloc(1, sizeof *t);
    fcntl(fd, F_SETFL, fcntl(fd, F_GETFL, 0) & ~O_NONBLOCK);
    t->fd = fd;
    t->port = port;
    if (port >= 0)
        s_test_to[port] = 1;
    host_thread_start(test_link, t);
}

static void *test_main(void *v)
{
    unsigned run = (unsigned)(uintptr_t)v;
    int hosts = s_test_hosts, at = -1, i, fd;
    struct sockaddr_in a;
    memset(&a, 0, sizeof a);
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    for (i = 0; hosts && i < TEST_PORTS && at < 0; i++) {
        a.sin_port = htons((uint16_t)(test_port() + i));
        at = socket(AF_INET, SOCK_STREAM, 0);
        if (bind(at, (struct sockaddr *)&a, sizeof a) != 0 || listen(at, 4) != 0) {
            close(at);
            at = -1;
        }
    }
    while (run == s_test_run) {
        if (hosts) {
            struct pollfd p = { at, POLLIN, 0 };
            if (at < 0)
                break;
            if (poll(&p, 1, 50) > 0 && (fd = accept(at, NULL, NULL)) >= 0)
                test_begin(fd, -1);
            continue;
        }
        for (i = 0; i < TEST_PORTS && run == s_test_run; i++) {
            if (s_test_to[i])
                continue;
            a.sin_port = htons((uint16_t)(test_port() + i));
            fd = socket(AF_INET, SOCK_STREAM, 0);
            if (connect(fd, (struct sockaddr *)&a, sizeof a) == 0)
                test_begin(fd, i);
            else
                close(fd);
        }
        host_sleep_ms(200);
    }
    if (at >= 0)
        close(at);
    return NULL;
}

void near_sys_open(int hosts)
{
    s_test_hosts = hosts;
    host_thread_start(test_main, (void *)(uintptr_t)++s_test_run);
}
void near_sys_close(void) { s_test_run++; }
void near_sys_only(void) { s_test_run++; }
#ifndef NEAR_STANDIN
int  near_sys_wifi(void) { return NEAR_WIFI_NONE; }
void near_sys_wifi_host(void) { }
void near_sys_wifi_join(const void *invite, int size) { (void)invite; (void)size; }
void near_sys_wifi_send(uint64_t to, const void *bytes, int size) { (void)to; (void)bytes; (void)size; }
void near_sys_wifi_end(void) { }
#endif
void near_sys_write(int link) { (void)link; }
#endif
