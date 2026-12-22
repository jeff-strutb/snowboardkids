/* The sound's own thread. For every retrace it has the synthesizer write the
 * list of commands for one piece of sound, hands that to the scheduler as a
 * task, and has the last piece played. The waves are read from the cartridge as
 * the synthesizer asks for them, into buffers that are kept while they are of
 * use. */
#include "sbk2.h"

#define PIECES 4            /* pieces of sound in turn: one plays, one is made, two between */
#define COMMAND_LISTS 2
#define QUEUE 8
#define SOUND_THREAD 3
#define MESSAGE_RETRACE 5
#define MESSAGE_DONE 9
#define TASK_SOUND 2
#define PROGRAM_DATA_SIZE 0x800
#define HIGH_RATE 22050
#define EXTRA_SAMPLES 0x10
#define READER_FRAMES 1     /* a buffer nobody used for longer than this is free again */
#define DRIVE_ROM 0xFF000000 /* a wave whose place starts so lies in the disk drive's ROM */
#define DRIVE_ROM_WAVES 0x140000 /* and there from here on */
#define WAVES_IN_MEMORY 1

typedef struct Command {
    u32 w0, w1;
} Command; /* 8 */

typedef struct Synthesizer {
    s32 pad00[0x14];
} Synthesizer;

typedef struct Heap Heap;

typedef struct SynthesizerSetup {
    /* 0x00 */ s32 virtual_voices;
    /* 0x04 */ s32 physical_voices;
    /* 0x08 */ s32 updates;
    /* 0x0C */ s32 effect_buses;
    /* 0x10 */ void *read_wave;
    /* 0x14 */ Heap *heap;
    /* 0x18 */ s32 rate;
    /* 0x1C */ u8 effect;
    /* 0x20 */ s32 *effect_values;
} SynthesizerSetup; /* 0x24 */

typedef struct OutputSetup {
    /* 0x00 */ u32 rate;
    /* 0x04 */ u32 frames;      /* television frames a piece lasts */
    /* 0x08 */ u32 commands;    /* room in a command list */
} OutputSetup; /* 0xC */

/* A buffer with a stretch of a wave in it. */
typedef struct ReadBuffer {
    /* 0x00 */ struct ReadBuffer *next;
    /* 0x04 */ struct ReadBuffer *prev;
    /* 0x08 */ u32 address;     /* where in the cartridge the stretch is */
    /* 0x0C */ u32 last_frame;  /* when it was last used */
    /* 0x10 */ u8 *data;
} ReadBuffer; /* 0x14 */

typedef struct Reader {
    /* 0x00 */ u8 ready;
    /* 0x04 */ ReadBuffer *used; /* in the order of their addresses */
    /* 0x08 */ ReadBuffer *available;
} Reader; /* 0xC */

typedef s32 (*ReadWave)(s32 address, s32 size, void *reader);

/* A task for the signal processor, as the scheduler takes it. */
typedef struct ScheduledTask {
    /* 0x00 */ OSTask list;
    /* 0x40 */ OSMesgQueue *queue; /* told when it is done */
    /* 0x44 */ OSMesg message;
} ScheduledTask; /* 0x48 */

struct Piece;

typedef struct PieceMessage {
    /* 0x00 */ u16 type;
    /* 0x04 */ struct Piece *piece;
} PieceMessage; /* 8 */

/* A piece of sound: a frame's samples and the task that makes them. */
typedef struct Piece {
    /* 0x00 */ s16 *samples;
    /* 0x04 */ s16 count;
    /* 0x08 */ ScheduledTask task;
    /* 0x50 */ PieceMessage message;
    /* 0x58 */ u8 pad58[0x18];
} Piece; /* 0x70 */

typedef struct SoundMaker {
    /* 0x000 */ Command *commands[COMMAND_LISTS];
    /* 0x008 */ Piece *pieces[PIECES];
    /* 0x018 */ OSThread thread;
    /* 0x1C8 */ OSMesgQueue retrace_queue;
    /* 0x1E0 */ OSMesg retrace_messages[QUEUE];
    /* 0x200 */ OSMesgQueue done_queue;
    /* 0x218 */ OSMesg done_messages[QUEUE];
    /* 0x238 */ Synthesizer synthesizer;
} SoundMaker;

/* A client of the scheduler, which sends it a message for retraces. */
typedef struct Client {
    /* 0x00 */ struct Client *prev;
    /* 0x04 */ struct Client *next;
    /* 0x08 */ OSMesgQueue *queue;
    /* 0x0C */ s16 wait;
    /* 0x0E */ s16 period;
} Client; /* 0x10 */

typedef union RetraceMessage {
    struct {
        u16 type;
        u16 count;
    } part;
    OSMesg word;
} RetraceMessage; /* 4 */

extern u32 sound_frame;              /* frames of sound made */
extern u32 wave_reads;              /* reads under way */
extern s32 sound_list_now;              /* which command list is next */
extern s32 sound_thread_made;              /* 1: the thread has been made */
extern Piece *sound_piece_last;           /* the last piece that was made */
extern s32 audio_never_waits;              /* 1, and never changed */
extern SoundMaker sound_maker;
extern u64 sound_stack[0x400];       /* the thread's stack */
extern Reader wave_reader;
extern u32 sound_samples_least;              /* samples in the shortest piece */
extern u32 sound_samples;              /* samples in a frame */
extern u32 sound_samples_room;              /* samples there is room for */
extern u32 sound_commands_room;              /* commands there is room for */
extern OSMesgQueue wave_queue;      /* reads that are done */
extern ReadBuffer *wave_buffers;      /* the buffers */
extern OSIoMesg *wave_requests;        /* a request for each read of a frame */
extern OSMesg *wave_messages;
extern s32 wave_buffer_size;              /* a buffer's size */
extern s32 sound_samples_extra;              /* samples a piece may be longer than a frame */
extern OSPiHandle *cartridge_handle;      /* the cartridge */
extern OSPiHandle *disk_drive_handle;      /* the disk drive's ROM */
extern s32 player_flags;              /* the player's flags: WAVES_IN_MEMORY */
extern u64 boot_program[];         /* the signal processor's boot code */
extern u64 boot_program_end[];         /* its end */
extern u64 sound_program[];            /* the sound program, which lies right behind it */
extern u64 sound_program_data[];            /* the program's data */

void SynthesizerStart(Synthesizer *synthesizer, SynthesizerSetup *setup);
void osCreateMesgQueue(OSMesgQueue *queue, OSMesg *messages, s32 count);
void osCreateThread(OSThread *thread, s32 id, void (*entry)(void *), void *arg, void *stack, s32 priority);
s32 osRecvMesg(OSMesgQueue *queue, OSMesg *message, s32 wait);
void osStartThread(OSThread *thread);
u32 osVirtualToPhysical(void *address);
void alClose(Synthesizer *synthesizer);
void alLink(ReadBuffer *buffer, ReadBuffer *after);
void alUnlink(ReadBuffer *buffer);
void *alHeapDBAlloc(u8 *file, s32 line, Heap *heap, s32 count, s32 size);
Command *alAudioFrame(Command *list, s32 *count, s16 *output, s32 samples);
u32 osAiGetLength(void);
s32 osAiSetNextBuffer(void *samples, u32 size);
s32 osEPiStartDma(OSPiHandle *handle, OSIoMesg *request, s32 direction);
OSPiHandle *osDriveRomInit(void);
s32 osAiSetFrequency(u32 rate);
OSPiHandle *osCartRomInit(void);

void SchedulerAddClient(Client *client, OSMesgQueue *queue, s32 period);
void SchedulerSendSound(ScheduledTask *task);
void SoundMakerThread(void *arg);
s32 SoundPieceMake(Piece *piece, Piece *last);
void SoundPieceCheck(Piece *piece);
ReadWave WaveReaderMake(Reader **reader);
void WaveReaderTidy(void);

/*
 * @routine 80070BD0 SoundMakerStart
 * WHAT IT DOES: Sets the sound's making up and starts its thread.
 * HOW: Buffers, requests, command lists and pieces are taken from the
 *   synthesizer's memory. A frame's samples are rounded up to a multiple of
 *   16. The thread is made once only, but started every time.
 * Entry: the synthesizer's settings; the thread's priority; the output's
 *   settings; how many read buffers and how large; fields a second. Exit:
 *   nothing; the output's true rate goes into the settings.
 */
void SoundMakerStart(SynthesizerSetup *setup, s32 priority, OutputSetup *output, s32 buffers, s32 buffer_size, s32 fields) {
    u32 i;
    f32 frame_samples;

    cartridge_handle = osCartRomInit();
    disk_drive_handle = osDriveRomInit();
    wave_reader.ready = 0;
    wave_buffer_size = buffer_size;
    if (output->rate >= HIGH_RATE) {
        sound_samples_extra = 240;
    } else {
        sound_samples_extra = 80;
    }
    setup->read_wave = WaveReaderMake;
    setup->rate = osAiSetFrequency(output->rate);
    wave_buffers = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffers * sizeof(ReadBuffer));
    wave_requests = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffers * 2 * sizeof(OSIoMesg));
    wave_messages = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffers * 2 * sizeof(OSMesg));
    frame_samples = (f32)output->frames * (f32)setup->rate / (f32)fields;
    sound_samples = (s32)frame_samples;
    if ((f32)sound_samples < frame_samples) {
        sound_samples++;
    }
    if (sound_samples & 0xF) {
        sound_samples = (sound_samples & ~0xF) + 0x10;
    }
    sound_samples_least = sound_samples - 0x10;
    sound_samples_room = sound_samples + sound_samples_extra + EXTRA_SAMPLES;
    SynthesizerStart(&sound_maker.synthesizer, setup);
    wave_buffers[0].prev = NULL;
    wave_buffers[0].next = NULL;
    for (i = 0; i < buffers - 1; i++) {
        alLink(&wave_buffers[i + 1], &wave_buffers[i]);
        wave_buffers[i].data = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffer_size);
    }
    wave_buffers[i].data = alHeapDBAlloc(NULL, 0, setup->heap, 1, buffer_size);
    for (i = 0; i < COMMAND_LISTS; i++) {
        sound_maker.commands[i] = alHeapDBAlloc(NULL, 0, setup->heap, 1, output->commands * sizeof(Command));
    }
    sound_commands_room = output->commands;
    for (i = 0; i < PIECES; i++) {
        sound_maker.pieces[i] = alHeapDBAlloc(NULL, 0, setup->heap, 1, sizeof(Piece));
        sound_maker.pieces[i]->message.type = MESSAGE_DONE;
        sound_maker.pieces[i]->message.piece = sound_maker.pieces[i];
        sound_maker.pieces[i]->samples = alHeapDBAlloc(NULL, 0, setup->heap, 1, sound_samples_room * 4);
    }
    osCreateMesgQueue(&sound_maker.done_queue, sound_maker.done_messages, QUEUE);
    osCreateMesgQueue(&sound_maker.retrace_queue, sound_maker.retrace_messages, QUEUE);
    osCreateMesgQueue(&wave_queue, wave_messages, buffers * 2);
    if (sound_thread_made == 0) {
        osCreateThread(&sound_maker.thread, SOUND_THREAD, SoundMakerThread, NULL, &sound_stack[0x400], priority);
    }
    osStartThread(&sound_maker.thread);
    sound_thread_made = 1;
}

/*
 * @routine 80071000 SoundMakerThread
 * WHAT IT DOES: The sound's thread: a piece of sound for every retrace.
 * HOW: As a client of the scheduler. After each message it takes one more
 *   that may have come in the meantime, so that it does not run behind. When
 *   a piece has been handed over it waits until that is made. Nothing ends
 *   the loop, though what is done after it is there.
 * Entry: arg, not used. Exit: never.
 */
void SoundMakerThread(void *arg) {
    s32 done = 0;
    Client client;
    RetraceMessage message;
    PieceMessage *made;

    SchedulerAddClient(&client, &sound_maker.retrace_queue, 1);
    while (!done) {
        osRecvMesg(&sound_maker.retrace_queue, &message.word, OS_MESG_BLOCK);
        osRecvMesg(&sound_maker.retrace_queue, NULL, OS_MESG_NOBLOCK);
        switch (message.part.type) {
        case MESSAGE_RETRACE:
            if (SoundPieceMake(sound_maker.pieces[sound_frame % PIECES], sound_piece_last)) {
                osRecvMesg(&sound_maker.done_queue, (OSMesg *)&made, OS_MESG_BLOCK);
                SoundPieceCheck(made->piece);
                sound_piece_last = made->piece;
            }
            break;
        }
    }
    alClose(&sound_maker.synthesizer);
}

/*
 * @routine 800710EC SoundPieceMake
 * WHAT IT DOES: Has the last piece played and the next one made.
 * HOW: The next is as long as what the output still has to play leaves room
 *   for, so that the two never drift apart, but not shorter than a frame less
 *   16 samples. The synthesizer writes the command list, which goes to the
 *   scheduler as a task.
 * Entry: the piece to make; the last one, NULL at the start. Exit: 1, or 0
 *   when there was nothing to do.
 */
s32 SoundPieceMake(Piece *piece, Piece *last) {
    s16 *output;
    Command *end;
    s32 count;
    u32 left;

    WaveReaderTidy();
    output = (s16 *)osVirtualToPhysical(piece->samples);
    if (last != NULL) {
        osAiSetNextBuffer(last->samples, last->count << 2);
    }
    left = osAiGetLength() >> 2;
    piece->count = (sound_samples - left + sound_samples_extra + EXTRA_SAMPLES) & ~0xF;
    if (piece->count < sound_samples_least) {
        piece->count = sound_samples_least;
    }
    end = alAudioFrame(sound_maker.commands[sound_list_now], &count, output, piece->count);
    if (count == 0) {
        return 0;
    }
    piece->task.queue = &sound_maker.done_queue;
    piece->task.message = &piece->message;
    piece->task.list.t.data_ptr = (u64 *)sound_maker.commands[sound_list_now];
    piece->task.list.t.data_size = (end - sound_maker.commands[sound_list_now]) * sizeof(Command);
    piece->task.list.t.type = TASK_SOUND;
    piece->task.list.t.ucode_boot = boot_program;
    piece->task.list.t.ucode_boot_size = (u8 *)boot_program_end - (u8 *)boot_program;
    piece->task.list.t.flags = 0;
    piece->task.list.t.ucode = sound_program;
    piece->task.list.t.ucode_data = sound_program_data;
    piece->task.list.t.ucode_data_size = PROGRAM_DATA_SIZE;
    piece->task.list.t.dram_stack = NULL;
    piece->task.list.t.dram_stack_size = 0;
    piece->task.list.t.output_buff = NULL;
    piece->task.list.t.output_buff_size = NULL;
    piece->task.list.t.yield_data_ptr = NULL;
    piece->task.list.t.yield_data_size = 0;
    SchedulerSendSound(&piece->task);
    sound_list_now ^= 1;
    return 1;
}

/*
 * @routine 80071294 SoundPieceCheck
 * WHAT IT DOES: Looks whether the output has run dry.
 * HOW: Nothing comes of it. The mark it asks about is 1 from the start, and
 *   were it 0 it would only be set to 0 again. What is left of a report.
 * Entry: the piece that was made, not used. Exit: nothing.
 */
void SoundPieceCheck(Piece *piece) {
    u32 left;

    left = osAiGetLength() >> 2;
    if (left == 0 && audio_never_waits == 0) {
        audio_never_waits = 0;
    }
}

/*
 * @routine 800712D4 WaveRead
 * WHAT IT DOES: Gets a stretch of a wave into memory for the synthesizer.
 * HOW: A wave can also lie in the disk drive's ROM, and with WAVES_IN_MEMORY
 *   nothing is read at all. When a buffer has the stretch already, that one
 *   is marked as used in this frame. Else a free buffer goes on the used list
 *   in the order of the addresses and a read is started, from an even
 *   address. The synthesizer's commands run later, so it is not waited for.
 *   With no buffer free it hands back the address of the first buffer's
 *   record instead of its data, a slip of the original that gives noise but
 *   does not stop the game.
 * Entry: the address in the cartridge; the size; the reader, not used. Exit:
 *   where it will be, as the signal processor sees it.
 */
s32 WaveRead(s32 address, s32 size, void *reader) {
    void *found;
    s32 odd;
    s32 end;
    s32 buffer_end;
    ReadBuffer *buffer;
    ReadBuffer *before;
    OSPiHandle *handle;
    OSIoMesg *request;

    if ((address & DRIVE_ROM) == DRIVE_ROM) {
        handle = disk_drive_handle;
        address &= 0xFFFFFF;
        address += DRIVE_ROM_WAVES;
    } else {
        if (player_flags & WAVES_IN_MEMORY) {
            return osVirtualToPhysical((void *)address);
        }
        handle = cartridge_handle;
    }
    before = NULL;
    buffer = wave_reader.used;
    end = address + size;
    while (buffer != NULL) {
        buffer_end = buffer->address + wave_buffer_size;
        if (buffer->address > address) {
            break;
        } else if (end <= buffer_end) {
            buffer->last_frame = sound_frame;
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
    buffer->last_frame = sound_frame;
    request = &wave_requests[wave_reads++];
    request->hdr.pri = OS_MESG_PRI_NORMAL;
    request->hdr.retQueue = &wave_queue;
    request->devAddr = address;
    request->dramAddr = found;
    request->size = wave_buffer_size;
    osEPiStartDma(handle, request, OS_READ);
    return osVirtualToPhysical(found) + odd;
}

/*
 * @routine 800714D8 WaveReaderMake
 * WHAT IT DOES: Tells the synthesizer how a voice reads its wave.
 * HOW: All voices share one reader, which is set up at the first call.
 * Entry: where the reader's address goes. Exit: the reading routine.
 */
ReadWave WaveReaderMake(Reader **reader) {
    if (!wave_reader.ready) {
        wave_reader.used = NULL;
        wave_reader.available = wave_buffers;
        wave_reader.ready = 1;
    }
    *reader = &wave_reader;
    return WaveRead;
}

/*
 * @routine 80071518 WaveReaderTidy
 * WHAT IT DOES: Tidies the read buffers before a new frame of sound.
 * HOW: Takes the messages of the last frame's reads, without waiting for any
 *   that is not done, and frees each buffer that the last two frames did not
 *   use.
 * Entry: nothing. Exit: nothing; the frame counter is one on.
 */
void WaveReaderTidy(void) {
    u32 i;
    OSIoMesg *request;
    ReadBuffer *buffer;
    ReadBuffer *next;

    for (i = 0; i < wave_reads; i++) {
        osRecvMesg(&wave_queue, (OSMesg *)&request, OS_MESG_NOBLOCK);
    }
    buffer = wave_reader.used;
    while (buffer != NULL) {
        next = buffer->next;
        if (buffer->last_frame + READER_FRAMES < sound_frame) {
            if (wave_reader.used == buffer) {
                wave_reader.used = next;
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
    sound_frame++;
}
