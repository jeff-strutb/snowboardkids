/* frames.c: a tick's display list kept after the game has gone on, and what in it is the same
 * thing as in the tick before, so that the drawer can draw pictures between the two.
 *
 * What the lists point at is of two kinds. The models, their lists and the pictures are the
 * pack's and never change: they are pointed at. The matrices, viewports, lights, vertices and
 * palettes of the list itself are written over by a later tick: they are copied.
 *
 * Which thing is which is not told by the order of the list: things come, go and change
 * places. The game says it (GX_OF): whose a matrix is, whose the rectangles are, and in which
 * view. A thing's commands in two ticks go together one by one for as long as they are the
 * same commands. What jumped the game names (DrawCut). Beyond that, what has moved farther
 * than anything moves in a tick has not moved: it shows as the newer list has it. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "frames.h"

/* the most a thing moves in a tick, in the course's units and in dots */
#define FAR_UNITS  160.0f
#define FAR_DOTS   48
#define TURN_LEAST 0.5f         /* the cosine of the most a camera turns */
#define LIGHT_BYTES 16          /* what the drawer reads of a light or a direction */

static void *grown(void *p, size_t n)
{
    p = realloc(p, n);
    if (!p) {
        fprintf(stderr, "frames: out of memory\n");
        exit(1);
    }
    return p;
}

static uint64_t mix(uint64_t h, uint64_t v)
{
    h = (h ^ v) * 0x9E3779B97F4A7C15ull;
    return h ^ h >> 29;
}

/* the bytes of what a command points at that a later tick may write over; 0: nothing such */
static size_t copied(const Gfx *c)
{
    if (!c->p)
        return 0;
    switch (c->op) {
    case GX_MTX:      return sizeof(Mtx);
    case GX_VIEWPORT: return sizeof(Vp);
    case GX_LIGHT:
    case GX_LOOKAT:   return LIGHT_BYTES;
    case GX_VTX:      return c->x * sizeof(Vtx);
    case GX_SHADES:   return (size_t)c->x * c->y * sizeof(Vtx);
    case GX_PALETTE:  return sizeof(SbkPalette) + (size_t)((const SbkPalette *)c->p)->n * sizeof(uint32_t);
    default:          return 0;
    }
}

#define ROUND(n) (((n) + 15) & ~(size_t)15)

/* ---- the list before --------------------------------------------------------------------- */
#define PLACES 16384                    /* a power of two; more things than a list has */
static struct { uint64_t key; uint32_t part, times; } s_place[PLACES];

static uint32_t place_of(uint64_t key)
{
    uint32_t i = (uint32_t)(key >> 20) & (PLACES - 1);
    while (s_place[i].key && s_place[i].key != key)
        i = (i + 1) & (PLACES - 1);
    return i;
}

/* a thing drawn again under the same mark is told apart by how often it was before */
static uint64_t again(uint64_t key, uint32_t times)
{
    return times > 1 ? mix(key, times) : key;
}

/* ---- what can be blended ------------------------------------------------------------------ */
static int matrix_near(const Mtx *a, const Mtx *b, int flags)
{
    float d = 0;
    int i, j;
    if ((flags & G_MTX_PROJECTION) && (flags & G_MTX_LOAD))
        return 1;                                     /* a lens */
    for (j = 0; j < 3; j++) {
        float e = (float)((double)b->m[3][j] - a->m[3][j]) / 65536.0f;
        d += e * e;
    }
    if (d > FAR_UNITS * FAR_UNITS)
        return 0;
    if (flags & G_MTX_PROJECTION)                     /* a camera's */
        for (i = 0; i < 3; i++) {
            float dot = 0, la = 0, lb = 0;
            for (j = 0; j < 3; j++) {
                float x = (float)a->m[i][j], y = (float)b->m[i][j];
                dot += x * y;
                la += x * x;
                lb += y * y;
            }
            if (dot < TURN_LEAST * sqrtf(la * lb))
                return 0;
        }
    return 1;
}

static int16_t low(uint32_t v)  { return (int16_t)v; }
static int16_t high(uint32_t v) { return (int16_t)(v >> 16); }

static int far_apart(int a, int b, int most) { return a - b > most || b - a > most; }

/* the middles are looked at: one that grows moves its edges as far as it likes */
static int rect_near(const Gfx *a, const Gfx *b)
{
    int most = FAR_DOTS * 4 * 2;
    return !far_apart(low(a->a) + low(a->b), low(b->a) + low(b->b), most) &&
           !far_apart(high(a->a) + high(a->b), high(b->a) + high(b->b), most);
}

static int colour_near(uint32_t a, uint32_t b)
{
    int s;
    for (s = 0; s < 32; s += 8)
        if (far_apart((int)(a >> s & 255), (int)(b >> s & 255), 96))
            return 0;
    return 1;
}

static int vertices_near(const Vtx *a, const Vtx *b, int n)
{
    int i, j;
    if (!a || !b)
        return 0;
    for (i = 0; i < n; i++)
        for (j = 0; j < 3; j++)
            if (far_apart(a[i].v.ob[j], b[i].v.ob[j], (int)FAR_UNITS))
                return 0;
    return 1;
}

/* one part with its counterpart */
static void match(Frame *f, const FramePart *p, const Frame *o, const FramePart *q)
{
    uint32_t i, n = p->n < q->n ? p->n : q->n;
    for (i = 0; i < n; i++) {
        const Gfx *b = &f->list[p->first + i], *a = &o->list[q->first + i];
        int near = 0;
        if (a->op != b->op || (b->op == GX_VTX && a->x != b->x))
            return;
        switch (b->op) {
        case GX_MTX:       near = a->x == b->x && matrix_near((const Mtx *)a->p, (const Mtx *)b->p, b->x); break;
        case GX_VTX:       near = vertices_near((const Vtx *)a->p, (const Vtx *)b->p, b->x); break;
        case GX_TEXRECT:
        case GX_FILLRECT:  near = rect_near(a, b); break;
        case GX_PRIMCOLOR:
        case GX_ENVCOLOR:  near = colour_near(a->a, b->a); break;
        case GX_WINDOW:    near = a->b == b->b; break;
        case GX_LOOKAT:    near = a->x == b->x; break;
        case GX_VIEWPORT:
        case GX_SCROLL:    near = 1; break;
        default: continue;
        }
        if (near)
            f->mate[p->first + i] = q->first + i + 1;
        else if (b->op == GX_MTX)                     /* it was put elsewhere: all of it stands */
            return;
    }
}

static int was_cut(const void *owner, const FrameCut *cuts, uint32_t n)
{
    const uint8_t *p = (const uint8_t *)owner;
    uint32_t i;
    for (i = 0; i < n; i++)
        if (p >= cuts[i].start && (size_t)(p - cuts[i].start) < cuts[i].size)
            return 1;
    return 0;
}

/* SBK_TWEENLOG=1: how much of each list has a counterpart, and how much has none */
static void match_log(const Frame *f, uint32_t found, uint32_t owned, uint32_t cut)
{
    static int on = -1;
    uint32_t i, all = 0, have = 0;
    if (on < 0)
        on = getenv("SBK_TWEENLOG") != NULL;
    if (!on)
        return;
    for (i = 0; i < f->n; i++)
        if (f->list[i].op == GX_MTX || f->list[i].op == GX_TEXRECT) {
            all++;
            have += f->mate[i] != 0;
        }
    fprintf(stderr, "list %u: %u commands; %u parts with an owner, %u found, %u cut; %u of %u matrices and rectangles blend\n",
            f->serial, f->n, owned, found, cut, have, all);
}

/* ---- keeping ----------------------------------------------------------------------------- */
static void part_new(Frame *f, const void *owner, uint64_t key, uint64_t first, uint32_t at)
{
    FramePart *p;
    if (f->parts)
        f->part[f->parts - 1].n = at - f->part[f->parts - 1].first;
    if (f->parts == f->parts_n) {
        f->parts_n = f->parts_n ? f->parts_n * 2 : 1024;
        f->part = (FramePart *)grown(f->part, f->parts_n * sizeof *f->part);
    }
    p = &f->part[f->parts++];
    p->key = key;
    p->first_key = first;
    p->owner = owner;
    p->first = at;
    p->n = 0;
}

/* a command's bytes copied to where it points from now on; how many */
static size_t copy(Gfx *c, uint8_t *to, size_t size)
{
    if (c->op == GX_PALETTE) {                        /* the record, then its colours */
        const SbkPalette *p = (const SbkPalette *)c->p;
        memcpy(to, p, sizeof *p);
        memcpy(to + sizeof *p, p->c, size - sizeof *p);
        ((SbkPalette *)to)->c = (uint32_t *)(to + sizeof *p);
    } else {
        memcpy(to, c->p, size);
    }
    c->p = to;
    return ROUND(size);
}

void frame_keep(Frame *f, const Gfx *list, const Frame *before, const FrameCut *cuts, uint32_t cut_count)
{
    size_t bytes = 0, used = 0;
    uint64_t view = 1;
    uint32_t n = 0, i, found = 0, owned = 0, cut = 0;
    while (list[n].op != GX_END && list[n].op != GX_JUMP) {
        bytes += ROUND(copied(&list[n]));
        n++;
    }
    n++;
    if (n > f->list_n) {
        f->list_n = n + n / 2;
        f->list = (Gfx *)grown(f->list, f->list_n * sizeof *f->list);
        f->mate = (uint32_t *)grown(f->mate, f->list_n * sizeof *f->mate);
    }
    if (bytes > f->room_n) {
        f->room_n = bytes + bytes / 2;
        f->room = (uint8_t *)grown(f->room, f->room_n);
    }
    memcpy(f->list, list, n * sizeof *list);
    memset(f->mate, 0, n * sizeof *f->mate);
    f->n = n;
    f->parts = 0;
    memset(s_place, 0, sizeof s_place);
    part_new(f, NULL, 0, 0, 0);
    for (i = 0; i < n; i++) {
        Gfx *c = &f->list[i];
        size_t size = copied(c);
        if (size)
            used += copy(c, f->room + used, size);
        if (c->op == GX_VIEW) {
            view = mix(3, (uint64_t)(uintptr_t)c->p);
            part_new(f, NULL, 0, 0, i);
        } else if (c->op == GX_OF) {
            uint64_t key = 0, first = 0;
            if (c->p && f->parts < PLACES / 2) {
                uint32_t at;
                first = key = mix(mix(mix(view, (uint64_t)(uintptr_t)c->p), (uint64_t)c->a << 1 | c->x), 7) | 1;
                at = place_of(key);
                s_place[at].key = key;
                key = again(key, ++s_place[at].times);
            }
            part_new(f, key ? c->p : NULL, key, c->x == 0 ? first : key, i);
        }
    }
    f->part[f->parts - 1].n = n - f->part[f->parts - 1].first;
    if (!before)
        return;
    memset(s_place, 0, sizeof s_place);
    for (i = 0; i < before->parts; i++)
        if (before->part[i].owner) {
            uint32_t at = place_of(before->part[i].key);
            s_place[at].key = before->part[i].key;
            s_place[at].part = i;
        }
    for (i = 0; i < f->parts; i++) {
        const FramePart *p = &f->part[i];
        uint32_t at;
        if (!p->owner)
            continue;
        owned++;
        if (cut_count && was_cut(p->owner, cuts, cut_count)) {
            cut++;
            continue;
        }
        at = place_of(p->key);
        if (!s_place[at].key)                         /* a matrix used more often than before: any of them */
            at = place_of(p->first_key);
        if (!s_place[at].key)
            continue;
        found++;
        match(f, p, before, &before->part[s_place[at].part]);
    }
    match_log(f, found, owned, cut);
}
