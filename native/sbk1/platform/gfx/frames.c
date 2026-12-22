/* frames.c: a game frame's display list kept after the game has gone on, and what in it is
 * the same thing as in the frame before, so that the drawer can draw pictures between the two.
 *
 * What the lists point at is of two kinds. The models, their lists and the pictures are the
 * pack's and never change: they are pointed at. The matrices, the viewports, and the vertices
 * and palettes the game makes for one frame are written over by a later one: they are copied.
 *
 * Which thing is which is not told by the order of the list: things come, go and change
 * places. The game says it (GX_MARK): each drawing note is marked with the object and the
 * routine it was made for, the view and the list it is on, and the parts a routine draws in a
 * varying number have marks of their own. A thing's commands in two frames go together one by
 * one for as long as they are the same commands. What then has moved farther than anything
 * moves in a frame has not moved: it was put elsewhere, the camera was cut, or the memory of
 * one object now is another's. It is not blended, and shows as the newer frame has it. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "frames.h"
#include "../os/pack.h"

/* the most a thing moves in a frame, in the course's units and in pixels */
#define FAR_UNITS  160.0f
#define FAR_PIXELS 48
#define TURN_LEAST 0.5f         /* the cosine of the most the camera turns */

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

/* the bytes of what a command points at that the game may write over; 0: nothing such */
static size_t copied(const Gfx *c)
{
    if (!c->p)
        return 0;
    switch (c->op) {
    case GX_MTX:
    case GX_FORCEMTX: return sizeof(Mtx);
    case GX_VIEWPORT: return sizeof(Vp);
    case GX_VTX:      return sbk_pack_has(c->p) ? 0 : c->x * sizeof(Vtx);
    case GX_PALETTE:
        if (sbk_pack_has(c->p))
            return 0;
        return sizeof(SbkPalette) + (size_t)((const SbkPalette *)c->p)->n * sizeof(uint32_t);
    default: return 0;
    }
}

#define ROUND(n) (((n) + 15) & ~(size_t)15)

/* ---- the frame before ---------------------------------------------------------------- */
#define PLACES 8192                     /* a power of two; more things than a frame has */
static struct { uint64_t key; uint32_t part, times; } s_place[PLACES];

static uint32_t place_of(uint64_t key)
{
    uint32_t i = (uint32_t)(key >> 20) & (PLACES - 1);
    while (s_place[i].key && s_place[i].key != key)
        i = (i + 1) & (PLACES - 1);
    return i;
}

/* a thing drawn again under the same mark is told apart by how often it was before */
static void keys_part(Frame *f)
{
    uint32_t i;
    memset(s_place, 0, sizeof s_place);
    for (i = 0; i < f->parts && i < PLACES / 2; i++) {
        uint32_t at = place_of(f->part[i].key);
        s_place[at].key = f->part[i].key;
        if (s_place[at].times++)
            f->part[i].key = mix(f->part[i].key, s_place[at].times);
    }
}

/* ---- what can be blended -------------------------------------------------------------- */
/* whether a matrix may have come from another in a frame; camera: one of a view's */
static int matrix_near(const Mtx *a, const Mtx *b, int camera)
{
    float d = 0;
    int i, j;
    for (j = 0; j < 3; j++) {
        float e = (float)((double)b->m[3][j] - a->m[3][j]) / 65536.0f;
        d += e * e;
    }
    if (d > FAR_UNITS * FAR_UNITS)
        return 0;
    if (camera)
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

static int rect_near(const Gfx *a, const Gfx *b)
{
    int most = FAR_PIXELS * 4;
    return !far_apart(low(a->a), low(b->a), most) && !far_apart(high(a->a), high(b->a), most) &&
           !far_apart(low(a->b), low(b->b), most) && !far_apart(high(a->b), high(b->b), most);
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
    for (i = 0; i < n; i++)
        for (j = 0; j < 3; j++)
            if (far_apart(a[i].v.ob[j], b[i].v.ob[j], (int)FAR_UNITS))
                return 0;
    return 1;
}

/* one part with its counterpart. A view's own (the camera) is blended whole or not at all:
 * -1: it is not, 1: it is; 0: this is no camera */
static int match(Frame *f, const FramePart *p, const Frame *o, const FramePart *q, int view)
{
    uint32_t i, n = p->n < q->n ? p->n : q->n;
    int camera = 0;
    for (i = 0; i < n; i++) {
        const Gfx *b = &f->list[p->first + i], *a = &o->list[q->first + i];
        int near = 0;
        if (a->op != b->op || (b->op == GX_CALL && a->p != b->p) || (b->op == GX_VTX && a->x != b->x))
            return camera;
        switch (b->op) {
        case GX_MTX:
            near = a->x == b->x && matrix_near((const Mtx *)a->p, (const Mtx *)b->p, view);
            break;
        case GX_VTX:
            near = a->p != b->p && !sbk_pack_has(a->p) && !sbk_pack_has(b->p) &&
                   vertices_near((const Vtx *)a->p, (const Vtx *)b->p, b->x);
            break;
        case GX_TEXRECT:
        case GX_FILLRECT:  near = rect_near(a, b); break;
        case GX_PRIMCOLOR:
        case GX_ENVCOLOR:  near = colour_near(a->a, b->a); break;
        case GX_WINDOW:    near = a->b == b->b; break;
        case GX_SPACE:     near = a->x == b->x; break;
        case GX_VIEWPORT:
        case GX_SCROLL:    near = 1; break;
        default: continue;
        }
        if (view && b->op == GX_MTX)
            camera = 1;
        if (near)
            f->mate[p->first + i] = q->first + i + 1;
        else if (view && b->op == GX_MTX) {           /* the camera was cut: all of the view stands */
            for (n = 0; n < p->n; n++)
                f->mate[p->first + n] = 0;
            return -1;
        }
    }
    return camera;
}

/* SBK_TWEENLOG=1: how much of each frame has a counterpart, and what has none */
static void match_log(const Frame *f, uint32_t found)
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
    fprintf(stderr, "frame at %u: %u commands, %u parts, %u found, %u of %u matrices and rectangles blend\n",
            f->retrace, f->n, f->parts, found, have, all);
}

/* ---- keeping ---------------------------------------------------------------------------- */
static void part_new(Frame *f, uint64_t key, uint32_t at)
{
    FramePart *p;
    if (f->parts)
        f->part[f->parts - 1].n = at - f->part[f->parts - 1].first;
    if (f->parts == f->parts_n) {
        f->parts_n = f->parts_n ? f->parts_n * 2 : 1024;
        f->part = (FramePart *)grown(f->part, f->parts_n * sizeof *f->part);
    }
    p = &f->part[f->parts++];
    memset(p, 0, sizeof *p);
    p->key = key;
    p->first = at;
}

static void box_add(FramePart *p, const Gfx *c)
{
    float x0 = low(c->a) / 4.0f, y0 = high(c->a) / 4.0f, x1 = low(c->b) / 4.0f, y1 = high(c->b) / 4.0f;
    if (!p->has_box) {
        p->has_box = 1;
        p->box[0] = x0;
        p->box[1] = y0;
        p->box[2] = x1;
        p->box[3] = y1;
        return;
    }
    p->box[0] = fminf(p->box[0], x0);
    p->box[1] = fminf(p->box[1], y0);
    p->box[2] = fmaxf(p->box[2], x1);
    p->box[3] = fmaxf(p->box[3], y1);
}

static void box_of(const Gfx *c, float b[4])
{
    b[0] = low(c->a) / 4.0f;
    b[1] = high(c->a) / 4.0f;
    b[2] = low(c->b) / 4.0f;
    b[3] = high(c->b) / 4.0f;
}

static int touch(const float a[4], const float b[4])
{
    return a[0] <= b[2] + 2 && b[0] <= a[2] + 2 && a[1] <= b[3] + 2 && b[1] <= a[3] + 2;
}

static int holds(const float a[4], const float b[4])
{
    return a[0] <= b[0] + 4 && a[1] <= b[1] + 4 && a[2] >= b[2] - 4 && a[3] >= b[3] - 4;
}

static float area(const float b[4]) { return (b[2] - b[0]) * (b[3] - b[1]); }

/* a rectangle into the group of its part that it touches, or a new one; the groups that it
 * joins become one, and the emptied ones point to it (space 0) */
static void group_add(Frame *f, uint32_t i, uint32_t first, uint32_t space, const float at[4])
{
    uint32_t g, in = 0;
    float b[4];
    int j;
    box_of(&f->list[i], b);
    for (g = first; g < f->groups; g++) {
        FrameGroup *q = &f->group[g];
        if (!q->space || !touch(q->own, b))
            continue;
        for (j = 0; j < 2; j++) {
            b[j] = fminf(b[j], q->own[j]);
            b[2 + j] = fmaxf(b[2 + j], q->own[2 + j]);
        }
        if (in) {
            q->space = 0;
            q->own[0] = (float)(in - 1);              /* (where it went) */
        } else {
            in = g + 1;
        }
    }
    if (!in) {
        if (f->groups == f->groups_n) {
            f->groups_n = f->groups_n ? f->groups_n * 2 : 256;
            f->group = (FrameGroup *)grown(f->group, f->groups_n * sizeof *f->group);
        }
        in = ++f->groups;
        f->group[in - 1].space = space;
        memcpy(f->group[in - 1].at, at, sizeof f->group[0].at);
    }
    memcpy(f->group[in - 1].own, b, sizeof b);
    f->group_of[i] = in - 1;
}

static void groups_make(Frame *f)
{
    float at[4] = { 0, 0, 320, 240 };
    uint32_t i, g, first = 0, space = 1, scrolls = 0;
    f->groups = 0;
    for (i = 0; i < f->n; i++) {
        const Gfx *c = &f->list[i];
        if (c->op == GX_MARK) {
            first = f->groups;
            if (c->x == 0)
                scrolls = 0;
        } else if (c->op == GX_SPACE) {
            at[0] = low(c->a);
            at[1] = high(c->a);
            at[2] = low(c->b);
            at[3] = high(c->b);
            first = f->groups;
            space++;
        } else if (c->op == GX_SCROLL) {              /* (its tiles go nowhere) */
            scrolls = 1;
        } else if (c->op == GX_TEXRECT || c->op == GX_FILLRECT) {
            if (scrolls)
                f->group_of[i] = 0;
            else
                group_add(f, i, first, space, at);
        }
    }
    for (i = 0; i < f->n && f->groups; i++)
        if (f->list[i].op == GX_TEXRECT || f->list[i].op == GX_FILLRECT)
            while (!f->group[f->group_of[i]].space)
                f->group_of[i] = (uint32_t)f->group[f->group_of[i]].own[0];
    for (g = 0; g < f->groups; g++)
        memcpy(f->group[g].box, f->group[g].own, sizeof f->group[g].box);
    for (g = 0; g < f->groups; g++) {
        const FrameGroup *q = &f->group[g];
        if (!q->space || holds(q->at, q->own))
            continue;
        for (i = 0; i < f->groups; i++) {
            FrameGroup *r = &f->group[i];
            if (r->space == q->space && i != g && holds(q->own, r->own) && area(q->own) > area(r->box))
                memcpy(r->box, q->own, sizeof r->box);
        }
    }
}

/* the line below a view that is a strip over the whole width at the top; 0: there is none */
static float page_of(const Gfx *c)
{
    int right = low(c->b), bottom = high(c->b);
    return c->x == GX_SPACE_INSET && low(c->a) <= 16 && high(c->a) <= 16 && right >= 304 && bottom < 224 ? (float)bottom : 0;
}

void frame_keep(Frame *f, const Gfx *list, const Frame *before)
{
    size_t bytes = 0, used = 0;
    uint64_t thing = 1;
    uint32_t n = 0, i, found = 0, cuts = 0, cameras = 0;
    while (list[n].op != GX_END && list[n].op != GX_JUMP) {
        bytes += ROUND(copied(&list[n]));
        n++;
    }
    n++;
    if (n > f->list_n) {
        f->list_n = n + n / 2;
        f->list = (Gfx *)grown(f->list, f->list_n * sizeof *f->list);
        f->mate = (uint32_t *)grown(f->mate, f->list_n * sizeof *f->mate);
        f->part_of = (uint32_t *)grown(f->part_of, f->list_n * sizeof *f->part_of);
        f->group_of = (uint32_t *)grown(f->group_of, f->list_n * sizeof *f->group_of);
    }
    if (bytes > f->room_n) {
        f->room_n = bytes + bytes / 2;
        f->room = (uint8_t *)grown(f->room, f->room_n);
    }
    memcpy(f->list, list, n * sizeof *list);
    memset(f->mate, 0, n * sizeof *f->mate);
    f->n = n;
    f->parts = 0;
    f->cut = 0;
    f->page = 0;
    part_new(f, 1, 0);
    for (i = 0; i < n; i++) {
        Gfx *c = &f->list[i];
        size_t size = copied(c);
        if (size) {
            uint8_t *to = f->room + used;
            if (c->op == GX_PALETTE) {                /* the record, then its colours */
                const SbkPalette *p = (const SbkPalette *)c->p;
                memcpy(to, p, sizeof *p);
                memcpy(to + sizeof *p, p->c, size - sizeof *p);
                ((SbkPalette *)to)->c = (uint32_t *)(to + sizeof *p);
            } else {
                memcpy(to, c->p, size);
            }
            c->p = to;
            used += ROUND(size);
        }
        if (c->op == GX_MARK) {
            uint64_t what = (uint64_t)(uintptr_t)c->p;
            if (c->x == 0) {
                thing = mix(mix(3, c->a), what);
                part_new(f, thing, i);
            } else if (c->x == 1) {
                thing = mix(thing, what);
                f->part[f->parts - 1].key = thing;
            } else {
                part_new(f, mix(mix(thing, (uint64_t)c->a << 1 | 1), what), i);
            }
        } else if (c->op == GX_TEXRECT || c->op == GX_FILLRECT) {
            box_add(&f->part[f->parts - 1], c);
        } else if (c->op == GX_SPACE && f->page == 0) {
            f->page = page_of(c);
        }
        f->part_of[i] = f->parts - 1;
    }
    f->part[f->parts - 1].n = n - f->part[f->parts - 1].first;
    if (gx_fills)
        groups_make(f);
    keys_part(f);
    if (!before)
        return;
    memset(s_place, 0, sizeof s_place);
    for (i = 0; i < before->parts && i < PLACES / 2; i++) {
        uint32_t at = place_of(before->part[i].key);
        s_place[at].key = before->part[i].key;
        s_place[at].part = i;
    }
    for (i = 0; i < f->parts; i++) {
        uint32_t at = place_of(f->part[i].key);
        const Gfx *m = &f->list[f->part[i].first];
        if (!s_place[at].key)
            continue;
        found++;
        switch (match(f, &f->part[i], before, &before->part[s_place[at].part],
                      m->op == GX_MARK && m->x == 0 && m->a >= 0x1000)) {
        case -1: cuts++; break;
        case 1:  cameras++; break;
        }
    }
    f->cut = cuts > 0 && cameras == 0;                /* (one of several views: the others go on) */
    match_log(f, found);
}
