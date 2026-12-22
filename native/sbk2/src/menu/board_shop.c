/* The paint shop: choosing one of the nine boards, three to a kind, and buying
 * a design for it from the row of designs on sale. */
#include "sbk2.h"
#include "shop.h"

/* the buttons newly pressed, for each player, in whole steps only; the stick counts as the cross */
extern s32 pads_pressed[];
#define PRESSED_A 0x8000
#define PRESSED_B 0x4000
#define PRESSED_START 0x1000
#define PRESSED_UP 0x10800
#define PRESSED_DOWN 0x20400
#define PRESSED_RIGHT 0x40100
#define PRESSED_LEFT 0x80200
enum { SOUND_MOVE = 0x2B, SOUND_CHOOSE = 0x2C, SOUND_GO = 0x2D, SOUND_BACK = 0x2E };

#define LEVELS 3         /* of each kind of board */
#define ROWS 4           /* designs on the screen at once */
#define PLAIN_DESIGNS 13 /* always on sale */

/* what PaintShop.state holds */
enum {
    SHOP_GREET = 0, SHOP_FIRST = 1, SHOP_KIND = 2, SHOP_SLIDE = 3, SHOP_KIND_TAKEN = 4, SHOP_SLOT = 5,
    SHOP_SLOT_TAKEN = 7, SHOP_OPEN = 12, SHOP_ROW_COMES = 15, SHOP_BOARD = 16, SHOP_ROW_GOES = 17,
    SHOP_ROLL = 18, SHOP_ROLLING = 19, SHOP_BOARD_TAKEN = 20, SHOP_ASK = 25, SHOP_YES = 26,
    SHOP_HAND_OVER = 27, SHOP_PAY = 28, SHOP_THANK = 29, SHOP_BYE = 50
};

extern u16 shop_board_prices[]; /* the prices */

/*
 * @routine 8001A110 BoardShopStart
 * WHAT IT DOES: Makes the paint shop.
 * HOW: Four views, seven files and the first tasks. On sale are thirteen designs and those of the three special ones that were earned.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopStart(void) {
    PaintShop *shop = SceneGetMemory(sizeof(PaintShop));
    Xform view;
    s32 i;

    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    shop->timer = 0;
    shop->row = 0;
    shop->gone = 0;
    shop->level = 0;
    shop->kind = 0;
    shop->leaving = 0;
    shop->coming = 0;
    shop->talk = 0;
    shop->state = SHOP_GREET;
    MenuViewFullScreen(&shop->views[0], 0, 10, 0);
    MenuViewFullScreen(&shop->views[1], 2, 20, 0);
    MenuViewFullScreen(&shop->views[2], 8, 20, 1);
    MenuViewFullScreen(&shop->views[3], 9, 5, 1);
    XformOrbit(&view, 0, 0, 0x580000, 0, 0, 0);
    ViewGroupSetCamera(shop->views[0].group, &view);
    ViewGroupSetCamera(shop->views[1].group, &view);
    shop->letters = LoadPacked(FILE_SHOP_LETTERS);
    shop->picture = LoadPacked(FILE_PAINT_SHOP_BACKDROP);
    shop->design_sheet = LoadPacked(FILE_DESIGN_PICTURES);
    shop->frames = LoadPacked(FILE_SHOP_FRAMES);
    shop->number_letters = LoadPacked(FILE_NUMBER_LETTERS);
    shop->coin = LoadPacked(FILE_COIN_PICTURE);
    shop->window = LettersLoad(1);
    for (i = 0; i < ROWS; i++) {
        shop->rows[i] = i;
    }
    shop->design_count = 0;
    for (i = 0; i < PLAIN_DESIGNS; i++) {
        shop->design_count++;
        shop->designs[i] = i;
    }
    for (i = 0; i < 3; i++) {
        if (saved_game->new_specials[i] != 0) {
            shop->design_count++;
            shop->designs[i + PLAIN_DESIGNS] = saved_game->new_specials[i];
        }
    }
    TaskStart(PaintShopKeeperStart, 0, 0, 0x63);
    TaskStart(PaintShopBoardStart, 0, 0, 0x5A);
    TaskStart(PaintShopRoomLoad, 0, 0, 0x5A);
    TaskStart(PaintShopQuestionStart, 0, 0, 0x5A);
    ViewFade(NULL, 0xFF, 0);
    shop->words = 0;
    shop->timer = 2;
    SceneSetStep(BoardShopWaitLoad);
}

/*
 * @routine 8001A3D8 BoardShopWaitLoad
 * WHAT IT DOES: Lets the shop come up when all of it is loaded.
 * HOW: Two steps, then waits for the loads and starts the fade.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopWaitLoad(void) {
    PaintShop *shop = SceneMemory();

    if (!TickWhole()) {
        return;
    }
    if (shop->timer != 0) {
        shop->timer--;
    } else if (RomLoadsLeft() == 0) {
        ViewFade(NULL, 0, 0x10);
        SceneSetStep(BoardShopOpen);
    }
}

/*
 * @routine 8001A434 BoardShopOpen
 * WHAT IT DOES: Opens the shop when the fade is over.
 * HOW: Makes the money's task and hands over to the choosing.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopOpen(void) {
    if (!TickWhole()) {
        return;
    }
    if (ViewFadeLeft(NULL) == 0) {
        TaskStart(PaintShopMoneyStart, 0, 0, 0x5A);
        SceneSetStep(BoardShopUpdate);
    }
}

/*
 * @routine 8001A478 BoardShopUpdate
 * WHAT IT DOES: Serves in the shop.
 * HOW: First the kind of board and then one of its three levels, both to the side; then a design, up and down a row that goes round;
 *      then A to buy and B not to. Paying puts the design on the board chosen. Tasks of the shop's things move some of the states on.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopUpdate(void) {
    PaintShop *shop = SceneMemory();
    s32 i;
    SaveData *saved;
    s32 row;
    s32 kind;
    s32 slot;
    s32 bought;
    s8 old;
    u8 places;

    if (!TickWhole()) {
        return;
    }
    switch (shop->state) {
    case SHOP_GREET:
        ChannelPlayFullLowEcho(0xEA, 1);
        shop->state = SHOP_FIRST;
        break;
    case SHOP_OPEN:
        TaskStart(PaintShopArrowsStart, 0, 0, 0x5A);
        TaskStart(PaintShopKindStart, 0, 0, 0x5A);
        TaskStart(PaintShopLevelStart, 0, 0, 0x5A);
        shop->words = 1;
        TaskStart(PaintShopWordsStart, 0, 0, 0x5A);
        TaskStart(PaintShopWindowStart, 0, 0, 0x5A);
        shop->state = SHOP_KIND;
        break;
    case SHOP_KIND:
        old = shop->kind;
        if (pads_pressed[0] & PRESSED_LEFT) {
            shop->scroll = 0;
            shop->kind--;
            if (shop->kind < 0) {
                shop->kind = 2;
            }
        } else if (pads_pressed[0] & PRESSED_RIGHT) {
            shop->scroll = 1;
            shop->kind++;
            if (shop->kind >= 3) {
                shop->kind = 0;
            }
        }
        if (old != shop->kind) {
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
            shop->leaving = old * LEVELS;
            shop->state = SHOP_SLIDE;
            shop->moving = 1;
            shop->level = 0;
            shop->coming = shop->kind * LEVELS;
            TaskStart(PaintShopOldBoardStart, 0, 0, 0x5A);
        } else if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
            ChannelPlayFullLowEcho(SOUND_CHOOSE, 0);
            shop->timer = 0;
            shop->state = SHOP_KIND_TAKEN;
        } else if (pads_pressed[0] & PRESSED_B) {
            shop->gone = 1;
        }
        break;
    case SHOP_SLIDE:
        if (shop->moving == 0) {
            shop->state = SHOP_KIND;
        } else if (shop->moving == -2) {
            shop->state = SHOP_SLOT;
        }
        break;
    case SHOP_KIND_TAKEN:
    case SHOP_SLOT_TAKEN:
        shop->timer++;
        if (shop->timer == 17) {
            shop->timer = 0;
            if (shop->state == SHOP_SLOT_TAKEN) {
                shop->words = 0;
                shop->state = SHOP_ROW_COMES;
                shop->timer = 0;
                TaskStart(PaintListStart, 0, 0, 0x5A);
                for (i = 0; i < ROWS; i++) {
                    shop->rows[i] = i;
                }
            } else {
                shop->state = SHOP_SLOT;
            }
        }
        break;
    case SHOP_SLOT:
        places = BoardShopCountOwned();
        old = shop->level;
        if (pads_pressed[0] & PRESSED_LEFT) {
            shop->scroll = 0;
            shop->level--;
            if (shop->level < 0) {
                shop->level = places - 1;
            }
        } else if (pads_pressed[0] & PRESSED_RIGHT) {
            shop->scroll = 1;
            shop->level++;
            if (shop->level == places) {
                shop->level = 0;
            }
        }
        if (old != shop->level) {
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
            shop->state = SHOP_SLIDE;
            shop->moving = -1;
            shop->leaving = old + shop->kind * LEVELS;
            shop->coming = shop->level + shop->kind * LEVELS;
            TaskStart(PaintShopOldBoardStart, 0, 0, 0x5A);
        } else if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
            ChannelPlayFullLowEcho(SOUND_CHOOSE, 0);
            shop->timer = 0;
            shop->state = SHOP_SLOT_TAKEN;
        } else if (pads_pressed[0] & PRESSED_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            shop->state = SHOP_KIND;
        }
        break;
    case SHOP_ROW_COMES:
        if (shop->timer != 0) {
            shop->timer = 0;
            shop->row = 0;
            ViewSetPlace(&shop->views[2], 0, 0, -152, -77, 151, 90);
            shop->state = SHOP_BOARD;
            shop->words = 2;
        }
        break;
    case SHOP_BOARD:
        old = shop->row;
        shop->scroll = 0;
        if (pads_pressed[0] & PRESSED_UP) {
            if (shop->row == 0) {
                shop->scroll = 2;
                shop->dropped = shop->rows[ROWS - 1];
                BoardShopRollRow();
                shop->state = SHOP_ROLL;
            } else {
                shop->row--;
            }
        } else if (pads_pressed[0] & PRESSED_DOWN) {
            if (shop->row == ROWS - 1) {
                shop->scroll = 1;
                shop->dropped = shop->rows[0];
                BoardShopRollRow();
                shop->state = SHOP_ROLL;
            } else {
                shop->row++;
            }
        }
        if (old != shop->row || shop->scroll != 0) {
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
            shop->timer = 0;
        } else if (pads_pressed[0] & PRESSED_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            shop->state = SHOP_ROW_GOES;
            shop->words = 0;
            shop->timer = 0;
            ViewSetPlace(&shop->views[2], 0, 0, -152, -112, 151, 111);
        } else if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
            if (session->money >= shop_board_prices[shop->designs[shop->rows[shop->row]]]) {
                ChannelPlayFullLowEcho(SOUND_CHOOSE, 0);
                shop->state = SHOP_BOARD_TAKEN;
                shop->talk = 1;
                shop->timer = 0;
            } else {
                ChannelPlayFullLowEcho(0xEC, 1);
                shop->talk = 2;
            }
        } else if (shop->timer < 5) {
            shop->timer++;
        }
        break;
    case SHOP_ROW_GOES:
        if (shop->timer != 0) {
            shop->state = SHOP_KIND;
            shop->words = 1;
        }
        break;
    case SHOP_ROLL:
        TaskStart(PaintListLeaverStart, 0, 0, 0x5A);
        shop->state = SHOP_ROLLING;
        break;
    case SHOP_BOARD_TAKEN:
        shop->timer++;
        if (shop->timer == 17) {
            ChannelPlayFullLowEcho(0xEF, 1);
            shop->timer = 0;
            shop->state = SHOP_ASK;
        }
        break;
    case SHOP_ASK:
        if (pads_pressed[0] & PRESSED_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            shop->state = SHOP_BOARD;
        } else if (pads_pressed[0] & PRESSED_A) {
            shop->state = SHOP_YES;
            shop->talk = 3;
            shop->words = 0;
            shop->interrupt = 1;
            TaskStart(PaintRevealStart, 0, 0, 0x59);
            TaskStart(PaintSparksStart, 0, 0, 0x5F);
        }
        break;
    case SHOP_YES:
        shop->state = SHOP_HAND_OVER;
        shop->timer = 0;
        break;
    case SHOP_HAND_OVER:
        if (shop->timer != 0) {
            shop->state = SHOP_PAY;
            shop->timer = 0;
            shop->talk = 1;
            row = shop->rows[shop->row];
            kind = shop->kind;
            saved = saved_game;
            slot = shop->level;
            bought = shop->designs[row];
            saved->boards[kind * LEVELS + slot] = bought + 1;
        }
        break;
    case SHOP_PAY:
        shop->timer = 0;
        PlayerMoneyAdd(-shop_board_prices[shop->designs[shop->rows[shop->row]]]);
        shop->state = SHOP_THANK;
        break;
    case SHOP_THANK:
        ChannelPlayFullLowEcho(0xEB, 1);
        shop->state = SHOP_ROW_GOES;
        break;
    }
    if (shop->gone != 0) {
        ChannelPlayFullLowEcho(0xED, 1);
        shop->talk = 1;
        shop->timer = 30;
        shop->state = SHOP_BYE;
        SceneSetStep(BoardShopGoodbye);
    }
}

/*
 * @routine 8001AC30 BoardShopGoodbye
 * WHAT IT DOES: Lets the shopkeeper say goodbye.
 * HOW: Waits half a second.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopGoodbye(void) {
    PaintShop *shop = SceneMemory();

    if (!TickWhole()) {
        return;
    }
    shop->timer--;
    if (shop->timer == 0) {
        SceneSetStep(BoardShopFade);
    }
}

/*
 * @routine 8001AC70 BoardShopFade
 * WHAT IT DOES: Starts the shop's last fade.
 * HOW: The leaving's kind gives its speed.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopFade(void) {
    PaintShop *shop = SceneMemory();

    if (!TickWhole()) {
        return;
    }
    if (shop->gone != 0) {
        if (shop->gone == 2) {
            ViewFade(NULL, 0xFF, 10);
        } else {
            ViewFade(NULL, 0xFF, 0x10);
        }
        SceneSetStep(BoardShopClose);
    }
}

/*
 * @routine 8001ACC8 BoardShopClose
 * WHAT IT DOES: Takes the shop down when the fade is over.
 * HOW: Ends the four views and gives the seven files back.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopClose(void) {
    PaintShop *shop = SceneMemory();

    if (!TickWhole()) {
        return;
    }
    if (ViewFadeLeft(NULL) == 0) {
        ViewRemove(&shop->views[0]);
        ViewRemove(&shop->views[1]);
        ViewRemove(&shop->views[2]);
        ViewRemove(&shop->views[3]);
        shop->letters = BlockFree(shop->letters);
        shop->picture = BlockFree(shop->picture);
        shop->design_sheet = BlockFree(shop->design_sheet);
        shop->frames = BlockFree(shop->frames);
        shop->number_letters = BlockFree(shop->number_letters);
        shop->window = BlockFree(shop->window);
        shop->coin = BlockFree(shop->coin);
        SceneEnd(BoardShopTell);
    }
}

/*
 * @routine 8001AD80 BoardShopTell
 * WHAT IT DOES: Tells the parent scene that the shop was left.
 * HOW: Result 1.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopTell(void) {
    SceneSetResult(1);
}

/*
 * @routine 8001AD9C BoardShopCountOwned
 * WHAT IT DOES: Counts the player's boards of the kind chosen.
 * HOW: Looks through the kind's three levels.
 * Entry: nothing. Exit: how many are not empty.
 */
u8 BoardShopCountOwned(void) {
    PaintShop *shop = SceneMemory();
    s32 i;
    u8 count = 0;

    for (i = 0; i < LEVELS; i++) {
        if (saved_game->boards[shop->kind * LEVELS + i] != 0) {
            count++;
        }
    }
    return count;
}

/*
 * @routine 8001ADFC BoardShopRollRow
 * WHAT IT DOES: Moves the row of designs on sale on by one.
 * HOW: Steps all four that are shown; the row goes round.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopRollRow(void) {
    PaintShop *shop = SceneMemory();
    s32 i;
    s32 step;

    step = shop->scroll == 1 ? 1 : -1;
    for (i = 0; i < ROWS; i++) {
        shop->rows[i] += step;
        if ((s8)shop->rows[i] < 0) {
            shop->rows[i] = shop->design_count - 1;
        } else if ((s8)shop->rows[i] == shop->design_count) {
            shop->rows[i] = 0;
        }
    }
}
