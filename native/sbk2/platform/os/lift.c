/* lift.c: the program's initialised data, from the cartridge into the game's objects.
 *
 * On the console it was copied into memory with the program and with each overlay. Here every
 * variable is a native object, and so is every array without a name that the data points
 * at (tools/globals.py). Each element of each is built unit by unit from the cartridge's
 * bytes by the layouts that tool read from the source: a number in the host's order, a
 * matrix as 16.16, a drawing list by conv_program_list, a place on the cartridge as the
 * number of the file that starts there, an address as the pointer to the object or the
 * function that is there. An address in a model's files (0x01...... to 0x03......) is the
 * models' converter's to find.
 *
 * Only the conversion runs this (os/pack.c). The pack it writes holds the objects as they
 * are left here. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "sbk_syms.h"
#include "packrt.h"
#include "convert.h"

#define RAM_END   0x80400000u

static int s_bad;                       /* addresses that lead nowhere */
static int s_stale;                     /* in the object being made, addresses in the heap */

/* the object an address of the console's memory lies in, or NULL */
static const SbkObj *object_at(uint32_t a)
{
    int lo = 0, hi = sbk_nobjs;
    while (hi > 0 && !sbk_objs[hi - 1].addr)    /* (the converter's own are last) */
        hi--;
    while (lo < hi) {                   /* past the last that starts at or before a */
        int m = (lo + hi) / 2;
        if (sbk_objs[m].addr <= a)
            lo = m + 1;
        else
            hi = m;
    }
    return lo > 0 && a - sbk_objs[lo - 1].addr < sbk_objs[lo - 1].span ? &sbk_objs[lo - 1] : NULL;
}

void *sbk_data_ptr(uint32_t a)
{
    const SbkObj *o = object_at(a = sbk_address(a));
    uint32_t d, i, j;
    if (!o)
        return NULL;
    d = a - o->addr;
    if (d == 0)
        return o->nat;
    i = d / o->stride;
    d -= i * o->stride;
    if (i >= o->count)
        return NULL;
    if (d == 0)
        return (uint8_t *)o->nat + i * o->nstride;
    for (j = 0; j < o->nruns; j++) {
        const SbkRun *r = &sbk_runs[o->run0 + j];
        uint32_t k, in;
        if (d < r->off)
            continue;
        k = r->stride ? (d - r->off) / r->stride : 0;
        in = d - r->off - k * r->stride;
        if (k < r->count && (in == 0 || (r->kind == SBK_RUN_NUMBER && in < r->size)))
            return (uint8_t *)o->nat + i * o->nstride + r->noff + k * r->nstride + in;
    }
    return NULL;
}

static void *function_at(uint32_t a)
{
    int i;
    for (i = 0; i < sbk_nfns; i++)
        if (sbk_fns[i].addr == a)
            return sbk_fns[i].fn;
    return NULL;
}

/* the native pointer for the address v, which stands off bytes into o */
static void *resolve(const SbkObj *o, uint32_t off, uint32_t v, uint32_t want)
{
    void *p;
    uint32_t a;
    if (v == 0)
        return NULL;
    if (want && (v >> 24 == 1 || v >> 24 == 2 || v >> 24 == 3 || want - 1 == CONV_IMAGE || want - 1 == CONV_PALETTE))
        return conv_segment_pointer(o->addr, off, v, (int)want - 1);    /* (it stops at what it does not know; NULL is a place the game never uses) */
    a = sbk_address(v);
    if (!a && v >= sbk_parts[0].bss && v < RAM_END) {   /* the heap as it was when the data was made */
        s_stale++;
        return NULL;
    }
    p = a && SBK_REAL(a) < sbk_parts[SBK_PART_OF(a)].text ? function_at(a) : sbk_data_ptr(a);
    if (!p) {
        fprintf(stderr, "snowboardkids2: convert: %s+0x%X points at %08X, where there is nothing\n", o->name, off, v);
        s_bad++;
    }
    return p;
}

/* a number of size bytes, 8 as well, turned as one */
static void number(uint8_t *to, const uint8_t *from, uint32_t size)
{
    const union { uint16_t v; uint8_t b; } little = { 1 };
    uint32_t i;
    for (i = 0; i < size; i++)
        to[i] = from[little.b ? size - 1 - i : i];
}

static void lift_run(const SbkObj *o, uint32_t element, const SbkRun *r)
{
    uint32_t k, i;
    for (k = 0; k < r->count; k++) {
        uint32_t off = element * o->stride + r->off + k * r->stride;
        uint8_t *to = (uint8_t *)o->nat + element * o->nstride + r->noff + k * r->nstride;
        const uint8_t *from = sbk_data_bytes(o->addr + off, r->size);
        if (r->kind == SBK_RUN_NUMBER) {
            number(to, from, r->size);
        } else if (r->kind == SBK_RUN_POINTER) {
            void *p = resolve(o, off, sbk_rd32(from), r->want);
            memcpy(to, &p, sizeof p);
        } else if (r->kind == SBK_RUN_FILE) {
            s32 file = conv_file_at(sbk_rd32(from));
            memcpy(to, &file, sizeof file);
        } else if (r->kind == SBK_RUN_MATRIX) {
            Mtx *m = (Mtx *)(void *)to;
            for (i = 0; i < 16; i++)
                m->m[i / 4][i % 4] = (s32)((u32)sbk_rd16(from + 2 * i) << 16 | sbk_rd16(from + 32 + 2 * i));
        }
    }
}

void sbk_lift(void)
{
    int i;
    uint32_t e, j;
    s_bad = 0;
    for (i = 0; i < sbk_nobjs; i++) {
        const SbkObj *o = &sbk_objs[i];
        if (!o->data)
            continue;
        sbk_address_from(SBK_PART_OF(o->addr));
        if (o->nruns == 1 && sbk_runs[o->run0].kind == SBK_RUN_LIST) {
            conv_program_list((Gfx *)o->nat, o->addr, (s32)(o->span / 8));
            continue;
        }
        s_stale = 0;
        for (e = 0; e < o->count; e++)
            for (j = 0; j < o->nruns; j++)
                lift_run(o, e, &sbk_runs[o->run0 + j]);
        if (s_stale)
            printf("snowboardkids2: convert: %s: %d pointers into the heap as it once was, NULL now\n", o->name, s_stale);
    }
    sbk_address_from(0);
    if (s_bad) {
        fprintf(stderr, "snowboardkids2: convert: %d pointers of the program's data lead nowhere\n", s_bad);
        sbk_convert_stop();
    }
}
