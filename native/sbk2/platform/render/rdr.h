/* rdr.h: what is drawn, for a renderer (platform/render/<api>/).
 *
 * platform/gfx/drawer.c runs the game's display lists: the transform, fog, culling
 * and clipping happen there, and what reaches a renderer is what the console's
 * pixel processor was given, described without reference to any graphics API:
 * triangles in clip space with their shade colour and texture coordinates, under
 * the state that was current (the colour combiner's equation, the blender's mode,
 * the depth test, the two texture tiles as decoded images with their wrap rules),
 * and screen rectangles.
 *
 * Coordinates are the picture's in the game's dots, fb_w x fb_h of them: 320 by 240, or
 * more across or down in a window of another shape. The frame is drawn w x h of the
 * output's pixels large, the window's own, and nothing is scaled after that. */
#ifndef SBK_RDR_H
#define SBK_RDR_H
#include <stdint.h>

/* ---- the colour combiner: (A - B) * C + D per cycle, colour and alpha ---- */
enum {                      /* combiner inputs (each slot takes a subset) */
    RDR_CC_COMBINED, RDR_CC_TEXEL0, RDR_CC_TEXEL1, RDR_CC_PRIM, RDR_CC_SHADE, RDR_CC_ENV,
    RDR_CC_ONE, RDR_CC_ZERO, RDR_CC_NOISE, RDR_CC_KEYCENTER, RDR_CC_KEYSCALE,
    RDR_CC_COMBINED_A, RDR_CC_TEXEL0_A, RDR_CC_TEXEL1_A, RDR_CC_PRIM_A, RDR_CC_SHADE_A,
    RDR_CC_ENV_A, RDR_CC_LOD_FRAC, RDR_CC_PRIM_LOD_FRAC, RDR_CC_K4, RDR_CC_K5
};

typedef struct RdrCombine {
    uint8_t rgb[2][4];      /* [cycle][a, b, c, d] */
    uint8_t a[2][4];
} RdrCombine;

/* ---- the blender, reduced to what a GPU blend does ---------------------- */
enum {
    RDR_BLEND_OPAQUE,       /* the pixel replaces the picture's */
    RDR_BLEND_ALPHA,        /* src * a + dst * (1 - a) */
    RDR_BLEND_ADD,          /* src * a + dst */
    RDR_BLEND_MEM           /* the picture is kept (a pass for the depth alone) */
};

/* ---- the texture filter ------------------------------------------------- *
 * texel (i, j)'s middle is at (i, j): that is how the console counted */
enum {
    RDR_POINT,              /* the texel the coordinate falls in */
    RDR_THREE_POINT,        /* the console's: between the three nearest */
    RDR_BILINEAR            /* between four: half way, their mean */
};

typedef struct RdrTile {    /* one texture tile, decoded */
    int tex;                /* the renderer's texture handle (rdr_texture), 0: none */
    int w, h;               /* the decoded image's size */
    float s0, t0;           /* the tile's origin, texels */
    float sscale, tscale;   /* the tile's shift as a scale on the coordinates */
    uint8_t clamp_s, clamp_t, mirror_s, mirror_t;
    int16_t mask_s, mask_t; /* wrap period, texels (0: clamp to the image) */
    int16_t clamp_w, clamp_h; /* a clamped axis clamps to 0..clamp_w-1 (the tile's size) first,
                                 then masks and mirrors, as the console did */
} RdrTile;

typedef struct RdrState {
    int cycle;              /* 1 or 2 */
    RdrCombine cc;
    float prim[4], env[4], fog[4], blend[4];
    float prim_lod_frac;
    RdrTile tile[2];        /* texel 0 and texel 1 */
    /* texture LOD: when lod_levels > 0, a pixel's level is the integer part of
       log2 of its texels per pixel (texture coordinates' largest step), texel 0
       comes from lod[level], texel 1 from lod[level + 1] (both clamped to the
       last), and LOD_FRAC is the fraction (texels per pixel / 2^level - 1) */
    int lod_levels;
    RdrTile lod[8];
    int filter;             /* RDR_POINT, RDR_THREE_POINT, RDR_BILINEAR */
    int blend_mode;         /* RDR_BLEND_* */
    int blend_alpha;        /* the blend's alpha: 0 the combined alpha, 1 the fog colour's,
                               2 the shade's (the blender's A input), 3 one */
    int fog_blend;          /* the blender mixes in the fog colour by shade alpha */
    int alpha_compare;      /* 0 none, 1 against blend alpha, 2 dither, 3 below one half, 4 zero,
                               5 below one eighth, with an edge one pixel wide */
    int z_test, z_write, z_decal;
    int aa;                 /* the mode antialiases its edges */
    int force_bl;           /* it always mixes with the picture (translucent surfaces) */
    int holes;              /* one of its pictures is not solid everywhere */
    int cvg_x_alpha;        /* a texture edge: the pixel's alpha is how much of it is covered */
    float scissor[4];       /* x0, y0, x1, y1, in the picture's pixels */
    float rect_z;           /* a rectangle's depth, -1 near .. 1 far, for z_test and z_write */
    float fade_from, fade_to;   /* the far distance: past the first (a vertex's w) the pixel's
                                   alpha falls, to nothing at the second; both 0: it does not */
} RdrState;

typedef struct RdrVtx {
    float x, y, z, w;       /* x/w, y/w: the picture's pixels, y down; z/w: -1 near .. 1 far */
    float s, t;             /* texture coordinates, texels */
    float r, g, b, a;       /* shade, 0..1 (a: fog when the blender fogs); linear on the screen,
                               not in perspective */
} RdrVtx;

/* ---- what a renderer implements ----------------------------------------- */
int  rdr_init(void);                                   /* 1 on success */
void rdr_window(void);      /* the host's window is open (called on the main thread) */
#ifdef SBK_PHONE
void rdr_window_gone(void); /* the host's window is being taken away: what was made for it is let go before this
                               returns (rdr_window tells of the next one). No picture is being drawn */
#endif
int  rdr_presents(void);    /* 1: frames reach the window by themselves (rdr_frame_end);
                               0: the platform presents rdr_frame_pixels */
/* waits until the window takes another picture (its display's rate is the rate of this) and
 * says how many pixels large it is; 0: it shows none now (minimised), or there is no window */
int  rdr_wait(int *w, int *h);
/* a new picture, black, its depth the farthest: fb_w x fb_h drawn w x h pixels large */
void rdr_frame_begin(float fb_w, float fb_h, int w, int h);
int  rdr_texture(const uint8_t *rgba, int w, int h);   /* an RGBA8 image; a handle */
void rdr_texture_free(int tex);
void rdr_triangles(const RdrState *st, const RdrVtx *v, int n);   /* n vertices, n/3 triangles */
/* a screen rectangle in the picture's pixels, x0,y0 inclusive .. x1,y1 exclusive.
 * fill 0: textured, s,t at the top left and their steps per pixel (rdr_batch.h says what
 * each of a larger output's pixels then shows); 1: rgba, whatever the state's combiner;
 * 2: the combiner's colour, without a texture. With z_test or z_write it lies at rect_z */
void rdr_rect(const RdrState *st, float x0, float y0, float x1, float y1,
              float s, float t, float dsdx, float dtdy, int fill, const float rgba[4]);
void rdr_clear_depth(void);
/* what is drawn so far, blurred: as if it had only RDR_BLUR_ROWS rows (rdr_batch.h). What comes after lies over it,
 * and the depth is the farthest again */
void rdr_blur(void);
void rdr_frame_end(void);                              /* the finished frame, to the window if rdr_wait had one */
/* the last finished frame, 0xAARRGGBB, top row first (for screenshots and
 * hosts that present pixels); NULL if the renderer cannot read it back */
const uint32_t *rdr_frame_pixels(int *w, int *h);
#endif
