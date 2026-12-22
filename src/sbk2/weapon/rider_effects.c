/* What is seen of a hit on a rider: the models that stay on the rider or over
 * the head, the burst that ends them, the boom of a blast, and the weight that
 * comes down on a rider from above. */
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
    /* 0x18 */ void *course_things_pictures;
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

/* a picture that stands in the course: its corners, its place, and what part of which sheet it shows */
typedef struct Sprite {
    /* 0x00 */ void *quad;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ s32 image;
    /* 0x14 */ s32 palette;
    /* 0x18 */ u8 width;
    /* 0x19 */ u8 height;
    /* 0x1A */ u8 alpha;
    /* 0x1B */ u8 pad1B[5];
} Sprite; /* 0x20 */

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
    /* 0x30 */ s32 matrix;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} Model; /* 0x3C */

enum { PIECES = 6, PIECE_GOLD = 0x2B, PIECE_SMOKE = 0x2F };
enum { FULL_SIZE = 0x2000 };

/* a model on a rider */
typedef struct RiderModel {
    /* 0x00 */ Model model;
    /* 0x3C */ Player *rider;
    /* 0x40 */ s32 size;
    /* 0x44 */ s32 fresh;
} RiderModel;

/* one that is held at a place of its own on the rider */
typedef struct HeldModel {
    /* 0x00 */ Model model;
    /* 0x3C */ Player *rider;
    /* 0x40 */ Xform hold;
    /* 0x60 */ s32 fresh;
} HeldModel;

/* pieces that fly apart */
typedef struct Piece {
    /* 0x00 */ Sprite sprite;
    /* 0x20 */ s32 rise;
} Piece; /* 0x24 */

typedef struct Burst {
    /* 0x00 */ Piece pieces[PIECES];
    /* 0xD8 */ void *sheet;
    /* 0xDC */ s8 frame;
    /* 0xDD */ s8 age;
} Burst;

/* the boom of a blast */
typedef struct Boom {
    /* 0x00 */ Model model;
    /* 0x3C */ s32 pad3C;
    /* 0x40 */ s16 size;
    /* 0x42 */ s16 turn;
    /* 0x44 */ s16 alpha;
    /* 0x46 */ s16 owner;
} Boom;

/* a model that turns over a rider's head */
typedef struct TurningModel {
    /* 0x00 */ Model model;
    /* 0x3C */ Player *rider;
    /* 0x40 */ s32 size;
    /* 0x44 */ s16 turn;
    /* 0x46 */ s16 fresh;
} TurningModel;

/* the weight that comes down on a rider */
typedef struct FallingWeight {
    /* 0x00 */ Model model;
    /* 0x3C */ Player *rider;  /* who sent it */
    /* 0x40 */ Player *target;
    /* 0x44 */ s32 delay;
    /* 0x48 */ s32 size;
    /* 0x4C */ s32 height;
    /* 0x50 */ s32 speed;
} FallingWeight;

extern u8 burst_piece_corners[];
extern Vec3i burst_piece_speeds[];   /* how the pieces of a burst fly */
extern ModelParts lying_model_lists, enclosing_model_lists, held_model_lists, blast_boom_lists, whirling_model_lists, falling_weight_lists;
extern Xform identity_matrix;     /* no turn and no move */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *CommonLoadPlainFile();
void *CommonLoadPackedFile();
void SoundAt();
void *EffectPicturesLoad();
s32 TouchPushByPost();
s32 TouchBurst();
void HitAskByBoss();
void SeenModelShow();
void FadedModelShow();
void ModelDrawFirst();
void ModelDrawSecond();
void ModelDrawThird();
void WorldPictureShow();
void FadedPictureShow();
void WorldPictureSetFrame();
void TurnX(void *turn, u16 angle);
void TurnY(void *turn, u16 angle);
void TurnScale(void *turn, s16 x, s16 y, s16 z);
void XformJoin();
void DrawAdd(u16 view, u8 layer, void *draw, void *arg);
void LyingModelFollow(RiderModel *fx);
void LyingModelShrink(RiderModel *fx);
void LyingModelFree(RiderModel *fx);
void EnclosingModelHold(RiderModel *fx);
void EnclosingModelFree(RiderModel *fx);
void EnclosingModelDrawSolid(RiderModel *fx);
void EnclosingModelDrawClear(RiderModel *fx);
void EnclosingModelDrawOverlay(RiderModel *fx);
void BurstSetFlying(Burst *burst);
void BurstRun(Burst *burst);
void BurstFree(Burst *burst);
void BurstMakeBright(Vec3i *at);
void BurstMakeSmoke(Vec3i *at);
void HeldModelFollow(HeldModel *fx);
void HeldModelFree(HeldModel *fx);
void BlastBoomGrow(Boom *boom);
void BlastBoomFade(Boom *boom);
void BlastBoomFree(Boom *boom);
void WhirlingModelFollow(TurningModel *fx);
void WhirlingModelShrink(TurningModel *fx);
void WhirlingModelFree(TurningModel *fx);
void FallingWeightRise(FallingWeight *weight);
void FallingWeightDrop(FallingWeight *weight);
void FallingWeightBounceOff(FallingWeight *weight);
void FallingWeightFree(FallingWeight *weight);

/*
 * @routine 80041570 LyingModelInit
 * WHAT IT DOES: Starts the model that lies on a rider while hurt_flags has 0x20.
 * HOW: Loads it and turns it by 0x800.
 * Entry: its work. Exit: nothing.
 */
void LyingModelInit(RiderModel *fx) {
    SceneMemory();
    TurnX(&fx->model.place, 0x800);
    fx->model.parts = &lying_model_lists;
    fx->model.lists = CommonLoadPlainFile();
    fx->model.textures = CommonLoadPackedFile();
    fx->model.more_pictures = 0;
    fx->size = FULL_SIZE;
    fx->fresh = 1;
    TaskSetEnd(LyingModelFree);
    TaskRunStep(LyingModelFollow);
}

/*
 * @routine 800415E8 LyingModelFollow
 * WHAT IT DOES: Keeps that model on the rider.
 * HOW: It follows a place of the rider's figure, and goes on with LyingModelShrink once the state is over. Its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void LyingModelFollow(RiderModel *fx) {
    s32 i;

    fx->model.place.t.x = fx->rider->chest_x;
    fx->model.place.t.y = fx->rider->chest_y;
    fx->model.place.t.z = fx->rider->chest_z;
    if (!(fx->rider->hurt_flags & 0x20)) {
        TaskSetStep(LyingModelShrink);
    }
    if (fx->fresh != 0) {
        fx->fresh = 0;
        SoundAt(&fx->model.place.t, 0xE);
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &fx->model);
    }
}

/*
 * @routine 8004168C LyingModelShrink
 * WHAT IT DOES: Lets that model shrink into the ground.
 * HOW: Only its height shrinks, by 0x200 a frame, while it sinks a unit; at 0x200 it ends.
 * Entry: its work. Exit: nothing.
 */
void LyingModelShrink(RiderModel *fx) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        fx->size -= 0x200;
    }
    if (fx->size == 0x200) {
        TaskEnd();
    }
    fx->model.place.m[2][1] = -fx->size;
    fx->model.place.t.y += -0x10000;
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &fx->model);
    }
}

/*
 * @routine 80041724 LyingModelFree
 * WHAT IT DOES: Gives the files of that model back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void LyingModelFree(RiderModel *fx) {
    fx->model.lists = BlockFree(fx->model.lists);
    fx->model.textures = BlockFree(fx->model.textures);
}

/*
 * @routine 8004175C LyingModelMake
 * WHAT IT DOES: Makes the model that lies on a rider while hurt_flags has 0x20.
 * HOW: A task of kind 0.
 * Entry: the rider. Exit: its work, or NULL.
 */
RiderModel *LyingModelMake(Player *rider) {
    RiderModel *fx;

    fx = TaskStart(LyingModelInit, 0, 0, 0xC8);
    if (fx != NULL) {
        fx->rider = rider;
    }
    return fx;
}

/*
 * @routine 8004179C EnclosingModelInit
 * WHAT IT DOES: Starts the model a rider is shut into while hurt_flags has 0x40.
 * HOW: Loads it; it grows from 0x400, with its sound.
 * Entry: its work. Exit: nothing.
 */
void EnclosingModelInit(RiderModel *fx) {
    SceneMemory();
    fx->model.parts = &enclosing_model_lists;
    fx->model.lists = CommonLoadPlainFile();
    fx->model.textures = CommonLoadPackedFile();
    fx->model.more_pictures = 0;
    fx->size = 0x400;
    SoundAt(&fx->rider->place_x, 0x13);
    TaskSetEnd(EnclosingModelFree);
    TaskRunStep(EnclosingModelHold);
}

/*
 * @routine 80041810 EnclosingModelHold
 * WHAT IT DOES: Keeps a rider shut into that model.
 * HOW: When the state is over it bursts and ends. Else it grows to full size and pushes what comes near; shell_touched tells when it touched something. Its three passes go to each view by themselves, and each looks for the rider's place only when it is drawn.
 * Entry: its work. Exit: nothing.
 */
void EnclosingModelHold(RiderModel *fx) {
    Vec3i at;
    s32 i;

    if (!(fx->rider->hurt_flags & 0x40)) {
        at.x = fx->rider->place_x;
        at.y = fx->rider->place_y + 0x100000;
        at.z = fx->rider->place_z;
        BurstMakeBright(&at);
        TaskEnd();
    } else {
        if (fx->size != FULL_SIZE) {
            fx->size += 0x400;
            fx->model.place = identity_matrix;
            TurnScale(&fx->model.place, fx->size, fx->size, fx->size);
        }
        at.x = fx->rider->place_x;
        at.y = fx->rider->place_y;
        at.z = fx->rider->place_z;
        at.y += -0x20000;
        if (TouchPushByPost(&at, 0x180000, 0x320000, fx->rider->rider_number) != 0) {
            fx->rider->shell_touched |= 1;
        }
        fx->model.matrix = 0;
        for (i = 0; i < 4; i++) {
            if (fx->model.parts->solid != NULL) {
                DrawAdd(i, 1, EnclosingModelDrawSolid, fx);
            }
            if (fx->model.parts->clear != NULL) {
                DrawAdd(i, 3, EnclosingModelDrawClear, fx);
            }
            if (fx->model.parts->overlay != NULL) {
                DrawAdd(i, 5, EnclosingModelDrawOverlay, fx);
            }
        }
    }
}

/*
 * @routine 800419AC EnclosingModelFree
 * WHAT IT DOES: Gives the files of that model back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void EnclosingModelFree(RiderModel *fx) {
    fx->model.lists = BlockFree(fx->model.lists);
    fx->model.textures = BlockFree(fx->model.textures);
}

/*
 * @routine 800419E4 EnclosingModelMake
 * WHAT IT DOES: Makes the model a rider is shut into while hurt_flags has 0x40.
 * HOW: A task of kind 0.
 * Entry: the rider. Exit: nothing.
 */
void EnclosingModelMake(Player *rider) {
    RiderModel *fx;

    fx = TaskStart(EnclosingModelInit, 0, 0, 0x63);
    if (fx != NULL) {
        fx->rider = rider;
    }
}

/*
 * @routine 80041A24 EnclosingModelDrawSolid
 * WHAT IT DOES: Draws the solid pass of the model a rider is shut into.
 * HOW: Puts it where the rider stands by now.
 * Entry: its work. Exit: nothing.
 */
void EnclosingModelDrawSolid(RiderModel *fx) {
    fx->model.place.t.x = fx->rider->place_x;
    fx->model.place.t.y = fx->rider->place_y;
    fx->model.place.t.z = fx->rider->place_z;
    ModelDrawFirst(fx);
}

/*
 * @routine 80041A60 EnclosingModelDrawClear
 * WHAT IT DOES: Draws the clear pass of the model a rider is shut into.
 * HOW: Puts it where the rider stands by now.
 * Entry: its work. Exit: nothing.
 */
void EnclosingModelDrawClear(RiderModel *fx) {
    fx->model.place.t.x = fx->rider->place_x;
    fx->model.place.t.y = fx->rider->place_y;
    fx->model.place.t.z = fx->rider->place_z;
    ModelDrawSecond(fx);
}

/*
 * @routine 80041A9C EnclosingModelDrawOverlay
 * WHAT IT DOES: Draws the overlay pass of the model a rider is shut into.
 * HOW: Puts it where the rider stands by now.
 * Entry: its work. Exit: nothing.
 */
void EnclosingModelDrawOverlay(RiderModel *fx) {
    fx->model.place.t.x = fx->rider->place_x;
    fx->model.place.t.y = fx->rider->place_y;
    fx->model.place.t.z = fx->rider->place_z;
    ModelDrawThird(fx);
}

/*
 * @routine 80041AD8 BurstInit
 * WHAT IT DOES: Starts a burst.
 * HOW: Loads its sheet.
 * Entry: its work. Exit: nothing.
 */
void BurstInit(Burst *burst) {
    burst->sheet = EffectPicturesLoad();
    TaskSetEnd(BurstFree);
    TaskRunStep(BurstSetFlying);
}

/*
 * @routine 80041B18 BurstSetFlying
 * WHAT IT DOES: Sets the six pieces of a burst flying.
 * HOW: Each takes its first step along its own way. The pieces that are no smoke let a little through.
 * Entry: its work. Exit: nothing.
 */
void BurstSetFlying(Burst *burst) {
    s32 i;

    for (i = 0; i < PIECES; i++) {
        WorldPictureSetFrame(&burst->pieces[i].sprite, burst->sheet, burst->frame);
        burst->pieces[i].rise = burst_piece_speeds[i].y;
        burst->pieces[i].sprite.at.x += burst_piece_speeds[i].x;
        burst->pieces[i].sprite.at.y += burst_piece_speeds[i].y;
        burst->pieces[i].sprite.at.z += burst_piece_speeds[i].z;
        burst->pieces[i].sprite.quad = burst_piece_corners;
    }
    if (burst->frame != PIECE_SMOKE) {
        for (i = 0; i < PIECES; i++) {
            burst->pieces[i].sprite.alpha = 0xC0;
        }
    }
    burst->age = 0;
    TaskRunStep(BurstRun);
}

/*
 * @routine 80041C28 BurstRun
 * WHAT IT DOES: Moves the pieces of a burst and draws them.
 * HOW: They fall faster and faster. Every fourth frame all take the next picture; after 16 frames the burst ends.
 * Entry: its work. Exit: nothing.
 */
void BurstRun(Burst *burst) {
    s32 i;
    s32 j;

    if (((Race *)SceneMemory())->paused == 0) {
        for (i = 0; i < PIECES; i++) {
            burst->pieces[i].sprite.at.x += burst_piece_speeds[i].x;
            burst->pieces[i].sprite.at.y += burst->pieces[i].rise;
            burst->pieces[i].sprite.at.z += burst_piece_speeds[i].z;
            burst->pieces[i].rise += -0x10000;
        }
        if (!(burst->age & 3)) {
            WorldPictureSetFrame(&burst->pieces[0].sprite, burst->sheet, burst->frame + (burst->age >> 2));
            for (i = 1; i < PIECES; i++) {
                burst->pieces[i].sprite.image = burst->pieces[0].sprite.image;
                burst->pieces[i].sprite.palette = burst->pieces[0].sprite.palette;
                burst->pieces[i].sprite.width = burst->pieces[0].sprite.width;
                burst->pieces[i].sprite.height = burst->pieces[0].sprite.height;
            }
        }
        burst->age++;
        if (burst->age == 16) {
            TaskEnd();
        }
    }
    if (burst->frame != PIECE_SMOKE) {
        for (i = 0; i < 4; i++) {
            for (j = 0; j < PIECES; j++) {
                FadedPictureShow(i, &burst->pieces[j].sprite);
            }
        }
    } else {
        for (i = 0; i < 4; i++) {
            for (j = 0; j < PIECES; j++) {
                WorldPictureShow(i, &burst->pieces[j].sprite);
            }
        }
    }
}

/*
 * @routine 80041DE4 BurstFree
 * WHAT IT DOES: Gives a burst's sheet back when it ends.
 * HOW: One block.
 * Entry: its work. Exit: nothing.
 */
void BurstFree(Burst *burst) {
    burst->sheet = BlockFree(burst->sheet);
}

/*
 * @routine 80041E10 BurstMakeBright
 * WHAT IT DOES: Makes a burst of the pictures from 0x2B on.
 * HOW: All six pieces start at one place, with a sound there.
 * Entry: the place. Exit: nothing.
 */
void BurstMakeBright(Vec3i *at) {
    Burst *burst;
    s32 i;

    burst = TaskStart(BurstInit, 2, 0, 0xE7);
    if (burst != NULL) {
        for (i = 0; i < PIECES; i++) {
            burst->pieces[i].sprite.at = *at;
        }
        burst->frame = PIECE_GOLD;
        SoundAt(at, 0x16);
    }
}

/*
 * @routine 80041EA4 BurstMakeSmoke
 * WHAT IT DOES: Makes a burst of smoke.
 * HOW: All six pieces start at one place, with a sound there.
 * Entry: the place. Exit: nothing.
 */
void BurstMakeSmoke(Vec3i *at) {
    Burst *burst;
    s32 i;

    burst = TaskStart(BurstInit, 2, 0, 0xE7);
    if (burst != NULL) {
        for (i = 0; i < PIECES; i++) {
            burst->pieces[i].sprite.at = *at;
        }
        burst->frame = PIECE_SMOKE;
        SoundAt(at, 0xE);
    }
}

/*
 * @routine 80041F38 HeldModelInit
 * WHAT IT DOES: Starts the model a rider wears while hurt_flags has 0x80.
 * HOW: Loads it; it is held turned by 0xF800.
 * Entry: its work. Exit: nothing.
 */
void HeldModelInit(HeldModel *fx) {
    SceneMemory();
    fx->model.parts = &held_model_lists;
    fx->model.lists = CommonLoadPlainFile();
    fx->model.textures = CommonLoadPackedFile();
    fx->model.more_pictures = 0;
    TurnY(&fx->hold, 0xF800);
    fx->hold.t.x = 0;
    fx->hold.t.y = 0;
    fx->hold.t.z = 0;
    fx->fresh = 1;
    TaskSetEnd(HeldModelFree);
    TaskRunStep(HeldModelFollow);
}

/*
 * @routine 80041FB4 HeldModelFollow
 * WHAT IT DOES: Keeps that model on the rider's figure.
 * HOW: Follows a part of the figure. When the state is over it goes up in smoke and ends. Its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void HeldModelFollow(HeldModel *fx) {
    Vec3i at;
    s32 i;

    XformJoin(&fx->hold, (u8 *)fx->rider + 0x3F8, &fx->model.place);
    if (!(fx->rider->hurt_flags & 0x80)) {
        at.x = fx->rider->place_x;
        at.y = fx->rider->place_y + 0x100000;
        at.z = fx->rider->place_z;
        BurstMakeSmoke(&at);
        TaskEnd();
    }
    if (fx->fresh != 0) {
        fx->fresh = 0;
        SoundAt(&fx->model.place.t, 0x12);
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &fx->model);
    }
}

/*
 * @routine 80042070 HeldModelFree
 * WHAT IT DOES: Gives the files of that model back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void HeldModelFree(HeldModel *fx) {
    fx->model.lists = BlockFree(fx->model.lists);
    fx->model.textures = BlockFree(fx->model.textures);
}

/*
 * @routine 800420A8 HeldModelMake
 * WHAT IT DOES: Makes the model a rider wears while hurt_flags has 0x80.
 * HOW: A task of kind 0.
 * Entry: the rider. Exit: its work, or NULL.
 */
HeldModel *HeldModelMake(Player *rider) {
    HeldModel *fx;

    fx = TaskStart(HeldModelInit, 0, 0, 0xC8);
    if (fx != NULL) {
        fx->rider = rider;
    }
    return fx;
}

/*
 * @routine 800420E8 BlastBoomInit
 * WHAT IT DOES: Starts the boom of a blast.
 * HOW: Loads it; it starts from nothing, with its sound.
 * Entry: its work. Exit: nothing.
 */
void BlastBoomInit(Boom *boom) {
    SceneMemory();
    boom->model.parts = &blast_boom_lists;
    boom->model.lists = CommonLoadPlainFile();
    boom->model.textures = CommonLoadPackedFile();
    boom->model.more_pictures = 0;
    boom->size = 0;
    boom->turn = 0;
    boom->alpha = 0xFF;
    SoundAt(&boom->model.place.t, 0x14);
    TaskSetEnd(BlastBoomFree);
    TaskRunStep(BlastBoomGrow);
}

/*
 * @routine 80042160 BlastBoomGrow
 * WHAT IT DOES: Lets the boom grow and hits who is in it.
 * HOW: It goes a quarter of the way to 0x4000 each frame and turns. All riders within its size but the owner are hit. At 0x3C00 it fades.
 * Entry: its work. Exit: nothing.
 */
void BlastBoomGrow(Boom *boom) {
    s32 i;
    s32 spare[4]; /* never used */

    if (((Race *)SceneMemory())->paused == 0) {
        boom->size += (0x4000 - boom->size) / 4;
    }
    if (boom->size == 0) {
        boom->size += 0x1000;
    }
    boom->turn += 0x300;
    TurnY(&boom->model.place, boom->turn);
    TurnScale(&boom->model.place, boom->size, boom->size, boom->size);
    TouchBurst(&boom->model.place.t, boom->owner, boom->size * 240);
    boom->model.alpha = boom->alpha;
    for (i = 0; i < 4; i++) {
        FadedModelShow(i, &boom->model);
    }
    if (boom->size >= 0x3C00) {
        TaskSetStep(BlastBoomFade);
    }
}

/*
 * @routine 80042254 BlastBoomFade
 * WHAT IT DOES: Lets the boom fade.
 * HOW: Its alpha goes down by 0x18 a frame; below that it ends.
 * Entry: its work. Exit: nothing.
 */
void BlastBoomFade(Boom *boom) {
    s32 i;
    s32 spare[4]; /* never used */

    if (((Race *)SceneMemory())->paused == 0) {
        boom->alpha -= 0x18;
    }
    if (boom->alpha < 0x18) {
        TaskEnd();
    } else {
        boom->turn += 0x300;
        TurnY(&boom->model.place, boom->turn);
        TurnScale(&boom->model.place, boom->size, boom->size, boom->size);
        boom->model.alpha = boom->alpha;
        for (i = 0; i < 4; i++) {
            FadedModelShow(i, &boom->model);
        }
    }
}

/*
 * @routine 80042308 BlastBoomFree
 * WHAT IT DOES: Gives the files of the boom back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void BlastBoomFree(Boom *boom) {
    boom->model.lists = BlockFree(boom->model.lists);
    boom->model.textures = BlockFree(boom->model.textures);
}

/*
 * @routine 80042340 BlastBoomMakeForAll
 * WHAT IT DOES: Makes a boom that hits everybody.
 * HOW: A task of kind 0.
 * Entry: the place. Exit: its work, or NULL.
 */
Boom *BlastBoomMakeForAll(Vec3i *at) {
    Boom *boom;

    boom = TaskStart(BlastBoomInit, 0, 0, 0xC8);
    if (boom != NULL) {
        boom->model.place.t = *at;
        boom->owner = -1;
    }
    return boom;
}

/*
 * @routine 800423A4 BlastBoomMakeForOwner
 * WHAT IT DOES: Makes a boom that spares its owner.
 * HOW: A task of kind 0.
 * Entry: the place, the owner. Exit: its work, or NULL.
 */
Boom *BlastBoomMakeForOwner(Vec3i *at, s32 owner) {
    Boom *boom;

    boom = TaskStart(BlastBoomInit, 0, 0, 0xC8);
    if (boom != NULL) {
        boom->model.place.t = *at;
        boom->owner = owner;
    }
    return boom;
}

/*
 * @routine 80042410 WhirlingModelInit
 * WHAT IT DOES: Starts the model that whirls about a rider while hurt_flags has 0x400.
 * HOW: Loads it; it grows from 0x200.
 * Entry: its work. Exit: nothing.
 */
void WhirlingModelInit(TurningModel *fx) {
    SceneMemory();
    fx->model.parts = &whirling_model_lists;
    fx->model.lists = CommonLoadPlainFile();
    fx->model.textures = CommonLoadPackedFile();
    fx->model.more_pictures = 0;
    fx->size = 0x200;
    fx->fresh = 1;
    TaskSetEnd(WhirlingModelFree);
    TaskRunStep(WhirlingModelFollow);
}

/*
 * @routine 8004247C WhirlingModelFollow
 * WHAT IT DOES: Keeps that model about the rider.
 * HOW: It grows to full size and turns by 0x300 a frame, its middle 20 units under the rider's. Its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void WhirlingModelFollow(TurningModel *fx) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        if (fx->size != FULL_SIZE) {
            fx->size += 0x200;
        }
    }
    fx->turn += 0x300;
    TurnY(&fx->model.place, fx->turn);
    TurnScale(&fx->model.place, fx->size, fx->size, fx->size);
    fx->model.place.t = *(Vec3i *)&fx->rider->place_x;
    fx->model.place.t.y += -0x140000;
    if (fx->fresh != 0) {
        SoundAt(&fx->model.place.t, 0x15);
        fx->fresh = 0;
    }
    if (!(fx->rider->hurt_flags & 0x400)) {
        TaskSetStep(WhirlingModelShrink);
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &fx->model);
    }
}

/*
 * @routine 8004256C WhirlingModelShrink
 * WHAT IT DOES: Lets that model shrink away.
 * HOW: By 0x200 a frame, turning slower; at 0x200 it ends.
 * Entry: its work. Exit: nothing.
 */
void WhirlingModelShrink(TurningModel *fx) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        fx->size -= 0x200;
    }
    if (fx->size == 0x200) {
        TaskEnd();
    }
    fx->turn += 0x12C;
    TurnY(&fx->model.place, fx->turn);
    TurnScale(&fx->model.place, fx->size, fx->size, fx->size);
    memcpy(&fx->model.place.t, &fx->rider->place_x, sizeof(Vec3i));
    fx->model.place.t.y += -0x140000;
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &fx->model);
    }
}

/*
 * @routine 80042638 WhirlingModelFree
 * WHAT IT DOES: Gives the files of that model back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void WhirlingModelFree(TurningModel *fx) {
    fx->model.lists = BlockFree(fx->model.lists);
    fx->model.textures = BlockFree(fx->model.textures);
}

/*
 * @routine 80042670 WhirlingModelMake
 * WHAT IT DOES: Makes the model that whirls about a rider while hurt_flags has 0x400.
 * HOW: A task of kind 0.
 * Entry: the rider. Exit: its work, or NULL.
 */
TurningModel *WhirlingModelMake(Player *rider) {
    TurningModel *fx;

    fx = TaskStart(WhirlingModelInit, 0, 0, 0xC8);
    if (fx != NULL) {
        fx->rider = rider;
    }
    return fx;
}

/*
 * @routine 800426B0 FallingWeightInit
 * WHAT IT DOES: Starts the weight that comes down on a rider.
 * HOW: Waits for its delay, then loads the model.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightInit(FallingWeight *weight) {
    if (weight->delay == 0) {
        SceneMemory();
        weight->model.parts = &falling_weight_lists;
        weight->model.lists = CommonLoadPlainFile();
        weight->model.textures = CommonLoadPackedFile();
        weight->model.more_pictures = 0;
        weight->size = 0x400;
        weight->height = 0x100000;
        weight->speed = 0;
        TaskSetEnd(FallingWeightFree);
        TaskRunStep(FallingWeightRise);
    } else {
        weight->delay--;
    }
}

/*
 * @routine 8004273C FallingWeightRise
 * WHAT IT DOES: Lets the weight go up from the rider who sent it.
 * HOW: It grows to full size and rises faster and faster; 0x50 units up it goes over to the target.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightRise(FallingWeight *weight) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        if (weight->size != FULL_SIZE) {
            weight->size += 0x400;
        }
        weight->speed += 0x20000;
        weight->height += weight->speed;
        if (weight->height > 0x500000) {
            TaskSetStep(FallingWeightDrop);
        }
    }
    TurnX(&weight->model.place, 0);
    TurnScale(&weight->model.place, weight->size, weight->size, weight->size);
    memcpy(&weight->model.place.t, &weight->rider->place_x, sizeof(Vec3i));
    weight->model.place.t.y += weight->height;
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &weight->model);
    }
}

/*
 * @routine 80042820 FallingWeightDrop
 * WHAT IT DOES: Lets the weight fall on the target.
 * HOW: The target is marked by warnings all the time. At exactly 0x22 units over the ground it is hit, with the sound; one unit over it the weight jumps off.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightDrop(FallingWeight *weight) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        weight->target->warnings |= 4;
        weight->speed += -0x20000;
        weight->height += weight->speed;
        if (weight->height == 0x220000) {
            HitAskByBoss(weight->target);
            SoundAt(&weight->model.place.t, 0x19);
        }
        if (weight->height <= 0x10000) {
            weight->speed = 0x50000;
            TaskSetStep(FallingWeightBounceOff);
        }
    }
    memcpy(&weight->model.place.t, &weight->target->place_x, sizeof(Vec3i));
    weight->model.place.t.y += weight->height;
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &weight->model);
    }
}

/*
 * @routine 8004290C FallingWeightBounceOff
 * WHAT IT DOES: Lets the weight bounce off and fall through the ground.
 * HOW: It goes aside by two units a frame and ends 16 units under the place it hit.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightBounceOff(FallingWeight *weight) {
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        weight->speed += -0x8000;
        weight->height += weight->speed;
        if (weight->height < -0x100000 && weight->speed < 0) {
            TaskEnd();
        }
        weight->model.place.t.x += 0x20000;
        weight->model.place.t.y += weight->speed;
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &weight->model);
    }
}

/*
 * @routine 800429C4 FallingWeightFree
 * WHAT IT DOES: Gives the files of the weight back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightFree(FallingWeight *weight) {
    weight->model.lists = BlockFree(weight->model.lists);
    weight->model.textures = BlockFree(weight->model.textures);
}

/*
 * @routine 800429FC FallingWeightMake
 * WHAT IT DOES: Makes the weight that comes down on a rider.
 * HOW: A task of kind 0.
 * Entry: who sends it, the target, how many frames it waits. Exit: its work, or NULL.
 */
FallingWeight *FallingWeightMake(Player *rider, Player *target, s16 delay) {
    FallingWeight *weight;

    weight = TaskStart(FallingWeightInit, 0, 0, 0xC8);
    if (weight != NULL) {
        weight->rider = rider;
        weight->target = target;
        weight->delay = delay;
    }
    return weight;
}
