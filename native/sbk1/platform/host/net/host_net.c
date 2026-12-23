/* host_net.c: datagrams on the local network, for every system: Berkeley sockets, which
 * Windows has too, under a few names of its own. IPv4 alone: it is what a home's network
 * has for certain, and what a broadcast is there for. */
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <string.h>

#include "host.h"
#include "near.h"

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
typedef SOCKET sock;
typedef int socklen;
#define NONE INVALID_SOCKET
#define ERROR_NOW WSAGetLastError()
#ifndef SIO_UDP_CONNRESET
#define SIO_UDP_CONNRESET _WSAIOW(IOC_VENDOR, 12)
#endif
#else
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <ifaddrs.h>
#include <net/if.h>
#include <netinet/in.h>
#include <poll.h>
#include <sys/socket.h>
#include <unistd.h>
typedef int sock;
typedef socklen_t socklen;
#define NONE (-1)
#define ERROR_NOW errno
#define closesocket close
#endif

static sock s_sock = NONE;

static int start(void)
{
#ifdef _WIN32
    static int up;
    WSADATA d;
    if (!up)
        up = WSAStartup(MAKEWORD(2, 2), &d) == 0;
    return up;
#else
    return 1;
#endif
}

static void set(sock s, int what)
{
    int on = 1;
    setsockopt(s, SOL_SOCKET, what, (const char *)&on, sizeof on);
}

int host_net_open(int port, int tries)
{
    struct sockaddr_in a;
    socklen n = sizeof a;
    int i;
    host_net_close();
    if (!start())
        return 0;
    s_sock = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP);
    if (s_sock == NONE)
        return 0;
#ifdef _WIN32
    {
        u_long on = 1;
        BOOL off = FALSE;
        DWORD got = 0;
        ioctlsocket(s_sock, FIONBIO, &on);
        /* (else a datagram nobody took makes the next receive fail) */
        WSAIoctl(s_sock, SIO_UDP_CONNRESET, &off, sizeof off, NULL, 0, &got, NULL, NULL);
    }
#else
    fcntl(s_sock, F_SETFL, fcntl(s_sock, F_GETFL, 0) | O_NONBLOCK);
    fcntl(s_sock, F_SETFD, FD_CLOEXEC);
#endif
#ifdef SO_NOSIGPIPE
    set(s_sock, SO_NOSIGPIPE);
#endif
    set(s_sock, SO_BROADCAST);
    for (i = 0; i < (tries > 0 ? tries : 1); i++) {
        memset(&a, 0, sizeof a);
        a.sin_family = AF_INET;
        a.sin_addr.s_addr = htonl(INADDR_ANY);
        a.sin_port = htons((unsigned short)(port ? port + i : 0));
        if (bind(s_sock, (struct sockaddr *)&a, sizeof a) == 0) {
            memset(&a, 0, sizeof a);
            getsockname(s_sock, (struct sockaddr *)&a, &n);
            return ntohs(a.sin_port);
        }
    }
    host_net_close();
    return 0;
}

void host_net_close(void)
{
    if (s_sock != NONE)
        closesocket(s_sock);
    s_sock = NONE;
}

void host_net_send(host_addr to, const void *data, int size)
{
    struct sockaddr_in a;
    if (s_sock == NONE)
        return;
    memset(&a, 0, sizeof a);
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(to.ip);
    a.sin_port = htons(to.port);
    /* (one that cannot be sent is one that was lost) */
    (void)sendto(s_sock, (const char *)data, (size_t)size, 0, (struct sockaddr *)&a, sizeof a);
}

int host_net_receive(host_addr *from, void *data, int size)
{
    struct sockaddr_in a;
    int tries, n;
    if (s_sock == NONE)
        return -1;
    /* what an earlier datagram met with (nobody there, no way there) is told here too: it is
       passed over */
    for (tries = 0; tries < 64; tries++) {
        socklen len = sizeof a;
        n = (int)recvfrom(s_sock, (char *)data, (size_t)size, 0, (struct sockaddr *)&a, &len);
        if (n >= 0) {
            if (a.sin_family != AF_INET)
                continue;
            from->ip = ntohl(a.sin_addr.s_addr);
            from->port = ntohs(a.sin_port);
            return n;
        }
        switch (ERROR_NOW) {
#ifdef _WIN32
        case WSAEWOULDBLOCK:
            return 0;
        case WSAENOTSOCK:
        case WSAENETDOWN:
        case WSANOTINITIALISED:
            return -1;
#else
        case EAGAIN:
#if EWOULDBLOCK != EAGAIN
        case EWOULDBLOCK:
#endif
            return 0;
        case EBADF:             /* (iOS takes a sleeping app's sockets away) */
        case ENOTCONN:
        case ENOTSOCK:
            return -1;
#endif
        }
    }
    return 0;
}

void host_net_wait(uint32_t ms)
{
    if (s_sock == NONE) {
        host_sleep_ms(ms);
        return;
    }
#ifdef _WIN32
    {
        fd_set set;
        struct timeval tv;
        FD_ZERO(&set);
        FD_SET(s_sock, &set);
        tv.tv_sec = (long)(ms / 1000);
        tv.tv_usec = (long)(ms % 1000) * 1000;
        if (select(0, &set, NULL, NULL, &tv) < 0)
            host_sleep_ms(ms);
    }
#else
    {
        struct pollfd p[2];
        p[0].fd = s_sock;
        p[1].fd = near_wake_fd();       /* (-1 is passed over) */
        p[0].events = p[1].events = POLLIN;
        p[0].revents = p[1].revents = 0;
        if (poll(p, 2, (int)ms) < 0 || (p[0].revents & (POLLERR | POLLNVAL | POLLHUP)))
            host_sleep_ms(1);
    }
#endif
}

int host_net_addresses(host_net_address *out, int most)
{
    int n = 0;
    if (!start())
        return 0;
#ifdef _WIN32
    {
        INTERFACE_INFO info[32];
        DWORD got = 0, i;
        sock s = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP);
        if (s == NONE)
            return 0;
        if (WSAIoctl(s, SIO_GET_INTERFACE_LIST, NULL, 0, info, sizeof info, &got, NULL, NULL) != 0)
            got = 0;
        closesocket(s);
        for (i = 0; i < got / sizeof info[0] && n < most; i++) {
            if (!(info[i].iiFlags & IFF_UP) || (info[i].iiFlags & IFF_LOOPBACK))
                continue;
            out[n].ip = ntohl(info[i].iiAddress.AddressIn.sin_addr.s_addr);
            out[n++].mask = ntohl(info[i].iiNetmask.AddressIn.sin_addr.s_addr);
        }
    }
#else
    {
        struct ifaddrs *all, *i;
        if (getifaddrs(&all) != 0)
            return 0;
        for (i = all; i != NULL && n < most; i = i->ifa_next) {
            if (!i->ifa_addr || !i->ifa_netmask || i->ifa_addr->sa_family != AF_INET)
                continue;
            if (!(i->ifa_flags & IFF_UP) || (i->ifa_flags & (IFF_LOOPBACK | IFF_POINTOPOINT)))
                continue;               /* (a telephone's own line is no place to look) */
            out[n].ip = ntohl(((struct sockaddr_in *)i->ifa_addr)->sin_addr.s_addr);
            out[n++].mask = ntohl(((struct sockaddr_in *)i->ifa_netmask)->sin_addr.s_addr);
        }
        freeifaddrs(all);
    }
#endif
    return n;
}
