/* near.h: play with telephones close by without any network: Bluetooth Low Energy, iPhones,
 * iPads and Android's among each other, and between two of the same kind Wi-Fi without a router.
 *
 * The host shows itself, one who looks for games connects to every host he sees, and between
 * two there is then a link that takes packets as a socket does (net.c). A host's address there
 * is that of its link: 240.0.0.0 and the link's number, addresses that no network has.
 *
 *   near.c            the packets of a link, for every system
 *   host/ios, host/android   the system's Bluetooth (near_ios.m; near_android.c and Near.java) and
 *                     its direct Wi-Fi (near_wifi.m; near_android.c and Direct.java)
 *
 * The systems without it have near_state() NEAR_NONE, and the rest does nothing there.
 *
 * What goes over the air: a service with one characteristic, whose two bytes (the low one
 * first) are the number (PSM) of the host's L2CAP channel. In the channel, both ways, one
 * after the other: the packet's length (2 bytes, the low one first), how many packets have
 * come from the other side (1 byte, it goes round), the packet. One of no length only counts.
 *
 * Wi-Fi. Every link begins over Bluetooth. A guest who has joined says what kind of Wi-Fi he has
 * (WANT); a host of the same kind makes his ready and sends what it takes to get there, and a
 * number for this link (INVITE). These two go through the channel with the top bit of the length
 * set. From then on the packets go over Wi-Fi, each behind the link's number (4 bytes, the low
 * one first), and as long as nothing was heard there for a moment over Bluetooth as well. So
 * nobody waits for the Wi-Fi, and nothing ends when it does. */
#ifndef SBK_NEAR_H
#define SBK_NEAR_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define NEAR_LINKS 8
#define NEAR_PACKET 1200
#define NEAR_FRAME (NEAR_PACKET + 3)
#define NEAR_INVITE 200         /* what the system's Wi-Fi may say of itself */

enum { NEAR_NONE, NEAR_ON, NEAR_OFF, NEAR_DENIED };     /* not there; to be used; switched off; the player said no */

/* ---- for net.c ------------------------------------------------------------------------ */
int  near_state(void);
void near_open(int hosts);              /* be seen (1), or look for those who are (0) */
void near_close(void);                  /* the end of it; what was sent before still goes */
void near_only(int link);               /* look no further; all links but this one (0: all) are let go */
int  near_links(int *link, int most);   /* the numbers of those there are: how many */
/* A packet that waits here is replaced by a newer one of its kind: each has all that is not
 * confirmed yet, and a slow link is to carry the newest, not all of them */
void near_send(int link, int kind, const void *data, int size);
int  near_receive(int *link, void *data, int size);     /* the next one's size, 0 when there is none */
int  near_alone(void);                  /* a check of this alone: nothing is to go over a network */
int  near_wake_fd(void);                /* can be read while packets are there; -1: there is none */

#define NEAR_IP 0xF0000000u
#define NEAR_IS(ip) (((ip) & 0xFFFF0000u) == NEAR_IP)
#define NEAR_LINK(ip) ((int)((ip) & 0xFFFFu))

/* ---- between near.c and the system ------------------------------------------------------ */
/* called by near.c, from any thread; none of them waits for anything */
int  near_sys_state(void);
void near_sys_open(int hosts);
void near_sys_close(void);              /* links that are there end by near_next's word */
void near_sys_only(void);               /* look no further */
void near_sys_write(int link);          /* near_next has something */

/* Wi-Fi without a router. The same rules */
enum { NEAR_WIFI_NONE, NEAR_WIFI_APPLE, NEAR_WIFI_ANDROID };    /* two kinds that do not meet */
int  near_sys_wifi(void);               /* which one there is */
void near_sys_wifi_host(void);          /* make it ready: near_wifi_ready tells */
void near_sys_wifi_join(const void *invite, int size);
/* a datagram, which may be lost: a guest's to the host (to 0), the host's to where one came from */
void near_sys_wifi_send(uint64_t to, const void *bytes, int size);
void near_sys_wifi_end(void);           /* what was sent before still goes */

/* called by the system */
void near_wifi_ready(const void *invite, int size);
void near_wifi_came(uint64_t from, const void *bytes, int size);
int  near_linked(void);                 /* a channel is open: its link's number, 0 when it is not wanted */
void near_unlinked(int link);           /* it is gone */
int  near_came(int link, const void *bytes, int size);  /* 0: that was nonsense, end it */
/* the next bytes for the other side, NEAR_FRAME at most, waited for up to wait_ms: how many; 0:
 * none now; -1: none any more, end the link once what was written is gone */
int  near_next(int link, void *bytes, int wait_ms);

#ifdef __cplusplus
}
#endif
#endif
