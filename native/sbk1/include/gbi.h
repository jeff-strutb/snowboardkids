/* gbi.h: how the game draws: a list of native drawing commands it builds each
 * frame, run by the drawer (platform/gfx/drawer.c).
 *
 * A command (Gfx) is a typed record in the host's byte order holding native
 * pointers: an operation and its operands, nothing packed into words. The macros
 * keep the names and arguments the game's code always used; what they build is a
 * native record. The models' lists and the lists in the game's own data are the
 * same records, made from the cartridge's once, by the build (convert/).
 *
 * A picture is bound to a slot (gxBindTexture): a native image (sbk_image.h), how
 * it wraps and the window of it that is read. Nothing is ever loaded or copied.
 * There are no segments: every list, vertex and picture is a pointer. */
#ifndef SBK_GBI_H
#define SBK_GBI_H
#include <stdint.h>
#include "sbk_image.h"

/* ---- the commands ---------------------------------------------------------- */
enum {
    GX_NOP,             /* nothing (a sync: the drawer has no pipeline to wait on) */
    GX_MTX,             /* x: G_MTX_* flags; p: Mtx */
    GX_VIEWPORT,        /* p: Vp */
    GX_LOOKAT,          /* x: 0 x, 1 y; p: 16 bytes, the direction at +8 */
    GX_LIGHT,           /* x: light 1..8; p: Light (colour, then direction at +8) */
    GX_FORCEMTX,        /* p: Mtx, the combined (model, view, projection) matrix given outright */
    GX_VTX,             /* x: count; y: first slot; p: Vtx[count] */
    GX_TRI1,            /* x, y, z: vertex slots */
    GX_TRI2,            /* x, y, z, then a: (u << 16 | v << 8 | w), two triangles */
    GX_CALL,            /* p: a native list (Gfx); x: 1 when it draws a sky's sphere (gxSkyList) */
    GX_END,
    GX_GEOM_SET,        /* a: bits */
    GX_GEOM_CLEAR,      /* a: bits */
    GX_OTHERMODE_H,     /* x: shift; y: length; a: the field's value (in place) */
    GX_OTHERMODE_L,
    GX_SETOTHERMODE,    /* a: the high word (24 bits); b: the low */
    GX_TEXTURE,         /* x: on; y: tile; z: level; a: s scale << 16 | t scale */
    GX_NUMLIGHTS,       /* x: lights */
    GX_FOGFACTOR,       /* a: multiplier (16 bits) << 16 | offset (16 bits) */
    GX_LIGHTCOL,        /* x: light 1..8; y: 0 or 4 (which copy); a: colour */
    GX_POPMTX,
    GX_TEXRECT,         /* x: tile; a: x0 | y0 << 16; b: x1 | y1 << 16 (10.2); then two GX_HALF */
    GX_HALF1,           /* a: a rectangle's s << 16 | t (texrect) */
    GX_HALF2,           /* a: its dsdx << 16 | dtdy */
    GX_SCISSOR,         /* x: mode; a: x0 | y0 << 16; b: x1 | y1 << 16 (10.2) */
    GX_FILLRECT,        /* a: x0 | y0 << 16; b: x1 | y1 << 16 (10.2, the lower right inclusive) */
    GX_FILLCOLOR,       /* a: colour (two RGBA5551 pixels) */
    GX_FOGCOLOR,        /* a: RGBA */
    GX_BLENDCOLOR,      /* a: RGBA */
    GX_PRIMCOLOR,       /* x: min level; y: LOD fraction; a: RGBA */
    GX_ENVCOLOR,        /* a: RGBA */
    GX_COMBINE,         /* a: the mux's high 24 bits; b: its low word */
    GX_PRIMDEPTH,       /* a: z << 16 | dz */
    GX_BIND,            /* a texture bound to a slot, first record (gxBindTexture): x: slot 0..7;
                           a: the first texel's column | row << 16 in the image; b: bit 1 the image of
                           another slot (p NULL), bits 8-10 that slot; p: the SbkImage (NULL, without
                           bit 1: the slot's image stays) */
    GX_BIND_WRAP,       /* its second: x: slot; y: s wrap; z: t wrap (GX_TX_*); a: s mask | t mask << 8 |
                           s shift << 16 | t shift << 24 (a mask is log2 of the period, 0 none; a shift
                           is the G_TEXTURE-style 4-bit scale); b: a 4-bit image's palette number (when
                           its palette is the banks') */
    GX_WINDOW,          /* its third (or alone, to move the window): x: slot; a: s0 | t0 << 16 (the window's
                           origin, signed quarter texels); b: width | height << 16 (texels) */
    GX_PALETTE,         /* x: the first entry; y: entries - 1; p: the SbkPalette whose first entries
                           are them: palette banks for the images that have no palette of their own
                           (a 4-bit image's palette number picks a bank of 16 entries, an 8-bit
                           image's index an entry) */
    GX_JUMP,            /* p: a native list, not returned from */
    GX_CLEAR_DEPTH,     /* a: x0 | y0 << 16; b: x1 | y1 << 16 (pixels, x1 y1 not in it): the depth to the farthest */
    GX_CLEAR_COLOUR,    /* the same, z unused; p unused; x, y: colour as RGBA5551, high byte then low */
    GX_MODVTX,          /* one loaded vertex changed (gSPModifyVertex): x: its slot; y: what, 0x10 its
                           colour (a: RGBA), 0x14 its texture coordinates (a: s << 16 | t, 32 to a
                           texel, taken as they are: G_TEXTURE's scale is not applied) */
    GX_CULL,            /* x, y: the first and last of some vertex slots: the list ends here when
                           they all lie off the same side of the view (gSPCullDisplayList) */
    /* how the drawer fits the picture to the window and draws between two frames (the
     * console had none of these; they change nothing of what the game drew for it) */
    GX_MARK,            /* what follows, up to the next mark, was made for one thing, which has the same
                           mark in every frame it is in: x: 0 a new thing: a: its kind, p: what it is;
                           1 the thing of the mark before, told apart by p as well; 2 a part of the
                           thing: a: its number, p: what it is */
    GX_SPACE,           /* the part of the screen what follows is drawn on: x: GX_SPACE_*; y: how far a
                           GX_SPACE_OPENING one has opened, 0 to 255; a: left | top << 16;
                           b: right | bottom << 16 (pixels, signed) */
    GX_PLACE,           /* where the rectangles up to the next mark go in a window of another shape:
                           x: GX_PLACE_* */
    GX_SCROLL,          /* the rectangles up to the next mark are tiles of a map that starts over:
                           a: its place, x | y << 16; b: what it starts over at, the same (quarter
                           pixels, as the rectangles') */
    GX_BLUR,            /* all that is drawn so far, out of focus */
    GX_ZOOM,            /* the rectangles from here on are drawn larger (gxZoom): x: 0 no more of it; y | z << 8: how
                           large, 256 as they are; a: x | y << 16, a place on the screen; b: where that goes */
    GX_ZOOM_ROWS,       /* and by which row they are in: x: how many rows; a: the first one's top | how far it is
                           to the next << 16; b: how much farther each is than the one before, x | y << 16 */
    GX_NOPS
};

/* GX_SPACE: the whole screen; a view that has the screen or a share of it; a view that is a
 * window in a menu; one of those on its way to the whole screen; the whole screen's width, but
 * the lines given and no more */
enum { GX_SPACE_SCREEN, GX_SPACE_VIEW, GX_SPACE_INSET, GX_SPACE_OPENING, GX_SPACE_LINES };
/* GX_PLACE: together in the middle (what each mark starts with); each to the side it is at;
 * together to the side they are at; the same, but halfway up; stretched over all of it */
enum { GX_PLACE_MIDDLE, GX_PLACE_EACH, GX_PLACE_SIDE, GX_PLACE_SIDE_MIDDLE, GX_PLACE_OVER };

/* 1: the picture fills a window of any shape; 0: it is the console's, border and all
 * (platform/gfx/gfx.c; it does not change during a run) */
extern int gx_fills;
/* a rectangle's coordinate in quarter pixels: the console's 12 bits, or 16 with a sign when
 * what lies beyond its screen is drawn too */
#define GX_QUARTERS(v)      ((uint32_t)(v) & (gx_fills ? 0xFFFFu : 0xFFFu))

typedef struct Gfx {
    uint8_t  op;        /* GX_* */
    uint8_t  x, y, z;
    uint32_t a, b;
    const void *p;      /* a native pointer, when the operand is one */
} Gfx;

/* a matrix, row by row, in 16.16: m[3] is the place. The drawer makes floats of it */
#define MTX_ONE 0x10000
typedef struct { int32_t m[4][4]; } Mtx;

/* a vertex: its place in model units; its texture coordinates, 32 to a texel; its
 * colour, or its normal when the geometry is lit, and its alpha */
typedef struct {
    int16_t  ob[3];
    uint16_t flag;
    int16_t  tc[2];
    uint8_t  cn[4];
} Vtx_t;
typedef union {
    Vtx_t v;
    int32_t align_;
} Vtx;

typedef struct {                /* the viewport: scale and translation, in quarter pixels */
    int16_t vscale[4];
    int16_t vtrans[4];
} Vp_t;

typedef union {
    Vp_t vp;
    long long force_structure_alignment;
} Vp;

/* a command's pointer operand: a pointer */
#define GX_PTR(x) ((const void *)(x))
/* the same, checked to be what the command wants */
#define GX_LIST(x) (1 ? (x) : (const Gfx *)0)


#define GX_CMD(pkt, o, xx, yy, zz, aa, bb, pp)                          \
{                                                                       \
    Gfx *gx_cmd_ = (Gfx *)(pkt);                                        \
    gx_cmd_->op = (o);                                                  \
    gx_cmd_->x = (uint8_t)(xx);                                         \
    gx_cmd_->y = (uint8_t)(yy);                                         \
    gx_cmd_->z = (uint8_t)(zz);                                         \
    gx_cmd_->a = (uint32_t)(aa);                                        \
    gx_cmd_->b = (uint32_t)(bb);                                        \
    gx_cmd_->p = (pp);                                                  \
}

/* ---- libultra's constants the game uses ------------------------------------- */
#define G_MTX               0x01
#define G_MOVEMEM           0x03
#define G_SETOTHERMODE_L    0xb9
#define G_SETOTHERMODE_H    0xba
#define G_RDPPIPESYNC       0xe7
#define G_FILLRECT          0xf6
#define G_SETPRIMCOLOR      0xfa
#define G_SETPRIMDEPTH      0xee
#define G_SETFILLCOLOR      0xf7
#define G_SETCIMG           0xff
#define G_TEXTURE           0xbb
#define G_RDPLOADSYNC       0xe6
#define G_RDPTILESYNC       0xe8
#ifndef MIN
#define MIN(a, b)           ((a) < (b) ? (a) : (b))
#endif
#define G_TEXRECT           0xe4
#define G_RDPHALF_1         0xb4
#define G_RDPHALF_2         0xb3
#define G_IM_FMT_RGBA       0
#define G_IM_FMT_CI         2
#define G_IM_FMT_I          4
#define G_IM_SIZ_4b         0
#define G_IM_SIZ_16b        2
#define G_MAXFBZ            0x3fff
#define GPACK_ZDZ(z, dz)    ((z) << 2 | (dz))
#define G_SETCOMBINE        0xfc
#define G_SETSCISSOR        0xed
#define G_SC_NON_INTERLACE  0
#define G_DL                0x06
#define G_MOVEWORD          0xbc

#define G_MTX_NOPUSH        0x00
#define G_MTX_PUSH          0x04
#define G_MTX_MUL           0x00
#define G_MTX_LOAD          0x02
#define G_MTX_MODELVIEW     0x00
#define G_MTX_PROJECTION    0x01

#define G_DL_PUSH           0x00
#define G_DL_NOPUSH         0x01

#define G_MW_PERSPNORM      0x0e
#define G_MV_VIEWPORT       0x80

#define G_MDSFT_RENDERMODE  3
#define G_MDSFT_RGBDITHER   6
#define G_MDSFT_CYCLETYPE   20

#define G_CYC_1CYCLE        (0 << G_MDSFT_CYCLETYPE)
#define G_CYC_FILL          (3 << G_MDSFT_CYCLETYPE)
#define G_CD_DISABLE        (3 << G_MDSFT_RGBDITHER)

/* render modes used so far, as libultra composes them */
#define G_RM_CLD_SURF       0x00404340
#define G_RM_CLD_SURF2      0x00104340
#define G_RM_OPA_SURF       0x0c084000
#define G_RM_OPA_SURF2      0x03024000

#define GPACK_RGBA5551(r, g, b, a) ((((r) << 8) & 0xf800) | (((g) << 3) & 0x7c0) | \
                                    (((b) >> 2) & 0x3e) | ((a) & 0x1))

#define _SHIFTL(v, s, w) \
    ((unsigned int)(((unsigned int)(v) & ((0x01 << (w)) - 1)) << (s)))

#define G_SETGEOMETRYMODE   0xb7
#define G_CLEARGEOMETRYMODE 0xb6
#define G_POPMTX            0xbd
#define G_SETBLENDCOLOR     0xf9
#define G_MW_LIGHTCOL       0x0a
#define G_MV_LOOKATY        0x82
#define G_MV_LOOKATX        0x84
#define G_MDSFT_ALPHACOMPARE 0
#define G_MDSFT_ALPHADITHER 4
#define G_MDSFT_TEXTFILT    12
#define G_MDSFT_TEXTLUT     14
#define G_MDSFT_TEXTLOD     16
#define G_MDSFT_TEXTDETAIL  17
#define G_MW_NUMLIGHT       0x02
#define G_MV_L0             0x86
#define G_MW_FOG            0x08
#define G_SETFOGCOLOR       0xf8
#define G_MW_CLIP           0x04
#define G_SETENVCOLOR       0xfb
#define G_IM_FMT_IA         3
#define G_IM_SIZ_8b         1
#define G_MDSFT_TEXTPERSP   19
#define G_TP_NONE           (0 << G_MDSFT_TEXTPERSP)
#define G_TP_PERSP          (1 << G_MDSFT_TEXTPERSP)
#define G_CYC_2CYCLE        (1 << G_MDSFT_CYCLETYPE)
#define G_RM_PASS           0x0c080000
#define G_RM_XLU_SURF2      0x00104240
#ifndef MAX
#define MAX(a, b)           ((a) > (b) ? (a) : (b))
#endif

/* ---- the commands, by libultra's names -------------------------------------- */
#define gDPPipeSync(pkt)            GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL)
#define gDPFullSync(pkt)            GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL)

#define gSPMatrix(pkt, m, p)        GX_CMD(pkt, GX_MTX, p, 0, 0, 0, 0, (1 ? (m) : (const Mtx *)0))
#define gSPViewport(pkt, v)         GX_CMD(pkt, GX_VIEWPORT, 0, 0, 0, 0, 0, GX_PTR(v))
#define gSPDisplayList(pkt, dl)     GX_CMD(pkt, GX_CALL, 0, 0, 0, 0, 0, GX_LIST(dl))
#define gSPEndDisplayList(pkt)      GX_CMD(pkt, GX_END, 0, 0, 0, 0, 0, NULL)
#define gSPPerspNormalize(pkt, s)   GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL)
#define gSPSetOtherMode(pkt, cmd, sft, len, data) \
    GX_CMD(pkt, (cmd) == G_SETOTHERMODE_H ? GX_OTHERMODE_H : GX_OTHERMODE_L, sft, len, 0, data, 0, NULL)
#define gDPSetCombine(pkt, muxs0, muxs1) \
    GX_CMD(pkt, GX_COMBINE, 0, 0, 0, (muxs0) & 0xFFFFFF, muxs1, NULL)
#define gDPSetPrimDepth(pkt, z, dz) \
    GX_CMD(pkt, GX_PRIMDEPTH, 0, 0, 0, _SHIFTL(z, 16, 16) | _SHIFTL(dz, 0, 16), 0, NULL)
#define gDPSetPrimColor(pkt, m, l, r, g, b, a)                          \
    GX_CMD(pkt, GX_PRIMCOLOR, m, l, 0, _SHIFTL(r, 24, 8) | _SHIFTL(g, 16, 8) | \
           _SHIFTL(b, 8, 8) | _SHIFTL(a, 0, 8), 0, NULL)
#define gDPFillRectangle(pkt, ulx, uly, lrx, lry) \
    GX_CMD(pkt, GX_FILLRECT, 0, 0, 0, GX_QUARTERS((ulx) * 4) | GX_QUARTERS((uly) * 4) << 16, \
           GX_QUARTERS((lrx) * 4) | GX_QUARTERS((lry) * 4) << 16, NULL)
#define gDPSetScissor(pkt, mode, ulx, uly, lrx, lry)                    \
    GX_CMD(pkt, GX_SCISSOR, mode, 0, 0,                                 \
           _SHIFTL((int)((float)(ulx) * 4.0f), 0, 12) | _SHIFTL((int)((float)(uly) * 4.0f), 16, 12), \
           _SHIFTL((int)((float)(lrx) * 4.0f), 0, 12) | _SHIFTL((int)((float)(lry) * 4.0f), 16, 12), NULL)
#define gDPSetFillColor(pkt, d)     GX_CMD(pkt, GX_FILLCOLOR, 0, 0, 0, d, 0, NULL)
/* a part of the screen cleared: its depth, its colour (RGBA5551) */
#define gxClearDepth(pkt, x0, y0, x1, y1) \
    GX_CMD(pkt, GX_CLEAR_DEPTH, 0, 0, 0, _SHIFTL(x0, 0, 16) | _SHIFTL(y0, 16, 16), \
           _SHIFTL(x1, 0, 16) | _SHIFTL(y1, 16, 16), NULL)
#define gxClearColour(pkt, x0, y0, x1, y1, c) \
    GX_CMD(pkt, GX_CLEAR_COLOUR, (c) >> 8, (c) & 0xFF, 0, _SHIFTL(x0, 0, 16) | _SHIFTL(y0, 16, 16), \
           _SHIFTL(x1, 0, 16) | _SHIFTL(y1, 16, 16), NULL)
/* a texture bound to a slot: the native image (its first texel is at column ox, row oy;
 * a colour-indexed one's palette is its own, or the banks' by palette number palno), how
 * each axis wraps (GX_TX_*) and its mask and shift, and the window of texels it is read
 * through: origin (s0, t0) in quarter texels, size (w, h) in texels.  The three records
 * run in order. */
#define GX_TX_WRAP      0
#define GX_TX_MIRROR    1
#define GX_TX_CLAMP     2
#define gxBindTexture(pkt, slot, image, ox, oy, palno, cms, cmt, \
                      masks, maskt, shifts, shiftt, s0, t0, w, h)       \
{                                                                       \
    GX_CMD(pkt, GX_BIND, slot, 0, 0, _SHIFTL(ox, 0, 16) | _SHIFTL(oy, 16, 16), 0, GX_PTR(image)); \
    GX_CMD(pkt, GX_BIND_WRAP, slot, cms, cmt,                           \
           _SHIFTL(masks, 0, 8) | _SHIFTL(maskt, 8, 8) | _SHIFTL(shifts, 16, 8) | _SHIFTL(shiftt, 24, 8), \
           palno, NULL);                                                \
    GX_CMD(pkt, GX_WINDOW, slot, 0, 0, _SHIFTL(s0, 0, 16) | _SHIFTL(t0, 16, 16),    \
           _SHIFTL(w, 0, 16) | _SHIFTL(h, 16, 16), NULL);               \
}
/* the window alone (a slot's texture read through another part of itself) */
#define gxTextureWindow(pkt, slot, s0, t0, w, h) \
    GX_CMD(pkt, GX_WINDOW, slot, 0, 0, _SHIFTL(s0, 0, 16) | _SHIFTL(t0, 16, 16), \
           _SHIFTL(w, 0, 16) | _SHIFTL(h, 16, 16), NULL)
/* `count' entries of a native palette, from `first' (its entry 0 is entry `first') */
#define gxPalette(pkt, first, count, palette) \
    GX_CMD(pkt, GX_PALETTE, first, (count) - 1, 0, 0, 0, GX_PTR(palette))
#define gSPTexture(pkt, s, t, level, tile, on)                          \
    GX_CMD(pkt, GX_TEXTURE, on, (tile) & 7, (level) & 7, _SHIFTL(s, 16, 16) | _SHIFTL(t, 0, 16), 0, NULL)
#define gDPSetCycleType(pkt, type)  \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_CYCLETYPE, 2, type)
#define gDPSetColorDither(pkt, mode) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_RGBDITHER, 2, mode)
#define gDPSetRenderMode(pkt, c0, c1) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_L, G_MDSFT_RENDERMODE, 29, (c0) | (c1))
#define gSPSetGeometryMode(pkt, word)   GX_CMD(pkt, GX_GEOM_SET, 0, 0, 0, word, 0, NULL)
#define gSPClearGeometryMode(pkt, word) GX_CMD(pkt, GX_GEOM_CLEAR, 0, 0, 0, word, 0, NULL)
#define gSPPopMatrix(pkt, n)            GX_CMD(pkt, GX_POPMTX, 0, 0, 0, n, 0, NULL)
#define gDPSetBlendColor(pkt, r, g, b, a) \
    GX_CMD(pkt, GX_BLENDCOLOR, 0, 0, 0, _SHIFTL(r, 24, 8) | _SHIFTL(g, 16, 8) | _SHIFTL(b, 8, 8) | _SHIFTL(a, 0, 8), 0, NULL)
/* a light's colour goes to both of its copies */
#define gSPLightColor(pkt, n, col)                                      \
{                                                                       \
    GX_CMD(pkt, GX_LIGHTCOL, n, 0, 0, col, 0, NULL);                    \
    GX_CMD(pkt, GX_LIGHTCOL, n, 4, 0, col, 0, NULL);                    \
}
/* the combined matrix given outright (the model, view and projection in one) */
#define gSPForceMatrix(pkt, m)  GX_CMD(pkt, GX_FORCEMTX, 0, 0, 0, 0, 0, (1 ? (m) : (const Mtx *)0))
#define gSPLookAtX(pkt, l)  GX_CMD(pkt, GX_LOOKAT, 0, 0, 0, 0, 0, GX_PTR(l))
#define gSPLookAtY(pkt, l)  GX_CMD(pkt, GX_LOOKAT, 1, 0, 0, 0, 0, GX_PTR(l))
#define gDPSetAlphaCompare(pkt, type) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_L, G_MDSFT_ALPHACOMPARE, 2, type)
#define gDPSetAlphaDither(pkt, mode) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_ALPHADITHER, 2, mode)
#define gDPSetTextureFilter(pkt, type) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTFILT, 2, type)
#define G_TT_NONE           0
#define gDPSetTextureLUT(pkt, type) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTLUT, 2, type)
#define gDPSetTextureLOD(pkt, type) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTLOD, 1, type)
#define gDPSetTextureDetail(pkt, type) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTDETAIL, 2, type)
#define gDPSetTexturePersp(pkt, type) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_H, G_MDSFT_TEXTPERSP, 1, type)

#define NUMLIGHTS(n)        (n)
#define gSPNumLights(pkt, n) GX_CMD(pkt, GX_NUMLIGHTS, NUMLIGHTS(n), 0, 0, 0, 0, NULL)
#define gSPLight(pkt, l, n) GX_CMD(pkt, GX_LIGHT, n, 0, 0, 0, 0, GX_PTR(l))

#define gSPFogFactor(pkt, fm, fo) \
    GX_CMD(pkt, GX_FOGFACTOR, 0, 0, 0, _SHIFTL(fm, 16, 16) | _SHIFTL(fo, 0, 16), 0, NULL)
#define gSPFogPosition(pkt, min, max) \
    gSPFogFactor(pkt, (500 * 0x100) / ((max) - (min)), (500 - (min)) * 0x100 / ((max) - (min)))
#define gDPSetFogColor(pkt, r, g, b, a) \
    GX_CMD(pkt, GX_FOGCOLOR, 0, 0, 0, _SHIFTL(r, 24, 8) | _SHIFTL(g, 16, 8) | _SHIFTL(b, 8, 8) | _SHIFTL(a, 0, 8), 0, NULL)
#define gDPSetEnvColor(pkt, r, g, b, a) \
    GX_CMD(pkt, GX_ENVCOLOR, 0, 0, 0, _SHIFTL(r, 24, 8) | _SHIFTL(g, 16, 8) | _SHIFTL(b, 8, 8) | _SHIFTL(a, 0, 8), 0, NULL)

/* the clip ratio: the drawer clips at the screen's edges, whatever the ratio
   (four commands still, as the game counts its list) */
#define gSPClipRatio1(pkt)                                              \
{                                                                       \
    GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL);                           \
    GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL);                           \
    GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL);                           \
    GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL);                           \
}
#define gSPClipRatio(pkt, r) gSPClipRatio1(pkt)

/* a rectangle: the command, then its texture coordinates and their steps */
#define gSPTextureRectangle(pkt, xl, yl, xh, yh, tile, s, t, dsdx, dtdy) \
{                                                                       \
    GX_CMD(pkt, GX_TEXRECT, (tile) & 7, 0, 0, GX_QUARTERS(xl) | GX_QUARTERS(yl) << 16, \
           GX_QUARTERS(xh) | GX_QUARTERS(yh) << 16, NULL);              \
    GX_CMD(pkt, GX_HALF1, 0, 0, 0, _SHIFTL(s, 16, 16) | _SHIFTL(t, 0, 16), 0, NULL); \
    GX_CMD(pkt, GX_HALF2, 0, 0, 0, _SHIFTL(dsdx, 16, 16) | _SHIFTL(dtdy, 0, 16), 0, NULL); \
}
/* the rectangle clamped at the top-left edges, its texture coordinates
 * advanced by what the clamp cut off */
#define gSPScisTextureRectangle(pkt, xl, yl, xh, yh, tile, s, t, dsdx, dtdy) \
{                                                                       \
    GX_CMD(pkt, GX_TEXRECT, (tile) & 7, 0, 0,                           \
           _SHIFTL(MAX((s16)(xl), 0), 0, 12) | _SHIFTL(MAX((s16)(yl), 0), 16, 12), \
           _SHIFTL(MAX((s16)(xh), 0), 0, 12) | _SHIFTL(MAX((s16)(yh), 0), 16, 12), NULL); \
    GX_CMD(pkt, GX_HALF1, 0, 0, 0,                                      \
           (_SHIFTL(((s) - (((s16)(xl) < 0) ?                           \
                            (((s16)(dsdx) < 0) ?                        \
                             (MAX((((s16)(xl) * (s16)(dsdx)) >> 7), 0)) : \
                             (MIN((((s16)(xl) * (s16)(dsdx)) >> 7), 0))) : 0)), \
                    16, 16) |                                           \
            _SHIFTL(((t) - (((yl) < 0) ?                                \
                            (((s16)(dtdy) < 0) ?                        \
                             (MAX((((s16)(yl) * (s16)(dtdy)) >> 7), 0)) : \
                             (MIN((((s16)(yl) * (s16)(dtdy)) >> 7), 0))) : 0)), \
                    0, 16)), 0, NULL);                                  \
    GX_CMD(pkt, GX_HALF2, 0, 0, 0, _SHIFTL((dsdx), 16, 16) | _SHIFTL((dtdy), 0, 16), 0, NULL); \
}

/* what follows, by the thing it is drawn for; where that is drawn; and how it is placed */
#define gxMark(pkt, kind, thing)    GX_CMD(pkt, GX_MARK, 0, 0, 0, kind, 0, GX_PTR(thing))
#define gxMarkAlso(pkt, thing)      GX_CMD(pkt, GX_MARK, 1, 0, 0, 0, 0, GX_PTR(thing))
#define gxMarkPart(pkt, number, thing) GX_CMD(pkt, GX_MARK, 2, 0, 0, number, 0, GX_PTR(thing))
#define gxSpace(pkt, kind, open, x0, y0, x1, y1) \
    GX_CMD(pkt, GX_SPACE, kind, open, 0, _SHIFTL(x0, 0, 16) | _SHIFTL(y0, 16, 16), \
           _SHIFTL(x1, 0, 16) | _SHIFTL(y1, 16, 16), NULL)
/* a sky: its sphere's list, which a filled window shows with even colours */
#define gxSkyList(pkt, dl)          GX_CMD(pkt, GX_CALL, 1, 0, 0, 0, 0, GX_LIST(dl))
#define gxPlace(pkt, how)           GX_CMD(pkt, GX_PLACE, how, 0, 0, 0, 0, NULL)
#define gxZoom(pkt, on, k, x, y, to_x, to_y) \
    GX_CMD(pkt, GX_ZOOM, on, (k) & 0xFF, (k) >> 8, _SHIFTL(x, 0, 16) | _SHIFTL(y, 16, 16), \
           _SHIFTL(to_x, 0, 16) | _SHIFTL(to_y, 16, 16), NULL)
#define gxZoomRows(pkt, rows, top, pitch, by_x, by_y) \
    GX_CMD(pkt, GX_ZOOM_ROWS, rows, 0, 0, _SHIFTL(top, 0, 16) | _SHIFTL(pitch, 16, 16), \
           _SHIFTL(by_x, 0, 16) | _SHIFTL(by_y, 16, 16), NULL)
#define gxBlur(pkt)                 GX_CMD(pkt, GX_BLUR, 0, 0, 0, 0, 0, NULL)
#define gxScroll(pkt, x, y, width, height) \
    GX_CMD(pkt, GX_SCROLL, 0, 0, 0, _SHIFTL(x, 0, 16) | _SHIFTL(y, 16, 16), \
           _SHIFTL(width, 0, 16) | _SHIFTL(height, 16, 16), NULL)

/* the other commands the game builds */
#define gDPNoOp(pkt)                GX_CMD(pkt, GX_NOP, 0, 0, 0, 0, 0, NULL)
#define gSPVertex(pkt, v, n, v0)    GX_CMD(pkt, GX_VTX, n, v0, 0, 0, 0, (1 ? (v) : (const Vtx *)0))
#define G_MWO_POINT_RGBA    0x10
#define G_MWO_POINT_ST      0x14
#define gSPModifyVertex(pkt, v, where, val) GX_CMD(pkt, GX_MODVTX, v, where, 0, val, 0, NULL)
#define gSPCullDisplayList(pkt, v0, vn)     GX_CMD(pkt, GX_CULL, v0, vn, 0, 0, 0, NULL)
#define gSPBranchList(pkt, dl)      GX_CMD(pkt, GX_JUMP, 0, 0, 0, 0, 0, GX_LIST(dl))
#define gSP1Triangle(pkt, v0, v1, v2) GX_CMD(pkt, GX_TRI1, v0, v1, v2, 0, 0, NULL)
#define gSP2Triangles(pkt, a0, b0, c0, a1, b1, c1)                      \
    GX_CMD(pkt, GX_TRI2, a0, b0, c0, _SHIFTL(a1, 16, 8) | _SHIFTL(b1, 8, 8) | _SHIFTL(c1, 0, 8), 0, NULL)
#define gSP1Quadrangle(pkt, a, b, c, d) gSP2Triangles(pkt, a, b, c, a, c, d)
/* the colours as one RGBA word */
#define gDPSetPrimColorRGBA(pkt, m, l, rgba) GX_CMD(pkt, GX_PRIMCOLOR, m, l, 0, rgba, 0, NULL)
#define gDPSetEnvColorRGBA(pkt, rgba)   GX_CMD(pkt, GX_ENVCOLOR, 0, 0, 0, rgba, 0, NULL)
#define gDPSetFogColorRGBA(pkt, rgba)   GX_CMD(pkt, GX_FOGCOLOR, 0, 0, 0, rgba, 0, NULL)
#define gDPSetBlendColorRGBA(pkt, rgba) GX_CMD(pkt, GX_BLENDCOLOR, 0, 0, 0, rgba, 0, NULL)
#define gDPSetPrimDepthRaw(pkt, zdz)    GX_CMD(pkt, GX_PRIMDEPTH, 0, 0, 0, zdz, 0, NULL)
#define gSPFogFactorRaw(pkt, mo)        GX_CMD(pkt, GX_FOGFACTOR, 0, 0, 0, mo, 0, NULL)
/* one of a light colour's two copies (0 or 4: only the first lights) */
#define gSPLightColorCopy(pkt, n, copy, col) GX_CMD(pkt, GX_LIGHTCOL, n, copy, 0, col, 0, NULL)
/* the scissor in 10.2 */
#define gDPSetScissorFrac(pkt, mode, ulx, uly, lrx, lry)                \
    GX_CMD(pkt, GX_SCISSOR, mode, 0, 0, _SHIFTL(ulx, 0, 12) | _SHIFTL(uly, 16, 12), \
           _SHIFTL(lrx, 0, 12) | _SHIFTL(lry, 16, 12), NULL)
/* a textured rectangle in its three parts: corners (10.2), its first texel
   (10.5), its steps (5.10) */
#define gDPTextureRectangle(pkt, xl, yl, xh, yh, tile)                 \
    GX_CMD(pkt, GX_TEXRECT, (tile) & 7, 0, 0, _SHIFTL(xl, 0, 12) | _SHIFTL(yl, 16, 12), \
           _SHIFTL(xh, 0, 12) | _SHIFTL(yh, 16, 12), NULL)
#define gDPTextureRectangleST(pkt, s, t) \
    GX_CMD(pkt, GX_HALF1, 0, 0, 0, _SHIFTL(s, 16, 16) | _SHIFTL(t, 0, 16), 0, NULL)
#define gDPTextureRectangleStep(pkt, dsdx, dtdy) \
    GX_CMD(pkt, GX_HALF2, 0, 0, 0, _SHIFTL(dsdx, 16, 16) | _SHIFTL(dtdy, 0, 16), 0, NULL)

/* ---- the pictures, by the names the game's code uses -------------------------- */
#define G_TX_RENDERTILE     0
#define G_TX_WRAP           GX_TX_WRAP
#define G_TX_MIRROR         GX_TX_MIRROR
#define G_TX_CLAMP          GX_TX_CLAMP
#define G_RM_XLU_SURF       0x00404240
#define G_ZBUFFER           0x00000001
#define G_SHADE             0x00000004
#define G_SHADING_SMOOTH    0x00000200
#define G_CULL_BOTH         0x00003000
#define G_FOG               0x00010000
#define G_LIGHTING          0x00020000
#define GX_IMAGE(x) (1 ? (x) : (const SbkImage *)0)
#define GX_PALETTE_OF(x) (1 ? (x) : (const SbkPalette *)0)
/* a palette of 16 colours to the pal-th place, and one of 256 */
#define gDPLoadTLUT_pal16(pkt, pal, palette) gxPalette(pkt, (pal) * 16, 16, GX_PALETTE_OF(palette))
#define gDPLoadTLUT_pal256(pkt, palette)     gxPalette(pkt, 0, 256, GX_PALETTE_OF(palette))
/* a whole picture (fmt is the cartridge's, and not looked at) */
#define gDPLoadTextureBlock_4b(pkt, image, fmt, width, height, pal, cms, cmt, masks, maskt, shifts, shiftt) \
    gxBindTexture(pkt, G_TX_RENDERTILE, GX_IMAGE(image), 0, 0, pal, cms, cmt, masks, maskt, shifts, shiftt, 0, 0, width, height)
/* the part of a picture from (uls, ult) to (lrs, lrt), both in it; its texture
 * coordinates go on counting from the whole picture's corner */
#define gDPLoadTextureTile_4b(pkt, image, fmt, width, height, uls, ult, lrs, lrt, pal, cms, cmt, masks, maskt, shifts, shiftt) \
    gxBindTexture(pkt, G_TX_RENDERTILE, GX_IMAGE(image), uls, ult, pal, cms, cmt, masks, maskt, shifts, shiftt, \
                  (uls) << 2, (ult) << 2, (lrs) - (uls) + 1, (lrt) - (ult) + 1)
#define gDPLoadTextureTile_8b gDPLoadTextureTile_4b
/* the same to a slot of its own */
#define gDPLoadMultiTile_8b(pkt, image, tmem, tile, fmt, width, height, uls, ult, lrs, lrt) \
    gxBindTexture(pkt, tile, GX_IMAGE(image), uls, ult, 0, 0, 0, 0, 0, 0, 0, \
                  (uls) << 2, (ult) << 2, (lrs) - (uls) + 1, (lrt) - (ult) + 1)
/* the window alone, corners in quarter texels, both in it */
#define gDPSetTileSize(pkt, tile, uls, ult, lrs, lrt) \
    gxTextureWindow(pkt, tile, uls, ult, (((lrs) - (uls)) >> 2) + 1, (((lrt) - (ult)) >> 2) + 1)

#endif
