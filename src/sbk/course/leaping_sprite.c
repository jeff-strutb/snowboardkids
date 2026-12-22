/* A flat picture that leaps out of the ground of a course again and again: it
 * flies off along a fixed heading, falls, and after a while of random length
 * starts over from its place. */
#include "sbk.h"

typedef struct Leaper {
    OBJECT_HEAD(Leaper);   /* arg: which of the places */
    Vec3i pos;             /* 0x18 */
    Vec3i speed;           /* 0x24: before the turn to its heading */
    void *texels;          /* 0x30 */
    void *palette;         /* 0x34 */
    s16 timer;             /* 0x38 */
    u8 pad3A[2];
    Mtx *mtx;              /* 0x3C */
    s8 rebuild;            /* 0x40: the matrix is to be made */
} Leaper;

#define HEADING 0x6D0

extern s16 loaded_blocks[];         /* handles of the loaded files */
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *scene_draw_list_5;
extern u8 first_view_of_frame;            /* set while matrices are to be made anew */
extern Mtx *billboard_mtx;          /* the view being drawn */
extern Vtx leaping_sprite_corners[4];
extern Vec3i leaping_sprite_places[];       /* the places */
extern Gfx flat_drawing_begin[];
extern Gfx flat_drawing_end[];
extern Xform xform_identity;         /* the identity */

s32 RandomDraw(void);
void *MemoryAddress(s32 handle);
void SpriteFind(void *sheet, u16 image, void **texels, void **palette);
void DrawQueueAdd();
Mtx *MatrixMake(Xform *x);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate();
void TurnY(Xform *x, s16 angle);
void TurnPoint(Xform *x, Vec3i *in, Vec3i *out);
void LeapingSpriteWait(Leaper *o);

/*
 * @routine 80055C7C LeapingSpriteDraw
 * WHAT IT DOES: Draws the leaping picture when it can be seen.
 * HOW: Makes its matrix, the identity moved to its place, then loads the
 *   32 by 32 picture and draws four corners. The flag that asks for a new
 *   matrix is never cleared, so one is made at every call.
 * Entry: the object. Exit: nothing.
 */
void LeapingSpriteDraw(Leaper *o) {
    Xform place;

    if (first_view_of_frame != 0) {
        o->rebuild = 1;
    }
    if (ViewDrawsPoint(&o->pos) != 0) {
        if (o->rebuild != 0) {
            place = xform_identity;
            place.x = o->pos.x;
            place.y = o->pos.y;
            place.z = o->pos.z;
            o->mtx = MatrixMake(&place);
        }
        if (o->mtx != NULL) {
            gSPDisplayList(gfx_next++, flat_drawing_begin);
            gDPLoadTextureBlock_4b(gfx_next++, o->texels, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, leaping_sprite_corners, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
            gSPDisplayList(gfx_next++, flat_drawing_end);
        }
    }
}

/*
 * @routine 80055FA4 LeapingSpriteFly
 * WHAT IT DOES: Flies the leaping picture for as long as its timer runs.
 * HOW: Turns its speed to the heading and adds it to the place, then pulls the
 *   speed down. When the time is up it waits a random while in LeapingSpriteWait;
 *   this last frame still moves and draws it.
 * Entry: the object. Exit: nothing.
 */
void LeapingSpriteFly(Leaper *o) {
    Vec3i step;
    Xform turn;

    o->timer--;
    if (o->timer == 0) {
        o->timer = RandomDraw() + 30;
        ObjectSetUpdate(o, LeapingSpriteWait);
    }
    TurnY(&turn, HEADING);
    TurnPoint(&turn, &o->speed, &step);
    o->pos.x += step.x;
    o->pos.y += step.y;
    o->pos.z += step.z;
    o->speed.y -= 0x4000;
    DrawQueueAdd(&scene_draw_list_5, LeapingSpriteDraw, o);
}

/*
 * @routine 80056070 LeapingSpriteWait
 * WHAT IT DOES: Waits, out of sight, then starts a leap.
 * HOW: At the timer's end puts the picture back at its place with a speed
 *   straight ahead and 90 frames to fly.
 * Entry: the object. Exit: nothing.
 */
void LeapingSpriteWait(Leaper *o) {
    o->timer--;
    if (o->timer == 0) {
        o->timer = 90;
        o->pos = leaping_sprite_places[o->arg];
        o->speed.x = 0;
        o->speed.y = 0;
        o->speed.z = -0x100000;
        ObjectSetUpdate(o, LeapingSpriteFly);
    }
}

/*
 * @routine 800560F4 LeapingSpriteInit
 * WHAT IT DOES: Sets up a leaping picture.
 * HOW: The first leap comes later the higher its number, so that they do not
 *   leap together. Finds the picture, number arg + 3 of its sheet.
 * Entry: the object. Exit: nothing.
 */
void LeapingSpriteInit(Leaper *o) {
    o->timer = o->arg * 30 + 30;
    SpriteFind(MemoryAddress(loaded_blocks[0x1D]), o->arg + 3, &o->texels, &o->palette);
    ObjectSetUpdate(o, LeapingSpriteWait);
}
