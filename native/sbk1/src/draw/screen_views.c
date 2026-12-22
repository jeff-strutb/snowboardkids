/* The four views the screen can be split into: where each lies, its viewport
 * and its two perspectives. */
#include "sbk.h"

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240

#define ANGLE 70.0f             /* how much is seen from top to bottom, in degrees */
#define NEAREST 10.0f
#define FARTHEST 15000.0f       /* what lies behind the scene */

View views[4];

/*
 * @routine 800704F0 ViewsReset
 * WHAT IT DOES: Turns all four views off and gives them their first values.
 * HOW: ViewClose for each.
 * Entry: nothing. Exit: nothing.
 */
void ViewsReset(void) {
    s32 i;

    for (i = 0; i < 4; i++) ViewClose(i);
}

/*
 * @routine 80070614 ViewClose
 * WHAT IT DOES: Turns one view off and gives it its first values.
 * HOW: The viewport's depth part is the full range: 0x1FF wide around 0x1FF.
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
    v->viewport.vp.vscale[2] = 0x1FF;
    v->viewport.vp.vscale[3] = 0;
    v->viewport.vp.vtrans[2] = 0x1FF;
    v->viewport.vp.vtrans[3] = 0;
}

/*
 * WHAT IT DOES: Sets where a view lies, and turns it on.
 * HOW: Centre and size become the viewport, in quarter pixels, and the edges to draw
 *   between, cut to the screen. A view that lies outside is marked not visible.
 * Entry: as ViewOpen, without the ratio. Exit: nothing.
 */
static void ViewPlace(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height) {
    View *v;

    v = &views[number];
    v->active = 1;
    v->viewport.vp.vtrans[0] = x * 4;
    v->viewport.vp.vtrans[1] = y * 4;
    v->viewport.vp.vscale[0] = port_width * 2;
    v->viewport.vp.vscale[1] = port_height * 2;
    v->left = x - width / 2;
    v->top = y - height / 2;
    v->right = x + width / 2;
    v->bottom = y + height / 2;
    v->visible = 1;
    if (v->right < 0 || v->bottom < 0 || v->left >= SCREEN_WIDTH || v->top >= SCREEN_HEIGHT) {
        v->visible = 0;
    }
    if (v->left < 0) {
        v->left = 0;
    }
    if (v->top < 0) {
        v->top = 0;
    }
    if (v->right >= SCREEN_WIDTH) {
        v->right = SCREEN_WIDTH - 1;
    }
    if (v->bottom >= SCREEN_HEIGHT) {
        v->bottom = SCREEN_HEIGHT - 1;
    }
}

/*
 * WHAT IT DOES: Sets a view's two perspectives.
 * Entry: the view's number; the angle in degrees; its width over its height; how far
 *   its scene is seen. Exit: nothing.
 */
static void ViewSee(s32 number, f32 angle, f32 aspect, f32 far) {
    PerspectiveMake(&views[number].near_view, angle, aspect, NEAREST, far, 0.5f);
    PerspectiveMake(&views[number].far_view, angle, aspect, NEAREST, FARTHEST, 0.5f);
}

/*
 * @routine 8007066C ViewOpen
 * WHAT IT DOES: Opens a view that sees 2800 far, as most courses are shown.
 * HOW: The scene is seen from 10 to 2800, what lies behind it to 15000.
 * Entry: the view's number; its centre; the width and height it may draw on;
 *   the width and height of the viewport; their ratio.
 *   Exit: nothing.
 */
void ViewOpen(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect) {
    ViewPlace(number, x, y, width, height, port_width, port_height);
    ViewSee(number, ANGLE, aspect, 2800.0f);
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
    ViewPlace(number, x, y, width, height, port_width, port_height);
    ViewSee(number, fov, aspect, far);
}

/*
 * @routine 80070A70 ViewOpenNear
 * WHAT IT DOES: Opens a view that sees 1000 far, for the seventh course.
 * HOW: As ViewOpen with 1000 for 2800.
 * Entry: as ViewOpen. Exit: nothing.
 */
void ViewOpenNear(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect) {
    ViewPlace(number, x, y, width, height, port_width, port_height);
    ViewSee(number, ANGLE, aspect, 1000.0f);
}

/*
 * @routine 80070C64 ViewOpenFar
 * WHAT IT DOES: Opens a view that sees 10000 far, for the screens outside a race.
 * HOW: As ViewOpen with 10000 for 2800.
 * Entry: as ViewOpen. Exit: nothing.
 */
void ViewOpenFar(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect) {
    ViewPlace(number, x, y, width, height, port_width, port_height);
    ViewSee(number, ANGLE, aspect, 10000.0f);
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
