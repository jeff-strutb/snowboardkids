/* rdr_d3d_api.h: the two Direct3D renderers behind rdr.h on Windows
 * (rdr_d3d12.c, rdr_d3d11.c), chosen at rdr_init by rdr_d3d.c: Direct3D 12
 * where the machine has it, else 11 (d3d_common.h). Each renderer's functions
 * are gathered in a table; what the two share beyond rdr_batch.h (a draw's
 * state as the shaders read it) is rdr_d3d.c's.
 *
 * Both draw as rdr_vulkan.c does: offscreen, 4 samples to a pixel, with a depth
 * buffer, at the window's resolution; the combiner, the tiles' wrap rules and
 * the alpha compare in the pixel shader (rdr_hlsl.h); the blender's modes as
 * fixed-function blends; the finished frame put into the window pixel on
 * pixel. Consecutive draws under the same state are one draw. */
#ifndef SBK_RDR_D3D_API_H
#define SBK_RDR_D3D_API_H
#include <stddef.h>
#include <stdint.h>
#include "../rdr_batch.h"

/* one draw's state as the shaders read it: rdr_hlsl.h's cbuffer U, the
 * same layout as rdr_vulkan.c's U (std140 and HLSL's packing agree here) */
typedef struct RdrdTile { float org[4]; int32_t size[4], wrap[4], cl[4]; } RdrdTile;
typedef struct RdrdU {
    int32_t cc[4][4];
    float prim[4], env[4], fog[4], blendc[4];
    float plod, scale;                /* scale: target pixels to one of the picture's */
    int32_t cycle, filter, fog_blend, alpha_cmp, ntex, balpha, lodn, seed;
    float fb[2];
    RdrdTile tile[RDR_NTEX];
    float fade[4];                    /* the far distance: from, to */
} RdrdU;
_Static_assert(offsetof(RdrdU, prim) == 64 && offsetof(RdrdU, plod) == 128 && offsetof(RdrdU, fb) == 168 &&
               offsetof(RdrdU, tile) == 176 && offsetof(RdrdU, fade) == 816 && sizeof(RdrdU) == 832, "RdrdU must match rdr_hlsl.h");

/* the blit's constants (rdr_hlsl.h's cbuffer P): the frame's rectangle in the
 * window (rdr_whole) */
typedef struct RdrdBlit { float r[4]; } RdrdBlit;

typedef struct rdr_d3d_api {
    const char *name;
    /* hwnd: the window, or NULL (headless); gpu: the adapter's name, out */
    int  (*init)(void *hwnd, char *gpu, int ngpu);
    int  (*wait)(int *w, int *h);     /* rdr_wait; there is a window */
    void (*frame_begin)(float fb_w, float fb_h, int w, int h);
    int  (*texture)(const uint8_t *rgba, int w, int h);
    void (*texture_free)(int tex);
    /* depth 0: a screen rectangle (rdr_mode) */
    void (*draw)(const RdrState *st, const RdrVtx *v, int n, int depth);
    void (*clear_depth)(void);
    void (*blur)(void);
    void (*frame_end)(void);
    const uint32_t *(*frame_pixels)(int *w, int *h);
} rdr_d3d_api;

extern const rdr_d3d_api rdr_d3d12_api, rdr_d3d11_api;

/* ---- shared by the two (rdr_d3d.c) ---- */
/* the draw's state for the shaders */
void rdrd_uniforms(const RdrState *st, RdrdU *u, float scale, float fb_w, float fb_h, uint32_t seed);

/* the HLSL of both renderers (rdr_hlsl.h) */
extern const char rdrd_hlsl[];

#endif
