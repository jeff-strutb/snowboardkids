/* screen.c: the window's shape for the game (ScreenLeft and the others in gbi.h,
 * MachinePictureEdges in machine.h).
 *
 * The console's 320 by 240 dots stand in the middle of the window, as large as they fit. A
 * window of another shape shows more to the sides or above and below. The thread that draws
 * says what size the window has; the game takes it over between two ticks, so that a tick
 * and the list it makes have one shape from end to end. */
#include <math.h>
#include <stdatomic.h>
#include <stdint.h>
#include <string.h>
#include "gbi.h"
#include "machine.h"
#include "screen.h"

#define PI 3.14159265358979323846

static _Atomic uint64_t s_window;           /* width << 32 | height, pixels; 0: not known yet */
static _Atomic uint64_t s_covers;           /* what of it is hidden: top << 32 | bottom, pixels */
static int s_hidden[2];                     /* the same in dots, for the running tick */
static uint64_t s_taken;                    /* the one the running tick goes by */
static float s_seen[4] = { 0, 0, SCREEN_W, SCREEN_H };
static float s_running[4] = { 0, 0, SCREEN_W, SCREEN_H };
static int s_started;

void screen_seen(int w, int h, float seen[4])
{
    float k, across, down;
    seen[0] = seen[1] = 0;
    seen[2] = SCREEN_W;
    seen[3] = SCREEN_H;
    if (w <= 0 || h <= 0)
        return;
    k = fminf((float)w / SCREEN_W, (float)h / SCREEN_H);
    across = (float)w / k;
    down = (float)h / k;
    if (across - SCREEN_W < 0.5f && down - SCREEN_H < 0.5f)
        return;                             /* 4 by 3, but for a rounded pixel */
    seen[0] = (SCREEN_W - across) / 2;
    seen[1] = (SCREEN_H - down) / 2;
    seen[2] = seen[0] + across;
    seen[3] = seen[1] + down;
}

void screen_window(int w, int h)
{
    if (w > 0 && h > 0)
        atomic_store(&s_window, (uint64_t)(uint32_t)w << 32 | (uint32_t)h);
}

void screen_hidden(int top, int bottom)
{
    atomic_store(&s_covers, (uint64_t)(uint32_t)top << 32 | (uint32_t)bottom);
}

void screen_tick(void)
{
    uint64_t now = atomic_load(&s_window), covers = atomic_load(&s_covers);
    int w = (int)(now >> 32), h = (int)(uint32_t)now;
    if (now != s_taken) {
        s_taken = now;
        screen_seen((int)(now >> 32), (int)(uint32_t)now, s_seen);
    }
    s_hidden[0] = s_hidden[1] = 0;
    if (h > w && w > 0) {
        float dots = (s_seen[2] - s_seen[0]) / (float)w;
        s_hidden[0] = (int)ceilf((float)(covers >> 32) * dots);
        s_hidden[1] = (int)ceilf((float)(uint32_t)covers * dots);
    }
    memcpy(s_running, s_seen, sizeof s_running);
    s_started = 1;
}

/* (the first tick has none before it to take the size over) */
static const float *running(void)
{
    if (!s_started)
        screen_tick();
    return s_running;
}

void screen_ticks_own(float seen[4])
{
    running();
    memcpy(seen, s_seen, sizeof s_seen);
}

float ScreenLeft(void)   { return running()[0]; }
float ScreenTop(void)    { return running()[1]; }
float ScreenRight(void)  { return running()[2]; }
float ScreenBottom(void) { return running()[3]; }

void ScreenRunning(const float edges[4])
{
    running();
    memcpy(s_running, edges ? edges : s_seen, sizeof s_running);
}

void ScreenShare(const float own[4], float edges[4], float *wide, float *tall)
{
    int i;
    running();
    *wide = (s_seen[2] - s_seen[0]) / SCREEN_W;
    *tall = (s_seen[3] - s_seen[1]) / SCREEN_H;
    for (i = 0; i < 4; i++)
        edges[i] = s_seen[i & 1] + own[i] * (i & 1 ? *tall : *wide);
}

void ScreenOpenLens(float *fov, float *aspect, float wide, float tall)
{
    *fov = (float)(2 * atan(tall * tan(*fov * PI / 360)) * 180 / PI);
    *aspect *= wide / tall;
}

void MachinePictureEdges(s32 *left, s32 *top, s32 *right, s32 *bottom)
{
    running();
    *left = (s32)floorf(s_seen[0]);
    *top = (s32)floorf(s_seen[1]);
    *right = (s32)ceilf(s_seen[2]);
    *bottom = (s32)ceilf(s_seen[3]);
}

void MachinePictureShape(float seen[4])
{
    screen_ticks_own(seen);
}

void MachinePictureHidden(s32 *top, s32 *bottom)
{
    running();
    *top = s_hidden[0];
    *bottom = s_hidden[1];
}
