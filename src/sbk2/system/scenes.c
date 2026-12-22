/* The scenes and their tasks: the lists that run everything in the game, and
 * the memory they hold. A scene runs its own routine and then its tasks, each
 * in order of priority. */
#include "sbk2.h"

extern Scene scene_list;  /* the list's head: its next is the first scene */
extern Scene *scene_free; /* the free ones */
extern Scene *scene_now; /* the scene being run */
extern Task *task_now;  /* the task being run */

void *BlockGet(s32 owner, s32 size, s32 *found);
void *BlockRelease(void *block);
s32 BlockIsLoading(void *block);

/*
 * @routine 800693C4 SceneStart
 * WHAT IT DOES: Makes a scene that has no parent.
 * HOW: Takes one off the free list and links it in before the first scene with a higher number.
 * Entry: its routine, its priority. Exit: nothing.
 */
void SceneStart(void (*update)(void), u8 priority) {
    Scene *s;
    Scene *at;

    s = scene_free;
    scene_free = s->next_free;
    for (at = &scene_list; at->next != NULL; at = at->next) {
        if (priority < at->next->priority) {
            break;
        }
    }
    s->prev = at;
    s->next = at->next;
    at->next = s;
    if (s->next != NULL) {
        s->next->prev = s;
    }
    s->mark = 0;
    s->update = update;
    s->state = STATE_NEW;
    s->priority = priority;
    s->work = NULL;
    s->tasks = NULL;
    s->free = NULL;
    s->pool = NULL;
    s->pool_size = 0;
    s->ended_at = -1;
    s->load_order = 0;
    s->parent = NULL;
    s->children = 0;
    s->result = 0;
}

/*
 * @routine 80069470 SceneStartChild
 * WHAT IT DOES: Makes a scene as a child of the running one, which can wait for its result.
 * HOW: As SceneStart, then counts it with its parent.
 * Entry: its routine, its priority. Exit: nothing.
 */
void SceneStartChild(void (*update)(void), u8 priority) {
    Scene *s;
    Scene *at;

    s = scene_free;
    scene_free = s->next_free;
    for (at = &scene_list; at->next != NULL; at = at->next) {
        if (priority < at->next->priority) {
            break;
        }
    }
    s->prev = at;
    s->next = at->next;
    at->next = s;
    if (s->next != NULL) {
        s->next->prev = s;
    }
    s->mark = 0;
    s->state = STATE_NEW;
    s->priority = priority;
    s->update = update;
    s->work = NULL;
    s->tasks = NULL;
    s->free = NULL;
    s->pool = NULL;
    s->pool_size = 0;
    s->ended_at = -1;
    s->load_order = 0;
    s->children = 0;
    s->result = 0;
    s->parent = scene_now;
    s->parent->children++;
}

/*
 * @routine 800697CC SceneEnd
 * WHAT IT DOES: Ends the running scene.
 * HOW: Marks it; it is taken off the list once its tasks and children are gone.
 * Entry: what to call when its memory is free again, or NULL. Exit: nothing.
 */
void SceneEnd(void (*on_end)(void)) {
    if (scene_now != NULL) {
        scene_now->state = STATE_END;
        scene_now->on_end = on_end;
    }
}

/*
 * @routine 800697F4 SceneSetResult
 * WHAT IT DOES: Tells the running scene's parent how it went.
 * HOW: Stores it with the parent, if there is one.
 * Entry: the result. Exit: nothing.
 */
void SceneSetResult(s16 result) {
    if (scene_now->parent != NULL) {
        scene_now->parent->result = result;
    }
}

/*
 * @routine 80069810 SceneTakeResult
 * WHAT IT DOES: Takes the result a child scene left.
 * HOW: Reads it and clears it.
 * Entry: nothing. Exit: the result, 0 when there is none yet.
 */
s16 SceneTakeResult(void) {
    s16 result;

    result = scene_now->result;
    scene_now->result = 0;
    return result;
}

/*
 * @routine 8006982C SceneSetStep
 * WHAT IT DOES: Changes what the running scene does from the next frame on.
 * HOW: Sets its update.
 * Entry: the routine. Exit: nothing.
 */
void SceneSetStep(void (*update)(void)) {
    scene_now->update = update;
}

/*
 * @routine 8006983C SceneRunStep
 * WHAT IT DOES: Changes what the running scene does and runs that in this frame too.
 * HOW: Sets its update and asks for another run.
 * Entry: the routine. Exit: nothing.
 */
void SceneRunStep(void (*update)(void)) {
    scene_now->update = update;
    scene_now->again = 1;
}

/*
 * @routine 80069854 SceneGetMemory
 * WHAT IT DOES: Gives the running scene its own memory.
 * HOW: Allocates it and clears it.
 * Entry: its size. Exit: the memory.
 */
void *SceneGetMemory(u32 size) {
    s32 found;
    u8 *p;
    u32 i;

    p = scene_now->work = BlockGet(0, size, &found);
    for (i = 0; i < size; i++) {
        p[i] = 0;
    }
    return scene_now->work;
}

/*
 * @routine 800698BC SceneMemory
 * WHAT IT DOES: Finds the running scene's own memory.
 * HOW: Reads it from the scene.
 * Entry: nothing. Exit: the memory.
 */
void *SceneMemory(void) {
    return scene_now->work;
}

/*
 * @routine 800698CC SceneSetMark
 * WHAT IT DOES: Sets a mark on the running scene; what it is for is not known.
 * HOW: Stores it.
 * Entry: the mark. Exit: nothing.
 */
void SceneSetMark(u8 mark) {
    scene_now->mark = mark;
}

/*
 * @routine 800698EC SceneMakeTasks
 * WHAT IT DOES: Gives the running scene its tasks: how many it may have of each of the eight kinds.
 * HOW: Allocates one pool for all of them and strings it on the free list.
 * Entry: the eight counts. Exit: nothing.
 */
void SceneMakeTasks(s32 kind0, s32 kind1, s32 kind2, s32 kind3, s32 kind4, s32 kind5, s32 kind6, s32 kind7) {
    s32 found;
    s16 i;

    scene_now->pool_size = kind7 + (kind6 + (kind5 + (kind4 + (kind3 + (kind2 + (kind0 + kind1))))));
    scene_now->budget[0] = kind0;
    scene_now->budget[1] = kind1;
    scene_now->budget[2] = kind2;
    scene_now->budget[3] = kind3;
    scene_now->budget[4] = kind4;
    scene_now->budget[5] = kind5;
    scene_now->budget[6] = kind6;
    scene_now->budget[7] = kind7;
    scene_now->pool = BlockGet(0, scene_now->pool_size * sizeof(Task), &found);
    scene_now->tasks = NULL;
    scene_now->free = NULL;
    for (i = 0; i < scene_now->pool_size; i++) {
        scene_now->pool[i].next_free = scene_now->free;
        scene_now->free = &scene_now->pool[i];
    }
}

/*
 * @routine 800699F4 TaskStart
 * WHAT IT DOES: Makes a task in the running scene.
 * HOW: Pays for it from the budget of its kind, takes one off the free list and links it in before the first one with a higher number.
 * Entry: its routine, its kind, its id, its priority. Exit: its work, or NULL when the budget is spent.
 */
void *TaskStart(void (*update)(void *), u8 kind, u8 id, u8 priority) {
    Task *t;
    Task *at;

    if (scene_now != NULL && scene_now->budget[kind] != 0) {
        scene_now->budget[kind]--;
        t = scene_now->free;
        scene_now->free = t->next_free;
        if (scene_now->tasks == NULL) {
            t->next = NULL;
            t->prev = NULL;
            scene_now->tasks = t;
        } else if (priority < scene_now->tasks->priority) {
            t->next = scene_now->tasks;
            t->prev = NULL;
            t->next->prev = t;
            scene_now->tasks = t;
        } else {
            at = scene_now->tasks;
            while (at->next != NULL) {
                if (priority < at->next->priority) {
                    break;
                }
                at = at->next;
            }
            t->next = at->next;
            t->prev = at;
            at->next = t;
            if (t->next != NULL) {
                t->next->prev = t;
            }
        }
        t->kind = kind;
        t->id = id;
        t->priority = priority;
        t->update = update;
        t->on_end = NULL;
        t->state = STATE_RUN;
        t->waits = 0;
        t->load_order = 0;
        return t->work;
    }
    return NULL;
}

/*
 * @routine 80069AEC TaskRoom
 * WHAT IT DOES: Tells how many more tasks of a kind the running scene may have.
 * HOW: Reads the budget.
 * Entry: the kind. Exit: how many.
 */
s16 TaskRoom(s32 kind) {
    return scene_now->budget[kind];
}

/*
 * @routine 80069B04 TaskRunAll
 * WHAT IT DOES: Runs the tasks of the running scene once.
 * HOW: Goes down the list: a running task is called, again if it asks for it; an ended one is called for the last time, unlinked and given back; one that waits for a load goes on when it is there.
 * Entry: nothing. Exit: nothing.
 */
void TaskRunAll(void) {
    task_now = scene_now->tasks;
    while (task_now != NULL) {
        switch (task_now->state) {
        case STATE_NEW:
            break;
        case STATE_RUN:
            do {
                task_now->again = 0;
                task_now->update(task_now->work);
            } while (task_now->again != 0 && task_now->state == STATE_RUN);
            break;
        case STATE_END:
            if (task_now->on_end != NULL) {
                task_now->on_end(task_now->work);
            }
            if (task_now->prev == NULL) {
                scene_now->tasks = task_now->next;
            } else {
                task_now->prev->next = task_now->next;
            }
            if (task_now->next != NULL) {
                task_now->next->prev = task_now->prev;
            }
            task_now->next_free = scene_now->free;
            scene_now->free = task_now;
            scene_now->budget[task_now->kind]++;
            break;
        case STATE_LOAD:
            if (BlockIsLoading(task_now->load) == 0) {
                task_now->state = STATE_RUN;
            }
            break;
        case STATE_LOAD_THEN_END:
            if (BlockIsLoading(task_now->load) == 0) {
                task_now->state = STATE_END;
            }
            break;
        }
        task_now = task_now->next;
    }
}

/*
 * @routine 80069CC0 TaskSetStep
 * WHAT IT DOES: Changes what the running task does from the next frame on.
 * HOW: Sets its update.
 * Entry: the routine. Exit: nothing.
 */
void TaskSetStep(void (*update)(void *)) {
    task_now->update = update;
}

/*
 * @routine 80069CD0 TaskRunStep
 * WHAT IT DOES: Changes what the running task does and runs that in this frame too.
 * HOW: Sets its update and asks for another run.
 * Entry: the routine. Exit: nothing.
 */
void TaskRunStep(void (*update)(void *)) {
    task_now->update = update;
    task_now->again = 1;
}

/*
 * @routine 80069CE8 TaskSetEnd
 * WHAT IT DOES: Sets what is called when the running task has ended.
 * HOW: Stores the routine with the task.
 * Entry: the routine. Exit: nothing.
 */
void TaskSetEnd(void (*on_end)(void *)) {
    task_now->on_end = on_end;
}

/*
 * @routine 80069CF8 TaskEnd
 * WHAT IT DOES: Ends the running task.
 * HOW: Marks it; one that waits for a load ends when that is there.
 * Entry: nothing. Exit: nothing.
 */
void TaskEnd(void) {
    if (task_now->state == STATE_LOAD || task_now->state == STATE_LOAD_THEN_END) {
        task_now->state = STATE_LOAD_THEN_END;
    } else {
        task_now->state = STATE_END;
    }
}

/*
 * @routine 80069D20 TaskAnyLeft
 * WHAT IT DOES: Tells whether the running scene has any task left.
 * HOW: Looks at its list.
 * Entry: nothing. Exit: 1 or 0.
 */
s32 TaskAnyLeft(void) {
    return scene_now->tasks != NULL;
}

/*
 * @routine 80069D34 TaskEndAll
 * WHAT IT DOES: Ends every task of the running scene.
 * HOW: Marks each as TaskEnd does.
 * Entry: nothing. Exit: nothing.
 */
void TaskEndAll(void) {
    Task *t;

    for (t = scene_now->tasks; t != NULL; t = t->next) {
        if (t->state == STATE_LOAD || t->state == STATE_LOAD_THEN_END) {
            t->state = STATE_LOAD_THEN_END;
        } else {
            t->state = STATE_END;
        }
    }
}

/*
 * @routine 80069D7C TaskEndKind
 * WHAT IT DOES: Ends every task of one kind in the running scene.
 * HOW: Marks each as TaskEnd does.
 * Entry: the kind. Exit: nothing.
 */
void TaskEndKind(u8 kind) {
    Task *t;

    for (t = scene_now->tasks; t != NULL; t = t->next) {
        if (t->kind == kind) {
            if (t->state == STATE_LOAD || t->state == STATE_LOAD_THEN_END) {
                t->state = STATE_LOAD_THEN_END;
            } else {
                t->state = STATE_END;
            }
        }
    }
}

/*
 * @routine 80069DD4 TaskEndKindId
 * WHAT IT DOES: Ends the tasks of one kind and id in the running scene.
 * HOW: Marks each as TaskEnd does.
 * Entry: the kind, the id. Exit: nothing.
 */
void TaskEndKindId(u8 kind, u8 id) {
    Task *t;

    for (t = scene_now->tasks; t != NULL; t = t->next) {
        if (t->kind == kind && t->id == id) {
            if (t->state == STATE_LOAD || t->state == STATE_LOAD_THEN_END) {
                t->state = STATE_LOAD_THEN_END;
            } else {
                t->state = STATE_END;
            }
        }
    }
}

/*
 * @routine 8006A1C0 TaskGetBlock
 * WHAT IT DOES: Gives the running task a block of memory.
 * HOW: Allocates it and notes that the task holds one.
 * Entry: its size. Exit: the block.
 */
void *TaskGetBlock(s32 size) {
    s32 found;
    void *block;

    block = BlockGet(0, size, &found);
    if (task_now != NULL) {
        task_now->waits = 1;
    }
    return block;
}

/*
 * @routine 8006A200 BlockFree
 * WHAT IT DOES: Gives a block of memory back.
 * HOW: Hands it on.
 * Entry: the block, or NULL. Exit: NULL, to be stored in its place.
 */
void *BlockFree(void *block) {
    return BlockRelease(block);
}
