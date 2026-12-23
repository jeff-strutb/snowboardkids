/* The menus on a screen that is touched. Their lines are 16 to 28 of the console's pixels high,
 * a third to a half of a finger on a telephone. There each menu is drawn as large as its lines need
 * to be, as far as the screen has room for it, and parts of it that stood close together go to
 * where the room is: beside the list when the telephone lies on its side, above it upright.
 *
 * Nothing of this is in the menus themselves. They draw and tell what there is to tap in the
 * console's places; the drawer (gxZoom) and MachineTap put both where they go, by whose routine
 * is drawing (menu_draws). Where nothing is touched all of it stays as it is. */
#define SBK_RAW_NAMES
#include "sbk.h"
#include "frame.h"
#include "menu.h"

#define ONE 256                 /* as large as it is */
#define MIDDLE_X 160            /* menus count from the screen's middle, the drawer from its corner */
#define MIDDLE_Y 120
#define GAP 10                  /* between two parts */
#define SMALLEST 200            /* a picture beside a list may shrink so far */
#define PICTURE_MOST 384
#define HELP_MOST 336
#define LINE_MOST 448
#define DETAIL_MOST 384
#define DRAWER_GAP 4
#define PAIR_HALF 140           /* as wide as a player's panel */
#define BESIDE_RIGHT (-10)      /* so far to the right goes a list beside a board */

typedef struct Box {
    s16 x, y, w, h;             /* from the middle of the screen */
} Box;

/* a list with a picture beside it, and what is written about its lines */
typedef struct ListMenu {
    Box list, help, picture;    /* (no help: 0 wide) */
    s16 pitch;                  /* from line to line */
    s16 first;                  /* the first one's top */
} ListMenu;

/* a window, or lines without one */
typedef struct WindowMenu {
    Box box;
    s16 pitch;
    u8 rows;                    /* not 0: they may also stand farther apart, the first at the box's top */
    s16 most;                   /* how large at most */
    s16 top;                    /* what is above this stays free */
} WindowMenu;

typedef struct Zoom {
    s32 k;                      /* 0: nothing changes */
    s32 x, y, to_x, to_y;
    s32 rows, top, pitch, by_x, by_y;
} Zoom;

typedef struct Room {
    s32 left, top, right, bottom;
    s32 corner;                 /* the arrow back's, at the upper left */
    s32 finger;                 /* how high a line is to be, 0: nothing is touched */
} Room;

enum {
    LIST, HELP, PICTURE,        /* of a list_menus entry */
    DETAIL,                     /* what is told about the one chosen, below its name */
    DRAWER,                     /* its two answers */
    WINDOW,                     /* of window_menus */
    PAIR,                       /* and its two lines beside each other */
    RIGHTS,
    BOARDS, BOARD_HELP,         /* beside the board that turns, which stays where it is */
    COLORS
};

enum { LIST_MODES, LIST_SKILLS, LIST_COURSES, LIST_SHOP };

static const ListMenu list_menus[] = {
    { { -124, -96, 96, 96 }, { -136, 8, 120, 88 }, { -12, -92, 152, 188 }, 20, -96 },
    { { -124, -88, 96, 88 }, { -136, 8, 120, 88 }, { -12, -92, 152, 188 }, 24, -88 },
    { { -140, -96, 120, 176 }, { 0, 0, 0, 0 }, { -12, -92, 152, 188 }, 24, -88 },
    { { -124, -80, 96, 72 }, { -136, 8, 120, 88 }, { -12, -92, 152, 188 }, 28, -80 }
};

#define FREE (-1000)            /* nothing is in the way above */

enum { AT_TITLE, AT_THREE, AT_SETTINGS, AT_SETTINGS_WINDOW, AT_FACES, AT_LAPS, AT_DRAWER, AT_SAVE, AT_ASK, AT_PAK, AT_LESSON, AT_NET, AT_PAUSE, AT_SURE };
static const WindowMenu window_menus[] = {
    { { -52, 16, 104, 64 }, 16, 4, 400, -14 },
    { { -48, -32, 96, 64 }, 24, 3, 512, FREE },
    { { -120, -16, 240, 104 }, 24, 4, 512, -23 },
    { { -132, -100, 268, 72 }, 64, 0, 256, FREE },
    { { -112, -32, 224, 72 }, 32, 0, 512, FREE },
    { { -64, -48, 128, 64 }, 24, 0, 352, FREE },
    { { -116, 63, 80, 32 }, 16, 2, 512, FREE },
    { { -40, 28, 80, 32 }, 16, 2, 512, 26 },
    { { -116, -32, 232, 56 }, 16, 0, 352, FREE },
    { { -112, -36, 80, 32 }, 16, 2, 512, -40 },
    { { -48, -48, 96, 80 }, 16, 0, 512, FREE },
    { { -112, -100, 224, 160 }, 32, 0, 352, FREE },
    { { -40, -20, 80, 66 }, 14, 0, 640, FREE },
    { { -84, -32, 160, 64 }, 16, 0, 512, FREE }
};
static const Box title_rights = { -72, 79, 144, 28 };

static const Box detail_box = { -138, -80, 126, 144 };
static const Box board_help_box = { -136, 8, 120, 88 };
static const Box colors_box = { -134, -92, 114, 187 };
#define COLORS_PITCH 19
#define CHARACTER_OWN_BOARDS 5  /* the rider who has only his own */

typedef void Draws(void *);

extern u8 extra_courses;        /* how many courses are open beyond the six */
extern u16 course_count;        /* how many the list has */
extern u8 skill_course_menu;    /* 1: the course menu of a skill game */
extern u8 player_count;
extern s16 frames_built;        /* counts ticks */
extern u8 has_special_board[4];

typedef struct MenuDraw {
    Draws *draw;
    u8 part, menu;
} MenuDraw;

static const MenuDraw menu_draws[] = {
    { (Draws *)ModeNamesDraw, LIST, LIST_MODES },
    { (Draws *)ModeCursorDraw, LIST, LIST_MODES },
    { (Draws *)ModeBoardDraw, HELP, LIST_MODES },
    { (Draws *)ModeTextDraw, HELP, LIST_MODES },
    { (Draws *)ModeHeadingDraw, PICTURE, LIST_MODES },
    { (Draws *)ModeMoneyDraw, PICTURE, LIST_MODES },
    { (Draws *)ModePictureRaceDraw, PICTURE, LIST_MODES },
    { (Draws *)ModePictureSkillDraw, PICTURE, LIST_MODES },
    { (Draws *)ModePictureTimeAttackDraw, PICTURE, LIST_MODES },
    { (Draws *)ModePictureShopDraw, PICTURE, LIST_MODES },
    { (Draws *)ModePictureSaveDraw, PICTURE, LIST_MODES },

    { (Draws *)SkillMenuEntriesDraw, LIST, LIST_SKILLS },
    { (Draws *)SkillMenuCursorDraw, LIST, LIST_SKILLS },
    { (Draws *)SkillMenuHelpBoxDraw, HELP, LIST_SKILLS },
    { (Draws *)SkillMenuHelpTextDraw, HELP, LIST_SKILLS },
    { (Draws *)SkillMenuTitleDraw, PICTURE, LIST_SKILLS },
    { (Draws *)SkillMenuMoneyDraw, PICTURE, LIST_SKILLS },
    { (Draws *)SkillMenuFirstPanelDraw, PICTURE, LIST_SKILLS },
    { (Draws *)SkillMenuSecondPanelDraw, PICTURE, LIST_SKILLS },
    { (Draws *)SkillMenuThirdPanelDraw, PICTURE, LIST_SKILLS },
    { (Draws *)SkillMenuBackPanelDraw, PICTURE, LIST_SKILLS },

    { (Draws *)CourseNamesDraw, LIST, LIST_COURSES },
    { (Draws *)CourseCursorDraw, LIST, LIST_COURSES },
    { (Draws *)CourseHeadingDraw, PICTURE, LIST_COURSES },
    { (Draws *)CourseFactsDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureFirstDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureSecondDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureThirdDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureFourthDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureFifthDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureSixthDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureSeventhDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureEighthDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureNinthDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureTenthDraw, PICTURE, LIST_COURSES },
    { (Draws *)CoursePictureReturnDraw, PICTURE, LIST_COURSES },

    { (Draws *)SkillCourseNamesDraw, LIST, LIST_COURSES },
    { (Draws *)SkillCourseBoardDraw, HELP, LIST_COURSES },
    { (Draws *)SkillLevelTextDraw, HELP, LIST_COURSES },
    { (Draws *)CoursePrizesDraw, DETAIL, LIST_COURSES },
    { (Draws *)CourseBoardDraw, DETAIL, LIST_COURSES },
    { (Draws *)CourseTextDraw, DETAIL, LIST_COURSES },
    { (Draws *)RecordPanelDraw, DETAIL, LIST_COURSES },
    { (Draws *)StartSignDraw, DETAIL, LIST_COURSES },
    { (Draws *)OptionDrawerDraw, DRAWER, AT_DRAWER },

    { (Draws *)BoardListDraw, BOARDS, 0 },
    { (Draws *)BoardCursorDraw, BOARDS, 0 },
    { (Draws *)BoardLevelsDraw, BOARDS, 0 },
    { (Draws *)BoardBannerDraw, BOARD_HELP, 0 },
    { (Draws *)BoardTextDraw, BOARD_HELP, 0 },
    { (Draws *)BoardStatsDraw, BOARD_HELP, 0 },
    { (Draws *)ShopColorListDraw, COLORS, 0 },

    { (Draws *)ShopMenuEntriesDraw, LIST, LIST_SHOP },
    { (Draws *)ShopMenuCursorDraw, LIST, LIST_SHOP },
    { (Draws *)ShopMenuHelpBoxDraw, HELP, LIST_SHOP },
    { (Draws *)ShopMenuWordsDraw, HELP, LIST_SHOP },
    { (Draws *)ShopMenuTitleDraw, PICTURE, LIST_SHOP },
    { (Draws *)ShopMenuRiderDraw, PICTURE, LIST_SHOP },
    { (Draws *)ShopMoneyDraw, PICTURE, LIST_SHOP },
    { (Draws *)ShopMenuFirstPanelDraw, PICTURE, LIST_SHOP },
    { (Draws *)ShopMenuMiddlePanelDraw, PICTURE, LIST_SHOP },
    { (Draws *)ShopMenuLeavePanelDraw, PICTURE, LIST_SHOP },

    { (Draws *)TitleChoicesDraw, WINDOW, AT_TITLE },
    { (Draws *)TitleMarkDraw, WINDOW, AT_TITLE },
    { (Draws *)TitleRightsDraw, RIGHTS, AT_TITLE },
    { (Draws *)ThreeChoiceDraw, WINDOW, AT_THREE },
    { (Draws *)VersusSettingsDrawWindow, WINDOW, AT_SETTINGS_WINDOW },
    { (Draws *)VersusSettingsDrawLines, WINDOW, AT_SETTINGS },
    { (Draws *)FaceRowDraw, WINDOW, AT_FACES },
    { (Draws *)RiderHandsDraw, WINDOW, AT_FACES },
    { (Draws *)LapSelectDraw, WINDOW, AT_LAPS },
    { (Draws *)RiderBoxDraw, WINDOW, AT_ASK },
    { (Draws *)ContinueWindowDraw, WINDOW, AT_ASK },
    { (Draws *)RumbleWindowDraw, WINDOW, AT_ASK },
    { (Draws *)PakAnswersDraw, PAIR, AT_PAK },
    { (Draws *)SaveWindowChoicesDraw, WINDOW, AT_SAVE },
    { (Draws *)ShopConfirmDraw, WINDOW, AT_ASK },
    { (Draws *)EraseSureDraw, WINDOW, AT_SURE },
    { (Draws *)LessonAnswersDraw, WINDOW, AT_LESSON },
    { (Draws *)NetMenuDraw, WINDOW, AT_NET },
    { (Draws *)RacePauseDraw, WINDOW, AT_PAUSE },
    { (Draws *)NetRaceWindowDraw, WINDOW, AT_PAUSE }
};

static Zoom zoom_now;           /* of what is being drawn */
static s16 shop_menu_seen;      /* the frame the shop's first menu was last drawn in: its money stands elsewhere later */
static Zoom zoom_window;        /* of the window round two answers */

static s32 Least(s32 a, s32 b) {
    return a < b ? a : b;
}

static s32 Most(s32 a, s32 b) {
    return a > b ? a : b;
}

/*
 * WHAT IT DOES: The room a menu has.
 * Entry: where to. Exit: 1 when it is for fingers.
 */
static s32 RoomFind(Room *room) {
    room->finger = MachineTapRoom(&room->left, &room->top, &room->right, &room->bottom, &room->corner);
    return room->finger != 0;
}

/*
 * WHAT IT DOES: Puts a box so large, its upper left corner at a place.
 */
static void ZoomPut(Zoom *zoom, const Box *box, s32 k, s32 x, s32 y) {
    memset(zoom, 0, sizeof(*zoom));
    zoom->k = k;
    zoom->x = box->x;
    zoom->y = box->y;
    zoom->to_x = x;
    zoom->to_y = y;
}

/*
 * WHAT IT DOES: A list that is large enough as it is, as on a tablet, only gives way to the arrow back.
 */
static void ListAside(const ListMenu *menu, s32 part, const Room *room, Zoom *zoom) {
    s32 x = room->left + room->corner;

    if (part == LIST && menu->list.x < x && menu->list.y < room->top + room->corner && x + menu->list.w <= menu->picture.x) {
        ZoomPut(zoom, &menu->list, ONE, x, menu->list.y);
    }
}

/*
 * WHAT IT DOES: Where a part of a list's menu goes.
 * HOW: On the side: what is written, under the arrow back; the list, as large as fingers need; the
 *   picture. These two give way for it. Upright: the picture, what is written and the list one
 *   below the other, the list the lowest, where the thumb is. With a screen that is large enough
 *   for the lines as they are nothing moves.
 * Entry: the menu, the part, the room, where to. Exit: zoom, its k 0 where nothing changes.
 */
static void ListLay(const ListMenu *menu, s32 part, const Room *room, Zoom *zoom) {
    s32 wide = room->right - room->left;
    s32 high = room->bottom - room->top;
    s32 k = room->finger * ONE / menu->pitch;
    s32 rows = (menu->list.y + menu->list.h - menu->first + menu->pitch / 2) / menu->pitch;
    s32 beside = menu->picture.w + (menu->help.w != 0 ? menu->help.w : 0);
    s32 gaps = menu->help.w != 0 ? 2 * GAP : GAP;
    s32 by = 0;
    s32 list_high;
    s32 other;
    s32 small;
    s32 at;

    if (k <= ONE + 8) {
        ListAside(menu, part, room, zoom);
        return;
    }
    if (high > wide) {
        k = Least(k, wide * ONE / menu->list.w);
        by = Most(room->finger - menu->pitch * k / ONE, 0);
        list_high = menu->list.h * k / ONE + (rows - 1) * by;
        small = menu->help.w != 0 ? Least(HELP_MOST, wide * ONE / menu->help.w) : 0;
        high -= room->corner;
        other = Least(PICTURE_MOST, Least(wide * ONE / menu->picture.w, (high - list_high - menu->help.h * small / ONE - gaps) * ONE / menu->picture.h));
        if (other < SMALLEST) {
            return;
        }
        at = room->top + room->corner + (high - list_high - menu->help.h * small / ONE - gaps - menu->picture.h * other / ONE) / 2;
        if (part == PICTURE) {
            ZoomPut(zoom, &menu->picture, other, (room->left + room->right - menu->picture.w * other / ONE) / 2, at);
            return;
        }
        at += menu->picture.h * other / ONE + GAP;
        if (part == HELP) {
            ZoomPut(zoom, &menu->help, small, (room->left + room->right - menu->help.w * small / ONE) / 2, at);
            return;
        }
        at += menu->help.w != 0 ? menu->help.h * small / ONE + GAP : 0;
        ZoomPut(zoom, &menu->list, k, (room->left + room->right - menu->list.w * k / ONE) / 2, at);
        zoom->rows = rows;
        zoom->top = menu->first;
        zoom->pitch = menu->pitch;
        zoom->by_y = by;
        return;
    }
    k = Least(k, high * ONE / menu->list.h);
    if (menu->help.w == 0) {
        wide -= room->corner;
    }
    k = Least(k, (wide - gaps - beside * SMALLEST / ONE) * ONE / menu->list.w);
    if (k <= ONE) {
        ListAside(menu, part, room, zoom);
        return;
    }
    other = Least(high * ONE / menu->picture.h, (wide - gaps - menu->list.w * k / ONE) * ONE / beside);
    other = Least(other, PICTURE_MOST);
    at = room->right - wide + (wide - gaps - menu->list.w * k / ONE - beside * other / ONE) / 2;
    if (menu->help.w != 0) {
        if (part == HELP) {
            ZoomPut(zoom, &menu->help, other, at, room->top + room->corner + (high - room->corner - menu->help.h * other / ONE) / 2);
            return;
        }
        at += menu->help.w * other / ONE + GAP;
    }
    if (part == LIST) {
        ZoomPut(zoom, &menu->list, k, at, (room->top + room->bottom - menu->list.h * k / ONE) / 2);
        return;
    }
    at += menu->list.w * k / ONE + GAP;
    ZoomPut(zoom, &menu->picture, other, at, (room->top + room->bottom - menu->picture.h * other / ONE) / 2);
}

/*
 * WHAT IT DOES: Where a window goes: it stays about where it is, and moves in from the edges.
 * Entry: the window, the room, where to. Exit: zoom, its k 0 where nothing changes.
 */
static void WindowLay(const WindowMenu *menu, const Room *room, Zoom *zoom) {
    const Box *box = &menu->box;
    s32 top = Most(room->top, menu->top);
    s32 k = room->finger * ONE / menu->pitch;
    s32 by = 0;
    s32 x;
    s32 y;
    s32 w;
    s32 h;

    k = Least(Least(k, menu->most), Least((room->right - room->left) * ONE / box->w, (room->bottom - top) * ONE / box->h));
    if (k <= ONE + 8) {
        return;
    }
    if (menu->rows > 1) {
        by = Least(room->finger - menu->pitch * k / ONE, (room->bottom - top - box->h * k / ONE) / (menu->rows - 1));
        by = Most(by, 0);
    }
    w = box->w * k / ONE;
    h = box->h * k / ONE + (menu->rows > 1 ? (menu->rows - 1) * by : 0);
    x = Most(room->left, Least(room->right - w, box->x + (box->w - w) / 2));
    y = Most(top, Least(room->bottom - h, menu == &window_menus[AT_TITLE] ? box->y : box->y + (box->h - h) / 2));      /* (below the logo) */
    ZoomPut(zoom, box, k, x, y);
    zoom->rows = menu->rows;
    zoom->top = box->y;
    zoom->pitch = menu->pitch;
    zoom->by_y = by;
}

/*
 * WHAT IT DOES: Two answers with something above and below them.
 */
static void PairLay(const WindowMenu *menu, const Room *room, Zoom *zoom) {
    s32 half = Least((room->right - room->left) / 2, PAIR_HALF);
    s32 k = Least(room->finger * ONE / menu->pitch, (half - 6) * ONE / menu->box.w);

    if (k <= ONE) {
        return;
    }
    ZoomPut(zoom, &menu->box, k, -half + (half - menu->box.w * k / ONE) / 2, menu->box.y);
    zoom->rows = 2;
    zoom->top = menu->box.y;
    zoom->pitch = menu->pitch;
    zoom->by_x = half;
    zoom->by_y = -(menu->pitch * k / ONE);
}

/*
 * WHAT IT DOES: The course menu as it is: the more courses are open the closer its lines are, and a
 *   skill game's has a few, with what is written about them.
 * Entry: where to. Exit: menu.
 */
static void CoursesFind(ListMenu *menu) {
    static const s8 tops[4] = { -0x50, -0x54, -0x60, -0x60 };
    static const u8 steps[4] = { 24, 22, 22, 19 };
    s32 more = Least(extra_courses, 3);

    *menu = list_menus[LIST_COURSES];
    if (skill_course_menu != 0) {
        menu->list.y = -0x58;
        menu->list.h = course_count * 24 + 16;
        menu->help = list_menus[LIST_SKILLS].help;
        return;
    }
    menu->pitch = steps[more];
    menu->first = tops[more];
    menu->list.h = menu->first + course_count * menu->pitch + 16 - menu->list.y;
}

/*
 * WHAT IT DOES: The answers below it come to the lower edge.
 */
static void DrawerLay(const Room *room, Zoom *zoom) {
    const Box *box = &window_menus[AT_DRAWER].box;
    ListMenu courses;
    Zoom picture;

    WindowLay(&window_menus[AT_DRAWER], room, zoom);
    if (zoom->k == 0) {
        return;
    }
    zoom->to_y = room->bottom - box->h * zoom->k / ONE - (zoom->rows - 1) * zoom->by_y;
    if (room->bottom - room->top > room->right - room->left) {
        zoom->to_x = (room->left + room->right - box->w * zoom->k / ONE) / 2;
        return;
    }
    CoursesFind(&courses);
    memset(&picture, 0, sizeof(picture));
    ListLay(&courses, PICTURE, room, &picture);
    if (picture.k != 0) {
        zoom->to_x = picture.to_x - GAP - box->w * zoom->k / ONE;
    }
}

/*
 * WHAT IT DOES: Where goes what is told about the course chosen: between its name and the answers, as large
 *   as there is room for; or where what is written about the list was.
 */
static void DetailLay(const ListMenu *menu, const Room *room, Zoom *zoom) {
    Zoom list;
    Zoom picture;
    Zoom drawer;
    s32 upright = room->bottom - room->top > room->right - room->left;
    s32 right = room->right;
    s32 left = room->left;
    s32 top;
    s32 bottom;
    s32 k;

    memset(&list, 0, sizeof(list));
    memset(&picture, 0, sizeof(picture));
    memset(&drawer, 0, sizeof(drawer));
    ListLay(menu, LIST, room, &list);
    ListLay(menu, PICTURE, room, &picture);
    DrawerLay(room, &drawer);
    if (list.k == 0 || drawer.k == 0) {
        return;
    }
    top = list.to_y + 16 * list.k / ONE;
    bottom = drawer.to_y - DRAWER_GAP;
    if (menu->help.w != 0) {
        top = upright ? picture.to_y + menu->picture.h * picture.k / ONE + GAP : room->top + room->corner;
        bottom = upright ? list.to_y - GAP : room->bottom;
        right = upright ? right : list.to_x - GAP;
    } else if (!upright) {
        left = list.to_x;
        right = picture.to_x - GAP;
    }
    k = Least(DETAIL_MOST, Least((right - left) * ONE / detail_box.w, (bottom - top) * ONE / detail_box.h));
    ZoomPut(zoom, &detail_box, k, upright ? (left + right - detail_box.w * k / ONE) / 2 : left, top);
}

/*
 * WHAT IT DOES: A list beside a board: upright it takes all of the height it needs, at the left edge.
 */
static void BesideLay(const Box *box, s32 pitch, const Room *room, Zoom *zoom) {
    s32 rows = (box->h + pitch / 2) / pitch;
    s32 k;
    s32 by;
    s32 h;

    if (player_count != 1 || room->bottom - room->top <= room->right - room->left) {
        return;
    }
    k = Least(room->finger * ONE / pitch, (BESIDE_RIGHT - room->left) * ONE / box->w);
    if (k < ONE) {
        return;
    }
    by = Most(room->finger - pitch * k / ONE, 0);
    h = box->h * k / ONE + (rows - 1) * by;
    ZoomPut(zoom, box, k, BESIDE_RIGHT - box->w * k / ONE, Most(room->top + room->corner, -h / 2));
    zoom->rows = rows;
    zoom->top = box->y;
    zoom->pitch = pitch;
    zoom->by_y = by;
}

/*
 * WHAT IT DOES: The boards' list (what is written about them: help), which with a special one is longer.
 */
static void BoardsLay(s32 help, const Room *room, Zoom *zoom) {
    s32 longer = has_special_board[0] != 0 && riders[0].chosen_character != CHARACTER_OWN_BOARDS;
    s32 pitch = board_list_layouts[0].pitch[longer];
    Box box = { -124, board_list_layouts[0].y[0][longer], 96, (3 + longer) * pitch + 16 };
    s32 k;

    BesideLay(&box, pitch, room, zoom);
    if (help && zoom->k != 0) {
        k = Least(HELP_MOST, (room->right - room->left) * ONE / board_help_box.w);
        ZoomPut(zoom, &board_help_box, k, (room->left + room->right - board_help_box.w * k / ONE) / 2,
                Most(zoom->to_y + box.h * zoom->k / ONE + (zoom->rows - 1) * zoom->by_y, 96) + GAP);
    }
}

/*
 * WHAT IT DOES: Where the two lines about the title's rights go, that its choices need the place of.
 * HOW: Below them, or on the side to the lower left corner.
 */
static void RightsLay(const Room *room, Zoom *zoom) {
    Zoom lines;
    s32 foot;

    memset(&lines, 0, sizeof(lines));
    WindowLay(&window_menus[AT_TITLE], room, &lines);
    if (lines.k == 0) {
        return;
    }
    foot = lines.to_y + window_menus[AT_TITLE].box.h * lines.k / ONE + (lines.rows - 1) * lines.by_y + GAP;
    if (foot + title_rights.h <= room->bottom) {
        ZoomPut(zoom, &title_rights, ONE, title_rights.x, foot);
    } else {
        foot = Least(ONE, (lines.to_x - room->left - 4) * ONE / title_rights.w);
        ZoomPut(zoom, &title_rights, foot, room->left, room->bottom - title_rights.h * foot / ONE);
    }
}

/*
 * WHAT IT DOES: Tells the drawer.
 */
static void ZoomWrite(void) {
    const Zoom *zoom = &zoom_now;

    gxZoom(gfx_next++, zoom->k != 0, zoom->k, zoom->x + MIDDLE_X, zoom->y + MIDDLE_Y, zoom->to_x + MIDDLE_X,
           zoom->to_y + MIDDLE_Y);
    if (zoom->rows > 1) {
        gxZoomRows(gfx_next++, zoom->rows, zoom->top + MIDDLE_Y, zoom->pitch, zoom->by_x, zoom->by_y);
    }
}

/*
 * WHAT IT DOES: What is told to tap from here on is on the menu that a routine draws, for a task that
 *   tells it itself.
 * Entry: the routine; NULL: it is on none any more. Exit: nothing.
 */
void MenuZoomFor(void (*draw)(void *)) {
    const MenuDraw *entry;
    const ListMenu *menu;
    ListMenu courses;
    Room room;

    memset(&zoom_now, 0, sizeof(zoom_now));
    for (entry = menu_draws; entry < menu_draws + sizeof(menu_draws) / sizeof(menu_draws[0]); entry++) {
        if (entry->draw == draw) {
            if (!RoomFind(&room)) {
                break;
            }
            if (draw == (Draws *)ShopMenuEntriesDraw) {
                shop_menu_seen = frames_built;
            } else if (draw == (Draws *)ShopMoneyDraw && (s16)(frames_built - shop_menu_seen) > 2) {
                break;
            }
            menu = &list_menus[entry->menu];
            if (entry->part <= DETAIL && entry->menu == LIST_COURSES) {
                CoursesFind(&courses);
                menu = &courses;
            }
            switch (entry->part) {
            case DETAIL:
                DetailLay(menu, &room, &zoom_now);
                break;
            case DRAWER:
                DrawerLay(&room, &zoom_now);
                break;
            case PAIR:
                PairLay(&window_menus[entry->menu], &room, &zoom_now);
                break;
            case WINDOW:
                WindowLay(&window_menus[entry->menu], &room, &zoom_now);
                break;
            case RIGHTS:
                RightsLay(&room, &zoom_now);
                break;
            case BOARDS:
            case BOARD_HELP:
                BoardsLay(entry->part == BOARD_HELP, &room, &zoom_now);
                break;
            case COLORS:
                BesideLay(&colors_box, COLORS_PITCH, &room, &zoom_now);
                break;
            default:
                ListLay(menu, entry->part, &room, &zoom_now);
                break;
            }
            break;
        }
    }
}

/*
 * WHAT IT DOES: What a routine draws and tells to tap from here on goes where its menu is.
 * Entry: the routine. Exit: nothing.
 */
void MenuZoomBegin(void (*draw)(void *)) {
    MenuZoomFor(draw);
    if (zoom_now.k != 0) {
        ZoomWrite();
    }
}

/*
 * WHAT IT DOES: And here it ends.
 */
void MenuZoomEnd(void) {
    if (zoom_now.k != 0) {
        memset(&zoom_now, 0, sizeof(zoom_now));
        ZoomWrite();
    }
}

/*
 * WHAT IT DOES: Two answers in a window, one below the other, go beside each other and are as large as
 *   the window has room for, from here to MenuAnswersEnd.
 * Entry: the window's left edge and width; the first answer's place, how wide they are and how far it
 *   is to the second. Exit: nothing.
 */
void MenuAnswersBegin(s32 left, s32 width, s32 x, s32 y, s32 w, s32 pitch) {
    const Box answers = { x, y, w, pitch };
    Room room;
    s32 half;
    s32 middle;
    s32 k;

    zoom_window = zoom_now;
    if (zoom_now.k == 0 || !RoomFind(&room)) {
        return;
    }
    half = width * zoom_window.k / ONE / 2;
    k = Least(room.finger * ONE / pitch, (half - GAP) * ONE / w);
    if (k < zoom_window.k) {
        return;
    }
    middle = zoom_window.to_y + (y + pitch - zoom_window.y) * zoom_window.k / ONE;
    ZoomPut(&zoom_now, &answers, k, zoom_window.to_x + (left - zoom_window.x) * zoom_window.k / ONE + (half - w * k / ONE) / 2,
            middle - pitch * k / ONE / 2);
    zoom_now.rows = 2;
    zoom_now.top = y;
    zoom_now.pitch = pitch;
    zoom_now.by_x = half;
    zoom_now.by_y = -(pitch * k / ONE);
    ZoomWrite();
}

/*
 * WHAT IT DOES: And here the window goes on.
 */
void MenuAnswersEnd(void) {
    if (zoom_now.k != 0) {
        zoom_now = zoom_window;
        ZoomWrite();
    }
}

/*
 * WHAT IT DOES: A line that stands alone is as high as fingers need, from here to MenuAnswersEnd.
 * Entry: its place. Exit: nothing.
 */
void MenuLineBegin(s32 x, s32 y, s32 w, s32 h) {
    const Box line = { x, y, w, h };
    Room room;
    s32 k;

    zoom_window = zoom_now;
    if (zoom_now.k != 0 || !RoomFind(&room)) {
        return;
    }
    k = Least(room.finger * ONE / h, LINE_MOST);
    if (k <= ONE + 8) {
        return;
    }
    ZoomPut(&zoom_now, &line, k, x + (w - w * k / ONE) / 2, Least(y + (h - h * k / ONE) / 2, room.bottom - h * k / ONE));
    ZoomWrite();
}

/*
 * WHAT IT DOES: Where something to tap is on the screen.
 * HOW: As the drawer does it (zoomed, platform/gfx/drawer.c), with all of the row's height.
 * Entry: its place as the menu has it. Exit: as it is drawn.
 */
void MenuZoomPlace(s32 *x, s32 *y, s32 *w, s32 *h) {
    const Zoom *zoom = &zoom_now;
    s32 row = 0;

    if (zoom->k == 0) {
        return;
    }
    if (zoom->rows > 1) {
        row = Most(0, Least(zoom->rows - 1, (*y + *h / 2 - zoom->top) / zoom->pitch));
    }
    *x = zoom->to_x + (*x - zoom->x) * zoom->k / ONE + row * zoom->by_x;
    *y = zoom->to_y + (*y - zoom->y) * zoom->k / ONE + row * zoom->by_y;
    *w = *w * zoom->k / ONE;
    *h = *h * zoom->k / ONE;
    if (zoom->by_y > 0) {       /* (nothing between two lines is nobody's) */
        *y -= zoom->by_y / 2;
        *h += zoom->by_y;
    }
}

/*
 * WHAT IT DOES: What a draw draws and names to tap from here on is drawn so large, and elsewhere: for a menu that lays
 *   itself out for fingers (net_lobby.c).
 * Entry: a place at its left edge as the draw has it (what is far left of that has slid away), how large (256: as it is),
 *   where that place goes. Exit: nothing.
 */
void MenuPieceBegin(s32 x, s32 y, s32 k, s32 to_x, s32 to_y) {
    const Box place = { x, y, 0, 0 };

    ZoomPut(&zoom_now, &place, k, to_x, to_y);
    ZoomWrite();
}

/*
 * WHAT IT DOES: And here that ends.
 */
void MenuPieceEnd(void) {
    MenuZoomEnd();
}
