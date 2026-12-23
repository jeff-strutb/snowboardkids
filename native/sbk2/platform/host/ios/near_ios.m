/* near_ios.m: near.h's part of the iPhone and iPad: Core Bluetooth.
 *
 * The host is the peripheral: he opens an L2CAP channel's number, puts it in a characteristic and
 * shows the service. Who looks for games is the central: he connects to every host he sees, reads
 * the number and opens the channel. A channel is two streams.
 *
 * All of it is on a thread of its own with a run loop (on_loop). What Core Bluetooth tells comes
 * on a queue and is passed on to there. The service stays as it was made once, for a telephone
 * remembers another's; only whether it is shown changes.
 *
 * iOS asks the player the first time (NSBluetoothAlwaysUsageDescription), and shows its own
 * message when Bluetooth is switched off. */
#import <CoreBluetooth/CoreBluetooth.h>
#import <Foundation/Foundation.h>
#include <stdatomic.h>
#include "near.h"

#define SERVICE @"5B0A1C50-7E0D-4E5B-9C1F-53424B320001"
#define NUMBER @"5B0A1C50-7E0D-4E5B-9C1F-53424B320002"
#define CONNECTS_S 8            /* a host that has not opened a channel by then is let go */
#define AGAIN_S 1
#define MOST_HOSTS 4            /* connected to at a time */

@interface NearLink : NSObject <NSStreamDelegate>
@property(nonatomic) int number;
@property(nonatomic) BOOL ends;
@property(nonatomic, strong) CBL2CAPChannel *channel;
@property(nonatomic, strong) CBPeripheral *host;        /* nil: this machine is the host */
@property(nonatomic, strong) NSMutableData *out;
@end

@interface NearRadio : NSObject <CBCentralManagerDelegate, CBPeripheralManagerDelegate, CBPeripheralDelegate>
@end

static NearRadio *s_radio;
static CFRunLoopRef s_loop;
static dispatch_queue_t s_queue;
static CBCentralManager *s_central;
static CBPeripheralManager *s_peripheral;
static NSMutableDictionary<NSUUID *, CBPeripheral *> *s_hosts;  /* connected to, or about to be */
static NSMutableArray<NearLink *> *s_links;
static CBUUID *s_service, *s_number;
static CBL2CAPPSM s_psm;
static BOOL s_shown;                    /* the service is there */
static int s_wants;                     /* 0 nothing, 1 to be seen, 2 to look */
static atomic_int s_state = NEAR_ON;

/* on the thread, in turn */
static void on_loop(void (^what)(void))
{
    CFRunLoopPerformBlock(s_loop, kCFRunLoopCommonModes, what);
    CFRunLoopWakeUp(s_loop);
}

static void later(double seconds, void (^what)(void))
{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(seconds * NSEC_PER_SEC)), s_queue, ^{ on_loop(what); });
}

static void state_take(CBManagerState state)
{
    if (state == CBManagerStateUnauthorized)
        s_state = NEAR_DENIED;
    else if (state == CBManagerStatePoweredOff)
        s_state = NEAR_OFF;
    else if (state == CBManagerStateUnsupported)
        s_state = NEAR_NONE;
    else
        s_state = NEAR_ON;
}

/* ---- a link ------------------------------------------------------------------------------ */
@implementation NearLink
- (void)start
{
    NSStream *both[2] = { self.channel.inputStream, self.channel.outputStream };
    self.out = [NSMutableData data];
    [s_links addObject:self];
    for (int i = 0; i < 2; i++) {
        both[i].delegate = self;
        [both[i] scheduleInRunLoop:NSRunLoop.currentRunLoop forMode:NSRunLoopCommonModes];
        [both[i] open];
    }
}

- (void)end
{
    NSStream *both[2] = { self.channel.inputStream, self.channel.outputStream };
    if (!self.number)
        return;
    near_unlinked(self.number);
    self.number = 0;
    for (int i = 0; i < 2; i++) {
        both[i].delegate = nil;
        [both[i] close];
        [both[i] removeFromRunLoop:NSRunLoop.currentRunLoop forMode:NSRunLoopCommonModes];
    }
    if (self.host)
        [s_central cancelPeripheralConnection:self.host];
    self.channel = nil;
    [s_links removeObject:self];
}

- (void)write
{
    NSOutputStream *to = self.channel.outputStream;
    while (self.number && !self.ends) {
        uint8_t b[NEAR_FRAME];
        NSInteger n;
        if (!self.out.length) {
            int got = near_next(self.number, b, 0);
            if (got < 0) {              /* (what was written last is still on its way) */
                self.ends = YES;
                later(0.3, ^{ [self end]; });
            }
            if (got <= 0)
                return;
            [self.out appendBytes:b length:(NSUInteger)got];
        }
        if (!to.hasSpaceAvailable)      /* (it says when there is) */
            return;
        n = [to write:self.out.bytes maxLength:self.out.length];
        if (n <= 0) {
            if (n < 0)
                [self end];
            return;
        }
        [self.out replaceBytesInRange:NSMakeRange(0, (NSUInteger)n) withBytes:NULL length:0];
    }
}

- (void)stream:(NSStream *)stream handleEvent:(NSStreamEvent)event
{
    uint8_t b[2048];
    NSInputStream *from = self.channel.inputStream;
    if (event & (NSStreamEventEndEncountered | NSStreamEventErrorOccurred)) {
        [self end];
        return;
    }
    if (event & NSStreamEventHasBytesAvailable)
        while (self.number && from.hasBytesAvailable) {
            NSInteger n = [from read:b maxLength:sizeof b];
            if (n <= 0)
                break;
            if (!near_came(self.number, b, (int)n)) {
                [self end];
                return;
            }
        }
    if (event & (NSStreamEventHasSpaceAvailable | NSStreamEventOpenCompleted))
        [self write];
}
@end

static void link_start(CBL2CAPChannel *channel, CBPeripheral *host)
{
    NearLink *l = [NearLink new];
    l.channel = channel;
    l.host = host;
    l.number = near_linked();
    if (l.number) {
        [l start];
    } else {
        [channel.inputStream close];
        [channel.outputStream close];
        if (host)
            [s_central cancelPeripheralConnection:host];
    }
}

/* ---- the thread's part: what is wanted, as far as it can be had now ---------------------------- */
static void look_again(void)
{
    if (s_wants != 2 || s_central.state != CBManagerStatePoweredOn)
        return;
    /* (each host is told once in a search: one that got lost is found by a new one) */
    [s_central stopScan];
    [s_central scanForPeripheralsWithServices:@[ s_service ] options:nil];
}

static void show_or_look(void)
{
    if (s_wants == 1 && !s_peripheral)
        s_peripheral = [[CBPeripheralManager alloc] initWithDelegate:s_radio queue:s_queue];
    if (s_wants == 2 && !s_central)
        s_central = [[CBCentralManager alloc] initWithDelegate:s_radio queue:s_queue];
    if (s_peripheral.state == CBManagerStatePoweredOn) {
        if (s_wants == 1 && s_shown && !s_peripheral.isAdvertising)
            [s_peripheral startAdvertising:@{ CBAdvertisementDataServiceUUIDsKey : @[ s_service ] }];
        else if (s_wants != 1 && s_peripheral.isAdvertising)
            [s_peripheral stopAdvertising];
    }
    if (s_central.state == CBManagerStatePoweredOn) {
        if (s_wants == 2)
            look_again();
        else
            [s_central stopScan];
    }
}

/* a host that is connected to and has no link */
static void host_drop(CBPeripheral *p)
{
    for (NearLink *l in s_links)
        if (l.host == p)
            return;
    if (s_hosts[p.identifier])
        [s_central cancelPeripheralConnection:p];
}

@implementation NearRadio
/* ---- the host ---- */
- (void)peripheralManagerDidUpdateState:(CBPeripheralManager *)m
{
    CBManagerState state = m.state;
    on_loop(^{
        state_take(state);
        if (state == CBManagerStatePoweredOn && !s_psm)
            [m publishL2CAPChannelWithEncryption:NO];
        else if (state != CBManagerStatePoweredOn && state != CBManagerStateUnknown) {
            s_psm = 0;                  /* (all of it is gone with the radio) */
            s_shown = NO;
        }
        show_or_look();
    });
}

- (void)peripheralManager:(CBPeripheralManager *)m didPublishL2CAPChannel:(CBL2CAPPSM)psm error:(NSError *)error
{
    on_loop(^{
        uint8_t b[2] = { (uint8_t)psm, (uint8_t)(psm >> 8) };
        CBMutableCharacteristic *c;
        CBMutableService *s;
        if (error) {
            NSLog(@"near: no channel: %@", error);
            return;
        }
        s_psm = psm;
        c = [[CBMutableCharacteristic alloc] initWithType:s_number properties:CBCharacteristicPropertyRead
                                                    value:[NSData dataWithBytes:b length:2] permissions:CBAttributePermissionsReadable];
        s = [[CBMutableService alloc] initWithType:s_service primary:YES];
        s.characteristics = @[ c ];
        [m removeAllServices];
        [m addService:s];
    });
}

- (void)peripheralManager:(CBPeripheralManager *)m didAddService:(CBService *)service error:(NSError *)error
{
    on_loop(^{
        if (error)
            NSLog(@"near: no service: %@", error);
        s_shown = !error;
        show_or_look();
    });
}

- (void)peripheralManagerDidStartAdvertising:(CBPeripheralManager *)m error:(NSError *)error
{
    if (error)
        NSLog(@"near: not shown: %@", error);
}

- (void)peripheralManager:(CBPeripheralManager *)m didOpenL2CAPChannel:(CBL2CAPChannel *)channel error:(NSError *)error
{
    if (error || !channel)
        return;
    on_loop(^{
        if ([channel.peer isKindOfClass:[CBCentral class]])
            [m setDesiredConnectionLatency:CBPeripheralManagerConnectionLatencyLow forCentral:(CBCentral *)channel.peer];
        link_start(channel, nil);
    });
}

/* ---- who looks for games ---- */
- (void)centralManagerDidUpdateState:(CBCentralManager *)m
{
    CBManagerState state = m.state;
    on_loop(^{
        state_take(state);
        if (state != CBManagerStatePoweredOn)
            [s_hosts removeAllObjects];
        show_or_look();
    });
}

- (void)centralManager:(CBCentralManager *)m didDiscoverPeripheral:(CBPeripheral *)p
     advertisementData:(NSDictionary<NSString *, id> *)data RSSI:(NSNumber *)rssi
{
    on_loop(^{
        if (s_wants != 2 || s_hosts[p.identifier])
            return;
        if (s_hosts.count >= MOST_HOSTS) {
            later(CONNECTS_S, ^{ look_again(); });
            return;
        }
        s_hosts[p.identifier] = p;
        p.delegate = self;
        [m connectPeripheral:p options:nil];
        later(CONNECTS_S, ^{ host_drop(p); });
    });
}

- (void)centralManager:(CBCentralManager *)m didConnectPeripheral:(CBPeripheral *)p
{
    [p discoverServices:@[ s_service ]];
}

- (void)gone:(CBPeripheral *)p
{
    on_loop(^{
        for (NearLink *l in s_links.copy)
            if (l.host == p)
                [l end];
        [s_hosts removeObjectForKey:p.identifier];
        later(AGAIN_S, ^{ look_again(); });
    });
}

- (void)centralManager:(CBCentralManager *)m didFailToConnectPeripheral:(CBPeripheral *)p error:(NSError *)error { [self gone:p]; }
- (void)centralManager:(CBCentralManager *)m didDisconnectPeripheral:(CBPeripheral *)p error:(NSError *)error { [self gone:p]; }

- (void)peripheral:(CBPeripheral *)p didDiscoverServices:(NSError *)error
{
    for (CBService *s in p.services)
        if ([s.UUID isEqual:s_service]) {
            [p discoverCharacteristics:@[ s_number ] forService:s];
            return;
        }
    on_loop(^{ host_drop(p); });
}

- (void)peripheral:(CBPeripheral *)p didModifyServices:(NSArray<CBService *> *)gone { }

- (void)peripheral:(CBPeripheral *)p didDiscoverCharacteristicsForService:(CBService *)s error:(NSError *)error
{
    for (CBCharacteristic *c in s.characteristics)
        if ([c.UUID isEqual:s_number]) {
            [p readValueForCharacteristic:c];
            return;
        }
    on_loop(^{ host_drop(p); });
}

- (void)peripheral:(CBPeripheral *)p didUpdateValueForCharacteristic:(CBCharacteristic *)c error:(NSError *)error
{
    const uint8_t *b = c.value.bytes;
    if (error || c.value.length < 2)
        on_loop(^{ host_drop(p); });
    else
        [p openL2CAPChannel:(CBL2CAPPSM)(b[0] | b[1] << 8)];
}

- (void)peripheral:(CBPeripheral *)p didOpenL2CAPChannel:(CBL2CAPChannel *)channel error:(NSError *)error
{
    on_loop(^{
        if (error || !channel)
            host_drop(p);
        else
            link_start(channel, p);
    });
}

/* ---- the thread ---- */
- (void)run:(dispatch_semaphore_t)ready
{
    @autoreleasepool {
        /* (a loop with nothing to wait for would end) */
        [NSRunLoop.currentRunLoop addPort:[NSMachPort port] forMode:NSRunLoopCommonModes];
        s_loop = (CFRunLoopRef)CFRetain(CFRunLoopGetCurrent());
        dispatch_semaphore_signal(ready);
    }
    for (;;)
        @autoreleasepool {
            [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:NSDate.distantFuture];
        }
}
@end

static void start(void)
{
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        dispatch_semaphore_t ready = dispatch_semaphore_create(0);
        NSThread *t;
        s_radio = [NearRadio new];
        s_queue = dispatch_queue_create("near", DISPATCH_QUEUE_SERIAL);
        s_hosts = [NSMutableDictionary dictionary];
        s_links = [NSMutableArray array];
        s_service = [CBUUID UUIDWithString:SERVICE];
        s_number = [CBUUID UUIDWithString:NUMBER];
        t = [[NSThread alloc] initWithTarget:s_radio selector:@selector(run:) object:ready];
        t.name = @"near";
        t.qualityOfService = NSQualityOfServiceUserInteractive;
        [t start];
        dispatch_semaphore_wait(ready, DISPATCH_TIME_FOREVER);
    });
}

/* ---- near.h ---------------------------------------------------------------------------------- */
int near_sys_state(void) { return s_state; }

static void want(int what)
{
    start();
    on_loop(^{
        s_wants = what;
        show_or_look();
    });
}

void near_sys_open(int hosts) { want(hosts ? 1 : 2); }
void near_sys_close(void) { want(0); }

/* (a host connected to that has no link yet goes by itself, host_drop) */
void near_sys_only(void) { want(0); }

void near_sys_write(int link)
{
    start();
    on_loop(^{
        for (NearLink *l in s_links.copy)
            if (l.number == link)
                [l write];
    });
}
