/* gbi.h: how the game draws: a list of native drawing commands it builds each tick, run by
 * the drawer (platform/gfx/drawer.c).
 *
 * A command (Gfx) is a typed record in the host's byte order with native pointers: an
 * operation and what it needs, nothing packed into words. The macros keep the names and
 * arguments of the game's code; what they build is a native record. The models' lists and
 * the lists in the game's own data are the same records, made once by the build (convert/).
 *
 * A picture is bound to a slot: a native image (sbk_image.h), how it wraps and the window of
 * it that is read. Nothing is loaded or copied. There are no segments: a list, a vertex and
 * a picture is a pointer. Only two things a list leaves to whoever draws it: the paint of a
 * snowboard (gxModelFiles) and the vertices of the bursting boxes (gxVertices).
 *
 * Places on the screen are the game's dots, 320 by 240 with the middle at 160, 120. The
 * window reaches further: places below 0 and beyond 320 and 240 are as good as any. */
#ifndef SBK2_GBI_H
#define SBK2_GBI_H
#include <stddef.h>
#include <stdint.h>
#include "sbk_image.h"

/* ---- the commands ---------------------------------------------------------------- */
enum {
    GX_NOP,             /* nothing */
    GX_MTX,             /* x: G_MTX_* flags; p: Mtx */
    GX_VIEWPORT,        /* p: Vp */
    GX_LOOKAT,          /* x: 0 x, 1 y; p: 16 bytes, the direction (s8 [3]) at 8 */
    GX_LIGHT,           /* x: light 1..8; p: 16 bytes, the colour (u8 [3]) at 0, the direction at 8 */
    GX_VTX,             /* x: count; y: first slot; p: Vtx[count], or NULL: those gxVertices named, from
                           number a on */
    GX_TRI1,            /* x, y, z: vertex slots */
    GX_TRI2,            /* x, y, z, then a: (u << 16 | v << 8 | w), two triangles */
    GX_CALL,            /* p: a native list (Gfx) */
    GX_JUMP,            /* p: a native list, not returned from */
    GX_CULL,            /* x, y: the first and last of some vertex slots: the list ends here when they
                           all lie off the same side of the view */
    GX_NEARER,          /* p: a native list, gone on in and not returned from when the vertex in slot x is not
                           farther than a (the console's depth on the screen, 0 to 1023 in 16.16): a
                           model's finer shape. What is drawn finer than on the console counts as nearer */
    GX_END,
    GX_GEOM_SET,        /* a: bits */
    GX_GEOM_CLEAR,      /* a: bits */
    GX_OTHERMODE_H,     /* x: shift; y: length; a: the field's value (in place) */
    GX_OTHERMODE_L,
    GX_SETOTHERMODE,    /* a: the high word (24 bits); b: the low */
    GX_TEXTURE,         /* x: on; y: tile; z: level; a: s scale << 16 | t scale */
    GX_NUMLIGHTS,       /* x: how many lights have a direction; the next is the light from everywhere */
    GX_FOGFACTOR,       /* a: multiplier << 16 | offset */
    GX_LIGHTCOL,        /* x: light 1..8; a: RGBA */
    GX_POPMTX,          /* a: how many */
    GX_TEXRECT,         /* x: tile; a: x0 | y0 << 16; b: x1 | y1 << 16 (signed quarter dots); then two
                           GX_HALF */
    GX_HALF1,           /* a: its first texel, s << 16 | t (32 to a texel) */
    GX_HALF2,           /* a: its steps, dsdx << 16 | dtdy (1024 to a texel) */
    GX_SCISSOR,         /* a: x0 | y0 << 16; b: x1 | y1 << 16 (signed quarter dots) */
    GX_FILLRECT,        /* the same, for a rectangle of the combiner's colour */
    GX_FILLCOLOR,       /* a: colour (two RGBA5551 pixels), of the rectangles in the fill cycle */
    GX_FOGCOLOR,        /* a: RGBA */
    GX_BLENDCOLOR,      /* a: RGBA */
    GX_PRIMCOLOR,       /* x: min level; y: LOD fraction; a: RGBA */
    GX_ENVCOLOR,        /* a: RGBA */
    GX_COMBINE,         /* a: the mux's high 24 bits; b: its low word */
    GX_PRIMDEPTH,       /* a: z << 16 | dz */
    GX_BIND,            /* a picture bound to a slot, the first record (gxBindTexture): x: slot 0..7;
                           a: the first texel's column | row << 16 in the image; p: the SbkImage; or NULL
                           with b GX_OF_PAINT: the first picture of the paint */
    GX_BIND_WRAP,       /* its second: x: slot; y: s wrap; z: t wrap (G_TX_*); a: s mask | t mask << 8 |
                           s shift << 16 | t shift << 24 (a mask is log2 of the period, 0 none; a shift
                           is the 4-bit scale); b: a 4-bit image's palette number (when its palette is
                           the banks') */
    GX_WINDOW,          /* its third (or alone, to move the window): x: slot; a: s0 | t0 << 16 (the window's
                           origin, signed quarter texels); b: width | height << 16 (texels) */
    GX_PALETTE,         /* x: the first entry; y: entries - 1; p: the SbkPalette whose first entries are
                           them: palette banks for the images that have no palette of their own; or
                           NULL with b GX_OF_PAINT: the first palette of the paint */
    GX_PAINT,           /* p: the PicturesFile (files.h) of the snowboard's paint; NULL leaves the one before */
    GX_VTXBASE,         /* p: the Vtx that lists without their own vertices count from */
    GX_OF,              /* whose the next is. x: 0 a matrix's, 1 the rectangles' and the rest's up to the next
                           GX_OF; a: the part; p: the owner, NULL for nobody's */
    GX_VIEW,            /* a view begins: p: whose it is */
    GX_SCROLL,          /* the rectangles that follow are the tiles of a map: a: its place, x | y << 16;
                           b: after what it starts over, the same (dots) */
    GX_FAR,             /* x: 1: what lies beyond the far plane is cut off; 0: it is seen */
    GX_FARFADE,         /* triangles farther than a (along the view, in units) grow see-through and are gone
                           at b; 0, 0: none does */
    GX_DEPTHONLY,       /* x: 1: triangles write their depth, whatever the mode says, and no colour */
    GX_REST,            /* a rectangle of the combiner's colour, a, b as GX_FILLRECT, where the depth is
                           still as it was cleared */
    GX_CLEAR_DEPTH,     /* a: x0 | y0 << 16; b: x1 | y1 << 16 (signed quarter dots): the depth to the farthest */
    GX_CLEAR_COLOUR,    /* the same; x, y, z: the colour */
    GX_SHADES,          /* p: x columns by y rows of Vtx, whose places are dots: the colours and alphas run over
                           from each to the next (gxShades) */
    GX_SHAPE,           /* a, b: from here on the list is of a window that showed so many dots across and
                           down, floats; 0, 0: of this one again (gxShape) */
    GX_BLUR,            /* what is drawn so far is blurred, and its depth the farthest (gxBlur) */
    GX_ZOOM,            /* the rectangles from here on are drawn larger (gxZoom): x: 0 no more of it; y | z << 8: how
                           large, 256 as they are; a: x | y << 16, a place on the screen; b: where that goes */
    GX_ZOOM_ROWS,       /* and by which row they are in: x: how many rows; a: the first one's top | how far it is
                           to the next << 16; b: how much farther each is than the one before, x | y << 16 */
    GX_OPS
};

typedef struct Gfx {
    uint8_t  op;        /* GX_* */
    uint8_t  x, y, z;
    uint32_t a, b;
    const void *p;      /* a native pointer, when there is one */
} Gfx;

/* a matrix, row by row, in 16.16: m[3] is the place. The drawer makes floats of it */
#define MTX_ONE 0x10000
typedef struct Mtx { int32_t m[4][4]; } Mtx;

/* a vertex: its place in model units; its texture coordinates, 32 to a texel; its
 * colour, or its normal when the geometry is lit, and its alpha */
typedef struct {
    int16_t  ob[3];
    uint16_t flag;
    int16_t  tc[2];
    uint8_t  cn[4];
} Vtx_t;
typedef struct {
    int16_t  ob[3];
    uint16_t flag;
    int16_t  tc[2];
    int8_t   n[3];
    uint8_t  a;
} Vtx_tn;
typedef union {
    Vtx_t v;
    Vtx_tn n;
    int32_t align_;
} Vtx;

typedef struct {                /* the viewport: scale and translation, in quarter dots */
    int16_t vscale[4];
    int16_t vtrans[4];
} Vp_t;
typedef union {
    Vp_t vp;
    long long force_structure_alignment;
} Vp;

/* what a binding or a palette without a pointer takes (b) */
#define GX_OF_PAINT 1

/* ---- how a command is written ------------------------------------------------------ */
#define GX_CMD(pkt, o, xx, yy, zz, aa, bb, pp)                          \
{                                                                       \
    Gfx *gx_cmd_ = (pkt);                                               \
    gx_cmd_->op = (o);                                                  \
    gx_cmd_->x = (uint8_t)(xx);                                         \
    gx_cmd_->y = (uint8_t)(yy);                                         \
    gx_cmd_->z = (uint8_t)(zz);                                         \
    gx_cmd_->a = (uint32_t)(aa);                                        \
    gx_cmd_->b = (uint32_t)(bb);                                        \
    gx_cmd_->p = (pp);                                                  \
}
#define GX_PTR(x)           ((const void *)(x))
/* the same, checked to be what the command wants */
#define GX_LIST(x)          (1 ? (x) : (const Gfx *)0)
#define GX_MATRIX(x)        (1 ? (x) : (const Mtx *)0)
#define GX_VERTICES(x)      (1 ? (x) : (const Vtx *)0)
#define GX_IMAGE(x)         (1 ? (x) : (const SbkImage *)0)
#define GX_PALETTE_OF(x)    (1 ? (x) : (const SbkPalette *)0)
#define _SHIFTL(v, s, w) \
    ((unsigned int)(((unsigned int)(v) & ((0x01 << (w)) - 1)) << (s)))
/* two signed numbers of 16 bits; four colours of 8 */
#define GX_PAIR(x, y)       (((uint32_t)(int32_t)(x) & 0xFFFF) | ((uint32_t)(int32_t)(y) & 0xFFFF) << 16)
#define GX_RGBA(r, g, b, a) (_SHIFTL(r, 24, 8) | _SHIFTL(g, 16, 8) | _SHIFTL(b, 8, 8) | _SHIFTL(a, 0, 8))

/* ---- constants, with the values the game's data has ----------------------------------- */
#define G_SETOTHERMODE_L    0xE2
#define G_SETOTHERMODE_H    0xE3

#define G_MTX_NOPUSH        0x00
#define G_MTX_PUSH          0x01
#define G_MTX_MUL           0x00
#define G_MTX_LOAD          0x02
#define G_MTX_MODELVIEW     0x00
#define G_MTX_PROJECTION    0x04

#define G_ZBUFFER           0x00000001
#define G_SHADE             0x00000004
#define G_CULL_FRONT        0x00000200
#define G_CULL_BACK         0x00000400
#define G_CULL_BOTH         0x00000600
#define G_FOG               0x00010000
#define G_LIGHTING          0x00020000
#define G_TEXTURE_GEN       0x00040000
#define G_TEXTURE_GEN_LINEAR 0x00080000
#define G_SHADING_SMOOTH    0x00200000
#define G_CLIPPING          0x00800000

#define G_IM_FMT_RGBA       0
#define G_IM_FMT_CI         2
#define G_IM_FMT_IA         3
#define G_IM_FMT_I          4
#define G_IM_SIZ_4b         0
#define G_IM_SIZ_8b         1
#define G_IM_SIZ_16b        2
#define G_IM_SIZ_32b        3

#define G_TX_WRAP           0
#define G_TX_NOMIRROR       0
#define G_TX_MIRROR         1
#define G_TX_CLAMP          2
#define G_TX_NOMASK         0
#define G_TX_NOLOD          0
#define G_TX_RENDERTILE     0

#define G_MDSFT_ALPHACOMPARE 0
#define G_MDSFT_ZSRCSEL     2
#define G_MDSFT_RENDERMODE  3
#define G_MDSFT_ALPHADITHER 4
#define G_MDSFT_RGBDITHER   6
#define G_MDSFT_TEXTFILT    12
#define G_MDSFT_TEXTLUT     14
#define G_MDSFT_TEXTLOD     16
#define G_MDSFT_TEXTDETAIL  17
#define G_MDSFT_TEXTPERSP   19
#define G_MDSFT_CYCLETYPE   20

#define G_CYC_1CYCLE        (0 << G_MDSFT_CYCLETYPE)
#define G_CYC_2CYCLE        (1 << G_MDSFT_CYCLETYPE)
#define G_CYC_FILL          (3 << G_MDSFT_CYCLETYPE)
#define G_TP_NONE           (0 << G_MDSFT_TEXTPERSP)
#define G_TP_PERSP          (1 << G_MDSFT_TEXTPERSP)
#define G_TT_NONE           (0 << G_MDSFT_TEXTLUT)
#define G_TT_RGBA16         (2 << G_MDSFT_TEXTLUT)
#define G_TF_POINT          (0 << G_MDSFT_TEXTFILT)
#define G_TF_BILERP         (2 << G_MDSFT_TEXTFILT)
#define G_TF_AVERAGE        (3 << G_MDSFT_TEXTFILT)
#define G_CD_DISABLE        (3 << G_MDSFT_RGBDITHER)
#define G_AC_NONE           (0 << G_MDSFT_ALPHACOMPARE)
#define G_AC_THRESHOLD      (1 << G_MDSFT_ALPHACOMPARE)
#define G_ZS_PIXEL          (0 << G_MDSFT_ZSRCSEL)
#define G_ZS_PRIM           (1 << G_MDSFT_ZSRCSEL)

/* render modes, as libultra composes them */
#define G_RM_PASS           0x0C080000
#define G_RM_OPA_SURF       0x0C084000
#define G_RM_OPA_SURF2      0x03024000
#define G_RM_XLU_SURF       0x00404240
#define G_RM_XLU_SURF2      0x00104240
#define G_RM_CLD_SURF       0x00404340
#define G_RM_CLD_SURF2      0x00104340

/* how sprites are drawn (gSPObjRenderMode) */
#define G_OBJRM_NOTXCLAMP   0x01
#define G_OBJRM_XLU         0x02
#define G_OBJRM_ANTIALIAS   0x04
#define G_OBJRM_BILERP      0x08
#define G_OBJRM_SHRINKSIZE_1 0x10
#define G_OBJRM_SHRINKSIZE_2 0x20
#define G_OBJRM_WIDEN       0x40

#define GPACK_RGBA5551(r, g, b, a) ((((r) << 8) & 0xF800) | (((g) << 3) & 0x7C0) | (((b) >> 2) & 0x3E) | ((a) & 0x1))

/* ---- the commands, by the names the game's code uses ------------------------------------ */
/* the pixel processor's waits: the drawer has nothing to wait for */
#define gDPNoOp(pkt)                GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL)
#define gDPPipeSync(pkt)            gDPNoOp(pkt)
#define gDPTileSync(pkt)            gDPNoOp(pkt)
#define gDPLoadSync(pkt)            gDPNoOp(pkt)
#define gDPFullSync(pkt)            gDPNoOp(pkt)
#define gSPPerspNormalize(pkt, s)   gDPNoOp(pkt)
/* sprites are plain rectangles here; how they are filtered is said by the texture filter */
#define gSPObjRenderMode(pkt, mode) gDPNoOp(pkt)

/* lists */
#define gSPDisplayList(pkt, dl)     GX_CMD(pkt, GX_CALL, 0, 0, 0, 0, 0, GX_LIST(dl))
#define gSPBranchList(pkt, dl)      GX_CMD(pkt, GX_JUMP, 0, 0, 0, 0, 0, GX_LIST(dl))
#define gSPEndDisplayList(pkt)      GX_CMD(pkt, GX_END, 0, 0, 0, 0, 0, NULL)
#define gSPCullDisplayList(pkt, v0, vn) GX_CMD(pkt, GX_CULL, v0, vn, 0, 0, 0, NULL)

/* the transform */
#define gSPMatrix(pkt, m, flags)    GX_CMD(pkt, GX_MTX, flags, 0, 0, 0, 0, GX_MATRIX(m))
#define gSPPopMatrixN(pkt, which, n) GX_CMD(pkt, GX_POPMTX, 0, 0, 0, n, 0, NULL)
#define gSPPopMatrix(pkt, which)    gSPPopMatrixN(pkt, which, 1)
#define gSPViewport(pkt, v)         GX_CMD(pkt, GX_VIEWPORT, 0, 0, 0, 0, 0, (1 ? (v) : (const Vp *)0))

/* geometry. At most 64 vertices are held at a time */
#define gSPVertex(pkt, v, n, v0)    GX_CMD(pkt, GX_VTX, n, v0, 0, 0, 0, GX_VERTICES(v))
#define gSP1Triangle(pkt, v0, v1, v2, flag) GX_CMD(pkt, GX_TRI1, v0, v1, v2, 0, 0, NULL)
#define gSP2Triangles(pkt, a0, b0, c0, a1, b1, c1)                      \
    GX_CMD(pkt, GX_TRI2, a0, b0, c0, _SHIFTL(a1, 16, 8) | _SHIFTL(b1, 8, 8) | _SHIFTL(c1, 0, 8), 0, NULL)
/* the vertices, of a file, that a list of the program's draws without naming them (the bursting
 * boxes') */
#define gxVertices(pkt, v)          GX_CMD(pkt, GX_VTXBASE, 0, 0, 0, 0, 0, GX_VERTICES(v))
#define gSPQuad(pkt, a, b, c, d)    gSP2Triangles(pkt, a, b, c, a, c, d)
#define gSPSetGeometryMode(pkt, word)   GX_CMD(pkt, GX_GEOM_SET, 0, 0, 0, word, 0, NULL)
#define gSPClearGeometryMode(pkt, word) GX_CMD(pkt, GX_GEOM_CLEAR, 0, 0, 0, word, 0, NULL)
/* only these bits; two records */
#define gSPLoadGeometryMode(pkt, word)                                  \
{                                                                       \
    gSPClearGeometryMode(pkt, 0xFFFFFFFF);                              \
    gSPSetGeometryMode(pkt, word);                                      \
}

/* lights: l points to a Light (draw.h); the one after the last of gSPNumLights is the light
 * from everywhere */
#define NUMLIGHTS(n)                (n)
#define gSPNumLights(pkt, n)        GX_CMD(pkt, GX_NUMLIGHTS, n, 0, 0, 0, 0, NULL)
#define gSPLight(pkt, l, n)         GX_CMD(pkt, GX_LIGHT, n, 0, 0, 0, 0, GX_PTR(l))
#define gSPLightColor(pkt, n, col)  GX_CMD(pkt, GX_LIGHTCOL, n, 0, 0, col, 0, NULL)
#define gSPLookAtX(pkt, l)          GX_CMD(pkt, GX_LOOKAT, 0, 0, 0, 0, 0, GX_PTR(l))
#define gSPLookAtY(pkt, l)          GX_CMD(pkt, GX_LOOKAT, 1, 0, 0, 0, 0, GX_PTR(l))

/* fog. It counts from the depth the console's lens gives, whatever GX_FAR says */
#define gSPFogFactor(pkt, fm, fo)   GX_CMD(pkt, GX_FOGFACTOR, 0, 0, 0, _SHIFTL(fm, 16, 16) | _SHIFTL(fo, 0, 16), 0, NULL)
#define gSPFogPosition(pkt, min, max) \
    gSPFogFactor(pkt, (500 * 0x100) / ((max) - (min)), (500 - (min)) * 0x100 / ((max) - (min)))
#define gDPSetFogColor(pkt, r, g, b, a) GX_CMD(pkt, GX_FOGCOLOR, 0, 0, 0, GX_RGBA(r, g, b, a), 0, NULL)

/* the pixels' modes and colours */
#define gSPSetOtherMode(pkt, cmd, sft, len, data) \
    GX_CMD(pkt, (cmd) == G_SETOTHERMODE_H ? GX_OTHERMODE_H : GX_OTHERMODE_L, sft, len, 0, data, 0, NULL)
#define gDPSetCycleType(pkt, type)      gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_CYCLETYPE, 2, type)
#define gDPSetTexturePersp(pkt, type)   gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTPERSP, 1, type)
#define gDPSetTextureDetail(pkt, type)  gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTDETAIL, 2, type)
#define gDPSetTextureLOD(pkt, type)     gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTLOD, 1, type)
#define gDPSetTextureLUT(pkt, type)     gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTLUT, 2, type)
#define gDPSetTextureFilter(pkt, type)  gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTFILT, 2, type)
#define gDPSetColorDither(pkt, mode)    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_RGBDITHER, 2, mode)
#define gDPSetAlphaDither(pkt, mode)    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_ALPHADITHER, 2, mode)
#define gDPSetAlphaCompare(pkt, type)   gSPSetOtherMode(pkt, G_SETOTHERMODE_L, G_MDSFT_ALPHACOMPARE, 2, type)
#define gDPSetDepthSource(pkt, src)     gSPSetOtherMode(pkt, G_SETOTHERMODE_L, G_MDSFT_ZSRCSEL, 1, src)
#define gDPSetRenderMode(pkt, c0, c1)   gSPSetOtherMode(pkt, G_SETOTHERMODE_L, G_MDSFT_RENDERMODE, 29, (c0) | (c1))
#define gDPSetCombine(pkt, muxs0, muxs1) GX_CMD(pkt, GX_COMBINE, 0, 0, 0, (muxs0) & 0xFFFFFF, muxs1, NULL)
#define gDPSetPrimDepth(pkt, z, dz)     GX_CMD(pkt, GX_PRIMDEPTH, 0, 0, 0, _SHIFTL(z, 16, 16) | _SHIFTL(dz, 0, 16), 0, NULL)
#define gDPSetPrimColor(pkt, m, l, r, g, b, a) GX_CMD(pkt, GX_PRIMCOLOR, m, l, 0, GX_RGBA(r, g, b, a), 0, NULL)
#define gDPSetEnvColor(pkt, r, g, b, a) GX_CMD(pkt, GX_ENVCOLOR, 0, 0, 0, GX_RGBA(r, g, b, a), 0, NULL)
#define gDPSetBlendColor(pkt, r, g, b, a) GX_CMD(pkt, GX_BLENDCOLOR, 0, 0, 0, GX_RGBA(r, g, b, a), 0, NULL)
#define gSPTexture(pkt, s, t, level, tile, on)                          \
    GX_CMD(pkt, GX_TEXTURE, on, (tile) & 7, (level) & 7, _SHIFTL(s, 16, 16) | _SHIFTL(t, 0, 16), 0, NULL)

/* ---- pictures -------------------------------------------------------------------------- */
/* A picture bound to a slot: its first texel is at column ox, row oy of the image; a
 * colour-indexed one's palette is its own, or the banks' by palette number palno; how each
 * axis wraps (G_TX_*) and its mask and shift; and the window of texels it is read through:
 * origin (s0, t0) in quarter texels, size (w, h) in texels. Three records, in order. */
#define gxBindTexture(pkt, slot, image, ox, oy, palno, cms, cmt, masks, maskt, shifts, shiftt, s0, t0, w, h) \
{                                                                       \
    GX_CMD(pkt, GX_BIND, slot, 0, 0, GX_PAIR(ox, oy), 0, GX_IMAGE(image)); \
    GX_CMD(pkt, GX_BIND_WRAP, slot, cms, cmt,                           \
           _SHIFTL(masks, 0, 8) | _SHIFTL(maskt, 8, 8) | _SHIFTL(shifts, 16, 8) | _SHIFTL(shiftt, 24, 8), \
           palno, NULL);                                                \
    gxTextureWindow(pkt, slot, s0, t0, w, h);                           \
}
/* the window alone: the slot's picture read through another part of itself */
#define gxTextureWindow(pkt, slot, s0, t0, w, h) \
    GX_CMD(pkt, GX_WINDOW, slot, 0, 0, GX_PAIR(s0, t0), GX_PAIR(w, h), NULL)
/* `count' entries of a native palette, from `first' (its entry 0 is entry `first') */
#define gxPalette(pkt, first, count, palette) \
    GX_CMD(pkt, GX_PALETTE, first, (count) - 1, 0, 0, 0, GX_PALETTE_OF(palette))
/* a palette of 16 colours to the pal-th place, and one of 256 */
#define gDPLoadTLUT_pal16(pkt, pal, palette) gxPalette(pkt, (pal) * 16, 16, palette)
#define gDPLoadTLUT_pal256(pkt, palette)     gxPalette(pkt, 0, 256, palette)
/* a whole picture (fmt is the cartridge's, and not looked at) */
#define gDPLoadTextureBlock_4b(pkt, image, fmt, width, height, pal, cms, cmt, masks, maskt, shifts, shiftt) \
    gxBindTexture(pkt, G_TX_RENDERTILE, image, 0, 0, pal, cms, cmt, masks, maskt, shifts, shiftt, 0, 0, width, height)
#define gDPLoadTextureBlock_8b gDPLoadTextureBlock_4b
/* the part of a picture from (uls, ult) to (lrs, lrt), both in it; its texture
 * coordinates go on counting from the whole picture's corner */
#define gDPLoadTextureTile_4b(pkt, image, fmt, width, height, uls, ult, lrs, lrt, pal, cms, cmt, masks, maskt, shifts, shiftt) \
    gxBindTexture(pkt, G_TX_RENDERTILE, image, uls, ult, pal, cms, cmt, masks, maskt, shifts, shiftt, \
                  (uls) << 2, (ult) << 2, (lrs) - (uls) + 1, (lrt) - (ult) + 1)
#define gDPLoadTextureTile_8b gDPLoadTextureTile_4b
/* the window alone, corners in quarter texels, both in it */
#define gDPSetTileSize(pkt, tile, uls, ult, lrs, lrt) \
    gxTextureWindow(pkt, tile, uls, ult, (((lrs) - (uls)) >> 2) + 1, (((lrt) - (ult)) >> 2) + 1)

/* The files the models that follow are of. Their lists point at their vertices and pictures
 * themselves; only the paint of a snowboard is one of several, and named here. NULL leaves the
 * one before. One record */
#define gxModelFiles(pkt, shapes, pictures, paint) GX_CMD(pkt, GX_PAINT, 0, 0, 0, 0, 0, GX_PTR(paint))

/* ---- rectangles --------------------------------------------------------------------------- */
/* textured: corners in quarter dots (the lower right not in it), the first texel (32 to a
 * texel) and the steps a dot (1024 to a texel). Three records */
#define gSPTextureRectangle(pkt, xl, yl, xh, yh, tile, s, t, dsdx, dtdy) \
{                                                                       \
    GX_CMD(pkt, GX_TEXRECT, (tile) & 7, 0, 0, GX_PAIR(xl, yl), GX_PAIR(xh, yh), NULL); \
    GX_CMD(pkt, GX_HALF1, 0, 0, 0, _SHIFTL(s, 16, 16) | _SHIFTL(t, 0, 16), 0, NULL); \
    GX_CMD(pkt, GX_HALF2, 0, 0, 0, _SHIFTL(dsdx, 16, 16) | _SHIFTL(dtdy, 0, 16), 0, NULL); \
}
/* the combiner's colour, corners in dots (the lower right not in it); in the fill cycle the fill
 * colour, the lower right in it */
#define gDPFillRectangle(pkt, ulx, uly, lrx, lry) \
    GX_CMD(pkt, GX_FILLRECT, 0, 0, 0, GX_PAIR((ulx) * 4, (uly) * 4), GX_PAIR((lrx) * 4, (lry) * 4), NULL)
#define gDPSetFillColor(pkt, d)     GX_CMD(pkt, GX_FILLCOLOR, 0, 0, 0, d, 0, NULL)
/* what is outside is not drawn, corners in dots */
#define G_SC_NON_INTERLACE  0
#define gDPSetScissor(pkt, mode, ulx, uly, lrx, lry) \
    GX_CMD(pkt, GX_SCISSOR, 0, 0, 0, GX_PAIR((ulx) * 4, (uly) * 4), GX_PAIR((lrx) * 4, (lry) * 4), NULL)
/* a part of the screen cleared, corners in dots: its depth; its colour */
#define gxClearDepth(pkt, x0, y0, x1, y1) \
    GX_CMD(pkt, GX_CLEAR_DEPTH, 0, 0, 0, GX_PAIR((x0) * 4, (y0) * 4), GX_PAIR((x1) * 4, (y1) * 4), NULL)
#define gxClearColour(pkt, x0, y0, x1, y1, r, g, b) \
    GX_CMD(pkt, GX_CLEAR_COLOUR, r, g, b, GX_PAIR((x0) * 4, (y0) * 4), GX_PAIR((x1) * 4, (y1) * 4), NULL)

/* a net of coloured points, row after row, places in dots: between them the colours and the alphas
 * run over into each other. It lies over what is there */
#define gxShades(pkt, points, columns, rows) \
    GX_CMD(pkt, GX_SHADES, columns, rows, 0, 0, 0, GX_PTR(points))

/* A shape cut out of a colour (the iris): clear the depth, say gxDepthOnly(pkt, 1), draw the shape
 * as any model, say gxDepthOnly(pkt, 0), set the combiner and its colour, then gxFillRest: it fills
 * the rectangle (dots) but for the shape. */
#define gxDepthOnly(pkt, on)        GX_CMD(pkt, GX_DEPTHONLY, on, 0, 0, 0, 0, NULL)
#define gxFillRest(pkt, x0, y0, x1, y1) \
    GX_CMD(pkt, GX_REST, 0, 0, 0, GX_PAIR((x0) * 4, (y0) * 4), GX_PAIR((x1) * 4, (y1) * 4), NULL)

/* What follows was made for a window of another shape, across by down dots of it (as floats' bits),
 * about the same middle: it is drawn as large as it takes to fill this one, and what then lies
 * outside is cut off. 0, 0: what follows is this window's own again */
#define gxShape(pkt, across, down)  GX_CMD(pkt, GX_SHAPE, 0, 0, 0, across, down, NULL)
#define gxZoom(pkt, on, k, x, y, to_x, to_y) \
    GX_CMD(pkt, GX_ZOOM, on, (k) & 0xFF, (k) >> 8, _SHIFTL(x, 0, 16) | _SHIFTL(y, 16, 16), \
           _SHIFTL(to_x, 0, 16) | _SHIFTL(to_y, 16, 16), NULL)
#define gxZoomRows(pkt, rows, top, pitch, by_x, by_y) \
    GX_CMD(pkt, GX_ZOOM_ROWS, rows, 0, 0, _SHIFTL(top, 0, 16) | _SHIFTL(pitch, 16, 16), \
           _SHIFTL(by_x, 0, 16) | _SHIFTL(by_y, 16, 16), NULL)
#define gxBlur(pkt)                 GX_CMD(pkt, GX_BLUR, 0, 0, 0, 0, 0, NULL)

/* 0: what lies beyond the far plane of the lens is seen all the same; 1: it is cut off, as at
 * the start of every list */
#define gxFarLimit(pkt, on)         GX_CMD(pkt, GX_FAR, on, 0, 0, 0, 0, NULL)
/* what lies farther along the view than `from' units grows see-through and is gone at `to'; 0, 0:
 * nothing does, as at the start of every list. For triangles */
#define gxFarFade(pkt, from, to)    GX_CMD(pkt, GX_FARFADE, 0, 0, 0, from, to, NULL)

/* ---- whose it is: what is blended between two ticks ------------------------------------------ */
/* The display shows more pictures than there are ticks. Between two ticks it draws the newer
 * one's list, with what is the same thing in both moved back towards where it was. The same
 * owner (any pointer that stays the same: the task's record, the rider, the view) and part (a
 * number that tells the owner's things apart) is the same thing.
 *
 * a matrix of an owner's; two records */
#define gSPMatrixOf(pkt, m, flags, owner, part)                         \
{                                                                       \
    GX_CMD(pkt, GX_OF, 0, 0, 0, part, 0, GX_PTR(owner));                \
    gSPMatrix(pkt, m, flags);                                           \
}
/* The rectangles, texture windows and primitive and environment colours that follow, up to the
 * next gxSpriteOf or gSPMatrixOf, are the owner's; the first goes with the first in the tick
 * before, and so on. Owner NULL: nobody's, they are not blended. One record */
#define gxSpriteOf(pkt, owner, part) GX_CMD(pkt, GX_OF, 1, 0, 0, part, 0, GX_PTR(owner))
/* The same for a map made of tiles: they move together, from where the map stood (x, y, in dots) to
 * where it stands, the short way round if it starts over after width or height (0: it does
 * not). It is drawn one tile further than the window at each side that it can come in from. Two records */
#define gxTilesOf(pkt, owner, part, x, y, width, height)                \
{                                                                       \
    gxSpriteOf(pkt, owner, part);                                       \
    GX_CMD(pkt, GX_SCROLL, 0, 0, 0, GX_PAIR(x, y), GX_PAIR(width, height), NULL); \
}
/* A view begins: what follows is drawn in it. The same owner in two views is two things */
#define gxViewOf(pkt, view)         GX_CMD(pkt, GX_VIEW, 0, 0, 0, 0, 0, GX_PTR(view))
/* The owner jumped, or was made anew in memory another had: nothing of it is blended from the
 * tick before to this one. Called any time in the tick, from the game's thread */
void DrawCut(const void *owner);
/* the same for every owner in a piece of memory */
void DrawCutRange(const void *start, size_t size);

/* ---- the window's shape (platform/gfx/screen.c) ------------------------------------------------ */
/* The 320 by 240 stand in the middle of the window, as large as they fit. These are the window's
 * edges in the same dots (0, 0, 320, 240 when it is 4 by 3), or those of the running view. They
 * do not change during a tick */
float ScreenLeft(void);
float ScreenTop(void);
float ScreenRight(void);
float ScreenBottom(void);
/* From here on the four above tell the edges of this view: left, top, right, bottom in dots; NULL:
 * the window's again (as at the start of every tick) */
void ScreenRunning(const float edges[4]);
/* A view's share of the window. own: the part of the 320 by 240 it had: left, top, right, bottom;
 * edges: the same part of the window. A lens that showed the first shows the second when it is
 * opened by wide to the sides and by tall above and below, both 1 or more: the viewport's scale
 * times that, the projection's divided by it (ScreenOpenLens) */
void ScreenShare(const float own[4], float edges[4], float *wide, float *tall);
/* the lens itself, opened: from top to bottom in degrees, and width by height */
void ScreenOpenLens(float *fov, float *aspect, float wide, float tall);

#endif
