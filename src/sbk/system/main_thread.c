/* The threads the game starts with: the first one, which only starts the
 * second; that one, which becomes the idle thread; and the game's own, which
 * waits for messages and runs a game frame on every other retrace. */
#include "sbk.h"

#define READ_SIZE 0x2000 /* the cartridge is read in pieces of this size */
#define NTSC 1

enum {
    MESSAGE_RETRACE = 1,
    MESSAGE_RESET = 3,    /* the reset button was pushed */
    MESSAGE_FRAME_0 = 5,  /* the first frame has been drawn */
    MESSAGE_FRAME_1 = 6,  /* the second has */
    MESSAGE_PADS = 9      /* the controllers have been read */
};

/* Every message is a pointer to something that starts with its type. */
typedef struct Message {
    s16 type;
} Message;

typedef struct Client {
    struct Client *next;
    OSMesgQueue *queue;
} Client;

/* The scheduler's record; what is in it is the scheduler's own business. */
typedef struct Scheduler {
    u8 data[0x778];
} Scheduler;

typedef struct Frame {
    /* 0x00 */ u8 task[0x60];
    /* 0x60 */ void *framebuffer;
    /* 0x64 */ s16 message;
    /* 0x66 */ u8 busy; /* handed over and not yet drawn */
    /* 0x67 */ u8 pad67;
    /* 0x68 */ u8 lists[0x185B8];
} Frame; /* 0x18620 */

extern s32 television_kind;           /* the television's kind, left by the boot code */
extern OSThread idle_thread;      /* the first thread */
extern OSThread game_thread;      /* the game's thread */
extern OSMesgQueue cart_manager_queue;   /* the cartridge manager's queue */
extern OSMesg cart_manager_messages[200];
extern OSMesgQueue cart_read_queue;   /* a cartridge read is done */
extern OSMesg cart_read_message[1];
extern OSMesgQueue frame_done_queue;   /* a frame has been drawn */
extern OSMesg frame_done_messages[8];
extern OSMesgQueue retrace_queue;   /* the scheduler's retraces and the reset */
extern OSMesg game_retrace_messages[2];
extern OSMesgQueue pads_queue;   /* the controllers' answers */
extern OSMesg pads_messages[8];
extern Scheduler main_scheduler;
extern Client game_client;        /* the game as a client of the scheduler */
extern u64 idle_thread_stack_end[];         /* the end of the first thread's stack */
extern u64 game_thread_stack_end[];         /* the end of the game thread's stack */
extern u16 retrace_count;           /* the scheduler's retrace counter, 12 bits */
extern u16 game_retrace_count;           /* the same, at the game's last retrace message */
extern u8 laps_choosable;
extern u8 course_boxes_off;
extern u8 course_coins_off;
extern u8 rumble_on;
extern u8 rumble_pads;
extern u8 frames_free;            /* frames that are free to be built */
extern Frame frames[2];

void osInitialize(void);
void osCreatePiManager(OSPri pri, OSMesgQueue *queue, OSMesg *buffer, s32 count);
s32 osPiStartDma(OSIoMesg *request, s32 pri, s32 direction, u32 from, void *to, u32 size, OSMesgQueue *done);
void osViBlack(u8 black);

void ControllersInit(void);
void ControllersReadStart(void);
void ControllersReadTake(void);
void RumbleFind(u16 pad);
void RumbleRun(u16 pad);
void MemoryInit(void);
void DataSlotsClear(void);
void DrawQueueInit(void);
void MatrixHeapInit(void);
void ViewsReset(void);
void SoundInit(void);
void SoundUpdate(void);
void SoundFadeAll(void);
void BootFlowInit(void);
void TaskReset(void);
void TaskRunFrame(void);
void TaskStart(s32 id, void (*step)(void), s32 priority);
void FrameSetUp(void);
void SchedulerStart(Scheduler *scheduler, u8 mode, u8 retraces);
void SchedulerAddClient(Scheduler *scheduler, Client *client, OSMesgQueue *queue);
void MainIdleThread(void *arg);
void MainGameThread(void *arg);

/*
 * @routine 800996A0 MainEntry
 * WHAT IT DOES: The first C code of the game: sets the machine up and starts
 *   the first thread.
 * HOW: The boot code jumps here. Starting the thread never comes back.
 * Entry: what the boot code left in a0, handed on to the threads.
 *   Exit: nothing.
 */
void MainEntry(void *arg) {
    osInitialize();
    osCreateThread(&idle_thread, 1, MainIdleThread, arg, idle_thread_stack_end, 10);
    osStartThread(&idle_thread);
}

/*
 * @routine 800996FC MainIdleThread
 * WHAT IT DOES: The first thread: starts the cartridge manager and the game's
 *   thread, then idles.
 * HOW: Drops itself to the lowest priority and loops for good.
 * Entry: arg, handed on. Exit: never.
 */
void MainIdleThread(void *arg) {
    osCreatePiManager(150, &cart_manager_queue, cart_manager_messages, 200);
    osCreateThread(&game_thread, 2, MainGameThread, arg, game_thread_stack_end, 10);
    osStartThread(&game_thread);
    osSetThreadPri(NULL, 0);
    for (;;) {
    }
}

/*
 * @routine 80099790 MainSetUp
 * WHAT IT DOES: Sets everything up for the game: queues, scheduler, memory,
 *   drawing, controllers, sound; and starts the first task.
 * HOW: The video mode is the one for NTSC or, on any other television, the one
 *   for MPAL.
 * Entry: nothing. Exit: nothing.
 */
void MainSetUp(void) {
    osCreateMesgQueue(&cart_read_queue, cart_read_message, 1);
    osCreateMesgQueue(&retrace_queue, game_retrace_messages, 2);
    osCreateMesgQueue(&pads_queue, pads_messages, 8);
    osCreateMesgQueue(&frame_done_queue, frame_done_messages, 8);
    if (television_kind == NTSC) {
        SchedulerStart(&main_scheduler, 2, 1);
    } else {
        SchedulerStart(&main_scheduler, 30, 1);
    }
    SchedulerAddClient(&main_scheduler, &game_client, &retrace_queue);
    MemoryInit();
    DataSlotsClear();
    DrawQueueInit();
    MatrixHeapInit();
    TaskReset();
    FrameSetUp();
    ControllersInit();
    ViewsReset();
    SoundInit();
    TaskStart(0, BootFlowInit, 100);
    laps_choosable = 0;
    course_boxes_off = 0;
    course_coins_off = 0;
    rumble_on = 0;
    rumble_pads = 0;
}

/*
 * @routine 800998E4 MainGameThread
 * WHAT IT DOES: The game's thread: a game frame on every other retrace, until
 *   the reset button is pushed.
 * HOW: Looks through its three queues in turn without sleeping. Every retrace
 *   that is not skipped runs the tasks, the sound, the four Rumble Paks and
 *   asks for the next reading of the controllers. A frame that has been drawn
 *   is free again. After the reset button the sound fades out, the screen goes
 *   black and the Rumble Paks are stopped, three times over at once and then
 *   once each retrace, until the machine resets.
 * Entry: arg, not used. Exit: never.
 */
void MainGameThread(void *arg) {
    Message *message = NULL;
    s32 skip = 0;
    s32 unused;
    s32 stop = 0;

    MainSetUp();
    while (stop == 0) {
        while (1) {
            if (osRecvMesg(&frame_done_queue, (OSMesg *)&message, OS_MESG_NOBLOCK) == 0) {
                break;
            }
            if (osRecvMesg(&pads_queue, (OSMesg *)&message, OS_MESG_NOBLOCK) == 0) {
                break;
            }
            if (osRecvMesg(&retrace_queue, (OSMesg *)&message, OS_MESG_NOBLOCK) == 0) {
                break;
            }
        }
        switch (message->type) {
        case MESSAGE_RETRACE:
            game_retrace_count = retrace_count;
            if (skip == 0) {
                skip = 1;
                TaskRunFrame();
                SoundUpdate();
                RumbleRun(0);
                RumbleRun(1);
                RumbleRun(2);
                RumbleRun(3);
                ControllersReadStart();
            } else {
                skip = 0;
            }
            break;
        case MESSAGE_FRAME_0:
            frames_free++;
            frames[0].busy &= ~1;
            break;
        case MESSAGE_FRAME_1:
            frames_free++;
            frames[1].busy &= ~1;
            break;
        case MESSAGE_RESET:
            stop = 1;
            break;
        case MESSAGE_PADS:
            ControllersReadTake();
            break;
        default:
            break;
        }
    }
    SoundFadeAll();
    osViBlack(1);
    RumbleFind(0);
    RumbleFind(1);
    RumbleFind(2);
    RumbleFind(3);
    RumbleRun(0);
    RumbleRun(1);
    RumbleRun(2);
    RumbleRun(3);
    RumbleFind(0);
    RumbleFind(1);
    RumbleFind(2);
    RumbleFind(3);
    RumbleRun(0);
    RumbleRun(1);
    RumbleRun(2);
    RumbleRun(3);
    RumbleFind(0);
    RumbleFind(1);
    RumbleFind(2);
    RumbleFind(3);
    RumbleRun(0);
    RumbleRun(1);
    RumbleRun(2);
    RumbleRun(3);
    for (;;) {
        while (1) {
            if (osRecvMesg(&frame_done_queue, (OSMesg *)&message, OS_MESG_NOBLOCK) == 0) {
                break;
            }
            if (osRecvMesg(&pads_queue, (OSMesg *)&message, OS_MESG_NOBLOCK) == 0) {
                break;
            }
            if (osRecvMesg(&retrace_queue, (OSMesg *)&message, OS_MESG_NOBLOCK) == 0) {
                break;
            }
        }
        switch (message->type) {
        case MESSAGE_RETRACE:
            RumbleFind(0);
            RumbleFind(1);
            RumbleFind(2);
            RumbleFind(3);
            RumbleRun(0);
            RumbleRun(1);
            RumbleRun(2);
            RumbleRun(3);
            break;
        }
    }
}

/*
 * @routine 80099C44 CartRead
 * WHAT IT DOES: Reads from the cartridge into memory and waits for it.
 * HOW: In pieces of 0x2000 bytes, sleeping while each is under way.
 * Entry: from, the place in the cartridge; to, where it goes; size in bytes.
 *   Exit: nothing.
 */
void CartRead(s32 from, void *to, s32 size) {
    OSIoMesg request;
    OSMesg message;
    s32 piece;

    while (size != 0) {
        if (size > READ_SIZE) {
            piece = READ_SIZE;
        } else {
            piece = size;
        }
        osInvalDCache(to, piece);
        osPiStartDma(&request, OS_MESG_PRI_NORMAL, OS_READ, from, to, piece, &cart_read_queue);
        osRecvMesg(&cart_read_queue, &message, OS_MESG_BLOCK);
        size -= piece;
        from += piece;
        to = (u8 *)to + piece;
    }
}
