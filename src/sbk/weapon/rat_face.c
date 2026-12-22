/* The rat face: it comes down over the rider who uses it, takes coins from all
 * the others, and flies off. Its pictures follow a script. */
#include "sbk.h"

typedef struct FaceStep {
    u16 time;        /* frames to show it, less one; bit 0x8000 ends the script */
    u16 flags;       /* FACE_ bits */
    u16 image;
} FaceStep;

typedef struct RatFace {
    OBJECT_HEAD(RatFace); /* arg is the rider who used it */
    Vec3i pos;       /* 0x18 */
    Vec3i above;     /* 0x24: its place seen from the rider */
    FaceStep *step;  /* 0x30 */
    s16 time;        /* 0x34 */
    s16 flags;       /* 0x36 */
    Mtx *mtx;        /* 0x38 */
    s16 unread_half; /* 0x3C: set to 0 and never read */
    s16 pad3E;
    void *palette;   /* 0x40 */
    void *image;     /* 0x44 */
    s32 pad48;
    s32 unread_word; /* 0x4C: set to 0 and never read */
    s32 height;      /* 0x50: on top of above */
    s32 speed;       /* 0x54 */
    u8 redo;         /* 0x58 */
} RatFace;

#define FACE_GO 1    /* time for the next thing it does */
#define FACE_TALL 4  /* the picture is twice as high */
#define FACE_SOUND 8

#define FACE_IMAGES 30 /* in the list of loaded files */
#define BITE 166       /* coins from each rider, each frame */

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern Mtx *billboard_mtx;                   /* turns a flat picture towards the eye */
extern Xform xform_identity;                  /* no turn, no place */
extern Gfx cutout_setup_dl[];                  /* render mode of a flat cut-out picture */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_4;                  /* draw list */
extern Vtx rat_face_corners[8];                 /* a low square and a high one */
extern FaceStep rat_face_script[];             /* the script */

void *MemoryAddress(s16 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);
void RiderEarnMoney(Player *p, s32 coins);
void TurnXY(Xform *to, s16 pitch, s16 yaw);
void TurnPoint(Xform *by, Vec3i *from, Vec3i *to);

/*
 * @routine 800643B4 RatFaceSetStep
 * WHAT IT DOES: Shows a step of the face's script.
 * HOW: Takes its time and flags and finds its picture.
 * Entry: the face, the step. Exit: nothing.
 */
void RatFaceSetStep(RatFace *o, FaceStep *step) {
    o->step = step;
    o->time = step->time;
    o->flags = step->flags;
    SpriteFind(MemoryAddress(loaded_blocks[FACE_IMAGES]), step->image, &o->image, &o->palette);
}

/*
 * @routine 80064414 RatFaceAdvance
 * WHAT IT DOES: Moves the face's script on by a frame.
 * HOW: Counts the step's time down, then takes the next step.
 * Entry: the face. Exit: 1 when the script is over, else 0; no caller looks.
 */
s32 RatFaceAdvance(RatFace *o) {
    if ((o->time & 0x7FFF) == 0) {
        if (o->time & 0x8000) {
            return 1;
        }
        RatFaceSetStep(o, o->step + 1);
    } else {
        o->time--;
    }
    return 0;
}

/*
 * @routine 80064470 RatFaceDraw
 * WHAT IT DOES: Draws the face.
 * HOW: A 16 colour picture 32 wide on a square turned to the eye; tall pictures
 *   have corners of their own.
 * Entry: the face. Exit: nothing.
 */
void RatFaceDraw(RatFace *o) {
    s32 unused;
    Xform turn;
    s32 height;
    s32 first;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        turn = xform_identity;
        turn.x = o->pos.x;
        turn.y = o->pos.y;
        turn.z = o->pos.z;
        o->mtx = MatrixMake(&turn);
    }
    if (o->mtx != NULL) {
        height = 32;
        if (o->flags & FACE_TALL) {
            height = 64;
            first = 4;
        } else {
            first = 0;
        }
        gSPDisplayList(gfx_next++, cutout_setup_dl);
        gDPLoadTextureBlock_4b(gfx_next++, o->image, G_IM_FMT_CI, 32, height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(gfx_next++, &rat_face_corners[first], 4, 0);
        gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
    }
}

/*
 * @routine 800647E0 RatFaceLeave
 * WHAT IT DOES: Flies the face off upwards, then is done.
 * HOW: Faster and faster over its rider's head, until it is 48 units up.
 * Entry: the face. Exit: nothing.
 */
void RatFaceLeave(RatFace *o) {
    s32 unused;
    Xform turn;
    s32 unused_words[2];

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y + o->height;
        o->pos.z += riders[o->arg].drawn_pos.z;
        o->height += o->speed;
        o->speed += 0x10000;
        if (o->height > 0x300000) {
            ObjectFree(o);
            return;
        }
    }
    DrawQueueAdd(&scene_draw_list_4, RatFaceDraw, o);
}

/*
 * @routine 80064914 RatFaceTakeCoins
 * WHAT IT DOES: Takes the coins: up to 166 a frame from every other rider in the
 *   race, given to the one who used the face.
 * HOW: Runs until the script says go, with a sound where it asks for one.
 * Entry: the face. Exit: the riders' coins.
 */
void RatFaceTakeCoins(RatFace *o) {
    s32 unused;
    Xform turn;
    s32 i;
    s32 bite;

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y;
        o->pos.z += riders[o->arg].drawn_pos.z;
        RatFaceAdvance(o);
        for (i = 0; i < 4; i++) {
            if (riders[i].takes_part != 0 && o->arg != riders[i].number) {
                if (riders[i].coins >= BITE) {
                    bite = BITE;
                } else {
                    bite = riders[i].coins;
                }
                riders[i].coins -= bite;
                RiderEarnMoney(&riders[o->arg], bite);
            }
        }
        if (o->flags & FACE_SOUND) {
            SoundRequestOnce(0x69, &riders[o->arg].drawn_pos, 127, 50);
            o->flags &= 0xFFFF ^ FACE_SOUND;
        }
        if (o->flags & FACE_GO) {
            o->speed = 0;
            o->height = 0;
            SoundRequestOnce(0x6A, &riders[o->arg].drawn_pos, 127, 50);
            ObjectSetUpdate(o, RatFaceLeave);
        }
    }
    DrawQueueAdd(&scene_draw_list_4, RatFaceDraw, o);
}

/*
 * @routine 80064B28 RatFaceHop
 * WHAT IT DOES: Lets the face hop up and come down again, then it starts to
 *   take.
 * HOW: Falls under its weight on to its place above the rider.
 * Entry: the face. Exit: nothing.
 */
void RatFaceHop(RatFace *o) {
    s32 unused;
    Xform turn;
    s32 unused_words[2];

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y + o->height;
        o->pos.z += riders[o->arg].drawn_pos.z;
        o->speed -= 0x10000;
        o->height += o->speed;
        if (o->height <= 0) {
            o->height = 0;
            SoundRequestOnce(0x68, &riders[o->arg].drawn_pos, 127, 50);
            RatFaceAdvance(o);
            ObjectSetUpdate(o, RatFaceTakeCoins);
        }
    }
    DrawQueueAdd(&scene_draw_list_4, RatFaceDraw, o);
}

/*
 * @routine 80064C68 RatFaceHold
 * WHAT IT DOES: Holds the face over its rider until the script says go.
 * HOW: Then gives it a push of five units upwards.
 * Entry: the face. Exit: nothing.
 */
void RatFaceHold(RatFace *o) {
    s32 unused;
    Xform turn;
    s32 unused_words[2];

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y;
        o->pos.z += riders[o->arg].drawn_pos.z;
        RatFaceAdvance(o);
        if (o->flags != 0) {
            ObjectSetUpdate(o, RatFaceHop);
            o->speed = 0x50000;
            o->height += o->speed;
        }
    }
    DrawQueueAdd(&scene_draw_list_4, RatFaceDraw, o);
}

/*
 * @routine 80064D88 RatFaceDrop
 * WHAT IT DOES: Drops the face from above on to its place over the rider.
 * HOW: Faster and faster, from 48 units up.
 * Entry: the face. Exit: nothing.
 */
void RatFaceDrop(RatFace *o) {
    s32 unused;
    Xform turn;
    s32 unused_words[2];

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y + o->height;
        o->pos.z += riders[o->arg].drawn_pos.z;
        o->height += o->speed;
        o->speed -= 0x10000;
        if (o->height <= 0) {
            o->height = 0;
            ObjectSetUpdate(o, RatFaceHold);
        }
    }
    DrawQueueAdd(&scene_draw_list_4, RatFaceDraw, o);
}

/*
 * @routine 80064EAC RatFaceInit
 * WHAT IT DOES: Starts a rat face for the rider in arg.
 * HOW: 40 units over him and 48 more to fall, at the start of its script.
 * Entry: the face. Exit: nothing.
 */
void RatFaceInit(RatFace *o) {
    o->above.x = 0;
    o->above.y = 0x280000;
    o->above.z = 0;
    o->unread_half = 0;
    o->unread_word = 0;
    o->height = 0x300000;
    o->speed = 0;
    RatFaceSetStep(o, rat_face_script);
    SoundRequestOnce(0x66, &riders[o->arg].drawn_pos, 127, 50);
    ObjectSetUpdate(o, RatFaceDrop);
}
