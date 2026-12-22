/* rdr_d3d.c: rdr.h on Windows: Direct3D 12 where the machine has it, else
 * Direct3D 11 (rdr_d3d_api.h). D3D_API=11 or 12 in the environment asks for
 * one (d3d_common.h). The choice is made once, at rdr_init. Also what the two
 * renderers share: a draw's state for the shaders. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdio.h>
#include <string.h>
#include "rdr_d3d_api.h"
#include "rdr_hlsl.h"
#include "d3d_common.h"
#include "host.h"

static const rdr_d3d_api *s_api;
static void *s_window;                                /* the host's window (rdr_window) */
static float s_kx = 1, s_ky = 1;                      /* target pixels to one of the picture's */

int rdr_presents(void) { return 1; }

/* the host's window, on the main thread when it opens; the swap chain is made
 * for it when the renderer starts */
void rdr_window(void)
{
    s_window = host_window_handle();
}

int rdr_init(void)
{
    char gpu[128];
    int want = d3dc_api_wanted();
    if (s_api)
        return 1;
    gpu[0] = 0;
    if (want != 11 && rdr_d3d12_api.init(s_window, gpu, sizeof gpu)) {
        s_api = &rdr_d3d12_api;
    } else if (want != 12 && rdr_d3d11_api.init(s_window, gpu, sizeof gpu)) {
        s_api = &rdr_d3d11_api;
    } else {
        fprintf(stderr, "rdr: no Direct3D 12 or 11 device\n");
        if (s_window) {                               /* nothing can be shown: say so, and end */
            host_message_box("Snowboard Kids needs a graphics card and driver with Direct3D 11.", NULL);
            PostMessageA((HWND)s_window, WM_CLOSE, 0, 0);
        }
        return 0;
    }
    fprintf(stderr, "rdr: %s on %s\n", s_api->name, gpu[0] ? gpu : "?");
    return 1;
}

int rdr_wait(int *w, int *h)
{
    *w = *h = 0;
    return s_api && s_window ? s_api->wait(w, h) : 0;
}

void rdr_frame_begin(float fb_w, float fb_h, int w, int h)
{
    s_kx = (float)w / fb_w;
    s_ky = (float)h / fb_h;
    if (s_api)
        s_api->frame_begin(fb_w, fb_h, w, h);
}
int rdr_texture(const uint8_t *rgba, int w, int h) { return s_api && w > 0 && h > 0 ? s_api->texture(rgba, w, h) : 0; }
void rdr_texture_free(int tex) { if (s_api && tex > 0) s_api->texture_free(tex); }
void rdr_triangles(const RdrState *st, const RdrVtx *v, int n) { if (s_api) s_api->draw(st, v, n, 1); }
void rdr_clear_depth(void) { if (s_api) s_api->clear_depth(); }
int rdr_picture(void) { return s_api ? s_api->picture() : 0; }
void rdr_frame_end(void) { if (s_api) s_api->frame_end(); }

const uint32_t *rdr_frame_pixels(int *w, int *h)
{
    if (!s_api) {
        *w = *h = 0;
        return NULL;
    }
    return s_api->frame_pixels(w, h);
}

void rdr_rect(const RdrState *st, float x0, float y0, float x1, float y1, float s, float t, float dsdx,
              float dtdy, int fill, const float rgba[4])
{
    RdrVtx q[RDR_RECT_VTX];
    RdrState f;
    int n;
    if (!s_api)
        return;
    n = rdr_rect_vertices(st, x0, y0, x1, y1, s, t, dsdx, dtdy, fill, rgba, s_kx, s_ky, &f, q);
    s_api->draw(&f, q, n, 0);
}

/* ---- shared by the two renderers ---------------------------------------------------- */
void rdrd_uniforms(const RdrState *st, RdrdU *u, float scale, float fb_w, float fb_h, uint32_t seed)
{
    int c, k;
    memset(u, 0, sizeof *u);
    for (c = 0; c < 2; c++)
        for (k = 0; k < 4; k++) {
            u->cc[c * 2][k] = st->cc.rgb[c][k];
            u->cc[c * 2 + 1][k] = st->cc.a[c][k];
        }
    memcpy(u->prim, st->prim, sizeof u->prim);
    memcpy(u->env, st->env, sizeof u->env);
    memcpy(u->fog, st->fog, sizeof u->fog);
    memcpy(u->blendc, st->blend, sizeof u->blendc);
    u->plod = st->prim_lod_frac;
    u->scale = scale;
    u->cycle = st->cycle;
    u->filter = st->filter;
    u->fog_blend = st->fog_blend;
    u->alpha_cmp = st->alpha_compare;
    u->balpha = st->blend_alpha;
    u->fb[0] = fb_w;
    u->fb[1] = fb_h;
    u->seed = (int32_t)seed;
    u->lodn = st->lod_levels;
    for (k = 0; k < RDR_NTEX; k++) {
        const RdrTile *t = k < 2 ? &st->tile[k] : &st->lod[k - 2];
        if (k >= 2 && k - 2 >= st->lod_levels)
            break;
        if (!t->tex)
            continue;
        if (k < 2)
            u->ntex |= 1 << k;
        u->tile[k].org[0] = t->s0;
        u->tile[k].org[1] = t->t0;
        u->tile[k].org[2] = t->sscale;
        u->tile[k].org[3] = t->tscale;
        u->tile[k].size[0] = t->w;
        u->tile[k].size[1] = t->h;
        u->tile[k].size[2] = t->mask_s;
        u->tile[k].size[3] = t->mask_t;
        u->tile[k].wrap[0] = t->clamp_s;
        u->tile[k].wrap[1] = t->clamp_t;
        u->tile[k].wrap[2] = t->mirror_s;
        u->tile[k].wrap[3] = t->mirror_t;
        u->tile[k].cl[0] = t->clamp_w;
        u->tile[k].cl[1] = t->clamp_h;
    }
}
