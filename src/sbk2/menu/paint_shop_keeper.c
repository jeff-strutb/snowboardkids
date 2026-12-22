/* The paint shop's keeper. */
#include "sbk2.h"

#define FIX(n) ((n) * 0x10000)
#define KEEPER 0x3A
#define ACT_STAND 0x10

enum { TALK_NONE = 0, TALK_ON = 1, TALK_NEVER = 2 };

typedef struct {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the scene's memory */
typedef struct {
    /* 0x000 */ View views[4];
    /* 0x760 */ u8 pad760[0x1C];
    /* 0x77C */ u16 timer;
    /* 0x77E */ u16 talk;       /* what the shopkeeper has to say, 0 once said */
    /* 0x780 */ s16 top;        /* the part of the board that is still old, from the middle */
    /* 0x782 */ s16 bottom;
    /* 0x784 */ u8 rows[4];     /* the places in designs the list shows */
    /* 0x788 */ u8 designs[17];
    /* 0x799 */ u8 row;         /* the one under the cursor */
    /* 0x79A */ u8 gone;        /* the board has left the picture */
    /* 0x79B */ u8 state;
    /* 0x79C */ u8 scroll;      /* 1 when the next one comes from the right or from above */
    /* 0x79D */ s8 moving;      /* boards that have not yet arrived */
    /* 0x79E */ u8 coming;      /* the board that slides in */
    /* 0x79F */ u8 leaving;     /* the board that slides out */
    /* 0x7A0 */ u8 dropped;     /* the place of the design that leaves the list */
    /* 0x7A1 */ s8 kind;
    /* 0x7A2 */ s8 level;
    /* 0x7A3 */ u8 interrupt;   /* the shopkeeper may be cut short */
    /* 0x7A4 */ u8 words;       /* which of his words are shown, 0 for none */
} PaintShop;

typedef struct {
    /* 0x00 */ void *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ u16 act;
    /* 0x26 */ u16 last; /* the last movement of what he says */
    /* 0x28 */ u8 talk;
} Keeper;

extern u16 paint_shop_speeches[]; /* for each thing he says the first and the last movement */
extern Xform identity_matrix;  /* no turn, no place */

void ActorSetPlace(void *model, Xform *place);
void ActorShowHeld(void *model, s32 part);
void *ActorMake(s32 kind, void *view, s8 set, s8 board, s8 colors, s16 held);
void *ActorFree(void *model);
void ActorPlay(void *model, s16 act);
s32 ActorStep(void *model);
void ActorDraw(void *model);
void TaskSetStep();
void TaskSetEnd();
void TurnY(Xform *to, u16 turn);
void ViewClearDepth(void *view);

void PaintShopKeeperWait();
void PaintShopKeeperUpdate();
void PaintShopKeeperEnd();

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
 * HOW: Gives the model its place and movement again each frame.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKeeperWait(Keeper *k) {
    PaintShop *shop;

    shop = SceneMemory();
    ActorSetPlace(k->model, &k->place);
    ActorShowHeld(k->model, 1);
    ActorPlay(k->model, k->act);
    ActorDraw(k->model);
    if (shop->state != 0) {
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
    if (k->talk != TALK_ON || shop->interrupt != 0) {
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
