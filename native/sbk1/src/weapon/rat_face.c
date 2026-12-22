/* The rat face: it comes down over the rider who uses it, takes coins from all
 * the others, and flies off. Its pictures follow a script. */
#include "sbk.h"

typedef struct FaceStep {
    u16 time;        /* the console's frames to show it, less one; bit 0x8000 ends the script */
    u16 flags;       /* FACE_ bits */
    u16 image;
} FaceStep;

typedef struct RatFace {
    OBJECT_HEAD(RatFace); /* arg is the rider who used it */
    Vec3i pos;
    Vec3i above;     /* its place seen from the rider */
    FaceStep *step;
    s16 time;
    s16 flags;
    Mtx *mtx;
    s16 unread_half; /* set to 0 and never read */
    const SbkPalette *palette;
    const SbkImage *image;
    s32 unread_word; /* set to 0 and never read */
    s32 height;      /* on top of above */
    s32 speed;
    u8 redo;
    u8 part;         /* 1 between two frames of the script */
} RatFace;
OBJECT_FITS(RatFace);

#define FACE_GO 1    /* time for the next thing it does */
#define FACE_TALL 4  /* the picture is twice as high */
#define FACE_SOUND 8

#define FACE_IMAGES 30 /* in the list of loaded files */
#define BITE 166       /* coins from each rider, in one of the console's frames */

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Xform xform_identity;                  /* no turn, no place */
extern Gfx cutout_setup_dl[];                  /* render mode of a flat cut-out picture */
extern Vtx rat_face_corners[8];                 /* a low square and a high one */
extern FaceStep rat_face_script[];             /* the script */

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
 * WHAT IT DOES: Moves the face's script on by one of the console's frames.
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
    Xform turn;

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y + o->height;
        o->pos.z += riders[o->arg].drawn_pos.z;
        o->height += TickStep(o->speed) - TickRest(0x10000);
        o->speed += TickStep(0x10000);
        if (o->height > 0x300000) {
            ObjectFree((Object *)o);
            return;
        }
    }
    DrawQueueAdd(&scene_draw_list_4, RatFaceDraw, o);
}

/*
 * @routine 80064914 RatFaceTakeCoins
 * WHAT IT DOES: Takes the coins: up to 166 in two ticks from every other rider in the
 *   race, given to the one who used the face.
 * HOW: The script moves on in every second tick, and only then its flags count: before,
 *   they are still those of the hop. Runs until it says go, with a sound where it asks for one.
 * Entry: the face. Exit: the riders' coins.
 */
void RatFaceTakeCoins(RatFace *o) {
    Xform turn;
    s32 i;
    s32 bite;

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y;
        o->pos.z += riders[o->arg].drawn_pos.z;
        o->part = (o->part + 1) % TICKS(1);
        if (o->part == 0) {
            RatFaceAdvance(o);
        }
        for (i = 0; i < 4; i++) {
            if (riders[i].takes_part != 0 && o->arg != riders[i].number) {
                if (riders[i].coins >= TickStep(BITE)) {
                    bite = TickStep(BITE);
                } else {
                    bite = riders[i].coins;
                }
                riders[i].coins -= bite;
                RiderEarnMoney(&riders[o->arg], bite);
            }
        }
        if (o->part == 0 && (o->flags & FACE_SOUND)) {
            SoundRequestOnce(0x69, &riders[o->arg].drawn_pos, 127, 50);
            o->flags &= 0xFFFF ^ FACE_SOUND;
        }
        if (o->part == 0 && (o->flags & FACE_GO)) {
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
    Xform turn;

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y + o->height;
        o->pos.z += riders[o->arg].drawn_pos.z;
        o->speed += TickStep(-0x10000);
        o->height += TickStep(o->speed) + TickRest(-0x10000);
        if (o->height <= 0) {
            o->height = 0;
            SoundRequestOnce(0x68, &riders[o->arg].drawn_pos, 127, 50);
            RatFaceAdvance(o);
            o->part = 0;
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
    Xform turn;

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y;
        o->pos.z += riders[o->arg].drawn_pos.z;
        o->part = (o->part + 1) % TICKS(1);
        if (o->part == 0) {
            RatFaceAdvance(o);
        }
        if (o->part == 0 && o->flags != 0) {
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
    Xform turn;

    if (race_paused == 0) {
        TurnXY(&turn, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turn, &o->above, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y + o->height;
        o->pos.z += riders[o->arg].drawn_pos.z;
        o->height += TickStep(o->speed) - TickRest(-0x10000);
        o->speed += TickStep(-0x10000);
        if (o->height <= 0) {
            o->height = 0;
            o->part = 0;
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
    o->pos = riders[o->arg].drawn_pos;
    o->pos.y += o->above.y + o->height;
    RatFaceSetStep(o, rat_face_script);
    SoundRequestOnce(0x66, &riders[o->arg].drawn_pos, 127, 50);
    ObjectSetUpdate(o, RatFaceDrop);
}
