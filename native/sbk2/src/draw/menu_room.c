/* The menus on a screen that is touched. Their lines are 16 to 26 of the console's dots high, a third to a half of a
 * finger on a telephone. There such a menu is drawn as large as its lines need to be, as far as the screen has room for
 * it, and its lines stand farther apart where that is not enough.
 *
 * A menu only says where it begins and ends (MenuRoomBegin, MenuRoomEnd). It draws and names what there is to tap in the
 * console's places; the drawer (gxZoom) and TapName put both where they go. Where nothing is touched all of it stays as
 * it is. */
#include "sbk2.h"
#include "machine.h"
#include "menu.h"

enum {
    ONE = 256,                  /* as large as it is */
    GAP = 8,
    MIDDLE_X = 160,             /* menus count from the screen's middle, the drawer from its corner */
    MIDDLE_Y = 120,
    FREE = -1000                /* nothing is in the way above */
};

typedef struct MenuBox {
    s16 x, y, w, h;             /* from the middle of the screen */
    s16 pitch;                  /* from line to line */
    s16 rows;                   /* not 0: they may also stand farther apart, the first at the box's top */
    s16 most;                   /* how large at most */
    s16 top;                    /* what is above this stays free */
} MenuBox;

typedef struct Zoom {
    s32 k;                      /* 0: nothing changes */
    s32 x, y, to_x, to_y;
    s32 rows, top, pitch, by_y;
} Zoom;

static const MenuBox menu_boxes[MENU_ROOMS] = {
    { 0, 0, 0, 0, 1, 0, 0, 0 },
    { -56, 38, 113, 48, 16, 3, 400, 12 },               /* MENU_TITLE */
    { -56, 38, 113, 64, 16, 4, 400, 8 },                /* MENU_TITLE_FOUR */
    { -72, 85, 144, 28, 16, 0, ONE, FREE },             /* MENU_RIGHTS */
    { -104, -56, 208, 112, 24, 0, 512, FREE },          /* MENU_QUESTION */
    { -136, -40, 280, 150, 32, 0, 512, FREE },          /* MENU_OPTIONS */
    { -112, -108, 224, 218, 26, 0, 512, FREE },         /* MENU_NET */
    { -75, -42, 150, 100, 20, 0, 512, -84 },            /* MENU_PAUSE */
    { -72, -40, 144, 80, 24, 0, 512, FREE }             /* MENU_RACE_PAUSE */
};

static u8 menu_now;             /* what is being said */
static u8 title_now = MENU_TITLE;       /* which of the two the title's is */

static Zoom pieces[MENU_PIECES];        /* what a menu has put elsewhere itself (MenuPieceBegin) */

static s32 Least(s32 a, s32 b) {
    return a < b ? a : b;
}

static s32 Most(s32 a, s32 b) {
    return a > b ? a : b;
}

/*
 * WHAT IT DOES: Where a menu goes: it stays about where it is, and moves in from the edges.
 * HOW: The two lines about the title's rights go below its choices, or, on the side, to the lower left corner.
 * Entry: the menu, where to. Exit: zoom, its k 0 where nothing changes.
 */
static void ZoomFind(s32 menu, Zoom *zoom) {
    const MenuBox *box = &menu_boxes[menu];
    Zoom title;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 corner;
    s32 finger;
    s32 w;
    s32 h;

    if (menu >= MENU_ROOMS) {
        *zoom = pieces[menu - MENU_ROOMS];
        return;
    }
    memset(zoom, 0, sizeof(*zoom));
    finger = menu != MENU_NONE ? MachineTapRoom(&left, &top, &right, &bottom, &corner) : 0;
    if (finger == 0) {
        return;
    }
    zoom->x = box->x;
    zoom->y = box->y;
    if (menu == MENU_RIGHTS) {
        ZoomFind(title_now, &title);
        if (title.k == 0) {
            return;
        }
        zoom->k = ONE;
        zoom->to_x = box->x;
        zoom->to_y = title.to_y + title.k * menu_boxes[title_now].h / ONE + (title.rows - 1) * title.by_y + GAP;
        if (zoom->to_y + box->h > bottom) {
            zoom->k = Least(ONE, (title.to_x - left - 4) * ONE / box->w);
            zoom->to_x = left;
            zoom->to_y = bottom - box->h * zoom->k / ONE;
        }
        return;
    }
    top = Most(top, box->top);
    zoom->k = Least(Least(finger * ONE / box->pitch, box->most), Least((right - left) * ONE / box->w, (bottom - top) * ONE / box->h));
    if (zoom->k <= ONE + 8) {
        zoom->k = 0;
        return;
    }
    if (box->rows > 1) {
        zoom->rows = box->rows;
        zoom->top = box->y;
        zoom->pitch = box->pitch;
        zoom->by_y = Most(0, Least(finger - box->pitch * zoom->k / ONE, (bottom - top - box->h * zoom->k / ONE) / (box->rows - 1)));
    }
    w = box->w * zoom->k / ONE;
    h = box->h * zoom->k / ONE + (box->rows > 1 ? (box->rows - 1) * zoom->by_y : 0);
    zoom->to_x = Most(left, Least(right - w, box->x + (box->w - w) / 2));
    zoom->to_y = Most(top, Least(bottom - h, menu == title_now ? box->y : box->y + (box->h - h) / 2));     /* (below the riders) */
}

/*
 * WHAT IT DOES: What is had drawn and named to tap from here on is this menu's.
 * Entry: one of MENU_. Exit: nothing.
 */
void MenuRoomBegin(s32 menu) {
    menu_now = menu;
    if (menu == MENU_TITLE || menu == MENU_TITLE_FOUR) {
        title_now = menu;
    }
}

/*
 * WHAT IT DOES: And here it ends.
 */
void MenuRoomEnd(void) {
    menu_now = MENU_NONE;
}

/*
 * WHAT IT DOES: Whose is what is had drawn now (DrawAdd).
 */
s32 MenuRoomNow(void) {
    return menu_now;
}

/*
 * WHAT IT DOES: Tells the drawer, before and after something of a menu is drawn.
 * Entry: the menu it is of; 1 before, 0 after. Exit: nothing.
 */
void MenuRoomDraw(s32 menu, s32 before) {
    Zoom zoom;

    if (menu == MENU_NONE) {
        return;
    }
    ZoomFind(menu, &zoom);
    if (zoom.k == 0) {
        return;
    }
    gxZoom(draw_list_end++, before, zoom.k, zoom.x + MIDDLE_X, zoom.y + MIDDLE_Y, zoom.to_x + MIDDLE_X, zoom.to_y + MIDDLE_Y);
    if (before && zoom.rows > 1) {
        gxZoomRows(draw_list_end++, zoom.rows, zoom.top + MIDDLE_Y, zoom.pitch, 0, zoom.by_y);
    }
}

/*
 * WHAT IT DOES: Where a place of the menu that is being said is on the screen.
 * HOW: As the drawer does it (zoomed, platform/gfx/drawer.c), with all of the line's height.
 * Entry: the place as the menu has it. Exit: as it is drawn.
 */
void MenuRoomPlace(s32 *x, s32 *y, s32 *width, s32 *height) {
    Zoom zoom;
    s32 row = 0;

    ZoomFind(menu_now, &zoom);
    if (zoom.k == 0) {
        return;
    }
    if (zoom.rows > 1) {
        row = Most(0, Least(zoom.rows - 1, (*y + *height / 2 - zoom.top) / zoom.pitch));
    }
    *x = zoom.to_x + (*x - zoom.x) * zoom.k / ONE;
    *y = zoom.to_y + (*y - zoom.y) * zoom.k / ONE + row * zoom.by_y - zoom.by_y / 2;
    *width = *width * zoom.k / ONE;
    *height = *height * zoom.k / ONE + zoom.by_y;
}

/*
 * WHAT IT DOES: What is had drawn and named to tap from here on is drawn so large, and elsewhere: for a menu that lays
 *   itself out for fingers (net_lobby.c). MenuRoomEnd ends it.
 * Entry: which piece it is, 0 to MENU_PIECES - 1, for it is only drawn later; a place as the menu has it, how large (256: as
 *   it is), where that place goes. Exit: nothing.
 */
void MenuPieceBegin(s32 piece, s32 x, s32 y, s32 k, s32 to_x, s32 to_y) {
    Zoom *zoom = &pieces[piece];

    memset(zoom, 0, sizeof(*zoom));
    zoom->k = k;
    zoom->x = x;
    zoom->y = y;
    zoom->to_x = to_x;
    zoom->to_y = to_y;
    menu_now = MENU_ROOMS + piece;
}
