/* overlays.c: the parts of the program that the console copied in when they were needed
 * (include/machine.h). Their code is here all the time. To enter one puts its variables
 * back to what they were when the game started: the cartridge's values, or zero. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "machine.h"
#include "packrt.h"
#include "sbk_syms.h"

typedef struct Kept {
    int first, n;               /* the overlay's objects: sbk_objs lies by address, so they are together */
    uint8_t *bytes;             /* one behind the other, as they were */
} Kept;
static Kept s_kept[OVERLAYS];

/* the variables of an overlay from its copy, or into it */
static void copy(const Kept *k, int back)
{
    size_t at = 0;
    int i;
    for (i = k->first; i < k->first + k->n; i++) {
        const SbkObj *o = &sbk_objs[i];
        if (back)
            memcpy(o->nat, k->bytes + at, o->size);
        else
            memcpy(k->bytes + at, o->nat, o->size);
        at += o->size;
    }
}

int sbk_overlays_keep(void)
{
    int i, part;
    for (i = 0; i < sbk_nobjs; i++) {
        part = sbk_objs[i].addr ? (int)SBK_PART_OF(sbk_objs[i].addr) : 0;
        if (part <= 0 || part >= OVERLAYS)
            continue;
        if (!s_kept[part].n++)
            s_kept[part].first = i;
    }
    for (part = 1; part < OVERLAYS; part++) {
        Kept *k = &s_kept[part];
        size_t n = 0;
        for (i = k->first; i < k->first + k->n; i++)
            n += sbk_objs[i].size;
        k->bytes = (uint8_t *)malloc(n ? n : 1);
        if (!k->bytes)
            return 0;
        copy(k, 0);
    }
    return 1;
}

void OverlayEnter(s32 overlay)
{
    if (overlay > OVERLAY_NONE && overlay < OVERLAYS)
        copy(&s_kept[overlay], 1);
}

s32 OverlayOfCourse(s32 course)
{
    static const uint8_t of[16] = {
        OVERLAY_COURSE_0, OVERLAY_NONE, OVERLAY_COURSE_2, OVERLAY_COURSE_3, OVERLAY_COURSE_4, OVERLAY_COURSE_5,
        OVERLAY_COURSE_6, OVERLAY_COURSE_7, OVERLAY_COURSE_8, OVERLAY_COURSE_9, OVERLAY_COURSE_10, OVERLAY_COURSE_11,
        OVERLAY_COURSE_12, OVERLAY_COURSE_13, OVERLAY_NONE, OVERLAY_COURSE_15,
    };
    return course >= 0 && course < 16 ? of[course] : OVERLAY_NONE;
}
