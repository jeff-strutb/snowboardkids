/* The usual shadow of an actor: a dark square under it that lies flat at the
 * height 0 and fades as the actor rises. */
#include "sbk2.h"

#define SHADOW_SIDE 0x1CA00 /* from the middle to a side, for each step of size */
#define SHADOW_STATE 0x200 /* what the drawing is set for while shadows are drawn */
#define G_QUAD 0x07
#define gSPQuad(pkt, a, b, c, d) \
    gRaw(pkt, _SHIFTL(G_QUAD, 24, 8) | TRIANGLE(a, b, c), TRIANGLE(a, c, d))

typedef struct View {
    u8 pad00[0x16];
    /* 0x16 */ u16 number;
    u8 pad18[0xC2];
    /* 0xDA */ u16 id;
} View;

/* A model's display lists, by the order they are drawn in. */
typedef struct ModelLists {
    s32 unk0;
    void *solid;
    void *clear;
    void *over;
} ModelLists; /* 0x10 */

typedef struct ModelPart {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelLists *lists;
    /* 0x24 */ void *display;
    /* 0x28 */ void *texture;
    /* 0x2C */ void *palette;
    /* 0x30 */ void *matrix;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} ModelPart; /* 0x3C */

/* One part's movement: where the last key left it, and where it is now. */
typedef struct Joint {
    /* 0x00 */ Xform from;
    /* 0x20 */ Xform now;
    /* 0x40 */ void *keys;
    /* 0x44 */ void *places;
    /* 0x48 */ u16 time;
    /* 0x4A */ u16 left;
} Joint; /* 0x4C */

typedef struct Sprite {
    void *pictures;
    s16 kind;
    u8 unk6;
    u8 pad07[0x45];
} Sprite; /* 0x4C */

/* A picture lying on the ground. */
typedef struct GroundPicture {
    /* 0x00 */ void *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ void *pictures;
    /* 0x14 */ s16 picture;
    /* 0x16 */ u8 alpha;
    /* 0x17 */ u8 pad17;
    u8 pad18[0x10];
    /* 0x28 */ s32 wide;
    /* 0x2C */ s32 deep;
    /* 0x30 */ s16 pad30;
    /* 0x32 */ s16 pad32;
} GroundPicture; /* 0x34 */

typedef struct FaceSet {
    /* 0x00 */ s32 display_rom;
    /* 0x04 */ s32 display_end;
    /* 0x08 */ s32 texture_rom;
    /* 0x0C */ s32 texture_end;
    /* 0x10 */ u16 texture_size;
    /* 0x12 */ u8 pad12;
    /* 0x13 */ s8 count;
    /* 0x14 */ ModelLists *lists;
} FaceSet; /* 0x18 */

typedef struct Actor {
    /* 0x000 */ ModelPart *parts;
    /* 0x004 */ Joint *joints;
    /* 0x008 */ void *motions;
    /* 0x00C */ s16 kind;
    /* 0x00E */ s16 part_count;
    /* 0x010 */ View *view;
    /* 0x014 */ s16 last_motion;
    /* 0x016 */ s16 motion;
    /* 0x018 */ Xform at;
    /* 0x038 */ s16 next_motion;   /* what follows the motion once, -1 none */
    /* 0x03A */ s16 way_motion;    /* what leads from the last motion into it, -1 none */
    /* 0x03C */ s8 ended;
    /* 0x03D */ s8 signal;         /* what its own task is told to do */
    /* 0x03E */ s8 times;          /* how often the motion is still played, -1 for ever */
    /* 0x03F */ s8 shown;
    /* 0x040 */ s32 pad40;
    /* 0x044 */ s32 lift;
    /* 0x048 */ s32 pad48;
    /* 0x04C */ s16 held;
    /* 0x04E */ s8 held_shown;
    /* 0x04F */ s8 shadow_size;
    /* 0x050 */ u8 pad50[0x30];
    /* 0x080 */ Vtx *corners;
    /* 0x084 */ Mtx *matrix;
    /* 0x088 */ s8 visible;
    /* 0x089 */ u8 flags;
    /* 0x08A */ s16 last_frames;
    /* 0x08C */ s16 frames;
    /* 0x08E */ s16 last_of_chain;
    /* 0x090 */ s32 parts_done;    /* a bit for each part whose motion is over */
    /* 0x094 */ s8 face;
    /* 0x095 */ s8 rounds;
    /* 0x096 */ u8 alpha;
    /* 0x097 */ s8 no_shadow;
    /* 0x098 */ ModelPart *face_part;
    /* 0x09C */ FaceSet *face_set;
    /* 0x0A0 */ ModelLists *face_lists;
    /* 0x0A4 */ Sprite sprite;
    /* 0x0F0 */ Xform tilt;
    /* 0x110 */ s32 parts_shown;   /* a bit for each part */
    /* 0x114 */ void *pad114;
    /* 0x118 */ void *pad118;
    /* 0x11C */ void *extra;
    /* 0x120 */ void *shadow_pictures;
    /* 0x124 */ GroundPicture shadow;
    /* 0x158 */ s32 shadow_y;
    /* 0x15C */ s8 flat_shadow;
} Actor; /* 0x160 */

extern Gfx actor_shadow_setup[];   /* sets the drawing for shadows */
extern Xform identity_matrix;   /* no turn, at the origin */
extern Gfx *draw_list_end;    /* where the next drawing command goes */
extern s16 drawn_last;     /* what the drawing is set for */

s32 ActorHasBoard(Actor *a);
void TurnScale(Xform *at, s16 x, s16 y, s16 z);
void MatrixFromXformSmall(Xform *from, Mtx *to);
s32 LengthOfLine(s32 x, s32 y, s32 z);
void *PictureAlloc(s32 size);

/*
 * @routine 80002C70 ActorShadowDraw
 * WHAT IT DOES: Draws an actor's shadow.
 * HOW: Four corners around the middle, half as wide as the kind says; how dark they are goes down by a step for each unit the actor is above 0. Lies under the body, or under the actor when it has a board, sized as the actor is, at the height 0.
 * Entry: the actor. Exit: nothing.
 */
void ActorShadowDraw(Actor *a) {
    Xform at;
    s32 height;
    s32 alpha;
    s32 corner;
    s32 i;
    s32 wide;
    s32 high;
    s32 deep;
    s32 side;

    at = identity_matrix;
    if (a->shadow_size > 0) {
        a->corners = PictureAlloc(4 * sizeof(Vtx));
        height = a->at.t.y;
        if (height < 0) {
            height = 0;
        }
        alpha = 80 - (height >> 16);
        alpha = alpha * a->alpha >> 8;
        if (alpha >= 2) {
            side = SHADOW_SIDE;
            corner = a->shadow_size * side;
            if (a->corners != NULL) {
                a->corners[0].v.ob[0] = -corner >> 14;
                a->corners[0].v.ob[2] = -corner >> 14;
                a->corners[1].v.ob[0] = -corner >> 14;
                a->corners[1].v.ob[2] = corner >> 14;
                a->corners[2].v.ob[0] = corner >> 14;
                a->corners[2].v.ob[2] = corner >> 14;
                a->corners[3].v.ob[0] = corner >> 14;
                a->corners[3].v.ob[2] = -corner >> 14;
                for (i = 0; i < 4; i++) {
                    a->corners[i].v.ob[1] = 0;
                    a->corners[i].v.cn[0] = 0;
                    a->corners[i].v.cn[1] = 0;
                    a->corners[i].v.cn[2] = 0;
                    a->corners[i].v.cn[3] = alpha;
                }
                a->corners[0].v.tc[0] = -0x20;
                a->corners[0].v.tc[1] = -0x20;
                a->corners[1].v.tc[0] = -0x20;
                a->corners[1].v.tc[1] = 0x3E0;
                a->corners[2].v.tc[0] = 0x3E0;
                a->corners[2].v.tc[1] = 0x3E0;
                a->corners[3].v.tc[0] = 0x3E0;
                a->corners[3].v.tc[1] = -0x20;
            }
            a->matrix = PictureAlloc(sizeof(Mtx));
            if (a->matrix != NULL) {
                wide = LengthOfLine(a->at.m[0][0], a->at.m[1][0], a->at.m[2][0]);
                high = LengthOfLine(a->at.m[0][1], a->at.m[1][1], a->at.m[2][1]);
                deep = LengthOfLine(a->at.m[0][2], a->at.m[1][2], a->at.m[2][2]);
                TurnScale(&at, wide, high, deep);
                if (a->parts != NULL && ActorHasBoard(a) == 0) {
                    at.t = a->parts->at.t;
                } else {
                    at.t = a->at.t;
                }
                at.t.y = 0;
                MatrixFromXformSmall(&at, a->matrix);
            }
            if (a->corners != NULL && a->matrix != NULL) {
                gSPMatrix(draw_list_end++, a->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                if (drawn_last != SHADOW_STATE) {
                    drawn_last = SHADOW_STATE;
                    gSPDisplayList(draw_list_end++, actor_shadow_setup);
                }
                gSPVertex(draw_list_end++, a->corners, 4, 0);
                gSPQuad(draw_list_end++, 0, 1, 2, 3);
            }
        }
    }
}
