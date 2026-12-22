/* touch_art.c: the pictures of the buttons on a touch screen, in the game's own manner: the round badges of the menu
 * that asks how many play, flat strong colours with a rim that is light above and dark below, one of them, the
 * snowman, itself; the tiles of 1P to 4P with their yellow brush strokes; the colours of the race's lettering, from
 * red over orange to yellow and from blue over green, in black lines; and the race's pictures of what is held,
 * without the thin box round them.
 *
 * They are painted at the size they are shown at, a pixel for a pixel, so that they are as sharp as the screen. That
 * takes some milliseconds for each, so a thread of its own does it, all of them as soon as the size is known; the
 * pictures' thread only gives what is ready to the renderer, one in a picture and what is to be shown at once. When the size changes the old ones
 * are shown until theirs are there. */
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "sbk2.h"
#include "host.h"
#include "pack.h"
#include "sbk_image.h"
#include "touch_art.h"
#include "../render/rdr.h"

/* ---- colours, one over another -------------------------------------------------------- */
typedef struct Rgb { float r, g, b; } Rgb;
typedef struct Px { float r, g, b, a; } Px;

static const Rgb k_black = { 0.02f, 0.02f, 0.03f }, k_white = { 1, 1, 1 }, k_yellow = { 1, 1, 0.13f },
                 k_red = { 1, 0.05f, 0.10f }, k_blue = { 0, 0.20f, 1 }, k_green = { 0.05f, 0.94f, 0.08f },     /* the badges */
                 k_sky = { 0, 0.52f, 1 }, k_pink = { 0.98f, 0.32f, 0.78f }, k_violet = { 0.62f, 0.36f, 0.88f },   /* the tiles */
                 k_first[3] = { { 1, 0.10f, 0 }, { 1, 0.52f, 0 }, { 1, 0.94f, 0.08f } },         /* 1ST, from its top down */
                 k_fourth[3] = { { 0, 0.50f, 1 }, { 0.34f, 0.72f, 0.56f }, { 0.86f, 0.95f, 0.13f } };    /* 4TH */

static float unit(float v) { return v < 0 ? 0 : v > 1 ? 1 : v; }

static Rgb mix(Rgb a, Rgb b, float t)
{
    t = unit(t);
    return (Rgb){ a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t };
}

/* t: 0 to 1, through the middle one */
static Rgb run(const Rgb c[3], float t) { return t < 0.5f ? mix(c[0], c[1], t * 2) : mix(c[1], c[2], t * 2 - 1); }

static Rgb lit(Rgb c, float light) { return (Rgb){ unit(c.r * light), unit(c.g * light), unit(c.b * light) }; }

/* k of a colour over what is there */
static void over(Px *p, Rgb c, float k)
{
    float a;
    if (!(k > 0))
        return;
    k = fminf(k, 1);
    a = k + p->a * (1 - k);
    p->r = (c.r * k + p->r * p->a * (1 - k)) / a;
    p->g = (c.g * k + p->g * p->a * (1 - k)) / a;
    p->b = (c.b * k + p->b * p->a * (1 - k)) / a;
    p->a = a;
}

/* ---- the game's pictures -------------------------------------------------------------- */
static const SheetPicture *sheet_picture(int file, int frame, const SbkPalette **palette)
{
    const SpriteSheet *s = (const SpriteSheet *)sbk_pack_root((uint32_t)file);
    const SheetPicture *p;
    if (!s || frame < 0 || frame >= s->count)
        return NULL;
    p = &s->pictures[frame];
    *palette = p->wide ? &s->wide[p->palette] : &s->palettes[p->palette];
    return p;
}

static uint32_t texel(const SheetPicture *p, const SbkPalette *c, int x, int y)
{
    int i;
    if (!p || x < 0 || y < 0 || x >= p->width || y >= p->height)
        return 0;
    i = y * p->image->w + x;
    if (!p->image->indexed)
        return p->image->rgba[i];
    return p->image->idx[i] < c->n ? c->c[p->image->idx[i]] : 0;
}

/* a picture of the pack with the plain colours of its own, for the painter */
#define SIDE 64
typedef struct Texels { int w, h; uint32_t c[SIDE * SIDE]; } Texels;

static void texels_put(Texels *t, int file, int frame, int down)
{
    const SbkPalette *c = NULL;
    const SheetPicture *p = sheet_picture(file, frame, &c);
    int x, y;
    for (y = 0; p && y < p->height && y + down < SIDE; y++)
        for (x = 0; x < p->width && x < SIDE; x++)
            t->c[(y + down) * SIDE + x] = texel(p, c, x, y);
    if (p) {
        t->w = p->width < SIDE ? p->width : SIDE;
        t->h = down + p->height < SIDE ? down + p->height : SIDE;
    }
}

/* the colour between the four texels about u, v, its alpha how much of them there is */
static Px between(const Texels *t, float u, float v)
{
    Px s = { 0, 0, 0, 0 };
    int x0, y0, n;
    u -= 0.5f;
    v -= 0.5f;
    x0 = (int)floorf(u);
    y0 = (int)floorf(v);
    u -= (float)x0;
    v -= (float)y0;
    for (n = 0; n < 4; n++) {
        int x = x0 + (n & 1), y = y0 + (n >> 1);
        uint32_t c;
        float a;
        if (x < 0 || y < 0 || x >= t->w || y >= t->h)
            continue;
        c = t->c[y * SIDE + x];
        a = (float)sbk_rgba_a(c) / 255 * (n & 1 ? u : 1 - u) * (n >> 1 ? v : 1 - v);
        s.r += (float)sbk_rgba_r(c) / 255 * a;
        s.g += (float)sbk_rgba_g(c) / 255 * a;
        s.b += (float)sbk_rgba_b(c) / 255 * a;
        s.a += a;
    }
    if (s.a > 0) {
        s.r /= s.a;
        s.g /= s.a;
        s.b /= s.a;
    }
    return s;
}

/* ---- badges and tiles ----------------------------------------------------------------- */
/* how far inside a box with round corners */
static float in_box(float x, float y, float half_w, float half_h, float r)
{
    float dx = fabsf(x) - (half_w - r), dy = fabsf(y) - (half_h - r);
    return dx > 0 && dy > 0 ? r - hypotf(dx, dy) : r - fmaxf(dx, dy);
}

/* a rim's light, 1 where it faces the upper left and -1 at the lower right: lighter or darker than its face */
static Rgb rim(Rgb face, float light)
{
    return light > 0 ? mix(face, k_white, light * 0.62f) : mix(face, k_black, -light * 0.62f);
}

/* a badge: a black line, a rim, a flat face, r points to its edge */
static void badge(Px *p, Rgb face, float x, float y, float r, float k)
{
    float d = hypotf(x, y), in = r - d, light = d > 0 ? -(x + y * 1.1f) / d / 1.45f : 0, wide = r * 0.085f;
    over(p, k_black, unit(in * k + 0.5f));
    over(p, rim(face, light), unit((in - 1.5f) * k + 0.5f));
    over(p, mix(face, k_white, 0.10f * unit(0.5f - (x + y) / (2.4f * r))), unit((in - 1.5f - wide) * k * 0.7f + 0.5f));
}

/* the joystick's place: a band in the colours of 4TH round a dark glass that the race shows through */
static void band(Px *p, float x, float y, float r, float deep, float k)
{
    float d = hypotf(x, y), in = r - d, light = d > 0 ? -(x + y * 1.1f) / d / 1.45f : 0, edge;
    Px glass = { 0.02f, 0.10f, 0.34f, 0.34f };
    over(p, k_black, unit(in * k + 0.5f));
    over(p, run(k_fourth, y / (2 * r) + 0.5f), unit((in - 1.8f) * k + 0.5f));
    over(p, light > 0 ? k_white : k_black, unit((in - 1.8f) * k + 0.5f) * unit((4 - in) * k + 0.5f) * fabsf(light) * 0.5f);
    over(p, k_black, unit((in - deep + 1.8f) * k + 0.5f));
    edge = unit((in - deep) * k + 0.5f);
    p->r += (glass.r - p->r) * edge;
    p->g += (glass.g - p->g) * edge;
    p->b += (glass.b - p->b) * edge;
    p->a += (glass.a - p->a) * edge;
}

/* a tile as 1P's: a yellow bevel, light at the left and above, round a flat face */
static void tile(Px *p, Rgb face, float x, float y, float half, float deep, float k)
{
    static const Rgb k_side[4] = { { 0.92f, 0.94f, 0.42f }, { 0.80f, 0.84f, 0.30f }, { 0.50f, 0.48f, 0.02f }, { 0.58f, 0.56f, 0.04f } };
    float in = in_box(x, y, half, half, 1.6f), ax = half - fabsf(x), ay = half - fabsf(y);
    over(p, k_black, unit(in * k + 0.5f));
    over(p, k_side[ax < ay ? (x < 0 ? 0 : 2) : (y < 0 ? 1 : 3)], unit((in - 1.1f) * k + 0.5f));
    over(p, face, unit((fminf(ax, ay) - deep) * k + 0.5f));
}

/* ---- what stands on them -------------------------------------------------------------- */
/* how far inside a shape with straight sides, its corners points x, y in turn */
static float in_shape(const float (*c)[2], int n, float x, float y)
{
    float best = 1e9f;
    int i, j, inside = 0;
    for (i = 0, j = n - 1; i < n; j = i++) {
        float dx = c[j][0] - c[i][0], dy = c[j][1] - c[i][1];
        float t = unit(((x - c[i][0]) * dx + (y - c[i][1]) * dy) / (dx * dx + dy * dy));
        best = fminf(best, hypotf(x - c[i][0] - dx * t, y - c[i][1] - dy * t));
        if ((c[i][1] > y) != (c[j][1] > y) && x < c[i][0] + (y - c[i][1]) * dx / dy)
            inside = !inside;
    }
    return inside ? best : -best;
}

static float in_limb(float x, float y, float x0, float y0, float x1, float y1, float half)
{
    float dx = x1 - x0, dy = y1 - y0, l = dx * dx + dy * dy, t = l > 0 ? unit(((x - x0) * dx + (y - y0) * dy) / l) : 0;
    return half - hypotf(x - x0 - t * dx, y - y0 - t * dy);
}

/* an open hand, what takes hold of the board: four fingers, the thumb and the palm */
static float in_hand(float x, float y)
{
    static const float k_tip[4][2] = { { -0.74f, -0.80f }, { -0.26f, -1.22f }, { 0.26f, -1.18f }, { 0.74f, -0.76f } };
    float in = in_limb(x, y, -0.35f, 0.80f, -1.12f, 0.08f, 0.19f);
    int i;
    for (i = 0; i < 4; i++)
        in = fmaxf(in, in_limb(x, y, -0.51f + 0.34f * (float)i, 0.35f, k_tip[i][0], k_tip[i][1], 0.175f));
    in = fmaxf(in, in_limb(x, y, -0.30f, 0.50f, 0.30f, 0.50f, 0.38f));
    return fmaxf(in, in_limb(x, y, -0.12f, 0.76f, 0.24f, 0.72f, 0.42f));
}

/* in the colours of 1ST with a black line round it; down: 0 at its top to 1 at its foot */
static void letter(Px *p, float in, float down, float line, float k)
{
    over(p, k_black, unit((in + line) * k + 0.5f));
    over(p, run(k_first, unit(down)), unit(in * k + 0.5f));
}

/* the arrows beside what is to be chosen: yellow, orange at its edge, a gleam at the upper left */
static void pointer(Px *p, float in, float in_low, float k)
{
    over(p, k_black, unit((in + 1.3f) * k + 0.5f));
    over(p, (Rgb){ 1, 0.58f, 0 }, unit(in * k + 0.5f));
    over(p, k_yellow, unit((in - 1.3f) * k + 0.5f));
    over(p, k_white, unit((in - 1.5f) * k + 0.5f) * unit((in_low - in) * 1.2f) * 0.8f);
}

static float in_arrow(float x, float y)      /* up */
{
    static const float k_up[7][2] = { { 0, -21 }, { 19, -1 }, { 8, -1 }, { 8, 17 }, { -8, 17 }, { -8, -1 }, { -19, -1 } };
    return in_shape(k_up, 7, x, y) + 1.2f;
}

/* what is on a tile, in strokes of a broad brush */
static float in_mark(int which, float x, float y)
{
    float a, b;
    switch (which) {
    case ART_PAUSE:
        a = in_limb(x, y, -4.0f, -5.6f, -4.5f, 5.8f, 2.9f);
        return fmaxf(a, in_limb(x, y, 4.4f, -5.9f, 4.0f, 5.5f, 2.9f));
    case ART_LOOK:                          /* an arrow back to who plays */
        a = fmaxf(in_limb(x, y, 0.2f, -7.0f, 0, 5.5f, 2.7f), in_limb(x, y, -6.4f, 0.4f, 0, 6.6f, 2.7f));
        return fmaxf(a, in_limb(x, y, 6.4f, 0.2f, 0, 6.6f, 2.7f));
    case ART_BACK:
        a = fmaxf(in_limb(x, y, 7.2f, -0.3f, -5.5f, 0, 2.7f), in_limb(x, y, -0.2f, -6.4f, -6.6f, 0, 2.7f));
        return fmaxf(a, in_limb(x, y, 0, 6.4f, -6.6f, 0, 2.7f));
    default:
        a = fmaxf(in_limb(x, y, -6.2f, -5.8f, -0.8f, 0, 2.5f), in_limb(x, y, -6.2f, 5.8f, -0.8f, 0, 2.5f));
        b = fmaxf(in_limb(x, y, 1.2f, -5.8f, 6.6f, 0, 2.5f), in_limb(x, y, 1.2f, 5.8f, 6.6f, 0, 2.5f));
        return fmaxf(a, b);
    }
}

/* ---- the pictures --------------------------------------------------------------------- */
static Texels s_on;                         /* what the picture that is painted shows of the game's */

#define GOODS_DOT 1.72f                     /* points to a dot */
#define DIGIT_DOT 1.7f

static float art_size(int which)
{
    switch (which) {
    case ART_JUMP: case ART_HAND: return 102;
    case ART_RED: case ART_BLUE: return 74;
    case ART_RING: return 122;
    case ART_KNOB: case ART_KNOB_HELD: return 58;
    case ART_PAUSE: case ART_LOOK: case ART_SKIP: case ART_BACK: return 40;
    default: return which < ART_DIGITS ? 34 * GOODS_DOT : 18 * DIGIT_DOT;
    }
}

/* the box is not of quite the same colours on all */
static int alike(uint32_t a, uint32_t b)
{
    return sbk_rgba_a(a) && sbk_rgba_a(b) && abs((int)sbk_rgba_r(a) - (int)sbk_rgba_r(b)) +
        abs((int)sbk_rgba_g(a) - (int)sbk_rgba_g(b)) + abs((int)sbk_rgba_b(a) - (int)sbk_rgba_b(b)) < 80;
}

static void look_up(int which)
{
    int x, y;
    memset(&s_on, 0, sizeof s_on);
    if (which == ART_KNOB || which == ART_KNOB_HELD) {
        texels_put(&s_on, FILE_PLAYER_COUNT_PICTURES, which == ART_KNOB ? 8 : 10, 0);
        texels_put(&s_on, FILE_PLAYER_COUNT_PICTURES, which == ART_KNOB ? 9 : 11, 32);
    } else if (which >= ART_DIGITS) {
        texels_put(&s_on, FILE_NUMBER_LETTERS, which - ART_DIGITS, 0);
    } else if (which >= ART_GOODS) {        /* less the box, which is on the empty one too */
        static Texels box;
        memset(&box, 0, sizeof box);
        texels_put(&s_on, FILE_ITEM_PICTURES_LARGE, which - ART_GOODS, 0);
        texels_put(&box, FILE_ITEM_PICTURES_LARGE, which - ART_GOODS < 7 ? 0 : 7, 0);
        for (y = 0; y < s_on.h; y++)
            for (x = 0; x < s_on.w; x++)
                if (alike(s_on.c[y * SIDE + x], box.c[y * SIDE + x]))
                    s_on.c[y * SIDE + x] = 0;
    }
}

/* one of the game's pictures about 0, 0, its edge made smooth; line: with a black one round it, dots */
static void shown(Px *p, float x, float y, float dot, float line)
{
    float u = x / dot + (float)s_on.w / 2, v = y / dot + (float)s_on.h / 2, a = 0;
    Px c;
    int i;
    for (i = 0; i < 12 && line > 0; i++)
        a = fmaxf(a, between(&s_on, u + line * cosf((float)i * 0.5236f), v + line * sinf((float)i * 0.5236f)).a);
    c = between(&s_on, u, v);
    over(p, k_black, unit((a - 0.36f) * 4));
    over(p, (Rgb){ c.r, c.g, c.b }, unit((c.a - 0.36f) * 4));
}

/* one dot of a picture, x, y points from its middle */
static void paint(int which, float x, float y, float k, Px *p)
{
    static const float k_way[3][2] = { { 0, -47 }, { 7, -39.5f }, { -7, -39.5f } };
    float ax, ay;
    switch (which) {
    case ART_JUMP:
        badge(p, k_green, x, y, 50, k);
        letter(p, in_arrow(x / 1.22f, (y - 1) / 1.22f) * 1.22f + 1, (y + 26) / 50, 3.2f, k);
        break;
    case ART_HAND:
        badge(p, k_green, x, y, 50, k);
        letter(p, in_hand((x - 2) / 24, y / 24) * 24, (y + 31) / 60, 3.2f, k);
        break;
    case ART_RED: badge(p, k_red, x, y, 36, k); break;
    case ART_BLUE: badge(p, k_blue, x, y, 36, k); break;
    case ART_RING:                          /* with an arrow for each way */
        band(p, x, y, 60, 9.5f, k);
        ax = fabsf(x) > fabsf(y) ? y : x;
        ay = fmaxf(fabsf(x), fabsf(y));
        {
            int across = fabsf(x) > fabsf(y);
            float lx = x + 1.4f, ly = y + 1.4f;     /* (what lies towards the light) */
            float lax = across ? ly : lx, lay = across ? (x < 0 ? -lx : lx) : (y < 0 ? -ly : ly);
            pointer(p, in_shape(k_way, 3, ax, -ay) + 1, in_shape(k_way, 3, lax, -lay) + 1, k);
        }
        break;
    case ART_KNOB: case ART_KNOB_HELD:
        badge(p, k_blue, x, y, 28, k);
        if (hypotf(x, y) < 24) {            /* its own rim is a coarse one; the eyes and the mouth are holes */
            Px face = { 0, 0, 0, 1 };
            shown(&face, x, y, 0.87f, 0);
            over(p, (Rgb){ face.r, face.g, face.b }, unit((24 - hypotf(x, y)) * k * 0.6f));
        }
        break;
    case ART_PAUSE: case ART_LOOK: case ART_SKIP: case ART_BACK:
        tile(p, which == ART_LOOK ? k_pink : which == ART_SKIP ? k_violet : k_sky, x, y, 19, 3.6f, k);
        over(p, k_yellow, unit(in_mark(which, x, y) * fminf(k, 1.6f) + 0.5f));      /* (its edge is soft, as theirs) */
        break;
    default:
        shown(p, x, y, which < ART_DIGITS ? GOODS_DOT : DIGIT_DOT, which < ART_DIGITS ? 0.9f : 0);
    }
}

/* ---- the thread that paints ----------------------------------------------------------- */
typedef struct Art {
    int tex, w, h;                          /* what is shown (the pictures' thread's) */
    float k;
    uint8_t *px;                            /* painted, for the renderer to take (under s_lock) */
    int px_w, px_h;
    float px_k, asked;                      /* the size of px, and of the last one that was begun */
} Art;
static Art s_art[ARTS];
static host_mutex *s_lock;
static host_cond *s_change;
static float s_k;                           /* the size that is wanted */

static uint8_t *painted(int which, int n, float k)
{
    uint8_t *px = (uint8_t *)malloc((size_t)n * (size_t)n * 4), *to = px;
    int x, y;
    if (!px)
        return NULL;
    look_up(which);
    for (y = 0; y < n; y++)
        for (x = 0; x < n; x++, to += 4) {
            Px p = { 0, 0, 0, 0 };
            paint(which, ((float)x + 0.5f - (float)n / 2) / k, ((float)y + 0.5f - (float)n / 2) / k, k, &p);
            to[0] = (uint8_t)(unit(p.r) * 255 + 0.5f);
            to[1] = (uint8_t)(unit(p.g) * 255 + 0.5f);
            to[2] = (uint8_t)(unit(p.b) * 255 + 0.5f);
            to[3] = (uint8_t)(unit(p.a) * 255 + 0.5f);
        }
    return px;
}

static void *painter(void *arg)
{
    int i, n;
    (void)arg;
    host_mutex_lock(s_lock);
    for (;;) {
        float k = s_k;
        uint8_t *px;
        for (i = 0; i < ARTS && s_art[i].asked == k; i++) { }
        if (i == ARTS) {
            host_cond_wait(s_change, s_lock, 1000);
            continue;
        }
        s_art[i].asked = k;
        host_mutex_unlock(s_lock);
        n = (int)ceilf(art_size(i) * k);
        px = painted(i, n, k);
        host_mutex_lock(s_lock);
        free(s_art[i].px);
        s_art[i].px = px;
        s_art[i].px_w = s_art[i].px_h = n;
        s_art[i].px_k = k;
    }
    return NULL;
}

/* gives a painted one to the renderer */
static void take(Art *a)
{
    if (a->tex)
        rdr_texture_free(a->tex);
    a->tex = rdr_texture(a->px, a->px_w, a->px_h);
    a->w = a->px_w;
    a->h = a->px_h;
    a->k = a->px_k;
    free(a->px);
    a->px = NULL;
}

void touch_art_turn(float k)
{
    int i;
    if (!(k > 0))
        return;
    if (!s_lock) {
        s_lock = host_mutex_new();
        s_change = host_cond_new();
        s_k = k;
        host_thread_start(painter, NULL);
    }
    host_mutex_lock(s_lock);
    if (s_k != k) {
        s_k = k;
        host_cond_broadcast(s_change);
    }
    for (i = 0; i < ARTS && !s_art[i].px; i++) { }
    if (i < ARTS)
        take(&s_art[i]);
    host_mutex_unlock(s_lock);
}

int touch_art(int which, float points[2], int texels[2])
{
    Art *a;
    if (which < 0 || which >= ARTS || !s_lock)
        return 0;
    a = &s_art[which];
    if (!a->tex) {                          /* (its turn has not come, but it is to be shown now) */
        host_mutex_lock(s_lock);
        if (a->px)
            take(a);
        host_mutex_unlock(s_lock);
    }
    if (!a->tex)
        return 0;
    texels[0] = a->w;
    texels[1] = a->h;
    points[0] = (float)a->w / a->k;
    points[1] = (float)a->h / a->k;
    return a->tex;
}
