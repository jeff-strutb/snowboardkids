/* The scheduler: two threads that share the signal processor between the
 * picture and the sound, tell their clients of every retrace, and show a frame
 * when it is due. The sound goes first: a picture that is under way is stopped
 * for it and taken up again after. */
#include "sbk.h"

#define COUNTER_MASK 0xFFF
#define RESET_FRAMES 22   /* the picture may go on for this long after the reset button */
#define SHOW_FRAME 0x40   /* a task's flag: its framebuffer is shown when it is done */
#define INTERRUPTS_OFF 1

/* What the first thread is told by. */
enum {
    EVENT_PICTURE_READY = 1,
    EVENT_RETRACE = 0x29A,
    EVENT_PROCESSOR_DONE,
    EVENT_RASTERISER_DONE,
    EVENT_RESET
};

/* What runs on the signal processor, as bits. */
enum {
    RUNS_PICTURE = 1,
    RUNS_SOUND = 2
};

/* What became of the picture the sound wanted stopped. */
enum {
    PICTURE_NOT_STOPPED,
    PICTURE_STOPPED,
    PICTURE_WAS_DONE
};

typedef struct Client {
    struct Client *next;
    OSMesgQueue *queue;
} Client;

typedef struct ScheduledTask {
    /* 0x00 */ struct ScheduledTask *next;
    /* 0x04 */ s32 state;
    /* 0x08 */ u32 flags;
    /* 0x0C */ void *framebuffer;
    /* 0x10 */ OSTask list;
    /* 0x50 */ OSMesgQueue *queue; /* told when it is done */
    /* 0x54 */ OSMesg message;
    /* 0x58 */ s16 due;            /* not to be shown before this retrace */
} ScheduledTask; /* 0x60 */

typedef struct Scheduler {
    /* 0x000 */ s16 retrace_message; /* 1: the clients are sent its address */
    /* 0x002 */ s16 reset_message;   /* 3 */
    /* 0x004 */ OSMesgQueue sound_queue;
    /* 0x01C */ OSMesg sound_messages[16];
    /* 0x05C */ OSMesgQueue picture_queue;
    /* 0x074 */ OSMesg picture_messages[16];
    /* 0x0B4 */ OSMesgQueue event_queue;
    /* 0x0CC */ OSMesg event_messages[32];
    /* 0x14C */ OSMesgQueue processor_queue; /* the picture's task has run */
    /* 0x164 */ OSMesg processor_messages[16];
    /* 0x1A4 */ OSMesgQueue rasteriser_queue; /* and its last pixel is drawn */
    /* 0x1BC */ OSMesg rasteriser_messages[16];
    /* 0x1FC */ OSMesgQueue wait_queue; /* where the second thread waits for a retrace */
    /* 0x214 */ OSMesg wait_messages[16];
    /* 0x258 */ OSThread event_thread;
    /* 0x408 */ OSThread picture_thread;
    /* 0x5B8 */ OSThread unused_thread;
    /* 0x768 */ Client *clients;
    /* 0x76C */ ScheduledTask *picture; /* the one under way */
    /* 0x770 */ ScheduledTask *sound;
    /* 0x774 */ u32 black; /* until the first frame is shown */
} Scheduler; /* 0x778 */

extern u16 retrace_count;          /* retraces, 12 bits */
extern s32 picture_stop_result;          /* what became of the picture */
extern u32 picture_stop_asked;          /* 1: the picture has been told to stop */
extern s32 frames_since_reset;          /* frames since the reset button */
extern s32 rsp_running;          /* what runs */
extern u8 sound_task_taken;           /* 1: a sound task has been taken and is not done */
extern OSViMode video_modes[];
extern u64 scheduler_event_stack[0x400];   /* the first thread's stack */
extern u64 scheduler_picture_stack[0x400];   /* the second's */

void osCreateViManager(OSPri pri);
void osViSetMode(OSViMode *mode);
void osViBlack(u8 black);
void osViSetEvent(OSMesgQueue *queue, OSMesg message, u32 retraces);
void osViSwapBuffer(void *framebuffer);
void *osViGetCurrentFramebuffer(void);
void *osViGetNextFramebuffer(void);
void osWritebackDCacheAll(void);
void osSpTaskLoad(OSTask *task);
void osSpTaskStartGo(OSTask *task);
void osSpTaskYield(void);
s32 osSpTaskYielded(OSTask *task);
OSIntMask osSetIntMask(OSIntMask mask);

void SchedulerEventThread(Scheduler *scheduler);
void SchedulerTakeSound(Scheduler *scheduler);
void SchedulerRunSound(Scheduler *scheduler);
void SchedulerSoundDone(Scheduler *scheduler);
void SchedulerPictureThread(Scheduler *scheduler);
void SchedulerAddClient(Scheduler *scheduler, Client *client, OSMesgQueue *queue);
void SchedulerTellClients(Scheduler *scheduler, OSMesg message);
void SchedulerWaitForBuffer(Scheduler *scheduler, ScheduledTask *task);
void SchedulerWaitRetrace(Scheduler *scheduler);

/*
 * @routine 8009C270 SchedulerStart
 * WHAT IT DOES: Sets the scheduler up and starts its two threads.
 * HOW: Makes the queues, sets the video mode with the screen black, and has the
 *   machine's interrupts sent as messages: the retrace, the end of a task, the
 *   reset button, and to a queue of its own the end of the drawing.
 * Entry: the scheduler; which of the video modes; how many retraces make one
 *   message. Exit: nothing.
 */
void SchedulerStart(Scheduler *scheduler, u8 mode, u8 retraces) {
    scheduler->picture = NULL;
    scheduler->sound = NULL;
    scheduler->clients = NULL;
    scheduler->black = 1;
    scheduler->retrace_message = 1;
    scheduler->reset_message = 3;
    picture_stop_result = PICTURE_NOT_STOPPED;
    picture_stop_asked = 0;
    rsp_running = 0;
    sound_task_taken = 0;
    osCreateMesgQueue(&scheduler->event_queue, scheduler->event_messages, 32);
    osCreateMesgQueue(&scheduler->rasteriser_queue, scheduler->rasteriser_messages, 16);
    osCreateMesgQueue(&scheduler->picture_queue, scheduler->picture_messages, 16);
    osCreateMesgQueue(&scheduler->sound_queue, scheduler->sound_messages, 16);
    osCreateMesgQueue(&scheduler->wait_queue, scheduler->wait_messages, 16);
    osCreateMesgQueue(&scheduler->processor_queue, scheduler->processor_messages, 16);
    osCreateViManager(254);
    osViSetMode(&video_modes[mode]);
    osViBlack(1);
    osViSetEvent(&scheduler->event_queue, (OSMesg)EVENT_RETRACE, retraces);
    osSetEventMesg(4, &scheduler->event_queue, (OSMesg)EVENT_PROCESSOR_DONE);
    osSetEventMesg(14, &scheduler->event_queue, (OSMesg)EVENT_RESET);
    osSetEventMesg(9, &scheduler->rasteriser_queue, (OSMesg)EVENT_RASTERISER_DONE);
    osCreateThread(&scheduler->event_thread, 6, (void (*)(void *))SchedulerEventThread, scheduler, &scheduler_event_stack[0x400], 120);
    osStartThread(&scheduler->event_thread);
    osCreateThread(&scheduler->picture_thread, 5, (void (*)(void *))SchedulerPictureThread, scheduler, &scheduler_picture_stack[0x400], 100);
    osStartThread(&scheduler->picture_thread);
}

/*
 * @routine 8009C434 SchedulerSoundQueue
 * WHAT IT DOES: Where sound tasks are sent.
 * HOW: The address of the queue.
 * Entry: the scheduler. Exit: the queue.
 */
OSMesgQueue *SchedulerSoundQueue(Scheduler *scheduler) {
    return &scheduler->sound_queue;
}

/*
 * @routine 8009C43C SchedulerPictureQueue
 * WHAT IT DOES: Where picture tasks are sent.
 * HOW: The address of the queue.
 * Entry: the scheduler. Exit: the queue.
 */
OSMesgQueue *SchedulerPictureQueue(Scheduler *scheduler) {
    return &scheduler->picture_queue;
}

/*
 * @routine 8009C444 SchedulerEventThread
 * WHAT IT DOES: The first thread: decides what runs on the signal processor.
 * HOW: On a retrace it starts a waiting sound task and tells the clients, or
 *   leaves that until the sound is done. At a task's end it knows by the bits
 *   which one ended; the picture's end is passed on to the second thread. A
 *   picture that comes while a sound task is there waits for it. After the
 *   reset button all goes on for 22 frames, then the screen goes black.
 * Entry: the scheduler. Exit: never.
 */
void SchedulerEventThread(Scheduler *scheduler) {
    s32 resetting = 0;
    s32 picture_waits = 0;
    s32 clients_wait = 0;
    OSMesg event = NULL;

    frames_since_reset = 0;
    for (;;) {
        osRecvMesg(&scheduler->event_queue, &event, OS_MESG_BLOCK);
        switch ((s32)event) {
        case EVENT_RETRACE:
            retrace_count++;
            retrace_count &= COUNTER_MASK;
            if (resetting == 0 || frames_since_reset < RESET_FRAMES) {
                SchedulerTakeSound(scheduler);
                if (sound_task_taken != 0) {
                    clients_wait = 1;
                } else {
                    clients_wait = 0;
                    SchedulerTellClients(scheduler, &scheduler->retrace_message);
                }
            } else {
                osViBlack(1);
            }
            if (resetting != 0 && frames_since_reset < RESET_FRAMES) {
                frames_since_reset++;
            }
            break;
        case EVENT_PROCESSOR_DONE:
            if (rsp_running & RUNS_SOUND) {
                rsp_running &= ~RUNS_SOUND;
                SchedulerSoundDone(scheduler);
                if (clients_wait != 0) {
                    clients_wait = 0;
                    SchedulerTellClients(scheduler, &scheduler->retrace_message);
                }
                if (picture_waits != 0) {
                    picture_waits = 0;
                    osWritebackDCacheAll();
                    rsp_running |= RUNS_PICTURE;
                    osSpTaskLoad(&scheduler->picture->list);
                    osSpTaskStartGo(&scheduler->picture->list);
                }
            } else if (rsp_running & RUNS_PICTURE) {
                if (picture_stop_asked != 0) {
                    SchedulerRunSound(scheduler);
                } else {
                    rsp_running &= ~RUNS_PICTURE;
                    osSendMesg(&scheduler->processor_queue, &scheduler->retrace_message, OS_MESG_BLOCK);
                }
            }
            break;
        case EVENT_PICTURE_READY:
            if (sound_task_taken == 0) {
                osWritebackDCacheAll();
                rsp_running |= RUNS_PICTURE;
                osSpTaskLoad(&scheduler->picture->list);
                osSpTaskStartGo(&scheduler->picture->list);
            } else {
                picture_waits = 1;
            }
            break;
        case EVENT_RESET:
            resetting = 1;
            SchedulerTellClients(scheduler, &scheduler->reset_message);
            break;
        }
    }
}

/*
 * @routine 8009C6DC SchedulerTakeSound
 * WHAT IT DOES: Takes the next sound task, if there is one, and gets it going.
 * HOW: A picture that runs is told to stop first; its end then starts the
 *   sound. Nothing happens while an earlier sound task is not done.
 * Entry: the scheduler. Exit: nothing; sound_task_taken is 1 when one was taken.
 */
void SchedulerTakeSound(Scheduler *scheduler) {
    if (sound_task_taken == 0) {
        if (osRecvMesg(&scheduler->sound_queue, (OSMesg *)&scheduler->sound, OS_MESG_NOBLOCK) != -1) {
            osWritebackDCacheAll();
            sound_task_taken = 1;
            picture_stop_result = PICTURE_NOT_STOPPED;
            picture_stop_asked = 0;
            if (rsp_running & RUNS_PICTURE) {
                picture_stop_asked = 1;
                osSpTaskYield();
            } else {
                SchedulerRunSound(scheduler);
            }
        }
    }
}

/*
 * @routine 8009C77C SchedulerRunSound
 * WHAT IT DOES: Starts the sound task.
 * HOW: When the picture had been told to stop, notes whether it did or came to
 *   its end before.
 * Entry: the scheduler. Exit: nothing; picture_stop_result.
 */
void SchedulerRunSound(Scheduler *scheduler) {
    if (picture_stop_asked != 0) {
        picture_stop_asked = 0;
        if (osSpTaskYielded(&scheduler->picture->list) != 0) {
            picture_stop_result = PICTURE_STOPPED;
        } else {
            picture_stop_result = PICTURE_WAS_DONE;
        }
    }
    rsp_running |= RUNS_SOUND;
    osWritebackDCacheAll();
    osSpTaskLoad(&scheduler->sound->list);
    osSpTaskStartGo(&scheduler->sound->list);
}

/*
 * @routine 8009C81C SchedulerSoundDone
 * WHAT IT DOES: The sound task is done: takes the picture up again and tells
 *   the sound's thread.
 * HOW: A picture that ended before it could be stopped is only now passed on
 *   as done. The message for that is the address of a local, but nobody reads
 *   it.
 * Entry: the scheduler. Exit: nothing.
 */
void SchedulerSoundDone(Scheduler *scheduler) {
    OSMesg message = NULL;

    osWritebackDCacheAll();
    if (picture_stop_result == PICTURE_STOPPED) {
        osSpTaskLoad(&scheduler->picture->list);
        osSpTaskStartGo(&scheduler->picture->list);
    } else if (picture_stop_result == PICTURE_WAS_DONE) {
        rsp_running &= ~RUNS_PICTURE;
        osSendMesg(&scheduler->processor_queue, &message, OS_MESG_BLOCK);
    }
    osSendMesg(scheduler->sound->queue, scheduler->sound->message, OS_MESG_BLOCK);
    sound_task_taken = 0;
}

/*
 * @routine 8009C8DC SchedulerPictureThread
 * WHAT IT DOES: The second thread: sees each picture through, one at a time,
 *   and shows it when it is due.
 * HOW: Waits until the picture's framebuffer is not on the screen, has the
 *   first thread start it, waits for the processor and the rasteriser, tells
 *   whoever sent it, waits for its retrace and swaps. A retrace counts as past
 *   when it lies up to 0x800 back in the 12-bit counter. The task is left alone
 *   after its sender is told, so what is needed is read before.
 * Entry: the scheduler. Exit: never.
 */
void SchedulerPictureThread(Scheduler *scheduler) {
    OSMesg message = NULL;
    void *framebuffer;
    s32 due;

    for (;;) {
        osRecvMesg(&scheduler->picture_queue, (OSMesg *)&scheduler->picture, OS_MESG_BLOCK);
        SchedulerWaitForBuffer(scheduler, scheduler->picture);
        osSendMesg(&scheduler->event_queue, (OSMesg)EVENT_PICTURE_READY, OS_MESG_BLOCK);
        osRecvMesg(&scheduler->processor_queue, &message, OS_MESG_BLOCK);
        osRecvMesg(&scheduler->rasteriser_queue, &message, OS_MESG_BLOCK);
        if (scheduler->picture->flags & SHOW_FRAME) {
            framebuffer = scheduler->picture->framebuffer;
            due = scheduler->picture->due;
            osSendMesg(scheduler->picture->queue, scheduler->picture->message, OS_MESG_BLOCK);
            while (((retrace_count - due) & COUNTER_MASK) > 0x800) {
                SchedulerWaitRetrace(scheduler);
            }
            if (scheduler->black != 0) {
                osViBlack(0);
                scheduler->black = 0;
            }
            osViSwapBuffer(framebuffer);
        }
    }
}

/*
 * @routine 8009CA60 SchedulerAddClient
 * WHAT IT DOES: Adds a client, to be told of every retrace and of the reset
 *   button.
 * HOW: Goes first on the list, with interrupts off.
 * Entry: the scheduler, the client's record, its queue. Exit: nothing.
 */
void SchedulerAddClient(Scheduler *scheduler, Client *client, OSMesgQueue *queue) {
    OSIntMask mask;

    mask = osSetIntMask(INTERRUPTS_OFF);
    client->queue = queue;
    client->next = scheduler->clients;
    scheduler->clients = client;
    osSetIntMask(mask);
}

/*
 * @routine 8009CAB4 SchedulerRemoveClient
 * WHAT IT DOES: Takes a client off the list.
 * HOW: With interrupts off. A client that is not on it changes nothing.
 * Entry: the scheduler, the client's record. Exit: nothing.
 */
void SchedulerRemoveClient(Scheduler *scheduler, Client *client) {
    Client *at = scheduler->clients;
    Client *before = NULL;
    OSIntMask mask;

    mask = osSetIntMask(INTERRUPTS_OFF);
    while (at != NULL) {
        if (at == client) {
            if (before != NULL) {
                before->next = client->next;
            } else {
                scheduler->clients = client->next;
            }
            break;
        }
        before = at;
        at = at->next;
    }
    osSetIntMask(mask);
}

/*
 * @routine 8009CB44 SchedulerTellClients
 * WHAT IT DOES: Tells every client something.
 * HOW: A client whose queue is full misses it.
 * Entry: the scheduler, the message. Exit: nothing.
 */
void SchedulerTellClients(Scheduler *scheduler, OSMesg message) {
    Client *client;

    for (client = scheduler->clients; client != NULL; client = client->next) {
        osSendMesg(client->queue, message, OS_MESG_NOBLOCK);
    }
}

/*
 * @routine 8009CB98 SchedulerWaitForBuffer
 * WHAT IT DOES: Waits until a picture's framebuffer is off the screen.
 * HOW: Looks again after every retrace, as a client for as long as each wait
 *   lasts.
 * Entry: the scheduler, the picture's task. Exit: nothing.
 */
void SchedulerWaitForBuffer(Scheduler *scheduler, ScheduledTask *task) {
    OSMesg message = NULL;
    Client client;
    void *framebuffer = task->framebuffer;

    while (osViGetCurrentFramebuffer() == framebuffer || osViGetNextFramebuffer() == framebuffer) {
        SchedulerAddClient(scheduler, &client, &scheduler->wait_queue);
        osRecvMesg(&scheduler->wait_queue, &message, OS_MESG_BLOCK);
        SchedulerRemoveClient(scheduler, &client);
    }
}

/*
 * @routine 8009CC50 SchedulerWaitRetrace
 * WHAT IT DOES: Waits for the next retrace.
 * HOW: As a client for this once.
 * Entry: the scheduler. Exit: nothing.
 */
void SchedulerWaitRetrace(Scheduler *scheduler) {
    OSMesg message = NULL;
    Client client;

    SchedulerAddClient(scheduler, &client, &scheduler->wait_queue);
    osRecvMesg(&scheduler->wait_queue, &message, OS_MESG_BLOCK);
    SchedulerRemoveClient(scheduler, &client);
}
