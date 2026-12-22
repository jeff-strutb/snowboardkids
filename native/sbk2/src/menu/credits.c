/* The credits: the names roll by while every rider and shopkeeper walks past
 * behind them. */
#include "sbk2.h"
#include "menu.h"

enum { LAST_FRAME = 0x1C98, END_FRAME = 0x1CB8, WALK_FROM = 300, WALK_TO = 0x1842, WALK_APART = 61 };
enum { KIND_UFO = 0x73, CLOTHINGS = 4, VIEW_WALKERS = 4 };

/* one who walks past */
typedef struct WalkerKind {
    /* 0x00 */ s16 kind;
    /* 0x02 */ s16 motion;
    /* 0x04 */ u8 unk4;
    /* 0x05 */ s8 signal;
    /* 0x06 */ u16 angle;
    /* 0x08 */ s16 unk8;
    /* 0x0A */ s16 size;
    /* 0x0C */ s32 rise;
} WalkerKind; /* 0x10 */

typedef struct CreditsWalker {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ s16 state;
    /* 0x06 */ s16 which;
    /* 0x08 */ s16 clothing;
    /* 0x0A */ s16 freed;
} CreditsWalker;
TASK_FITS(CreditsWalker);

extern const PackedFile credits_picture_files[CREDITS_PICTURES];
extern s32 credits_walk_edge;     /* how far to the side they come in */
extern s32 credits_walk_step;     /* how far they get in a step */
extern s32 credits_eye_x;     /* the eye: x, y, z and two angles */
extern s32 credits_eye_y;
extern s32 credits_eye_z;
extern s32 credits_eye_up_y;
extern s32 credits_eye_up_z;
extern const WalkerKind credits_walkers[];
extern s16 credits_walker_count;     /* how many walk past */

/*
 * @routine 80003E40 CreditsLight
 * WHAT IT DOES: Lights the view the credits' walkers are in.
 * HOW: A warm light, two weaker ones without colour and a bluish ambient light.
 * Entry: the credits. Exit: nothing.
 */
void CreditsLight(Credits *w) {
    w->lights[0].direction[0] = 0;
    w->lights[0].direction[1] = 0x7F;
    w->lights[0].direction[2] = 0x7F;
    w->lights[0].colour[0] = 0xE0;
    w->lights[0].colour[1] = 0xE0;
    w->lights[0].colour[2] = 0xA0;
    w->lights[1].colour[0] = 0x32;
    w->lights[1].colour[1] = 0x32;
    w->lights[1].colour[2] = 0x32;
    w->lights[1].direction[0] = 0x7F;
    w->lights[1].direction[1] = 0x7F;
    w->lights[1].direction[2] = 0;
    w->lights[2].direction[0] = -0x7F;
    w->lights[2].direction[1] = 0x7F;
    w->lights[2].direction[2] = 0;
    w->lights[2].colour[0] = 0x65;
    w->lights[2].colour[1] = 0x65;
    w->lights[2].colour[2] = 0x65;
    w->ambient[0] = 0x80;
    w->ambient[1] = 0x90;
    w->ambient[2] = 0xA0;
    ViewGroupSetLights(w->views[4].group, 3, w->lights, w->ambient);
}

/*
 * @routine 80003EE0 CreditsSetUp
 * WHAT IT DOES: Sets the credits up.
 * HOW: Loads their letters and six pictures, makes five views of the whole screen, the last with depth, and starts the song.
 * Entry: nothing. Exit: nothing.
 */
void CreditsSetUp(void) {
    Xform eye;
    Credits *w;
    s32 i;

    w = SceneGetMemory(sizeof(Credits));
    OverlayEnter(OVERLAY_CREDITS);
    SceneMakeTasks(64, 0, 0, 0, 0, 0, 0, 0);
    w->next_walker = 0;
    w->clothing = 0;
    w->started = 0;
    w->frame = 0;
    w->text.x = -144;
    w->text.y = 104;
    w->text.palette = 0;
    w->text.text = w->text_buffer;
    w->text_buffer[0] = 0;
    w->font = LettersLoad(1);
    w->song_texts = MessageFileLoad(1);
    w->staff_texts = MessageFileLoad(3);
    w->sheet = LoadPacked(FILE_CREDITS_LETTERS);
    w->words = LoadPacked(FILE_SONG_WORDS_TIMES);
    for (i = 0; i < CREDITS_PICTURES; i++) {
        w->pictures[i] = LoadPacked(credits_picture_files[i].file);
    }
    ViewAdd(&w->views[0], NULL, 0, 11, 0);
    ViewSetScale(&w->views[0], 1.0f, 1.0f);
    ViewSetPlace(&w->views[0], 0, 0, -160, -120, 159, 119);
    ViewSetGroup(&w->views[0], 1);
    ViewAdd(&w->views[1], NULL, 1, 12, 0);
    ViewSetScale(&w->views[1], 1.0f, 1.0f);
    ViewSetGroup(&w->views[1], 1);
    ViewSetPlace(&w->views[1], 0, 0, -160, -120, 159, 119);
    ViewAdd(&w->views[2], NULL, 2, 11, 0);
    ViewSetScale(&w->views[2], 1.0f, 1.0f);
    ViewSetGroup(&w->views[2], 1);
    ViewSetPlace(&w->views[2], 0, 0, -160, -120, 159, 119);
    ViewAdd(&w->views[3], NULL, 3, 11, 0);
    ViewSetScale(&w->views[3], 1.0f, 1.0f);
    ViewSetPlace(&w->views[3], 0, 0, -160, -120, 159, 119);
    ViewSetGroup(&w->views[3], 1);
    ViewAdd(&w->views[4], NULL, 4, 13, 1);
    ViewSetScale(&w->views[4], 1.0f, 1.0f);
    ViewSetPlace(&w->views[4], 0, 0, -160, -120, 159, 119);
    ViewSetGroup(&w->views[4], 1);
    ViewSetLens(&w->views[4], 40.0f, 1.3333334f, 10.0f, 10000.0f);
    XformOrbit(&eye, 0, 0, 0x1400000, 0, 0, 0);
    ViewGroupSetCamera(w->views[4].group, &eye);
    ViewSetFadeColour(&w->views[0], 0, 0, 0);
    ViewFade(&w->views[0], 0, 0);
    ViewFade(&w->views[1], 0, 0);
    ViewFade(&w->views[2], 0, 0);
    ViewFade(&w->views[3], 0, 0);
    ViewFade(&w->views[4], 0, 0);
    SongPlaySwelling(11, 128, 0);
    CreditsLight(w);
    SceneSetStep(CreditsRun);
}

/*
 * @routine 80004368 CreditsRun
 * WHAT IT DOES: Runs the credits until their last frame.
 * HOW: Starts the other parts at first and steps them. At the last frame sound and all views go dark.
 * Entry: nothing. Exit: nothing.
 */
void CreditsRun(void) {
    Credits *w;

    w = SceneMemory();
    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    if (w->frame == LAST_FRAME) {
        SongFadeOut(4);
        ViewFade(&w->views[0], 255, 30);
        ViewFade(&w->views[1], 255, 30);
        ViewFade(&w->views[2], 255, 30);
        ViewFade(&w->views[3], 255, 30);
        ViewFade(&w->views[4], 255, 30);
        SceneSetStep(CreditsFadeOut);
    }
    if (w->started == 0) {
        CreditsSongStart(w);
        StaffRollInit(w);
        CreditsEndPicturesStart(w);
        w->started = 1;
    }
    StaffRollUpdate(w);
    CreditsEndPicturesUpdate(w);
    CreditsSendWalker(w);
    if (TickLast()) {
        w->frame++;
    }
}

/*
 * @routine 80004454 CreditsFadeOut
 * WHAT IT DOES: Runs the credits while they go dark and ends them.
 * HOW: 32 steps after the last one it takes the views away and frees every file.
 * Entry: nothing. Exit: nothing.
 */
void CreditsFadeOut(void) {
    Credits *w;
    s32 i;

    w = SceneMemory();
    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    if (w->frame == END_FRAME) {
        ViewRemove(&w->views[4]);
        ViewRemove(&w->views[3]);
        ViewRemove(&w->views[2]);
        ViewRemove(&w->views[1]);
        ViewRemove(&w->views[0]);
        w->words = BlockFree(w->words);
        w->staff_texts = BlockFree(w->staff_texts);
        w->song_texts = BlockFree(w->song_texts);
        w->font = BlockFree(w->font);
        w->sheet = BlockFree(w->sheet);
        for (i = 0; i < CREDITS_PICTURES; i++) {
            w->pictures[i] = BlockFree(w->pictures[i]);
        }
        SceneEnd(CreditsOver);
    } else {
        StaffRollUpdate(w);
        CreditsEndPicturesUpdate(w);
        CreditsSendWalker(w);
        if (TickLast()) {
            w->frame++;
        }
    }
}

/*
 * @routine 8000454C CreditsOver
 * WHAT IT DOES: Tells the scene that asked for the credits that they are over.
 * HOW: Gives it the result 1.
 * Entry: nothing. Exit: nothing.
 */
void CreditsOver(void) {
    SceneSetResult(1);
}

/*
 * @routine 80004570 CreditsSendWalker
 * WHAT IT DOES: Sends the next one walking past, every 61 steps.
 * HOW: Between frame 300 and 0x1842. After the last one the first comes again in the next clothing.
 * Entry: the credits. Exit: nothing.
 */
void CreditsSendWalker(Credits *w) {
    CreditsWalker *walker;

    if (w->frame < WALK_FROM || w->frame > WALK_TO) {
        w->next_at = WALK_FROM;
    } else if (w->frame == w->next_at) {
        if (w->next_walker >= credits_walker_count) {
            w->next_walker = 0;
            w->clothing = (w->clothing + 1) % CLOTHINGS;
        }
        walker = TaskStart(CreditsWalkerStart, 0, 0, 0);
        if (walker != NULL) {
            walker->which = w->next_walker;
            walker->clothing = w->clothing;
        }
        w->next_walker++;
        w->next_at = w->frame + WALK_APART;
    }
}

/*
 * How far to the side they come in: further out in a window wider than the console's.
 */
static s32 CreditsWalkEdge(void) {
    return (s64)credits_walk_edge * ViewFromRight(VIEW_WALKERS, 160) / 160;
}

/*
 * @routine 8000464C CreditsWalkerStart
 * WHAT IT DOES: Starts one who walks past.
 * HOW: Makes the actor the table names, turned, sized and raised as it says, at the side of the screen, and sets the view's eye.
 * Entry: the task. Exit: nothing.
 */
void CreditsWalkerStart(CreditsWalker *t) {
    Xform eye;
    Credits *w;
    const WalkerKind *kind;

    w = SceneMemory();
    kind = &credits_walkers[t->which];
    t->freed = 0;
    t->state = 0;
    t->actor = TaskGetBlock(sizeof(Actor));
    ActorOpen(t->actor, kind->kind, &w->views[4], t->clothing, -1, -1, -1);
    t->actor->at = identity_matrix;
    TurnY(&t->actor->at, kind->angle);
    TurnScale(&t->actor->at, kind->size, kind->size, kind->size);
    t->actor->at.t.x = CreditsWalkEdge();
    t->actor->at.t.y += kind->rise;
    ActorSetSignal(t->actor, kind->signal);
    XformOrbit(&eye, credits_eye_x, credits_eye_y, credits_eye_z, 0, credits_eye_up_y, credits_eye_up_z);
    ViewGroupSetCamera(w->views[4].group, &eye);
    TaskSetEnd(CreditsWalkerEnd);
    TaskSetStep(CreditsWalkerUpdate);
}

/*
 * @routine 800047A0 CreditsWalkerUpdate
 * WHAT IT DOES: Moves one who walks past and draws it, until it is off the other side.
 * HOW: State 0 starts its motion. The UFO's own task is told two things more, 3 and then 8 in each tick.
 * Entry: the task. Exit: nothing.
 */
void CreditsWalkerUpdate(CreditsWalker *t) {
    const WalkerKind *kind;

    kind = &credits_walkers[t->which];
    switch (t->state) {
    case 0:
        ActorPlay(t->actor, kind->motion);
        t->state = 1;
        break;
    case 1:
        if (kind->kind == KIND_UFO) {
            ActorSetSignal(t->actor, 3);
            t->state = 2;
        }
        ActorStep(t->actor);
        break;
    case 2:
        if (kind->kind == KIND_UFO) {
            ActorSetSignal(t->actor, 8);
        }
        ActorStep(t->actor);
        break;
    }
    t->actor->at.t.x -= TickPart(credits_walk_step);
    if (t->actor->at.t.x < -CreditsWalkEdge()) {
        ActorClose(t->actor);
        t->freed = 1;
        TaskEnd();
    } else {
        ActorDraw(t->actor);
    }
}

/*
 * @routine 800048D0 CreditsWalkerEnd
 * WHAT IT DOES: Gives back the memory of one who walked past.
 * HOW: Frees what the actor holds, unless that was done, and the actor.
 * Entry: the task. Exit: nothing.
 */
void CreditsWalkerEnd(CreditsWalker *t) {
    if (t->freed == 0) {
        ActorClose(t->actor);
    }
    t->actor = BlockFree(t->actor);
}
