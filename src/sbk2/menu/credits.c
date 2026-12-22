/* The credits: the names roll by while every rider and shopkeeper walks past
 * behind them. */
#include "sbk2.h"

enum { LAST_FRAME = 0x1C98, END_FRAME = 0x1CB8, WALK_FROM = 300, WALK_TO = 0x1842, WALK_APART = 61 };
enum { KIND_UFO = 0x73, PICTURES = 6, CLOTHINGS = 4 };

typedef struct View {
    u8 pad000[0x16];
    /* 0x016 */ u16 number;
    u8 pad018[0xC2];
    /* 0x0DA */ u16 id;
    u8 pad0DC[0xFC];
} View; /* 0x1D8 */

typedef struct Light {
    u8 color[4];
    s8 dir[4];
} Light;

typedef struct Actor {
    u8 pad000[0x18];
    /* 0x018 */ Xform at;
    u8 pad038[0x128];
} Actor; /* 0x160 */

typedef struct RomFile {
    s32 start;
    s32 end;
    s32 size;
} RomFile;

typedef struct Text {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ s16 unk4;
    /* 0x08 */ char *string;
    /* 0x0C */ char buffer[0x10];
} Text; /* 0x1C */

typedef struct Credits {
    /* 0x000 */ s8 started;
    /* 0x002 */ s16 frame;
    s32 pad004;
    /* 0x008 */ View views[5];
    /* 0x940 */ Text text;
    /* 0x95C */ void *words;
    /* 0x960 */ void *font;
    /* 0x964 */ void *texts;
    /* 0x968 */ void *staff_texts;
    u8 pad96C[0x4C];
    /* 0x9B8 */ void *pictures[PICTURES];
    u8 pad9D0[0x41C];
    /* 0xDEC */ void *sheet;
    u8 padDF0[0x50];
    /* 0xE40 */ s16 next_walker;
    /* 0xE42 */ s16 clothing;
    /* 0xE44 */ Light lights[3];
    /* 0xE5C */ u8 ambient[4];
    /* 0xE60 */ s16 next_at;    /* the frame the next one walks in */
    u8 padE62[6];
} Credits; /* 0xE68 */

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

typedef struct Walker {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ s16 state;
    /* 0x06 */ s16 which;
    /* 0x08 */ s16 clothing;
    /* 0x0A */ s16 freed;
} Walker;

extern RomFile credits_picture_files[PICTURES];
extern s32 credits_walk_edge;     /* how far to the side they come in */
extern s32 credits_walk_step;     /* how far they get in a frame */
extern s32 credits_eye_x;     /* the eye: x, y, z and two angles */
extern s32 credits_eye_y;
extern s32 credits_eye_z;
extern s32 credits_eye_up_y;
extern s32 credits_eye_up_z;
extern WalkerKind credits_walkers[];
extern s16 credits_walker_count;     /* how many walk past */
extern Xform identity_matrix;   /* no turn, at the origin */

/* files in the ROM, and where overlay C lies there and in memory */
extern u8 credits_letters_file[], credits_letters_file_end[], song_words_file[], song_words_file_end[];
extern u8 credits_overlay_rom[], credits_overlay_rom_end[];
extern u8 credits_code[], credits_code_end[], staff_roll_cues[];
extern u8 credits_bss_end[], credits_bss[], credits_data_end[];

void ActorSetSignal(Actor *a, s8 signal);
void ActorOpen(Actor *a, s32 kind, View *view, s8 clothing, s8 board, s8 colors, s16 held);
void ActorClose(Actor *a);
void ActorPlay(Actor *a, s16 motion);
s32 ActorStep(Actor *a);
void ActorDraw(Actor *a);
void *MessageFileLoad(s32 which);
void *LettersLoad(s32 which);
void RomLoadOverlay(void *rom, void *rom_end, void *start, void *text, void *text_end, void *data, void *data_end, void *bss, void *bss_end);
void SongPlaySwelling(s32 song, s32 volume, s32 unk);
void SongFadeOut(s32 frames);
void SceneEnd(void (*on_end)(void));
void SceneSetResult(s16 result);
void SceneSetStep(void (*update)(void));
void SceneMakeTasks(s32 kind0, s32 kind1, s32 kind2, s32 kind3, s32 kind4, s32 kind5, s32 kind6, s32 kind7);
void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void TurnY(Xform *to, u16 angle);
void TurnScale(Xform *at, s16 x, s16 y, s16 z);
void XformOrbit(Xform *to, s32 x, s32 y, s32 z, s16 turn_x, s16 turn_y, s16 turn_z);
void ViewSetPlace(View *view, s32 x, s32 y, s32 left, s32 top, s32 right, s32 bottom);
void ViewSetScale(View *view, f32 x, f32 y);
void ViewSetLens(View *view, f32 angle, f32 aspect, f32 near, f32 far);
void ViewAdd(View *view, View *parent, s32 number, s32 order, s32 deep);
void ViewGroupSetLights(u16 view, s32 count, Light *lights, u8 *ambient);
void ViewGroupSetCamera(u16 view, Xform *eye);
void ViewFade(View *view, s32 to, s32 frames);
void ViewSetFadeColour(View *view, s32 red, s32 green, s32 blue);
void ViewSetGroup(View *view, s32 id);
void ViewRemove(View *view);
void CreditsEndPicturesStart(Credits *w);
void CreditsEndPicturesUpdate(Credits *w);
void CreditsSongStart(Credits *w);
void StaffRollInit(Credits *w);
void StaffRollUpdate(Credits *w);

void CreditsRun(void);
void CreditsFadeOut(void);
void CreditsOver(void);
void CreditsSendWalker(Credits *w);
void CreditsWalkerStart();
void CreditsWalkerUpdate();
void CreditsWalkerEnd();

/*
 * @routine 80003E40 CreditsLight
 * WHAT IT DOES: Lights the view the credits' walkers are in.
 * HOW: A warm light, two weaker ones without colour and a bluish ambient light.
 * Entry: the credits. Exit: nothing.
 */
void CreditsLight(Credits *w) {
    w->lights[0].dir[0] = 0;
    w->lights[0].dir[1] = 0x7F;
    w->lights[0].dir[2] = 0x7F;
    w->lights[0].color[0] = 0xE0;
    w->lights[0].color[1] = 0xE0;
    w->lights[0].color[2] = 0xA0;
    w->lights[1].color[0] = 0x32;
    w->lights[1].color[1] = 0x32;
    w->lights[1].color[2] = 0x32;
    w->lights[1].dir[0] = 0x7F;
    w->lights[1].dir[1] = 0x7F;
    w->lights[1].dir[2] = 0;
    w->lights[2].dir[0] = -0x7F;
    w->lights[2].dir[1] = 0x7F;
    w->lights[2].dir[2] = 0;
    w->lights[2].color[0] = 0x65;
    w->lights[2].color[1] = 0x65;
    w->lights[2].color[2] = 0x65;
    w->ambient[0] = 0x80;
    w->ambient[1] = 0x90;
    w->ambient[2] = 0xA0;
    ViewGroupSetLights(w->views[4].id, 3, w->lights, w->ambient);
}

/*
 * @routine 80003EE0 CreditsSetUp
 * WHAT IT DOES: Sets the credits up.
 * HOW: Loads their code, overlay C, their letters and six pictures, makes five views of the whole screen, the last with depth, and starts the song.
 * Entry: nothing. Exit: nothing.
 */
void CreditsSetUp(void) {
    Xform eye;
    Credits *w;
    s32 i;

    w = SceneGetMemory(sizeof(Credits));
    RomLoadOverlay(credits_overlay_rom, credits_overlay_rom_end, CreditsEndPicturesStart, credits_code, credits_code_end, staff_roll_cues, credits_data_end, credits_bss, credits_bss_end);
    SceneMakeTasks(64, 0, 0, 0, 0, 0, 0, 0);
    w->next_walker = 0;
    w->clothing = 0;
    w->started = 0;
    w->frame = 0;
    w->text.x = -144;
    w->text.y = 104;
    w->text.unk4 = 0;
    w->text.string = w->text.buffer;
    w->text.buffer[0] = 0;
    w->font = LettersLoad(1);
    w->texts = MessageFileLoad(1);
    w->staff_texts = MessageFileLoad(3);
    w->sheet = LoadPacked(credits_letters_file, credits_letters_file_end, 0x2448);
    w->words = LoadPacked(song_words_file, song_words_file_end, 0x2B0);
    for (i = 0; i < PICTURES; i++) {
        w->pictures[i] = LoadPacked(credits_picture_files[i].start, credits_picture_files[i].end, credits_picture_files[i].size);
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
    ViewGroupSetCamera(w->views[4].id, &eye);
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
 * HOW: Starts the parts of overlay C at first and steps them. At the last frame, which it stores once more, sound and all views go dark.
 * Entry: nothing. Exit: nothing.
 */
void CreditsRun(void) {
    Credits *w;

    w = SceneMemory();
    if (w->frame == LAST_FRAME) {
        w->frame = LAST_FRAME;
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
    w->frame++;
}

/*
 * @routine 80004454 CreditsFadeOut
 * WHAT IT DOES: Runs the credits while they go dark and ends them.
 * HOW: 32 frames after the last one it takes the views away and frees every file.
 * Entry: nothing. Exit: nothing.
 */
void CreditsFadeOut(void) {
    Credits *w;
    s32 i;

    w = SceneMemory();
    if (w->frame == END_FRAME) {
        ViewRemove(&w->views[4]);
        ViewRemove(&w->views[3]);
        ViewRemove(&w->views[2]);
        ViewRemove(&w->views[1]);
        ViewRemove(&w->views[0]);
        w->words = BlockFree(w->words);
        w->staff_texts = BlockFree(w->staff_texts);
        w->texts = BlockFree(w->texts);
        w->font = BlockFree(w->font);
        w->sheet = BlockFree(w->sheet);
        for (i = 0; i < PICTURES; i++) {
            w->pictures[i] = BlockFree(w->pictures[i]);
        }
        SceneEnd(CreditsOver);
    } else {
        StaffRollUpdate(w);
        CreditsEndPicturesUpdate(w);
        CreditsSendWalker(w);
        w->frame++;
    }
}

/*
 * @routine 8000454C CreditsOver
 * WHAT IT DOES: Tells the scene that asked for the credits that they are over.
 * HOW: Gives it the result 1; asks for its own memory without using it.
 * Entry: nothing. Exit: nothing.
 */
void CreditsOver(void) {
    SceneMemory();
    SceneSetResult(1);
}

/*
 * @routine 80004570 CreditsSendWalker
 * WHAT IT DOES: Sends the next one walking past, every 61 frames.
 * HOW: Between frame 300 and 0x1842. After the last one the first comes again in the next clothing.
 * Entry: the credits. Exit: nothing.
 */
void CreditsSendWalker(Credits *w) {
    Walker *walker;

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
 * @routine 8000464C CreditsWalkerStart
 * WHAT IT DOES: Starts one who walks past.
 * HOW: Makes the actor the table names, turned, sized and raised as it says, at the side of the screen, and sets the view's eye.
 * Entry: the task. Exit: nothing.
 */
void CreditsWalkerStart(Walker *t) {
    Xform eye;
    Credits *w;
    WalkerKind *kind;

    w = SceneMemory();
    kind = &credits_walkers[t->which];
    t->freed = 0;
    t->state = 0;
    t->actor = TaskGetBlock(sizeof(Actor));
    ActorOpen(t->actor, kind->kind, &w->views[4], t->clothing, -1, -1, -1);
    t->actor->at = identity_matrix;
    TurnY(&t->actor->at, kind->angle);
    TurnScale(&t->actor->at, kind->size, kind->size, kind->size);
    t->actor->at.t.x = credits_walk_edge;
    t->actor->at.t.y += kind->rise;
    ActorSetSignal(t->actor, kind->signal);
    XformOrbit(&eye, credits_eye_x, credits_eye_y, credits_eye_z, 0, credits_eye_up_y, credits_eye_up_z);
    ViewGroupSetCamera(w->views[4].id, &eye);
    TaskSetEnd(CreditsWalkerEnd);
    TaskSetStep(CreditsWalkerUpdate);
}

/*
 * @routine 800047A0 CreditsWalkerUpdate
 * WHAT IT DOES: Moves one who walks past and draws it, until it is off the other side.
 * HOW: State 0 starts its motion. The UFO's own task is told two things more, 3 and then 8 in each frame. Asks for the credits' memory without using it.
 * Entry: the task. Exit: nothing.
 */
void CreditsWalkerUpdate(Walker *t) {
    WalkerKind *kind;

    SceneMemory();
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
    t->actor->at.t.x -= credits_walk_step;
    if (t->actor->at.t.x < -credits_walk_edge) {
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
 * HOW: Frees what the actor holds, unless that was done, and the actor. Asks for the credits' memory without using it.
 * Entry: the task. Exit: nothing.
 */
void CreditsWalkerEnd(Walker *t) {
    SceneMemory();
    if (t->freed == 0) {
        ActorClose(t->actor);
    }
    t->actor = BlockFree(t->actor);
}
