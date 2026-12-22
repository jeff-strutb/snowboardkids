/* sbk_image.c: the cartridge's texels and palettes as native images (sbk_image.h).
 *
 * The build converts here, once (snowboardkids --convert): colour-indexed texels of 4 and
 * 8 bits with RGBA5551 palettes, intensity, intensity with alpha, RGBA of 16 and 32 bits
 * become the images the drawer binds directly. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "sbk_image.h"
#include "pack.h"

enum { FMT_RGBA = 0, FMT_YUV = 1, FMT_CI = 2, FMT_IA = 3, FMT_I = 4 };

/* ---- what has been converted, by where it came from ---------------------------------- *
 * Within one file's conversion the same texels bound again (the lists name a texture
 * once for each part that shows it) are one image, the same colours one palette. */
typedef struct Made {
    const void *src;
    int fmt, siz, w, h, pitch, swapped, n;
    const SbkPalette *pal;
    void *obj;                  /* the SbkImage or the SbkPalette */
    int next;                   /* the next in its chain (index + 1; 0: none) */
} Made;

#define CHAINS 1024
typedef struct MadeList {
    Made *made;
    int n, room;
    int chain[CHAINS];          /* by src: the latest (index + 1) */
} MadeList;
static MadeList s_images, s_palettes;

static unsigned chain_of(const void *src)
{
    return (unsigned)((uint64_t)(uintptr_t)src * 0x9E3779B97F4A7C15ull >> 40) & (CHAINS - 1);
}

static void made_clear(MadeList *l)
{
    l->n = 0;
    memset(l->chain, 0, sizeof l->chain);
}

static void made_add(MadeList *l, const Made *m)
{
    unsigned c = chain_of(m->src);
    if (l->n == l->room) {
        l->room = l->room ? l->room * 2 : 256;
        l->made = (Made *)realloc(l->made, (size_t)l->room * sizeof(Made));
        if (!l->made) {
            fprintf(stderr, "convert: out of memory\n");
            exit(1);
        }
    }
    l->made[l->n] = *m;
    l->made[l->n].next = l->chain[c];
    l->chain[c] = ++l->n;
}

void sbk_image_scope(void)
{
    made_clear(&s_images);
    made_clear(&s_palettes);
}

int sbk_image_count(void)
{
    return s_images.n;
}

SbkImage *sbk_image_at(int i)
{
    return (SbkImage *)s_images.made[i].obj;
}

/* every image and palette of the pack has a number of its own, the same in every run */
static uint32_t next_gen(void)
{
    static uint32_t made;
    return ++made;
}

/* ---- palettes -------------------------------------------------------------------------- */
SbkPalette *sbk_palette_new(int n)
{
    SbkPalette *p = (SbkPalette *)sbk_pack_alloc(sizeof(SbkPalette) + (size_t)(n > 0 ? n : 1) * 4);
    p->n = n;
    p->c = (uint32_t *)(p + 1);
    p->gen = next_gen();
    return p;
}

SbkPalette *sbk_palette_n64(const void *be16, int n)
{
    const uint8_t *b = (const uint8_t *)be16;
    SbkPalette *p;
    Made m;
    int i;
    if (!be16 || n <= 0)
        return NULL;
    for (i = s_palettes.chain[chain_of(be16)]; i; i = s_palettes.made[i - 1].next)
        if (s_palettes.made[i - 1].src == be16 && s_palettes.made[i - 1].n == n)
            return (SbkPalette *)s_palettes.made[i - 1].obj;
    p = sbk_palette_new(n);
    for (i = 0; i < n; i++)
        p->c[i] = sbk_rgba5551((unsigned)b[i * 2] << 8 | b[i * 2 + 1]);
    memset(&m, 0, sizeof m);
    m.src = be16;
    m.n = n;
    m.obj = p;
    made_add(&s_palettes, &m);
    return p;
}

/* ---- images ---------------------------------------------------------------------------- */
static SbkImage *image_alloc(int w, int h, int indexed)
{
    size_t px = (size_t)w * (size_t)h;
    SbkImage *im = (SbkImage *)sbk_pack_alloc(sizeof(SbkImage) + px * (indexed ? 1 : 4));
    im->w = w;
    im->h = h;
    im->indexed = (uint8_t)indexed;
    im->gen = next_gen();
    if (indexed)
        im->idx = (uint8_t *)(im + 1);
    else
        im->rgba = (uint32_t *)(im + 1);
    return im;
}

SbkImage *sbk_image_new(int w, int h)
{
    return image_alloc(w, h, 0);
}

SbkImage *sbk_image_new_indexed(int w, int h, int ci4, const SbkPalette *pal)
{
    SbkImage *im = image_alloc(w, h, 1);
    im->ci4 = (uint8_t)ci4;
    im->pal = pal;
    return im;
}

/* a texel's bits at (x, y); of a 32-bit one the colour in the cartridge's order */
static uint32_t texel_at(const uint8_t *tex, int pitch, int swapped, int siz, int x, int y)
{
    const uint8_t *row = tex + (size_t)y * (size_t)pitch;
    int half = swapped && (y & 1) ? 4 : 0, o;
    switch (siz) {
    case 0:
        o = (x >> 1) ^ half;
        return (x & 1) ? row[o] & 0xFu : row[o] >> 4;
    case 1:
        return row[x ^ half];
    case 2:
        o = (x * 2) ^ half;
        return (uint32_t)row[o] << 8 | row[o + 1];
    default:
        o = x * 4;
        return (uint32_t)row[o] << 24 | (uint32_t)row[o + 1] << 16 | (uint32_t)row[o + 2] << 8 | row[o + 3];
    }
}

/* the colour a texel that is not an index stands for */
static uint32_t texel_colour(int fmt, int siz, uint32_t v)
{
    unsigned i, a;
    switch (fmt << 4 | siz) {
    case FMT_RGBA << 4 | 2:
        return sbk_rgba5551(v);
    case FMT_RGBA << 4 | 3:
        return sbk_rgba(v >> 24, v >> 16 & 255, v >> 8 & 255, v & 255);
    case FMT_IA << 4 | 0:
        i = (v >> 1) * 255 / 7;
        a = (v & 1) ? 255 : 0;
        break;
    case FMT_IA << 4 | 1:
        i = (v >> 4) * 17;
        a = (v & 15) * 17;
        break;
    case FMT_IA << 4 | 2:
        i = v >> 8;
        a = v & 255;
        break;
    case FMT_I << 4 | 0:
        i = a = v * 17;
        break;
    case FMT_I << 4 | 1:
        i = a = v;
        break;
    default:
        fprintf(stderr, "convert: no picture has format %d and size %d\n", fmt, siz);
        exit(1);
    }
    return sbk_rgba(i, i, i, a);
}

SbkImage *sbk_image_n64(int fmt, int siz, int w, int h, int pitch, int swapped, const void *texels,
                        const SbkPalette *pal)
{
    const uint8_t *tex = (const uint8_t *)texels;
    int ci = siz < 2 && (fmt == FMT_CI || fmt == FMT_RGBA);     /* (small RGBA is read as indices) */
    SbkImage *im;
    Made m;
    int i, x, y;
    if (!texels || w <= 0 || h <= 0)
        return NULL;
    for (i = s_images.chain[chain_of(texels)]; i; i = s_images.made[i - 1].next) {
        const Made *o = &s_images.made[i - 1];
        if (o->src == texels && o->fmt == fmt && o->siz == siz && o->w == w && o->h == h && o->pitch == pitch &&
            o->swapped == swapped && o->pal == pal)
            return (SbkImage *)o->obj;
    }
    im = ci ? sbk_image_new_indexed(w, h, siz == 0, pal) : sbk_image_new(w, h);
    for (y = 0; y < h; y++)
        for (x = 0; x < w; x++) {
            uint32_t v = texel_at(tex, pitch, swapped, siz, x, y);
            if (ci)
                im->idx[y * w + x] = (uint8_t)v;
            else
                im->rgba[y * w + x] = texel_colour(fmt, siz, v);
        }
    memset(&m, 0, sizeof m);
    m.src = texels;
    m.fmt = fmt;
    m.siz = siz;
    m.w = w;
    m.h = h;
    m.pitch = pitch;
    m.swapped = swapped;
    m.pal = pal;
    m.obj = im;
    made_add(&s_images, &m);
    return im;
}
