/* Loading from the cartridge: a thread of its own copies files into memory
 * blocks and unpacks them; overlays are loaded on the spot. */
#include "sbk2.h"

#define JOBS 0x5C
#define PIECE 0x1000 /* bytes copied at a time */
#define THREAD_ID 7
#define THREAD_PRIORITY 1
#define STACK_SIZE 0x180

/* how a file is loaded */
enum {
    LOAD_RAW = 0,
    LOAD_PACKED = 1,
    LOAD_PACKED_INTO = 2 /* into a block the caller has; not counted */
};

typedef struct {
    /* 0x00 */ u8 *from;
    /* 0x04 */ u8 *to;
    /* 0x08 */ u32 kind;
    /* 0x0C */ u32 size;  /* once unpacked */
    /* 0x10 */ u8 *block;
} LoadJob; /* 0x14 */

extern s32 rom_loads_left;         /* loads under way */
extern OSThread rom_load_thread;    /* the thread */
extern u8 rom_loads_stack[STACK_SIZE];
extern OSMesgQueue rom_load_jobs; /* its jobs */
extern OSMesg *rom_loads_buffer;
extern OSMesgQueue rom_loads_copy_done; /* the end of the thread's copying */
extern OSMesg rom_loads_copy_buffer[1];
extern OSMesgQueue overlay_copy_done; /* the end of an overlay's copying */
extern OSMesg overlay_copy_buffer[1];
extern OSMesgQueue cartridge_commands; /* the cartridge manager's commands */
extern OSMesg cartridge_commands_buffer[0xC8];
extern s32 rom_load_next_job;         /* the next free job */
extern LoadJob *rom_load_job_list;
extern s32 rom_load_age;         /* files loaded so far, the age given to a block */
extern u8 *rom_load_packed;         /* where packed files are read to */

void osInvalICache(void *address, s32 bytes);
void osCreatePiManager(OSPri priority, OSMesgQueue *commands, OSMesg *messages, s32 count);
s32 osPiStartDma(OSIoMesg *io, s32 priority, s32 direction, u32 rom, void *to, u32 size, OSMesgQueue *done);

void *BlockGet(void *owner, s32 size, u8 *found);
void BlockSetLoading(void *block);
void BlockSetLoaded(void *block);
void BlockSetLoadOrder(void *block, s32 age);

void RomLoadsThread(void *arg);

/*
 * @routine 8003B5A0 RomLoadsInit
 * WHAT IT DOES: Sets loading from the cartridge up.
 * HOW: Takes the memory for the jobs and for packed files, starts the library's cartridge manager and
 *      the thread that loads.
 * Entry: nothing. Exit: nothing.
 */
void RomLoadsInit(void) {
    u8 found;

    rom_load_next_job = 0;
    rom_load_age = 0;
    rom_loads_buffer = BlockGet(NULL, 0x5A * sizeof(OSMesg), &found);
    rom_load_job_list = BlockGet(NULL, JOBS * sizeof(LoadJob), &found);
    rom_load_packed = BlockGet(NULL, PIECE, &found);
    osCreatePiManager(0x96, &cartridge_commands, cartridge_commands_buffer, 0xC8);
    osCreateMesgQueue(&rom_loads_copy_done, rom_loads_copy_buffer, 1);
    osCreateMesgQueue(&overlay_copy_done, overlay_copy_buffer, 1);
    osCreateMesgQueue(&rom_load_jobs, rom_loads_buffer, 0x5A);
    osCreateThread(&rom_load_thread, THREAD_ID, RomLoadsThread, NULL, rom_loads_stack + STACK_SIZE, THREAD_PRIORITY);
    osStartThread(&rom_load_thread);
}

/*
 * @routine 8003B6B4 RomLoadsThread
 * WHAT IT DOES: The thread that loads files: waits for a job and does it.
 * HOW: Copies 4096 bytes at a time. A plain file goes straight to its block. A packed one is a row of
 *      two-byte codes: 0 and a byte stand for that byte, anything else for a run to repeat, its length in
 *      the top four bits and how far back it lies in the other twelve. It ends when the block is full.
 *      Then the block is let go and, unless it was the caller's own, the load no longer counts as
 *      under way.
 * Entry: arg, unused. Exit: never.
 */
void RomLoadsThread(void *arg) {
    OSIoMesg io;
    LoadJob *job;
    OSMesg done;
    u32 left;
    u8 *from;
    u8 *to;
    s32 piece;
    s32 out;
    s32 i;
    s32 j;
    s32 count;
    s32 back;
    u8 code;

    while (1) {
        osRecvMesg(&rom_load_jobs, (OSMesg *)&job, OS_MESG_BLOCK);
        out = 0;
        if (job->kind == LOAD_RAW) {
            left = job->size;
            osInvalDCache(job->block, left);
            from = job->from;
            to = job->block;
            while (left != 0) {
                if (left > PIECE) {
                    piece = PIECE;
                } else {
                    piece = left;
                }
                osPiStartDma(&io, OS_MESG_PRI_NORMAL, 0, (u32)from, to, piece, &rom_loads_copy_done);
                osRecvMesg(&rom_loads_copy_done, &done, OS_MESG_BLOCK);
                from += piece;
                left -= piece;
                to += piece;
            }
        } else {
            left = job->to - job->from;
            from = job->from;
            to = job->block;
            while (left != 0) {
                osInvalDCache(rom_load_packed, PIECE);
                if (left > PIECE) {
                    piece = PIECE;
                } else {
                    piece = left;
                }
                osPiStartDma(&io, OS_MESG_PRI_NORMAL, 0, (u32)from, rom_load_packed, piece, &rom_loads_copy_done);
                osRecvMesg(&rom_loads_copy_done, &done, OS_MESG_BLOCK);
                for (i = 0; i < piece; i += 2) {
                    code = *&rom_load_packed[i];
                    if (code == 0) {
                        to[out] = *&rom_load_packed[i + 1];
                        out++;
                    } else {
                        back = code & 0xF;
                        back <<= 8;
                        back |= *&rom_load_packed[i + 1];
                        count = code >> 4;
                        for (j = 0; j < count; j++) {
                            to[out] = to[out - back];
                            out++;
                        }
                    }
                    if (out >= job->size) {
                        goto unpacked;
                    }
                }
                left -= piece;
                from += piece;
            }
        }
    unpacked:
        BlockSetLoaded(job->block);
        if (job->kind < LOAD_PACKED_INTO) {
            rom_loads_left--;
        }
    }
}

/*
 * @routine 8003B8F0 RomLoadPlain
 * WHAT IT DOES: Gives a plain file from the cartridge and has it loaded if it is not in memory.
 * HOW: The block goes by the file's place in the cartridge; if it is new it is held until the thread
 *      has filled it.
 * Entry: the file's start and end in the cartridge. Exit: its block, perhaps not filled yet.
 */
void *RomLoadPlain(u8 *from, u8 *to) {
    u8 found;
    void *block;

    rom_load_job_list[rom_load_next_job].size = to - from;
    block = BlockGet(from, to - from, &found);
    rom_load_job_list[rom_load_next_job].block = block;
    if (found == 0) {
        BlockSetLoading(block);
        rom_load_job_list[rom_load_next_job].from = from;
        rom_load_job_list[rom_load_next_job].to = to;
        rom_load_job_list[rom_load_next_job].kind = LOAD_RAW;
        rom_loads_left++;
        osSendMesg(&rom_load_jobs, &rom_load_job_list[rom_load_next_job], OS_MESG_BLOCK);
        rom_load_next_job++;
        if (rom_load_next_job >= JOBS) {
            rom_load_next_job = 0;
        }
        rom_load_age++;
        BlockSetLoadOrder(block, rom_load_age);
    }
    return block;
}

/*
 * @routine 8003BA24 RomLoadPacked
 * WHAT IT DOES: Gives a packed file from the cartridge and has it loaded if it is not in memory.
 * HOW: As RomLoadPlain; the block has the size of the file once unpacked.
 * Entry: the file's start and end in the cartridge, its size unpacked. Exit: its block, perhaps not
 *        filled yet.
 */
void *RomLoadPacked(u8 *from, u8 *to, s32 size) {
    u8 found;
    void *block;

    rom_load_job_list[rom_load_next_job].size = size;
    block = BlockGet(from, size, &found);
    rom_load_job_list[rom_load_next_job].block = block;
    if (found == 0) {
        BlockSetLoading(block);
        rom_load_job_list[rom_load_next_job].from = from;
        rom_load_job_list[rom_load_next_job].to = to;
        rom_load_job_list[rom_load_next_job].kind = LOAD_PACKED;
        rom_loads_left++;
        osSendMesg(&rom_load_jobs, &rom_load_job_list[rom_load_next_job], OS_MESG_BLOCK);
        rom_load_next_job++;
        if (rom_load_next_job >= JOBS) {
            rom_load_next_job = 0;
        }
        rom_load_age++;
        BlockSetLoadOrder(block, rom_load_age);
    }
    return block;
}

/*
 * @routine 8003BB5C RomLoadsLeft
 * WHAT IT DOES: Says how many files are still being loaded.
 * HOW: Those loaded into a block of the caller's are not counted.
 * Entry: nothing. Exit: the count.
 */
s32 RomLoadsLeft(void) {
    return rom_loads_left;
}

/*
 * @routine 8003BB68 RomLoadPackedInto
 * WHAT IT DOES: Has a packed file loaded into a block the caller has.
 * HOW: The block is held until the thread has filled it.
 * Entry: the file's start and end in the cartridge, its size unpacked, the block. Exit: the block.
 */
void *RomLoadPackedInto(u8 *from, u8 *to, s32 size, void *block) {
    rom_load_job_list[rom_load_next_job].size = size;
    rom_load_job_list[rom_load_next_job].block = block;
    BlockSetLoading(block);
    rom_load_job_list[rom_load_next_job].from = from;
    rom_load_job_list[rom_load_next_job].to = to;
    rom_load_job_list[rom_load_next_job].kind = LOAD_PACKED_INTO;
    osSendMesg(&rom_load_jobs, &rom_load_job_list[rom_load_next_job], OS_MESG_BLOCK);
    rom_load_next_job++;
    if (rom_load_next_job >= JOBS) {
        rom_load_next_job = 0;
    }
    rom_load_age++;
    BlockSetLoadOrder(block, rom_load_age);
    return block;
}

/*
 * @routine 8003BC58 RomLoadsEmpty
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty.
 * Entry: nothing. Exit: nothing.
 */
void RomLoadsEmpty(void) {
}

/*
 * @routine 8003BC60 RomLoadOverlay
 * WHAT IT DOES: Loads an overlay and waits for it.
 * HOW: Clears its variables, drops what the caches hold of its code and data, and copies it 4096 bytes at
 *      a time.
 * Entry: its start and end in the cartridge, where it goes, and the starts and ends of its code, its data
 *        and its cleared variables. Exit: nothing.
 */
void RomLoadOverlay(u8 *from, u8 *from_end, u8 *to, u8 *code, u8 *code_end, u8 *data, u8 *data_end, u8 *bss,
                   u8 *bss_end) {
    OSIoMesg io;
    OSMesg done;
    u8 *rom;
    u8 *dest;
    u32 left;
    u32 piece;

    if (bss_end != bss) {
        bzero(bss, bss_end - bss);
    }
    osInvalICache(code, code_end - code);
    osInvalDCache(data, data_end - data);
    left = from_end - from;
    rom = from;
    dest = to;
    while (left != 0) {
        if (left > PIECE) {
            piece = PIECE;
        } else {
            piece = left;
        }
        osPiStartDma(&io, OS_MESG_PRI_NORMAL, 0, (u32)rom, dest, piece, &overlay_copy_done);
        osRecvMesg(&overlay_copy_done, &done, OS_MESG_BLOCK);
        rom += piece;
        left -= piece;
        dest += piece;
    }
}
