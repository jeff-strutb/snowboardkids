/* The object list: the pool objects come from, the list that runs them in
 * order of priority, and the budgets that keep one kind from taking them all. */
#include "sbk.h"

#define OBJECTS 0xD8

extern Object object_list_head;                /* the list's head: its next is the first object */
extern Object object_pool[OBJECTS];       /* the pool */
extern Object *object_free_stack[OBJECTS];      /* the free ones */
extern u16 object_free_count;                   /* how many are free */
extern u16 object_budget_0;                   /* how many more each budget may take */
extern u16 object_budget_6;
extern u16 object_budget_5;
extern u16 object_budget_1;
extern u16 object_budget_2;
extern u16 object_budget_3;
extern u16 object_budget_4;
extern Object *object_running;               /* the object being run */

void DrawListsEmpty(void);

/*
 * @routine 80070EC0 ObjectListInit
 * WHAT IT DOES: Empties the object list and shares the pool out for the coming
 *   scene: menus may use all of it for one kind, a race splits it.
 * HOW: Every object goes back on the free stack, then the budgets are set from
 *   the scene's kind.
 * Entry: mode 0 menus, 1 a race, 2 a race with one busy kind. Exit: nothing.
 */
void ObjectListInit(s32 mode) {
    s32 i;

    object_list_head.next = NULL;
    DrawListsEmpty();
    for (i = 0; i < OBJECTS; i++) {
        object_free_stack[i] = &object_pool[i];
        object_pool[i].active = 0;
        object_pool[i].drawn = 0;
    }
    object_free_count = OBJECTS;
    switch (mode) {
    case 0:
        object_budget_1 = 0;
        object_budget_2 = 0;
        object_budget_3 = 0;
        object_budget_4 = 0;
        object_budget_5 = 0;
        object_budget_6 = 0;
        object_budget_0 = OBJECTS;
        break;
    case 1:
        object_budget_1 = 6;
        object_budget_2 = 6;
        object_budget_3 = 6;
        object_budget_4 = 6;
        object_budget_0 = 100;
        object_budget_5 = 76;
        object_budget_6 = 16;
        break;
    case 2:
        object_budget_1 = 24;
        object_budget_2 = 0;
        object_budget_3 = 0;
        object_budget_4 = 0;
        object_budget_0 = 100;
        object_budget_5 = 76;
        object_budget_6 = 16;
        break;
    }
}

/*
 * @routine 8007105C ObjectsRun
 * WHAT IT DOES: Runs every object once.
 * HOW: From the head of the list on; an object may free itself, since its next
 *   is read after it ran and stays in place.
 * Entry: nothing. Exit: nothing.
 */
void ObjectsRun(void) {
    object_running = object_list_head.next;
    while (object_running != NULL) {
        object_running->drawn = 0;
        object_running->update(object_running);
        object_running = object_running->next;
    }
}

/*
 * @routine 800710CC ObjectsRunFirstHalf
 * WHAT IT DOES: Runs the objects down to a priority, the first half of a frame.
 * HOW: The list is kept highest first. Stops at the first object below it and leaves the place for
 *   ObjectsRunSecondHalf to go on from.
 * Entry: last, the lowest priority to run. Exit: nothing.
 */
void ObjectsRunFirstHalf(s32 last) {
    object_running = object_list_head.next;
    while (object_running != NULL) {
        object_running->drawn = 0;
        if (object_running->priority < last) {
            break;
        }
        object_running->update(object_running);
        object_running = object_running->next;
    }
}

/*
 * @routine 8007115C ObjectsRunSecondHalf
 * WHAT IT DOES: Runs the objects ObjectsRunFirstHalf left, the second half of a frame.
 * HOW: From the place it stopped at to the end.
 * Entry: nothing. Exit: nothing.
 */
void ObjectsRunSecondHalf(void) {
    while (object_running != NULL) {
        object_running->drawn = 0;
        object_running->update(object_running);
        object_running = object_running->next;
    }
}

/*
 * @routine 800711C8 ObjectNothing
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void ObjectNothing(void) {
}

/*
 * @routine 800711D0 ObjectMakeRaw
 * WHAT IT DOES: Makes an object and puts it on the list, its work left as the
 *   last owner had it.
 * HOW: Pays for it from its pool's budget, takes the top of the free stack and
 *   links it in after the last object of its priority or higher.
 * Entry: update, the routine to run it; pool, 0 to 6 in the low byte; its
 *   priority. Exit: the object, or NULL when the budget or the pool is spent.
 */
Object *ObjectMakeRaw(void (*update)(Object *), u16 pool, s32 priority) {
    Object *o;
    Object *at;

    switch ((u8)(pool & 0xFF)) {
    case 0:
        if (object_budget_0 == 0) {
            return NULL;
        }
        object_budget_0--;
        break;
    case 1:
        if (object_budget_1 == 0) {
            return NULL;
        }
        object_budget_1--;
        break;
    case 2:
        if (object_budget_2 == 0) {
            return NULL;
        }
        object_budget_2--;
        break;
    case 3:
        if (object_budget_3 == 0) {
            return NULL;
        }
        object_budget_3--;
        break;
    case 4:
        if (object_budget_4 == 0) {
            return NULL;
        }
        object_budget_4--;
        break;
    case 5:
        if (object_budget_5 == 0) {
            return NULL;
        }
        object_budget_5--;
        break;
    case 6:
        if (object_budget_6 == 0) {
            return NULL;
        }
        object_budget_6--;
        break;
    default:
        return NULL;
    }
    if (object_free_count == 0) {
        return NULL;
    }
    object_free_count--;
    o = object_free_stack[object_free_count];
    for (at = &object_list_head; at->next != NULL; at = at->next) {
        if (at->next->priority < priority) {
            break;
        }
    }
    o->prev = at;
    o->next = at->next;
    if (at->next != NULL) {
        at->next->prev = o;
    }
    at->next = o;
    o->active = 1;
    o->update = update;
    o->pool = pool;
    o->priority = priority;
    return o;
}

/*
 * @routine 80071664 ObjectMakeWithArg
 * WHAT IT DOES: Makes an object with its work cleared and a word from its maker.
 * HOW: ObjectMake, then arg.
 * Entry: as ObjectMake, and arg. Exit: the object, or NULL.
 */
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
Object *ObjectMakeWithArg(void (*update)(Object *), u16 pool, s32 priority, s32 arg) {
    Object *o;

    o = ObjectMake(update, pool, priority);
    if (o != NULL) {
        o->arg = arg;
    }
    return o;
}

/*
 * @routine 800716E4 ObjectFree
 * WHAT IT DOES: Takes an object off the list and gives it back.
 * HOW: Unlinks it, pushes it on the free stack and refunds its pool's budget.
 * Entry: the object. Exit: nothing.
 */
void ObjectFree(Object *o) {
    u16 budget;

    o->active = 0;
    o->prev->next = o->next;
    if (o->next != NULL) {
        o->next->prev = o->prev;
    }
    object_free_stack[object_free_count] = o;
    object_free_count++;
    budget = o->pool & 0xFF;
    switch (budget) {
    case 0:
        object_budget_0++;
        break;
    case 1:
        object_budget_1++;
        break;
    case 2:
        object_budget_2++;
        break;
    case 3:
        object_budget_3++;
        break;
    case 4:
        object_budget_4++;
        break;
    case 5:
        object_budget_5++;
        break;
    case 6:
        object_budget_6++;
        break;
    }
}

/*
 * @routine 80071824 ObjectSetUpdate
 * WHAT IT DOES: Changes what an object does from the next frame on.
 * HOW: Sets its update.
 * Entry: the object, its new routine. Exit: nothing.
 */
void ObjectSetUpdate(Object *o, void (*update)(Object *)) {
    o->update = update;
}
