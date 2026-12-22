/* Where the race's panels stand: the console's places, moved out to the real edges of the
 * view they belong to. */
#include "panels.h"
#include "machine.h"

/*
 * WHAT IT DOES: Tells where a view ends at the right, and below.
 * HOW: An edge that was the screen's is the window's now, which is the end; another one is the last dot.
 * Entry: the view. Exit: the first dot that is no longer in it.
 */
static s32 RightEnd(const View *view) {
    return view->own_right == 319 ? view->clip_right : view->clip_right + 1;
}

static s32 LowerEnd(const View *view) {
    return view->own_bottom == 239 ? view->clip_bottom : view->clip_bottom + 1;
}

/*
 * WHAT IT DOES: Finds the view a panel is drawn in, and how far the console's reached.
 * HOW: By how many views there are. A view that was not placed yet has no edges.
 * Entry: the player, or PANEL_SCREEN; where the half width and height go. Exit: the view, NULL before it has a place.
 */
static const View *PanelView(s32 player, s32 *wide, s32 *high) {
    Race *race;
    const View *view;

    race = SceneMemory();
    *wide = 160;
    *high = 120;
    if (player == PANEL_SCREEN) {
        view = race->screen;
    } else {
        view = &race->panels[player];
        if (race->views_shown > 1) {
            *high = 52;
        }
        if (race->views_shown > 2) {
            *wide = 72;
        }
    }
    if (view->clip_right <= view->clip_left || view->clip_bottom <= view->clip_top) {
        return NULL;
    }
    return view;
}

/*
 * WHAT IT DOES: Gives a panel's place from left to right.
 * HOW: The console's place, moved by what the view reaches further at the panel's side.
 * Entry: the player, the side, the console's place, from the view's middle. Exit: the place.
 */
s16 PanelX(s32 player, s32 side, s32 x) {
    const View *view;
    s32 wide;
    s32 high;

#ifdef CONSOLE_VIEWS        /* (as in draw/views.c) */
    return x;
#endif
    view = PanelView(player, &wide, &high);
    if (view != NULL && side == PANEL_LEFT) {
        x += view->clip_left - view->center_x + wide;
    }
    if (view != NULL && side == PANEL_RIGHT) {
        x += RightEnd(view) - view->center_x - wide;
    }
    return x;
}

/*
 * WHAT IT DOES: Gives a panel's place from top to bottom.
 * HOW: As PanelX; and at the window's own edge it keeps clear of what covers that.
 * Entry: the player, the side, the console's place, from the view's middle. Exit: the place.
 */
s16 PanelY(s32 player, s32 side, s32 y) {
    const View *view;
    s32 wide;
    s32 high;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 over;
    s32 under;

#ifdef CONSOLE_VIEWS        /* (as in draw/views.c) */
    return y;
#endif
    view = PanelView(player, &wide, &high);
    MachinePictureEdges(&left, &top, &right, &bottom);
    MachinePictureHidden(&over, &under);
    if (view != NULL && side == PANEL_TOP) {
        y += view->clip_top - view->center_y + high;
        if (view->clip_top <= top) {
            y += over;
        }
    }
    if (view != NULL && side == PANEL_BOTTOM) {
        y += LowerEnd(view) - view->center_y - high;
        if (LowerEnd(view) >= bottom) {
            y -= under;
        }
    }
    return y;
}

/*
 * WHAT IT DOES: Tells how far a view reaches to its sides.
 * HOW: The further of the two; the console's when the view has no place yet.
 * Entry: the player. Exit: dots from the middle.
 */
s32 PanelHalfWide(s32 player) {
    const View *view;
    s32 wide;
    s32 high;
    s32 left;
    s32 right;

    view = PanelView(player, &wide, &high);
    if (view == NULL) {
        return wide;
    }
    left = view->center_x - view->clip_left;
    right = RightEnd(view) - view->center_x;
    return left > right ? left : right;
}

/*
 * WHAT IT DOES: Tells how far a view reaches up and down.
 * HOW: As PanelHalfWide.
 * Entry: the player. Exit: dots from the middle.
 */
s32 PanelHalfHigh(s32 player) {
    const View *view;
    s32 wide;
    s32 high;
    s32 top;
    s32 bottom;

    view = PanelView(player, &wide, &high);
    if (view == NULL) {
        return high;
    }
    top = view->center_y - view->clip_top;
    bottom = LowerEnd(view) - view->center_y;
    return top > bottom ? top : bottom;
}

/*
 * WHAT IT DOES: Tells how far a banner that slides over a view is from its place.
 * HOW: One less the sine of its turn: 0 at a quarter turn, 409 dots at the ends. That is out of sight in any view up to
 *   320 dots from the middle to its side; a wider one stretches the way.
 * Entry: the player, the banner's turn. Exit: dots, not below 0.
 */
s32 PanelSlide(s32 player, s32 turn) {
    s32 way;
    s32 half;

    way = (0x2000 - Sine(turn)) / 20;
    half = PanelHalfWide(player);
    if (half > 320) {
        way = way * half / 320;
    }
    return way;
}
