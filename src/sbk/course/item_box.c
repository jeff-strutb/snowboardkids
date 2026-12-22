/* The item boxes of a course: a box under a floating sign. A rider with 100
 * coins who touches it gets something to use; the box flies to pieces, and
 * a new one comes down after its sign. */
#include "sbk.h"

extern u8 shot_box_dl[];
extern u8 item_box_dl[];

typedef struct {
    void *image;
    void *palette;
} Sprite;

typedef struct ItemBox {
    OBJECT_HEAD(ItemBox);
    s16 wait;         /* 0x18 */
    s16 stale;        /* 0x1A: its matrices belong to an older frame */
    Vec3i at;         /* 0x1C */
    Vec3i sign;       /* 0x28: where the sign is */
    Xform box;        /* 0x34 */
    Mtx *sign_mtx;    /* 0x54 */
    Mtx *box_mtx;     /* 0x58 */
    Mtx *inside_mtx;  /* 0x5C: what floats in the box */
    s32 speed;        /* 0x60: of the sign, up and down */
    Sprite sprite[4]; /* 0x64: the sign, none, the sides, the lid */
    s16 turn;         /* 0x84 */
    s16 kind;         /* 0x86: 0 or 1, which of the two sorts it sells */
} ItemBox;

typedef struct {
    Vec3i at;
    s16 turn;         /* 0xC */
    s16 kind;         /* 0xE */
} ItemBoxPlace; /* 0x10 */

extern s16 loaded_blocks[];          /* handles of the loaded files */
extern s16 course;            /* the course */
extern u8 race_paused;             /* the race is paused */
extern u8 lesson_tried;             /* the lesson being tried, or 0 */
extern s16 frame_counter;            /* counts the frames */
extern Gfx *gfx_next;           /* where the display list goes on */
extern void *scene_draw_list_5;
extern u8 first_view_of_frame;             /* the first drawing of this frame */
extern Mtx *billboard_mtx;           /* turns flat things to the view */
extern Vtx item_box_corners[];          /* sign, spare, four sides, lid */
extern u8 item_box_shots[][16];       /* what kind 0 sells, by place in the race */
extern u8 item_box_items[][16];       /* what kind 1 sells */
extern ItemBoxPlace item_box_places[];
extern Gfx flat_drawing_begin[];          /* set up for flat pictures */
extern Gfx flat_drawing_end[];          /* and back again */
extern Xform xform_identity;          /* the identity */

void *MemoryAddress(s32 handle);
s32 RandomDraw(void);
s32 RandomDrawRider(Player *player);
void SpriteFind(void *bank, u16 index, void **image, void **palette);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *at);
void BoxPieceMake(s32 x, s32 y, s32 z, s16 turn, s16 piece);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, Vec3i *at, s16 volume, s16 priority);
void TouchPushRiders(Vec3i *at, s32 radius, s32 height, s32 how);
void TouchPushRiderOnly(Vec3i *at, s32 radius, s32 height, s16 player);
s32 TouchTestRider(Vec3i *at, s32 radius, s32 height, s16 player);
s32 Sine(s16 angle);
void TurnY(Xform *m, s16 turn);
void ItemBoxSignHop(ItemBox *o);
void ItemBoxWait(ItemBox *o);

/*
 * @routine 80067830 ItemBoxDraw
 * WHAT IT DOES: Draws a whole box: what floats in it, its sign, its sides
 *   and its lid.
 * HOW: The three matrices are made once a frame, at the first view that sees
 *   the box. What floats inside has the box's turn at half the size and
 *   bobs up and down with a sine of the frame counter.
 * Entry: the object. Exit: nothing.
 */
void ItemBoxDraw(ItemBox *o) {
    s32 unused;
    Xform m;

    if (first_view_of_frame != 0) {
        o->stale = 1;
    }
    if (ViewDrawsPoint(&o->at)) {
        if (o->stale != 0) {
            o->stale = 0;
            m = xform_identity;
            m.x = o->sign.x;
            m.y = o->sign.y;
            m.z = o->sign.z;
            o->sign_mtx = MatrixMake(&m);
            o->box_mtx = MatrixMake(&o->box);
            m = o->box;
            m.m[0][0] /= 2;
            m.m[0][1] /= 2;
            m.m[0][2] /= 2;
            m.m[1][0] /= 2;
            m.m[1][1] /= 2;
            m.m[1][2] /= 2;
            m.m[2][0] /= 2;
            m.m[2][1] /= 2;
            m.m[2][2] /= 2;
            m.y += Sine((frame_counter << 7) & 0xFFF) * 128 + 0x300000;
            o->inside_mtx = MatrixMake(&m);
        }
        if (o->inside_mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[10]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[11]));
            gSPMatrix(gfx_next++, o->inside_mtx, G_MTX_LOAD);
            if (o->kind == 0) {
                gSPDisplayList(gfx_next++, shot_box_dl);
            } else {
                gSPDisplayList(gfx_next++, item_box_dl);
            }
            gSPDisplayList(gfx_next++, flat_drawing_begin);
            gDPLoadTextureBlock_4b(gfx_next++, o->sprite[0].image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->sprite[0].palette);
            gSPMatrix(gfx_next++, o->sign_mtx, G_MTX_LOAD);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_MUL);
            gSPVertex(gfx_next++, item_box_corners, 8, 0);
            gSP1Quadrangle(gfx_next++, 3, 2, 1, 0);
            gDPLoadTextureBlock_4b(gfx_next++, o->sprite[2].image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->sprite[2].palette);
            gSPMatrix(gfx_next++, o->box_mtx, G_MTX_LOAD);
            gSPVertex(gfx_next++, &item_box_corners[8], 20, 0);
            gSP1Quadrangle(gfx_next++, 3, 2, 1, 0);
            gSP1Quadrangle(gfx_next++, 7, 6, 5, 4);
            gSP1Quadrangle(gfx_next++, 11, 10, 9, 8);
            gSP1Quadrangle(gfx_next++, 15, 14, 13, 12);
            gDPLoadTextureBlock_4b(gfx_next++, o->sprite[3].image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->sprite[3].palette);
            gSP1Quadrangle(gfx_next++, 19, 18, 17, 16);
            gSPDisplayList(gfx_next++, flat_drawing_end);
        }
    }
}

/*
 * @routine 800681A4 ItemBoxDrawSign
 * WHAT IT DOES: Draws only the sign, while the box is gone.
 * HOW: Its matrix is made once a frame, at the first view that sees it.
 * Entry: the object. Exit: nothing.
 */
void ItemBoxDrawSign(ItemBox *o) {
    s32 unused;
    Xform m;

    if (first_view_of_frame != 0) {
        o->stale = 1;
    }
    if (ViewDrawsPoint(&o->at)) {
        if (o->stale != 0) {
            o->stale = 0;
            m = xform_identity;
            m.x = o->sign.x;
            m.y = o->sign.y;
            m.z = o->sign.z;
            o->sign_mtx = MatrixMake(&m);
        }
        if (o->sign_mtx != NULL) {
            gSPDisplayList(gfx_next++, flat_drawing_begin);
            gDPLoadTextureBlock_4b(gfx_next++, o->sprite[0].image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->sprite[0].palette);
            gSPMatrix(gfx_next++, o->sign_mtx, G_MTX_LOAD);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_MUL);
            gSPVertex(gfx_next++, item_box_corners, 8, 0);
            gSP1Quadrangle(gfx_next++, 3, 2, 1, 0);
            gSPDisplayList(gfx_next++, flat_drawing_end);
        }
    }
}

/*
 * @routine 800684E4 ItemBoxDrawRising
 * WHAT IT DOES: Draws the sign and the box, with nothing in it yet.
 * HOW: As the whole box, without the model inside.
 * Entry: the object. Exit: nothing.
 */
void ItemBoxDrawRising(ItemBox *o) {
    s32 unused;
    Xform m;

    if (first_view_of_frame != 0) {
        o->stale = 1;
    }
    if (ViewDrawsPoint(&o->at)) {
        if (o->stale != 0) {
            o->stale = 0;
            m = xform_identity;
            m.x = o->sign.x;
            m.y = o->sign.y;
            m.z = o->sign.z;
            o->sign_mtx = MatrixMake(&m);
            o->box_mtx = MatrixMake(&o->box);
        }
        if (o->sign_mtx != NULL && o->box_mtx != NULL) {
            gSPDisplayList(gfx_next++, flat_drawing_begin);
            gDPLoadTextureBlock_4b(gfx_next++, o->sprite[0].image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->sprite[0].palette);
            gSPMatrix(gfx_next++, o->sign_mtx, G_MTX_LOAD);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_MUL);
            gSPVertex(gfx_next++, item_box_corners, 4, 0);
            gSP1Quadrangle(gfx_next++, 3, 2, 1, 0);
            gDPLoadTextureBlock_4b(gfx_next++, o->sprite[2].image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->sprite[2].palette);
            gSPMatrix(gfx_next++, o->box_mtx, G_MTX_LOAD);
            gSPVertex(gfx_next++, &item_box_corners[8], 20, 0);
            gSP1Quadrangle(gfx_next++, 3, 2, 1, 0);
            gSP1Quadrangle(gfx_next++, 7, 6, 5, 4);
            gSP1Quadrangle(gfx_next++, 11, 10, 9, 8);
            gSP1Quadrangle(gfx_next++, 15, 14, 13, 12);
            gDPLoadTextureBlock_4b(gfx_next++, o->sprite[3].image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->sprite[3].palette);
            gSP1Quadrangle(gfx_next++, 19, 18, 17, 16);
            gSPDisplayList(gfx_next++, flat_drawing_end);
        }
    }
}

/*
 * @routine 80068BF0 ItemBoxRise
 * WHAT IT DOES: Raises the new box out of the ground, the sign on top of it.
 * HOW: The box is 0x14000 lower for each frame left to wait. It pushes the
 *   four riders away meanwhile. At 0 it can be bought from again.
 * Entry: the object. Exit: nothing.
 */
void ItemBoxRise(Object *arg) {
    ItemBox *o = (ItemBox *)arg;
    s32 unused;

    if (race_paused == 0) {
        o->wait--;
        o->sign.y = o->at.y - o->wait * 0x14000 + 0x140000;
        o->box.y = o->at.y - o->wait * 0x14000;
        if (o->wait == 0) {
            ObjectSetUpdate(o, ItemBoxWait);
        }
        TouchPushRiderOnly(&o->at, 0xC0000, 0x180000, 0);
        TouchPushRiderOnly(&o->at, 0xC0000, 0x180000, 1);
        TouchPushRiderOnly(&o->at, 0xC0000, 0x180000, 2);
        TouchPushRiderOnly(&o->at, 0xC0000, 0x180000, 3);
    }
    DrawQueueAdd(&scene_draw_list_5, ItemBoxDrawRising, o);
}

/*
 * @routine 80068CD4 ItemBoxSignHop
 * WHAT IT DOES: The second, small hop of the sign on the ground.
 * HOW: Moves it with its speed and the pull downward; when it lands, the
 *   box starts to rise for 16 frames.
 * Entry: the object. Exit: nothing.
 */
void ItemBoxSignHop(ItemBox *o) {
    if (race_paused == 0) {
        o->sign.y += o->speed;
        o->speed -= 0x10000;
        if (o->sign.y < o->at.y) {
            o->sign.y = o->at.y;
            o->wait = 16;
            ObjectSetUpdate(o, ItemBoxRise);
        }
        TouchPushRiderOnly(&o->at, 0xC0000, 0x180000, 0);
        TouchPushRiderOnly(&o->at, 0xC0000, 0x180000, 1);
        TouchPushRiderOnly(&o->at, 0xC0000, 0x180000, 2);
        TouchPushRiderOnly(&o->at, 0xC0000, 0x180000, 3);
    }
    DrawQueueAdd(&scene_draw_list_5, ItemBoxDrawSign, o);
}

/*
 * @routine 80068DB4 ItemBoxSignFall
 * WHAT IT DOES: The sign flies up after the box broke and falls down.
 * HOW: Moves it with its speed and the pull downward; when it lands it hops
 *   once more. The riders are pushed away only when its height is below 0,
 *   not when it is below some height over the ground.
 * Entry: the object. Exit: nothing.
 */
void ItemBoxSignFall(ItemBox *o) {
    if (race_paused == 0) {
        o->sign.y += o->speed;
        o->speed -= 0x10000;
        if (o->sign.y < o->at.y) {
            o->sign.y = o->at.y;
            o->speed = 0x30000;
            ObjectSetUpdate(o, ItemBoxSignHop);
        }
        if (o->sign.y < 0) {
            TouchPushRiderOnly(&o->sign, 0xC0000, 0x180000, 0);
            TouchPushRiderOnly(&o->sign, 0xC0000, 0x180000, 1);
            TouchPushRiderOnly(&o->sign, 0xC0000, 0x180000, 2);
            TouchPushRiderOnly(&o->sign, 0xC0000, 0x180000, 3);
        }
    }
    DrawQueueAdd(&scene_draw_list_5, ItemBoxDrawSign, o);
}

/*
 * @routine 80068EA0 ItemBoxWait
 * WHAT IT DOES: Waits for a rider and sells him something for 100 coins.
 * HOW: Tries the four riders. One without the coins is only pushed away,
 *   unless by_computer is set: he gets it for what he has. What he gets comes from
 *   a table by place and a random number of 0 to 15: kind 0 fills shot with
 *   a count of 3, kind 1 fills item. In a lesson it is always 1. On
 *   course 8 a rider with by_computer gets 6 instead of 4 mostly. Then the box
 *   flies into eight pieces and the sign goes up.
 * Entry: the object. Exit: nothing.
 */
void ItemBoxWait(ItemBox *o) {
    s32 i;
    Player *player;
    s32 seen;

    if (race_paused == 0) {
        seen = 0;
        for (i = 0; i < 4; i++) {
            if (TouchTestRider(&o->at, 0xBF000, 0x170000, i)) {
                player = &riders[i];
                seen = 1;
                if (player->coins >= 100 || player->by_computer != 0) {
                    o->speed = 0x60000;
                    if (player->coins >= 100) {
                        player->coins -= 100;
                    } else {
                        player->coins = 0;
                    }
                    if (o->kind == 0) {
                        player->shot = item_box_shots[player->place][RandomDrawRider(player) & 0xF];
                        if (lesson_tried != 0) {
                            player->shot = 1;
                        }
                        player->shot_count = 3;
                        player->shot_new = 4;
                    } else {
                        player->item = item_box_items[player->place][RandomDrawRider(player) & 0xF];
                        if (lesson_tried != 0) {
                            player->item = 1;
                        }
                        if (course == 8 && player->by_computer != 0 && player->item == 4 && RandomDraw() != 0) {
                            player->item = 6;
                        }
                        player->item_new = 4;
                    }
                    ObjectSetUpdate(o, ItemBoxSignFall);
                    BoxPieceMake(o->at.x, o->at.y, o->at.z, o->turn, 0);
                    BoxPieceMake(o->at.x, o->at.y, o->at.z, o->turn, 1);
                    BoxPieceMake(o->at.x, o->at.y, o->at.z, o->turn, 2);
                    BoxPieceMake(o->at.x, o->at.y, o->at.z, o->turn, 3);
                    BoxPieceMake(o->at.x, o->at.y, o->at.z, o->turn, 4);
                    BoxPieceMake(o->at.x, o->at.y, o->at.z, o->turn, 5);
                    BoxPieceMake(o->at.x, o->at.y, o->at.z, o->turn, 6);
                    BoxPieceMake(o->at.x, o->at.y, o->at.z, o->turn, 7);
                    SoundRequestOnce(0x1F, &o->at, 0x7F, 0x32);
                    goto draw;
                }
            }
        }
        if (seen) {
            TouchPushRiders(&o->at, 0xBF000, 0x170000, 0x800);
        }
    }
draw:
    DrawQueueAdd(&scene_draw_list_5, ItemBoxDraw, o);
}

/*
 * @routine 800691C8 ItemBoxInit
 * WHAT IT DOES: Sets up an item box.
 * HOW: Takes its place, turn and kind from the table. Lesson 7 has only
 *   boxes of kind 1, lesson 8 only those of kind 0.
 * Entry: the object; its arg is the number of its place. Exit: nothing.
 */
void ItemBoxInit(ItemBox *o) {
    ItemBoxPlace *place;

    place = &item_box_places[o->arg];
    o->at.x = place->at.x;
    o->at.y = place->at.y;
    o->at.z = place->at.z;
    o->turn = place->turn;
    o->kind = place->kind;
    if (lesson_tried == 7) {
        o->kind = 1;
    }
    if (lesson_tried == 8) {
        o->kind = 0;
    }
    o->sign = o->at;
    o->sign.y += 0x140000;
    TurnY(&o->box, o->turn);
    o->box.x = o->at.x;
    o->box.y = o->at.y;
    o->box.z = o->at.z;
    SpriteFind(MemoryAddress(loaded_blocks[28]), 0x1E, &o->sprite[0].image, &o->sprite[0].palette);
    if (o->kind == 0) {
        SpriteFind(MemoryAddress(loaded_blocks[28]), 0x20, &o->sprite[2].image, &o->sprite[2].palette);
    } else {
        SpriteFind(MemoryAddress(loaded_blocks[28]), 0x21, &o->sprite[2].image, &o->sprite[2].palette);
    }
    SpriteFind(MemoryAddress(loaded_blocks[28]), 0x22, &o->sprite[3].image, &o->sprite[3].palette);
    ObjectSetUpdate(o, ItemBoxWait);
}
