/* The third thing a rider wears for a time, besides the fan and the rocket: one
 * model on the back that changes its looks. */
#include "sbk2.h"

/* a view of the frame: what part of the screen it covers and what is drawn into it */
typedef struct View {
    s32 pad000[0x76];
} View; /* 0x1D8 */

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ View *screen;       /* the whole screen */
    /* 0x04 */ View *panels;       /* one view for each person playing: the display, */
    /* 0x08 */ View *worlds;       /* the course, */
    /* 0x0C */ View *skies;        /* and what lies behind it */
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 *snapshots;      /* the demo's riders as they were at its cuts */
    /* 0x18 */ void *pad18;
    /* 0x1C */ void *pad1C;
    /* 0x20 */ void *pad20;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ u8 *pad28;
    /* 0x2C */ s32 targets;
    /* 0x30 */ void *ground[5];
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ u8 *pad48;
    /* 0x4C */ s32 timer;
    /* 0x50 */ u32 frame;
    /* 0x54 */ s32 pad54;
    /* 0x58 */ s16 pad58;
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 demo_ends;
    /* 0x62 */ u8 pad62;
    /* 0x63 */ u8 pad63;
    /* 0x64 */ u8 order[4];
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice;
    /* 0x78 */ s8 pad78;
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 results;
    /* 0x7D */ u8 lost;
    /* 0x7E */ u8 pad7E;
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 pad80[2];
    /* 0x82 */ u8 snapshot;
    /* 0x83 */ u8 pad83;
    /* 0x84 */ u8 pad84;
    /* 0x85 */ u8 shot;
    /* 0x86 */ u8 boss;
    /* 0x87 */ u8 pad87;
} Race; /* 0x88 */

/* what a model is drawn from: its lists, one for each of the passes */
typedef struct ModelParts {
    /* 0x0 */ void *unk0;
    /* 0x4 */ void *solid;
    /* 0x8 */ void *clear;
    /* 0xC */ void *overlay;
} ModelParts; /* 0x10 */

/* a model that stands in the course */
typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *lists;
    /* 0x28 */ void *textures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 pad30;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} Model; /* 0x3C */

enum { FULL_SIZE = 0x2000, REACHED_GOAL = 0x80000 };
enum { BOARD_ENDLESS_ROCKET = 0x11 }; /* the board on which it never ends */

/* the one of a single model that changes its looks */
typedef struct WornModel {
    /* 0x00 */ Model body;
    /* 0x3C */ Player *rider;
    /* 0x40 */ s32 fall;
    /* 0x44 */ s16 lean;
    /* 0x46 */ s16 size;
} WornModel;

extern ModelParts worn_model_look_one, worn_model_look_two;
extern Xform turn_scratch;
extern s32 frame_made;   /* the game's frames */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *CommonLoadPlainFile();
void *CommonLoadPackedFile();
void SoundAt();
void SeenModelShow();
void TurnY(void *turn, u16 angle);
void TurnScale(void *turn, s16 x, s16 y, s16 z);
void XformJoin();
void WornModelCarry(WornModel *worn);
void WornModelFallOff(WornModel *worn);
void WornModelFree(WornModel *worn);

/*
 * @routine 80043DC0 WornModelInit
 * WHAT IT DOES: Starts the third thing that is worn.
 * HOW: Loads its model; it grows from 0x200.
 * Entry: its work. Exit: nothing.
 */
void WornModelInit(WornModel *worn) {
    SceneMemory();
    worn->body.parts = &worn_model_look_one;
    worn->body.lists = CommonLoadPlainFile();
    worn->body.textures = CommonLoadPackedFile();
    worn->body.more_pictures = 0;
    worn->size = 0x200;
    TaskSetEnd(WornModelFree);
    TaskRunStep(WornModelCarry);
}

/*
 * @routine 80043E24 WornModelCarry
 * WHAT IT DOES: Keeps the third thing on the rider's back.
 * HOW: As the fan, with long_helper_time as its time and long_helper as its mark. Its looks change every four frames; its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void WornModelCarry(WornModel *worn) {
    Race *race;
    s32 i;

    race = SceneMemory();
    TurnY(&turn_scratch, worn->lean);
    XformJoin(&turn_scratch, (u8 *)worn->rider + 0x3F8, &worn->body.place);
    if (worn->size == 0x200) {
        SoundAt(&worn->body.place.t, 0x1D);
    }
    if (worn->size != FULL_SIZE) {
        worn->size += 0x200;
    }
    TurnScale(&worn->body.place, worn->size, worn->size, worn->size);
    if (frame_made & 4) {
        worn->body.parts = &worn_model_look_one;
    } else {
        worn->body.parts = &worn_model_look_two;
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &worn->body);
    }
    if (worn->rider->rider_flags & REACHED_GOAL) {
        worn->rider->long_helper_time = 0;
    }
    if (worn->rider->long_helper_time != 0) {
        if (race->paused == 0) {
            worn->rider->long_helper_time--;
            if (worn->rider->long_helper_time == 0 && worn->rider->board == BOARD_ENDLESS_ROCKET) {
                worn->rider->long_helper_time++;
            }
        }
    } else {
        worn->rider->long_helper = 0;
        worn->fall = 0x40000;
        TaskSetStep(WornModelFallOff);
    }
}

/*
 * @routine 80043F8C WornModelFallOff
 * WHAT IT DOES: Lets the third thing fall off.
 * HOW: Up a little first, then down, faster and faster, until its speed is 8 units a frame.
 * Entry: its work. Exit: nothing.
 */
void WornModelFallOff(WornModel *worn) {
    s32 i;
    s32 spare[8]; /* never used */

    if (((Race *)SceneMemory())->paused == 0) {
        worn->fall += -0x8000;
        if (worn->fall <= -0x80000) {
            TaskEnd();
        }
        worn->body.place.t.y += worn->fall;
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &worn->body);
    }
}

/*
 * @routine 80044018 WornModelFree
 * WHAT IT DOES: Gives the third thing's files back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void WornModelFree(WornModel *worn) {
    worn->body.lists = BlockFree(worn->body.lists);
    worn->body.textures = BlockFree(worn->body.textures);
}

/*
 * @routine 80044050 WornModelMake
 * WHAT IT DOES: Puts the third thing on a rider's back.
 * HOW: A task of kind 0. It leans by 0x1000 for a rider who stands the other way round (2 in rider_flags).
 * Entry: the rider. Exit: its work, or NULL.
 */
WornModel *WornModelMake(Player *rider) {
    WornModel *worn;

    worn = TaskStart(WornModelInit, 0, 0, 0xC8);
    if (worn != NULL) {
        worn->rider = rider;
        worn->lean = 0;
        if (rider->rider_flags & 2) {
            worn->lean = 0x1000;
        }
    }
    return worn;
}
