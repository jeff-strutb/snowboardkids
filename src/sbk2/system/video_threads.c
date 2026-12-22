/* The scheduler: who may use the signal processor and when a picture is shown.
 * One thread hears the machine's retraces and tells its clients, one runs the
 * tasks, one brings it the sound's tasks and one takes the pictures through:
 * drawn, waited for, and shown when they are due. A picture that is being drawn
 * is stopped for a sound task and taken up again after it. */
#include "sbk2.h"

#define COUNTER_MASK 0xFFF       /* the retraces are counted in 12 bits */
#define HALF_COUNTER 0x800
#define INTERRUPTS_OFF 1
#define THREAD_STACK 0x30        /* 0x180 bytes */
#define VIDEO_FEATURES 0x6A      /* gamma off, dithering off, the divots filled in */
#define FIELDS_BLACK 30          /* the screen stays black for so many at the start */
#define LAST_FIELDS_FOR_SOUND 5  /* after the reset button: no sound task any more */

/* What the threads tell each other. */
enum {
    MESSAGE_RETRACE = 5, MESSAGE_PROCESSOR_DONE = 6, MESSAGE_PICTURE = 7,
    MESSAGE_RASTERISER_DONE = 8, MESSAGE_RESET = 10, MESSAGE_SOUND = 11
};

/* The machine's events, as osSetEventMesg takes them. */
enum { EVENT_PROCESSOR = 4, EVENT_RASTERISER = 9, EVENT_RESET_BUTTON = 14 };

/* What the signal processor does and what is to come. */
enum {
    PICTURE_RUNS = 0x01, SOUND_RUNS = 0x02, PICTURE_WAITS = 0x04, SOUND_WAITS = 0x08,
    PICTURE_STOPPED = 0x10, PICTURE_DONE = 0x20
};

enum { SHOW_FRAME = 1 };

typedef struct ScheduledTask {
    /* 0x00 */ OSTask list;
    /* 0x40 */ OSMesgQueue *queue;  /* told when it is done */
    /* 0x44 */ OSMesg message;
    /* 0x48 */ void *framebuffer;
    /* 0x4C */ s16 due;             /* not to be shown before this retrace */
    /* 0x4E */ u16 flags;           /* SHOW_FRAME: the last task of a picture */
} ScheduledTask; /* 0x50 */

/* A message to the thread that runs the tasks. */
typedef struct Event {
    /* 0x00 */ u32 type;
    /* 0x04 */ ScheduledTask *picture;
    /* 0x08 */ ScheduledTask *sound;
} Event; /* 0xC */

/* What a client gets, in the message itself. */
typedef union RetraceMessage {
    struct {
        u16 type;
        u16 count;
    } part;
    OSMesg word;
} RetraceMessage; /* 4 */

typedef struct Client {
    /* 0x00 */ struct Client *prev;
    /* 0x04 */ struct Client *next;
    /* 0x08 */ OSMesgQueue *queue;
    /* 0x0C */ s16 wait;            /* retraces until it is told again */
    /* 0x0E */ s16 period;          /* retraces it is not told of in between */
} Client; /* 0x10 */

extern OSViMode video_modes[];       /* the video modes */
extern Event event_retrace;            /* MESSAGE_RETRACE */
extern Event event_processor_done;            /* MESSAGE_PROCESSOR_DONE */
extern Event event_rasteriser_done;            /* MESSAGE_RASTERISER_DONE */
extern Event event_reset;            /* MESSAGE_RESET */
extern s32 reset_pressed;              /* 1: the reset button was pressed */
extern s32 reset_retraces_left;              /* retraces left after it */
extern OSThread event_thread;         /* hears the events */
extern u64 event_stack[THREAD_STACK];
extern OSThread task_thread;         /* runs the tasks */
extern u64 task_stack[THREAD_STACK];
extern OSThread picture_thread;         /* takes the pictures through */
extern u64 picture_stack[THREAD_STACK];
extern OSThread sound_task_thread;         /* brings the sound's tasks */
extern u64 sound_task_stack[THREAD_STACK];
extern OSMesgQueue event_queue;      /* events */
extern OSMesg event_messages[4];
extern OSMesgQueue task_queue;      /* tasks to run, and that one has run */
extern OSMesg task_messages[8];
extern OSMesgQueue sound_task_queue;      /* the sound's tasks */
extern OSMesg sound_task_messages[8];
extern OSMesgQueue picture_queue;      /* pictures */
extern OSMesg picture_messages[32];
extern OSMesgQueue rasteriser_queue;      /* the rasteriser is done */
extern OSMesg rasteriser_messages[4];
extern OSMesgQueue picture_done_queue;      /* the picture's task has run */
extern OSMesg picture_done_messages[4];
extern OSMesgQueue sound_done_queue;      /* the sound's task has run */
extern OSMesg sound_done_messages[4];
extern OSMesgQueue swap_queue;      /* retraces, for the thread that shows the pictures */
extern OSMesg swap_messages[1];
extern Client *retrace_clients;          /* the clients */
extern s16 retrace_count;              /* retraces, in 12 bits */
extern s16 black_retraces;              /* retraces the screen still stays black */

u32 osSetIntMask(u32 mask);
void osWritebackDCacheAll(void);
void osCreateMesgQueue(OSMesgQueue *queue, OSMesg *messages, s32 count);
void osCreateThread(OSThread *thread, s32 id, void (*entry)(void *), void *arg, void *stack, s32 priority);
s32 osRecvMesg(OSMesgQueue *queue, OSMesg *message, s32 wait);
s32 osSendMesg();
void osSetEventMesg(OSEvent event, OSMesgQueue *queue, OSMesg message);
void osStartThread(OSThread *thread);
void osSpTaskLoad(OSTask *task);
void osSpTaskStartGo(OSTask *task);
void osSpTaskYield(void);
s32 osSpTaskYielded(OSTask *task);
void *osViGetCurrentFramebuffer(void);
void *osViGetNextFramebuffer(void);
void osViSetEvent(OSMesgQueue *queue, OSMesg message, u32 retraces);
void osViSetMode(OSViMode *mode);
void osViSwapBuffer(void *framebuffer);
void osViBlack(u8 black);
void osCreateViManager(s32 priority);
void osViSetSpecialFeatures(u32 features);

void SchedulerEventThread(void *arg);
void SchedulerTaskThread(void *arg);
void SchedulerSoundThread(void *arg);
void SchedulerPictureThread(void *arg);

/* Starts a task once everything the caches hold for it is in memory. */
#define RUN_TASK(task)                    \
    {                                     \
        mask = osSetIntMask(INTERRUPTS_OFF); \
        osWritebackDCacheAll();                  \
        osSetIntMask(mask);              \
        osSpTaskLoad(&(task)->list);     \
        osSpTaskStartGo(&(task)->list);     \
    }

/*
 * @routine 800701B0 SchedulerStart
 * WHAT IT DOES: Sets the scheduler up and starts its four threads.
 * HOW: Sets the video mode with the screen black, makes the queues, and has
 *   the machine's interrupts sent as messages: the retrace and the reset
 *   button to one thread, the end of a task to another, and to a queue of its
 *   own the end of the drawing.
 * Entry: which of the video modes. Exit: nothing.
 */
void SchedulerStart(u8 mode) {
    osCreateViManager(254);
    osViSetMode(&video_modes[mode]);
    osViBlack(1);
    osViSetSpecialFeatures(VIDEO_FEATURES);
    retrace_count = 0;
    black_retraces = FIELDS_BLACK;
    retrace_clients = NULL;
    osCreateMesgQueue(&event_queue, event_messages, 4);
    osViSetEvent(&event_queue, &event_retrace, 1);
    osSetEventMesg(EVENT_RESET_BUTTON, &event_queue, &event_reset);
    osCreateThread(&event_thread, 4, SchedulerEventThread, NULL, &event_stack[THREAD_STACK], 9);
    osCreateMesgQueue(&task_queue, task_messages, 8);
    osSetEventMesg(EVENT_PROCESSOR, &task_queue, &event_processor_done);
    osCreateThread(&task_thread, 10, SchedulerTaskThread, NULL, &task_stack[THREAD_STACK], 8);
    osCreateMesgQueue(&picture_done_queue, picture_done_messages, 4);
    osCreateMesgQueue(&picture_queue, picture_messages, 32);
    osCreateMesgQueue(&rasteriser_queue, rasteriser_messages, 4);
    osSetEventMesg(EVENT_RASTERISER, &rasteriser_queue, &event_rasteriser_done);
    osCreateMesgQueue(&swap_queue, swap_messages, 1);
    osCreateThread(&picture_thread, 5, SchedulerPictureThread, NULL, &picture_stack[THREAD_STACK], 4);
    osCreateMesgQueue(&sound_done_queue, sound_done_messages, 4);
    osCreateMesgQueue(&sound_task_queue, sound_task_messages, 8);
    osCreateThread(&sound_task_thread, 9, SchedulerSoundThread, NULL, &sound_task_stack[THREAD_STACK], 7);
    osStartThread(&event_thread);
    osStartThread(&task_thread);
    osStartThread(&sound_task_thread);
    osStartThread(&picture_thread);
}

/*
 * @routine 80070448 SchedulerEventThread
 * WHAT IT DOES: The first thread: counts the retraces and tells the clients.
 * HOW: A client is told once in its period, by a message that is itself the
 *   news and the count; one whose queue is full misses it. The reset button
 *   is passed on to all of them and makes the screen black; from then on the
 *   retraces that are left are counted down. The loop never ends: the words
 *   after it, a stack frame's end that nothing reaches, are the compiler's.
 * Entry: arg, not used. Exit: never.
 */
void SchedulerEventThread(void *arg) {
    Event *event;
    Client *client;
    RetraceMessage message;

    while (1) {
        osRecvMesg(&event_queue, (OSMesg *)&event, OS_MESG_BLOCK);
        switch (event->type) {
        case MESSAGE_RESET:
            message.part.type = event->type;
            message.part.count = retrace_count;
            for (client = retrace_clients; client != NULL; client = client->next) {
                osSendMesg(client->queue, message.word, OS_MESG_NOBLOCK);
            }
            osViBlack(1);
            reset_pressed = 1;
            break;
        case MESSAGE_RETRACE:
            retrace_count = (retrace_count + 1) & COUNTER_MASK;
            if (reset_pressed != 0) {
                if (reset_retraces_left != 0) {
                    reset_retraces_left--;
                }
            }
            message.part.type = MESSAGE_RETRACE;
            message.part.count = retrace_count;
            for (client = retrace_clients; client != NULL; client = client->next) {
                if (client->wait != 0) {
                    client->wait--;
                } else {
                    client->wait = client->period;
                    osSendMesg(client->queue, message.word, OS_MESG_NOBLOCK);
                }
            }
            if (black_retraces != 0) {
                black_retraces--;
            }
            break;
        }
    }
}

/*
 * @routine 800705D0 SchedulerAddClient
 * WHAT IT DOES: Adds a client, to be told of the retraces and of the reset
 *   button.
 * HOW: Goes first on the list, with interrupts off.
 * Entry: the client's record, its queue, how many retraces make one message.
 *   Exit: nothing.
 */
void SchedulerAddClient(Client *client, OSMesgQueue *queue, s32 period) {
    u32 mask;

    mask = osSetIntMask(INTERRUPTS_OFF);
    if (retrace_clients != NULL) {
        retrace_clients->prev = client;
    }
    client->prev = NULL;
    client->next = retrace_clients;
    client->queue = queue;
    client->wait = 0;
    client->period = period - 1;
    retrace_clients = client;
    osSetIntMask(mask);
}

/*
 * @routine 80070650 SchedulerRemoveClient
 * WHAT IT DOES: Takes a client off the list. Nothing is known to reach it.
 * HOW: With interrupts off.
 * Entry: the client's record. Exit: nothing.
 */
void SchedulerRemoveClient(Client *client) {
    u32 mask;

    mask = osSetIntMask(INTERRUPTS_OFF);
    if (client->prev != NULL) {
        client->prev->next = client->next;
    } else {
        retrace_clients = client->next;
    }
    if (client->next != NULL) {
        client->next->prev = client->prev;
    }
    osSetIntMask(mask);
}

/*
 * @routine 800706B8 SchedulerTaskThread
 * WHAT IT DOES: The second thread: decides what runs on the signal processor.
 * HOW: Two kinds of tasks come, pictures and sound, and at the end of each
 *   the processor's own message. A picture waits while a sound task runs. A
 *   sound task has a running picture stopped; whether that stopped or came to
 *   its end before is seen when the message comes, and it is taken up again
 *   after the sound. Once the reset button is pressed no picture starts any
 *   more, and with fewer than five retraces left no sound. The loop never
 *   ends: the words after it, a stack frame's end that nothing reaches, are
 *   the compiler's.
 * Entry: arg, not used. Exit: never.
 */
void SchedulerTaskThread(void *arg) {
    s32 state;
    Event *event;
    ScheduledTask *picture;
    ScheduledTask *sound;
    u32 mask;

    state = 0;
    while (1) {
        osRecvMesg(&task_queue, (OSMesg *)&event, OS_MESG_BLOCK);
        switch (event->type) {
        case MESSAGE_PICTURE:
            if (reset_pressed == 0) {
                picture = event->picture;
                if (state & SOUND_RUNS) {
                    state |= PICTURE_WAITS;
                } else {
                    state |= PICTURE_RUNS;
                    RUN_TASK(picture);
                }
            }
            break;
        case MESSAGE_SOUND:
            if (reset_retraces_left >= LAST_FIELDS_FOR_SOUND) {
                sound = event->sound;
                if (state & PICTURE_RUNS) {
                    state |= SOUND_WAITS;
                    osSpTaskYield();
                } else {
                    RUN_TASK(sound);
                    state |= SOUND_RUNS;
                }
            }
            break;
        case MESSAGE_PROCESSOR_DONE:
            if (state & SOUND_RUNS) {
                state &= ~SOUND_RUNS;
                if (state & PICTURE_WAITS) {
                    if (reset_pressed == 0) {
                        RUN_TASK(picture);
                        state |= PICTURE_RUNS;
                    }
                    state &= ~PICTURE_WAITS;
                }
                if (state & PICTURE_STOPPED) {
                    osSpTaskLoad(&picture->list);
                    osSpTaskStartGo(&picture->list);
                    state &= ~PICTURE_STOPPED;
                    state |= PICTURE_RUNS;
                }
                osSendMesg(&sound_done_queue, MESSAGE_PROCESSOR_DONE, OS_MESG_BLOCK);
            } else if (state & PICTURE_RUNS) {
                state &= ~PICTURE_RUNS;
                if (state & SOUND_WAITS) {
                    if (osSpTaskYielded(&picture->list)) {
                        state |= PICTURE_STOPPED;
                    } else {
                        state |= PICTURE_DONE;
                    }
                    RUN_TASK(sound);
                    state &= ~SOUND_WAITS;
                    state |= SOUND_RUNS;
                } else {
                    state |= PICTURE_DONE;
                }
                if (state & PICTURE_DONE) {
                    state &= ~PICTURE_DONE;
                    osSendMesg(&picture_done_queue, MESSAGE_PROCESSOR_DONE, OS_MESG_BLOCK);
                }
            }
            break;
        }
    }
}

/*
 * @routine 8007091C SchedulerSoundThread
 * WHAT IT DOES: The third thread: sees the sound's tasks through, one at a
 *   time.
 * HOW: Passes each on to the thread that runs them, waits until it has run
 *   and tells whoever sent it. The loop never ends: the words after it, a
 *   stack frame's end that nothing reaches, are the compiler's.
 * Entry: arg, not used. Exit: never.
 */
void SchedulerSoundThread(void *arg) {
    Event event;
    OSMesg done;

    event.type = MESSAGE_SOUND;
    while (1) {
        osRecvMesg(&sound_task_queue, (OSMesg *)&event.sound, OS_MESG_BLOCK);
        osSendMesg(&task_queue, &event, OS_MESG_BLOCK);
        osRecvMesg(&sound_done_queue, &done, OS_MESG_BLOCK);
        osSendMesg(event.sound->queue, event.sound->message, OS_MESG_BLOCK);
    }
}

/*
 * @routine 80070990 SchedulerSendSound
 * WHAT IT DOES: Hands a sound task to the scheduler.
 * HOW: Waits when there is no room in the queue.
 * Entry: the task. Exit: nothing.
 */
void SchedulerSendSound(ScheduledTask *task) {
    osSendMesg(&sound_task_queue, task, OS_MESG_BLOCK);
}

/*
 * @routine 800709B8 SchedulerPictureThread
 * WHAT IT DOES: The fourth thread: sees each picture through and shows it
 *   when it is due.
 * HOW: Waits until the picture's framebuffer is not on the screen, has the
 *   task run, waits for the processor and the rasteriser. After a picture's
 *   last task it tells whoever sent it and swaps. A due time that has passed
 *   is first moved up to now; one that lies more than half a counter ahead is
 *   waited for. The task is left alone after its sender is told, so what is
 *   needed is read before. The first picture shown ends the black screen,
 *   once its time is over. The loop never ends: the words after it, a stack
 *   frame's end that nothing reaches, are the compiler's.
 * Entry: arg, not used. Exit: never.
 */
void SchedulerPictureThread(void *arg) {
    Event event;
    Client client;
    OSMesg retrace;
    OSMesg done;
    void *framebuffer;
    s16 due;
    u8 black;

    black = 1;
    event.type = MESSAGE_PICTURE;
    SchedulerAddClient(&client, &swap_queue, 1);
    while (1) {
        osRecvMesg(&picture_queue, (OSMesg *)&event.picture, OS_MESG_BLOCK);
        due = event.picture->due;
        framebuffer = event.picture->framebuffer;
        while (osViGetCurrentFramebuffer() == framebuffer || osViGetNextFramebuffer() == framebuffer) {
            osRecvMesg(&swap_queue, &retrace, OS_MESG_BLOCK);
        }
        osSendMesg(&task_queue, &event, OS_MESG_BLOCK);
        osRecvMesg(&picture_done_queue, &done, OS_MESG_BLOCK);
        osRecvMesg(&rasteriser_queue, &done, OS_MESG_BLOCK);
        if (event.picture->flags & SHOW_FRAME) {
            osSendMesg(event.picture->queue, event.picture->message, OS_MESG_BLOCK);
            while (((retrace_count - due) & COUNTER_MASK) != 0 && ((retrace_count - due) & COUNTER_MASK) < HALF_COUNTER) {
                due++;
            }
            while (((retrace_count - due) & COUNTER_MASK) > HALF_COUNTER) {
                osRecvMesg(&swap_queue, &retrace, OS_MESG_BLOCK);
            }
            osViSwapBuffer(framebuffer);
            if (black != 0 && black_retraces == 0) {
                black--;
                if (reset_pressed == 0) {
                    osViBlack(0);
                }
            }
        }
    }
}

/*
 * @routine 80070B9C SchedulerSendPicture
 * WHAT IT DOES: Hands a picture's task to the scheduler.
 * HOW: Waits when there is no room in the queue.
 * Entry: the task. Exit: nothing.
 */
void SchedulerSendPicture(ScheduledTask *task) {
    osSendMesg(&picture_queue, task, OS_MESG_BLOCK);
}
