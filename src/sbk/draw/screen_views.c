/* The four views the screen can be split into: where each lies, its viewport
 * and its two perspectives. */
#include "sbk.h"

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240

typedef struct View {
    /* 0x00 */ s8 active;
    /* 0x01 */ u8 visible;   /* some of it lies on the screen */
    /* 0x02 */ u8 clear_depth;
    /* 0x03 */ u8 clear_colour; /* with the colour that follows */
    /* 0x04 */ u8 red;
    /* 0x05 */ u8 green;
    /* 0x06 */ u8 blue;
    /* 0x07 */ u8 pad07;
    /* 0x08 */ s16 fade; /* how black it is, 0 to 255 */
    /* 0x0A */ s16 pad0A[3];
    /* 0x10 */ s16 vscale[4]; /* the machine's viewport */
    /* 0x18 */ s16 vtrans[4];
    /* 0x20 */ u16 near_norm;
    /* 0x22 */ u16 far_norm;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ Mtx near_view; /* the perspective of the scene */
    /* 0x68 */ Mtx far_view;  /* the same, seeing farther */
    /* 0xA8 */ s16 left;      /* the part of the screen it may draw on */
    /* 0xAA */ s16 top;
    /* 0xAC */ s16 right;
    /* 0xAE */ s16 bottom;
} View; /* 0xB0 */

View views[4];

void guPerspective(Mtx *m, u16 *norm, f32 fov, f32 aspect, f32 near, f32 far, f32 scale);

/*
 * @routine 800704F0 ViewsReset
 * WHAT IT DOES: Turns all four views off and gives them their first values.
 * HOW: The viewport's depth part is the full range: 0x1FF wide around 0x1FF.
 * Entry: nothing. Exit: nothing.
 */
void ViewsReset(void) {
    s32 i;

    for (i = 0; i < 4; i++) {
        views[i].active = 0;
        views[i].visible = 0;
        views[i].clear_depth = 0;
        views[i].clear_colour = 0;
        views[i].red = 0;
        views[i].green = 0;
        views[i].blue = 0;
        views[i].fade = 0;
        views[i].vscale[2] = 0x1FF;
        views[i].vscale[3] = 0;
        views[i].vtrans[2] = 0x1FF;
        views[i].vtrans[3] = 0;
    }
}

/*
 * @routine 80070614 ViewClose
 * WHAT IT DOES: Turns one view off and gives it its first values.
 * HOW: As ViewsReset, for one.
 * Entry: the view's number. Exit: nothing.
 */
void ViewClose(s32 number) {
    View *v;

    v = &views[number];
    v->active = 0;
    v->visible = 0;
    v->clear_depth = 0;
    v->clear_colour = 0;
    v->red = 0;
    v->green = 0;
    v->blue = 0;
    v->fade = 0;
    v->vscale[2] = 0x1FF;
    v->vscale[3] = 0;
    v->vtrans[2] = 0x1FF;
    v->vtrans[3] = 0;
}

/*
 * @routine 8007066C ViewOpen
 * WHAT IT DOES: Opens a view that sees 2800 far, as most courses are shown.
 * HOW: Centre and size become the machine's viewport, in quarter pixels, and
 *   the edges to draw between, cut to the screen. The edges are written over
 *   themselves once on the way. A view that lies outside is marked not visible.
 *   The scene is seen from 10 to 2800, what lies behind it to 15000.
 * Entry: the view's number; its centre; the width and height it may draw on;
 *   the width and height of the viewport; their ratio.
 *   Exit: nothing.
 */
void ViewOpen(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect) {
    views[number].active = 1;
    views[number].vtrans[0] = x * 4;
    views[number].vtrans[1] = y * 4;
    views[number].vscale[0] = port_width * 2;
    views[number].vscale[1] = port_height * 2;
    views[number].left = x - width / 2;
    views[number].top = y - height / 2;
    views[number].right = x + width / 2;
    views[number].bottom = y + height / 2;
    views[number].left = views[number].left;
    views[number].top = views[number].top;
    views[number].right = views[number].right;
    views[number].bottom = views[number].bottom;
    views[number].visible = 1;
    if (views[number].right < 0) {
        views[number].visible = 0;
    }
    if (views[number].bottom < 0) {
        views[number].visible = 0;
    }
    if (views[number].left >= SCREEN_WIDTH) {
        views[number].visible = 0;
    }
    if (views[number].top >= SCREEN_HEIGHT) {
        views[number].visible = 0;
    }
    if (views[number].left < 0) {
        views[number].left = 0;
    }
    if (views[number].top < 0) {
        views[number].top = 0;
    }
    if (views[number].right >= SCREEN_WIDTH) {
        views[number].right = SCREEN_WIDTH - 1;
    }
    if (views[number].bottom >= SCREEN_HEIGHT) {
        views[number].bottom = SCREEN_HEIGHT - 1;
    }
    guPerspective(&views[number].near_view, &views[number].near_norm, 70.0f, aspect, 10.0f, 2800.0f, 0.5f);
    guPerspective(&views[number].far_view, &views[number].far_norm, 70.0f, aspect, 10.0f, 15000.0f, 0.5f);
}

/*
 * @routine 80070860 ViewOpenWithAngle
 * WHAT IT DOES: Opens a view with its own angle and distance.
 * HOW: As ViewOpen, the angle and the first distance from the caller.
 * Entry: the view's number; its centre; the width and height it may draw on;
 *   the width and height of the viewport; their ratio; the angle in
 *   degrees; how far it sees.
 *   Exit: nothing.
 */
void ViewOpenWithAngle(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect, s16 fov, s32 far) {
    views[number].active = 1;
    views[number].vtrans[0] = x * 4;
    views[number].vtrans[1] = y * 4;
    views[number].vscale[0] = port_width * 2;
    views[number].vscale[1] = port_height * 2;
    views[number].left = x - width / 2;
    views[number].top = y - height / 2;
    views[number].right = x + width / 2;
    views[number].bottom = y + height / 2;
    views[number].left = views[number].left;
    views[number].top = views[number].top;
    views[number].right = views[number].right;
    views[number].bottom = views[number].bottom;
    views[number].visible = 1;
    if (views[number].right < 0) {
        views[number].visible = 0;
    }
    if (views[number].bottom < 0) {
        views[number].visible = 0;
    }
    if (views[number].left >= SCREEN_WIDTH) {
        views[number].visible = 0;
    }
    if (views[number].top >= SCREEN_HEIGHT) {
        views[number].visible = 0;
    }
    if (views[number].left < 0) {
        views[number].left = 0;
    }
    if (views[number].top < 0) {
        views[number].top = 0;
    }
    if (views[number].right >= SCREEN_WIDTH) {
        views[number].right = SCREEN_WIDTH - 1;
    }
    if (views[number].bottom >= SCREEN_HEIGHT) {
        views[number].bottom = SCREEN_HEIGHT - 1;
    }
    guPerspective(&views[number].near_view, &views[number].near_norm, fov, aspect, 10.0f, far, 0.5f);
    guPerspective(&views[number].far_view, &views[number].far_norm, fov, aspect, 10.0f, 15000.0f, 0.5f);
}

/*
 * @routine 80070A70 ViewOpenNear
 * WHAT IT DOES: Opens a view that sees 1000 far, for the seventh course.
 * HOW: As ViewOpen with 1000 for 2800.
 * Entry: the view's number; its centre; the width and height it may draw on;
 *   the width and height of the viewport; their ratio.
 *   Exit: nothing.
 */
void ViewOpenNear(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect) {
    views[number].active = 1;
    views[number].vtrans[0] = x * 4;
    views[number].vtrans[1] = y * 4;
    views[number].vscale[0] = port_width * 2;
    views[number].vscale[1] = port_height * 2;
    views[number].left = x - width / 2;
    views[number].top = y - height / 2;
    views[number].right = x + width / 2;
    views[number].bottom = y + height / 2;
    views[number].left = views[number].left;
    views[number].top = views[number].top;
    views[number].right = views[number].right;
    views[number].bottom = views[number].bottom;
    views[number].visible = 1;
    if (views[number].right < 0) {
        views[number].visible = 0;
    }
    if (views[number].bottom < 0) {
        views[number].visible = 0;
    }
    if (views[number].left >= SCREEN_WIDTH) {
        views[number].visible = 0;
    }
    if (views[number].top >= SCREEN_HEIGHT) {
        views[number].visible = 0;
    }
    if (views[number].left < 0) {
        views[number].left = 0;
    }
    if (views[number].top < 0) {
        views[number].top = 0;
    }
    if (views[number].right >= SCREEN_WIDTH) {
        views[number].right = SCREEN_WIDTH - 1;
    }
    if (views[number].bottom >= SCREEN_HEIGHT) {
        views[number].bottom = SCREEN_HEIGHT - 1;
    }
    guPerspective(&views[number].near_view, &views[number].near_norm, 70.0f, aspect, 10.0f, 1000.0f, 0.5f);
    guPerspective(&views[number].far_view, &views[number].far_norm, 70.0f, aspect, 10.0f, 15000.0f, 0.5f);
}

/*
 * @routine 80070C64 ViewOpenFar
 * WHAT IT DOES: Opens a view that sees 10000 far, for the screens outside a race.
 * HOW: As ViewOpen with 10000 for 2800.
 * Entry: the view's number; its centre; the width and height it may draw on;
 *   the width and height of the viewport; their ratio.
 *   Exit: nothing.
 */
void ViewOpenFar(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect) {
    views[number].active = 1;
    views[number].vtrans[0] = x * 4;
    views[number].vtrans[1] = y * 4;
    views[number].vscale[0] = port_width * 2;
    views[number].vscale[1] = port_height * 2;
    views[number].left = x - width / 2;
    views[number].top = y - height / 2;
    views[number].right = x + width / 2;
    views[number].bottom = y + height / 2;
    views[number].left = views[number].left;
    views[number].top = views[number].top;
    views[number].right = views[number].right;
    views[number].bottom = views[number].bottom;
    views[number].visible = 1;
    if (views[number].right < 0) {
        views[number].visible = 0;
    }
    if (views[number].bottom < 0) {
        views[number].visible = 0;
    }
    if (views[number].left >= SCREEN_WIDTH) {
        views[number].visible = 0;
    }
    if (views[number].top >= SCREEN_HEIGHT) {
        views[number].visible = 0;
    }
    if (views[number].left < 0) {
        views[number].left = 0;
    }
    if (views[number].top < 0) {
        views[number].top = 0;
    }
    if (views[number].right >= SCREEN_WIDTH) {
        views[number].right = SCREEN_WIDTH - 1;
    }
    if (views[number].bottom >= SCREEN_HEIGHT) {
        views[number].bottom = SCREEN_HEIGHT - 1;
    }
    guPerspective(&views[number].near_view, &views[number].near_norm, 70.0f, aspect, 10.0f, 10000.0f, 0.5f);
    guPerspective(&views[number].far_view, &views[number].far_norm, 70.0f, aspect, 10.0f, 15000.0f, 0.5f);
}

/*
 * @routine 80070E58 ViewSetColor
 * WHAT IT DOES: Has a view cleared with a colour. Nothing is known to reach it.
 * HOW: Sets clear_colour and the three bytes after it.
 * Entry: the view's number, the colour. Exit: nothing.
 */
void ViewSetColor(s32 number, s32 red, s32 green, s32 blue) {
    views[number].clear_colour = 1;
    views[number].red = red;
    views[number].green = green;
    views[number].blue = blue;
}

/*
 * @routine 80070E90 ViewMark
 * WHAT IT DOES: Has the depth of a view cleared before it is drawn.
 * HOW: Sets clear_depth.
 * Entry: the view's number. Exit: nothing.
 */
void ViewMark(s32 number) {
    views[number].clear_depth = 1;
}
