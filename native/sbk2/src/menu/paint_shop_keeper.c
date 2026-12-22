/* The paint shop's keeper. */
#include "sbk2.h"
#include "shop.h"

#define FIX(n) ((n) * 0x10000)
#define KEEPER 0x3A
#define ACT_STAND 0x10

enum { TALK_NONE = 0, TALK_ON = 1, TALK_NEVER = 2 };

typedef struct Keeper {
    /* 0x00 */ Actor *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ u16 act;
    /* 0x26 */ u16 last; /* the last movement of what he says */
    /* 0x28 */ u8 talk;
} Keeper;
TASK_FITS(Keeper);

extern u16 paint_shop_speeches[]; /* for each thing he says the first and the last movement */

/*
 * @routine 80031A0C PaintShopKeeperStart
 * WHAT IT DOES: Makes the shopkeeper.
 * HOW: Places him on the left, a little turned to the counter, in the view of his own.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKeeperStart(Keeper *k) {
    PaintShop *shop;

    shop = SceneMemory();
    k->model = ActorMake(KEEPER, &shop->views[1], 0, -1, 0, 0x12);
    k->place = identity_matrix;
    k->place.t.x = FIX(-0x19);
    k->place.t.y = FIX(-0x20);
    k->place.t.z = 0;
    TurnY(&k->place, 0x200);
    k->act = ACT_STAND;
    k->last = ACT_STAND;
    k->talk = TALK_NONE;
    TaskSetEnd(PaintShopKeeperEnd);
    TaskSetStep(PaintShopKeeperWait);
}

/*
 * @routine 80031ABC PaintShopKeeperWait
 * WHAT IT DOES: Shows the shopkeeper standing until the shop is open.
 * HOW: Gives the model its place and movement again each time.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKeeperWait(Keeper *k) {
    PaintShop *shop;

    shop = SceneMemory();
    ActorSetPlace(k->model, &k->place);
    ActorShowHeld(k->model, 1);
    ActorPlay(k->model, k->act);
    ActorDraw(k->model);
    if (TickLast() && shop->state != 0) {
        TaskSetStep(PaintShopKeeperUpdate);
    }
}

/*
 * @routine 80031B30 PaintShopKeeperUpdate
 * WHAT IT DOES: Moves the shopkeeper, who talks when the scene wants him to.
 * HOW: A speech is a row of movements; after the last he stands again. A new one starts when he is silent or may be cut short.
 * Entry: the task. Exit: the shop's talk, 0, and its interrupt mark, 0.
 */
void PaintShopKeeperUpdate(Keeper *k) {
    PaintShop *shop;
    s32 ended;

    shop = SceneMemory();
    if (k->talk != TALK_NEVER) {
        ended = ActorStep(k->model);
        if (k->talk == TALK_ON) {
            if (ended != 0) {
                k->act++;
                if (k->last < k->act) {
                    k->talk = TALK_NONE;
                    k->act = ACT_STAND;
                }
                ActorPlay(k->model, k->act);
            }
        }
    }
    if (TickLast() && (k->talk != TALK_ON || shop->interrupt != 0)) {
        if (shop->talk != 0) {
            k->act = paint_shop_speeches[(shop->talk - 1) * 2];
            k->last = paint_shop_speeches[(shop->talk - 1) * 2 + 1];
            ActorPlay(k->model, k->act);
            shop->talk = 0;
            k->talk = TALK_ON;
            shop->interrupt = 0;
        }
    }
    ViewClearDepth(&shop->views[1]);
    ActorDraw(k->model);
}

/*
 * @routine 80031C4C PaintShopKeeperEnd
 * WHAT IT DOES: Gives the shopkeeper's model back.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKeeperEnd(Keeper *k) {
    ActorFree(k->model);
}
