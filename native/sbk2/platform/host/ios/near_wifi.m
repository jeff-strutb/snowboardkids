/* near_wifi.m: near.h's Wi-Fi of the iPhone and iPad: Network framework with "peer to peer", the
 * Wi-Fi AirDrop goes over, which needs no router and no network joined, only that Wi-Fi is on.
 *
 * The host listens for datagrams under a service name made for this game alone and tells it over
 * Bluetooth; a guest connects to that name. The system finds the way: a network both are in, or
 * straight from one to the other. All of it is on one queue. */
#import <Foundation/Foundation.h>
#import <Network/Network.h>
#include <stdio.h>
#include <string.h>
#include "near.h"

#define TYPE "_snowkids2._udp"          /* (Info.plist, NSBonjourServices) */
#define AGAIN_S 2
#define LAST_S 0.4

static dispatch_queue_t s_queue;
static nw_listener_t s_listener;
static NSMutableDictionary<NSNumber *, nw_connection_t> *s_guests;      /* the host's, by near.h's "from" */
static nw_connection_t s_host;          /* a guest's */
static BOOL s_host_ready;
static uint64_t s_count;
static unsigned s_run;                  /* another one each time it ends */

static void start(void)
{
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        s_queue = dispatch_queue_create("near wifi", dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_USER_INTERACTIVE, 0));
        s_guests = [NSMutableDictionary dictionary];
    });
}

static nw_parameters_t parameters(void)
{
    nw_parameters_t p = nw_parameters_create_secure_udp(NW_PARAMETERS_DISABLE_PROTOCOL, NW_PARAMETERS_DEFAULT_CONFIGURATION);
    nw_parameters_set_include_peer_to_peer(p, true);
    nw_parameters_set_service_class(p, nw_service_class_interactive_voice);
    nw_parameters_prohibit_interface_type(p, nw_interface_type_cellular);
    return p;
}

static void hear(nw_connection_t c, uint64_t from)
{
    nw_connection_receive_message(c, ^(dispatch_data_t data, nw_content_context_t context, bool whole, nw_error_t error) {
        if (data)
            dispatch_data_apply(data, ^bool(dispatch_data_t part, size_t at, const void *bytes, size_t size) {
                if (at == 0 && size == dispatch_data_get_size(data))
                    near_wifi_came(from, bytes, (int)size);
                return true;
            });
        if (!error)
            hear(c, from);
    });
}

static void guest_comes(nw_connection_t c)
{
    NSNumber *number = @(++s_count);
    s_guests[number] = c;
    nw_connection_set_queue(c, s_queue);
    nw_connection_set_state_changed_handler(c, ^(nw_connection_state_t state, nw_error_t error) {
        nw_connection_t mine = s_guests[number];
        if (state == nw_connection_state_failed && mine)
            nw_connection_cancel(mine);
        if (state == nw_connection_state_failed || state == nw_connection_state_cancelled)
            [s_guests removeObjectForKey:number];
    });
    nw_connection_start(c);
    hear(c, number.unsignedLongLongValue);
}

static void listen_now(unsigned run)
{
    char name[32];
    nw_listener_t l;
    if (run != s_run || s_listener)
        return;
    l = nw_listener_create(parameters());
    if (!l)
        return;
    snprintf(name, sizeof name, "sbk-%08x%08x", arc4random(), arc4random());
    nw_listener_set_queue(l, s_queue);
    nw_listener_set_advertise_descriptor(l, nw_advertise_descriptor_create_bonjour_service(name, TYPE, NULL));
    nw_listener_set_new_connection_handler(l, ^(nw_connection_t c) { guest_comes(c); });
    NSString *told = @(name);
    nw_listener_set_state_changed_handler(l, ^(nw_listener_state_t state, nw_error_t error) {
        if (run != s_run)
            return;
        if (state == nw_listener_state_ready) {
            near_wifi_ready(told.UTF8String, (int)strlen(told.UTF8String));
        } else if (state == nw_listener_state_failed) {
            NSLog(@"near: no Wi-Fi to listen on: %@", error);
            nw_listener_cancel(s_listener);
            s_listener = nil;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, AGAIN_S * NSEC_PER_SEC), s_queue, ^{ listen_now(run); });
        }
    });
    s_listener = l;
    nw_listener_start(l);
}

static void join_now(unsigned run, NSString *name)
{
    nw_connection_t c;
    if (run != s_run || s_host)
        return;
    c = nw_connection_create(nw_endpoint_create_bonjour_service(name.UTF8String, TYPE, "local."), parameters());
    nw_connection_set_queue(c, s_queue);
    nw_connection_set_state_changed_handler(c, ^(nw_connection_state_t state, nw_error_t error) {
        if (run != s_run)
            return;
        s_host_ready = state == nw_connection_state_ready;
        if (state == nw_connection_state_failed) {      /* (until then Bluetooth has it) */
            nw_connection_cancel(s_host);
            s_host = nil;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, AGAIN_S * NSEC_PER_SEC), s_queue, ^{ join_now(run, name); });
        }
    });
    s_host = c;
    nw_connection_start(c);
    hear(c, 0);
}

/* ---- near.h ------------------------------------------------------------------------------------- */
int near_sys_wifi(void) { return NEAR_WIFI_APPLE; }

void near_sys_wifi_host(void)
{
    start();
    dispatch_async(s_queue, ^{ listen_now(s_run); });
}

void near_sys_wifi_join(const void *invite, int size)
{
    NSString *name = [[NSString alloc] initWithBytes:invite length:(NSUInteger)size encoding:NSUTF8StringEncoding];
    start();
    if (name)
        dispatch_async(s_queue, ^{ join_now(s_run, name); });
}

void near_sys_wifi_send(uint64_t to, const void *bytes, int size)
{
    dispatch_data_t data = dispatch_data_create(bytes, (size_t)size, NULL, DISPATCH_DATA_DESTRUCTOR_DEFAULT);
    start();
    dispatch_async(s_queue, ^{
        nw_connection_t c = to ? s_guests[@(to)] : s_host_ready ? s_host : nil;
        if (c)
            nw_connection_send(c, data, NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true, NW_CONNECTION_SEND_IDEMPOTENT_CONTENT);
    });
}

void near_sys_wifi_end(void)
{
    start();
    dispatch_async(s_queue, ^{
        nw_listener_t l = s_listener;
        NSArray<nw_connection_t> *all = s_guests.allValues;
        if (s_host)
            all = [all arrayByAddingObject:s_host];
        s_run++;
        s_listener = nil;
        s_host = nil;
        s_host_ready = NO;
        [s_guests removeAllObjects];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(LAST_S * NSEC_PER_SEC)), s_queue, ^{
            if (l)
                nw_listener_cancel(l);
            for (nw_connection_t c in all)
                nw_connection_cancel(c);
        });
    });
}
