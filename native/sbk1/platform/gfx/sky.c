/* sky.c: the skies' colours, evened out.
 *
 * A course's sky is a sphere of about a hundred triangles around the eye. Its colours are
 * given at the corners, up to 45 degrees apart, and go straight from one to the next: a sun's
 * glare is a star with four or eight points, a dusk has corners. The console showed little of
 * that at a time; a window that is high or wide shows it whole.
 *
 * So a filled window gets a finer sphere. The colour in each direction is the mean of the
 * coarse one's around it, as far as REACH degrees; that dulls the bright places, and what
 * they lack is added again, evened out the same way (AGAIN times). Next to the textured band
 * some skies have at the horizon the colours stay as they were, for the band is painted to
 * meet them, and nothing is taken from the other side of it. The textured parts are drawn over
 * the sphere, as they were. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "sky.h"

#define REACH  25.0f        /* degrees */
#define SEAM   14.0f        /* from this near a textured part on, the colours turn to what they were */
#define AGAIN  3
#define RADIUS 12500.0f     /* the skies' own */
#define SKIES  16
#define DIRS   (SKY_ROWS * SKY_COLS)
#define RAD    0.017453292f

typedef struct { float p[3], c[3]; } Corner;
typedef struct { Corner v[3]; int textured; } Face;

/* the triangles of a sky's list, with their corners' places and colours */
static int faces_read(const Gfx *g, Face *out, int most)
{
    Corner slot[32];
    int textured = 0, n = 0, i, t;
    memset(slot, 0, sizeof slot);
    for (; g->op != GX_END && g->op != GX_JUMP; g++) {
        if (g->op == GX_VTX) {
            const Vtx *v = (const Vtx *)g->p;
            for (i = 0; i < g->x && g->y + i < 32; i++) {
                Corner *c = &slot[g->y + i];
                for (t = 0; t < 3; t++) {
                    c->p[t] = v[i].v.ob[t];
                    c->c[t] = v[i].v.cn[t];
                }
            }
        } else if (g->op == GX_MODVTX && g->y == G_MWO_POINT_RGBA) {
            for (t = 0; t < 3; t++)
                slot[g->x & 31].c[t] = (float)(g->a >> (24 - t * 8) & 255);
        } else if (g->op == GX_TEXTURE) {
            textured = g->x != 0;
        } else if (g->op == GX_TRI1 || g->op == GX_TRI2) {
            uint32_t tri[2] = { (uint32_t)g->x << 16 | (uint32_t)g->y << 8 | g->z, g->a };
            for (t = 0; t < (g->op == GX_TRI2 ? 2 : 1) && n < most; t++, n++) {
                for (i = 0; i < 3; i++)
                    out[n].v[i] = slot[tri[t] >> (16 - i * 8) & 31];
                out[n].textured = textured;
            }
        }
    }
    return n;
}

static float dot(const float a[3], const float b[3]) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }

static void cross(const float a[3], const float b[3], float o[3])
{
    o[0] = a[1] * b[2] - a[2] * b[1];
    o[1] = a[2] * b[0] - a[0] * b[2];
    o[2] = a[0] * b[1] - a[1] * b[0];
}

/* the colour a face has in the direction d, seen from the middle; 0 when d does not meet it */
static int face_colour(const Face *f, const float d[3], float c[3])
{
    float n[3], w[3], sum, det;
    int i;
    cross(f->v[1].p, f->v[2].p, n);
    det = dot(f->v[0].p, n);
    if (fabsf(det) < 1)
        return 0;
    w[0] = dot(d, n) / det;
    cross(f->v[2].p, f->v[0].p, n);
    w[1] = dot(d, n) / det;
    cross(f->v[0].p, f->v[1].p, n);
    w[2] = dot(d, n) / det;
    sum = w[0] + w[1] + w[2];
    if (!(sum > 0) || w[0] < -1e-5f * sum || w[1] < -1e-5f * sum || w[2] < -1e-5f * sum)
        return 0;
    for (i = 0; i < 3; i++)
        c[i] = (w[0] * f->v[0].c[i] + w[1] * f->v[1].c[i] + w[2] * f->v[2].c[i]) / sum;
    return 1;
}

typedef struct {
    float d[DIRS][3];       /* the directions */
    float was[DIRS][3];     /* the coarse sky's colours there, */
    uint8_t has[DIRS];      /* where it has any: 1, and 2 and so on for parts that do not touch */
    float now[DIRS][3], lack[DIRS][3], sum[DIRS][3];
    Face face[256];
} Work;

/* numbers the parts of the coarse sky from 2 on: a band all around makes two */
static void parts_number(Work *w)
{
    static int todo[DIRS * 4];
    int i, k, n, part = 1;
    for (i = 0; i < DIRS; i++) {
        if (w->has[i] != 1)
            continue;
        w->has[i] = (uint8_t)++part;
        todo[0] = i;
        for (n = 1; n > 0;) {
            int at = todo[--n], r = at / SKY_COLS, c = at % SKY_COLS;
            int next[4] = { r * SKY_COLS + (c + 1) % SKY_COLS, r * SKY_COLS + (c + SKY_COLS - 1) % SKY_COLS,
                            r > 0 ? at - SKY_COLS : at, r + 1 < SKY_ROWS ? at + SKY_COLS : at };
            for (k = 0; k < 4; k++)
                if (w->has[next[k]] == 1) {
                    w->has[next[k]] = (uint8_t)part;
                    todo[n++] = next[k];
                }
        }
    }
}

/* out: the mean of in around each direction, of those in the same part of the coarse sky */
static void even_out(const Work *w, const float in[][3], float out[][3])
{
    int span = (int)(REACH / 4.5f) + 1, r, c, q, k, i;
    float least = cosf(REACH * RAD);
    for (r = 0; r < SKY_ROWS; r++)
        for (c = 0; c < SKY_COLS; c++) {
            int at = r * SKY_COLS + c;
            float sum[3] = { 0, 0, 0 }, all = 0;
            if (!w->has[at])
                continue;
            for (q = r - span < 0 ? 0 : r - span; q <= r + span && q < SKY_ROWS; q++) {
                float size = cosf((-90 + 4.5f * (float)q) * RAD);     /* (a row near a pole is short) */
                for (k = q * SKY_COLS; k < (q + 1) * SKY_COLS; k++) {
                    float near = dot(w->d[at], w->d[k]) - least;
                    if (near <= 0 || w->has[k] != w->has[at])
                        continue;
                    near *= near * size;
                    all += near;
                    for (i = 0; i < 3; i++)
                        sum[i] += near * in[k][i];
                }
            }
            for (i = 0; i < 3; i++)
                out[at][i] = all > 0 ? sum[i] / all : 0;
        }
}

static void make(Sky *s, const Gfx *list)
{
    Work *w = (Work *)calloc(1, sizeof *w);
    uint8_t *band;
    int n, i, k, r, c, t;
    if (!w) {
        fprintf(stderr, "sky: out of memory\n");
        exit(1);
    }
    band = calloc(1, DIRS);
    if (!band) {
        fprintf(stderr, "sky: out of memory\n");
        exit(1);
    }
    n = faces_read(list, w->face, 256);
    for (i = 0; i < DIRS; i++) {
        float el = (-90 + 4.5f * (float)(i / SKY_COLS)) * RAD, az = 4.5f * (float)(i % SKY_COLS) * RAD, no[3];
        w->d[i][0] = cosf(el) * sinf(az);
        w->d[i][1] = sinf(el);
        w->d[i][2] = -cosf(el) * cosf(az);
        for (k = 0; k < n; k++) {
            if (w->face[k].textured)
                band[i] |= (uint8_t)face_colour(&w->face[k], w->d[i], no);
            else if (!w->has[i])
                w->has[i] = (uint8_t)face_colour(&w->face[k], w->d[i], w->was[i]);
        }
    }
    parts_number(w);
    even_out(w, w->was, w->now);
    for (k = 0; k < AGAIN; k++) {
        for (i = 0; i < DIRS; i++)
            for (t = 0; t < 3; t++)
                w->lack[i][t] = w->has[i] ? w->was[i][t] - w->now[i][t] : 0;
        even_out(w, w->lack, w->sum);
        for (i = 0; i < DIRS; i++)
            for (t = 0; t < 3; t++)
                w->now[i][t] += w->sum[i][t];
    }
    for (i = 0; i < DIRS; i++) {
        float near = -1, part;
        if (!w->has[i])
            continue;
        for (k = 0; k < DIRS; k++)
            if (band[k] && !w->has[k])
                near = fmaxf(near, dot(w->d[i], w->d[k]));
        part = acosf(near > 1 ? 1 : near) / RAD / SEAM;
        if (part >= 1)
            continue;
        part = part * part * (3 - 2 * part);
        for (t = 0; t < 3; t++)
            w->now[i][t] = w->was[i][t] + (w->now[i][t] - w->was[i][t]) * part;
    }
    for (i = 0; i < DIRS; i++) {                      /* under the band, or where nothing was: the nearest */
        float near = -2;
        int best = i;
        if (w->has[i])
            continue;
        for (k = 0; k < DIRS; k++)
            if (w->has[k] && dot(w->d[i], w->d[k]) > near) {
                near = dot(w->d[i], w->d[k]);
                best = k;
            }
        memcpy(w->now[i], w->now[best], sizeof w->now[i]);
    }
    s->list = list;
    for (r = 0; r < SKY_ROWS; r++)
        for (c = 0; c <= SKY_COLS; c++) {
            Vtx_t *v = &s->v[r][c].v;
            i = r * SKY_COLS + c % SKY_COLS;
            for (t = 0; t < 3; t++) {
                v->ob[t] = (int16_t)lrintf(w->d[i][t] * RADIUS);
                v->cn[t] = (uint8_t)lrintf(fminf(255, fmaxf(0, w->now[i][t])));
            }
            v->cn[3] = 255;
        }
    free(band);
    free(w);
}

const Sky *sbk_sky(const Gfx *list)
{
    static Sky *sky[SKIES];
    int i;
    for (i = 0; i < SKIES && sky[i]; i++)
        if (sky[i]->list == list)
            return sky[i];
    if (i == SKIES)
        return NULL;
    sky[i] = (Sky *)calloc(1, sizeof **sky);
    if (sky[i])
        make(sky[i], list);
    return sky[i];
}
