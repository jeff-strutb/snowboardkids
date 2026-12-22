/* The thread that makes the sound: on every retrace it has the synthesizer
 * write a command list, hands it to the scheduler, and gives the output the
 * piece that was made before. Also here: the reading of the waves from the
 * cartridge, through a set of buffers that are kept as long as they are used. */
#include "sbk.h"

#define COMMAND_LISTS 2
#define PIECES 3          /* of finished sound, used in turn */
#define QUEUE 8
#define EXTRA_SAMPLES 0x68 /* a piece may be this much longer than a frame */
#define READER_FRAMES 1   /* a buffer is freed when it was not used for longer */
#define TASK_SOUND 2
#define PROGRAM_DATA_SIZE 0x800

enum {
    MESSAGE_RETRACE = 1,
    MESSAGE_DONE = 2,
    MESSAGE_RESET = 3,
    MESSAGE_QUIT = 10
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
    /* 0x58 */ s16 due;
} ScheduledTask; /* 0x60 */

typedef struct Scheduler {
    u8 data[0x778];
} Scheduler;

typedef struct Heap {
    /* 0x00 */ u8 *base;
    /* 0x04 */ u8 *current;
    /* 0x08 */ s32 size;
    /* 0x0C */ s32 count;
} Heap; /* 0x10 */

typedef struct Synthesizer {
    u8 data[0x50];
} Synthesizer;

typedef struct Command {
    u32 w0;
    u32 w1;
} Command; /* 8 */

typedef struct Piece Piece;

typedef struct PieceMessage {
    /* 0x00 */ s16 type;
    /* 0x04 */ Piece *piece;
} PieceMessage; /* 8 */

/* A piece of sound and the task that makes it. */
struct Piece {
    /* 0x00 */ s16 *samples;
    /* 0x04 */ s16 count;
    /* 0x08 */ ScheduledTask task;
    /* 0x68 */ PieceMessage message;
}; /* 0x70 */

/* A buffer with a stretch of the cartridge in it. The ones in use are kept in
 * the order of their addresses. */
typedef struct ReadBuffer {
    /* 0x00 */ struct ReadBuffer *next;
    /* 0x04 */ struct ReadBuffer *prev;
    /* 0x08 */ u32 address;
    /* 0x0C */ u32 last_frame;
    /* 0x10 */ u8 *data;
} ReadBuffer; /* 0x14 */

typedef struct Reader {
    /* 0x00 */ u8 ready;
    /* 0x04 */ ReadBuffer *used;
    /* 0x08 */ ReadBuffer *available;
} Reader; /* 0xC */

typedef s32 (*ReadWave)(s32 address, s32 size, void *reader);

typedef struct SynthesizerSetup {
    /* 0x00 */ s32 virtual_voices;
    /* 0x04 */ s32 physical_voices;
    /* 0x08 */ s32 updates;
    /* 0x0C */ s32 effect_buses;
    /* 0x10 */ ReadWave (*read_wave)(Reader **reader); /* called once for each voice */
    /* 0x14 */ Heap *heap;
    /* 0x18 */ s32 rate;
    /* 0x1C */ u8 effect;
    /* 0x20 */ s32 *effect_values;
} SynthesizerSetup; /* 0x24 */

typedef struct OutputSetup {
    /* 0x00 */ u32 rate;
    /* 0x04 */ u32 fields;   /* television fields in one piece of sound */
    /* 0x08 */ u32 commands; /* room for a command list */
} OutputSetup; /* 0xC */

typedef struct SoundMaker {
    /* 0x000 */ Command *commands[COMMAND_LISTS];
    /* 0x008 */ Piece *pieces[PIECES];
    /* 0x018 */ OSThread thread;
    /* 0x1C8 */ OSMesgQueue retrace_queue;
    /* 0x1E0 */ OSMesg retrace_messages[QUEUE];
    /* 0x200 */ OSMesgQueue done_queue;
    /* 0x218 */ OSMesg done_messages[QUEUE];
    /* 0x238 */ Synthesizer synthesizer;
} SoundMaker; /* 0x288 */

extern u32 sound_frame_count;            /* frames of sound made */
extern u32 wave_reads;            /* reads under way */
extern s32 sound_list_next;            /* which command list is next */
extern s32 sound_thread_made;            /* 1: the thread has been made */
extern Piece *sound_last_piece;         /* the last piece that was made */
extern SoundMaker sound_maker;
extern u64 sound_thread_stack[0x400];     /* the thread's stack */
extern Reader wave_reader;
extern u32 sound_samples_least;            /* samples in the shortest piece */
extern u32 sound_samples_a_frame;            /* samples in a frame */
extern u32 sound_samples_most;            /* samples there is room for */
extern u32 sound_commands_most;            /* commands there is room for */
extern OSMesgQueue wave_read_queue;    /* reads that are done */
extern Scheduler *sound_scheduler;
extern ReadBuffer *wave_read_buffers;    /* the buffers */
extern OSIoMesg *wave_read_requests;      /* a request for each read of a frame */
extern OSMesg *wave_read_messages;
extern s32 wave_read_size;            /* a buffer's size */
extern u64 rsp_boot_code[];          /* the signal processor's boot code */
extern u64 rsp_boot_code_end[];                /* its end, where the sound program starts */
extern u64 rsp_sound_program[];          /* the sound program */
extern u64 rsp_sound_data[];          /* the program's data */

s32 osAiSetFrequency(u32 rate);
s32 osAiSetNextBuffer(void *samples, u32 size);
u32 osAiGetLength(void);
s32 osPiStartDma(OSIoMesg *request, s32 pri, s32 direction, u32 from, void *to, u32 size, OSMesgQueue *done);
void *alHeapDBAlloc(u8 *file, s32 line, Heap *heap, s32 count, s32 size);
void alUnlink(ReadBuffer *buffer);
void alLink(ReadBuffer *buffer, ReadBuffer *after);
void alClose(Synthesizer *synthesizer);
void alInit(Synthesizer *synthesizer, SynthesizerSetup *setup);
Command *alAudioFrame(Command *list, s32 *count, s16 *output, s32 samples);

OSMesgQueue *SchedulerSoundQueue(Scheduler *scheduler);
void SchedulerAddClient(Scheduler *scheduler, Client *client, OSMesgQueue *queue);
void SoundThread(void *arg);
s32 SoundMakePiece(Piece *piece, Piece *last);
void SoundPieceDone(Piece *piece);
s32 WaveRead(s32 address, s32 size, void *reader);
ReadWave WaveReadSetUp(Reader **reader);
void WaveReadTidy(void);

/*
 * @routine 8009F810 SoundThreadSetUp
 * WHAT IT DOES: Sets the sound's making up and starts its thread.
 * HOW: Buffers, requests, command lists and pieces are taken from the
 *   synthesizer's memory. A frame's samples are rounded up to a multiple of 16.
 *   The thread is made once only, but started every time.
 * Entry: the scheduler; the synthesizer's settings; the thread's priority; the
 *   output's settings; how many read buffers and how large; fields a second.
 *   Exit: nothing; the output's true rate goes into the settings.
 */
void SoundThreadSetUp(Scheduler *scheduler, SynthesizerSetup *setup, s32 priority, OutputSetup *output, s32 buffers, s32 buffer_size, s32 fields) {
    u32 i;
    f32 frame_samples;

    sound_scheduler = scheduler;
    wave_read_size = buffer_size;
    wave_reader.ready = 0;
    setup->read_wave = WaveReadSetUp;
    setup->rate = osAiSetFrequency(output->rate);
    wave_read_buffers = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffers * sizeof(ReadBuffer));
    wave_read_requests = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffers * 2 * sizeof(OSIoMesg));
    wave_read_messages = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffers * 2 * sizeof(OSMesg));
    frame_samples = (f32)output->fields * (f32)setup->rate / (f32)fields;
    sound_samples_a_frame = (s32)frame_samples;
    if ((f32)sound_samples_a_frame < frame_samples) {
        sound_samples_a_frame++;
    }
    if (sound_samples_a_frame & 0xF) {
        sound_samples_a_frame = (sound_samples_a_frame & ~0xF) + 0x10;
    }
    sound_samples_least = sound_samples_a_frame - 0x10;
    sound_samples_most = sound_samples_a_frame + EXTRA_SAMPLES;
    alInit(&sound_maker.synthesizer, setup);
    wave_read_buffers[0].prev = NULL;
    wave_read_buffers[0].next = NULL;
    for (i = 0; i < buffers - 1; i++) {
        alLink(&wave_read_buffers[i + 1], &wave_read_buffers[i]);
        wave_read_buffers[i].data = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffer_size);
    }
    wave_read_buffers[i].data = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffer_size);
    for (i = 0; i < COMMAND_LISTS; i++) {
        sound_maker.commands[i] = alHeapDBAlloc(NULL, 0, setup->heap, 1, output->commands * sizeof(Command));
    }
    sound_commands_most = output->commands;
    for (i = 0; i < PIECES; i++) {
        sound_maker.pieces[i] = alHeapDBAlloc(NULL, 0, setup->heap, 1, sizeof(Piece));
        sound_maker.pieces[i]->message.type = MESSAGE_DONE;
        sound_maker.pieces[i]->message.piece = sound_maker.pieces[i];
        sound_maker.pieces[i]->samples = alHeapDBAlloc(NULL, 0, setup->heap, 1, sound_samples_most * 4);
    }
    osCreateMesgQueue(&sound_maker.done_queue, sound_maker.done_messages, QUEUE);
    osCreateMesgQueue(&sound_maker.retrace_queue, sound_maker.retrace_messages, QUEUE);
    osCreateMesgQueue(&wave_read_queue, wave_read_messages, buffers * 2);
    if (sound_thread_made == 0) {
        osCreateThread(&sound_maker.thread, 3, SoundThread, NULL, &sound_thread_stack[0x400], priority);
    }
    osStartThread(&sound_maker.thread);
    sound_thread_made = 1;
}

/*
 * @routine 8009FC0C SoundThread
 * WHAT IT DOES: The sound's thread: a piece of sound for every retrace.
 * HOW: As a client of the scheduler. When a piece has been handed over it waits
 *   until that is made. The reset button changes nothing; a message of 10 ends
 *   the thread, but nothing sends it.
 * Entry: arg, not used. Exit: nothing.
 */
void SoundThread(void *arg) {
    u32 done = 0;
    PieceMessage *message;
    Client client;

    SchedulerAddClient(sound_scheduler, &client, &sound_maker.retrace_queue);
    while (!done) {
        osRecvMesg(&sound_maker.retrace_queue, (OSMesg *)&message, OS_MESG_BLOCK);
        switch (message->type) {
        case MESSAGE_RETRACE:
            if (SoundMakePiece(sound_maker.pieces[sound_frame_count % PIECES], sound_last_piece)) {
                osRecvMesg(&sound_maker.done_queue, (OSMesg *)&message, OS_MESG_BLOCK);
                SoundPieceDone(message->piece);
                sound_last_piece = message->piece;
            }
            break;
        case MESSAGE_RESET:
            break;
        case MESSAGE_QUIT:
            done = 1;
            break;
        }
    }
    alClose(&sound_maker.synthesizer);
}

/*
 * @routine 8009FD74 SoundMakePiece
 * WHAT IT DOES: Has the last piece played and the next one made.
 * HOW: The next is as long as what the output still has to play leaves room
 *   for, so that the two never drift apart, but not shorter than a frame less
 *   16 samples. The synthesizer writes the command list, which goes to the
 *   scheduler as a task.
 * Entry: the piece to make; the last one, NULL at the start. Exit: 1, or 0 when
 *   there was nothing to do.
 */
s32 SoundMakePiece(Piece *piece, Piece *last) {
    s16 *output;
    Command *end;
    s32 count;
    s32 left;
    ScheduledTask *t;
    s32 unused[2];

    WaveReadTidy();
    output = (s16 *)osVirtualToPhysical(piece->samples);
    if (last != NULL) {
        osAiSetNextBuffer(last->samples, last->count << 2);
    }
    left = osAiGetLength() >> 2;
    piece->count = (sound_samples_a_frame - left + EXTRA_SAMPLES) & ~0xF;
    if (piece->count < sound_samples_least) {
        piece->count = sound_samples_least;
    }
    end = alAudioFrame(sound_maker.commands[sound_list_next], &count, output, piece->count);
    if (count == 0) {
        return 0;
    }
    t = &piece->task;
    t->next = NULL;
    t->queue = &sound_maker.done_queue;
    t->message = &piece->message;
    t->flags = 0;
    t->list.t.data_ptr = (u64 *)sound_maker.commands[sound_list_next];
    t->list.t.data_size = (end - sound_maker.commands[sound_list_next]) * sizeof(Command);
    t->list.t.type = TASK_SOUND;
    t->list.t.ucode_boot = rsp_boot_code;
    t->list.t.ucode_boot_size = (u8 *)rsp_boot_code_end - (u8 *)rsp_boot_code;
    t->list.t.flags = 0;
    t->list.t.ucode = rsp_sound_program;
    t->list.t.ucode_data = rsp_sound_data;
    t->list.t.ucode_data_size = PROGRAM_DATA_SIZE;
    t->list.t.dram_stack = NULL;
    t->list.t.dram_stack_size = 0;
    t->list.t.output_buff = NULL;
    t->list.t.output_buff_size = NULL;
    t->list.t.yield_data_ptr = NULL;
    t->list.t.yield_data_size = 0;
    osSendMesg(SchedulerSoundQueue(sound_scheduler), t, OS_MESG_BLOCK);
    sound_list_next ^= 1;
    return 1;
}

/*
 * @routine 8009FF40 SoundPieceDone
 * WHAT IT DOES: Looks whether the output has run dry.
 * HOW: Nothing comes of it. The mark it asks about is 1 from the start, and
 *   were it 0 it would only be set to 0 again. What is left of a report.
 * Entry: the piece that was made, not used. Exit: nothing.
 */
void SoundPieceDone(Piece *piece) {
    static s32 sound_first_time = 1; /* never changed */
    s32 left;

    left = osAiGetLength() >> 2;
    if (left == 0 && sound_first_time == 0) {
        sound_first_time = 0;
    }
}

/*
 * @routine 8009FF80 WaveRead
 * WHAT IT DOES: Gets a stretch of a wave into memory for the synthesizer.
 * HOW: When a buffer has it already, that one is marked as used in this frame.
 *   Else a free buffer goes on the used list in the order of the addresses and
 *   a read is started, from an even address. The synthesizer's commands run
 *   later, so it is not waited for. With no buffer free it hands back the
 *   address of the first buffer's record instead of its data, a slip of the
 *   original that gives noise but does not stop the game.
 * Entry: the address in the cartridge; the size; the reader, not used.
 *   Exit: where it will be, as the signal processor sees it.
 */
s32 WaveRead(s32 address, s32 size, void *reader) {
    void *found;
    s32 odd;
    s32 end;
    s32 buffer_end;
    ReadBuffer *buffer;
    ReadBuffer *before;

    before = NULL;
    buffer = wave_reader.used;
    while (buffer != NULL) {
        buffer_end = buffer->address + wave_read_size;
        end = address + size;
        if (buffer->address > address) {
            break;
        } else if (end <= buffer_end) {
            buffer->last_frame = sound_frame_count;
            found = buffer->data + address - buffer->address;
            return osVirtualToPhysical(found);
        }
        before = buffer;
        buffer = buffer->next;
    }
    buffer = wave_reader.available;
    if (buffer == NULL) {
        return osVirtualToPhysical(wave_reader.used);
    }
    wave_reader.available = buffer->next;
    alUnlink(buffer);
    if (before != NULL) {
        alLink(buffer, before);
    } else if (wave_reader.used != NULL) {
        before = wave_reader.used;
        wave_reader.used = buffer;
        buffer->next = before;
        buffer->prev = NULL;
        before->prev = buffer;
    } else {
        wave_reader.used = buffer;
        buffer->next = NULL;
        buffer->prev = NULL;
    }
    found = buffer->data;
    odd = address & 1;
    address -= odd;
    buffer->address = address;
    buffer->last_frame = sound_frame_count;
    osPiStartDma(&wave_read_requests[wave_reads++], OS_MESG_PRI_NORMAL, OS_READ, address, found, wave_read_size, &wave_read_queue);
    return osVirtualToPhysical(found) + odd;
}

/*
 * @routine 800A0138 WaveReadSetUp
 * WHAT IT DOES: Tells the synthesizer how a voice reads its wave.
 * HOW: All voices share one reader, which is set up at the first call.
 * Entry: where the reader's address goes. Exit: the reading routine.
 */
ReadWave WaveReadSetUp(Reader **reader) {
    if (!wave_reader.ready) {
        wave_reader.used = NULL;
        wave_reader.available = wave_read_buffers;
        wave_reader.ready = 1;
    }
    *reader = &wave_reader;
    return WaveRead;
}

/*
 * @routine 800A0170 WaveReadTidy
 * WHAT IT DOES: Tidies the read buffers before a new frame of sound.
 * HOW: Takes the messages of the last frame's reads, without waiting for any
 *   that is not done, and frees each buffer that the last two frames did not
 *   use.
 * Entry: nothing. Exit: nothing; the frame counter is one on.
 */
void WaveReadTidy(void) {
    u32 i;
    OSIoMesg *request;
    ReadBuffer *buffer;
    ReadBuffer *next;

    for (i = 0; i < wave_reads; i++) {
        osRecvMesg(&wave_read_queue, (OSMesg *)&request, OS_MESG_NOBLOCK);
    }
    buffer = wave_reader.used;
    while (buffer != NULL) {
        next = buffer->next;
        if (buffer->last_frame + READER_FRAMES < sound_frame_count) {
            if (wave_reader.used == buffer) {
                wave_reader.used = buffer->next;
            }
            alUnlink(buffer);
            if (wave_reader.available != NULL) {
                alLink(buffer, wave_reader.available);
            } else {
                wave_reader.available = buffer;
                buffer->next = NULL;
                buffer->prev = NULL;
            }
        }
        buffer = next;
    }
    wave_reads = 0;
    sound_frame_count++;
}
