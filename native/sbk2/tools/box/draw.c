/* draw.c: draws the display lists of the original as the console's two graphics processors did, into
 * a picture of 320 by 240 or whatever its colour image is wide. For picture.py; it reads
 * the memory of box.c and changes nothing in it.
 *
 * What it does as they did: places in quarters of a dot, 8 samples of coverage to a dot, colours
 * taken at a dot's upper left corner (or at its first covered sample), depth in 18 bits, kept
 * in 14, with the steepness beside it, and the depth rules for opaque, see-through and
 * decal surfaces. What it leaves out: dithering, and the video output's smoothing.
 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef uint8_t u8; typedef uint16_t u16; typedef uint32_t u32; typedef int16_t s16; typedef int32_t s32; typedef int8_t s8;
#define W 640
#define H 480
#define MIN(a, b) ((a) < (b) ? (a) : (b))
#define MAX(a, b) ((a) > (b) ? (a) : (b))
#define CLAMP(v, a, b) MIN(MAX(v, a), b)

typedef struct { float x, y, z, w, s, t, c[4]; } Vtx;
typedef struct { int fmt, siz, line, tmem, pal, cms, cmt, masks, maskt, shifts, shiftt, uls, ult, lrs, lrt; } Tile;

static const u8 *ram;
static u32 seg[16], geom, omh, oml, half1, half2;
static float proj[4][4], view[32][4][4], mvp[4][4];
static int depth, dirty;
static float vs[3], vt[3];
static Vtx vtx[80];
static struct { float c[3], d[3]; } light[12];
static int lights;
static s16 fog_mul, fog_off;
static float tex_s, tex_t;
static int tex_on, tex_tile;
static Tile tile[8];
static u8 tmem[4096];
static u32 timg, cimg, zimg, fill;
static int timg_siz, timg_w, cimg_w, cimg_siz;
static int sc[4];
static float prim[4], env[4], fogc[4], blendc[4], prim_lod;
static u32 prim_z, prim_dz;
static int cc[2][8];
u8 draw_out[H][W][4];                   /* the picture: red, green, blue, coverage - 1 */
#define out draw_out
u32 draw_z[H][W];                       /* the depths */
#define zbuf draw_z
static u16 zdz[H][W];
int draw_triangles, draw_width, draw_unknown;
u32 draw_depth;                         /* where the depth buffer is */
u32 draw_who[H][W];                     /* which triangle was drawn there last */
u32 draw_place;                         /* where the picture is drawn; set to 0 to draw one again */
u32 draw_lists[64];                     /* the lists of the picture */
int draw_list_count;
int draw_tell;                          /* the number of one to tell about; -1: of all decals */
static u32 now;                         /* where the list is read */

static u32 r32(u32 a) { a &= 0x3ffffc; return (u32)ram[a] << 24 | ram[a + 1] << 16 | ram[a + 2] << 8 | ram[a + 3]; }
static u16 r16(u32 a) { a &= 0x3ffffe; return ram[a] << 8 | ram[a + 1]; }
static u32 where(u32 a) { return (seg[a >> 24 & 15] + (a & 0xffffff)) & 0x3fffff; }

static void mul(float a[4][4], float b[4][4], float o[4][4])
{
    float t[4][4];
    int i, j, k;
    for (i = 0; i < 4; i++)
        for (j = 0; j < 4; j++)
            for (t[i][j] = 0, k = 0; k < 4; k++)
                t[i][j] += a[i][k] * b[k][j];
    memcpy(o, t, sizeof t);
}

/* ---- textures ---- */
static int tm(u32 a) { return tmem[a & 4095]; }
static void tlut(int index, float o[4])
{
    int v = tm(2048 + index * 8) << 8 | tm(2048 + index * 8 + 1);
    if ((omh >> 14 & 3) == 3) {
        o[0] = o[1] = o[2] = (v >> 8) / 255.f, o[3] = (v & 255) / 255.f;
        return;
    }
    o[0] = (v >> 11) / 31.f, o[1] = (v >> 6 & 31) / 31.f, o[2] = (v >> 1 & 31) / 31.f, o[3] = v & 1;
}
static int along(int v, int cm, int mask, int lo, int hi, int clamped)
{
    (void)lo;
    if ((cm & 2 || !mask) && clamped)
        v = CLAMP(v, 0, hi);
    if (mask) {
        if (cm & 1 && v >> mask & 1)
            v = ~v;
        v &= (1 << mask) - 1;
    }
    return v;
}
static void texel(const Tile *t, int s, int tt, float o[4])
{
    u32 a, x, v;
    s = along(s, t->cms, t->masks, t->uls, (t->lrs >> 2) - (t->uls >> 2), 1);
    tt = along(tt, t->cmt, t->maskt, t->ult, (t->lrt >> 2) - (t->ult >> 2), 1);
    a = (t->tmem + t->line * tt) * 8;
    x = tt & 1 ? 4 : 0;
    switch (t->fmt << 2 | t->siz) {
    case 0 << 2 | 2:
        a = (a + s * 2) ^ x, v = tm(a) << 8 | tm(a + 1);
        o[0] = (v >> 11) / 31.f, o[1] = (v >> 6 & 31) / 31.f, o[2] = (v >> 1 & 31) / 31.f, o[3] = v & 1;
        return;
    case 0 << 2 | 3:
        a = ((a + s * 2) ^ x) & 2047;
        o[0] = tm(a) / 255.f, o[1] = tm(a + 1) / 255.f, o[2] = tm(a + 2048) / 255.f, o[3] = tm(a + 2049) / 255.f;
        return;
    case 2 << 2 | 0: case 0 << 2 | 0:
        v = tm((a + (s >> 1)) ^ x), v = s & 1 ? v & 15 : v >> 4;
        tlut(t->pal << 4 | v, o);
        return;
    case 2 << 2 | 1: case 0 << 2 | 1:
        tlut(tm((a + s) ^ x), o);
        return;
    case 3 << 2 | 0:
        v = tm((a + (s >> 1)) ^ x), v = s & 1 ? v & 15 : v >> 4;
        o[0] = o[1] = o[2] = (v >> 1) / 7.f, o[3] = v & 1;
        return;
    case 3 << 2 | 1:
        v = tm((a + s) ^ x);
        o[0] = o[1] = o[2] = (v >> 4) / 15.f, o[3] = (v & 15) / 15.f;
        return;
    case 3 << 2 | 2:
        a = (a + s * 2) ^ x;
        o[0] = o[1] = o[2] = tm(a) / 255.f, o[3] = tm(a + 1) / 255.f;
        return;
    case 4 << 2 | 0:
        v = tm((a + (s >> 1)) ^ x), v = s & 1 ? v & 15 : v >> 4;
        o[0] = o[1] = o[2] = o[3] = v / 15.f;
        return;
    case 4 << 2 | 1:
        o[0] = o[1] = o[2] = o[3] = tm((a + s) ^ x) / 255.f;
        return;
    }
    draw_unknown++;
    o[0] = o[2] = o[3] = 1, o[1] = 0;
}
static float shifted(float v, int k) { return k < 11 ? v / (1 << k) : v * (1 << (16 - k)); }
static void sample(int n, float s, float t, float o[4])
{
    const Tile *d = &tile[n & 7];
    int is, it, k;
    float fs, ft, a[4], b[4], c[4];
    s = shifted(s, d->shifts) - d->uls / 4.f;
    t = shifted(t, d->shiftt) - d->ult / 4.f;
    s = floorf(s * 32) / 32, t = floorf(t * 32) / 32;
    is = (int)floorf(s), it = (int)floorf(t);
    if (!(omh >> 13 & 1)) {
        texel(d, is, it, o);
        return;
    }
    fs = s - is, ft = t - it;
    if ((omh >> 12 & 3) == 3 && fs == .5f && ft == .5f) {   /* the average of four */
        float e[4];
        texel(d, is, it, a), texel(d, is + 1, it, b), texel(d, is, it + 1, c), texel(d, is + 1, it + 1, e);
        for (k = 0; k < 4; k++)
            o[k] = (a[k] + b[k] + c[k] + e[k]) / 4;
        return;
    }
    texel(d, is + 1, it, b), texel(d, is, it + 1, c);
    if (fs + ft < 1) {
        texel(d, is, it, a);
        for (k = 0; k < 4; k++)
            o[k] = a[k] + fs * (b[k] - a[k]) + ft * (c[k] - a[k]);
    } else {
        texel(d, is + 1, it + 1, a);
        for (k = 0; k < 4; k++)
            o[k] = a[k] + (1 - fs) * (c[k] - a[k]) + (1 - ft) * (b[k] - a[k]);
    }
}

/* ---- the combiner: (a - b) * c + d ---- */
static void combine(const float shade[4], float t0[4], float t1[4], float comb[4])
{
    int cyc, two = (omh >> 20 & 3) == 1, k;
    for (cyc = two ? 0 : 1; cyc < 2; cyc++) {
        const int *m = cc[cyc];
        float r[4], v[4];
        const float *t = cyc && two ? t1 : t0, *u = cyc && two ? t0 : t1;
        for (k = 0; k < 3; k++) {
#define COMMON(x) (x) == 0 ? comb[k] : (x) == 1 ? t[k] : (x) == 2 ? u[k] : (x) == 3 ? prim[k] : (x) == 4 ? shade[k] : (x) == 5 ? env[k]
            v[0] = COMMON(m[0]) : m[0] == 6 ? 1 : 0;
            v[1] = COMMON(m[1]) : 0;
            v[2] = COMMON(m[2]) : m[2] == 7 ? comb[3] : m[2] == 8 ? t[3] : m[2] == 9 ? u[3] : m[2] == 10 ? prim[3] :
                   m[2] == 11 ? shade[3] : m[2] == 12 ? env[3] : m[2] == 14 ? prim_lod : 0;
            v[3] = COMMON(m[3]) : m[3] == 6 ? 1 : 0;
            r[k] = (v[0] - v[1]) * v[2] + v[3];
        }
        k = 3;
        v[0] = COMMON(m[4]) : m[4] == 6 ? 1 : 0;
        v[1] = COMMON(m[5]) : m[5] == 6 ? 1 : 0;
        v[2] = m[6] == 1 ? t[3] : m[6] == 2 ? u[3] : m[6] == 3 ? prim[3] : m[6] == 4 ? shade[3] : m[6] == 5 ? env[3] : m[6] == 6 ? prim_lod : 0;
        v[3] = COMMON(m[7]) : m[7] == 6 ? 1 : 0;
        r[3] = (v[0] - v[1]) * v[2] + v[3];
        for (k = 0; k < 4; k++)
            comb[k] = cyc ? CLAMP(r[k], 0, 1) : r[k];
    }
}

/* ---- a dot ---- */
static u32 z_kept(u32 z) { int e = 0; while (e < 7 && z >> (17 - e) & 1) e++; return z & ~((e < 6 ? 1u << (6 - e) : 1u) - 1); }
static int z_exponent(u32 z) { int e = 0; while (e < 7 && z >> (17 - e) & 1) e++; return e; }
static int high_bit(int v) { int b = 0x8000; while (b > 1 && !(v & b)) b >>= 1; return b; }

static void dot(int x, int y, int cvg, int corner, const float shade[4], float s, float t, float s1, float t1, u32 z, int dz)
{
    float t0[4] = {0}, t2[4] = {0}, comb[4] = {0}, px[4], p2[3];
    int cyc = omh >> 20 & 3, two = cyc == 1, aa = oml >> 3 & 1, k, n, overflow, blend, farther = 1, mem, a;
    u8 *o = out[y][x];
    if (x < 0 || y < 0 || x >= W || y >= H || cvg == 0 || (!aa && !corner))
        return;
    (void)s1, (void)t1;
    if (tex_on || cyc == 2) {
        sample(tex_tile, s, t, t0);
        sample(tex_tile + 1, s, t, t2);
    }
    if (cyc == 2) {
        if (oml & 1 && t0[3] < .5f)
            return;
        for (k = 0; k < 3; k++)
            o[k] = (u8)(t0[k] * 255 + .5f);
        o[3] = 7;
        draw_who[y][x] = draw_triangles;
        return;
    }
    combine(shade, t0, t2, comb);
    a = (int)(comb[3] * 255 + .5f);
    a += a == 255;
    if (oml >> 12 & 1)
        n = (a * cvg + 4) >> 3;
    else
        n = cvg << 5;
    if (oml >> 13 & 1)
        a = n;
    if (oml >> 12 & 1)
        cvg = n >> 5;
    if ((oml & 3) == 1 && a < (int)(blendc[3] * 255 + .5f))
        return;
    if (cvg == 0)
        return;
    mem = o[3];                                 /* one less than what is there */
    overflow = (mem + cvg) & 8;
    blend = oml >> 14 & 1;
    if (oml >> 4 & 1) {                         /* the depth there */
        u32 oz = zbuf[y][x];
        int dm = zdz[y][x], e = z_exponent(oz), same = 0, near, front = z < oz, max = oz == 0x3ffff, mode = oml >> 10 & 3;
        s32 d;
        if (e < 3) {
            if (dm != 0x8000)
                dm = MAX(dm << 1, 16 >> e);
            else
                same = 1, dm = 0xffff;
        }
        d = high_bit(dz | dm) << 3;
        farther = same || z + d >= oz;
        near = same || (s32)z - d <= (s32)oz;
        if (mode == 3 ? !(farther && near && !max) : mode == 2 ? !(front || max) : !(max || (overflow ? front : near)))
            return;
    }
    blend |= !overflow && aa && farther;
    for (k = 0; k < 3; k++)
        px[k] = comb[k];
    px[3] = MIN(a, 255) / 255.f;
    for (n = two ? 0 : 1; n < 2; n++) {
        int sh = two && !n ? 30 : two ? 28 : 30, P = oml >> sh & 3, A = oml >> (sh - 4) & 3, M = oml >> (sh - 8) & 3, B = oml >> (sh - 12) & 3;
        float va = A == 0 ? px[3] : A == 1 ? fogc[3] : A == 2 ? shade[3] : 0, vb = B == 0 ? 1 - va : B == 1 ? mem / 7.f * (224 / 255.f) : B == 2 ? 1 : 0;
#define COLOUR(q) ((q) == 0 ? px[k] : (q) == 1 ? o[k] / 255.f : (q) == 2 ? blendc[k] : fogc[k])
        for (k = 0; k < 3; k++) {
            float p = COLOUR(P), m = COLOUR(M);
            if (n && !blend)
                p2[k] = p;
            else if (n && !(oml >> 14 & 1))
                p2[k] = va + vb > 0 ? (p * va + m * vb) / (va + vb) : p;
            else
                p2[k] = p * va + m * vb;
        }
        if (n && oml >> 7 & 1 && !overflow)     /* colour only where the coverage comes full */
            for (k = 0; k < 3; k++)
                p2[k] = COLOUR(M);
        for (k = 0; k < 3; k++)
            px[k] = CLAMP(p2[k], 0, 1);
    }
    for (k = 0; k < 3; k++)
        o[k] = (u8)(px[k] * 255 + .5f);
    switch (oml >> 8 & 3) {
    case 0: o[3] = blend ? MIN(mem + cvg, 7) : (cvg - 1) & 7; break;
    case 1: o[3] = (mem + cvg) & 7; break;
    case 2: o[3] = 7; break;
    }
    if (oml >> 5 & 1)
        zbuf[y][x] = z_kept(z), zdz[y][x] = (u16)high_bit(dz);
    draw_who[y][x] = draw_triangles;
}

/* ---- triangles ---- */
static int steep(float zx, float zy)
{
    int v = (int)(fabsf(zx) + fabsf(zy));
    if (v & ~0x3fff)
        return 0x8000;
    if (v == 0)
        return 1;
    return v == 1 ? 3 : high_bit(v) << 1;
}
static void flat_triangle(const Vtx *a, const Vtx *b, const Vtx *c)
{
    static const float ox[8] = { 0, .5f, .25f, .75f, 0, .5f, .25f, .75f }, oy[8] = { 0, 0, .25f, .25f, .5f, .5f, .75f, .75f };
    const Vtx *v[3] = { a, b, c };
    float X[3], Y[3], area, g[10][3], q[10][3];
    int i, k, x, y, x0, x1, y0, y1, dz;
    for (i = 0; i < 3; i++) {
        float iw = 1 / v[i]->w;
        X[i] = floorf((v[i]->x * iw * vs[0] + vt[0]) * 4) / 4;
        Y[i] = floorf((vt[1] - v[i]->y * iw * vs[1]) * 4) / 4;
        q[0][i] = CLAMP(v[i]->z * iw * vs[2] + vt[2], 0, 1023) * 32;
        for (k = 0; k < 4; k++)
            q[1 + k][i] = v[i]->c[k];
        q[5][i] = iw, q[6][i] = v[i]->s * iw, q[7][i] = v[i]->t * iw;
        if (!(omh >> 19 & 1))
            q[5][i] = 1, q[6][i] = v[i]->s, q[7][i] = v[i]->t;
    }
    area = (X[1] - X[0]) * (Y[2] - Y[0]) - (X[2] - X[0]) * (Y[1] - Y[0]);
    if (area == 0)
        return;
    if ((geom & 0x400 && area > 0) || (geom & 0x200 && area < 0))
        return;
    for (k = 0; k < 8; k++) {
        float d1 = q[k][1] - q[k][0], d2 = q[k][2] - q[k][0];
        g[k][0] = (d1 * (Y[2] - Y[0]) - d2 * (Y[1] - Y[0])) / area;
        g[k][1] = (d2 * (X[1] - X[0]) - d1 * (X[2] - X[0])) / area;
        g[k][2] = q[k][0] - g[k][0] * X[0] - g[k][1] * Y[0];
    }
    dz = steep(g[0][0], g[0][1]);
    x0 = MAX((int)floorf(fminf(X[0], fminf(X[1], X[2]))), sc[0]), x1 = MIN((int)ceilf(fmaxf(X[0], fmaxf(X[1], X[2]))), sc[2]);
    y0 = MAX((int)floorf(fminf(Y[0], fminf(Y[1], Y[2]))), sc[1]), y1 = MIN((int)ceilf(fmaxf(Y[0], fmaxf(Y[1], Y[2]))), sc[3]);
    for (y = y0; y < y1; y++)
        for (x = x0; x < x1; x++) {
            int cvg = 0, first = -1;
            float shade[4], w, s, t, z, cx, cy;
            for (i = 0; i < 8; i++) {
                float sx = x + ox[i], sy = y + oy[i];
                int in = 1;
                for (k = 0; k < 3 && in; k++) {
                    int j = (k + 1) % 3;
                    float e = (X[j] - X[k]) * (sy - Y[k]) - (Y[j] - Y[k]) * (sx - X[k]), dx = X[j] - X[k], dy = Y[j] - Y[k];
                    if (area < 0)
                        e = -e, dx = -dx, dy = -dy;
                    in = e > 0 || (e == 0 && (dy < 0 || (dy == 0 && dx > 0)));
                }
                if (in) {
                    cvg++;
                    if (first < 0)
                        first = i;
                }
            }
            if (!cvg)
                continue;
            cx = x + ox[first], cy = y + oy[first];
            for (k = 0; k < 4; k++)
                shade[k] = CLAMP(g[1 + k][0] * cx + g[1 + k][1] * cy + g[1 + k][2], 0, 1);
            z = g[0][0] * cx + g[0][1] * cy + g[0][2];
            w = g[5][0] * x + g[5][1] * y + g[5][2];
            if (w <= 0)
                w = 1e-9f;
            s = (g[6][0] * x + g[6][1] * y + g[6][2]) / w;
            t = (g[7][0] * x + g[7][1] * y + g[7][2]) / w;
            if (oml >> 2 & 1)
                dot(x, y, cvg, first == 0, shade, s, t, 0, 0, prim_z << 3, prim_dz ? high_bit(prim_dz) : 1);
            else
                dot(x, y, cvg, first == 0, shade, s, t, 0, 0, (u32)CLAMP(z * 8, 0, 0x3ffff), dz);
        }
}
static void triangle(int a, int b, int c)
{
    const Vtx *in[3] = { &vtx[a % 80], &vtx[b % 80], &vtx[c % 80] };
    Vtx p[12], q[12], *f = p, *t = q, *u;
    int n = 3, i, k, side;
    draw_triangles++;
    if (draw_tell == draw_triangles || (draw_tell == -1 && (oml >> 10 & 3) == 3))
        for (fprintf(stderr, "triangle %d of the list before %06X, geom %06X omh %06X oml %08X fog %d %d scissor %d %d %d %d\n", draw_triangles, now,
                     geom, omh, oml, fog_mul, fog_off, sc[0], sc[1], sc[2], sc[3]), i = 0; i < 3; i++)
            fprintf(stderr, "    %.1f %.1f %.1f %.1f  %.2f %.2f %.2f %.2f\n", in[i]->x, in[i]->y, in[i]->z, in[i]->w, in[i]->c[0], in[i]->c[1], in[i]->c[2], in[i]->c[3]);
    for (i = 0; i < 3; i++)
        p[i] = *in[i];
    if (!(geom & 4))
        for (i = 0; i < 3; i++)
            for (k = 0; k < 4; k++)
                p[i].c[k] = prim[k];
    if (!(geom & 0x200000))
        for (i = 0; i < 3; i++)
            for (k = 0; k < 4; k++)
                p[i].c[k] = p[0].c[k];
    for (side = 0; side < 5; side++) {          /* the near end, and the sides twice as far out */
        int m = 0;
        for (i = 0; i < n; i++) {
            Vtx *v = &f[i], *w = &f[(i + 1) % n];
#define DIST(v) (side == 0 ? (v)->w + (v)->z - 1e-3f : side == 1 ? 2 * (v)->w - (v)->x : side == 2 ? 2 * (v)->w + (v)->x : side == 3 ? 2 * (v)->w - (v)->y : 2 * (v)->w + (v)->y)
            float dv = DIST(v), dw = DIST(w);
            if (dv >= 0)
                t[m++] = *v;
            if ((dv >= 0) != (dw >= 0)) {
                float r = dv / (dv - dw);
                float *o = (float *)&t[m++], *x = (float *)v, *y = (float *)w;
                for (k = 0; k < (int)(sizeof(Vtx) / 4); k++)
                    o[k] = x[k] + r * (y[k] - x[k]);
            }
        }
        if ((n = m) < 3)
            return;
        u = f, f = t, t = u;
    }
    for (i = 1; i + 1 < n; i++)
        flat_triangle(&f[0], &f[i], &f[i + 1]);
}

static void vertices(u32 a, int n, int v0)
{
    float (*mv)[4] = view[depth];
    int i, k, j;
    if (dirty)
        mul(mv, proj, mvp), dirty = 0;
    for (i = 0; i < n && v0 + i < 80; i++, a += 16) {
        Vtx *v = &vtx[v0 + i];
        float p[4] = { (s16)r16(a), (s16)r16(a + 2), (s16)r16(a + 4), 1 }, o[4];
        for (k = 0; k < 4; k++)
            for (o[k] = 0, j = 0; j < 4; j++)
                o[k] += p[j] * mvp[j][k];
        v->x = o[0], v->y = o[1], v->z = o[2], v->w = o[3];
        v->s = (s16)r16(a + 8) * tex_s / 32, v->t = (s16)r16(a + 10) * tex_t / 32;
        if (geom & 0x20000) {
            float nn[3] = { (s8)ram[(a + 12) & 0x3fffff], (s8)ram[(a + 13) & 0x3fffff], (s8)ram[(a + 14) & 0x3fffff] }, e[3], l = 0;
            for (k = 0; k < 3; k++)
                e[k] = nn[0] * mv[0][k] + nn[1] * mv[1][k] + nn[2] * mv[2][k], l += e[k] * e[k];
            l = l > 0 ? 1 / sqrtf(l) : 0;
            for (k = 0; k < 3; k++)
                e[k] *= l, v->c[k] = light[2 + lights].c[k];
            for (j = 0; j < lights; j++) {
                float d = e[0] * light[2 + j].d[0] + e[1] * light[2 + j].d[1] + e[2] * light[2 + j].d[2];
                if (d > 0)
                    for (k = 0; k < 3; k++)
                        v->c[k] += d * light[2 + j].c[k];
            }
            for (k = 0; k < 3; k++)
                v->c[k] = MIN(v->c[k], 1);
            if (geom & 0x40000) {
                float g0 = 0, g1 = 0;
                for (k = 0; k < 3; k++)
                    g0 += e[k] * light[0].d[k], g1 += e[k] * light[1].d[k];
                if (geom & 0x80000)
                    g0 = acosf(CLAMP(-g0, -1, 1)) / 3.14159265f * 2 - 1, g1 = acosf(CLAMP(-g1, -1, 1)) / 3.14159265f * 2 - 1;
                v->s = (g0 + 1) * 512 * tex_s, v->t = (g1 + 1) * 512 * tex_t;
            }
        } else
            for (k = 0; k < 3; k++)
                v->c[k] = ram[(a + 12 + k) & 0x3fffff] / 255.f;
        v->c[3] = ram[(a + 15) & 0x3fffff] / 255.f;
        if (geom & 0x10000) {
            float z = v->w > 0 ? v->z / v->w : -1;
            v->c[3] = CLAMP((z * fog_mul + fog_off) / 255.f, 0, 1);
        }
    }
}

/* ---- rectangles ---- */
static void rectangle(u32 a, u32 b, int textured, int flip)
{
    int x1 = a >> 12 & 0xfff, y1 = a & 0xfff, x0 = b >> 12 & 0xfff, y0 = b & 0xfff, x, y, cyc = omh >> 20 & 3;
    float s = (s16)(half1 >> 16) / 32.f, t = (s16)half1 / 32.f, ds = (s16)(half2 >> 16) / 1024.f, dt = (s16)half2 / 1024.f;
    float none[4] = { 0 };
    int keep = tex_on, kept_tile = tex_tile;
    draw_triangles++;
    if (cyc >= 2)
        x1 |= 3, y1 |= 3, x1++, y1++;
    if (cyc == 2)
        ds /= 4;
    if (textured)
        tex_on = 1, tex_tile = b >> 24 & 7;
    for (y = MAX(y0 >> 2, sc[1]); y < MIN((y1 + 3) >> 2, sc[3]); y++)
        for (x = MAX(x0 >> 2, sc[0]); x < MIN((x1 + 3) >> 2, sc[2]); x++) {
            float dx = x - (x0 >> 2), dy = y - (y0 >> 2);
            if (cyc == 3) {
                if (cimg == draw_depth) {
                    zbuf[y][x] = 0x3ffff, zdz[y][x] = 0x8000;
                    continue;
                }
                u32 v = x & 1 ? fill & 0xffff : fill >> 16;
                out[y][x][0] = (v >> 11) * 255 / 31, out[y][x][1] = (v >> 6 & 31) * 255 / 31, out[y][x][2] = (v >> 1 & 31) * 255 / 31, out[y][x][3] = 7;
                draw_who[y][x] = draw_triangles;
                continue;
            }
            dot(x, y, 8, 1, none, s + (flip ? dy : dx) * ds, t + (flip ? dx : dy) * dt, 0, 0, prim_z << 3, prim_dz ? high_bit(prim_dz) : 1);
        }
    tex_on = keep, tex_tile = kept_tile;
}

/* ---- loads ---- */
static void load_block(u32 a, u32 b)
{
    const Tile *t = &tile[b >> 24 & 7];
    int uls = a >> 12 & 0xfff, texels = (b >> 12 & 0xfff) - uls + 1, dxt = b & 0xfff, i, k, acc = 0;
    int bytes = (texels << timg_siz >> 1), wide = timg_siz == 3;
    u32 from = timg + (uls << timg_siz >> 1), to = t->tmem * 8;
    for (i = 0; i * 8 < bytes; i++, acc += dxt) {
        int x = acc >> 11 & 1 ? 4 : 0;
        for (k = 0; k < 8; k++) {
            u8 v = ram[(from + i * 8 + k) & 0x3fffff];
            if (wide)
                tmem[(((to + i * 4 + (k >> 2) * 2 + (k & 1)) ^ x) & 2047) + (k & 2 ? 2048 : 0)] = v;
            else
                tmem[((to + i * 8 + k) ^ x) & 4095] = v;
        }
    }
}
static void load_tile(u32 a, u32 b)
{
    Tile *t = &tile[b >> 24 & 7];
    int uls = a >> 14 & 0x3ff, ult = a >> 2 & 0x3ff, lrs = b >> 14 & 0x3ff, lrt = b >> 2 & 0x3ff, y, i, n = (lrs - uls + 1) << timg_siz >> 1;
    t->uls = a >> 12 & 0xfff, t->ult = a & 0xfff, t->lrs = b >> 12 & 0xfff, t->lrt = b & 0xfff;
    for (y = ult; y <= lrt; y++)
        for (i = 0; i < n; i++) {
            u8 v = ram[(timg + (y * timg_w << timg_siz >> 1) + (uls << timg_siz >> 1) + i) & 0x3fffff];
            u32 to = (t->tmem + t->line * (y - ult)) * 8;
            int x = (y - ult) & 1 ? 4 : 0;
            if (timg_siz == 3)
                tmem[(((to + (i >> 2) * 2 + (i & 1)) ^ x) & 2047) + (i & 2 ? 2048 : 0)] = v;
            else
                tmem[((to + i) ^ x) & 4095] = v;
        }
}
static void load_tlut(u32 a, u32 b)
{
    int uls = a >> 14 & 0x3ff, lrs = b >> 14 & 0x3ff, i, k;
    u32 to = tile[b >> 24 & 7].tmem * 8;
    for (i = uls; i <= lrs; i++)
        for (k = 0; k < 8; k++)
            tmem[(to + (i - uls) * 8 + k) & 4095] = ram[(timg + i * 2 + (k & 1)) & 0x3fffff];
}

static void colour(float o[4], u32 v) { o[0] = (v >> 24) / 255.f, o[1] = (v >> 16 & 255) / 255.f, o[2] = (v >> 8 & 255) / 255.f, o[3] = (v & 255) / 255.f; }

static u32 list_now;
static void picture_at(u32 at)
{
    draw_width = cimg_w;
    if (at == draw_place)
        return;
    draw_place = at;
    memset(out, 0, sizeof out), memset(draw_who, 0, sizeof draw_who);
    draw_triangles = draw_unknown = draw_list_count = 0;
    draw_lists[draw_list_count++] = list_now;
}

static void unknown(u32 a, u32 b)
{
    draw_unknown++;
    if (getenv("DRAW_TELL"))
        fprintf(stderr, "not known: %08X %08X\n", a, b);
}

static void run(u32 at, int level)
{
    int i, j;
    for (;;) {
        u32 a = r32(at), b = r32(at + 4);
        now = at += 8;
        switch (a >> 24) {
        case 0x00: case 0xE0: case 0xE6: case 0xE7: case 0xE8: case 0xE9: case 0xEC: break;
        case 0x01: vertices(where(b), a >> 12 & 255, (a >> 1 & 127) - (a >> 12 & 255)); break;
        case 0x02: {
            Vtx *v = &vtx[(a & 0xffff) / 2 % 80];
            if ((a >> 16 & 255) == 0x10)
                for (i = 0; i < 4; i++)
                    v->c[i] = (b >> (24 - 8 * i) & 255) / 255.f;
            else if ((a >> 16 & 255) == 0x14)
                v->s = (s16)(b >> 16) / 32.f, v->t = (s16)b / 32.f;
            else
                unknown(a, b);
            break;
        }
        case 0x03: {
            int out_all = 0x3f;
            for (i = (a & 0xffff) / 2; i <= (int)(b & 0xffff) / 2; i++) {
                const Vtx *v = &vtx[i % 80];
                out_all &= (v->x > v->w) | (v->x < -v->w) << 1 | (v->y > v->w) << 2 | (v->y < -v->w) << 3 | (v->z > v->w) << 4 | (v->w < 0) << 5;
            }
            if (out_all)
                return;
            break;
        }
        case 0x04:
            {
                const Vtx *v = &vtx[(a & 0xfff) / 2 % 80];
                if (v->w <= 0 || (v->z / v->w * vs[2] + vt[2]) * 65536.f <= (float)b)
                    at = where(half1);
            }
            break;
        case 0x05: triangle(a >> 17 & 127, a >> 9 & 127, a >> 1 & 127); break;
        case 0x06: case 0x07: triangle(a >> 17 & 127, a >> 9 & 127, a >> 1 & 127); triangle(b >> 17 & 127, b >> 9 & 127, b >> 1 & 127); break;
        case 0xD7:
            tex_on = a >> 1 & 127, tex_tile = a >> 8 & 7;
            tex_s = (b >> 16) / 65536.f, tex_t = (b & 0xffff) / 65536.f;
            break;
        case 0xD8: depth = MAX(0, depth - (int)(b / 64)); dirty = 1; break;
        case 0xD9: geom = (geom & (a | 0xff000000)) | b; break;
        case 0xDA: {
            float m[4][4];
            u32 f = where(b);
            int p = (a & 255) ^ 1;
            for (i = 0; i < 4; i++)
                for (j = 0; j < 4; j++)
                    m[i][j] = (s32)((u32)r16(f + 8 * i + 2 * j) << 16 | r16(f + 32 + 8 * i + 2 * j)) / 65536.f;
            if (p & 4) {
                if (p & 2) memcpy(proj, m, sizeof m); else mul(m, proj, proj);
            } else {
                if (p & 1 && depth < 31)
                    memcpy(view[depth + 1], view[depth], sizeof m), depth++;
                if (p & 2) memcpy(view[depth], m, sizeof m); else mul(m, view[depth], view[depth]);
            }
            dirty = 1;
            break;
        }
        case 0xDB:
            switch (a >> 16 & 255) {
            case 2: lights = MIN((int)(b / 24), 8); break;
            case 6: seg[(a & 0xffff) >> 2 & 15] = b & 0x3fffff; break;
            case 8: fog_mul = b >> 16, fog_off = b; break;
            case 10:
                i = (a & 0xffff) / 24;
                if (i < 10)
                    for (j = 0; j < 3; j++)
                        light[2 + i].c[j] = (b >> (24 - 8 * j) & 255) / 255.f;
                break;
            case 4: case 0xE: break;
            default: unknown(a, b);
            }
            break;
        case 0xDC: {
            u32 f = where(b);
            i = (a >> 8 & 255) * 8;
            if ((a & 255) == 8) {
                vs[0] = (s16)r16(f) / 4.f, vs[1] = (s16)r16(f + 2) / 4.f, vs[2] = (s16)r16(f + 4);
                vt[0] = (s16)r16(f + 8) / 4.f, vt[1] = (s16)r16(f + 10) / 4.f, vt[2] = (s16)r16(f + 12);
            } else if ((a & 255) == 10 && i / 24 < 12) {
                float l = 0;
                for (j = 0; j < 3; j++) {
                    light[i / 24].c[j] = ram[(f + j) & 0x3fffff] / 255.f;
                    light[i / 24].d[j] = (s8)ram[(f + 8 + j) & 0x3fffff];
                    l += light[i / 24].d[j] * light[i / 24].d[j];
                }
                for (j = 0; j < 3; j++)
                    light[i / 24].d[j] *= l > 0 ? 1 / sqrtf(l) : 0;
            } else
                unknown(a, b);
            break;
        }
        case 0xDE:
            if (a >> 16 & 255)
                at = where(b);
            else if (level < 18)
                run(where(b), level + 1);
            break;
        case 0xDF: return;
        case 0xE1: half1 = b; break;
        case 0xF1: half2 = b; break;
        case 0xE2: case 0xE3: {
            int n = (a & 255) + 1, s = 32 - (int)(a >> 8 & 255) - n;
            u32 m = (u32)(((1ull << n) - 1) << s), *o = a >> 24 == 0xE3 ? &omh : &oml;
            *o = (*o & ~m) | b;
            break;
        }
        case 0xE4: case 0xE5: half1 = r32(at + 4), half2 = r32(at + 12), at += 16; rectangle(a, b, 1, a >> 24 == 0xE5); break;
        case 0xF6: rectangle(a, b, 0, 0); break;
        case 0xED: sc[0] = a >> 14 & 0x3ff, sc[1] = a >> 2 & 0x3ff, sc[2] = ((b >> 12 & 0xfff) + 3) >> 2, sc[3] = ((b & 0xfff) + 3) >> 2; break;
        case 0xEE: prim_z = b >> 16 & 0x7fff, prim_dz = b & 0xffff; break;
        case 0xEF: omh = a & 0xffffff, oml = b; break;
        case 0xF0: load_tlut(a, b); break;
        case 0xF2: { Tile *t = &tile[b >> 24 & 7]; t->uls = a >> 12 & 0xfff, t->ult = a & 0xfff, t->lrs = b >> 12 & 0xfff, t->lrt = b & 0xfff; break; }
        case 0xF3: load_block(a, b); break;
        case 0xF4: load_tile(a, b); break;
        case 0xF5: {
            Tile *t = &tile[b >> 24 & 7];
            t->fmt = a >> 21 & 7, t->siz = a >> 19 & 3, t->line = a >> 9 & 511, t->tmem = a & 511, t->pal = b >> 20 & 15;
            t->cmt = b >> 18 & 3, t->maskt = b >> 14 & 15, t->shiftt = b >> 10 & 15, t->cms = b >> 8 & 3, t->masks = b >> 4 & 15, t->shifts = b & 15;
            break;
        }
        case 0xF7: fill = b; break;
        case 0xF8: colour(fogc, b); break;
        case 0xF9: colour(blendc, b); break;
        case 0xFA: colour(prim, b); prim_lod = (a & 255) / 255.f; break;
        case 0xFB: colour(env, b); break;
        case 0xFC: {
            static const u8 none[16] = { 0 };
            (void)none;
            cc[0][0] = a >> 20 & 15, cc[0][2] = a >> 15 & 31, cc[0][4] = a >> 12 & 7, cc[0][6] = a >> 9 & 7;
            cc[1][0] = a >> 5 & 15, cc[1][2] = a & 31;
            cc[0][1] = b >> 28 & 15, cc[1][1] = b >> 24 & 15, cc[1][4] = b >> 21 & 7, cc[1][6] = b >> 18 & 7;
            cc[0][3] = b >> 15 & 7, cc[0][5] = b >> 12 & 7, cc[0][7] = b >> 9 & 7, cc[1][3] = b >> 6 & 7, cc[1][5] = b >> 3 & 7, cc[1][7] = b & 7;
            break;
        }
        case 0xFD: timg = where(b), timg_siz = a >> 19 & 3, timg_w = (a & 0xfff) + 1; break;
        case 0xFE: zimg = where(b); break;
        case 0xFF: cimg = where(b), cimg_w = (a & 0xfff) + 1, cimg_siz = a >> 19 & 3; if (cimg != draw_depth) picture_at(cimg); break;
        default: unknown(a, b);
        }
    }
}

/* draws the list at an address of the memory. A picture is made of several: it begins with
 * the first that goes to another place than the last one did */
void draw_list(const u8 *memory, u32 at)
{
    ram = memory;
    memset(seg, 0, sizeof seg);
    geom = omh = oml = 0, depth = 0, dirty = 1;
    sc[0] = sc[1] = 0, sc[2] = 320, sc[3] = 240;
    list_now = at;
    if (draw_list_count < 64)
        draw_lists[draw_list_count++] = at;
    run(at & 0x3fffff, 0);
}
