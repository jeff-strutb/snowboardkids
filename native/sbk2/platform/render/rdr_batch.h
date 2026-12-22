/* rdr_batch.h: what the renderers share.
 *
 * To merge draws: the drawer hands over a triangle at a time; consecutive draws
 * that would set the same GPU state are one draw: their vertices one run, one set
 * of uniforms, textures and scissor. A draw is merged only into the one before it,
 * so the order of the frame's pixels is the game's.
 *
 * And the frame's place in the window, and what a rectangle of the picture's dots is in
 * one drawn larger. */
#ifndef SBK_RDR_BATCH_H
#define SBK_RDR_BATCH_H
#include <math.h>
#include <string.h>
#include "rdr.h"

#define RDR_NTEX 10                   /* textures a draw reads: two tiles, eight LOD levels */
#define RDR_MODES 40                  /* rdr_mode's values */

/* the draw's ten texture handles (an unused slot: 0) */
static inline void rdr_handles(const RdrState *st, int h[RDR_NTEX])
{
    int k;
    for (k = 0; k < RDR_NTEX; k++)
        h[k] = k < 2 ? st->tile[k].tex : (k - 2 < st->lod_levels ? st->lod[k - 2].tex : 0);
}

/* the draw's pipeline and depth state: blend (RDR_BLEND_*, or 4: opaque with alpha to
 * coverage, for a triangle's texture edges, which so need no drawing order) * 8 +
 * depth test * 4 + depth write * 2 + decal; depth 0: a screen rectangle (its
 * texture's edges mix in by their alpha; with a depth when the state asks for one) */
static inline int rdr_mode(const RdrState *st, int depth)
{
    int b = depth && st->cvg_x_alpha && !st->force_bl ? 4 : st->blend_mode & 3;
    return b * 8 + (st->z_test != 0) * 4 + (st->z_write != 0) * 2 + (st->z_decal != 0);
}

/* where the finished frame goes in the window: x, y, width and height, the window being
 * -1..1 both ways, y down. All of it, whatever its shape: the frame was drawn for it. */
static const float rdr_whole[4] = { -1, -1, 2, 2 };

/* The blur (rdr_blur): the picture is drawn smaller and smaller, each time by half with the filter between, down to so
 * few rows (or columns, in a tall one), and then larger again through the same sizes. So it is as blurred in a window
 * of any size, and most of the work is on small pictures. The sizes, the largest first; how many */
#define RDR_BLUR_ROWS 32
#define RDR_BLUR_MOST 10
static inline int rdr_blur_sizes(int w, int h, int size[RDR_BLUR_MOST][2])
{
    int least = w < h ? w : h, rows = least < RDR_BLUR_ROWS ? least : RDR_BLUR_ROWS, n = 1, k;
    while (n < RDR_BLUR_MOST && rows * 2 < least) {
        rows *= 2;
        n++;
    }
    for (k = 0; k < n; k++, rows /= 2) {
        size[k][0] = (int)((long long)w * rows / least);
        size[k][1] = (int)((long long)h * rows / least);
    }
    return n;
}

/* The output's first pixel column (or row) at or past x, k of them to a pixel of the
 * picture. Every edge of a rectangle and of the scissor goes through this one rule: two
 * rectangles that meet on the console meet here, with no gap and no pixel drawn twice. */
static inline float rdr_edge(float x, float k)
{
    return ceilf(x * k - 1e-3f);
}

/* the scissor in target pixels (tw x th, sx and sy of them per pixel of the picture);
 * 0 when it is empty */
static inline int rdr_scissor(const RdrState *st, float sx, float sy, int tw, int th, int sc[4])
{
    int x0 = (int)rdr_edge(st->scissor[0], sx), y0 = (int)rdr_edge(st->scissor[1], sy);
    int x1 = (int)rdr_edge(st->scissor[2], sx), y1 = (int)rdr_edge(st->scissor[3], sy);
    sc[0] = x0 < 0 ? 0 : x0;
    sc[1] = y0 < 0 ? 0 : y0;
    sc[2] = x1 > tw ? tw : x1;
    sc[3] = y1 > th ? th : y1;
    return sc[2] > sc[0] && sc[3] > sc[1];
}

/* ---- rectangles -------------------------------------------------------------------- *
 * One axis of a rectangle, x0 to x1 in the picture's pixels, its texture coordinate c at
 * x0 and d more each pixel: up to four points along it, and the coordinate at each; how
 * many (0: it holds no pixel of the output).
 *
 * The console gave its pixel n the coordinate c + d * n and read one texel, or mixed a few
 * around it. The output has k pixels to one of those.
 *
 * Point sampled, the output's pixel takes the coordinate at its left (upper) edge: at the
 * console's size that is the console's own, to the bit, and at a larger one each texel is a
 * block as wide as it was on the console. Where the texture runs backwards, the console's
 * pixel shows the texel its left edge falls in and not the one before, so the coordinate is
 * taken from that texel's far end.
 *
 * Filtered, the output's pixel takes the coordinate at its middle, the console's pixels
 * having theirs at their middles. In the outer half texel (or half pixel, if that is less)
 * it stays what it is where that ends: nothing beyond the texels the console read comes in. */
static inline int rdr_rect_axis(float x0, float x1, float c, float d, float k, int point, float at[4], float tc[4])
{
    /* half the least step the coordinate takes (it starts on a 32nd of a texel): what
     * keeps one that falls on a texel's edge from being rounded into the one before */
    const float tiny = d * 32 == floorf(d * 32) ? 1.0f / 64 : 1.0f / 2048;
    float a = rdr_edge(x0, k) / k, b = rdr_edge(x1, k) / k, in, p, q;
    if (!(b > a))
        return 0;
    if (point) {
        c += tiny;
        if (d < 0 && fabsf(k - 1) > 1e-3f)
            c += (d > -1 ? -d : 1) - 2 * tiny;
        c -= d * 0.5f / k;                            /* (it is found at the pixel's middle) */
        at[0] = a;
        at[1] = b;
        tc[0] = c + d * (a - x0);
        tc[1] = c + d * (b - x0);
        return 2;
    }
    in = fabsf(d) > 1 ? 0.5f / fabsf(d) : 0.5f;
    p = x0 + in;
    q = x1 - in;
    if (q < p)
        p = q = (x0 + x1) * 0.5f;
    p = fminf(fmaxf(p, a), b);
    q = fminf(fmaxf(q, p), b);
    at[0] = a;
    at[1] = p;
    at[2] = q;
    at[3] = b;
    tc[0] = tc[1] = c + d * (p - x0 - 0.5f);
    tc[2] = tc[3] = c + d * (q - x0 - 0.5f);
    return 4;
}

#define RDR_RECT_VTX 54                               /* the most vertices a rectangle takes */

/* rdr_rect's rectangle as triangles: the state to draw them under, in f, and their
 * vertices; how many (0: nothing to draw). sx, sy: the output's pixels to one of the
 * picture's. */
static inline int rdr_rect_vertices(const RdrState *st, float x0, float y0, float x1, float y1, float s, float t,
                                    float dsdx, float dtdy, int fill, const float rgba[4], float sx, float sy,
                                    RdrState *f, RdrVtx v[RDR_RECT_VTX])
{
    static const uint8_t order[6][2] = { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 }, { 0, 1 } };
    float ax[4], as[4], ay[4], at[4];
    int nx, ny, i, j, k, n = 0;
    memcpy(f, st, sizeof *f);
    f->fade_from = f->fade_to = 0;
    if (fill)
        s = t = dsdx = dtdy = 0;
    if (fill == 1) {                                  /* one colour: the combiner passes it */
        memset(&f->cc, 0, sizeof f->cc);
        for (i = 0; i < 3; i++)
            f->cc.rgb[0][i] = f->cc.a[0][i] = RDR_CC_ZERO;
        f->cc.rgb[0][3] = f->cc.a[0][3] = RDR_CC_PRIM;
        memcpy(f->prim, rgba, sizeof f->prim);
        f->cycle = 1;
        f->tile[0].tex = f->tile[1].tex = 0;
        f->lod_levels = 0;
        f->blend_mode = f->blend_mode == RDR_BLEND_MEM ? RDR_BLEND_MEM : RDR_BLEND_OPAQUE;
        f->alpha_compare = 0;
        f->fog_blend = 0;
    }
    /* a texel to a pixel, on the pixel: no filter had anything to mix */
    if (fill || (fabsf(dsdx) == 1 && fabsf(dtdy) == 1 && s == floorf(s) && t == floorf(t)))
        f->filter = RDR_POINT;
    nx = rdr_rect_axis(x0, x1, s, dsdx, sx, f->filter == RDR_POINT, ax, as);
    ny = rdr_rect_axis(y0, y1, t, dtdy, sy, f->filter == RDR_POINT, ay, at);
    for (j = 0; j + 1 < ny; j++)
        for (i = 0; i + 1 < nx; i++) {
            if (!(ax[i + 1] > ax[i]) || !(ay[j + 1] > ay[j]))
                continue;
            for (k = 0; k < 6; k++) {
                RdrVtx *p = &v[n++];
                int c = i + order[k][0], r = j + order[k][1];
                memset(p, 0, sizeof *p);
                p->x = ax[c];
                p->y = ay[r];
                p->z = f->rect_z;
                p->w = 1;
                p->s = as[c];
                p->t = at[r];
            }
        }
    return n;
}

#endif
