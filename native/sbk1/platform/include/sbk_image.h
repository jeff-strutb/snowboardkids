/* sbk_image.h: the game's pictures as the host draws them, converted once by the build
 * (snowboardkids --convert) from the cartridge's texels and palettes.
 *
 * An image is w by h pixels, top row first, no padding:
 *   - a true-colour one holds RGBA8 pixels (a uint32_t each, whose bytes in memory are
 *     r, g, b, a: what the renderers' rdr_texture takes), or
 *   - a colour-indexed one holds an 8-bit index a pixel and a native palette: its own
 *     (pal), or, when that is NULL, the palette banks the display lists load
 *     (gxPalette): a 4-bit image's index picks its entry in the bank its bind names,
 *     an 8-bit image's index is the entry.
 * A palette is n RGBA8 entries.
 *
 * Nothing in play writes to an image or a palette of the pack. A palette the game makes
 * for one frame (a sprite under another light) lies in the frame's heap; its gen is a
 * hash of its colours. */
#ifndef SBK_NATIVE_IMAGE_H
#define SBK_NATIVE_IMAGE_H
#include <stddef.h>
#include <stdint.h>
#include <string.h>

typedef struct SbkPalette {
    uint32_t  gen;          /* tells it from another that lay at the same address */
    int       n;            /* entries */
    uint32_t *c;            /* RGBA8: bytes r, g, b, a in memory */
} SbkPalette;

typedef struct SbkImage {
    int       w, h;
    uint32_t  gen;          /* as a palette's */
    uint8_t   indexed;      /* 1: idx holds indices; 0: rgba holds colours */
    uint8_t   ci4;          /* indexed: its indices are a 4-bit image's (0..15), a bind's palette number
                               picks their 16 entries when the image has no palette of its own */
    const SbkPalette *pal;  /* indexed: its own palette; NULL: the banks' */
    uint8_t  *idx;          /* w * h indices (indexed) */
    uint32_t *rgba;         /* w * h colours (not indexed) */
} SbkImage;

/* a colour with its bytes in memory as r, g, b, a */
static inline uint32_t sbk_rgba(unsigned r, unsigned g, unsigned b, unsigned a)
{
    uint8_t v[4];
    uint32_t u;
    v[0] = (uint8_t)r;
    v[1] = (uint8_t)g;
    v[2] = (uint8_t)b;
    v[3] = (uint8_t)a;
    memcpy(&u, v, 4);
    return u;
}
static inline unsigned sbk_rgba_r(uint32_t c) { return ((const uint8_t *)&c)[0]; }
static inline unsigned sbk_rgba_g(uint32_t c) { return ((const uint8_t *)&c)[1]; }
static inline unsigned sbk_rgba_b(uint32_t c) { return ((const uint8_t *)&c)[2]; }
static inline unsigned sbk_rgba_a(uint32_t c) { return ((const uint8_t *)&c)[3]; }
/* a 5-bit channel as the display processor widened it */
static inline unsigned sbk_c5(unsigned v) { return (v & 31) * 255 / 31; }
/* ... and 8 bits back to the 5 it came from */
static inline unsigned sbk_c8to5(unsigned v) { return (v * 31 + 127) / 255; }

/* an RGBA5551 colour, as the game writes its literals, widened */
static inline uint32_t sbk_rgba5551(unsigned c)
{
    return sbk_rgba(sbk_c5(c >> 11), sbk_c5(c >> 6), sbk_c5(c >> 1), (c & 1) ? 255 : 0);
}

/* the colour of a pixel; of an indexed one, by its own palette */
static inline uint32_t sbk_image_pixel(const SbkImage *im, int x, int y)
{
    int i = y * im->w + x;
    if (!im->indexed)
        return im->rgba[i];
    return im->pal && im->idx[i] < im->pal->n ? im->pal->c[im->idx[i]] : 0;
}

/* ---- the converter alone (every allocation is the pack's: sbk_pack_alloc) --------- */
/* A new file's conversion begins: what the functions below share by where it came from
 * is not shared with the file before. */
void sbk_image_scope(void);

SbkPalette *sbk_palette_new(int n);                               /* n entries, all clear */
/* n RGBA5551 entries as the cartridge holds them (big-endian), converted; one for the
 * same bytes and count in this file's scope */
SbkPalette *sbk_palette_n64(const void *be16, int n);

SbkImage *sbk_image_new(int w, int h);                            /* true colour, clear */
SbkImage *sbk_image_new_indexed(int w, int h, int ci4, const SbkPalette *pal);
/* The texels of a cartridge image, w by h of them, `pitch' bytes a row, format fmt
 * (0 RGBA, 2 colour-indexed, 3 intensity and alpha, 4 intensity) and size siz (0 4-bit,
 * 1 8-bit, 2 16-bit, 3 32-bit); swapped: the odd rows' halves are exchanged (how some
 * block-loaded textures lie).  A colour-indexed one takes its own palette or none (the
 * banks'). One for the same texels and layout in this file's scope. */
SbkImage *sbk_image_n64(int fmt, int siz, int w, int h, int pitch, int swapped, const void *texels,
                        const SbkPalette *pal);
/* the images sbk_image_n64 has made in this scope, in the order they were made */
int sbk_image_count(void);
SbkImage *sbk_image_at(int i);
#endif
