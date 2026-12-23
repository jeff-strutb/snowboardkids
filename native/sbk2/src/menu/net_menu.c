/* The first screen of the network game: open a game, or look for one and join it. It has the look of
 * the screen that asks how many play, whose pictures it uses. A button below leads back from everything. */
#include "sbk2.h"
#include "menu.h"
#include "net_race.h"

enum { VIEW = 8 };
enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000, BUTTON_START = 0x1000 };
#define PRESS_UP 0x10800        /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define PRESS_RIGHT 0x40100
#define PRESS_LEFT 0x80200
enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

enum { WAY_HOST, WAY_SEARCH, WAYS };
enum { MENU_WAYS, MENU_WAY_TAKEN, MENU_GAMES, MENU_JOINING, MENU_LEAVES };
enum { TAKEN_STEPS = 17 };      /* the ball flashes for so long, as on that screen */

/* the pictures of that screen: a ball is two halves of three pairs each, one or four snowmen */
enum { BALL_ONE = 8, BALL_FOUR = 26, BALL_SIZE = 64, BALL_Y = -26, RIBBON_Y = 32, TITLE_Y = -104 };
/* the list of games */
enum { ROWS = 5, ROW_Y = -56, ROW_HIGH = 26, ROW_X = -96, NAME_WIDTH = 124, COUNT_X = 48, ROW_WIDTH = 192 };
enum { BACK_X = -24, BACK_Y = 80, BACK_WIDE = 48, BACK_HIGH = 16, BACK_AROUND = 5 };

typedef struct NetMenu {
    View view;
    const SpriteSheet *balls;
    const SpriteSheet *boxes;
    const SpriteSheet *letters;
    const char *message;        /* what went wrong, or NULL */
    NetGame games[NET_GAMES];
    s32 count;
    s32 cursor;                 /* the game */
    s32 way;                    /* the ball */
    s32 back;                   /* 1: the cursor is on the button that leads back instead */
    s32 moved;                  /* it was moved since the search began */
    s32 state;
    s32 clock;                  /* steps in this state */
    s32 result;
} NetMenu;

extern s32 pads_pressed[];
extern u16 count_number_frames[];   /* the pictures a ball turns through */
extern s16 count_corner_places[];   /* where the four pieces of the ribbon lie */

static u8 menu_why;             /* why the last game was left */

/*
 * WHAT IT DOES: Says in words why a game was left or not joined.
 * Entry: the reason (net.h). Exit: the words, NULL when there is nothing to say.
 */
static const char *WhyInWords(u8 why) {
    switch (why) {
    case NET_WHY_NO_NETWORK:
        return "THERE IS NO NETWORK";
    case NET_WHY_NO_ANSWER:
        return "THE HOST DOES NOT ANSWER";
    case NET_WHY_FULL:
        return "THE GAME IS FULL";
    case NET_WHY_VERSION:
        return "IT IS ANOTHER VERSION OF THE GAME";
    case NET_WHY_HOST_LEFT:
        return "THE HOST HAS CLOSED THE GAME";
    case NET_WHY_LOST:
        return "THE HOST WAS LOST";
    }
    return NULL;
}

/*
 * WHAT IT DOES: Goes to another state of the screen.
 */
static void MenuTurnTo(NetMenu *menu, s32 state) {
    menu->state = state;
    menu->clock = 0;
}

/*
 * WHAT IT DOES: Leaves the screen.
 * Entry: its memory, what the scene before is told. Exit: nothing.
 */
static void MenuGo(NetMenu *menu, s32 result) {
    menu->result = result;
    MenuTurnTo(menu, MENU_LEAVES);
    ViewFade(&menu->view, 0xFF, result == NET_WENT_ON ? 16 : 8);
    SceneSetStep(NetMenuClose);
}

/*
 * WHAT IT DOES: Tells the screen why the last game was left, for it to say so when it opens.
 * Entry: the reason (net.h). Exit: nothing.
 */
void NetMenuSay(u8 why) {
    menu_why = why;
}

/*
 * WHAT IT DOES: Opens the screen.
 * HOW: Gets the overlay whose tables the balls and the ribbon go by ready, and the pictures.
 * Entry: nothing. Exit: nothing.
 */
void NetMenuInit(void) {
    NetMenu *menu;

    menu = SceneGetMemory(sizeof(NetMenu));
    memset(menu, 0, sizeof(NetMenu));
    OverlayEnter(OVERLAY_PLAYER_COUNT);
    menu->message = WhyInWords(menu_why);
    menu_why = NET_WHY_LEFT;
    ViewFade(NULL, 0, 0);
    MenuViewFullScreen(&menu->view, VIEW, 10, 1);
    ViewFade(&menu->view, 0xFF, 0);
    menu->balls = LoadPacked(FILE_PLAYER_COUNT_PICTURES);
    menu->boxes = LoadPacked(FILE_OPTIONS_SHEET);
    menu->letters = LettersLoad(1);
    SceneSetStep(NetMenuComeUp);
}

/*
 * WHAT IT DOES: Lets the screen come up when its pictures are there.
 * Entry: nothing. Exit: nothing.
 */
void NetMenuComeUp(void) {
    NetMenu *menu;

    menu = SceneMemory();
    if (TickWhole() && RomLoadsLeft() == 0) {
        ViewFade(&menu->view, 0, 8);
        SceneRunStep(NetMenuRun);
    }
}

/*
 * WHAT IT DOES: Draws the button that leads back.
 */
static void BackDraw(const NetMenu *menu) {
    PanelBox(menu->boxes, menu->letters, 1, BACK_X, BACK_Y, 4, "Back", menu->back ? PanelGlow(menu->clock) : 0, VIEW, 1);
    if (menu->state == MENU_WAYS || menu->state == MENU_GAMES || menu->state == MENU_JOINING) {
        TapButton(VIEW, BACK_X - BACK_AROUND, BACK_Y - BACK_AROUND, BACK_WIDE + 2 * BACK_AROUND, BACK_HIGH + 2 * BACK_AROUND, BUTTON_B);
    }
}

/*
 * WHAT IT DOES: Draws the two balls, the ribbon and the words.
 * HOW: As the screen for the number of players has them: the one under the cursor turns, the other is small and dark.
 */
static void WaysDraw(NetMenu *menu) {
    static const char *const names[WAYS] = { "Host", "Join" };
    static const char *const does[WAYS] = { "Open a game", "Find a game" };
    s32 way;
    s32 half;
    s32 frame;
    s32 size;
    s32 x;

    PanelWriteMiddle(menu->letters, "Net Play", 0, TITLE_Y, 0, 5, VIEW, 1);
    for (way = 0; way < WAYS; way++) {
        x = way * 128 - 64;
        frame = way == WAY_HOST ? BALL_ONE : BALL_FOUR;
        size = 0xCD;
        if (way == menu->way) {
            size = 0x100;
            if (menu->state == MENU_WAYS && !menu->back) {
                frame += count_number_frames[menu->clock / 4 & 3] * 2;
            }
        }
        PanelWriteMiddle(menu->letters, names[way], x, BALL_Y - BALL_SIZE / 2 - 18,
                         way == menu->way && menu->state == MENU_WAY_TAKEN && (menu->clock & 1) ? 0xFF : 0, way == menu->way ? 5 : 3, VIEW, 1);
        for (half = 0; half < 2; half++) {
            PanelPictureSized(menu->balls, frame + half, x, BALL_Y + (half * 2 - 1) * (BALL_SIZE / 4) * size / 0x100, size,
                              way != menu->way ? 0x80 : menu->state == MENU_WAY_TAKEN && (menu->clock & 1) ? 0xA0 : 0xFF, VIEW, 0);
        }
        if (menu->state == MENU_WAYS) {
            if (TapColumn(VIEW, x - 48, BALL_Y - 56, 96, 96, way, menu->way, BUTTON_A)) {
                menu->way = way;
                menu->back = 0;
            }
        }
    }
    for (half = 0; half < 4; half++) {
        PanelPicture(menu->balls, half / 2, count_corner_places[half * 2], count_corner_places[half * 2 + 1], half & 1, 0xFF, VIEW, 0);
    }
    PanelWriteMiddle(menu->letters, menu->back ? "To the title" : does[menu->way], 0, RIBBON_Y + 9, 0, 5, VIEW, 1);
    BackDraw(menu);
}

/*
 * WHAT IT DOES: Tells the first game that is shown of a list that is longer than the screen.
 */
static s32 FirstShown(const NetMenu *menu) {
    s32 first;

    first = menu->cursor - ROWS / 2;
    if (first > menu->count - ROWS) {
        first = menu->count - ROWS;
    }
    return first < 0 ? 0 : first;
}

/*
 * WHAT IT DOES: Draws the list of games.
 * HOW: A row for each: its host's name and how many are in it. One that cannot be joined is dark.
 */
static void GamesDraw(NetMenu *menu) {
    static const char *const dots[4] = { "", ".", "..", "..." };
    const NetGame *game;
    const char *heading;
    char text[24];
    s32 first;
    s32 near;
    s32 i;
    s32 y;
    u8 glow;

    heading = menu->state == MENU_JOINING ? "Joining" : "Looking for games";
    PanelWrite(menu->letters, heading, -PanelTextWide(heading) / 2, TITLE_Y, 320, 0, 5, VIEW, 1);
    PanelWrite(menu->letters, dots[menu->clock / 10 & 3], PanelTextWide(heading) / 2, TITLE_Y, 320, 0, 5, VIEW, 1);
    first = FirstShown(menu);
    for (i = first; i < menu->count && i < first + ROWS; i++) {
        game = &menu->games[i];
        y = ROW_Y + (i - first) * ROW_HIGH;
        glow = i == menu->cursor && !menu->back ? PanelGlow(menu->clock) : 0;
        if (i == menu->cursor && menu->state == MENU_JOINING) {
            glow = menu->clock & 1 ? 0xFF : 0;
        }
        PanelBox(menu->boxes, menu->letters, 0, ROW_X, y, 0, "", glow, VIEW, 0);
        PanelWrite(menu->letters, game->name, ROW_X + 8, y + 2, NAME_WIDTH, glow, 5, VIEW, 1);
        sprintf(text, "%d/%d", game->players, NET_PLACES);
        PanelBox(menu->boxes, menu->letters, 1, COUNT_X, y, game->fits && game->players < NET_PLACES ? 4 : 3, text, glow, VIEW, 0);
        if (menu->state == MENU_GAMES) {
            if (TapRow(VIEW, ROW_X - 8, y - 5, ROW_WIDTH + 16, ROW_HIGH, i, menu->cursor, BUTTON_A)) {
                menu->cursor = i;
                menu->back = 0;
                menu->moved = 1;
            }
        }
    }
    if (menu->count == 0) {
        PanelWriteSmallMiddle("NO GAME FOUND YET", -20, 0, VIEW, 1);
        PanelWriteSmallMiddle("SOMEBODY HAS TO HOST ONE", -4, 0, VIEW, 1);
        near = NetNear();
        PanelWriteSmallMiddle(near != NET_NEAR_NONE ? "CLOSE BY OR ON THIS NETWORK" : "ON THE SAME NETWORK", 6, 0, VIEW, 1);
        if (near == NET_NEAR_OFF) {
            PanelWriteSmallMiddle("BLUETOOTH IS OFF", 26, 0, VIEW, 1);
        } else if (near == NET_NEAR_DENIED) {
            PanelWriteSmallMiddle("BLUETOOTH IS NOT ALLOWED", 26, 0, VIEW, 1);
        }
    }
    BackDraw(menu);
}

/*
 * WHAT IT DOES: Draws the screen in a tick.
 */
static void MenuDraw(NetMenu *menu) {
    MachineTouchScreen(TOUCH_MENU, 0);
    MachineKeysBack();
    MenuRoomBegin(MENU_NET);
    if (menu->state == MENU_GAMES || menu->state == MENU_JOINING || (menu->state == MENU_LEAVES && menu->count != 0)) {
        GamesDraw(menu);
    } else {
        WaysDraw(menu);
    }
    if (menu->message != NULL) {
        PanelWriteSmallMiddle(menu->message, 102, 2, VIEW, 1);
    }
    MenuRoomEnd();
}

/*
 * WHAT IT DOES: Takes over the games there are now, with the cursor on the one it was on.
 * HOW: It is on the way back as long as there is none, and goes to the first one that is found.
 */
static void GamesTake(NetMenu *menu) {
    u32 key;
    s32 i;

    key = menu->count != 0 ? menu->games[menu->cursor].key : 0;
    menu->count = NetGames(menu->games, NET_GAMES);
    for (i = 0; i < menu->count; i++) {
        if (menu->games[i].key == key) {
            menu->cursor = i;
        }
    }
    if (menu->cursor >= menu->count) {
        menu->cursor = menu->count != 0 ? menu->count - 1 : 0;
    }
    if (menu->count == 0) {
        menu->back = 1;
        menu->moved = 0;
    } else if (!menu->moved) {
        menu->back = 0;
    }
}

/*
 * WHAT IT DOES: Runs the two balls for a step.
 */
static void WaysRun(NetMenu *menu) {
    s32 pressed;
    s32 way;

    pressed = pads_pressed[0];
    way = menu->way;
    if (pressed & PRESS_RIGHT) {
        way = WAY_SEARCH;
    } else if (pressed & PRESS_LEFT) {
        way = WAY_HOST;
    }
    if (menu->back ? pressed & (PRESS_UP | PRESS_LEFT | PRESS_RIGHT) : pressed & PRESS_DOWN) {
        menu->back = !menu->back;
        menu->way = way;
        menu->clock = 0;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    } else if (way != menu->way) {
        menu->way = way;
        menu->clock = 0;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    } else if ((pressed & BUTTON_B) || (menu->back && (pressed & (BUTTON_A | BUTTON_START)))) {
        SoundOnceFullLowEcho(SOUND_BACK);
        MenuGo(menu, NET_WENT_BACK);
    } else if (pressed & (BUTTON_A | BUTTON_START)) {
        ChannelPlayFullLowEcho(SOUND_ACCEPT, 0);
        menu->message = NULL;
        MenuTurnTo(menu, MENU_WAY_TAKEN);
    }
}

/*
 * WHAT IT DOES: Opens a game, or begins to look for one, once the ball has flashed.
 */
static void WayTake(NetMenu *menu) {
    if (menu->clock < TAKEN_STEPS) {
        return;
    }
    if (menu->way == WAY_HOST ? NetHost() : NetSearch()) {
        if (menu->way == WAY_HOST) {
            MenuGo(menu, NET_WENT_ON);
        } else {
            menu->count = 0;
            menu->cursor = 0;
            menu->back = 1;
            menu->moved = 0;
            MenuTurnTo(menu, MENU_GAMES);
        }
    } else {
        menu->message = WhyInWords(NET_WHY_NO_NETWORK);
        MenuTurnTo(menu, MENU_WAYS);
    }
}

/*
 * WHAT IT DOES: Runs the list of games for a step.
 */
static void GamesRun(NetMenu *menu) {
    const NetGame *game;
    s32 pressed;

    GamesTake(menu);
    pressed = pads_pressed[0];
    if ((pressed & BUTTON_B) || (menu->back && (pressed & (BUTTON_A | BUTTON_START)))) {
        SoundOnceFullLowEcho(SOUND_BACK);
        NetLeave();
        menu->count = 0;
        menu->back = 0;
        menu->message = NULL;
        MenuTurnTo(menu, MENU_WAYS);
    } else if (menu->count == 0) {
        return;
    } else if ((pressed & PRESS_UP) && menu->back) {
        menu->back = 0;
        menu->moved = 1;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    } else if ((pressed & PRESS_UP) && menu->cursor > 0) {
        menu->cursor--;
        menu->moved = 1;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    } else if ((pressed & PRESS_DOWN) && !menu->back) {
        if (menu->cursor < menu->count - 1) {
            menu->cursor++;
        } else {
            menu->back = 1;
        }
        menu->moved = 1;
        ChannelPlayFullLowEcho(SOUND_MOVE, 0);
    } else if (pressed & (BUTTON_A | BUTTON_START)) {
        game = &menu->games[menu->cursor];
        if (!game->fits) {
            menu->message = WhyInWords(NET_WHY_VERSION);
        } else if (game->players >= NET_PLACES) {
            menu->message = WhyInWords(NET_WHY_FULL);
        } else if (NetJoin(game->key)) {
            menu->message = NULL;
            menu->back = 1;
            ChannelPlayFullLowEcho(SOUND_ACCEPT, 0);
            MenuTurnTo(menu, MENU_JOINING);
            return;
        }
        if (menu->message != NULL) {
            SoundOnceFullLowEcho(SOUND_BACK);
        }
    }
}

/*
 * WHAT IT DOES: Waits for the host's answer.
 * HOW: When he does not let us in, or the player goes back, the search goes on.
 */
static void JoinRun(NetMenu *menu) {
    NetView net;

    NetLook(&net);
    if (net.phase == NET_IN) {
        ChannelPlayFullLowEcho(SOUND_DECIDE, 0);
        MenuGo(menu, NET_WENT_ON);
    } else if (net.phase == NET_OFF || (pads_pressed[0] & (BUTTON_A | BUTTON_B | BUTTON_START))) {
        menu->message = WhyInWords(net.phase == NET_OFF ? net.why : NET_WHY_LEFT);
        SoundOnceFullLowEcho(SOUND_BACK);
        NetLeave();
        menu->moved = 0;
        menu->back = 0;
        MenuTurnTo(menu, NetSearch() ? MENU_GAMES : MENU_WAYS);
    }
}

/*
 * WHAT IT DOES: Runs the screen.
 * Entry: nothing. Exit: nothing.
 */
void NetMenuRun(void) {
    NetMenu *menu;

    menu = SceneMemory();
    if (TickWhole()) {
        menu->clock++;
        switch (menu->state) {
        case MENU_WAYS:
            WaysRun(menu);
            break;
        case MENU_WAY_TAKEN:
            WayTake(menu);
            break;
        case MENU_GAMES:
            GamesRun(menu);
            break;
        case MENU_JOINING:
            JoinRun(menu);
            break;
        }
    }
    MenuDraw(menu);
}

/*
 * WHAT IT DOES: Closes the screen once it is dark.
 * Entry: nothing. Exit: nothing.
 */
void NetMenuClose(void) {
    NetMenu *menu;

    menu = SceneMemory();
    if (!TickWhole() || ViewFadeLeft(&menu->view) != 0) {
        MenuDraw(menu);
        return;
    }
    ViewRemove(&menu->view);
    menu->balls = BlockFree(menu->balls);
    menu->boxes = BlockFree(menu->boxes);
    menu->letters = BlockFree(menu->letters);
    SceneEnd(menu->result == NET_WENT_ON ? NetMenuTellOn : NetMenuTellBack);
}

/*
 * WHAT IT DOES: Tells the scene before that this machine is in a game, as its host or a guest.
 */
void NetMenuTellOn(void) {
    SceneSetResult(NET_WENT_ON);
}

/*
 * WHAT IT DOES: Tells the scene before that the player went back.
 */
void NetMenuTellBack(void) {
    SceneSetResult(NET_WENT_BACK);
}
