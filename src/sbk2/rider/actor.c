/* The actors: every figure and thing that is shown outside a race, in a menu
 * or a scene. One record of a kind, its parts, their motion, its face, what it
 * holds, its shadow. */
#include "sbk2.h"

enum { PART_HEAD = 8, PART_BOARD = 16, PART_HELD = 17, PART_MAX = 32 };
enum { FLAG_LOCKED = 1, FLAG_FORCED = 2 };
enum { FACE_DISPLAY = 0, FACE_TEXTURE = 1, FACE_LISTS = 2 };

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
    /* 0x17 */ u8 flip;
    u8 pad18[0x10];
    /* 0x28 */ s32 wide;
    /* 0x2C */ s32 deep;
    /* 0x30 */ s16 roll;
    /* 0x32 */ s16 palette;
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
    /* 0x040 */ s32 cleared_at_start;
    /* 0x044 */ s32 lift;
    /* 0x048 */ s32 also_cleared;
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
    /* 0x114 */ void *flash_sheet;
    /* 0x118 */ void *flash_corners;
    /* 0x11C */ void *extra;
    /* 0x120 */ void *shadow_pictures;
    /* 0x124 */ GroundPicture shadow;
    /* 0x158 */ s32 shadow_y;
    /* 0x15C */ s8 flat_shadow;
} Actor; /* 0x160 */

typedef struct ActorKind {
    /* 0x00 */ char name[8];
    /* 0x08 */ s32 display_rom;
    /* 0x0C */ s32 display_end;
    /* 0x10 */ s32 texture_rom;
    /* 0x14 */ s32 texture_end;
    /* 0x18 */ s32 texture_size;
    /* 0x1C */ ModelLists *lists;
    /* 0x20 */ s8 part_count;
    /* 0x21 */ s8 rider;           /* whose model it takes when it has none of its own, or -1 */
    /* 0x22 */ s16 motion_count;
    /* 0x24 */ s32 motion_rom;
    /* 0x28 */ s32 motion_end;
    /* 0x2C */ s32 motion_size;
    /* 0x30 */ s8 motion_set;
    /* 0x31 */ u8 shadow_size;
    /* 0x34 */ s32 extra_rom;
    /* 0x38 */ s32 extra_end;
    /* 0x3C */ s32 extra_size;
    /* 0x40 */ void (*update)();   /* the routine of its own task, or NULL */
    /* 0x44 */ FaceSet *face_sets;
    /* 0x48 */ s8 face_set_count;
    /* 0x49 */ s8 fades;           /* 1: drawn see-through */
} ActorKind; /* 0x4C */

typedef struct HeldKind {
    /* 0x00 */ s32 display_rom;
    /* 0x04 */ s32 display_end;
    /* 0x08 */ s32 texture_rom;
    /* 0x0C */ s32 texture_end;
    /* 0x10 */ s32 texture_size;
    /* 0x14 */ ModelLists *lists;
} HeldKind; /* 0x18 */

/* In what order the parts are placed, and what each hangs on. */
typedef struct PartLink {
    u8 part;
    u8 parent; /* 0xFF: the actor itself */
} PartLink;

typedef struct Texture {
    void *image;
    u16 *palette;
    u16 width;
    u16 height;
} Texture;

typedef struct PictureInfo {
    u8 pad00[0x24];
    /* 0x24 */ void *image;
    /* 0x28 */ void *palette;
    /* 0x2C */ u8 width;
    /* 0x2D */ u8 height;
} PictureInfo;

extern HeldKind held_kinds[];
extern s32 held_kind_count;      /* how many things there are to hold */
extern ActorKind actor_kinds[];
extern s32 actor_kind_count;      /* how many kinds of actor there are */
extern char actor_no_name[];   /* seven spaces */
extern u8 actor_flat_shadow_corners[];     /* the corners of a shadow */
extern Xform identity_matrix;    /* no turn, at the origin */
extern u8 actor_shadow_picture_file[], actor_shadow_picture_file_end[]; /* the shadow's picture in the ROM */

void *TaskStart();
void BillboardAddFaded(u16 view, GroundPicture *picture);
void SpriteOpen(Sprite *sprite, s16 kind);
void SpriteClose(Sprite *sprite);
void *FlashSheetLoad(void);
void *FlashCornersLoad(void);
void *FlashSheetFree(void *block);
void *FlashCornersFree(void *block);
void SheetFindPicture(void *pictures, u16 picture, Texture *to);
void SoundOnceFullLowEcho(s32 unused);
void *RiderModelsLoad(s16 rider, s16 set);
void *RiderPicturesLoad(s16 rider, s16 set);
void *RiderMotionsLoad(s16 set);
ModelLists *RiderPlainListsFind(s16 rider, s16 set);
void *BoardModelLoad(s16 board);
void *BoardPicturesLoad(s16 board);
void *BoardPaintLoad(s16 colors);
ModelLists *BoardListsFind(s16 board);
void MotionStart(void *motions, s16 motion, s16 part, Joint *joint);
void MotionPart(Joint *joint, u16 share);
s32 MotionStepRepeat(void *motions, s16 motion, s16 part, Joint *joint);
PartLink *MotionLinksFind(void *motions, s16 motion);
s32 MotionBoneCount(void *motions, s16 motion);
void ModelShow(u16 view, ModelPart *part);
void FadedModelShow(u16 view, ModelPart *part);
void XformJoin(Xform *a, Xform *b, Xform *to);
s32 LengthOfLine(s32 x, s32 y, s32 z);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *what);
void ActorShadowDraw();

void *ActorFaceFile(s16 kind, s16 set, s16 what);
void *ActorLoadExtra(Actor *a);
s32 ActorHasBoard(Actor *a);
s32 ActorKindUsesRider(s16 kind);
Actor *ActorMake(s32 kind, View *view, s8 set, s8 board, s8 colors, s16 held);
void ActorOpen(Actor *a, s32 kind, View *view, s8 set, s8 board, s8 colors, s16 held);
Actor *ActorClose(Actor *a);
void ActorPlayChain(Actor *a, s16 motion, s16 next, s8 times, s16 way);
void ActorStartMotion(Actor *a, s16 motion, s16 next, s8 times, s16 way, s8 forced);
s32 ActorStep(Actor *a);
s32 ActorStepShare(Actor *a, s16 share);

/*
 * @routine 800014F0 ActorEndTask
 * WHAT IT DOES: Tells an actor's own task to end. Nothing is known to reach it.
 * HOW: Sets the mark the task looks at.
 * Entry: the actor. Exit: nothing.
 */
void ActorEndTask(Actor *a) {
    a->ended = 1;
}

/*
 * @routine 800014FC ActorSetShadowHeight
 * WHAT IT DOES: Sets the height an actor's flat shadow lies at.
 * HOW: Stores it.
 * Entry: the actor, the height. Exit: nothing.
 */
void ActorSetShadowHeight(Actor *a, s32 y) {
    a->shadow_y = y;
}

/*
 * @routine 80001504 ActorUseUsualShadow
 * WHAT IT DOES: Gives an actor its usual shadow. Nothing is known to reach it.
 * HOW: Clears the mark for the other one.
 * Entry: the actor. Exit: nothing.
 */
void ActorUseUsualShadow(Actor *a) {
    a->flat_shadow = 0;
}

/*
 * @routine 8000150C ActorUseFlatShadow
 * WHAT IT DOES: Gives an actor a shadow that stays on the ground at a height of its own.
 * HOW: Sets the mark.
 * Entry: the actor. Exit: nothing.
 */
void ActorUseFlatShadow(Actor *a) {
    a->flat_shadow = 1;
}

/*
 * @routine 80001518 ActorHideShadow
 * WHAT IT DOES: Takes an actor's shadow away.
 * HOW: Sets the mark.
 * Entry: the actor. Exit: nothing.
 */
void ActorHideShadow(Actor *a) {
    a->no_shadow = 1;
}

/*
 * @routine 80001524 ActorShowShadow
 * WHAT IT DOES: Gives an actor its shadow back.
 * HOW: Clears the mark.
 * Entry: the actor. Exit: nothing.
 */
void ActorShowShadow(Actor *a) {
    a->no_shadow = 0;
}

/*
 * @routine 8000152C ActorSetAlpha
 * WHAT IT DOES: Sets how solid an actor is.
 * HOW: Stores it; only a kind that is drawn see-through shows it, and every shadow.
 * Entry: the actor, 0 to 255. Exit: nothing.
 */
void ActorSetAlpha(Actor *a, u8 alpha) {
    a->alpha = alpha;
}

/*
 * @routine 80001534 ActorGetAlpha
 * WHAT IT DOES: Tells how solid an actor is.
 * HOW: Reads it.
 * Entry: the actor. Exit: 0 to 255.
 */
u8 ActorGetAlpha(Actor *a) {
    return a->alpha;
}

/*
 * @routine 8000153C ActorSetPlace
 * WHAT IT DOES: Puts an actor somewhere.
 * HOW: Copies turn and place, if there is an actor.
 * Entry: the actor or NULL, where. Exit: nothing.
 */
void ActorSetPlace(Actor *a, Xform *at) {
    if (a != NULL) {
        a->at = *at;
    }
}

/*
 * @routine 80001560 ActorKindCount
 * WHAT IT DOES: Tells how many kinds of actor there are. Nothing is known to reach it.
 * HOW: Reads the count.
 * Entry: nothing. Exit: 117.
 */
s32 ActorKindCount(void) {
    return actor_kind_count;
}

/*
 * @routine 8000156C ActorGetPlace
 * WHAT IT DOES: Tells where an actor is. Nothing is known to reach it.
 * HOW: Gives the record in the actor.
 * Entry: the actor. Exit: its turn and place.
 */
Xform *ActorGetPlace(Actor *a) {
    return &a->at;
}

/*
 * @routine 80001574 ActorKindMotionCount
 * WHAT IT DOES: Tells how many motions a kind of actor has. Nothing is known to reach it.
 * HOW: Reads the table.
 * Entry: the kind. Exit: the count.
 */
s16 ActorKindMotionCount(s16 kind) {
    return actor_kinds[kind].motion_count;
}

/*
 * @routine 800015A0 ActorKindPartCount
 * WHAT IT DOES: Tells how many parts a kind of actor has. Nothing is known to reach it.
 * HOW: Reads the table.
 * Entry: the kind. Exit: the count.
 */
s8 ActorKindPartCount(s16 kind) {
    return actor_kinds[kind].part_count;
}

/*
 * @routine 800015CC ActorSetSignal
 * WHAT IT DOES: Tells an actor's own task what to do.
 * HOW: Stores the signal; its meaning is up to the kind.
 * Entry: the actor, the signal. Exit: nothing.
 */
void ActorSetSignal(Actor *a, s8 signal) {
    a->signal = signal;
}

/*
 * @routine 800015D4 ActorSignal
 * WHAT IT DOES: Tells what an actor's own task was told. Nothing is known to reach it.
 * HOW: Reads the signal.
 * Entry: the actor. Exit: the signal.
 */
s8 ActorSignal(Actor *a) {
    return a->signal;
}

/*
 * @routine 800015DC ActorFixedNumberFirst
 * WHAT IT DOES: Gives a fixed number the scenes ask for; what it stands for is not known.
 * HOW: A constant.
 * Entry: nothing. Exit: 0x98.
 */
s32 ActorFixedNumberFirst(void) {
    return 0x98;
}

/*
 * @routine 800015E4 ActorFixedNumberSecond
 * WHAT IT DOES: Gives a second fixed number the scenes ask for; what it stands for is not known.
 * HOW: A constant.
 * Entry: nothing. Exit: 0x9B.
 */
s32 ActorFixedNumberSecond(void) {
    return 0x9B;
}

/*
 * @routine 800015EC ActorFixedSixFirst
 * WHAT IT DOES: Gives a fixed number. Nothing is known to reach it.
 * HOW: A constant.
 * Entry: nothing. Exit: 6.
 */
s32 ActorFixedSixFirst(void) {
    return 6;
}

/*
 * @routine 800015F4 ActorFixedSixSecond
 * WHAT IT DOES: Gives a second fixed number. Nothing is known to reach it.
 * HOW: A constant.
 * Entry: nothing. Exit: 6.
 */
s32 ActorFixedSixSecond(void) {
    return 6;
}

/*
 * @routine 800015FC ActorSetVisible
 * WHAT IT DOES: Lets an actor be seen at all, or not.
 * HOW: Stores the mark; an actor is drawn when this one and that of ActorSetShown are set.
 * Entry: the actor, 1 or 0. Exit: nothing.
 */
void ActorSetVisible(Actor *a, s8 visible) {
    a->visible = visible;
}

/*
 * @routine 80001604 ActorSetShown
 * WHAT IT DOES: Shows an actor or hides it.
 * HOW: Stores the mark.
 * Entry: the actor, 1 or 0. Exit: nothing.
 */
void ActorSetShown(Actor *a, s8 shown) {
    a->shown = shown;
}

/*
 * @routine 8000160C ActorShowHeld
 * WHAT IT DOES: Shows what an actor holds, or hides it.
 * HOW: Stores the mark, if the actor holds anything.
 * Entry: the actor, 1 or 0. Exit: nothing.
 */
void ActorShowHeld(Actor *a, s8 shown) {
    if (a->held != -1) {
        a->held_shown = shown;
    }
}

/*
 * @routine 80001624 HeldThingCount
 * WHAT IT DOES: Tells how many things there are to hold. Nothing is known to reach it.
 * HOW: Reads the count.
 * Entry: nothing. Exit: 19.
 */
s32 HeldThingCount(void) {
    return held_kind_count;
}

/*
 * @routine 80001630 ActorSetShadowSize
 * WHAT IT DOES: Sets how large an actor's shadow is. Nothing is known to reach it.
 * HOW: Stores it.
 * Entry: the actor, the size; 5 is a rider's, 0 none. Exit: nothing.
 */
void ActorSetShadowSize(Actor *a, s8 size) {
    a->shadow_size = size;
}

/*
 * @routine 80001638 ActorLastMotionFrames
 * WHAT IT DOES: Tells how long the last motion took. Nothing is known to reach it.
 * HOW: Reads what ActorStepShare counted.
 * Entry: the actor. Exit: frames.
 */
s16 ActorLastMotionFrames(Actor *a) {
    return a->last_frames;
}

/*
 * @routine 80001640 ActorSetLowFlag
 * WHAT IT DOES: Sets the lowest flag of an actor; what it is for is not known.
 * HOW: Sets the bit.
 * Entry: the actor. Exit: nothing.
 */
void ActorSetLowFlag(Actor *a) {
    a->flags |= FLAG_LOCKED;
}

/*
 * @routine 80001650 ActorClearLowFlag
 * WHAT IT DOES: Clears that flag.
 * HOW: Clears the bit.
 * Entry: the actor. Exit: nothing.
 */
void ActorClearLowFlag(Actor *a) {
    a->flags &= ~FLAG_LOCKED;
}

/*
 * @routine 80001660 ActorGetFace
 * WHAT IT DOES: Tells which face an actor makes.
 * HOW: Reads it.
 * Entry: the actor. Exit: the face, -1 for the usual one.
 */
s8 ActorGetFace(Actor *a) {
    return a->face;
}

/*
 * @routine 80001668 ActorFaceCount
 * WHAT IT DOES: Tells how many faces an actor can make.
 * HOW: Reads its set of faces.
 * Entry: the actor. Exit: the count, 0 without a set.
 */
s8 ActorFaceCount(Actor *a) {
    u32 count;
    s16 unused;

    if (a->face_set == NULL) {
        count = 0;
    } else {
        count = a->face_set->count;
    }
    return count;
}

/*
 * @routine 80001688 ActorSetFace
 * WHAT IT DOES: Changes an actor's face.
 * HOW: Stores it, if it has such a one.
 * Entry: the actor, the face; -1 is the usual one. Exit: nothing.
 */
void ActorSetFace(Actor *a, s8 face) {
    if (face < ActorFaceCount(a)) {
        a->face = face;
    }
}

/*
 * @routine 800016E0 ActorShowPart
 * WHAT IT DOES: Shows one part of an actor.
 * HOW: Sets its bit.
 * Entry: the actor, the part. Exit: nothing.
 */
void ActorShowPart(Actor *a, s32 part) {
    a->parts_shown |= 1 << part;
}

/*
 * @routine 800016F8 ActorHidePart
 * WHAT IT DOES: Hides one part of an actor.
 * HOW: Clears its bit.
 * Entry: the actor, the part. Exit: nothing.
 */
void ActorHidePart(Actor *a, s32 part) {
    a->parts_shown &= ~(1 << part);
}

/*
 * @routine 80001714 ActorFaceFile
 * WHAT IT DOES: Finds or loads one file of a kind's faces.
 * HOW: Each clothing of a rider has a set of its own, in a table with the kind.
 * Entry: the kind, the clothing, which of the three. Exit: the file, or NULL when there is none.
 */
void *ActorFaceFile(s16 which, s16 set, s16 what) {
    ActorKind *kind;
    FaceSet *faces;

    kind = &actor_kinds[which];
    if (kind->face_sets != NULL && set < kind->face_set_count) {
        faces = &kind->face_sets[set];
        if (faces != NULL) {
            switch (what) {
            case FACE_DISPLAY:
                return LoadPlain(faces->display_rom, faces->display_end);
            case FACE_TEXTURE:
                return LoadPacked(faces->texture_rom, faces->texture_end, faces->texture_size);
            case FACE_LISTS:
                return faces->lists;
            }
        }
    }
    return NULL;
}

/*
 * @routine 800017F4 ActorIsSeen
 * WHAT IT DOES: Tells whether an actor is seen.
 * HOW: There is one and both its marks are set.
 * Entry: the actor or NULL. Exit: 1 or 0.
 */
int ActorIsSeen(Actor *a) {
    if (a != NULL && a->visible && a->shown) {
        return 1;
    }
    return 0;
}

/*
 * @routine 80001818 ActorLoadExtra
 * WHAT IT DOES: Loads an actor's third file, the pictures of what it does besides its model.
 * HOW: Takes it from the table of kinds; only a few have one.
 * Entry: the actor. Exit: the file, or NULL.
 */
void *ActorLoadExtra(Actor *a) {
    ActorKind *kind;

    kind = &actor_kinds[a->kind];
    if (kind->extra_rom != 0) {
        return LoadPacked(kind->extra_rom, kind->extra_end, kind->extra_size);
    }
    return NULL;
}

/*
 * @routine 80001868 ActorLoadLists
 * WHAT IT DOES: Loads the display lists of an actor's kind.
 * HOW: Takes them from the table of kinds.
 * Entry: the actor. Exit: the file.
 */
void *ActorLoadLists(Actor *a) {
    ActorKind *kind;

    kind = &actor_kinds[a->kind];
    return LoadPlain(kind->display_rom, kind->display_end);
}

/*
 * @routine 800018AC ActorLoadTextures
 * WHAT IT DOES: Loads the textures of an actor's kind.
 * HOW: Takes them from the table of kinds.
 * Entry: the actor. Exit: the file.
 */
void *ActorLoadTextures(Actor *a) {
    ActorKind *kind;

    kind = &actor_kinds[a->kind];
    return LoadPacked(kind->texture_rom, kind->texture_end, kind->texture_size);
}

/*
 * @routine 800018F4 ActorHasBoard
 * WHAT IT DOES: Tells whether an actor has a board.
 * HOW: Looks whether the board's part has a model.
 * Entry: the actor. Exit: 1 or 0.
 */
s32 ActorHasBoard(Actor *a) {
    return a->parts[PART_BOARD].lists != NULL;
}

/*
 * @routine 80001904 ActorKindUsesRider
 * WHAT IT DOES: Tells whether a kind of actor takes a rider's model.
 * HOW: Looks whether it has none of its own.
 * Entry: the kind. Exit: 1 or 0.
 */
s32 ActorKindUsesRider(s16 kind) {
    return actor_kinds[kind].display_rom == 0;
}

/*
 * @routine 80001934 ActorKindName
 * WHAT IT DOES: Tells the name of a kind of actor.
 * HOW: The table starts each kind with it.
 * Entry: the kind, or -1. Exit: the name, spaces for -1.
 */
char *ActorKindName(s32 kind) {
    char *name;

    if (kind == -1) {
        name = actor_no_name;
    } else {
        name = actor_kinds[kind].name;
    }
    return name;
}

/*
 * @routine 80001970 ActorStopMotion
 * WHAT IT DOES: Stops an actor's motion.
 * HOW: Forgets the motion, the last one and all that were to follow.
 * Entry: the actor. Exit: nothing.
 */
void ActorStopMotion(Actor *a) {
    a->last_motion = -1;
    a->motion = -1;
    a->way_motion = -1;
    a->next_motion = -1;
    a->last_of_chain = -1;
}

/*
 * @routine 8000198C ActorMakePlain
 * WHAT IT DOES: Makes an actor in its first clothing, without a board and holding nothing.
 * HOW: Hands on to ActorMake.
 * Entry: the kind, the view. Exit: the actor.
 */
Actor *ActorMakePlain(s32 kind, View *view) {
    return ActorMake(kind, view, 0, -1, -1, -1);
}

/*
 * @routine 800019B8 ActorMake
 * WHAT IT DOES: Makes an actor.
 * HOW: Allocates the record and sets it up.
 * Entry: the kind, the view, the clothing, the board, its colours, what it holds; -1 for none. Exit: the actor, or NULL.
 */
Actor *ActorMake(s32 kind, View *view, s8 set, s8 board, s8 colors, s16 held) {
    Actor *a;

    a = TaskGetBlock(sizeof(Actor));
    if (a != NULL) {
        ActorOpen(a, kind, view, set, board, colors, held);
    }
    return a;
}

/*
 * @routine 80001A6C ActorOpen
 * WHAT IT DOES: Sets an actor up: loads its model, motions, board, what it holds, its faces and its shadow, and starts its own task.
 * HOW: Always makes room for 32 parts. A kind without a model takes that of a rider in the wanted clothing; its motions are its own file or a rider's set. Parts 16 and 17 are the board and the held thing.
 * Entry: the actor, the kind, the view, the clothing, the board, its colours, what it holds; -1 for none. Exit: nothing.
 */
void ActorOpen(Actor *a, s32 which, View *view, s8 set, s8 board, s8 colors, s16 held) {
    ActorKind *kind;
    HeldKind *thing;
    void *display;
    void *texture;
    Actor **task;
    s32 i;

    kind = &actor_kinds[which];
    a->parts = TaskGetBlock(PART_MAX * sizeof(ModelPart));
    a->kind = which;
    a->last_motion = -1;
    a->motion = -1;
    a->part_count = kind->part_count;
    a->way_motion = -1;
    a->next_motion = -1;
    a->last_of_chain = -1;
    a->flags = 0;
    a->cleared_at_start = 0;
    a->lift = 0;
    a->also_cleared = 0;
    a->rounds = 0;
    a->tilt = identity_matrix;
    a->parts_shown = -1;
    a->alpha = 255;
    a->held = held;
    a->no_shadow = 0;
    for (i = 0; i < PART_MAX; i++) {
        a->parts[i].lists = a->parts[i].display = a->parts[i].texture = a->parts[i].palette = NULL;
    }
    if (kind->display_rom != 0) {
        display = LoadPlain(kind->display_rom, kind->display_end);
        texture = LoadPacked(kind->texture_rom, kind->texture_end, kind->texture_size);
        for (i = 0; i < kind->part_count; i++) {
            a->parts[i].lists = &kind->lists[i];
            a->parts[i].display = display;
            a->parts[i].texture = texture;
            a->parts[i].at = identity_matrix;
        }
    } else if (kind->rider != -1) {
        display = RiderModelsLoad(kind->rider, set);
        texture = RiderPicturesLoad(kind->rider, set);
        for (i = 0; i < kind->part_count; i++) {
            a->parts[i].lists = &RiderPlainListsFind(kind->rider, set)[i];
            a->parts[i].display = display;
            a->parts[i].texture = texture;
            a->parts[i].at = identity_matrix;
        }
    }
    if (kind->motion_count != 0) {
        if (kind->motion_set == -1) {
            a->motions = LoadPacked(kind->motion_rom, kind->motion_end, kind->motion_size);
            a->joints = TaskGetBlock(PART_MAX * sizeof(Joint));
        } else {
            SoundOnceFullLowEcho(0);
        }
    } else {
        if (kind->motion_set != -1) {
            a->motions = RiderMotionsLoad(kind->motion_set);
            a->joints = TaskGetBlock(PART_MAX * sizeof(Joint));
        } else {
            a->motions = NULL;
            a->joints = NULL;
        }
    }
    if (board != -1) {
        a->parts[PART_BOARD].lists = BoardListsFind(board);
        a->parts[PART_BOARD].display = BoardModelLoad(board);
        a->parts[PART_BOARD].texture = BoardPicturesLoad(board);
        a->parts[PART_BOARD].palette = BoardPaintLoad(colors);
        a->parts[PART_BOARD].at = identity_matrix;
    }
    if (held != -1 && held < held_kind_count) {
        thing = &held_kinds[held];
        a->parts[PART_HELD].lists = thing->lists;
        a->parts[PART_HELD].display = LoadPlain(thing->display_rom, thing->display_end);
        a->parts[PART_HELD].texture = LoadPacked(thing->texture_rom, thing->texture_end, thing->texture_size);
        a->parts[PART_HELD].palette = NULL;
        a->parts[PART_HELD].at = identity_matrix;
    }
    if (kind->update != NULL) {
        task = TaskStart(kind->update, 0, 0, 0);
        if (task != NULL) {
            *task = a;
        }
    }
    a->face_part = TaskGetBlock(sizeof(ModelPart));
    a->face_part->display = a->face_part->texture = a->face_part->palette = a->face_lists = NULL;
    a->face = -1;
    a->face_set = NULL;
    if (kind->face_sets != NULL && set < kind->face_set_count) {
        a->face_set = &kind->face_sets[set];
    }
    a->face_part->display = ActorFaceFile(which, set, FACE_DISPLAY);
    a->face_part->texture = ActorFaceFile(which, set, FACE_TEXTURE);
    a->face_lists = ActorFaceFile(which, set, FACE_LISTS);
    a->face_part->lists = ActorFaceFile(which, set, FACE_LISTS);
    a->view = view;
    a->at = identity_matrix;
    a->ended = 0;
    a->shown = 1;
    a->visible = 1;
    a->held_shown = 0;
    a->shadow_size = kind->shadow_size;
    a->signal = 0;
    SpriteOpen(&a->sprite, 0);
    a->flash_sheet = FlashSheetLoad();
    a->flash_corners = FlashCornersLoad();
    a->extra = ActorLoadExtra(a);
    a->flat_shadow = 0;
    a->shadow_y = 0;
    a->shadow_pictures = LoadPacked(actor_shadow_picture_file, actor_shadow_picture_file_end, 0x238);
    a->shadow.corners = actor_flat_shadow_corners;
    a->shadow.pictures = a->shadow_pictures;
    a->shadow.alpha = 80;
    a->shadow.roll = 0;
    a->shadow.palette = 0;
    a->shadow.picture = 0;
    a->shadow.flip = 0;
}

/*
 * @routine 80002014 ActorFree
 * WHAT IT DOES: Ends an actor.
 * HOW: Gives back all it holds and then the record.
 * Entry: the actor. Exit: NULL, to be stored in its place.
 */
void *ActorFree(Actor *a) {
    ActorClose(a);
    return BlockFree(a);
}

/*
 * @routine 80002040 ActorClose
 * WHAT IT DOES: Gives back all that an actor holds.
 * HOW: Tells its own task to end and frees every file; all parts share the first one's.
 * Entry: the actor or NULL. Exit: the actor.
 */
Actor *ActorClose(Actor *a) {
    ModelPart *face;
    ModelPart *parts;

    if (a == NULL) {
        return NULL;
    }
    a->ended = 1;
    a->shadow_pictures = BlockFree(a->shadow_pictures);
    a->extra = BlockFree(a->extra);
    a->flash_corners = FlashCornersFree(a->flash_corners);
    a->flash_sheet = FlashSheetFree(a->flash_sheet);
    SpriteClose(&a->sprite);
    face = a->face_part;
    face->display = BlockFree(face->display);
    face->texture = BlockFree(face->texture);
    a->face_part = BlockFree(a->face_part);
    parts = a->parts;
    parts[PART_HELD].display = BlockFree(parts[PART_HELD].display);
    parts[PART_HELD].texture = BlockFree(parts[PART_HELD].texture);
    parts = a->parts;
    parts[PART_BOARD].display = BlockFree(parts[PART_BOARD].display);
    parts[PART_BOARD].texture = BlockFree(parts[PART_BOARD].texture);
    parts[PART_BOARD].palette = BlockFree(parts[PART_BOARD].palette);
    a->joints = BlockFree(a->joints);
    a->motions = BlockFree(a->motions);
    a->parts->display = BlockFree(a->parts->display);
    a->parts->texture = BlockFree(a->parts->texture);
    a->parts = BlockFree(a->parts);
    return a;
}

/*
 * @routine 80002170 ActorDrawPart
 * WHAT IT DOES: Draws one part of an actor. Nothing is known to reach it.
 * HOW: Asks for it in the actor's view, if there is such a part.
 * Entry: the actor, the part. Exit: nothing.
 */
void ActorDrawPart(Actor *a, s16 part) {
    if (part < a->part_count) {
        ModelShow(a->view->number, &a->parts[part]);
    }
}

/*
 * @routine 800021B8 ActorPlay
 * WHAT IT DOES: Gives an actor a motion that goes on for ever.
 * HOW: Hands on to ActorPlayChain with nothing before or after it.
 * Entry: the actor, the motion. Exit: nothing.
 */
void ActorPlay(Actor *a, s16 motion) {
    ActorPlayChain(a, motion, -1, -1, -1);
}

/*
 * @routine 800021E8 ActorPlayThen
 * WHAT IT DOES: Gives an actor a motion for some times, and another to go on with.
 * HOW: Hands on to ActorPlayChain.
 * Entry: the actor, the motion, the next, how often. Exit: nothing.
 */
void ActorPlayThen(Actor *a, s16 motion, s16 next, s8 times) {
    ActorPlayChain(a, motion, next, times, -1);
}

/*
 * @routine 80002220 ActorPlayChain
 * WHAT IT DOES: Gives an actor a motion with one that leads into it and one that follows.
 * HOW: Hands on to ActorStartMotion with the mark set.
 * Entry: the actor, the motion, the next, how often, the way into it. Exit: nothing.
 */
void ActorPlayChain(Actor *a, s16 motion, s16 next, s8 times, s16 way) {
    ActorStartMotion(a, motion, next, times, way, 1);
}

/*
 * @routine 80002260 ActorStartMotion
 * WHAT IT DOES: Starts a motion, unless it is the one the actor is in.
 * HOW: A motion the actor does not have becomes the first one, or none. With a way into it that one is played first, which counts as one time more. Sets every part's joint to the first key and steps once.
 * Entry: the actor, the motion, the next, how often (-1 for ever), the way into it, what goes into the second flag. Exit: nothing.
 */
void ActorStartMotion(Actor *a, s16 motion, s16 next, s8 times, s16 way, s8 forced) {
    ActorKind *kind;
    s16 first;
    s16 playing;
    s32 count;
    s32 i;

    first = motion;
    kind = &actor_kinds[a->kind];
    a->flags &= ~FLAG_FORCED;
    if (forced) {
        a->flags |= FLAG_FORCED;
    }
    if (a->motions != NULL) {
        if (motion >= kind->motion_count) {
            motion = 0;
        }
        if (next >= kind->motion_count) {
            next = -1;
        }
        if (way >= kind->motion_count) {
            way = -1;
        }
        if (a->way_motion != -1) {
            first = way;
        }
        if (a->motion != first || way != -1) {
            a->rounds = 0;
            a->frames = 0;
            a->last_motion = a->motion;
            a->motion = motion;
            if (times == -1) {
                if (a->motion == next) {
                    a->next_motion = -1;
                    a->last_of_chain = -1;
                } else {
                    a->next_motion = next;
                    a->last_of_chain = next;
                }
            } else {
                a->next_motion = next;
                a->last_of_chain = next;
            }
            a->way_motion = way;
            a->times = times;
            a->parts_done = 0;
            if (a->way_motion == -1) {
                playing = motion;
            } else {
                playing = way;
                if (a->times != -1) {
                    a->times++;
                }
            }
            count = MotionBoneCount(a->motions, playing);
            for (i = 0; i < count; i++) {
                MotionStart(a->motions, playing, i, &a->joints[i]);
            }
            ActorStep(a);
        }
    }
}

/*
 * @routine 80002468 ActorStep
 * WHAT IT DOES: Moves an actor on by a frame.
 * HOW: Hands on to ActorStepShare.
 * Entry: the actor. Exit: how many rounds the motion has made if one just ended, or 0.
 */
s32 ActorStep(Actor *a) {
    return ActorStepShare(a, -1);
}

/*
 * @routine 80002484 ActorStepShare
 * WHAT IT DOES: Moves an actor on by a frame, or part of the way to the motion's first key.
 * HOW: Steps every joint and notes which are at the end. When all are, the motion has made a round: it counts down and the next one starts. A motion that leads into another is played in its place until then. The end of one part marks those behind it too.
 * Entry: the actor, -1 for a frame or the share of the way out of 512. Exit: how many rounds the motion has made if one just ended, or 0.
 */
s32 ActorStepShare(Actor *a, s16 share) {
    Xform now;
    s32 over;
    s32 done;
    s32 all;
    s32 count;
    s32 i;
    s16 playing;

    now = identity_matrix;
    over = 0;
    done = 0;
    all = 0;
    playing = a->motion;
    if (a->motions == NULL) {
        return 0;
    }
    if (playing == -1) {
        return 0;
    }
    a->frames++;
    if (a->times != 0) {
        if (a->way_motion != -1) {
            playing = a->way_motion;
        } else {
            playing = a->motion;
        }
        count = MotionBoneCount(a->motions, playing);
        if (count >= PART_MAX) {
            count = PART_MAX - 1;
        }
        if (share == -1) {
            for (i = 0; i < count; i++) {
                done |= MotionStepRepeat(a->motions, playing, i, &a->joints[i]);
                all |= 1 << i;
                a->parts_done |= done << i;
            }
        } else {
            for (i = 0; i < count; i++) {
                MotionPart(&a->joints[i], share);
            }
        }
    } else if (a->next_motion != -1) {
        a->last_motion = a->motion;
        a->motion = a->next_motion;
        a->times = -1;
        a->next_motion = -1;
        count = MotionBoneCount(a->motions, a->motion);
        for (i = 0; i < count; i++) {
            MotionStart(a->motions, a->motion, i, &a->joints[i]);
        }
    }
    if ((a->parts_done & all) == all) {
        over = 1;
        a->parts_done = 0;
    }
    if (over) {
        over = ++a->rounds;
        if (a->times > 0) {
            a->times--;
        }
        a->way_motion = -1;
        if (a->motion != a->last_of_chain && a->motion != a->last_motion) {
            a->last_frames = a->frames;
        }
        if (a->motion == a->last_of_chain && a->motion == a->last_motion && a->last_frames != a->frames) {
            a->last_frames = a->frames;
        }
        a->frames = 0;
    }
    return over;
}

/*
 * @routine 80002750 ActorDraw
 * WHAT IT DOES: Draws an actor: its parts, its face and its shadow.
 * HOW: Hangs each part on its parent as the motion's list says; without a motion all lie where the actor is. The head takes the face that is set, the held thing is left out unless shown. The shadow is a picture at a height of its own, or ActorShadowDraw draws it in the view.
 * Entry: the actor. Exit: nothing.
 */
void ActorDraw(Actor *a) {
    Xform at;
    ActorKind *kind;
    PartLink *links;
    ModelPart *part;
    s32 count;
    s32 i;
    s32 draw;
    s32 size;
    s32 wide;
    s32 deep;

    kind = &actor_kinds[a->kind];
    XformJoin(&a->tilt, &a->at, &at);
    if (a->motions != NULL) {
        if (a->motion == -1) {
            return;
        }
        links = MotionLinksFind(a->motions, a->motion);
        count = MotionBoneCount(a->motions, a->motion);
        if (count >= PART_MAX) {
            count = PART_MAX - 1;
        }
        for (i = 0; i < count; i++) {
            if (links[i].parent == 0xFF) {
                XformJoin(&a->joints[links[i].part].now, &at, &a->parts[links[i].part].at);
            } else {
                XformJoin(&a->joints[links[i].part].now, &a->parts[links[i].parent].at, &a->parts[links[i].part].at);
            }
        }
    } else {
        count = PART_MAX;
        for (i = 0; i < count; i++) {
            a->parts[i].at = at;
            a->parts[i].at.t.y += a->lift;
        }
    }
    if (a->visible && a->shown) {
        for (i = 0; i < count; i++) {
            part = &a->parts[i];
            draw = 1;
            if (part->lists != NULL) {
                switch (i) {
                case PART_HELD:
                    draw = a->held_shown != 0;
                    break;
                case PART_HEAD:
                    if (a->face != -1 && a->face_set != NULL) {
                        a->face_part->lists = &a->face_lists[a->face];
                        a->face_part->at = part->at;
                        part = a->face_part;
                    }
                    break;
                }
                if (draw && (a->parts_shown & (1 << i))) {
                    switch (kind->fades) {
                    case 0:
                    default:
                        ModelShow(a->view->number, part);
                        break;
                    case 1:
                        part->alpha = a->alpha;
                        FadedModelShow(a->view->number, part);
                        break;
                    }
                }
            }
        }
        if (a->no_shadow == 0) {
            if (a->flat_shadow) {
                size = a->shadow_size * 0x2000 / 5;
                if (a->parts != NULL && ActorHasBoard(a) == 0) {
                    a->shadow.at = a->parts->at.t;
                    wide = LengthOfLine(a->parts->at.m[0][0], a->parts->at.m[1][0], a->parts->at.m[2][0]);
                    deep = LengthOfLine(a->parts->at.m[0][2], a->parts->at.m[1][2], a->parts->at.m[2][2]);
                } else {
                    a->shadow.at = a->at.t;
                    wide = LengthOfLine(a->at.m[0][0], a->at.m[1][0], a->at.m[2][0]);
                    deep = LengthOfLine(a->at.m[0][2], a->at.m[1][2], a->at.m[2][2]);
                }
                a->shadow.at.y = a->shadow_y;
                a->shadow.wide = wide * size / 0x2000;
                a->shadow.deep = deep * size / 0x2000;
                BillboardAddFaded(a->view->number, &a->shadow);
            } else {
                DrawAdd(a->view->number, 1, ActorShadowDraw, a);
            }
        }
    }
}

/*
 * @routine 80002B50 ActorDrawModel
 * WHAT IT DOES: Draws a model that belongs to an actor.
 * HOW: Asks for it in the actor's view, if the actor is seen.
 * Entry: the actor or NULL, the model. Exit: nothing.
 */
void ActorDrawModel(Actor *a, ModelPart *part) {
    if (a != NULL && a->visible && a->shown) {
        ModelShow(a->view->number, part);
    }
}

/*
 * @routine 80002B8C ActorBoardlessNumberFirst
 * WHAT IT DOES: Tells a number for an actor that takes a rider's model and has no board; what it stands for is not known. Nothing is known to reach it.
 * HOW: Asks for both.
 * Entry: the actor. Exit: 0x90, or 0 for any other.
 */
s32 ActorBoardlessNumberFirst(Actor *a) {
    if (ActorKindUsesRider(a->kind) && !ActorHasBoard(a)) {
        return 0x90;
    }
    return 0;
}

/*
 * @routine 80002BD0 ActorBoardlessNumberSecond
 * WHAT IT DOES: Tells the number that goes with that of ActorBoardlessNumberFirst. Nothing is known to reach it.
 * HOW: Asks for the same.
 * Entry: the actor. Exit: 0x90, or 8 for any other.
 */
s32 ActorBoardlessNumberSecond(Actor *a) {
    if (ActorKindUsesRider(a->kind) && !ActorHasBoard(a)) {
        return 0x90;
    }
    return 8;
}

/*
 * @routine 80002C14 PictureInfoFill
 * WHAT IT DOES: Notes a picture of a file in a record: its dots, colours and size. Nothing is known to reach it.
 * HOW: Looks it up and copies the four.
 * Entry: the record, the file, the picture. Exit: nothing.
 */
void PictureInfoFill(PictureInfo *to, void *pictures, u16 picture) {
    Texture texture;

    SheetFindPicture(pictures, picture, &texture);
    to->image = texture.image;
    to->palette = texture.palette;
    to->width = texture.width;
    to->height = texture.height;
}
