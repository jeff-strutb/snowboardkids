/* The game's main thread: it is told of the retraces and of the pictures that
 * are done, runs the scenes once for every second retrace and has their picture
 * drawn. */
#include "sbk2.h"

#define TV_NTSC 1
#define MODE_NTSC 2        /* the video modes' places in their table */
#define MODE_MPAL 30
#define QUEUE_LENGTH 32
#define RETRACES 2         /* that make one round */
#define FADE_AT_RESET 20

/* What a message says. The low numbers are the display list whose picture is done. */
enum { MESSAGE_LIST_0 = 0, MESSAGE_LIST_1 = 1, MESSAGE_RETRACE = 5, MESSAGE_RESET = 10 };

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
    /* 0x0C */ s16 wait;
    /* 0x0E */ s16 period;
} Client; /* 0x10 */

extern s32 tv_kind;              /* osTvType */
extern u16 frame_counter;              /* rounds the scenes have run */
extern Client main_client;           /* the thread's place among those told of the retraces */
extern OSMesg main_messages[QUEUE_LENGTH];
extern OSMesgQueue main_queue;
extern u8 reset_seen;               /* 1: the reset button was pressed */

void PadsInit(void);
void PadsAskRead(void);
void PadsTakeRead(void);
void RumbleFrame(void);
void RumbleStopAll(void);
void RomLoadsInit(void);
void SoundSceneBegin(void);
void MusicStopForGood(s32 steps);
void FirstSceneStart(void);
void SceneListReset(void);
void SceneStart(void (*update)(void), u8 priority);
void SceneRunAll(void);
void BlockReset(void);
void BlockSweep(void);
void PictureInit(void);
void PictureDone(s32 list);
void PictureSendWaiting(void);
void PictureBuild(s32 now);
void SchedulerStart(u8 mode);
void SchedulerAddClient(Client *client, OSMesgQueue *queue, s32 period);
void osCreateMesgQueue(OSMesgQueue *queue, OSMesg *messages, s32 count);
s32 osRecvMesg(OSMesgQueue *queue, OSMesg *message, s32 wait);

/*
 * @routine 8006DA40 MainThread
 * WHAT IT DOES: The main thread: sets the game's parts up, then runs the game
 *   for ever.
 * HOW: Each time it waits for a message and takes all that have come.
 *   Pictures that are done free their display list; when no retrace came with
 *   them the picture that waits is sent off at once. For a retrace the pads
 *   are read, the loading and the scenes run and the picture is built. Once
 *   the reset button is pressed the sound fades, no scene runs any more and
 *   only the pads' motors are still seen to, so that they stop. The loop
 *   never ends: the words after it, a stack frame's end that nothing reaches,
 *   are the compiler's.
 * Entry: nothing. Exit: never.
 */
void MainThread(void) {
    RetraceMessage message;
    RetraceMessage kept;
    s32 seen;
    s32 reset;

    reset = 0;
    if (tv_kind == TV_NTSC) {
        SchedulerStart(MODE_NTSC);
    } else {
        SchedulerStart(MODE_MPAL);
    }
    PadsInit();
    BlockReset();
    PictureInit();
    RomLoadsInit();
    SceneListReset();
    osCreateMesgQueue(&main_queue, main_messages, QUEUE_LENGTH);
    SchedulerAddClient(&main_client, &main_queue, RETRACES);
    SceneStart(FirstSceneStart, 100);
    SceneStart(SoundSceneBegin, 250);
    while (1) {
        osRecvMesg(&main_queue, &message.word, OS_MESG_BLOCK);
        seen = 0;
        do {
            switch (message.part.type) {
            case MESSAGE_RETRACE:
                kept = message;
                seen = 1;
                break;
            case MESSAGE_RESET:
                reset = 1;
                MusicStopForGood(FADE_AT_RESET);
                break;
            case MESSAGE_LIST_0:
            case MESSAGE_LIST_1:
                PictureDone(message.part.type);
                if (seen == 0) {
                    PictureSendWaiting();
                }
                break;
            }
        } while (osRecvMesg(&main_queue, &message.word, OS_MESG_NOBLOCK) != -1);
        if (seen != 0) {
            if (reset == 0) {
                PadsTakeRead();
                PadsAskRead();
                frame_counter++;
                BlockSweep();
                SceneRunAll();
                RumbleFrame();
                PictureBuild(kept.part.count);
            } else {
                reset_seen = 1;
                RumbleStopAll();
                RumbleFrame();
            }
        }
    }
}
