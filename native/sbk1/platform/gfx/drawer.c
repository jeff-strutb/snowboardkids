/* drawer.c: runs the list of drawing commands the game builds each frame
 * (include/gbi.h: typed records with native pointers) onto a renderer
 * (render/rdr.h).
 *
 * The console drew with the F3DLX 1.23 microcode and the pixel processor behind
 * it, and this does what they did with this game's lists. The first half keeps
 * the matrices, the 32 vertex slots, the geometry mode, fog and the viewport,
 * transforms each vertex as it is given, culls and clips the triangles. The
 * second keeps the other modes, the combiner, the colour registers and the eight
 * slots textures are bound to, and says what state a triangle or a rectangle is
 * drawn under.
 *
 * All of that stays from one frame's list to the next, as it did on the console:
 * the game sets the colours to zero in its first frame only. A frame may be drawn
 * more than once: it keeps the state its list started from.
 *
 * A window of another shape than the console's picture is filled (gx_fills). The
 * picture is then not 320 by 240 pixels but as many more, across or down, as the
 * window has room for when the 288 by 208 the console showed of it just fit. The
 * views reach to the edges they were given of that (space_set): a perspective is
 * not changed, more of what it sees is let through, so nothing is stretched. The
 * rectangles are moved whole, to a side or not at all (placed).
 *
 * Between two of the game's frames a picture is drawn by running the newer list
 * with its matrices, rectangles and the like blended with their counterparts in the
 * older one (frames.c finds them).
 *
 * No list of this game is lit or takes its texture coordinates from normals, so
 * the commands for that do nothing here. The clipping bit of the geometry mode
 * is set from the start and never cleared: triangles are always clipped.
 *
 * A texture is a native image (sbk_image.h): a command binds it to a slot with its
 * wrap and the window of it that is read, and the renderer's texture is kept by
 * that description and the image's and palette's change counts. */
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "plat.h"
#include "drawer.h"
#include "frames.h"
#include "sky.h"
#include "touch.h"
#include "../render/rdr.h"
#include "../render/rdr_batch.h"
#include "../render/png.h"

/* ---- debugging switches (environment, read once) ------------------------------ *
 *   SBK_DRAWLOG=1        log each command that draws, and its state, to stderr
 *   SBK_TEXDUMP=DIR      write every texture made as a PNG
 *   SBK_ONLYTRIS=N / SBK_SKIPTRIS=N   draw only the first N / skip the first N
 *                        triangles of each frame (to find what draws a region) */
static int s_log, s_only = -1, s_skip;
static const char *s_texdump;
static int s_tris;                                  /* triangles so far this frame */

/* ---- the transform's state -------------------------------------------------------- */
#define CULL_FRONT 0x00001000                       /* the geometry mode's two culling bits */
#define CULL_BACK  0x00002000
#define SLOTS 32                                    /* the microcode's vertex slots */

typedef struct { float m[4][4]; } M4;

typedef struct {
    const SbkImage *img;      /* the image (NULL: none: a clear texture) */
    int ox, oy;               /* its first texel's column and row in the image */
    int palno;                /* a 4-bit image's palette bank */
    int cms, cmt, masks, maskt, shifts, shiftt;
    float s0, t0;             /* the window: origin in quarter texels, */
    int w, h;                 /* size in texels */
} Slot;

/* all that commands set and later ones draw by */
typedef struct {
    M4 mv[10];                                      /* the modelview and those pushed under it */
    int mvn;
    M4 proj, mvp;                                   /* the projection; both in one */
    uint32_t geom;
    struct { float sx, sy, tx, ty; } vp;            /* the viewport: half its size, its middle */
    int fog_mul, fog_ofs;
    float near_w;                                   /* below */
    struct { int on, tile, level; float ss, ts; } tex;  /* gSPTexture's */
    uint32_t omh, oml, fill;                        /* the pixels': the modes, the combiner, the colours */
    uint32_t cc0, cc1;
    float prim[4], env[4], fogc[4], blendc[4], prim_lod;
    float scissor[4];
    Slot slot[8];
    uint32_t bank[256];                             /* the palette banks: RGBA8 entries */
    uint64_t bank_hash[16];
} State;
static State s_now;
#define s_mv        s_now.mv
#define s_mvn       s_now.mvn
#define s_proj      s_now.proj
#define s_mvp       s_now.mvp
#define s_geom      s_now.geom
#define s_vp        s_now.vp
#define s_fog_mul   s_now.fog_mul
#define s_fog_ofs   s_now.fog_ofs
#define s_tex       s_now.tex
#define s_omh       s_now.omh
#define s_oml       s_now.oml
#define s_fill      s_now.fill
#define s_cc0       s_now.cc0
#define s_cc1       s_now.cc1
#define s_prim      s_now.prim
#define s_env       s_now.env
#define s_fogc      s_now.fogc
#define s_blendc    s_now.blendc
#define s_prim_lod  s_now.prim_lod
#define s_scissor   s_now.scissor
#define s_slot      s_now.slot
#define s_bank      s_now.bank
#define s_bank_hash s_now.bank_hash

static State s_carried;                             /* as the last list run left it */

/* ---- the frame before, for a picture between the two ------------------------------- */
static const Frame *s_frame, *s_older;              /* the frame drawn; the one before, NULL: not blended */
static float s_k;                                   /* how far from the one before to this, 0 to 1 */
static const FramePart *s_part, *s_part_old;        /* the thing being drawn, in both */
static int s_scrolls;                               /* it is a map's tiles, moved by s_scroll */
static float s_scroll[2];

static float mixf(float a, float b) { return a + (b - a) * s_k; }

/* ---- the window's shape --------------------------------------------------------------- */
/* What is seen of the plane the console's 320 by 240 lie in: left, top, right, bottom. The
 * console's own picture is all of that; one that fills the window is wider or higher. */
static float s_seen[4] = { 0, 0, FRAME_W, FRAME_H };

/* how much of it at each side is under a camera or a round corner: figures that keep to a side
 * stay clear of it */
static float s_safe[4];

#define MID_X   160.0f
#define MID_Y   120.0f
#define OPEN_H  176.0f                              /* the opening's bars leave this much of a view */

/* the part of the screen being drawn on (GX_SPACE) */
static struct {
    float at[4];                                    /* where it lies on the console's screen */
    float to[4];                                    /* and here: what is outside is cut */
    float k;                                        /* a view's size here to its size there */
    float sx, sy, mx, my;                           /* a viewport's middle here: s + m * its middle there */
    float dx, dy;                                   /* how far what is in its middle has moved */
} s_space;
static int s_kind;                                  /* GX_SPACE_* */
static int s_place;                                 /* GX_PLACE_* */

/* A page of two parts, one over the other: the ending's scene and its names. In a higher
 * window each gets its share of it, as a split screen's views do: the scene stands on the
 * line between them, the names are in the middle of what is below. */
static struct {
    float line;                                     /* on the console's screen; 0: there is no such page */
    float here;                                     /* here */
    float up, down;                                 /* how far what is above it and below it has moved */
} s_page;
static struct { float sx, sy, tx, ty; } s_port;     /* the viewport, here */
static float s_lim[4] = { 1, 1, 1, 1 };             /* how far a view sees left, right, down and up, where
                                                       its perspective's own edges are at 1 */

/* The w of the near plane; 0 when it cuts as it did. A picture that fills the window shows no
 * cut: where the view reaches beyond the console's, the flat plane would take away the ground
 * under the eye and beside it, which is close by its depth and not by its distance, and within
 * it a rider or a sign that the camera brushes would be open. So things are drawn up to the
 * eye (near_piece). */
#define s_near s_now.near_w

/* the viewport and the view's limits follow from what is set */
static void port_set(void)
{
    if (!gx_fills) {
        s_port.sx = s_vp.sx;
        s_port.sy = s_vp.sy;
        s_port.tx = s_vp.tx;
        s_port.ty = s_vp.ty;
        return;
    }
    s_port.sx = s_vp.sx * s_space.k;
    s_port.sy = s_vp.sy * s_space.k;
    s_port.tx = s_space.sx + s_space.mx * s_vp.tx;
    s_port.ty = s_space.sy + s_space.my * s_vp.ty;
    if (s_port.sx > 0 && s_port.sy > 0) {
        s_lim[0] = (s_port.tx - s_space.to[0]) / s_port.sx;
        s_lim[1] = (s_space.to[2] - s_port.tx) / s_port.sx;
        s_lim[2] = (s_space.to[3] - s_port.ty) / s_port.sy;
        s_lim[3] = (s_port.ty - s_space.to[1]) / s_port.sy;
    }
}

static void page_set(float line)
{
    float top = MID_Y - SHOWN_H / 2, bottom = MID_Y + SHOWN_H / 2;
    memset(&s_page, 0, sizeof s_page);
    if (!gx_fills || line <= 0)
        return;
    s_page.line = line;
    s_page.here = s_seen[1] + (s_seen[3] - s_seen[1]) * (line - top) / SHOWN_H;
    s_page.up = s_page.here - line;
    s_page.down = (s_page.here + s_seen[3] - line - bottom) / 2;
}

static void space_set(int kind, float open, const float at[4])
{
    float w = at[2] - at[0], h = at[3] - at[1], cx = (at[0] + at[2]) / 2, cy = (at[1] + at[3]) / 2;
    float fw = s_seen[2] - s_seen[0], fh = s_seen[3] - s_seen[1];
    int i;
    s_kind = kind;
    memcpy(s_space.at, at, sizeof s_space.at);
    memcpy(s_space.to, s_seen, sizeof s_space.to);
    s_space.k = s_space.mx = s_space.my = 1;
    s_space.sx = s_space.sy = s_space.dx = s_space.dy = 0;
    if (kind == GX_SPACE_INSET) {                     /* it stays, but for edges the screen itself cut */
        if (at[0] > MID_X - SHOWN_W / 2) s_space.to[0] = at[0];
        if (at[1] > MID_Y - SHOWN_H / 2) s_space.to[1] = at[1];
        if (at[2] < MID_X + SHOWN_W / 2) s_space.to[2] = at[2];
        if (at[3] < MID_Y + SHOWN_H / 2) s_space.to[3] = at[3];
        if (s_page.line == at[3]) {
            s_space.to[3] = s_page.here;
            s_space.sy = s_space.dy = s_page.up;
        }
    } else if (kind == GX_SPACE_LINES) {
        s_space.to[1] = s_page.line ? s_seen[1] : at[1];
        s_space.to[3] = s_page.line ? s_page.here : at[3];
        s_space.dy = s_page.up;
    } else if (kind == GX_SPACE_OPENING) {
        for (i = 0; i < 4; i++)
            s_space.to[i] = at[i] + (s_seen[i] - at[i]) * open;
    } else if (kind == GX_SPACE_VIEW) {
        if (fabsf(cx - MID_X) <= 1 && fabsf(cy - MID_Y) <= 1) {
            /* It has the screen to itself. What the console showed of it fits, however much
             * it left black around: bars, or a rim. One less high than the bars leave is
             * still opening. */
            float full = h < OPEN_H ? OPEN_H : h, part = h / full;
            s_space.to[1] = MID_Y - fh / 2 * part;
            s_space.to[3] = MID_Y + fh / 2 * part;
            if (w > 0)
                s_space.k = fminf(fw / w, fh / full);
            if (fabsf(s_space.k - 1) < 1e-4f)
                s_space.k = 1;
            s_space.mx = s_space.my = s_space.k;
            s_space.sx = MID_X * (1 - s_space.k);
            s_space.sy = MID_Y * (1 - s_space.k);
        } else {                                      /* a share of it: the same share of the window */
            float ax = fw / SHOWN_W, ay = fh / SHOWN_H;
            s_space.mx = ax;
            s_space.my = ay;
            s_space.sx = MID_X * (1 - ax);
            s_space.sy = MID_Y * (1 - ay);
            for (i = 0; i < 4; i++)
                s_space.to[i] = i & 1 ? s_space.sy + ay * at[i] : s_space.sx + ax * at[i];
            s_space.dx = s_space.sx + ax * cx - cx;
            s_space.dy = s_space.sy + ay * cy - cy;
        }
    }
    port_set();
}

/* One axis of a rectangle, p0 to p1 on the console's screen, moved to where it goes in the
 * window. b0 to b1 is what the thing's rectangles cover together; at0 to at1 the space they
 * are in, to0 to to1 where that is now, d how far its middle has moved.
 *
 * What stays in the middle and slides out over an edge of the space goes as much farther as
 * the window's edge is farther, so that it is out of sight when it was out of sight there. */
static void placed(int how, float *p0, float *p1, float b0, float b1, float at0, float at1, float to0, float to1, float d,
                   float safe0, float safe1)
{
    float c = (at0 + at1) / 2, side = (at1 - at0) / 8, m;
    switch (how) {
    case GX_PLACE_OVER:
        *p0 = *p0 <= at0 ? to0 : *p0 + d;
        *p1 = *p1 >= at1 ? to1 : *p1 + d;
        return;
    case GX_PLACE_EACH:
    case GX_PLACE_SIDE:
        m = how == GX_PLACE_EACH ? (*p0 + *p1) / 2 : (b0 + b1) / 2;
        if (m < c - side)
            d = to0 - at0 + safe0;
        else if (m > c + side)
            d = to1 - at1 - safe1;
        break;
    default:
        if (b0 < at0 && b1 <= at1 && b1 > b0)
            d -= fminf(1, (at0 - b0) / (b1 - b0)) * (at0 + d - to0);
        else if (b1 > at1 && b0 >= at0 && b1 > b0)
            d += fminf(1, (b1 - at1) / (b1 - b0)) * (to1 - at1 - d);
        break;
    }
    *p0 += d;
    *p1 += d;
}

/* a rectangle's place in the picture: r as the list has it, of the command c of f, which
 * draws the thing p */
static void rect_place(float r[4], const Frame *f, const Gfx *c, const FramePart *p)
{
    const float *b = r;
    float dy = s_space.dy;
    if (!gx_fills)
        return;
    if (s_scrolls) {                                  /* (a map is there already; it goes with its page) */
        r[1] += dy;
        r[3] += dy;
        return;
    }
    if (c >= f->list && c < f->list + f->n)           /* (one in a list of the pack's stands alone) */
        b = s_place == GX_PLACE_MIDDLE ? f->group[f->group_of[c - f->list]].box : p->box;
    if (s_page.line && s_kind == GX_SPACE_SCREEN)
        dy = b[1] + b[3] < 2 * s_page.line ? s_page.up : s_page.down;
    placed(s_place == GX_PLACE_SIDE_MIDDLE ? GX_PLACE_SIDE : s_place, &r[0], &r[2], b[0], b[2],
           s_space.at[0], s_space.at[2], s_space.to[0], s_space.to[2], s_space.dx,
           s_space.to[0] <= s_seen[0] ? s_safe[0] : 0, s_space.to[2] >= s_seen[2] ? s_safe[2] : 0);
    placed(s_place == GX_PLACE_SIDE_MIDDLE ? GX_PLACE_MIDDLE : s_place, &r[1], &r[3], b[1], b[3],
           s_space.at[1], s_space.at[3], s_space.to[1], s_space.to[3], dy,
           s_space.to[1] <= s_seen[1] ? s_safe[1] : 0, 0);
}

/* What is made larger for fingers (GX_ZOOM): a rectangle goes with all of its line of the menu,
 * by where its middle is */
static struct {
    float k;                                        /* 0: nothing is */
    float x, y, to_x, to_y;
    int rows;
    float top, pitch, by_x, by_y;
} s_zoom;

static void zoom(const Gfx *c)
{
    memset(&s_zoom, 0, sizeof s_zoom);
    if (!c->x || !gx_fills)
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

#define ZOOM_NEAR 40

/* r on the screen, larger; from: where the list has it, by which its row is found */
static void zoomed(float r[4], const float from[4])
{
    float row = 0, out;
    int i;
    if (s_zoom.k <= 0)
        return;
    if (s_zoom.rows > 1 && s_zoom.pitch > 0)
        row = fminf(fmaxf(floorf(((from[1] + from[3]) / 2 - s_zoom.top) / s_zoom.pitch), 0), (float)(s_zoom.rows - 1));
    out = fminf(r[0] - s_zoom.x + ZOOM_NEAR, 0);        /* (what has slid away to the left stays away) */
    for (i = 0; i < 4; i++)
        r[i] = i & 1 ? s_zoom.to_y + (r[i] - s_zoom.y) * s_zoom.k + row * s_zoom.by_y
                     : s_zoom.to_x + (r[i] - s_zoom.x) * s_zoom.k + row * s_zoom.by_x + out;
}

/* what is cut away around what is drawn: the scissor, in the picture's pixels */
static void cut(float out[4])
{
    int i;
    if (!gx_fills) {
        memcpy(out, s_scissor, sizeof s_scissor);
        return;
    }
    for (i = 0; i < 4; i++)
        out[i] = s_space.to[i] - s_seen[i & 1];
}

/* a vertex as it was loaded. cx, cy: clip space before the viewport, for clipping;
 * in v, x and y are pixels of the picture times w */
typedef struct { RdrVtx v; float cx, cy; } Clip;
typedef struct { Clip c; int off; } Vert;           /* off: the sides of the view it lies outside */
static Vert s_vtx[SLOTS];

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
            r->m[i][j] = (float)m->m[i][j] / 65536.0f;
}

static void mvp_update(void)
{
    m4_mul(&s_mvp, &s_mv[s_mvn], &s_proj);
}

/* m, between a matrix of the frame before and it: the place goes straight; so does the
 * turn, its rows given back the length they lose on the way. A part that has turned by a
 * right angle or more stands as it does now. */
static void m4_between(M4 *m, const M4 *a)
{
    float r[3][3];
    int i, j, turns = 1;
    for (i = 0; i < 3 && turns; i++) {
        float la = 0, lb = 0, l = 0, dot = 0;
        for (j = 0; j < 3; j++) {
            la += a->m[i][j] * a->m[i][j];
            lb += m->m[i][j] * m->m[i][j];
            dot += a->m[i][j] * m->m[i][j];
            r[i][j] = mixf(a->m[i][j], m->m[i][j]);
            l += r[i][j] * r[i][j];
        }
        if (dot < 0)
            turns = 0;
        else if (l > 0) {
            l = mixf(sqrtf(la), sqrtf(lb)) / sqrtf(l);
            for (j = 0; j < 3; j++)
                r[i][j] *= l;
        }
    }
    if (turns)
        for (i = 0; i < 3; i++)
            memcpy(m->m[i], r[i], sizeof r[i]);
    for (j = 0; j < 3; j++)
        m->m[3][j] = mixf(a->m[3][j], m->m[3][j]);
}

/* o: the same command in the frame before, NULL for none (here and below) */
static void matrix(const Gfx *c, const Gfx *o)
{
    M4 m;
    m4_load(&m, (const Mtx *)c->p);
    if (o && !((c->x & G_MTX_PROJECTION) && (c->x & G_MTX_LOAD))) {    /* (but a perspective) */
        M4 a;
        m4_load(&a, (const Mtx *)o->p);
        m4_between(&m, &a);
    }
    if (c->x & G_MTX_PROJECTION) {
        if (c->x & G_MTX_LOAD) {
            s_proj = m;
            s_near = 0;                               /* a perspective's near plane, where z is -w */
            if (gx_fills && m.m[2][3] != 0 && m.m[2][2] + m.m[2][3] != 0)
                s_near = -m.m[3][2] / (m.m[2][2] + m.m[2][3]) * m.m[2][3];
        }
        else
            m4_mul(&s_proj, &m, &s_proj);
    } else {
        if ((c->x & G_MTX_PUSH) && s_mvn < 9) {
            s_mv[s_mvn + 1] = s_mv[s_mvn];
            s_mvn++;
        }
        if (c->x & G_MTX_LOAD)
            s_mv[s_mvn] = m;
        else
            m4_mul(&s_mv[s_mvn], &m, &s_mv[s_mvn]);
    }
    mvp_update();
    if (s_log)
        fprintf(stderr, "mtx %d  %.3f %.3f %.3f %.3f | %.3f %.3f %.3f %.3f | %.3f %.3f %.3f %.3f | %.3f %.3f %.3f %.3f\n",
                c->x, m.m[0][0], m.m[0][1], m.m[0][2], m.m[0][3], m.m[1][0], m.m[1][1], m.m[1][2], m.m[1][3],
                m.m[2][0], m.m[2][1], m.m[2][2], m.m[2][3], m.m[3][0], m.m[3][1], m.m[3][2], m.m[3][3]);
}

/* the microcode kept 16 bits of a scaled texture coordinate, 32 to a texel */
static float texcoord(int v, float scale)
{
    return floorf((float)v * scale / 65536.0f) / 32.0f;
}

/* A texture coordinate of a picture that runs on over a mesh starts over at 64 texels. */
static float coord_between(int a, int b)
{
    int d = b - a;
    if (d > 1024)
        a += 2048;
    else if (d < -1024)
        a -= 2048;
    return mixf((float)a, (float)b);
}

static void load_vertices(const Vtx *src, const Vtx *old, int n, int v0)
{
    const M4 *m = &s_mvp;
    int i;
    for (i = 0; i < n && v0 + i < SLOTS; i++) {
        const Vtx_t *p = &src[i].v;
        Vert *v = &s_vtx[v0 + i];
        RdrVtx *o = &v->c.v;
        float x = p->ob[0], y = p->ob[1], z = p->ob[2], cx, cy, cz, cw;
        if (old) {
            x = mixf(old[i].v.ob[0], x);
            y = mixf(old[i].v.ob[1], y);
            z = mixf(old[i].v.ob[2], z);
        }
        cx = x * m->m[0][0] + y * m->m[1][0] + z * m->m[2][0] + m->m[3][0];
        cy = x * m->m[0][1] + y * m->m[1][1] + z * m->m[2][1] + m->m[3][1];
        cz = x * m->m[0][2] + y * m->m[1][2] + z * m->m[2][2] + m->m[3][2];
        cw = x * m->m[0][3] + y * m->m[1][3] + z * m->m[2][3] + m->m[3][3];
        v->c.cx = cx;
        v->c.cy = cy;
        o->x = cx * s_port.sx + cw * (s_port.tx - s_seen[0]);
        o->y = -cy * s_port.sy + cw * (s_port.ty - s_seen[1]);
        o->z = cz;
        o->w = cw;
        v->off = (cx < -s_lim[0] * cw) | (cx > s_lim[1] * cw) << 1 | (cy < -s_lim[2] * cw) << 2 |
                 (cy > s_lim[3] * cw) << 3 | (s_near > 0 ? cw <= 0 : cz < -cw) << 4 | (cz > cw) << 5 | (cz < -cw) << 6;
        o->r = p->cn[0] / 255.0f;
        o->g = p->cn[1] / 255.0f;
        o->b = p->cn[2] / 255.0f;
        o->a = p->cn[3] / 255.0f;
        o->s = texcoord(p->tc[0], s_tex.ss);
        o->t = texcoord(p->tc[1], s_tex.ts);
        if (old) {
            o->s = coord_between(old[i].v.tc[0], p->tc[0]) * s_tex.ss / 65536.0f / 32.0f;
            o->t = coord_between(old[i].v.tc[1], p->tc[1]) * s_tex.ts / 65536.0f / 32.0f;
        }
        if (s_geom & G_FOG) {                         /* the fog, by depth, takes the alpha's place */
            float f = cw > 0 ? cz / cw * (float)s_fog_mul + (float)s_fog_ofs : 0;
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

static void modify_vertex(const Gfx *c)
{
    RdrVtx *v = &s_vtx[c->x & (SLOTS - 1)].c.v;
    if (c->y == G_MWO_POINT_RGBA) {
        float f[4];
        rgba32f(c->a, f);
        v->r = f[0];
        v->g = f[1];
        v->b = f[2];
        v->a = f[3];
    } else if (c->y == G_MWO_POINT_ST) {
        v->s = (float)(int16_t)(c->a >> 16) / 32.0f;
        v->t = (float)(int16_t)c->a / 32.0f;
    }
}

/* whether the vertices of some slots all lie off one side of the view */
static int all_off(int first, int last)
{
    int off = 63, i;
    for (i = first; i <= last && i < SLOTS; i++)
        off &= s_vtx[i].off;
    return first <= last && first < SLOTS && off != 0;
}

/* ---- the pixels' state --------------------------------------------------------------- */
static RdrState s_tri;                              /* what triangles are drawn under */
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
        if (s_bank[first + i] != p->c[i]) {
            s_bank[first + i] = p->c[i];
            changed = 1;
        }
    if (!changed)
        return;
    for (b = first >> 4; b <= (first + n - 1) >> 4 && b < 16; b++)
        s_bank_hash[b] = fnv(&s_bank[b * 16], 64, FNV_START);
}

/* The renderer's textures, kept by what they were made from. A palette made for one
 * frame may lie where another did: its gen, a hash of its colours, tells them apart,
 * and colours that went through the banks are hashed there. What no frame has used
 * for a while is let go; a full run of places gives up the one unused the longest. */
#define TEXCACHE 4096                                 /* a power of two */
#define TEXPROBE 8
#define TEXKEEP  600                                  /* pictures */
static struct { uint64_t key; int tex, w, h; uint32_t used, frame; } s_cache[TEXCACHE];
static uint32_t s_cache_clock, s_frames;

/* one axis of a slot's texture: the texels its wrap can reach */
static int tile_size(int window, int mask, int mode)
{
    int n = window;
    if (mask && (!(mode & GX_TX_CLAMP) || (1 << mask) < n))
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
            d.pal = im->pal;
            if (im->pal)
                d.pgen = im->pal->gen;
        }
    }
    key = fnv(&d, sizeof d, FNV_START);
    if (im && im->indexed && !im->pal)                /* the banks it reads */
        key = im->ci4 ? fnv(&s_bank_hash[s->palno & 15], sizeof s_bank_hash[0], key)
                      : fnv(s_bank_hash, sizeof s_bank_hash, key);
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
                if (im->pal)
                    c = i < im->pal->n ? im->pal->c[i] : 0;
                else
                    c = s_bank[im->ci4 ? (s->palno & 15) << 4 | (i & 15) : i];
            }
            *out++ = c;
        }
    }
}

static int slot_texture(const Slot *s, int *pw, int *ph)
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

/* a binding's three commands */
static void bind_texture(const Gfx *c)
{
    Slot *s = &s_slot[c->x & 7];
    if (c->p) {
        s->img = (const SbkImage *)c->p;
        s->ox = (int)(c->a & 0xFFFF);
        s->oy = (int)(c->a >> 16);
    } else if (c->b & 2) {                            /* the image of another slot (and its window) */
        const Slot *o = &s_slot[(c->b >> 8) & 7];
        s->img = o->img;
        s->ox = o->ox;
        s->oy = o->oy;
        s->s0 = o->s0;
        s->t0 = o->t0;
        s->w = o->w;
        s->h = o->h;
    }
}

static void bind_wrap(const Gfx *c)
{
    Slot *s = &s_slot[c->x & 7];
    s->cms = c->y;
    s->cmt = c->z;
    s->masks = (int)(c->a & 15);
    s->maskt = (int)((c->a >> 8) & 15);
    s->shifts = (int)((c->a >> 16) & 15);
    s->shiftt = (int)((c->a >> 24) & 15);
    s->palno = (int)c->b & 15;
}

/* a window's origin between two frames; a picture that repeats may have started over */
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
    Slot *s = &s_slot[c->x & 7];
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
    rgb[0] = CC_A[(s_cc0 >> 20) & 15];
    rgb[1] = CC_B[(s_cc1 >> 28) & 15];
    rgb[2] = CC_C[(s_cc0 >> 15) & 31];
    rgb[3] = CC_D[(s_cc1 >> 15) & 7];
    a[0] = AC_ABD[(s_cc0 >> 12) & 7];
    a[1] = AC_ABD[(s_cc1 >> 12) & 7];
    a[2] = AC_C[(s_cc0 >> 9) & 7];
    a[3] = AC_ABD[(s_cc1 >> 9) & 7];
}

static void combine_second(uint8_t rgb[4], uint8_t a[4])
{
    rgb[0] = CC_A[(s_cc0 >> 5) & 15];
    rgb[1] = CC_B[(s_cc1 >> 24) & 15];
    rgb[2] = CC_C[s_cc0 & 31];
    rgb[3] = CC_D[(s_cc1 >> 6) & 7];
    a[0] = AC_ABD[(s_cc1 >> 21) & 7];
    a[1] = AC_ABD[(s_cc1 >> 3) & 7];
    a[2] = AC_C[(s_cc1 >> 18) & 7];
    a[3] = AC_ABD[s_cc1 & 7];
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

static void fill_tile(RdrTile *rt, int t)
{
    const Slot *s = &s_slot[t];
    rt->tex = slot_texture(s, &rt->w, &rt->h);
    rt->s0 = s->s0 / 4.0f;
    rt->t0 = s->t0 / 4.0f;
    rt->sscale = shift_scale(s->shifts);
    rt->tscale = shift_scale(s->shiftt);
    rt->clamp_s = (s->cms & GX_TX_CLAMP) != 0 || s->masks == 0;
    rt->clamp_t = (s->cmt & GX_TX_CLAMP) != 0 || s->maskt == 0;
    rt->mirror_s = (s->cms & GX_TX_MIRROR) != 0;
    rt->mirror_t = (s->cmt & GX_TX_MIRROR) != 0;
    rt->mask_s = (int16_t)(s->masks ? 1 << s->masks : 0);
    rt->mask_t = (int16_t)(s->maskt ? 1 << s->maskt : 0);
    rt->clamp_w = (int16_t)s->w;
    rt->clamp_h = (int16_t)s->h;
}

/* the blender's equation, P * A + M * B, and what becomes of the pixel's coverage */
static void blender(RdrState *st)
{
    uint32_t bl = s_oml >> 16;
    int p = (bl >> 14) & 3, a = (bl >> 10) & 3, m = (bl >> 6) & 3, b = (bl >> 2) & 3;
    int cvg_x_alpha = (s_oml & 0x1000) != 0;
    st->aa = (s_oml & 0x8) != 0;
    st->force_bl = (s_oml & 0x4000) != 0;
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
    st->alpha_compare = (s_oml & 3) == 1 ? 1 : (s_oml & 3) == 3 ? 2 : 0;
    /* The texture edge modes multiply the coverage by the pixel's alpha: with
     * antialiasing a texel mixes in by its alpha, and one of none is not drawn;
     * without, it is cut at half. */
    if (cvg_x_alpha && st->aa && st->blend_mode == RDR_BLEND_OPAQUE) {
        st->blend_mode = RDR_BLEND_ALPHA;
        st->alpha_compare = 4;
        st->cvg_x_alpha = 1;
    } else if (cvg_x_alpha && !st->alpha_compare) {
        st->alpha_compare = 3;
    }
}

/* the state now; depth 0 for a rectangle, which has none */
static void state(RdrState *st, int tile0, int depth)
{
    int k, t0, t1, lod = (s_omh >> G_MDSFT_TEXTLOD) & 1;
    memset(st, 0, sizeof *st);
    st->cycle = ((s_omh >> G_MDSFT_CYCLETYPE) & 3) == 1 ? 2 : 1;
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
    memcpy(st->prim, s_prim, sizeof st->prim);
    memcpy(st->env, s_env, sizeof st->env);
    memcpy(st->fog, s_fogc, sizeof st->fog);
    memcpy(st->blend, s_blendc, sizeof st->blend);
    cut(st->scissor);
    st->prim_lod_frac = s_prim_lod;
    t0 = uses_texel(st, 0);
    t1 = uses_texel(st, 1);
    if (t0)
        fill_tile(&st->tile[0], tile0 & 7);
    if (t1)                                           /* the next slot, or with LOD on and no level the same */
        fill_tile(&st->tile[1], (lod && s_tex.level == 0 ? tile0 : tile0 + 1) & 7);
    if (lod && s_tex.level > 0 && (t0 || t1)) {
        st->lod_levels = s_tex.level + 1;
        for (k = 0; k < st->lod_levels; k++)
            fill_tile(&st->lod[k], (tile0 + k) & 7);
    }
    /* The averaging filter is the three-point one but in the very middle of four
     * texels, which only the rectangles of the shrunk sprites aim at: they get the
     * mean of the four, which there is what the bilinear one gives. */
    k = (s_omh >> G_MDSFT_TEXTFILT) & 3;
    st->filter = !(k & 2) ? RDR_POINT : (k & 1) && !depth ? RDR_BILINEAR : RDR_THREE_POINT;
    blender(st);
    if (depth && (s_geom & G_ZBUFFER)) {
        st->z_test = (s_oml & 0x10) != 0;
        st->z_write = (s_oml & 0x20) != 0;
        st->z_decal = ((s_oml >> 10) & 3) == 3;
    }
}

/* ---- triangles -------------------------------------------------------------------------- */
/* A pixel was drawn when any of 8 samples in it (4 lines, 2 across) fell inside the
 * triangle, so a seam between meshes narrower than a pixel never opened. The same
 * is had by first drawing the triangle grown by half a pixel of the 320 by 240 (its
 * edges pushed out, and cut to its box grown as much, so that a sharp corner makes
 * no spike), a hair behind the triangle itself: it fills a seam and never paints
 * over a neighbour that shares an edge. Triangles of under a pixel are left alone.
 * Returns the polygon's vertex count (0: not grown). */
static int grow(const RdrVtx v[3], RdrVtx out[8])
{
    float x[3], y[3], iw[3], nx[3], ny[3], px[16], py[16], qx[16], qy[16];
    float box[4], cross;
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
        float d = 1.0f + nx[i] * nx[k] + ny[i] * ny[k], f = 0.5f / (d < 1e-4f ? 1e-4f : d);
        px[k] = x[k] + (nx[i] + nx[k]) * f;
        py[k] = y[k] + (ny[i] + ny[k]) * f;
    }
    box[0] = fminf(x[0], fminf(x[1], x[2])) - 0.5f;
    box[1] = fmaxf(x[0], fmaxf(x[1], x[2])) + 0.5f;
    box[2] = fminf(y[0], fminf(y[1], y[2])) - 0.5f;
    box[3] = fmaxf(y[0], fmaxf(y[1], y[2])) + 0.5f;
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
    for (k = 0; k < n; k++) {                         /* each corner's attributes, from the triangle */
        float l0 = ((x[1] - px[k]) * (y[2] - py[k]) - (y[1] - py[k]) * (x[2] - px[k])) / cross;
        float l1 = ((x[2] - px[k]) * (y[0] - py[k]) - (y[2] - py[k]) * (x[0] - px[k])) / cross;
        float l2 = 1.0f - l0 - l1, q = l0 * iw[0] + l1 * iw[1] + l2 * iw[2], w;
        RdrVtx *o = &out[k];
        if (!(q > 1e-6f))
            return 0;
        w = 1.0f / q;
#define PERSP(f)  ((l0 * v[0].f * iw[0] + l1 * v[1].f * iw[1] + l2 * v[2].f * iw[2]) * w)
#define SHADE(f)  fminf(1.0f, fmaxf(0.0f, l0 * v[0].f + l1 * v[1].f + l2 * v[2].f))
        o->w = w;
        o->x = px[k] * w;
        o->y = py[k] * w;
        o->z = PERSP(z) + 2e-4f * w;                  /* the hair behind */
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
#define CORNERS 12
static void polygon(const RdrVtx *p, int n)
{
    RdrVtx out[3 * CORNERS];
    int k, m = 0;
    for (k = 1; k + 1 < n; k++) {
        out[m++] = p[0];
        out[m++] = p[k];
        out[m++] = p[k + 1];
    }
    if (m)
        rdr_triangles(&s_tri, out, m);
}

/* how far a vertex lies inside one side of the view. The left, right, top and bottom are
 * let out a little (the scissor cuts them to the pixel), so that no cut edge shows. */
#define GUARD 0.03125f
#define NEAR_DEPTH 1e-4f                              /* the depth, of 2, that is left to what is before the near plane */
static float inside(const Clip *c, int side)
{
    switch (side) {
    case 0:  return c->v.w + c->v.z;                  /* near */
    case 1:  return c->v.w - c->v.z;                  /* far */
    case 2:  return c->v.w * (s_lim[0] + GUARD) + c->cx;
    case 3:  return c->v.w * (s_lim[1] + GUARD) - c->cx;
    case 4:  return c->v.w * (s_lim[2] + GUARD) + c->cy;
    case 5:  return c->v.w * (s_lim[3] + GUARD) - c->cy;
    case 6:  return c->v.w - s_near * 0.01f;          /* before the eye, */
    default: return -c->v.w - c->v.z;                 /* and nearer than the near plane */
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
#undef MIX
    return o;
}

/* the part of a polygon of n corners that lies inside some sides (their bits), as a polygon
 * of up to CORNERS; how many it has (0: none is) */
static int clip(Clip p[CORNERS], int n, unsigned sides)
{
    Clip q[2 * CORNERS];
    int side, k;
    for (side = 0; side < 8 && n; side++) {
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

/* the state for triangles, found again only when a command has changed it. They were
 * clipped to the viewport as well as cut by the scissor. */
static void tri_state(void)
{
    if (!s_tri_old)
        return;
    s_tri_old = 0;
    state(&s_tri, s_tex.tile, 1);
    if (!gx_fills) {
        s_tri.scissor[0] = fmaxf(s_scissor[0], s_vp.tx - fabsf(s_vp.sx));
        s_tri.scissor[1] = fmaxf(s_scissor[1], s_vp.ty - fabsf(s_vp.sy));
        s_tri.scissor[2] = fminf(s_scissor[2], s_vp.tx + fabsf(s_vp.sx));
        s_tri.scissor[3] = fminf(s_scissor[3], s_vp.ty + fabsf(s_vp.sy));
    }
    if (s_log)
        fprintf(stderr, "state geom %08X omh %08X oml %08X cc %06X %08X tex %d %dx%d filter %d blend %d ac %d z %d%d fog %d scissor %.2f,%.2f-%.2f,%.2f\n",
                s_geom, s_omh, s_oml, s_cc0, s_cc1, s_tri.tile[0].tex, s_tri.tile[0].w, s_tri.tile[0].h, s_tri.filter,
                s_tri.blend_mode, s_tri.alpha_compare, s_tri.z_test, s_tri.z_write, s_tri.fog_blend,
                s_tri.scissor[0], s_tri.scissor[1], s_tri.scissor[2], s_tri.scissor[3]);
}

static void corners_draw(const Clip *p, int n)
{
    RdrVtx poly[CORNERS];
    int k;
    for (k = 0; k < n; k++)
        poly[k] = p[k].v;
    if (s_tri.aa && s_tri.z_test && !s_tri.z_decal &&
        (s_tri.blend_mode == RDR_BLEND_OPAQUE || s_tri.alpha_compare == 4)) {
        for (k = 1; k + 1 < n; k++) {                 /* not translucent: its coverage first */
            RdrVtx t[3], grown[8];
            t[0] = poly[0];
            t[1] = poly[k];
            t[2] = poly[k + 1];
            polygon(grown, grow(t, grown));
        }
    }
    polygon(poly, n);
}

/* what of a triangle is before the near plane, up to the eye: in front of all else, and what
 * is nearer in front of what is less so */
static void near_piece(const Clip t[3])
{
    Clip p[CORNERS];
    int k, n;
    memcpy(p, t, 3 * sizeof *t);
    n = clip(p, 3, 1u << 7 | 1u << 6 | 0x3C);
    for (k = 0; k < n; k++)
        p[k].v.z = p[k].v.w * (NEAR_DEPTH * p[k].v.w / s_near - 1);
    if (n)
        corners_draw(p, n);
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
    if (s_geom & (CULL_FRONT | CULL_BACK)) {
        /* det(x, y, w) is the area on the screen times w0 w1 w2: its sign is the facing,
         * for a triangle that reaches behind the eye as well. y runs down. */
        const RdrVtx *d = &v[0]->c.v, *e = &v[1]->c.v, *f = &v[2]->c.v;
        double det = (double)d->x * ((double)e->y * f->w - (double)f->y * e->w) -
                     (double)d->y * ((double)e->x * f->w - (double)f->x * e->w) +
                     (double)d->w * ((double)e->x * f->y - (double)f->x * e->y);
        if (((s_geom & CULL_BACK) && det >= 0) || ((s_geom & CULL_FRONT) && det <= 0))
            return;
    }
    for (k = 0; k < 3; k++) {
        p[k] = v[k]->c;
        if (!(s_geom & G_SHADING_SMOOTH)) {           /* flat: the first vertex's colour (the alpha its own) */
            p[k].v.r = v[0]->c.v.r;
            p[k].v.g = v[0]->c.v.g;
            p[k].v.b = v[0]->c.v.b;
        }
    }
    tri_state();
    s_depth_used |= s_tri.z_write;
    off = v[0]->off | v[1]->off | v[2]->off;
    if ((off & 64) && s_near > 0)
        near_piece(p);
    if (off && !(n = clip(p, 3, 0x3F)))
        return;
    if (s_log)
        fprintf(stderr, "tri #%d  %.1f,%.1f %.1f,%.1f %.1f,%.1f  w %.2f %.2f %.2f  %d corners\n", s_tris,
                p[0].v.x / p[0].v.w, p[0].v.y / p[0].v.w, p[1].v.x / p[1].v.w, p[1].v.y / p[1].v.w,
                p[2].v.x / p[2].v.w, p[2].v.y / p[2].v.w, p[0].v.w, p[1].v.w, p[2].v.w, n);
    corners_draw(p, n);
}

/* ---- rectangles ------------------------------------------------------------------------ */
/* a corner's coordinate, in quarter pixels: 12 bits, or 16 and a sign (GX_QUARTERS) */
static float corner(uint32_t v)
{
    return (gx_fills ? (float)(int16_t)v : (float)(v & 0xFFF)) / 4.0f;
}

static void corners(const Gfx *c, float r[4])
{
    r[0] = corner(c->a);
    r[1] = corner(c->a >> 16);
    r[2] = corner(c->b);
    r[3] = corner(c->b >> 16);
}

/* where a rectangle command's rectangle goes in the picture */
static void rect_find(const Gfx *c, const Gfx *o, float r[4])
{
    float is[4];
    int i;
    corners(c, r);
    memcpy(is, r, sizeof is);
    rect_place(r, s_frame, c, s_part);
    if (s_scrolls) {
        for (i = 0; i < 4; i++)
            r[i] += s_scroll[i & 1];
    } else if (o) {
        float a[4];
        corners(o, a);
        rect_place(a, s_older, o, s_part_old ? s_part_old : &s_older->part[s_older->part_of[o - s_older->list]]);
        for (i = 0; i < 4; i++)
            r[i] = mixf(a[i], r[i]);
    }
    zoomed(r, is);
    for (i = 0; i < 4; i++)
        r[i] -= s_seen[i & 1];
}

/* textured: corners in 10.2 (the lower right not in it), the first texel in 10.5 and
 * the steps a pixel in 5.10 */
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
    if (r[2] - r[0] != is[2] - is[0] && r[2] > r[0])  /* (it grows between two frames, or covers more) */
        dsdx *= (is[2] - is[0]) / (r[2] - r[0]);
    if (r[3] - r[1] != is[3] - is[1] && r[3] > r[1])
        dtdy *= (is[3] - is[1]) / (r[3] - r[1]);
    if (s_log)
        fprintf(stderr, "texrect %.2f,%.2f-%.2f,%.2f st %.2f,%.2f step %.3f,%.3f omh %08X oml %08X cc %06X %08X slot %d tex %d %dx%d filter %d blend %d ac %d\n",
                r[0], r[1], r[2], r[3], s, t, dsdx, dtdy, s_omh, s_oml, s_cc0, s_cc1,
                tile, st.tile[0].tex, st.tile[0].w, st.tile[0].h, st.filter, st.blend_mode, st.alpha_compare);
    rdr_rect(&st, r[0], r[1], r[2], r[3], s, t, dsdx, dtdy, 0, NULL);
}

/* one colour, x1 and y1 not in it */
static void rect_colour(float x0, float y0, float x1, float y1, unsigned c5551)
{
    RdrState st;
    float c[4];
    memset(&st, 0, sizeof st);
    st.cycle = 1;
    cut(st.scissor);
    c[0] = (float)((c5551 >> 11) & 31) / 31.0f;
    c[1] = (float)((c5551 >> 6) & 31) / 31.0f;
    c[2] = (float)((c5551 >> 1) & 31) / 31.0f;
    c[3] = 1.0f;
    if (s_log)
        fprintf(stderr, "colour %.2f,%.2f-%.2f,%.2f %04X\n", x0, y0, x1, y1, c5551);
    rdr_rect(&st, x0, y0, x1, y1, 0, 0, 0, 0, 1, c);
}

static void rect_fill(const Gfx *c, const Gfx *o)
{
    RdrState st;
    float r[4], x0, y0, x1, y1;
    rect_find(c, o, r);
    x0 = r[0];
    y0 = r[1];
    x1 = r[2];
    y1 = r[3];
    if (((s_omh >> G_MDSFT_CYCLETYPE) & 3) == 3) {    /* the fill cycle: the fill colour, x1 and y1 in it */
        rect_colour(x0, y0, x1 + 1, y1 + 1, s_fill >> 16);
        return;
    }
    state(&st, 0, 0);                                 /* else the combiner's colour, without a texture */
    memset(st.tile, 0, sizeof st.tile);
    memset(st.lod, 0, sizeof st.lod);
    st.lod_levels = 0;
    if (s_log)
        fprintf(stderr, "fillrect %.2f,%.2f-%.2f,%.2f oml %08X cc %06X %08X prim %.2f %.2f %.2f %.2f\n", x0, y0, x1, y1,
                s_oml, s_cc0, s_cc1, s_prim[0], s_prim[1], s_prim[2], s_prim[3]);
    rdr_rect(&st, x0, y0, x1, y1, 0, 0, 0, 0, 2, NULL);
}

/* the depth of a part of the picture, to the farthest */
static void clear_depth(const Gfx *c)
{
    static const uint8_t at[6][2] = { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 }, { 0, 1 } };
    float w = s_seen[2] - s_seen[0], h = s_seen[3] - s_seen[1];
    RdrState st;
    RdrVtx q[6];
    int i;
    if (!s_depth_used)
        return;                                       /* it is there already, all of it */
    memset(&st, 0, sizeof st);
    cut(st.scissor);
    if (!gx_fills) {
        st.scissor[0] = fmaxf((float)(c->a & 0xFFFF), s_scissor[0]);
        st.scissor[1] = fmaxf((float)(c->a >> 16), s_scissor[1]);
        st.scissor[2] = fminf((float)(c->b & 0xFFFF), s_scissor[2]);
        st.scissor[3] = fminf((float)(c->b >> 16), s_scissor[3]);
    }
    if (st.scissor[0] <= 0 && st.scissor[1] <= 0 && st.scissor[2] >= w && st.scissor[3] >= h) {
        rdr_clear_depth();
        s_depth_used = 0;
        return;
    }
    st.cycle = 1;                                     /* a part: the farthest depth drawn there, no colour */
    st.blend_mode = RDR_BLEND_MEM;
    st.z_write = 1;
    memset(q, 0, sizeof q);
    for (i = 0; i < 6; i++) {
        q[i].x = at[i][0] * w;
        q[i].y = at[i][1] * h;
        q[i].z = q[i].w = 1;
    }
    rdr_triangles(&st, q, 6);
}

/* one colour over a part of the screen, or over all the window has for that part */
static void clear_colour(const Gfx *c)
{
    unsigned colour = (unsigned)c->x << 8 | c->y;
    if (gx_fills)
        rect_colour(s_space.to[0] - s_seen[0], s_space.to[1] - s_seen[1], s_space.to[2] - s_seen[0],
                    s_space.to[3] - s_seen[1], colour);
    else
        rect_colour((float)(c->a & 0xFFFF), (float)(c->a >> 16), (float)(c->b & 0xFFFF), (float)(c->b >> 16), colour);
}

/* ---- out of focus ------------------------------------------------------------------- *
 * The picture so far is drawn small into its own corner, a pixel there for BLUR_STEP of the
 * console's each way, each the mean of BLUR_TAPS by BLUR_TAPS places around it, the near ones
 * counting most; and the corner is drawn over all of it, evenly from pixel to pixel. */
#define BLUR_STEP 5
#define BLUR_TAPS 8                                 /* even; two to a pixel of the small picture */

static int s_out_w, s_out_h;                        /* the output's pixels */

static void blur_tile(RdrTile *t, int tex, int w, int h, float ds, float dt)
{
    memset(t, 0, sizeof *t);
    t->tex = tex;
    t->w = w;
    t->h = h;
    t->s0 = -ds;
    t->t0 = -dt;
    t->sscale = t->tscale = 1;
    t->clamp_s = t->clamp_t = 1;
}

static void blur(void)
{
    float w = s_seen[2] - s_seen[0], h = s_seen[3] - s_seen[1], kx = (float)s_out_w / w, ky = (float)s_out_h / h;
    float step = fmaxf(2, floorf(BLUR_STEP * ky + 0.5f)), sum = 0;
    int sw = (int)ceilf((float)s_out_w / step), sh = (int)ceilf((float)s_out_h / step), tex = rdr_picture(), i, j;
    RdrState st;
    if (!tex)
        return;
    memset(&st, 0, sizeof st);
    st.cycle = 1;
    st.filter = RDR_BILINEAR;
    st.scissor[2] = w;
    st.scissor[3] = h;
    for (i = 0; i < 3; i++)
        st.cc.a[0][i] = RDR_CC_ZERO;
    st.cc.a[0][3] = RDR_CC_PRIM;
    st.cc.rgb[0][0] = RDR_CC_TEXEL0;                /* the mean of two places, opposite each other */
    st.cc.rgb[0][1] = st.cc.rgb[0][3] = RDR_CC_TEXEL1;
    st.cc.rgb[0][2] = RDR_CC_PRIM_LOD_FRAC;
    st.prim_lod_frac = 0.5f;
    st.blend_mode = RDR_BLEND_ALPHA;
    for (j = 0; j < BLUR_TAPS / 2; j++)
        for (i = 0; i < BLUR_TAPS; i++) {
            const float mid = (BLUR_TAPS - 1) / 2.0f;
            float x = (float)i - mid, y = (float)j - mid, weight = (mid + 0.5f - fabsf(x)) * (mid + 0.5f - fabsf(y));
            sum += weight;
            st.prim[3] = weight / sum;              /* (so what is there is the mean of all so far) */
            blur_tile(&st.tile[0], tex, s_out_w, s_out_h, x * step / 2, y * step / 2);
            blur_tile(&st.tile[1], tex, s_out_w, s_out_h, -x * step / 2, -y * step / 2);
            rdr_rect(&st, 0, 0, (float)sw / kx, (float)sh / ky, step * kx / 2 - 0.5f, step * ky / 2 - 0.5f, step * kx, step * ky, 0, NULL);
        }
    tex = rdr_picture();
    st.blend_mode = RDR_BLEND_OPAQUE;
    st.cc.rgb[0][0] = st.cc.rgb[0][1] = st.cc.rgb[0][2] = RDR_CC_ZERO;
    st.cc.rgb[0][3] = RDR_CC_TEXEL0;
    st.prim[3] = 1;
    blur_tile(&st.tile[0], tex, sw, sh, 0, 0);
    memset(&st.tile[1], 0, sizeof st.tile[1]);
    rdr_rect(&st, 0, 0, w, h, kx / step / 2 - 0.5f, ky / step / 2 - 0.5f, kx / step, ky / step, 0, NULL);
}

/* ---- the list ---------------------------------------------------------------------- */
static void viewport(const Vp_t *v, const Vp_t *a)
{
    s_vp.sx = (float)v->vscale[0] / 4.0f;
    s_vp.sy = (float)v->vscale[1] / 4.0f;
    s_vp.tx = (float)v->vtrans[0] / 4.0f;
    s_vp.ty = (float)v->vtrans[1] / 4.0f;
    if (a) {
        s_vp.sx = mixf((float)a->vscale[0] / 4.0f, s_vp.sx);
        s_vp.sy = mixf((float)a->vscale[1] / 4.0f, s_vp.sy);
        s_vp.tx = mixf((float)a->vtrans[0] / 4.0f, s_vp.tx);
        s_vp.ty = mixf((float)a->vtrans[1] / 4.0f, s_vp.ty);
    }
    port_set();
    if (s_log)
        fprintf(stderr, "viewport %g by %g at %g, %g\n", s_vp.sx * 2, s_vp.sy * 2, s_vp.tx, s_vp.ty);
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

static void space(const Gfx *c, const Gfx *o)
{
    float at[4], open = c->y / 255.0f;
    int i;
    for (i = 0; i < 4; i++)
        at[i] = (float)(int16_t)((i < 2 ? c->a : c->b) >> (i & 1) * 16);
    if (o) {
        for (i = 0; i < 4; i++)
            at[i] = mixf((float)(int16_t)((i < 2 ? o->a : o->b) >> (i & 1) * 16), at[i]);
        open = mixf(o->y / 255.0f, open);
    }
    if (gx_fills)
        space_set(c->x, open, at);
}

/* a tiled map's place against the frame before's, the short way round (quarter pixels) */
static void scroll(const Gfx *c, const Gfx *o)
{
    int i;
    s_scrolls = 1;
    s_scroll[0] = s_scroll[1] = 0;
    for (i = 0; i < 2 && o; i++) {
        int d = (int16_t)(c->a >> i * 16) - (int16_t)(o->a >> i * 16), round = (int16_t)(c->b >> i * 16);
        if (d > round / 2)
            d -= round;
        else if (d < -round / 2)
            d += round;
        if (d >= -64 && d <= 64)                      /* (as far as the tiles beyond the edge reach) */
            s_scroll[i] = (float)d / 4 * (1 - s_k);
    }
}

/* a new thing: its rectangles go where most do until it says otherwise */
static void mark(const Gfx *c)
{
    size_t i = (size_t)(c - s_frame->list);
    uint32_t m;
    s_part = &s_frame->part[s_frame->part_of[i]];
    m = s_frame->mate[i];
    s_part_old = s_older && m ? &s_older->part[s_older->part_of[m - 1]] : NULL;
    if (c->x == 0) {
        s_place = GX_PLACE_MIDDLE;
        s_scrolls = 0;
    }
}

/* a colour between two frames */
static uint32_t colour_between(uint32_t a, uint32_t b)
{
    uint32_t c = 0;
    int s;
    for (s = 0; s < 32; s += 8)
        c |= (uint32_t)(mixf((float)(a >> s & 255), (float)(b >> s & 255)) + 0.5f) << s;
    return c;
}

static const Sky *s_sky;                            /* the sky whose list is run: its own sphere is not
                                                       drawn, the fine one is, */
static int s_sky_drawn;                             /* or has been */

/* in place of the first triangle of a sky that has no texture: the state is its */
static void sky_draw(const Sky *s)
{
    uint32_t geom = s_geom;
    Vert keep[SLOTS];
    int r, c, i, n;
    s_sky_drawn = 1;
    s_sky = NULL;
    memcpy(keep, s_vtx, sizeof keep);
    s_geom &= ~(uint32_t)(CULL_FRONT | CULL_BACK);
    for (r = 0; r + 1 < SKY_ROWS; r++)
        for (c = 0; c < SKY_COLS; c += n) {
            n = SKY_COLS - c < SLOTS / 2 - 1 ? SKY_COLS - c : SLOTS / 2 - 1;
            load_vertices(&s->v[r][c], NULL, n + 1, 0);
            load_vertices(&s->v[r + 1][c], NULL, n + 1, SLOTS / 2);
            for (i = 0; i < n; i++) {
                triangle(i, i + 1, SLOTS / 2 + i);
                triangle(i + 1, SLOTS / 2 + i + 1, SLOTS / 2 + i);
            }
        }
    s_geom = geom;
    memcpy(s_vtx, keep, sizeof keep);
    s_sky = s;
}

/* whether a sky's sphere takes the place of the triangles that come */
static int sky_instead(void)
{
    if (!s_sky || s_tex.on)
        return 0;
    if (!s_sky_drawn)
        sky_draw(s_sky);
    return 1;
}

/* dry: what the list draws is left out, what it sets is not */
static void run(const Gfx *g, int dry)
{
    const Gfx *stack[18];
    int sp = 0;
    s_sky = NULL;
    while (g) {
        const Gfx *c = g++, *o = NULL;
        if (sp == 0 && s_older) {
            uint32_t m = s_frame->mate[c - s_frame->list];
            if (m)
                o = &s_older->list[m - 1];
        }
        if (dry && (c->op == GX_VTX || c->op == GX_TRI1 || c->op == GX_TRI2 || c->op == GX_FILLRECT ||
                    c->op == GX_CLEAR_DEPTH || c->op == GX_CLEAR_COLOUR || c->op == GX_BLUR || c->op == GX_CULL || c->op == GX_MODVTX))
            continue;
        switch (c->op) {
        /* what is drawn */
        case GX_VTX:
            load_vertices((const Vtx *)c->p, o ? (const Vtx *)o->p : NULL, c->x, c->y);
            continue;
        case GX_MODVTX:
            modify_vertex(c);
            continue;
        case GX_TRI1:
            if (sky_instead())
                continue;
            triangle(c->x, c->y, c->z);
            continue;
        case GX_TRI2:
            if (sky_instead())
                continue;
            triangle(c->x, c->y, c->z);
            triangle((c->a >> 16) & 0xFF, (c->a >> 8) & 0xFF, c->a & 0xFF);
            continue;
        case GX_TEXRECT:                              /* its coordinates follow */
            if (!dry)
                rect_tex(c, o, g[0].a, g[1].a);
            g += 2;
            continue;
        case GX_FILLRECT:
            rect_fill(c, o);
            continue;
        case GX_CLEAR_DEPTH:
            clear_depth(c);
            continue;
        case GX_CLEAR_COLOUR:
            clear_colour(c);
            continue;
        case GX_BLUR:
            blur();
            s_tri_old = 1;
            continue;

        /* whose it is, and where in the window it goes */
        case GX_MARK:
            mark(c);
            continue;
        case GX_PLACE:
            s_place = c->x;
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
            if (sp < 18) {
                if (c->x && gx_fills && !dry) {       /* (a sky calls no lists) */
                    s_sky = sbk_sky((const Gfx *)c->p);
                    s_sky_drawn = 0;
                }
                stack[sp++] = g;
                g = (const Gfx *)c->p;
            } else {
                fprintf(stderr, "drawer: lists called more than 18 deep\n");
            }
            continue;
        case GX_JUMP:
            g = (const Gfx *)c->p;
            continue;
        case GX_CULL:
            if (!all_off(c->x, c->y))
                continue;
            /* fall through */
        case GX_END:
            if (sp == 0)
                return;
            g = stack[--sp];
            s_sky = NULL;
            continue;

        /* the vertices' transform: no part of the state triangles are drawn under */
        case GX_MTX:
            matrix(c, o);
            continue;
        case GX_POPMTX:
            if (s_mvn > 0)
                s_mvn--;
            mvp_update();
            continue;
        case GX_FORCEMTX:
            m4_load(&s_mvp, (const Mtx *)c->p);
            continue;
        case GX_FOGFACTOR:
            s_fog_mul = (int16_t)(c->a >> 16);
            s_fog_ofs = (int16_t)c->a;
            continue;

        /* that state */
        case GX_SPACE: space(c, o); break;
        case GX_VIEWPORT: viewport(&((const Vp *)c->p)->vp, o ? &((const Vp *)o->p)->vp : NULL); break;
        case GX_GEOM_SET: s_geom |= c->a; break;
        case GX_GEOM_CLEAR: s_geom &= ~c->a; break;
        case GX_OTHERMODE_H: other_mode(&s_omh, c); break;
        case GX_OTHERMODE_L: other_mode(&s_oml, c); break;
        case GX_SETOTHERMODE:
            s_omh = c->a;
            s_oml = c->b;
            break;
        case GX_TEXTURE:
            s_tex.on = c->x;
            s_tex.tile = c->y & 7;
            s_tex.level = c->z & 7;
            s_tex.ss = (float)(c->a >> 16);
            s_tex.ts = (float)(c->a & 0xFFFF);
            break;
        case GX_SCISSOR:
            s_scissor[0] = corner(c->a);
            s_scissor[1] = corner(c->a >> 16);
            s_scissor[2] = corner(c->b);
            s_scissor[3] = corner(c->b >> 16);
            break;
        case GX_BIND: bind_texture(c); break;
        case GX_BIND_WRAP: bind_wrap(c); break;
        case GX_WINDOW: bind_window(c, o); break;
        case GX_PALETTE: palette_banks(c->x, c->y + 1, (const SbkPalette *)c->p); break;
        case GX_FILLCOLOR: s_fill = c->a; break;
        case GX_FOGCOLOR: rgba32f(c->a, s_fogc); break;
        case GX_BLENDCOLOR: rgba32f(c->a, s_blendc); break;
        case GX_PRIMCOLOR:
            rgba32f(o ? colour_between(o->a, c->a) : c->a, s_prim);
            s_prim_lod = (float)c->y / 255.0f;
            break;
        case GX_ENVCOLOR: rgba32f(o ? colour_between(o->a, c->a) : c->a, s_env); break;
        case GX_COMBINE:
            s_cc0 = c->a & 0xFFFFFF;
            s_cc1 = c->b;
            break;

        /* nothing to do: a sync; the lights, which light nothing; a rectangle's depth,
         * which none is tested by */
        case GX_NOP:
        case GX_LOOKAT:
        case GX_LIGHT:
        case GX_LIGHTCOL:
        case GX_NUMLIGHTS:
        case GX_PRIMDEPTH:
            continue;
        default:
            unknown(c->op);
            continue;
        }
        s_tri_old = 1;
    }
}

/* 1 when there is a renderer to draw with */
static int start(void)
{
    int i;
    s_log = getenv("SBK_DRAWLOG") != NULL;
    s_texdump = getenv("SBK_TEXDUMP");
    if (getenv("SBK_ONLYTRIS"))
        s_only = atoi(getenv("SBK_ONLYTRIS"));
    if (getenv("SBK_SKIPTRIS"))
        s_skip = atoi(getenv("SBK_SKIPTRIS"));
    for (i = 0; i < 8; i++)
        s_slot[i].w = s_slot[i].h = 1;
    for (i = 0; i < 4; i++)
        s_mv[0].m[i][i] = s_proj.m[i][i] = 1;
    mvp_update();
    s_vp.sx = s_vp.tx = FRAME_W / 2;
    s_vp.sy = s_vp.ty = FRAME_H / 2;
    s_scissor[2] = FRAME_W;
    s_scissor[3] = FRAME_H;
    s_carried = s_now;
    return rdr_init();
}

/* the frame before, of which nothing is known: nothing is blended with it */
static void frame_set(const Frame *f, const Frame *older, float k)
{
    s_frame = f;
    s_older = older;
    s_k = k;
    s_part = &f->part[0];
    s_part_old = older ? &older->part[0] : NULL;
    s_place = GX_PLACE_MIDDLE;
    s_scrolls = 0;
    s_zoom.k = 0;
}

/* f's list finds the state as the one before it left it, and what is after it comes next */
static void state_keep(Frame *f)
{
    if (!f->state && !(f->state = malloc(sizeof(State)))) {
        fprintf(stderr, "drawer: out of memory\n");
        exit(1);
    }
    memcpy(f->state, &s_carried, sizeof(State));
    f->has_state = 1;
}

void sbk_frame_skip(Frame *f)
{
    if (f->has_state)
        return;
    state_keep(f);
    s_now = s_carried;
    frame_set(f, NULL, 1);
    run(f->list, 1);
    s_carried = s_now;
}

/* what of the picture's plane a window of w by h pixels shows, when it is filled: the part the
 * console showed just fits */
void sbk_picture_seen(int w, int h, float seen[4])
{
    float k = fminf((float)w / SHOWN_W, (float)h / SHOWN_H), fw = (float)w / k, fh = (float)h / k;
    seen[0] = MID_X - fw / 2;
    seen[1] = MID_Y - fh / 2;
    seen[2] = MID_X + fw / 2;
    seen[3] = MID_Y + fh / 2;
}

int sbk_draw_start(void)
{
    static int started;                               /* 1: there is a renderer; -1: there is none */
    if (!started)
        started = start() ? 1 : -1;
    return started > 0;
}

void sbk_draw_frame(Frame *f, const Frame *older, float k, int w, int h)
{
    int fresh = !f->has_state, ww = w, wh = h, i;
    if (older && fresh)                               /* (blended colours are not carried on) */
        sbk_frame_skip(f);
    else if (fresh)
        state_keep(f);
    memcpy(&s_now, f->state, sizeof s_now);
    frame_set(f, older, k);
    s_frames++;
    s_tris = 0;
    s_tri_old = 1;                                    /* (so that its textures count as used in this frame) */
    s_depth_used = 0;
    memset(s_safe, 0, sizeof s_safe);
    if (gx_fills) {
        sbk_picture_seen(w, h, s_seen);
        sbk_touch_safe(w, h, s_safe);
        for (i = 0; i < 4; i++)
            s_safe[i] *= (s_seen[2] - s_seen[0]) / (float)w;
    } else
        rdr_target_size(w, h, FRAME_W, FRAME_H, &w, &h);
    page_set(f->page);
    port_set();
    if (s_log)
        fprintf(stderr, "frame %u\n", (unsigned)sbk_frame());
    s_out_w = w;
    s_out_h = h;
    rdr_frame_begin(s_seen[2] - s_seen[0], s_seen[3] - s_seen[1], w, h);
    run(f->list, 0);
    if (fresh && !older)
        s_carried = s_now;
    sbk_touch_draw(s_seen[2] - s_seen[0], s_seen[3] - s_seen[1], w, h, ww, wh);
    textures_trim();
    rdr_frame_end();
}
