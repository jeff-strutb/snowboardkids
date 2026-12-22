/* The draw queue: while the objects run they leave a note of what to draw, and
 * the notes are worked off when the picture is put together. The notes come out
 * of a small heap that is empty again each frame. */
#include "sbk.h"

#define SLOT_NOTES 0
#define NOTES_SIZE 0x4000
#define LIST_START 0x5B8        /* where the display list begins in a frame's record */
#define LIST_FULL 0x14180       /* bytes of it after which no more is drawn */

typedef struct DrawNote {
    struct DrawNote *next;
    void (*draw)(void *);
    void *arg;
} DrawNote; /* 0xC */

extern s16 loaded_blocks[64];      /* the numbers of the loaded data blocks */
extern s32 *draw_queue_next;         /* the first free word of the heap */
extern Gfx *gfx_next;         /* the end of the display list being built */
extern u8 *frame_work;          /* the record of the frame being built */

s32 MemoryTake(u32 size);
s32 *MemoryAddress(s32 block);

/*
 * @routine 80048338 DrawQueueInit
 * WHAT IT DOES: Sets the notes' heap aside, when the game starts.
 * HOW: 16 KB, in data slot 0.
 * Entry: nothing. Exit: loaded_blocks[0].
 */
void DrawQueueInit(void) {
    loaded_blocks[SLOT_NOTES] = MemoryTake(NOTES_SIZE);
}

/*
 * @routine 8004835C DrawQueueEmpty
 * WHAT IT DOES: Empties the notes' heap, once a frame.
 * HOW: Its next free word is its first.
 * Entry: nothing. Exit: draw_queue_next.
 */
void DrawQueueEmpty(void) {
    draw_queue_next = MemoryAddress(loaded_blocks[SLOT_NOTES]);
}

/*
 * @routine 80048388 DrawQueueAlloc
 * WHAT IT DOES: Takes room from the notes' heap.
 * HOW: Rounds up to whole words; nothing is ever given back but by emptying it.
 * Entry: the bytes wanted. Exit: the room, or NULL when it is full.
 */
s32 *DrawQueueAlloc(u32 size) {
    u32 bytes;
    u32 used;
    s32 *start;
    s32 *base;

    start = draw_queue_next;
    base = MemoryAddress(loaded_blocks[SLOT_NOTES]);
    bytes = (size + 3) / 4 * 4;
    used = (u32)draw_queue_next + bytes - (u32)base;
    if (used > NOTES_SIZE) {
        return NULL;
    }
    draw_queue_next = (s32 *)((u32)draw_queue_next + bytes);
    return start;
}

/*
 * @routine 800483FC DrawQueueAdd
 * WHAT IT DOES: Notes something to be drawn this frame.
 * HOW: Puts the note in front of its list, so the last one noted is drawn
 *   first. Without room it is left out.
 * Entry: the list, the routine that draws, what it is given. Exit: nothing.
 */
void DrawQueueAdd(DrawNote **list, void (*draw)(void *), void *arg) {
    DrawNote *note;

    note = (DrawNote *)DrawQueueAlloc(sizeof(DrawNote));
    if (note != NULL) {
        note->next = *list;
        note->draw = draw;
        note->arg = arg;
        *list = note;
    }
}

/*
 * @routine 8004845C DrawQueueRun
 * WHAT IT DOES: Draws everything on a list of notes.
 * HOW: Calls each note's routine, and stops early when the display list is
 *   nearly full.
 * Entry: the list. Exit: nothing.
 */
void DrawQueueRun(DrawNote **list) {
    DrawNote *note;

    note = *list;
    while (note != NULL) {
        if ((u32)gfx_next - (u32)frame_work - LIST_START > LIST_FULL) {
            return;
        }
        note->draw(note->arg);
        note = note->next;
    }
}
