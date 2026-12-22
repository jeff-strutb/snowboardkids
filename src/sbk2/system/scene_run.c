/* The scenes' round of a frame, and the loads a scene or a task waits for. */
#include "sbk2.h"

enum { SCENES = 16, TASK_KINDS = 8 };
enum { STATE_FREED = 4 };        /* a scene that has ended, while its memory may still be drawn from */

#define FRAME_BITS 0xFFFFFFF     /* the count of frames goes round at these */

extern s32 frame_made;       /* the frame being made */
extern s32 frame_drawn;       /* the frame drawn last */
extern Scene scene_pool[SCENES];
extern Scene scene_list;     /* the list's head: its next is the first scene */
extern Scene *scene_free;    /* the free ones */
extern Scene *scene_now;    /* the scene being run */
extern Task *task_now;     /* the task being run */

void *RomLoadPlain(void *rom, void *rom_end);
void *RomLoadPacked(void *rom, void *rom_end, s32 size);
void *RomLoadPackedInto(void *rom, void *rom_end, s32 size, void *to);
void TaskRunAll(void);
s32 TaskAnyLeft(void);
void TaskEndAll(void);
void *BlockRelease(void *block);
s32 BlockIsLoading(void *block);
u32 BlockLoadOrder(void *block);

/*
 * @routine 800692F0 SceneListReset
 * WHAT IT DOES: Gets the list of scenes ready when the game starts.
 * HOW: Empties the list, clears the 16 scenes and strings them on the free list.
 * Entry: nothing. Exit: the list, the free ones, no scene and no task running.
 */
void SceneListReset(void) {
    s32 i;
    s32 j;

    scene_list.next = NULL;
    scene_list.prev = NULL;
    scene_now = NULL;
    task_now = NULL;
    scene_free = NULL;
    for (i = 0; i < SCENES; i++) {
        scene_pool[i].load = NULL;
        scene_pool[i].work = NULL;
        scene_pool[i].tasks = NULL;
        scene_pool[i].free = NULL;
        scene_pool[i].pool = NULL;
        scene_pool[i].pool_size = 0;
        for (j = 0; j < TASK_KINDS; j++) {
            scene_pool[i].budget[j] = 0;
        }
        scene_pool[i].next_free = scene_free;
        scene_free = &scene_pool[i];
    }
}

/*
 * @routine 80069530 SceneRunAll
 * WHAT IT DOES: Runs all scenes for one frame.
 * HOW: First every new one is set going. Then down the list: a running one does its own routine, again if it asks for it,
 *   and its tasks. One that ends waits for its children, lets its tasks end and gives its memory back; it is taken off
 *   the list, and its last routine called, when the frame it ended in has been drawn. One that waits for a load goes on
 *   when that is there.
 * Entry: nothing. Exit: scene_now is NULL.
 */
void SceneRunAll(void) {
    scene_now = scene_list.next;
    while (scene_now != NULL) {
        if (scene_now->state == STATE_NEW) {
            scene_now->state = STATE_RUN;
        }
        scene_now = scene_now->next;
    }
    scene_now = scene_list.next;
    while (scene_now != NULL) {
        switch (scene_now->state) {
        case STATE_NEW:
            break;
        case STATE_RUN:
            do {
                scene_now->again = 0;
                scene_now->update();
            } while (scene_now->again != 0 && scene_now->state == STATE_RUN);
            if (scene_now->state == STATE_RUN) {
                TaskRunAll();
            }
            break;
        case STATE_END:
            if (scene_now->children == 0) {
                TaskEndAll();
                TaskRunAll();
                if (TaskAnyLeft() == 0) {
                    scene_now->pool = BlockRelease(scene_now->pool);
                    scene_now->work = BlockRelease(scene_now->work);
                    scene_now->ended_at = frame_made;
                    scene_now->state = STATE_FREED;
                }
            }
            break;
        case STATE_FREED:
            if (scene_now->ended_at > 0 && ((frame_drawn - scene_now->ended_at) & FRAME_BITS) < 0x8000000) {
                scene_now->ended_at = -1;
            }
            if (scene_now->ended_at <= 0) {
                if (scene_now->on_end != NULL) {
                    scene_now->on_end();
                }
                if (scene_now->parent != NULL) {
                    scene_now->parent->children--;
                }
                if (scene_now->next != NULL) {
                    scene_now->next->prev = scene_now->prev;
                }
                scene_now->prev->next = scene_now->next;
                scene_now->next_free = scene_free;
                scene_free = scene_now;
            }
            break;
        case STATE_LOAD:
            if (BlockIsLoading(scene_now->load) == 0) {
                scene_now->state = STATE_RUN;
            }
            break;
        }
        scene_now = scene_now->next;
    }
}

/*
 * @routine 800698DC SceneMark
 * WHAT IT DOES: Tells the mark of the running scene that SceneSetMark sets.
 * HOW: Reads it.
 * Entry: nothing. Exit: the mark.
 */
u8 SceneMark(void) {
    return scene_now->mark;
}

/*
 * @routine 80069E3C LoadPlain
 * WHAT IT DOES: Loads a piece of the ROM as it stands, for the running task or, outside of one, for the running scene.
 * HOW: Asks for the load. If it is not there at once, the task or scene waits; with several loads for the latest one.
 * Entry: the piece's start and end in the ROM. Exit: the memory it goes to.
 */
void *LoadPlain(void *rom, void *rom_end) {
    void *block;

    if (task_now == NULL) {
        block = RomLoadPlain(rom, rom_end);
        if (BlockIsLoading(block) != 0) {
            if (scene_now->state != STATE_LOAD) {
                scene_now->load_order = BlockLoadOrder(block);
                scene_now->load = block;
                scene_now->state = STATE_LOAD;
            } else if (scene_now->load_order < BlockLoadOrder(block)) {
                scene_now->load_order = BlockLoadOrder(block);
                scene_now->load = block;
            }
        }
    } else {
        block = RomLoadPlain(rom, rom_end);
        if (BlockIsLoading(block) != 0) {
            if (task_now->state != STATE_LOAD && task_now->state != STATE_LOAD_THEN_END) {
                task_now->load_order = BlockLoadOrder(block);
                task_now->load = block;
                task_now->state = STATE_LOAD;
            } else if (task_now->load_order < BlockLoadOrder(block)) {
                task_now->load_order = BlockLoadOrder(block);
                task_now->load = block;
            }
        }
        task_now->waits = 1;
    }
    return block;
}

/*
 * @routine 80069F94 LoadPacked
 * WHAT IT DOES: Loads and unpacks a piece of the ROM, for the running task or, outside of one, for the running scene.
 * HOW: As LoadPlain, with a packed piece.
 * Entry: the piece's start and end in the ROM, its size once unpacked. Exit: the memory it goes to.
 */
void *LoadPacked(void *rom, void *rom_end, s32 size) {
    void *block;

    if (task_now == NULL) {
        block = RomLoadPacked(rom, rom_end, size);
        if (BlockIsLoading(block) != 0) {
            if (scene_now->state != STATE_LOAD) {
                scene_now->load_order = BlockLoadOrder(block);
                scene_now->load = block;
                scene_now->state = STATE_LOAD;
            } else if (scene_now->load_order < BlockLoadOrder(block)) {
                scene_now->load_order = BlockLoadOrder(block);
                scene_now->load = block;
            }
        }
    } else {
        block = RomLoadPacked(rom, rom_end, size);
        if (BlockIsLoading(block) != 0) {
            if (task_now->state != STATE_LOAD && task_now->state != STATE_LOAD_THEN_END) {
                task_now->load_order = BlockLoadOrder(block);
                task_now->load = block;
                task_now->state = STATE_LOAD;
            } else if (task_now->load_order < BlockLoadOrder(block)) {
                task_now->load_order = BlockLoadOrder(block);
                task_now->load = block;
            }
        }
        task_now->waits = 1;
    }
    return block;
}

/*
 * @routine 8006A0EC LoadPackedInto
 * WHAT IT DOES: Loads and unpacks a piece of the ROM into memory the running task has already.
 * HOW: As LoadPacked, with the block given. Outside of a task it does nothing.
 * Entry: the piece's start and end in the ROM, its size once unpacked, the block. Exit: the block.
 */
void *LoadPackedInto(void *rom, void *rom_end, s32 size, void *block) {
    if (task_now != NULL) {
        block = RomLoadPackedInto(rom, rom_end, size, block);
        if (BlockIsLoading(block) != 0) {
            if (task_now->state != STATE_LOAD && task_now->state != STATE_LOAD_THEN_END) {
                task_now->load_order = BlockLoadOrder(block);
                task_now->load = block;
                task_now->state = STATE_LOAD;
            } else if (task_now->load_order < BlockLoadOrder(block)) {
                task_now->load_order = BlockLoadOrder(block);
                task_now->load = block;
            }
        }
        task_now->waits = 1;
    }
    return block;
}
