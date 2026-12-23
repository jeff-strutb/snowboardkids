/* drawer.c: runs the list of drawing commands the game builds each tick (include/gbi.h:
 * typed records with native pointers) onto a renderer (render/rdr.h).
 *
 * The first half keeps the matrices, the 64 vertex slots, the geometry mode, the lights, the
 * fog and the viewport, transforms and lights each vertex as it is given, culls and clips
 * the triangles. The second keeps the other modes, the combiner, the colours and the eight
 * slots pictures are bound to, and says what state a triangle or a rectangle is drawn under.
 *
 * Places are the game's dots, 320 by 240 of them in the middle of the window and more where
 * the window reaches further; they are floats here, and nothing is rounded to a dot or a part
 * of one. The renderer makes the window's pixels of them.
 *
 * Every list starts from the same state (state_start): it says all it needs, and may be
 * drawn any number of times.
 *
 * Between two ticks a picture is drawn by running the newer list with its matrices,
 * rectangles and the like blended with their counterparts in the older one (frames.c finds
 * them). A turn is blended as a turn, a place as a place.
 *
 * A texture is a native image (sbk_image.h): a command binds it to a slot with its wrap and
 * the window of it that is read, and the renderer's texture is kept by that description and
 * the image's and palette's change counts. */
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "sbk2.h"
#include "plat.h"
#include "drawer.h"
#include "sbk_touch.h"
#include "frames.h"
#include "screen.h"
#include "../render/rdr.h"
#include "../render/png.h"

/* ---- debugging switches (environment, read once) ------------------------------ *
 *   SBK_DRAWLOG=1        log each command that draws, and its state, to stderr
 *   SBK_TEXDUMP=DIR      write every texture made as a PNG
 *   SBK_ONLYTRIS=N / SBK_SKIPTRIS=N   draw only the first N / skip the first N
 *                        triangles of each picture (to find what draws a region) */
static int s_log, s_only = -1, s_skip;
static const char *s_texdump;
static int s_tris;                                  /* triangles so far in this picture */

/* ---- the transform's state -------------------------------------------------------- */
#define SLOTS 64                                    /* vertices held at a time */
#define STACK 18                                    /* matrices, and lists called from lists */
#define LIGHTS 8

typedef struct { double m[4][4]; } M4;

typedef struct {
    const SbkImage *img;      /* the image (NULL: none: a clear texture) */
    const SbkPalette *pal;    /* an indexed one's palette (NULL: the banks) */
    int ox, oy;               /* its first texel's column and row in the image */
    int palno;                /* a 4-bit image's palette bank */
    int cms, cmt, masks, maskt, shifts, shiftt;
    float s0, t0;             /* the window: origin in quarter texels, */
    int w, h;                 /* size in texels */
} Slot;

/* all that commands set and later ones draw by */
static struct {
    M4 mv[STACK + 1];                               /* the modelview and those pushed under it */
    int mvn;
    M4 proj, mvp;                                   /* the projection; both in one */
    uint32_t geom;
    struct { float sx, sy, tx, ty; } vp;            /* the viewport: half its size, its middle */
    int fog_mul, fog_ofs;
    int far_cut;                                    /* what is beyond the lens's far plane is cut off */
    float fade_from, fade_to;                       /* and what is farther than this fades */
    int depth_only;
    struct { float c[3], dir[3]; } light[LIGHTS + 1];
    int lights;                                     /* those with a direction; the next is from everywhere */
    float look[2][3];                               /* to the right and up, for a reflection */
    struct { int tile, level; float ss, ts; } tex;  /* gSPTexture's */
    uint32_t omh, oml, fill;                        /* the pixels': the modes, the combiner, the colours */
    uint32_t cc0, cc1;
    float prim[4], env[4], fogc[4], blendc[4], prim_lod, prim_z;
    float scissor[4];
    Slot slot[8];
    uint32_t bank[256];                             /* the palette banks: RGBA8 entries */
    uint64_t bank_hash[16];
    const PicturesFile *paint;
    const Vtx *vertices;                            /* gxVertices' */
} S;

/* The lens, as the last one loaded has it.
 *
 * Its depth: at a distance d it is A - B / d, -1 at the near plane, 1 at the far one and A,
 * a little more, at the end of the world. Where the far plane does not cut, that must still fit
 * into the depth buffer: all depths are drawn in by the same (depth_of), so that what is drawn
 * with the cut and without it can hide each other. */
static struct {
    float near_w;                                   /* the near plane's distance; 0: no perspective */
    float a;                                        /* A; 1 without a perspective */
    float shrink;                                   /* 2 / (A + 1) */
} s_lens;

/* the lights and the directions of a reflection, as the model at hand sees them */
static struct { float dir[LIGHTS][3], look[2][3]; } s_model;
static int s_model_old;                             /* a matrix or a light has changed since */

/* ---- the list before, for a picture between the two ------------------------------- */
static const Frame *s_frame, *s_older;              /* the list drawn; the one before, NULL: not blended */
static float s_k;                                   /* how far from the one before to this, 0 to 1 */
static int s_scrolls;                               /* the rectangles are a map's tiles, moved by s_scroll */
static float s_scroll[2];

static float mixf(float a, float b)    { return a + (b - a) * s_k; }
static double mixd(double a, double b) { return a + (b - a) * (double)s_k; }

/* ---- the window --------------------------------------------------------------------- */
static float s_seen[4] = { 0, 0, SCREEN_W, SCREEN_H };   /* what is seen: left, top, right, bottom */
static float s_wide = 1, s_tall = 1;                /* that, against the console's screen */
static float s_finer = 1;                           /* the picture's pixels to a dot */
static float s_grow = 1;                            /* this window's dots to one of the list's (GX_SHAPE) */

/* a vertex as it was loaded. cx, cy, cz: clip space before the viewport, for clipping;
 * in v, x and y are dots of the picture times w */
typedef struct { RdrVtx v; float cx, cy, cz; } Clip;
typedef struct { Clip c; int off; } Vert;           /* off: the sides of the view it lies outside */
static Vert s_vtx[SLOTS];

static float depth_of(float z, float w) { return (z + w) * s_lens.shrink - w; }

/* ---- matrices ------------------------------------------------------------------------ */
static void m4_mul(M4 *r, const M4 *a, const M4 *b)
{
    M4 t;
    int i, j;
    for (i = 0; i < 4; i++)
        for (j = 0; j < 4; j++)
            t.m[i][j] = a->m[i][0] * b->m[0][j] + a->m[i][1] * b->m[1][j] + a->m[i][2] * b->m[2][j] +
                        a->m[i][3] * b->m[3][j];
    *r = t;
}

/* from 16.16 */
static void m4_load(M4 *r, const Mtx *m)
{
    int i, j;
    for (i = 0; i < 4; i++)
        for (j = 0; j < 4; j++)
            r->m[i][j] = m->m[i][j] / 65536.0;
}

static void mvp_update(void)
{
    m4_mul(&S.mvp, &S.mv[S.mvn], &S.proj);
}

static double dot3(const double *a, const double *b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }

/* a matrix's turn as a quaternion, and the lengths of its rows; one that mirrors has its first
 * row turned round and that length negative. 0: it is no turn, but something bent */
static int turn_of(const M4 *m, double q[4], double len[3])
{
    double r[3][3], det, l;
    int i, j;
    for (i = 0; i < 3; i++) {
        len[i] = sqrt(dot3(m->m[i], m->m[i]));
        if (!(len[i] > 1e-6))
            return 0;
        for (j = 0; j < 3; j++)
            r[i][j] = m->m[i][j] / len[i];
    }
    if (fabs(dot3(r[0], r[1])) > 0.02 || fabs(dot3(r[1], r[2])) > 0.02 || fabs(dot3(r[0], r[2])) > 0.02)
        return 0;
    det = r[0][0] * (r[1][1] * r[2][2] - r[1][2] * r[2][1]) - r[0][1] * (r[1][0] * r[2][2] - r[1][2] * r[2][0]) +
          r[0][2] * (r[1][0] * r[2][1] - r[1][1] * r[2][0]);
    if (det < 0) {
        len[0] = -len[0];
        for (j = 0; j < 3; j++)
            r[0][j] = -r[0][j];
    }
    l = r[0][0] + r[1][1] + r[2][2];
    if (l > 0) {
        l = sqrt(l + 1) * 2;
        q[3] = l / 4;
        q[0] = (r[1][2] - r[2][1]) / l;
        q[1] = (r[2][0] - r[0][2]) / l;
        q[2] = (r[0][1] - r[1][0]) / l;
    } else {
        int a = r[0][0] > r[1][1] ? (r[0][0] > r[2][2] ? 0 : 2) : (r[1][1] > r[2][2] ? 1 : 2);
        int b = (a + 1) % 3, c = (a + 2) % 3;
        l = sqrt(fmax(1 + r[a][a] - r[b][b] - r[c][c], 1e-12)) * 2;
        q[a] = l / 4;
        q[b] = (r[a][b] + r[b][a]) / l;
        q[c] = (r[a][c] + r[c][a]) / l;
        q[3] = (r[b][c] - r[c][b]) / l;
    }
    return 1;
}

static void turn_make(M4 *m, const double q[4], const double len[3])
{
    double x = q[0], y = q[1], z = q[2], w = q[3];
    double r[3][3] = {
        { 1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w) },
        { 2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w) },
        { 2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x * x + y * y) }
    };
    int i, j;
    for (i = 0; i < 3; i++)
        for (j = 0; j < 3; j++)
            m->m[i][j] = r[i][j] * len[i];
}

/* the rows drawn straight from one to the other, and given back the length they lose on the way:
 * for what is no plain turn. What turns by a right angle or more stands as it does now */
static void rows_between(M4 *m, const M4 *a)
{
    double r[3][3];
    int i, j;
    for (i = 0; i < 3; i++) {
        double la = sqrt(dot3(a->m[i], a->m[i])), lb = sqrt(dot3(m->m[i], m->m[i])), l;
        if (dot3(a->m[i], m->m[i]) < 0)
            return;
        for (j = 0; j < 3; j++)
            r[i][j] = mixd(a->m[i][j], m->m[i][j]);
        l = sqrt(dot3(r[i], r[i]));
        for (j = 0; j < 3 && l > 0; j++)
            r[i][j] *= mixd(la, lb) / l;
    }
    for (i = 0; i < 3; i++)
        memcpy(m->m[i], r[i], sizeof r[i]);
}

/* m, between a matrix of the list before and it: the place goes straight, the turn the short way
 * round, the size evenly. What has turned by more than a third of a round, or was turned inside
 * out, stands as it does now */
#define TURN_MOST 0.5                                 /* the cosine of half that */
static void m4_between(M4 *m, const M4 *a)
{
    double qa[4], qb[4], la[3], lb[3], q[4], d, ka, kb, l;
    int i;
    for (i = 0; i < 3; i++)
        m->m[3][i] = mixd(a->m[3][i], m->m[3][i]);
    if (!memcmp(a->m, m->m, 3 * sizeof a->m[0]))
        return;
    if (!turn_of(a, qa, la) || !turn_of(m, qb, lb)) {
        rows_between(m, a);
        return;
    }
    if ((la[0] < 0) != (lb[0] < 0))
        return;
    d = qa[0] * qb[0] + qa[1] * qb[1] + qa[2] * qb[2] + qa[3] * qb[3];
    ka = 1 - (double)s_k;
    kb = s_k;
    if (fabs(d) < TURN_MOST)
        ka = 0, kb = 1;
    else if (fabs(d) < 0.9999) {
        double t = acos(fabs(d)), s = sin(t);
        ka = sin(ka * t) / s;
        kb = sin(kb * t) / s;
    }
    if (d < 0)
        ka = -ka;
    for (i = 0; i < 4; i++)
        q[i] = qa[i] * ka + qb[i] * kb;
    l = sqrt(q[0] * q[0] + q[1] * q[1] + q[2] * q[2] + q[3] * q[3]);
    if (!(l > 1e-9))
        return;
    for (i = 0; i < 4; i++)
        q[i] /= l;
    for (i = 0; i < 3; i++)
        lb[i] = mixd(la[i], lb[i]);
    turn_make(m, q, lb);
}

/* a lens is loaded: how it counts depth */
static void lens_set(const M4 *m)
{
    s_lens.near_w = 0;
    s_lens.a = s_lens.shrink = 1;
    if (m->m[2][3] != 0 && m->m[3][3] == 0) {
        double a = m->m[2][2] / m->m[2][3];           /* z / w, however far */
        double b = m->m[3][2];                        /* z = a * w + b; -w at the near plane */
        if (a > 0 && b < 0) {
            s_lens.near_w = (float)(-b / (a + 1));
            s_lens.a = (float)a;
            s_lens.shrink = a > 1 ? (float)(2 / (a + 1)) : 1;
        }
    }
}

/* o: the same command in the list before, NULL for none (here and below) */
static void matrix(const Gfx *c, const Gfx *o)
{
    M4 m;
    int i, j, lens = (c->x & G_MTX_PROJECTION) && (c->x & G_MTX_LOAD);
    m4_load(&m, (const Mtx *)c->p);
    if (o) {
        M4 a;
        m4_load(&a, (const Mtx *)o->p);
        if (!lens)
            m4_between(&m, &a);
        else
            for (i = 0; i < 4; i++)
                for (j = 0; j < 4; j++)
                    m.m[i][j] = mixd(a.m[i][j], m.m[i][j]);
    }
    if (c->x & G_MTX_PROJECTION) {
        if (lens) {
            S.proj = m;
            lens_set(&m);
        } else {
            m4_mul(&S.proj, &m, &S.proj);
        }
    } else {
        if ((c->x & G_MTX_PUSH) && S.mvn < STACK) {
            S.mv[S.mvn + 1] = S.mv[S.mvn];
            S.mvn++;
        }
        if (c->x & G_MTX_LOAD)
            S.mv[S.mvn] = m;
        else
            m4_mul(&S.mv[S.mvn], &m, &S.mv[S.mvn]);
        s_model_old = 1;
    }
    mvp_update();
    if (s_log)
        fprintf(stderr, "mtx %d  %.3f %.3f %.3f %.3f | %.3f %.3f %.3f %.3f | %.3f %.3f %.3f %.3f | %.3f %.3f %.3f %.3f\n",
                c->x, m.m[0][0], m.m[0][1], m.m[0][2], m.m[0][3], m.m[1][0], m.m[1][1], m.m[1][2], m.m[1][3],
                m.m[2][0], m.m[2][1], m.m[2][2], m.m[2][3], m.m[3][0], m.m[3][1], m.m[3][2], m.m[3][3]);
}

/* ---- light -------------------------------------------------------------------------- */
static void direction(float out[3], const void *record)
{
    const int8_t *d = (const int8_t *)record + 8;
    int i;
    for (i = 0; i < 3; i++)
        out[i] = d[i] / 127.0f;
}

/* a direction of the world as a model that stands turned sees it, one long */
static void to_model(float out[3], const float dir[3])
{
    const M4 *m = &S.mv[S.mvn];
    double v[3], l;
    int j;
    for (j = 0; j < 3; j++)
        v[j] = m->m[j][0] * dir[0] + m->m[j][1] * dir[1] + m->m[j][2] * dir[2];
    l = sqrt(dot3(v, v));
    for (j = 0; j < 3; j++)
        out[j] = l > 0 ? (float)(v[j] / l) : 0;
}

static void model_directions(void)
{
    int i;
    if (!s_model_old)
        return;
    s_model_old = 0;
    for (i = 0; i < S.lights; i++)
        to_model(s_model.dir[i], S.light[i].dir);
    to_model(s_model.look[0], S.look[0]);
    to_model(s_model.look[1], S.look[1]);
}

/* the light on a vertex; with a reflection, its texture coordinates */
static void vertex_light(RdrVtx *o, const Vtx_tn *p)
{
    float n[3], c[3];
    int i, k;
    for (k = 0; k < 3; k++) {
        n[k] = p->n[k] / 127.0f;
        c[k] = S.light[S.lights].c[k];
    }
    for (i = 0; i < S.lights; i++) {
        const float *d = s_model.dir[i];
        float l = n[0] * d[0] + n[1] * d[1] + n[2] * d[2];
        for (k = 0; k < 3 && l > 0; k++)
            c[k] += S.light[i].c[k] * l;
    }
    o->r = fminf(c[0], 1);
    o->g = fminf(c[1], 1);
    o->b = fminf(c[2], 1);
    if (S.geom & G_TEXTURE_GEN) {                     /* 1024 texels from one side to the other */
        float at[2];
        for (k = 0; k < 2; k++) {
            const float *d = s_model.look[k];
            float l = fminf(1, fmaxf(-1, n[0] * d[0] + n[1] * d[1] + n[2] * d[2]));
            at[k] = S.geom & G_TEXTURE_GEN_LINEAR ? acosf(-l) * 325.94931f : (l + 1) * 512;
        }
        o->s = at[0] * S.tex.ss / 65536.0f;
        o->t = at[1] * S.tex.ts / 65536.0f;
    }
}

/* ---- vertices -------------------------------------------------------------------------- */
/* a texture coordinate, 32 to a texel, scaled; the console kept whole 32nds */
static float texcoord(int v, int old, float scale)
{
    if (v != old && v - old < 512 && old - v < 512)   /* (one that jumps farther started over) */
        return mixf((float)old, (float)v) * scale / 65536.0f / 32.0f;
    return floorf((float)v * scale / 65536.0f) / 32.0f;
}

static void load_vertices(const Vtx *src, const Vtx *old, int n, int v0)
{
    const M4 *m = &S.mvp;
    int i, lit = (S.geom & G_LIGHTING) != 0;
    if (!src)
        return;
    if (lit)
        model_directions();
    for (i = 0; i < n && v0 + i < SLOTS; i++) {
        const Vtx_t *p = &src[i].v, *q = old ? &old[i].v : p;
        Vert *v = &s_vtx[v0 + i];
        RdrVtx *o = &v->c.v;
        double x = mixd(q->ob[0], p->ob[0]), y = mixd(q->ob[1], p->ob[1]), z = mixd(q->ob[2], p->ob[2]);
        float cx = (float)(x * m->m[0][0] + y * m->m[1][0] + z * m->m[2][0] + m->m[3][0]);
        float cy = (float)(x * m->m[0][1] + y * m->m[1][1] + z * m->m[2][1] + m->m[3][1]);
        float cz = (float)(x * m->m[0][2] + y * m->m[1][2] + z * m->m[2][2] + m->m[3][2]);
        float cw = (float)(x * m->m[0][3] + y * m->m[1][3] + z * m->m[2][3] + m->m[3][3]);
        v->c.cx = cx;
        v->c.cy = cy;
        v->c.cz = cz;
        o->x = cx * S.vp.sx + cw * (S.vp.tx - s_seen[0]);
        o->y = -cy * S.vp.sy + cw * (S.vp.ty - s_seen[1]);
        o->z = depth_of(cz, cw);
        o->w = cw;
        v->off = (cx < -cw) | (cx > cw) << 1 | (cy < -cw) << 2 | (cy > cw) << 3 |
                 (s_lens.near_w > 0 ? cw <= 0 : cz < -cw) << 4 | (S.far_cut && cz > cw) << 5 | (cz < -cw) << 6;
        o->s = texcoord(p->tc[0], q->tc[0], S.tex.ss);
        o->t = texcoord(p->tc[1], q->tc[1], S.tex.ts);
        if (lit) {
            vertex_light(o, &src[i].n);
        } else {
            o->r = mixf(q->cn[0], p->cn[0]) / 255.0f;
            o->g = mixf(q->cn[1], p->cn[1]) / 255.0f;
            o->b = mixf(q->cn[2], p->cn[2]) / 255.0f;
        }
        o->a = mixf(q->cn[3], p->cn[3]) / 255.0f;
        if (S.geom & G_FOG) {                         /* the fog, by depth, takes the alpha's place */
            float f = cw > 0 ? cz / cw * (float)S.fog_mul + (float)S.fog_ofs : 0;
            o->a = (f < 0 ? 0 : f > 255 ? 255 : f) / 255.0f;
        }
    }
}

static void rgba32f(uint32_t c, float out[4])
{
    out[0] = (float)(c >> 24) / 255.0f;
    out[1] = (float)((c >> 16) & 0xFF) / 255.0f;
    out[2] = (float)((c >> 8) & 0xFF) / 255.0f;
    out[3] = (float)(c & 0xFF) / 255.0f;
}

/* whether the vertices of some slots all lie off one side of the view */
static int all_off(int first, int last)
{
    int off = 63, i;
    for (i = first; i <= last && i < SLOTS; i++)
        off &= s_vtx[i].off;
    return first <= last && first < SLOTS && off != 0;
}

/* Whether the vertex in a slot is no farther than a depth of the console's (GX_NEARER). A picture
 * with more pixels to a dot shows a thing as large as the console did when it was nearer by as
 * much: so it counts */
static int nearer(int slot, uint32_t depth)
{
    const Clip *c = &s_vtx[slot & (SLOTS - 1)].c;
    float z;
    if (c->v.w <= 0)
        return 1;
    z = c->cz / c->v.w;
    if (s_lens.near_w > 0)
        z = s_lens.a - (s_lens.a - z) * fmaxf(s_finer, 1);
    return (z * 511 + 511) * 65536.0f <= (float)depth;
}

/* ---- the pixels' state --------------------------------------------------------------- */
static RdrState s_tri, s_tri_far;                   /* what triangles are drawn under; and those that fade */
static int s_tri_old = 1;                           /* ... and a command since has changed it */
static int s_depth_used;                            /* depth was written since it was last cleared */

/* ---- textures: the game's images, as the commands bind them -------------------------- */
#define FNV_START 14695981039346656037ull

static uint64_t fnv(const void *data, size_t n, uint64_t h)
{
    const uint8_t *p = (const uint8_t *)data;
    size_t i;
    for (i = 0; i < n; i++)
        h = (h ^ p[i]) * 1099511628211ull;
    return h;
}

static void palette_banks(int first, int n, const SbkPalette *p)
{
    int i, b, changed = 0;
    if (!p)
        return;
    for (i = 0; i < n && i < p->n && first + i < 256; i++)
        if (S.bank[first + i] != p->c[i]) {
            S.bank[first + i] = p->c[i];
            changed = 1;
        }
    if (!changed)
        return;
    for (b = first >> 4; b <= (first + n - 1) >> 4 && b < 16; b++)
        S.bank_hash[b] = fnv(&S.bank[b * 16], 64, FNV_START);
}

/* The renderer's textures, kept by what they were made from. What the game makes for one
 * tick may lie where another did: its gen, a hash of its colours, tells them apart, and
 * colours that went through the banks are hashed there. What no picture has used for a
 * while is let go; a full run of places gives up the one unused the longest. */
#define TEXCACHE 4096                                 /* a power of two */
#define TEXPROBE 8
#define TEXKEEP  600                                  /* pictures */
static struct { uint64_t key; int tex, w, h, holes; uint32_t used, frame; } s_cache[TEXCACHE];
static uint32_t s_cache_clock, s_frames;

/* one axis of a slot's texture: the texels its wrap can reach */
static int tile_size(int window, int mask, int mode)
{
    int n = window;
    if (mask && (!(mode & G_TX_CLAMP) || (1 << mask) < n))
        n = 1 << mask;
    return n < 1 ? 1 : n > 1024 ? 1024 : n;
}

static uint64_t texture_key(const Slot *s, int w, int h)
{
    const SbkImage *im = s->img;
    struct { const void *img, *px, *pal; uint32_t igen, pgen; int iw, ih, ox, oy, w, h; } d;
    uint64_t key;
    memset(&d, 0, sizeof d);
    d.img = im;
    d.ox = s->ox;
    d.oy = s->oy;
    d.w = w;
    d.h = h;
    if (im) {
        d.px = im->indexed ? (const void *)im->idx : (const void *)im->rgba;
        d.igen = im->gen;
        d.iw = im->w;
        d.ih = im->h;
        if (im->indexed) {
            d.pal = s->pal;
            if (s->pal)
                d.pgen = s->pal->gen;
        }
    }
    key = fnv(&d, sizeof d, FNV_START);
    if (im && im->indexed && !s->pal)                 /* the banks it reads */
        key = im->ci4 ? fnv(&S.bank_hash[s->palno & 15], sizeof S.bank_hash[0], key)
                      : fnv(S.bank_hash, sizeof S.bank_hash, key);
    return key;
}

/* the w by h pixels of a slot's image from its window's first texel, as RGBA8: a texel
 * outside the image is its nearest edge's */
static void expand(const Slot *s, int w, int h, uint32_t *out)
{
    const SbkImage *im = s->img;
    int x, y;
    if (!im || im->w < 1 || im->h < 1) {
        memset(out, 0, (size_t)w * (size_t)h * 4);
        return;
    }
    for (y = 0; y < h; y++) {
        int sy = s->oy + y < im->h ? s->oy + y : im->h - 1;
        size_t row = (size_t)sy * (size_t)im->w;
        for (x = 0; x < w; x++) {
            int sx = s->ox + x < im->w ? s->ox + x : im->w - 1;
            uint32_t c;
            if (!im->indexed) {
                c = im->rgba[row + (size_t)sx];
            } else {
                int i = im->idx[row + (size_t)sx];
                if (s->pal)
                    c = i < s->pal->n ? s->pal->c[i] : 0;
                else
                    c = S.bank[im->ci4 ? (s->palno & 15) << 4 | (i & 15) : i];
            }
            *out++ = c;
        }
    }
}

static int slot_texture(const Slot *s, int *pw, int *ph, int *holes)
{
    int w = tile_size(s->w, s->masks, s->cms), h = tile_size(s->h, s->maskt, s->cmt);
    uint64_t key = texture_key(s, w, h);
    int at = (int)((key ^ key >> 32) & (TEXCACHE - 1)), best = at, i;
    uint32_t oldest = 0xFFFFFFFFu, *rgba;
    *pw = w;
    *ph = h;
    for (i = 0; i < TEXPROBE; i++) {
        int k = (at + i) & (TEXCACHE - 1);
        if (!s_cache[k].tex) {
            if (oldest)
                best = k;
            oldest = 0;
        } else if (s_cache[k].key == key && s_cache[k].w == w && s_cache[k].h == h) {
            s_cache[k].used = ++s_cache_clock;
            s_cache[k].frame = s_frames;
            *holes |= s_cache[k].holes;
            return s_cache[k].tex;
        } else if (s_cache[k].used < oldest) {
            oldest = s_cache[k].used;
            best = k;
        }
    }
    rgba = (uint32_t *)malloc((size_t)w * (size_t)h * 4);
    if (!rgba)
        return 0;
    expand(s, w, h, rgba);
    if (s_cache[best].tex)
        rdr_texture_free(s_cache[best].tex);
    s_cache[best].tex = rdr_texture((const uint8_t *)rgba, w, h);
    s_cache[best].key = key;
    s_cache[best].w = w;
    s_cache[best].h = h;
    s_cache[best].holes = 0;
    for (i = 0; i < w * h && !s_cache[best].holes; i++)
        s_cache[best].holes = sbk_rgba_a(rgba[i]) != 255;
    *holes |= s_cache[best].holes;
    s_cache[best].used = ++s_cache_clock;
    s_cache[best].frame = s_frames;
    if (s_texdump) {
        static int n;
        char path[512];
        snprintf(path, sizeof path, "%s/tex%05d_h%d_%s_%dx%d_pal%d.png", s_texdump, n++, s_cache[best].tex,
                 s->img ? s->img->indexed ? "ci" : "rgba" : "none", w, h, s->palno);
        png_write(path, (const uint8_t *)rgba, w, h, w * 4, PNG_RGBA);
    }
    free(rgba);
    return s_cache[best].tex;
}

/* the end of a frame: what none has used for a while goes */
static void textures_trim(void)
{
    int i;
    for (i = 0; i < TEXCACHE; i++)
        if (s_cache[i].tex && s_frames - s_cache[i].frame > TEXKEEP) {
            rdr_texture_free(s_cache[i].tex);
            s_cache[i].tex = 0;
        }
}

/* a binding's records */
static void bind_texture(const Gfx *c)
{
    Slot *s = &S.slot[c->x & 7];
    s->img = (const SbkImage *)c->p;
    s->ox = (int)(c->a & 0xFFFF);
    s->oy = (int)(c->a >> 16);
    if (!c->p && c->b == GX_OF_PAINT && S.paint && S.paint->image_count > 0)
        s->img = S.paint->images[0];
    s->pal = s->img ? s->img->pal : NULL;
}

static void bind_wrap(const Gfx *c)
{
    Slot *s = &S.slot[c->x & 7];
    s->cms = c->y;
    s->cmt = c->z;
    s->masks = (int)(c->a & 15);
    s->maskt = (int)((c->a >> 8) & 15);
    s->shifts = (int)((c->a >> 16) & 15);
    s->shiftt = (int)((c->a >> 24) & 15);
    s->palno = (int)c->b & 15;
}

/* a window's origin between two ticks; a picture that repeats may have started over */
static float origin_between(int a, int b, int mask)
{
    int round = mask ? 4 << mask : 0, d = b - a;
    if (round && d > round / 2)
        a += round;
    else if (round && d < -round / 2)
        a -= round;
    return mixf((float)a, (float)b);
}

static void bind_window(const Gfx *c, const Gfx *o)
{
    Slot *s = &S.slot[c->x & 7];
    s->s0 = (int16_t)c->a;
    s->t0 = (int16_t)(c->a >> 16);
    if (o) {
        s->s0 = origin_between((int16_t)o->a, (int16_t)c->a, s->masks);
        s->t0 = origin_between((int16_t)(o->a >> 16), (int16_t)(c->a >> 16), s->maskt);
    }
    s->w = (int)(c->b & 0xFFFF);
    s->h = (int)(c->b >> 16);
}

/* ---- the state a primitive draws under ------------------------------------------------- */
#define Z RDR_CC_ZERO
static const uint8_t CC_A[16] = { RDR_CC_COMBINED, RDR_CC_TEXEL0, RDR_CC_TEXEL1, RDR_CC_PRIM, RDR_CC_SHADE,
                                  RDR_CC_ENV, RDR_CC_ONE, RDR_CC_NOISE, Z, Z, Z, Z, Z, Z, Z, Z };
static const uint8_t CC_B[16] = { RDR_CC_COMBINED, RDR_CC_TEXEL0, RDR_CC_TEXEL1, RDR_CC_PRIM, RDR_CC_SHADE,
                                  RDR_CC_ENV, RDR_CC_KEYCENTER, RDR_CC_K4, Z, Z, Z, Z, Z, Z, Z, Z };
static const uint8_t CC_C[32] = { RDR_CC_COMBINED, RDR_CC_TEXEL0, RDR_CC_TEXEL1, RDR_CC_PRIM, RDR_CC_SHADE,
                                  RDR_CC_ENV, RDR_CC_KEYSCALE, RDR_CC_COMBINED_A, RDR_CC_TEXEL0_A,
                                  RDR_CC_TEXEL1_A, RDR_CC_PRIM_A, RDR_CC_SHADE_A, RDR_CC_ENV_A,
                                  RDR_CC_LOD_FRAC, RDR_CC_PRIM_LOD_FRAC, RDR_CC_K5,
                                  Z, Z, Z, Z, Z, Z, Z, Z, Z, Z, Z, Z, Z, Z, Z, Z };
static const uint8_t CC_D[8] = { RDR_CC_COMBINED, RDR_CC_TEXEL0, RDR_CC_TEXEL1, RDR_CC_PRIM, RDR_CC_SHADE,
                                 RDR_CC_ENV, RDR_CC_ONE, Z };
static const uint8_t AC_ABD[8] = { RDR_CC_COMBINED, RDR_CC_TEXEL0, RDR_CC_TEXEL1, RDR_CC_PRIM, RDR_CC_SHADE,
                                   RDR_CC_ENV, RDR_CC_ONE, Z };
static const uint8_t AC_C[8] = { RDR_CC_LOD_FRAC, RDR_CC_TEXEL0, RDR_CC_TEXEL1, RDR_CC_PRIM, RDR_CC_SHADE,
                                 RDR_CC_ENV, RDR_CC_PRIM_LOD_FRAC, Z };
#undef Z

/* each half of the mux, to a cycle's inputs */
static void combine_first(uint8_t rgb[4], uint8_t a[4])
{
    rgb[0] = CC_A[(S.cc0 >> 20) & 15];
    rgb[1] = CC_B[(S.cc1 >> 28) & 15];
    rgb[2] = CC_C[(S.cc0 >> 15) & 31];
    rgb[3] = CC_D[(S.cc1 >> 15) & 7];
    a[0] = AC_ABD[(S.cc0 >> 12) & 7];
    a[1] = AC_ABD[(S.cc1 >> 12) & 7];
    a[2] = AC_C[(S.cc0 >> 9) & 7];
    a[3] = AC_ABD[(S.cc1 >> 9) & 7];
}

static void combine_second(uint8_t rgb[4], uint8_t a[4])
{
    rgb[0] = CC_A[(S.cc0 >> 5) & 15];
    rgb[1] = CC_B[(S.cc1 >> 24) & 15];
    rgb[2] = CC_C[S.cc0 & 31];
    rgb[3] = CC_D[(S.cc1 >> 6) & 7];
    a[0] = AC_ABD[(S.cc1 >> 21) & 7];
    a[1] = AC_ABD[(S.cc1 >> 3) & 7];
    a[2] = AC_C[(S.cc1 >> 18) & 7];
    a[3] = AC_ABD[S.cc1 & 7];
}

/* the second cycle sees the two texels the other way round */
static uint8_t other_texel(uint8_t c)
{
    return c == RDR_CC_TEXEL0 ? RDR_CC_TEXEL1 : c == RDR_CC_TEXEL1 ? RDR_CC_TEXEL0
         : c == RDR_CC_TEXEL0_A ? RDR_CC_TEXEL1_A : c == RDR_CC_TEXEL1_A ? RDR_CC_TEXEL0_A : c;
}

static int uses_texel(const RdrState *st, int which)
{
    int t = which ? RDR_CC_TEXEL1 : RDR_CC_TEXEL0, ta = which ? RDR_CC_TEXEL1_A : RDR_CC_TEXEL0_A;
    int c, k;
    for (c = 0; c < st->cycle; c++)
        for (k = 0; k < 4; k++)
            if (st->cc.rgb[c][k] == t || st->cc.rgb[c][k] == ta || st->cc.a[c][k] == t)
                return 1;
    return 0;
}

/* a tile's 4-bit shift as a scale: down by up to 10 bits, else up */
static float shift_scale(int shift)
{
    return shift <= 10 ? 1.0f / (float)(1 << shift) : (float)(1 << (16 - shift));
}

static void fill_tile(RdrTile *rt, int t, int *holes)
{
    const Slot *s = &S.slot[t];
    rt->tex = slot_texture(s, &rt->w, &rt->h, holes);
    rt->s0 = s->s0 / 4.0f;
    rt->t0 = s->t0 / 4.0f;
    rt->sscale = shift_scale(s->shifts);
    rt->tscale = shift_scale(s->shiftt);
    rt->clamp_s = (s->cms & G_TX_CLAMP) != 0 || s->masks == 0;
    rt->clamp_t = (s->cmt & G_TX_CLAMP) != 0 || s->maskt == 0;
    rt->mirror_s = (s->cms & G_TX_MIRROR) != 0;
    rt->mirror_t = (s->cmt & G_TX_MIRROR) != 0;
    rt->mask_s = (int16_t)(s->masks ? 1 << s->masks : 0);
    rt->mask_t = (int16_t)(s->maskt ? 1 << s->maskt : 0);
    rt->clamp_w = (int16_t)s->w;
    rt->clamp_h = (int16_t)s->h;
}

/* the blender's equation, P * A + M * B, and what becomes of the pixel's coverage */
static void blender(RdrState *st)
{
    uint32_t bl = S.oml >> 16;
    int p = (bl >> 14) & 3, a = (bl >> 10) & 3, m = (bl >> 6) & 3, b = (bl >> 2) & 3;
    int cvg_x_alpha = (S.oml & 0x1000) != 0;
    st->aa = (S.oml & 0x8) != 0;
    st->force_bl = (S.oml & 0x4000) != 0;
    if (st->cycle == 2) {
        st->fog_blend = p == 3 && a == 2;             /* the first cycle: the fog, by the shade's alpha */
        p = (bl >> 12) & 3;                           /* the second mixes with the picture */
        a = (bl >> 8) & 3;
        m = (bl >> 4) & 3;
        b = bl & 3;
    }
    if (p == 0 && m == 1 && a != 3 && b == 0 && st->force_bl) {
        st->blend_mode = RDR_BLEND_ALPHA;             /* IN * A + MEM * (1 - A) */
        st->blend_alpha = a;                          /* A: 0 the pixel's, 1 the fog's, 2 the shade's */
    } else if (p == 0 && m == 1 && a != 3 && b == 2 && st->force_bl) {
        st->blend_mode = RDR_BLEND_ADD;
        st->blend_alpha = a;
    } else if (p == 1 && m == 1) {
        st->blend_mode = RDR_BLEND_MEM;
    } else {                                          /* (without FORCE_BL the picture shows only where */
        st->blend_mode = RDR_BLEND_OPAQUE;            /* an edge covers part of a pixel) */
    }
    st->alpha_compare = (S.oml & 3) == 1 ? 1 : (S.oml & 3) == 3 ? 2 : 0;
    /* The texture edge modes multiply the coverage by the pixel's alpha: with
     * antialiasing a triangle's pixel is drawn whole from an eighth on, and a
     * rectangle's texel mixes in by its alpha, one of none not at all; without, it
     * is cut at half. */
    if (cvg_x_alpha && st->aa && st->blend_mode == RDR_BLEND_OPAQUE) {
        st->blend_mode = RDR_BLEND_ALPHA;
        st->alpha_compare = 4;
        st->cvg_x_alpha = 1;
    } else if (cvg_x_alpha && !st->alpha_compare) {
        st->alpha_compare = 3;
    }
}

/* what is cut away around what is drawn: the scissor, from the picture's corner */
static void cut(float out[4])
{
    int i;
    for (i = 0; i < 4; i++)
        out[i] = S.scissor[i] - s_seen[i & 1];
}

/* the state now; triangles 0 for a rectangle, which has a depth only when the mode takes it from
 * gDPSetPrimDepth */
static void state(RdrState *st, int tile0, int triangles)
{
    int k, t0, t1, lod = (S.omh >> G_MDSFT_TEXTLOD) & 1;
    memset(st, 0, sizeof *st);
    st->cycle = ((S.omh >> G_MDSFT_CYCLETYPE) & 3) == 1 ? 2 : 1;
    if (st->cycle == 2) {
        combine_first(st->cc.rgb[0], st->cc.a[0]);
        combine_second(st->cc.rgb[1], st->cc.a[1]);
        for (k = 0; k < 4; k++) {
            st->cc.rgb[1][k] = other_texel(st->cc.rgb[1][k]);
            st->cc.a[1][k] = other_texel(st->cc.a[1][k]);
        }
    } else {
        combine_second(st->cc.rgb[0], st->cc.a[0]);   /* one cycle runs the mux's second half */
    }
    memcpy(st->prim, S.prim, sizeof st->prim);
    memcpy(st->env, S.env, sizeof st->env);
    memcpy(st->fog, S.fogc, sizeof st->fog);
    memcpy(st->blend, S.blendc, sizeof st->blend);
    cut(st->scissor);
    st->prim_lod_frac = S.prim_lod;
    t0 = uses_texel(st, 0);
    t1 = uses_texel(st, 1);
    if (t0)
        fill_tile(&st->tile[0], tile0 & 7, &st->holes);
    if (t1)                                           /* the next slot, or with LOD on and no level the same */
        fill_tile(&st->tile[1], (lod && S.tex.level == 0 ? tile0 : tile0 + 1) & 7, &st->holes);
    if (lod && S.tex.level > 0 && (t0 || t1)) {
        st->lod_levels = S.tex.level + 1;
        for (k = 0; k < st->lod_levels; k++)
            fill_tile(&st->lod[k], (tile0 + k) & 7, &st->holes);
    }
    /* The averaging filter is the three-point one but in the very middle of four
     * texels, which only the rectangles of the shrunk sprites aim at: they get the
     * mean of the four, which there is what the bilinear one gives. */
    k = (S.omh >> G_MDSFT_TEXTFILT) & 3;
    st->filter = !(k & 2) ? RDR_POINT : (k & 1) && !triangles ? RDR_BILINEAR : RDR_THREE_POINT;
    blender(st);
    if (triangles && st->alpha_compare == 4)
        st->alpha_compare = 5;                        /* (a rectangle's edges mix in as they are) */
    if (triangles ? (S.geom & G_ZBUFFER) != 0 : (S.oml & G_ZS_PRIM) != 0) {
        st->z_test = (S.oml & 0x10) != 0;
        st->z_write = (S.oml & 0x20) != 0;
        st->z_decal = ((S.oml >> 10) & 3) == 3;
    }
    st->rect_z = depth_of(S.prim_z, 1);
}

/* ---- triangles -------------------------------------------------------------------------- */
/* A pixel was drawn when any of 8 samples in it (4 lines, 2 across) fell inside the
 * triangle, so a seam between meshes narrower than a pixel never opened. The same
 * is had by first drawing the triangle grown by half a pixel of the picture (its
 * edges pushed out, and cut to its box grown as much, so that a sharp corner makes
 * no spike), a hair behind the triangle itself: it fills a seam and never paints
 * over a neighbour that shares an edge. What is grown on looks as the triangle does at its
 * edge, and lies neither nearer than the triangle's plane goes on nor than that edge, so that
 * one seen from its side, or from behind, does not come out around those before it.
 * Triangles of under a pixel are left alone, and those whose picture has holes: what is
 * grown would be seen through them. Returns the polygon's vertex count (0: not grown). */
#define BEHIND 1e-3f                                  /* of the way from the edge to the end of the world */
static int grow(const RdrVtx v[3], RdrVtx out[8])
{
    float x[3], y[3], iw[3], nx[3], ny[3], px[16], py[16], qx[16], qy[16];
    float box[4], cross, by = 0.5f / fmaxf(s_finer, 1);
    int k, n, e;
    for (k = 0; k < 3; k++) {
        if (v[k].w <= 0.001f)
            return 0;
        iw[k] = 1.0f / v[k].w;
        x[k] = v[k].x * iw[k];
        y[k] = v[k].y * iw[k];
    }
    cross = (x[1] - x[0]) * (y[2] - y[0]) - (y[1] - y[0]) * (x[2] - x[0]);
    if (!(fabsf(cross) >= 2.0f))
        return 0;
    for (k = 0; k < 3; k++) {                         /* edge k: vertex k to k + 1, outward normal */
        int j = (k + 1) % 3, o = (k + 2) % 3;
        float dx = x[j] - x[k], dy = y[j] - y[k], l = sqrtf(dx * dx + dy * dy);
        nx[k] = -dy / l;
        ny[k] = dx / l;
        if (nx[k] * (x[o] - x[k]) + ny[k] * (y[o] - y[k]) > 0) {   /* away from the third vertex */
            nx[k] = -nx[k];
            ny[k] = -ny[k];
        }
    }
    for (k = 0; k < 3; k++) {                         /* vertex k joins edges k - 1 and k */
        int i = (k + 2) % 3;
        float d = 1.0f + nx[i] * nx[k] + ny[i] * ny[k], f = by / (d < 1e-4f ? 1e-4f : d);
        px[k] = x[k] + (nx[i] + nx[k]) * f;
        py[k] = y[k] + (ny[i] + ny[k]) * f;
    }
    box[0] = fminf(x[0], fminf(x[1], x[2])) - by;
    box[1] = fmaxf(x[0], fmaxf(x[1], x[2])) + by;
    box[2] = fminf(y[0], fminf(y[1], y[2])) - by;
    box[3] = fmaxf(y[0], fmaxf(y[1], y[2])) + by;
    n = 3;
    for (e = 0; e < 4 && n > 0; e++) {                /* cut to the box, one side at a time */
        const float *c = e < 2 ? px : py;
        float sign = e & 1 ? -1.0f : 1.0f;
        int m = 0;
        for (k = 0; k < n; k++) {
            int j = (k + 1) % n;
            float dk = (c[k] - box[e]) * sign, dj = (c[j] - box[e]) * sign;
            if (dk >= 0) {
                qx[m] = px[k];
                qy[m++] = py[k];
            }
            if ((dk >= 0) != (dj >= 0)) {
                float t = dk / (dk - dj);
                qx[m] = px[k] + (px[j] - px[k]) * t;
                qy[m++] = py[k] + (py[j] - py[k]) * t;
            }
        }
        n = m > 8 ? 8 : m;
        memcpy(px, qx, sizeof(float) * (size_t)n);
        memcpy(py, qy, sizeof(float) * (size_t)n);
    }
    for (k = 0; k < n; k++) {                         /* each corner's attributes, from the triangle's edge */
        float l0 = ((x[1] - px[k]) * (y[2] - py[k]) - (y[1] - py[k]) * (x[2] - px[k])) / cross;
        float l1 = ((x[2] - px[k]) * (y[0] - py[k]) - (y[2] - py[k]) * (x[0] - px[k])) / cross;
        float l2 = 1.0f - l0 - l1, plane = l0 * v[0].z * iw[0] + l1 * v[1].z * iw[1] + l2 * v[2].z * iw[2], all, w;
        RdrVtx *o = &out[k];
        l0 = fmaxf(l0, 0);
        l1 = fmaxf(l1, 0);
        l2 = fmaxf(l2, 0);
        all = l0 + l1 + l2;
        l0 /= all;
        l1 /= all;
        l2 /= all;
        w = 1.0f / (l0 * iw[0] + l1 * iw[1] + l2 * iw[2]);
#define PERSP(f)  ((l0 * v[0].f * iw[0] + l1 * v[1].f * iw[1] + l2 * v[2].f * iw[2]) * w)
#define SHADE(f)  (l0 * v[0].f + l1 * v[1].f + l2 * v[2].f)
        o->w = w;
        o->x = px[k] * w;
        o->y = py[k] * w;
        o->z = PERSP(z);
        o->z = fmaxf(plane * w + 2e-4f * w, o->z + (w - o->z) * BEHIND);   /* the hair behind */
        o->s = PERSP(s);
        o->t = PERSP(t);
        o->r = SHADE(r);                              /* (the shade is linear on the screen) */
        o->g = SHADE(g);
        o->b = SHADE(b);
        o->a = SHADE(a);
#undef PERSP
#undef SHADE
    }
    return n;
}

/* a convex polygon of up to 9 corners */
/* what reaches the renderer, larger when it is of a window of another shape (GX_SHAPE) */
static RdrState grown(const RdrState *st)
{
    RdrState out = *st;
    int i;
    for (i = 0; i < 4; i++)
        out.scissor[i] *= s_grow;
    return out;
}

static void triangles(const RdrState *st, RdrVtx *v, int n)
{
    RdrState big;
    int i;
    if (s_grow == 1) {
        rdr_triangles(st, v, n);
        return;
    }
    big = grown(st);
    for (i = 0; i < n; i++) {
        v[i].x *= s_grow;
        v[i].y *= s_grow;
    }
    rdr_triangles(&big, v, n);
}

static void rect(const RdrState *st, const float r[4], float s, float t, float dsdx, float dtdy, int fill, const float rgba[4])
{
    RdrState big;
    if (s_grow == 1) {
        rdr_rect(st, r[0], r[1], r[2], r[3], s, t, dsdx, dtdy, fill, rgba);
        return;
    }
    big = grown(st);
    rdr_rect(&big, r[0] * s_grow, r[1] * s_grow, r[2] * s_grow, r[3] * s_grow, s, t, dsdx / s_grow, dtdy / s_grow, fill, rgba);
}

#define CORNERS 12
static void polygon(const RdrState *st, const RdrVtx *p, int n)
{
    RdrVtx out[3 * CORNERS];
    int k, m = 0;
    for (k = 1; k + 1 < n; k++) {
        out[m++] = p[0];
        out[m++] = p[k];
        out[m++] = p[k + 1];
    }
    if (m)
        triangles(st, out, m);
}

/* how far a vertex lies inside one side of the view. The left, right, top and bottom are
 * let out (the scissor cuts them to the pixel), as far as the console's were: twice its
 * screen, for the colours run straight over the screen from corner to corner, so that where a
 * triangle is cut shows in its shade; and in a wider window a little, so that no cut edge shows.
 *
 * Where the window shows more than the console's screen, the flat near plane would cut the ground
 * under the eye and beside it, which is close by its depth and not by its distance. What is there
 * and beside all that the console showed is drawn up to the eye (near_pieces). */
#define GUARD 0.03125f
#define CONSOLE_CUT 2.0f
#define SIDE_NEAR 0x01u
#define SIDE_FAR  0x02u
#define SIDES     0x3Cu                               /* the four around */
#define SIDE_EYE  0x40u
#define SIDE_UNDER 0x80u
static float inside(const Clip *c, int side)
{
    float x = s_lens.near_w / s_wide, y = s_lens.near_w / s_tall;   /* the console's edges at the near plane */
    switch (side) {
    case 0:  return c->v.w + c->cz;                   /* near */
    case 1:  return c->v.w - c->cz;                   /* far */
    case 2:  return c->v.w * fmaxf(CONSOLE_CUT / s_wide, 1 + GUARD) + c->cx;
    case 3:  return c->v.w * fmaxf(CONSOLE_CUT / s_wide, 1 + GUARD) - c->cx;
    case 4:  return c->v.w * fmaxf(CONSOLE_CUT / s_tall, 1 + GUARD) + c->cy;
    case 5:  return c->v.w * fmaxf(CONSOLE_CUT / s_tall, 1 + GUARD) - c->cy;
    case 6:  return c->v.w - s_lens.near_w * 0.01f;   /* before the eye, */
    case 7:  return -c->v.w - c->cz;                  /* and nearer than the near plane */
    case 8:  return c->cx - x;                        /* there: to the right of what the console saw, */
    case 9:  return x - c->cx;                        /* the rest */
    case 10: return -c->cx - x;                       /* to the left */
    case 11: return x + c->cx;
    case 12: return c->cy - y;                        /* above */
    default: return -c->cy - y;                       /* and below */
    }
}

static Clip between(const Clip *a, const Clip *b, float t)
{
    Clip o;
#define MIX(f) o.f = a->f + (b->f - a->f) * t
    MIX(v.x);
    MIX(v.y);
    MIX(v.z);
    MIX(v.w);
    MIX(v.s);
    MIX(v.t);
    MIX(v.r);
    MIX(v.g);
    MIX(v.b);
    MIX(v.a);
    MIX(cx);
    MIX(cy);
    MIX(cz);
#undef MIX
    return o;
}

/* the part of a polygon of n corners that lies inside some sides (their bits), as a polygon
 * of up to CORNERS; how many it has (0: none is) */
static int clip(Clip p[CORNERS], int n, unsigned sides)
{
    Clip q[2 * CORNERS];
    int side, k;
    for (side = 0; side < 14 && n; side++) {
        int m = 0, out = 0;
        float d[CORNERS];
        if (!(sides >> side & 1))
            continue;
        for (k = 0; k < n; k++) {
            d[k] = inside(&p[k], side);
            out |= !(d[k] >= 0);
        }
        if (!out)
            continue;
        for (k = 0; k < n; k++) {
            int j = (k + 1) % n;
            if (d[k] >= 0)
                q[m++] = p[k];
            /* always from the end inside to the one outside, so that two triangles
             * that share an edge cut it at the same point */
            if (d[k] >= 0 && !(d[j] >= 0))
                q[m++] = between(&p[k], &p[j], d[k] / (d[k] - d[j]));
            else if (!(d[k] >= 0) && d[j] >= 0)
                q[m++] = between(&p[j], &p[k], d[j] / (d[j] - d[k]));
        }
        if (m < 3)
            return 0;
        n = m > CORNERS ? CORNERS : m;
        memcpy(p, q, sizeof *p * (size_t)n);
    }
    return n;
}

/* the state for triangles, found again only when a command has changed it. They are cut to the
 * viewport as well as to the scissor. */
static void tri_state(void)
{
    if (!s_tri_old)
        return;
    s_tri_old = 0;
    state(&s_tri, S.tex.tile, 1);
    s_tri.scissor[0] = fmaxf(s_tri.scissor[0], S.vp.tx - fabsf(S.vp.sx) - s_seen[0]);
    s_tri.scissor[1] = fmaxf(s_tri.scissor[1], S.vp.ty - fabsf(S.vp.sy) - s_seen[1]);
    s_tri.scissor[2] = fminf(s_tri.scissor[2], S.vp.tx + fabsf(S.vp.sx) - s_seen[0]);
    s_tri.scissor[3] = fminf(s_tri.scissor[3], S.vp.ty + fabsf(S.vp.sy) - s_seen[1]);
    if (S.depth_only) {                               /* no colour, whatever its texels are */
        float sc[4];
        memcpy(sc, s_tri.scissor, sizeof sc);
        memset(&s_tri, 0, sizeof s_tri);
        memcpy(s_tri.scissor, sc, sizeof sc);
        s_tri.cycle = 1;
        s_tri.blend_mode = RDR_BLEND_MEM;
        s_tri.z_write = 1;
    }
    /* what fades is mixed with what is behind it, also where the mode would cover that */
    s_tri_far = s_tri;
    s_tri_far.fade_from = S.fade_from;
    s_tri_far.fade_to = S.fade_to;
    s_tri_far.force_bl = 1;
    if (s_tri.blend_mode == RDR_BLEND_OPAQUE) {
        s_tri_far.blend_mode = RDR_BLEND_ALPHA;
        s_tri_far.blend_alpha = 3;
    }
    if (s_log)
        fprintf(stderr, "state geom %08X omh %08X oml %08X cc %06X %08X tex %d %dx%d filter %d blend %d ac %d z %d%d fog %d scissor %.2f,%.2f-%.2f,%.2f\n",
                S.geom, S.omh, S.oml, S.cc0, S.cc1, s_tri.tile[0].tex, s_tri.tile[0].w, s_tri.tile[0].h, s_tri.filter,
                s_tri.blend_mode, s_tri.alpha_compare, s_tri.z_test, s_tri.z_write, s_tri.fog_blend,
                s_tri.scissor[0], s_tri.scissor[1], s_tri.scissor[2], s_tri.scissor[3]);
}

/* How much nearer a decal is drawn than it lies: as much as the console let the two surfaces differ.
 * That was what the depth changes over a dot, in whole steps of its depth, taken up to the next power
 * of two. */
#define DEPTH_STEPS 16352.0f                          /* from the middle of the depths to an end */
#define DECAL_LEAST 2e-6f
#define DECAL_MOST  (1.0f / 16)                       /* (for one seen edge on) */
static float decal_pull(const RdrVtx *p, int n)
{
    float x[3], y[3], z[3], area = 0, dx, dy;
    int k, i;
    for (k = 1; k + 1 < n; k++) {
        for (i = 0; i < 3; i++) {
            const RdrVtx *v = &p[i ? k + i - 1 : 0];
            x[i] = v->x / v->w;
            y[i] = v->y / v->w;
            z[i] = v->z / v->w;
        }
        area = (x[1] - x[0]) * (y[2] - y[0]) - (y[1] - y[0]) * (x[2] - x[0]);
        if (fabsf(area) > 1e-3f)
            break;
    }
    if (!(fabsf(area) > 1e-3f))
        return DECAL_LEAST;
    dx = ((z[1] - z[0]) * (y[2] - y[0]) - (z[2] - z[0]) * (y[1] - y[0])) / area;
    dy = ((z[2] - z[0]) * (x[1] - x[0]) - (z[1] - z[0]) * (x[2] - x[0])) / area;
    dx = floorf((fabsf(dx) + fabsf(dy)) * DEPTH_STEPS);
    dy = dx < 1 ? 1 : exp2f(floorf(log2f(dx)) + 1);
    return fminf(DECAL_LEAST + dy / DEPTH_STEPS, DECAL_MOST);
}

static void corners_draw(const Clip *p, int n)
{
    RdrVtx poly[CORNERS];
    int k, fades = 0, gone = S.fade_to > S.fade_from;
    for (k = 0; k < n; k++) {
        poly[k] = p[k].v;
        if (S.fade_to > S.fade_from) {
            fades |= poly[k].w > S.fade_from;
            gone &= poly[k].w >= S.fade_to;
        }
        if (S.oml & G_ZS_PRIM)
            poly[k].z = s_tri.rect_z * poly[k].w;
        if (S.depth_only)                             /* (what stays cleared is behind all of it) */
            poly[k].z = fminf(poly[k].z, 0.999f * poly[k].w);
    }
    if (gone && !S.depth_only)
        return;
    s_depth_used |= s_tri.z_write;
    if (s_tri.z_decal && s_tri.z_test) {
        float pull = decal_pull(poly, n);
        for (k = 0; k < n; k++)
            poly[k].z -= pull * poly[k].w;
    }
    if (fades && !S.depth_only) {
        polygon(&s_tri_far, poly, n);
        return;
    }
    if (s_tri.aa && s_tri.z_test && !s_tri.z_decal &&
        (s_tri.blend_mode == RDR_BLEND_OPAQUE || (s_tri.alpha_compare == 5 && !s_tri.holes))) {
        for (k = 1; k + 1 < n; k++) {                 /* not translucent: its coverage first */
            RdrVtx t[3], grown[8];
            t[0] = poly[0];
            t[1] = poly[k];
            t[2] = poly[k + 1];
            polygon(&s_tri, grown, grow(t, grown));
        }
    }
    polygon(&s_tri, poly, n);
}

/* what of a triangle is before the near plane and beside the console's view: up to four
 * pieces around that, at the least depth */
static void near_pieces(const Clip t[3])
{
    static const unsigned piece[4] = { 1u << 8, 1u << 10, 1u << 9 | 1u << 11 | 1u << 12, 1u << 9 | 1u << 11 | 1u << 13 };
    Clip all[CORNERS], p[CORNERS];
    int i, k, m, n;
    memcpy(all, t, 3 * sizeof *t);
    n = clip(all, 3, SIDE_UNDER | SIDE_EYE | SIDES);
    for (i = 0; i < 4 && n; i++) {
        memcpy(p, all, sizeof *p * (size_t)n);
        m = clip(p, n, piece[i]);
        for (k = 0; k < m; k++)
            p[k].v.z = -p[k].v.w;
        if (m)
            corners_draw(p, m);
    }
}

static void triangle(int a, int b, int c)
{
    const Vert *v[3];
    Clip p[CORNERS];
    int k, n = 3, off;
    if (a >= SLOTS || b >= SLOTS || c >= SLOTS)
        return;
    v[0] = &s_vtx[a];
    v[1] = &s_vtx[b];
    v[2] = &s_vtx[c];
    s_tris++;
    if ((s_only >= 0 && s_tris > s_only) || s_tris <= s_skip)
        return;
    if (v[0]->off & v[1]->off & v[2]->off & 63)
        return;                                       /* wholly off one side */
    if (S.geom & G_CULL_BOTH) {
        /* det(x, y, w) is the area on the screen times w0 w1 w2: its sign is the facing,
         * for a triangle that reaches behind the eye as well. y runs down. */
        const RdrVtx *d = &v[0]->c.v, *e = &v[1]->c.v, *f = &v[2]->c.v;
        double det = (double)d->x * ((double)e->y * f->w - (double)f->y * e->w) -
                     (double)d->y * ((double)e->x * f->w - (double)f->x * e->w) +
                     (double)d->w * ((double)e->x * f->y - (double)f->x * e->y);
        if (((S.geom & G_CULL_BACK) && det >= 0) || ((S.geom & G_CULL_FRONT) && det <= 0))
            return;
    }
    for (k = 0; k < 3; k++) {
        p[k] = v[k]->c;
        if (!(S.geom & G_SHADING_SMOOTH)) {           /* flat: the first vertex's colour (the alpha its own) */
            p[k].v.r = v[0]->c.v.r;
            p[k].v.g = v[0]->c.v.g;
            p[k].v.b = v[0]->c.v.b;
        }
    }
    tri_state();
    off = v[0]->off | v[1]->off | v[2]->off;
    if ((off & 64) && s_lens.near_w > 0 && (s_wide > 1 || s_tall > 1))
        near_pieces(p);
    if (off && !(n = clip(p, 3, SIDE_NEAR | SIDES | (S.far_cut ? SIDE_FAR : 0))))
        return;
    if (s_log)
        fprintf(stderr, "tri #%d  %.1f,%.1f %.1f,%.1f %.1f,%.1f  w %.2f %.2f %.2f  %d corners\n", s_tris,
                p[0].v.x / p[0].v.w, p[0].v.y / p[0].v.w, p[1].v.x / p[1].v.w, p[1].v.y / p[1].v.w,
                p[2].v.x / p[2].v.w, p[2].v.y / p[2].v.w, p[0].v.w, p[1].v.w, p[2].v.w, n);
    corners_draw(p, n);
}

/* ---- rectangles ------------------------------------------------------------------------ */
/* two corners, in quarter dots with a sign */
static void corners(const Gfx *c, float r[4])
{
    r[0] = (float)(int16_t)c->a / 4;
    r[1] = (float)(int16_t)(c->a >> 16) / 4;
    r[2] = (float)(int16_t)c->b / 4;
    r[3] = (float)(int16_t)(c->b >> 16) / 4;
}

/* What is made larger for fingers (GX_ZOOM): a rectangle goes with all of its line of the menu,
 * by where its middle is */
static struct {
    float k;                                          /* 0: nothing is */
    float x, y, to_x, to_y;
    int rows;
    float top, pitch, by_x, by_y;
} s_zoom;

static void zoom(const Gfx *c)
{
    memset(&s_zoom, 0, sizeof s_zoom);
    if (!c->x)
        return;
    s_zoom.k = (float)(c->y | c->z << 8) / 256;
    s_zoom.x = (float)(int16_t)c->a;
    s_zoom.y = (float)(int16_t)(c->a >> 16);
    s_zoom.to_x = (float)(int16_t)c->b;
    s_zoom.to_y = (float)(int16_t)(c->b >> 16);
}

static void zoom_rows(const Gfx *c)
{
    s_zoom.rows = c->x;
    s_zoom.top = (float)(int16_t)c->a;
    s_zoom.pitch = (float)(int16_t)(c->a >> 16);
    s_zoom.by_x = (float)(int16_t)c->b;
    s_zoom.by_y = (float)(int16_t)(c->b >> 16);
}

/* r on the screen, larger; from: where the list has it, by which its row is found */
static void zoomed(float r[4], const float from[4])
{
    float row = 0;
    int i;
    if (s_zoom.k <= 0)
        return;
    if (s_zoom.rows > 1 && s_zoom.pitch > 0)
        row = fminf(fmaxf(floorf(((from[1] + from[3]) / 2 - s_zoom.top) / s_zoom.pitch), 0), (float)(s_zoom.rows - 1));
    for (i = 0; i < 4; i++)
        r[i] = i & 1 ? s_zoom.to_y + (r[i] - s_zoom.y) * s_zoom.k + row * s_zoom.by_y
                     : s_zoom.to_x + (r[i] - s_zoom.x) * s_zoom.k + row * s_zoom.by_x;
}

/* where a rectangle command's rectangle is in the picture */
static void rect_find(const Gfx *c, const Gfx *o, float r[4])
{
    float is[4];
    int i;
    corners(c, r);
    memcpy(is, r, sizeof is);
    if (s_scrolls) {
        for (i = 0; i < 4; i++)
            r[i] += s_scroll[i & 1];
    } else if (o) {
        float a[4];
        corners(o, a);
        for (i = 0; i < 4; i++)
            r[i] = mixf(a[i], r[i]);
    }
    zoomed(r, is);
    for (i = 0; i < 4; i++)
        r[i] -= s_seen[i & 1];
}

/* textured: the first texel in 32nds, the steps a dot in 1024ths */
static void rect_tex(const Gfx *c, const Gfx *o, uint32_t st0, uint32_t steps)
{
    RdrState st;
    int tile = c->x;
    float r[4], is[4];
    float s = (float)(int16_t)(st0 >> 16) / 32.0f, t = (float)(int16_t)st0 / 32.0f;
    float dsdx = (float)(int16_t)(steps >> 16) / 1024.0f, dtdy = (float)(int16_t)steps / 1024.0f;
    state(&st, tile, 0);
    rect_find(c, o, r);
    corners(c, is);
    if ((o && !s_scrolls) || s_zoom.k > 0) {          /* (it may grow between two ticks) */
        if (fabsf((r[2] - r[0]) - (is[2] - is[0])) > 1e-3f && r[2] > r[0])
            dsdx *= (is[2] - is[0]) / (r[2] - r[0]);
        if (fabsf((r[3] - r[1]) - (is[3] - is[1])) > 1e-3f && r[3] > r[1])
            dtdy *= (is[3] - is[1]) / (r[3] - r[1]);
    }
    s_depth_used |= st.z_write;
    if (s_log)
        fprintf(stderr, "texrect %.2f,%.2f-%.2f,%.2f st %.2f,%.2f step %.3f,%.3f omh %08X oml %08X cc %06X %08X slot %d tex %d %dx%d filter %d blend %d ac %d\n",
                r[0], r[1], r[2], r[3], s, t, dsdx, dtdy, S.omh, S.oml, S.cc0, S.cc1,
                tile, st.tile[0].tex, st.tile[0].w, st.tile[0].h, st.filter, st.blend_mode, st.alpha_compare);
    rect(&st, r, s, t, dsdx, dtdy, 0, NULL);
}

/* one colour, inside the scissor or everywhere */
static void rect_colour(const float r[4], const float c[4], int scissor)
{
    RdrState st;
    memset(&st, 0, sizeof st);
    st.cycle = 1;
    if (scissor)
        cut(st.scissor);
    else
        memcpy(st.scissor, r, sizeof st.scissor);
    if (s_log)
        fprintf(stderr, "colour %.2f,%.2f-%.2f,%.2f %.2f %.2f %.2f\n", r[0], r[1], r[2], r[3], c[0], c[1], c[2]);
    rect(&st, r, 0, 0, 0, 0, 1, c);
}

/* the combiner's colour, without a texture; rest: only where the depth is as it was cleared */
static void rect_fill(const Gfx *c, const Gfx *o, int rest)
{
    RdrState st;
    float r[4];
    rect_find(c, o, r);
    if (!rest && ((S.omh >> G_MDSFT_CYCLETYPE) & 3) == 3) {   /* the fill cycle: the lower right is in it */
        unsigned v = S.fill >> 16;
        float colour[4] = { (float)(v >> 11 & 31) / 31.0f, (float)(v >> 6 & 31) / 31.0f, (float)(v >> 1 & 31) / 31.0f, 1 };
        r[2] += 1;
        r[3] += 1;
        rect_colour(r, colour, 1);
        return;
    }
    state(&st, 0, 0);
    memset(st.tile, 0, sizeof st.tile);
    memset(st.lod, 0, sizeof st.lod);
    st.lod_levels = 0;
    if (rest) {
        st.z_test = 1;
        st.z_write = st.z_decal = 0;
        st.rect_z = 0.99999f;
    }
    s_depth_used |= st.z_write;
    if (s_log)
        fprintf(stderr, "%s %.2f,%.2f-%.2f,%.2f oml %08X cc %06X %08X prim %.2f %.2f %.2f %.2f\n", rest ? "rest" : "fillrect",
                r[0], r[1], r[2], r[3], S.oml, S.cc0, S.cc1, S.prim[0], S.prim[1], S.prim[2], S.prim[3]);
    rect(&st, r, 0, 0, 0, 0, 2, NULL);
}

/* the depth of a part of the picture, to the farthest */
static void clear_depth(const Gfx *c)
{
    float r[4];
    RdrState st;
    if (!s_depth_used)
        return;                                       /* it is there already, all of it */
    rect_find(c, NULL, r);
    if (r[0] <= 0 && r[1] <= 0 && r[2] >= s_seen[2] - s_seen[0] && r[3] >= s_seen[3] - s_seen[1]) {
        rdr_clear_depth();
        s_depth_used = 0;
        return;
    }
    memset(&st, 0, sizeof st);
    memcpy(st.scissor, r, sizeof st.scissor);
    st.cycle = 1;                                     /* a part: the farthest depth drawn there, no colour */
    st.blend_mode = RDR_BLEND_MEM;
    st.z_write = 1;
    st.rect_z = 1;
    rect(&st, r, 0, 0, 0, 0, 2, NULL);
}

static void clear_colour(const Gfx *c)
{
    float r[4], colour[4] = { c->x / 255.0f, c->y / 255.0f, c->z / 255.0f, 1 };
    rect_find(c, NULL, r);
    rect_colour(r, colour, 0);
}

/* a net of coloured points */
static void shades(const Gfx *c)
{
    const Vtx *net = (const Vtx *)c->p;
    RdrState st;
    int i, k, column, row;
    memset(&st, 0, sizeof st);
    st.cycle = 1;
    for (i = 0; i < 2; i++) {
        st.cc.rgb[i][0] = st.cc.rgb[i][1] = st.cc.rgb[i][2] = RDR_CC_ZERO;
        st.cc.a[i][0] = st.cc.a[i][1] = st.cc.a[i][2] = RDR_CC_ZERO;
        st.cc.rgb[i][3] = st.cc.a[i][3] = RDR_CC_SHADE;
    }
    st.blend_mode = RDR_BLEND_ALPHA;
    st.force_bl = 1;
    cut(st.scissor);
    for (row = 0; row + 1 < c->y; row++) {
        for (column = 0; column + 1 < c->x; column++) {
            RdrVtx v[4];
            for (k = 0; k < 4; k++) {   /* round the field */
                const Vtx_t *p = &net[(row + (k >> 1)) * c->x + column + (k == 1 || k == 2)].v;
                memset(&v[k], 0, sizeof v[k]);
                v[k].x = (float)p->ob[0] - s_seen[0];
                v[k].y = (float)p->ob[1] - s_seen[1];
                v[k].w = 1;
                v[k].r = p->cn[0] / 255.0f;
                v[k].g = p->cn[1] / 255.0f;
                v[k].b = p->cn[2] / 255.0f;
                v[k].a = p->cn[3] / 255.0f;
            }
            polygon(&st, v, 4);
        }
    }
}

/* ---- the list ---------------------------------------------------------------------- */
static void viewport(const Vp_t *v, const Vp_t *o)
{
    if (!o)
        o = v;
    S.vp.sx = mixf((float)o->vscale[0], (float)v->vscale[0]) / 4;
    S.vp.sy = mixf((float)o->vscale[1], (float)v->vscale[1]) / 4;
    S.vp.tx = mixf((float)o->vtrans[0], (float)v->vtrans[0]) / 4;
    S.vp.ty = mixf((float)o->vtrans[1], (float)v->vtrans[1]) / 4;
    if (s_log)
        fprintf(stderr, "viewport %g by %g at %g, %g\n", S.vp.sx * 2, S.vp.sy * 2, S.vp.tx, S.vp.ty);
}

static void other_mode(uint32_t *mode, const Gfx *c)
{
    uint32_t mask = (c->y >= 32 ? 0xFFFFFFFFu : (1u << c->y) - 1) << (c->x & 31);
    *mode = (*mode & ~mask) | c->a;                   /* (a bit outside its field lands too) */
}

/* a command no list should hold: named once, by its number, and passed over */
static void unknown(int op)
{
    static uint8_t told[256];
    if (!told[op & 0xFF]) {
        told[op & 0xFF] = 1;
        fprintf(stderr, "drawer: unknown command %d\n", op);
    }
}

/* a tiled map's place against the tick before's, the short way round */
#define SCROLL_MOST 32                                /* dots: as far as the tiles beyond the edge reach */
static void scroll(const Gfx *c, const Gfx *o)
{
    int i;
    s_scrolls = 1;
    s_scroll[0] = s_scroll[1] = 0;
    for (i = 0; i < 2 && o; i++) {
        int d = (int16_t)(c->a >> i * 16) - (int16_t)(o->a >> i * 16), round = (int16_t)(c->b >> i * 16);
        if (round > 0 && d > round / 2)
            d -= round;
        else if (round > 0 && d < -round / 2)
            d += round;
        if (d >= -SCROLL_MOST && d <= SCROLL_MOST)
            s_scroll[i] = (float)-d * (1 - s_k);
    }
}

/* a colour between two ticks */
static uint32_t colour_between(uint32_t a, uint32_t b)
{
    uint32_t c = 0;
    int s;
    for (s = 0; s < 32; s += 8)
        c |= (uint32_t)(mixf((float)(a >> s & 255), (float)(b >> s & 255)) + 0.5f) << s;
    return c;
}

static void light_direction(float out[3], const void *now, const void *old)
{
    direction(out, now);
    if (old) {
        float a[3];
        int i;
        direction(a, old);
        for (i = 0; i < 3; i++)
            out[i] = mixf(a[i], out[i]);
    }
    s_model_old = 1;
}

static void light(const Gfx *c)
{
    const uint8_t *p = (const uint8_t *)c->p;
    int i, n = c->x - 1;
    if (n < 0 || n > LIGHTS || !p)
        return;
    for (i = 0; i < 3; i++)
        S.light[n].c[i] = p[i] / 255.0f;
    light_direction(S.light[n].dir, p, NULL);
}

static void light_colour(const Gfx *c)
{
    float f[4];
    if (c->x < 1 || c->x > LIGHTS + 1)
        return;
    rgba32f(c->a, f);
    memcpy(S.light[c->x - 1].c, f, sizeof S.light[0].c);
}

/* From here on the list is of a window that showed across by down dots, or of this one. The
 * middle stays where it is; what is seen of the other is as much of it as has this one's shape */
static void shape(float across, float down)
{
    const float *own = s_frame->seen;
    float w = own[2] - own[0], h = own[3] - own[1], cx = (own[0] + own[2]) / 2, cy = (own[1] + own[3]) / 2;
    s_finer /= s_grow;
    s_grow = across > 0 && down > 0 ? fmaxf(w / across, h / down) : 1;
    s_finer *= s_grow;
    s_seen[0] = cx - w / s_grow / 2;
    s_seen[1] = cy - h / s_grow / 2;
    s_seen[2] = cx + w / s_grow / 2;
    s_seen[3] = cy + h / s_grow / 2;
    if (s_grow == 1)
        memcpy(s_seen, own, sizeof s_seen);
    s_wide = (across > 0 ? across : w) / SCREEN_W;
    s_tall = (down > 0 ? down : h) / SCREEN_H;
    memcpy(S.scissor, s_seen, sizeof S.scissor);
    s_tri_old = 1;
}

static void run(const Gfx *g)
{
    const Gfx *stack[STACK];
    int sp = 0;
    while (g) {
        const Gfx *c = g++, *o = NULL;
        if (sp == 0 && s_older && c >= s_frame->list && c < s_frame->list + s_frame->n) {
            uint32_t m = s_frame->mate[c - s_frame->list];
            if (m)
                o = &s_older->list[m - 1];
        }
        switch (c->op) {
        /* what is drawn */
        case GX_VTX:
            load_vertices(c->p ? (const Vtx *)c->p : S.vertices ? S.vertices + c->a : NULL,
                          o ? (const Vtx *)o->p : NULL, c->x, c->y);
            continue;
        case GX_TRI1:
            triangle(c->x, c->y, c->z);
            continue;
        case GX_TRI2:
            triangle(c->x, c->y, c->z);
            triangle((c->a >> 16) & 0xFF, (c->a >> 8) & 0xFF, c->a & 0xFF);
            continue;
        case GX_TEXRECT:                              /* its coordinates follow */
            rect_tex(c, o, g[0].a, g[1].a);
            g += 2;
            continue;
        case GX_FILLRECT:
            rect_fill(c, o, 0);
            continue;
        case GX_REST:
            rect_fill(c, NULL, 1);
            continue;
        case GX_CLEAR_DEPTH:
            clear_depth(c);
            continue;
        case GX_CLEAR_COLOUR:
            clear_colour(c);
            continue;
        case GX_BLUR:
            rdr_blur();
            continue;
        case GX_SHADES:
            shades(c);
            continue;

        /* whose it is (frames.c has looked at that) */
        case GX_OF:
        case GX_VIEW:
            s_scrolls = 0;
            continue;
        case GX_SCROLL:
            scroll(c, o);
            continue;
        case GX_ZOOM:
            zoom(c);
            continue;
        case GX_ZOOM_ROWS:
            zoom_rows(c);
            continue;

        /* where the list goes on */
        case GX_CALL:
            if (!c->p)
                continue;
            if (sp < STACK) {
                stack[sp++] = g;
                g = (const Gfx *)c->p;
            } else {
                fprintf(stderr, "drawer: lists called more than %d deep\n", STACK);
            }
            continue;
        case GX_NEARER:
            if (nearer(c->x, c->a))
                g = (const Gfx *)c->p;
            break;                                    /* (it may lead nowhere: below) */
        case GX_JUMP:
            g = (const Gfx *)c->p;
            break;
        case GX_CULL:
            if (!all_off(c->x, c->y))
                continue;
            g = NULL;
            break;
        case GX_END:
            g = NULL;
            break;

        /* the vertices' transform and light: no part of the state triangles are drawn under */
        case GX_MTX:
            matrix(c, o);
            continue;
        case GX_POPMTX:
            S.mvn = c->a < (uint32_t)S.mvn ? S.mvn - (int)c->a : 0;
            s_model_old = 1;
            mvp_update();
            continue;
        case GX_FOGFACTOR:
            S.fog_mul = (int16_t)(c->a >> 16);
            S.fog_ofs = (int16_t)c->a;
            continue;
        case GX_LIGHT:
            light(c);
            continue;
        case GX_LIGHTCOL:
            light_colour(c);
            continue;
        case GX_NUMLIGHTS:
            S.lights = c->x < LIGHTS ? c->x : LIGHTS;
            s_model_old = 1;
            continue;
        case GX_LOOKAT:
            light_direction(S.look[c->x & 1], c->p, o ? o->p : NULL);
            continue;
        case GX_VTXBASE:
            S.vertices = (const Vtx *)c->p;
            continue;
        case GX_FAR:
            S.far_cut = c->x != 0;
            continue;
        case GX_NOP:
            continue;

        /* that state */
        case GX_FARFADE:
            S.fade_from = (float)c->a;
            S.fade_to = (float)c->b;
            s_tri_old = 1;
            continue;
        case GX_DEPTHONLY: S.depth_only = c->x != 0; s_tri_old = 1; continue;
        case GX_PAINT:
            if (c->p)
                S.paint = (const PicturesFile *)c->p;
            continue;
        case GX_VIEWPORT:
            viewport(&((const Vp *)c->p)->vp, o ? &((const Vp *)o->p)->vp : NULL);
            s_tri_old = 1;
            continue;
        case GX_GEOM_SET: S.geom |= c->a; s_tri_old = 1; continue;
        case GX_GEOM_CLEAR: S.geom &= ~c->a; s_tri_old = 1; continue;
        case GX_OTHERMODE_H: other_mode(&S.omh, c); s_tri_old = 1; continue;
        case GX_OTHERMODE_L: other_mode(&S.oml, c); s_tri_old = 1; continue;
        case GX_SETOTHERMODE:
            S.omh = c->a;
            S.oml = c->b;
            s_tri_old = 1;
            continue;
        case GX_TEXTURE:
            S.tex.tile = c->y & 7;
            S.tex.level = c->z & 7;
            S.tex.ss = (float)(c->a >> 16);
            S.tex.ts = (float)(c->a & 0xFFFF);
            s_tri_old = 1;
            continue;
        case GX_SHAPE: {
            union { uint32_t bits; float f; } across = { c->a }, down = { c->b };
            shape(across.f, down.f);
            continue;
        }
        case GX_SCISSOR: corners(c, S.scissor); s_tri_old = 1; continue;
        case GX_BIND: bind_texture(c); s_tri_old = 1; continue;
        case GX_BIND_WRAP: bind_wrap(c); s_tri_old = 1; continue;
        case GX_WINDOW: bind_window(c, o); s_tri_old = 1; continue;
        case GX_PALETTE:
            palette_banks(c->x, c->y + 1, c->p ? (const SbkPalette *)c->p :
                          c->b == GX_OF_PAINT && S.paint && S.paint->palette_count > 0 ? S.paint->palettes[0] : NULL);
            s_tri_old = 1;
            continue;
        case GX_FILLCOLOR: S.fill = c->a; continue;
        case GX_FOGCOLOR: rgba32f(c->a, S.fogc); s_tri_old = 1; continue;
        case GX_BLENDCOLOR: rgba32f(c->a, S.blendc); s_tri_old = 1; continue;
        case GX_PRIMCOLOR:
            rgba32f(o ? colour_between(o->a, c->a) : c->a, S.prim);
            S.prim_lod = (float)c->y / 255.0f;
            s_tri_old = 1;
            continue;
        case GX_ENVCOLOR:
            rgba32f(o ? colour_between(o->a, c->a) : c->a, S.env);
            s_tri_old = 1;
            continue;
        case GX_PRIMDEPTH:                            /* 32 to one of the console's 1023 */
            S.prim_z = fminf((float)(c->a >> 16) / 32 / 511 - 1, 1);
            s_tri_old = 1;
            continue;
        case GX_COMBINE:
            S.cc0 = c->a & 0xFFFFFF;
            S.cc1 = c->b;
            s_tri_old = 1;
            continue;
        default:
            unknown(c->op);
            continue;
        }
        if (!g) {                                     /* the end of a list: back to who called it */
            if (sp == 0)
                return;
            g = stack[--sp];
        }
    }
}

/* ---- a picture ------------------------------------------------------------------------- */
/* what every list starts from */
static void state_start(void)
{
    int i;
    memset(&S, 0, sizeof S);
    for (i = 0; i < 8; i++)
        S.slot[i].w = S.slot[i].h = 1;
    for (i = 0; i < 4; i++)
        S.mv[0].m[i][i] = S.proj.m[i][i] = 1;
    mvp_update();
    S.geom = G_SHADE | G_SHADING_SMOOTH | G_CLIPPING;
    S.vp.sx = S.vp.tx = SCREEN_W / 2;
    S.vp.sy = S.vp.ty = SCREEN_H / 2;
    S.tex.ss = S.tex.ts = 65535;
    S.far_cut = 1;
    memcpy(S.scissor, s_seen, sizeof S.scissor);
    s_lens.near_w = 0;
    s_lens.a = s_lens.shrink = 1;
    s_model_old = s_tri_old = 1;
    s_scrolls = 0;
    s_zoom.k = 0;
    s_tris = 0;
    s_depth_used = 0;
    memset(s_vtx, 0, sizeof s_vtx);
}

int sbk_draw_start(void)
{
    static int started, there;
    if (started)
        return there;
    started = 1;
    s_log = getenv("SBK_DRAWLOG") != NULL;
    s_texdump = getenv("SBK_TEXDUMP");
    if (getenv("SBK_ONLYTRIS"))
        s_only = atoi(getenv("SBK_ONLYTRIS"));
    if (getenv("SBK_SKIPTRIS"))
        s_skip = atoi(getenv("SBK_SKIPTRIS"));
    there = rdr_init();
    return there;
}

void sbk_draw_frame(const Frame *f, const Frame *older, float k, int w, int h)
{
    float across = f->seen[2] - f->seen[0], down = f->seen[3] - f->seen[1];
    if (!sbk_draw_start() || w <= 0 || h <= 0)
        return;
    memcpy(s_seen, f->seen, sizeof s_seen);
    s_wide = across / SCREEN_W;
    s_tall = down / SCREEN_H;
    s_finer = fminf((float)w / across, (float)h / down);
    s_grow = 1;
    s_frame = f;
    s_older = older;
    s_k = older ? k : 1;
    s_frames++;
    state_start();
    if (s_log)
        fprintf(stderr, "---- list %u, %.3f of the way, %d by %d pixels, %.2f,%.2f-%.2f,%.2f\n", f->serial, s_k, w, h,
                s_seen[0], s_seen[1], s_seen[2], s_seen[3]);
    rdr_frame_begin(across, down, w, h);
    run(f->list);
    sbk_touch_draw(w, h, across, down);
    rdr_frame_end();
    textures_trim();
}
