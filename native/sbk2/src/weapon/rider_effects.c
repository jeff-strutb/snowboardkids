/* What is seen of a hit on a rider: the models that stay on the rider or over
 * the head, the burst that ends them, the boom of a blast, and the weight that
 * comes down on a rider from above. */
#include "sbk2.h"

enum { PIECES = 6, PIECE_GOLD = 0x2B, PIECE_SMOKE = 0x2F };
enum { FULL_SIZE = 0x2000 };
enum { BODY_CHEST = 7 };            /* the part of a rider the lying model stays on */
enum { WEIGHT_WARNS = 4 };          /* in warnings: a weight comes down on him */

/* Player.hurt_flags: what the models wait for */
enum { HURT_LIES = 0x20, HURT_SHUT_IN = 0x40, HURT_HELD = 0x80, HURT_WHIRLED = 0x400 };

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
    /* 0x00 */ WorldPicture sprite;
    /* 0x20 */ s32 rise;
} Piece;

typedef struct Burst {
    /* 0x00 */ Piece pieces[PIECES];
    /* 0xD8 */ const SpriteSheet *sheet;
    /* 0xDC */ s8 frame;
    /* 0xDD */ s8 age;
} Burst;

/* the boom of a blast */
typedef struct Boom {
    /* 0x00 */ Model model;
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
    s32 crossed;               /* it has just gone over to the target */
} FallingWeight;

extern Vtx burst_piece_corners[4];
extern Vec3i burst_piece_speeds[];   /* how the pieces of a burst fly */
extern ModelLists lying_model_lists, enclosing_model_lists, held_model_lists, blast_boom_lists, whirling_model_lists, falling_weight_lists;

/* Loads the files the models of a hit and those a rider wears are drawn from. */
void EffectModelLoad(Model *model, const ModelLists *lists) {
    model->lists = lists;
    model->shapes = CommonLoadPlainFile();
    model->pictures = CommonLoadPackedFile();
    model->paint = NULL;
}

/* Gives them back. */
void EffectModelFree(Model *model) {
    model->shapes = BlockFree(model->shapes);
    model->pictures = BlockFree(model->pictures);
}

/* A size that grows by so much a step, until it is full. */
s32 EffectSizeGrow(s32 size, s32 more) {
    size += TickPart(more);
    return size > FULL_SIZE ? FULL_SIZE : size;
}

/* Shows a model in all views that can see it. */
void EffectModelShow(Model *model) {
    s32 i;

    for (i = 0; i < 4; i++) {
        SeenModelShow(i, model);
    }
}

/*
 * @routine 80041570 LyingModelInit
 * WHAT IT DOES: Starts the model that lies on a rider while hurt_flags has 0x20.
 * HOW: Loads it and turns it by 0x800.
 * Entry: its work. Exit: nothing.
 */
void LyingModelInit(RiderModel *fx) {
    TurnX(&fx->model.at, 0x800);
    EffectModelLoad(&fx->model, &lying_model_lists);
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
    fx->model.at.t = fx->rider->parts[BODY_CHEST].at.t;
    if (!(fx->rider->hurt_flags & HURT_LIES)) {
        TaskSetStep(LyingModelShrink);
    }
    if (fx->fresh != 0) {
        fx->fresh = 0;
        SoundAt(&fx->model.at.t, 0xE);
    }
    EffectModelShow(&fx->model);
}

/*
 * @routine 8004168C LyingModelShrink
 * WHAT IT DOES: Lets that model shrink into the ground.
 * HOW: Only its height shrinks, by 0x200 a step, while it sinks a unit; at 0x200 it ends.
 * Entry: its work. Exit: nothing.
 */
void LyingModelShrink(RiderModel *fx) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        fx->size -= TickPart(0x200);
    }
    if (fx->size <= 0x200) {
        TaskEnd();
    }
    fx->model.at.m[2][1] = -fx->size;
    fx->model.at.t.y += TickPart(-0x10000);
    EffectModelShow(&fx->model);
}

/*
 * @routine 80041724 LyingModelFree
 * WHAT IT DOES: Gives the files of that model back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void LyingModelFree(RiderModel *fx) {
    EffectModelFree(&fx->model);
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
    EffectModelLoad(&fx->model, &enclosing_model_lists);
    fx->size = 0x400;
    SoundAt(&fx->rider->place, 0x13);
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

    at = fx->rider->place;
    if (!(fx->rider->hurt_flags & HURT_SHUT_IN)) {
        at.y += 0x100000;
        BurstMakeBright(&at);
        TaskEnd();
        return;
    }
    if (fx->size != FULL_SIZE) {
        fx->size = EffectSizeGrow(fx->size, 0x400);
        fx->model.at = identity_matrix;
        TurnScale(&fx->model.at, fx->size, fx->size, fx->size);
    }
    at.y -= 0x20000;
    if (TouchPushByPost(&at, 0x180000, 0x320000, fx->rider->rider_number) != 0) {
        fx->rider->shell_touched |= 1;
    }
    fx->model.matrix = NULL;
    for (i = 0; i < 4; i++) {
        if (fx->model.lists->pass[0] != NULL) {
            DrawAdd(i, 1, EnclosingModelDrawSolid, fx);
        }
        if (fx->model.lists->pass[1] != NULL) {
            DrawAdd(i, 3, EnclosingModelDrawClear, fx);
        }
        if (fx->model.lists->pass[2] != NULL) {
            DrawAdd(i, 5, EnclosingModelDrawOverlay, fx);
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
    EffectModelFree(&fx->model);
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
    fx->model.at.t = fx->rider->place;
    ModelDrawFirst(&fx->model);
}

/*
 * @routine 80041A60 EnclosingModelDrawClear
 * WHAT IT DOES: Draws the clear pass of the model a rider is shut into.
 * HOW: Puts it where the rider stands by now.
 * Entry: its work. Exit: nothing.
 */
void EnclosingModelDrawClear(RiderModel *fx) {
    fx->model.at.t = fx->rider->place;
    ModelDrawSecond(&fx->model);
}

/*
 * @routine 80041A9C EnclosingModelDrawOverlay
 * WHAT IT DOES: Draws the overlay pass of the model a rider is shut into.
 * HOW: Puts it where the rider stands by now.
 * Entry: its work. Exit: nothing.
 */
void EnclosingModelDrawOverlay(RiderModel *fx) {
    fx->model.at.t = fx->rider->place;
    ModelDrawThird(&fx->model);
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
        burst->pieces[i].sprite.corners = burst_piece_corners;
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
 * HOW: They fall faster and faster. Every fourth step all take the next picture; after 16 steps the burst ends.
 * Entry: its work. Exit: nothing.
 */
void BurstRun(Burst *burst) {
    Race *race;
    WorldPicture *first;
    Piece *piece;
    s32 i;
    s32 j;

    race = SceneMemory();
    if (race->paused == 0) {
        for (i = 0; i < PIECES; i++) {
            piece = &burst->pieces[i];
            piece->sprite.at.x += TickPart(burst_piece_speeds[i].x);
            piece->sprite.at.y += TickPart(piece->rise);
            piece->sprite.at.z += TickPart(burst_piece_speeds[i].z);
            piece->rise += TickPart(-0x10000);
        }
        if (TickWhole() && !(burst->age & 3)) {
            first = &burst->pieces[0].sprite;
            WorldPictureSetFrame(first, burst->sheet, burst->frame + (burst->age >> 2));
            for (i = 1; i < PIECES; i++) {
                piece = &burst->pieces[i];
                piece->sprite.image = first->image;
                piece->sprite.palette = first->palette;
                piece->sprite.width = first->width;
                piece->sprite.height = first->height;
            }
        }
        if (TickLast()) {
            burst->age++;
            if (burst->age == 16) {
                TaskEnd();
            }
        }
    }
    for (i = 0; i < 4; i++) {
        for (j = 0; j < PIECES; j++) {
            if (burst->frame != PIECE_SMOKE) {
                FadedPictureShow(i, &burst->pieces[j].sprite);
            } else {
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
    EffectModelLoad(&fx->model, &held_model_lists);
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

    XformJoin(&fx->hold, &fx->rider->parts[BODY_BOARD].at, &fx->model.at);
    if (!(fx->rider->hurt_flags & HURT_HELD)) {
        at = fx->rider->place;
        at.y += 0x100000;
        BurstMakeSmoke(&at);
        TaskEnd();
    }
    if (fx->fresh != 0) {
        fx->fresh = 0;
        SoundAt(&fx->model.at.t, 0x12);
    }
    EffectModelShow(&fx->model);
}

/*
 * @routine 80042070 HeldModelFree
 * WHAT IT DOES: Gives the files of that model back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void HeldModelFree(HeldModel *fx) {
    EffectModelFree(&fx->model);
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
    EffectModelLoad(&boom->model, &blast_boom_lists);
    boom->size = 0;
    boom->turn = 0;
    boom->alpha = 0xFF;
    SoundAt(&boom->model.at.t, 0x14);
    TaskSetEnd(BlastBoomFree);
    TaskRunStep(BlastBoomGrow);
}

/* Turns the boom a little on and shows it in all views, as see-through as it is. */
void BlastBoomShow(Boom *boom) {
    s32 i;

    boom->turn += TickPart(0x300);
    TurnY(&boom->model.at, boom->turn);
    TurnScale(&boom->model.at, boom->size, boom->size, boom->size);
    boom->model.alpha = boom->alpha;
    for (i = 0; i < 4; i++) {
        FadedModelShow(i, &boom->model);
    }
}

/*
 * @routine 80042160 BlastBoomGrow
 * WHAT IT DOES: Lets the boom grow and hits who is in it.
 * HOW: It goes a quarter of the way to 0x4000 each step and turns. All riders within its size but the owner are hit. At 0x3C00 it fades.
 * Entry: its work. Exit: nothing.
 */
void BlastBoomGrow(Boom *boom) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        boom->size += TickEase(0x4000 - boom->size, 4);
    }
    if (boom->size == 0) {
        boom->size += 0x1000;
    }
    TouchBurst(&boom->model.at.t, boom->owner, boom->size * 240);
    BlastBoomShow(boom);
    if (boom->size >= 0x3C00) {
        TaskSetStep(BlastBoomFade);
    }
}

/*
 * @routine 80042254 BlastBoomFade
 * WHAT IT DOES: Lets the boom fade.
 * HOW: Its alpha goes down by 0x18 a step; below that it ends.
 * Entry: its work. Exit: nothing.
 */
void BlastBoomFade(Boom *boom) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        boom->alpha -= TickPart(0x18);
    }
    if (boom->alpha < 0x18) {
        TaskEnd();
    } else {
        BlastBoomShow(boom);
    }
}

/*
 * @routine 80042308 BlastBoomFree
 * WHAT IT DOES: Gives the files of the boom back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void BlastBoomFree(Boom *boom) {
    EffectModelFree(&boom->model);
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
        boom->model.at.t = *at;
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
        boom->model.at.t = *at;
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
    EffectModelLoad(&fx->model, &whirling_model_lists);
    fx->size = 0x200;
    fx->fresh = 1;
    TaskSetEnd(WhirlingModelFree);
    TaskRunStep(WhirlingModelFollow);
}

/* Puts that model about its rider, turned so much further in a step. */
void WhirlingModelPlace(TurningModel *fx, s32 turn) {
    fx->turn += TickPart(turn);
    TurnY(&fx->model.at, fx->turn);
    TurnScale(&fx->model.at, fx->size, fx->size, fx->size);
    fx->model.at.t = fx->rider->place;
    fx->model.at.t.y -= 0x140000;
}

/*
 * @routine 8004247C WhirlingModelFollow
 * WHAT IT DOES: Keeps that model about the rider.
 * HOW: It grows to full size and turns by 0x300 a step, its middle 20 units under the rider's. Its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void WhirlingModelFollow(TurningModel *fx) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0 && fx->size != FULL_SIZE) {
        fx->size = EffectSizeGrow(fx->size, 0x200);
    }
    WhirlingModelPlace(fx, 0x300);
    if (fx->fresh != 0) {
        SoundAt(&fx->model.at.t, 0x15);
        fx->fresh = 0;
    }
    if (!(fx->rider->hurt_flags & HURT_WHIRLED)) {
        TaskSetStep(WhirlingModelShrink);
    }
    EffectModelShow(&fx->model);
}

/*
 * @routine 8004256C WhirlingModelShrink
 * WHAT IT DOES: Lets that model shrink away.
 * HOW: By 0x200 a step, turning slower; at 0x200 it ends.
 * Entry: its work. Exit: nothing.
 */
void WhirlingModelShrink(TurningModel *fx) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        fx->size -= TickPart(0x200);
    }
    if (fx->size <= 0x200) {
        TaskEnd();
    }
    WhirlingModelPlace(fx, 0x12C);
    EffectModelShow(&fx->model);
}

/*
 * @routine 80042638 WhirlingModelFree
 * WHAT IT DOES: Gives the files of that model back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void WhirlingModelFree(TurningModel *fx) {
    EffectModelFree(&fx->model);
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
    if (!TickWhole()) {
        return; /* nothing is seen of it yet */
    }
    if (weight->delay == 0) {
        EffectModelLoad(&weight->model, &falling_weight_lists);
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
 * HOW: It grows to full size and rises faster and faster; 0x50 units up it goes over to the target. Its speed changes with a whole step, so
 *   that it is as high after each as it should be.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightRise(FallingWeight *weight) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (weight->size != FULL_SIZE) {
            weight->size = EffectSizeGrow(weight->size, 0x400);
        }
        if (TickWhole()) {
            weight->speed += 0x20000;
        }
        weight->height += TickPart(weight->speed);
        if (TickLast() && weight->height > 0x500000) {
            weight->crossed = 1;
            TaskSetStep(FallingWeightDrop);
        }
    }
    TurnX(&weight->model.at, 0);
    TurnScale(&weight->model.at, weight->size, weight->size, weight->size);
    weight->model.at.t = weight->rider->place;
    weight->model.at.t.y += weight->height;
    EffectModelShow(&weight->model);
}

/*
 * @routine 80042820 FallingWeightDrop
 * WHAT IT DOES: Lets the weight fall on the target.
 * HOW: The target is marked by warnings all the time. At exactly 0x22 units over the ground it is hit, with the sound; one unit over it the weight jumps off.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightDrop(FallingWeight *weight) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        weight->target->warnings |= WEIGHT_WARNS;
        if (TickWhole()) {
            weight->speed -= 0x20000;
        }
        weight->height += TickPart(weight->speed);
        if (TickLast()) {
            if (weight->height == 0x220000) {
                HitAskByBoss(weight->target);
                SoundAt(&weight->model.at.t, 0x19);
            }
            if (weight->height <= 0x10000) {
                weight->speed = 0x50000;
                TaskSetStep(FallingWeightBounceOff);
            }
        }
    }
    if (weight->crossed != 0) {
        weight->crossed = 0;
        DrawCut(&weight->model);
    }
    weight->model.at.t = weight->target->place;
    weight->model.at.t.y += weight->height;
    EffectModelShow(&weight->model);
}

/*
 * @routine 8004290C FallingWeightBounceOff
 * WHAT IT DOES: Lets the weight bounce off and fall through the ground.
 * HOW: It goes aside by two units a step and ends 16 units under the place it hit.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightBounceOff(FallingWeight *weight) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            weight->speed -= 0x8000;
        }
        weight->height += TickPart(weight->speed);
        if (TickLast() && weight->height < -0x100000 && weight->speed < 0) {
            TaskEnd();
        }
        weight->model.at.t.x += TickPart(0x20000);
        weight->model.at.t.y += TickPart(weight->speed);
    }
    EffectModelShow(&weight->model);
}

/*
 * @routine 800429C4 FallingWeightFree
 * WHAT IT DOES: Gives the files of the weight back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void FallingWeightFree(FallingWeight *weight) {
    EffectModelFree(&weight->model);
}

/*
 * @routine 800429FC FallingWeightMake
 * WHAT IT DOES: Makes the weight that comes down on a rider.
 * HOW: A task of kind 0.
 * Entry: who sends it, the target, how many steps it waits. Exit: its work, or NULL.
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
