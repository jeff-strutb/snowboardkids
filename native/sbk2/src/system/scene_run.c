/* The scenes' round of a frame, and the loads a scene or a task waits for. */
#define SBK_RAW_NAMES
#include "sbk2.h"

enum { SCENES = 16, TASK_KINDS = 8 };
enum { STATE_FREED = 4 };        /* a scene that has ended, while a picture may still be drawn from it */

extern Scene scene_pool[SCENES];
extern Scene scene_list;     /* the list's head: its next is the first scene */
extern Scene *scene_free;    /* the free ones */
extern Scene *scene_now;    /* the scene being run */
extern Task *task_now;     /* the task being run */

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
 * WHAT IT DOES: Runs all scenes for one tick.
 * HOW: Down the list: a running one does its own routine, again if it asks for it, and its tasks. The rest goes by whole
 *   steps, as it did when a step was one frame, so that a scene's first routine always runs in the first tick of a step.
 *   First every new one is set going. One that ends waits for its children, lets its tasks end and gives its memory back;
 *   in the next step it is taken off the list and its last routine called. One that waits for a load runs from the second
 *   step after the one it asked in.
 * Entry: nothing. Exit: scene_now is NULL.
 */
void SceneRunAll(void) {
    if (TickWhole()) {
        for (scene_now = scene_list.next; scene_now != NULL; scene_now = scene_now->next) {
            if (scene_now->state == STATE_NEW) {
                scene_now->state = STATE_RUN;
            }
        }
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
                if (TickWhole() && TaskAnyLeft() == 0) {
                    scene_now->pool = BlockRelease(scene_now->pool);
                    scene_now->work = BlockRelease(scene_now->work);
                    scene_now->state = STATE_FREED;
                }
            }
            break;
        case STATE_FREED:
            if (TickWhole()) {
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
            if (TickWhole()) {
                scene_now->loading = FALSE;
            }
            if (TickLast() && !scene_now->loading) {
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

/* the running task or, outside of one, the running scene has asked for a file: it waits a step */
static void LoadWait(void) {
    if (task_now == NULL) {
        scene_now->loading = TRUE;
        scene_now->state = STATE_LOAD;
    } else {
        task_now->loading = TRUE;
        if (task_now->state != STATE_LOAD_THEN_END) {
            task_now->state = STATE_LOAD;
        }
    }
}

/*
 * @routine 80069E3C LoadPlain
 * @routine 80069F94 LoadPacked
 * WHAT IT DOES: Loads a file, for the running task or, outside of one, for the running scene.
 * HOW: Its record is there at once. A file that nobody held was on its way for a while in the original, and what asked for
 *   it did not run on before it was there: the task or scene still waits a step, so that things come in the same order.
 * Entry: which file. Exit: its record, which nobody writes to; BlockFree gives it back.
 */
void *LoadPacked(s32 file) {
    const void *record;
    s32 held;

    record = FileHold(file, &held);
    if (!held) {
        LoadWait();
    }
    return (void *)record;
}

void *LoadPlain(s32 file) {
    return LoadPacked(file);
}

/*
 * @routine 8006A0EC LoadPackedInto
 * WHAT IT DOES: Gives the running task a file in place of the one it had from here before.
 * HOW: The original unpacked it into memory the task had already. Nobody is counted as holding it, and the task waits
 *   every time.
 * Entry: which file. Exit: its record.
 */
const void *LoadPackedInto(s32 file) {
    if (task_now != NULL) {
        LoadWait();
    }
    return FileRecord(file);
}
