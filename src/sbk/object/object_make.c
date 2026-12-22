/* The two makers of objects that go with object_list.c: one that clears the
 * new object's work, one that leaves it and passes a word along. */
#include "sbk.h"

extern Object object_list_head;                /* the list's head: its next is the first object */
extern Object *object_free_stack[];             /* the free ones */
extern u16 object_free_count;                   /* how many are free */
extern u16 object_budget_0;                   /* how many more each budget may take */
extern u16 object_budget_6;
extern u16 object_budget_5;
extern u16 object_budget_1;
extern u16 object_budget_2;
extern u16 object_budget_3;
extern u16 object_budget_4;

Object *ObjectMakeRaw(void (*update)(Object *), u16 pool, s32 priority);

/*
 * @routine 80071408 ObjectMake
 * WHAT IT DOES: Makes an object with its work cleared and puts it on the list.
 * HOW: As ObjectMakeRaw: pays from the pool's budget, takes the top of the free
 *   stack, links it in after the last object of its priority or higher. Then
 *   writes 0 over all of its work. When the budget is paid but the free stack
 *   is empty the budget stays paid.
 * Entry: update, the routine to run it; pool, 0 to 6 in the low byte; its
 *   priority. Exit: the object, or NULL when the budget or the pool is spent.
 */
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority) {
    Object *o;
    Object *at;
    u16 i;

    switch ((u16)(pool & 0xFF)) {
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
    at = &object_list_head;
    while (at->next != NULL) {
        if (at->next->priority < priority) {
            break;
        }
        at = at->next;
    }
    o->prev = at;
    o->next = at->next;
    if (at->next != NULL) {
        at->next->prev = o;
    }
    at->next = o;
    o->update = update;
    o->pool = pool;
    o->priority = priority;
    o->active = 1;
    i = 0;
    while (i < sizeof(o->work) / sizeof(o->work[0])) {
        o->work[i++] = 0;
    }
    return o;
}

/*
 * @routine 800716A4 ObjectMakeRawWithArg
 * WHAT IT DOES: Makes an object with a word from its maker, its work left as the
 *   last owner had it.
 * HOW: ObjectMakeRaw, then arg.
 * Entry: as ObjectMakeRaw, and arg. Exit: the object, or NULL.
 */
Object *ObjectMakeRawWithArg(void (*update)(Object *), u16 pool, s32 priority, s32 arg) {
    Object *o;

    o = ObjectMakeRaw(update, pool, priority);
    if (o != NULL) {
        o->arg = arg;
    }
    return o;
}
