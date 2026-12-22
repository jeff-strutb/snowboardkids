/* The scenes that tell the story between races: a script of one or more parts
 * for each course, played with actors on a stage. */
#include "sbk2.h"

enum { COURSES = 14, PARTS = 3 };
enum { PAD_START = 0x1000, PAD_B = 0x4000 };
enum {
    STEP_FIND = 0, STEP_CHECK = 1, STEP_SET_UP = 2, STEP_START = 3, STEP_WAIT = 4, STEP_PLAY = 5,
    STEP_SKIP = 6, STEP_FADE = 7, STEP_CLEAR = 8, STEP_CLEAR_WAIT = 9, STEP_FREE = 10, STEP_DONE = 11
};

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

typedef struct Place {
    u8 pad00[0x88];
} Place;

typedef struct Stage {
    u8 pad0000[0x10];
    /* 0x0010 */ Place place;
    u8 pad0098[0x1190];
} Stage; /* 0x1228 */

typedef struct Cutscene {
    /* 0x0000 */ s16 part;     /* the part being played, 0 before the first */
    /* 0x0002 */ u8 step;
    /* 0x0003 */ u8 skipped;
    s32 pad0004;
    /* 0x0008 */ View view;
    /* 0x01E0 */ View over;
    /* 0x03B8 */ View behind;
    /* 0x0590 */ Light lights[3];
    /* 0x05A8 */ u8 ambient[4];
    u8 pad05AC[4];
    /* 0x05B0 */ Stage stage;
    /* 0x17D8 */ void *script;
    /* 0x17DC */ s16 fade;
    /* 0x17DE */ s16 delay;
    /* 0x17E0 */ s8 answer;
    u8 pad17E1[7];
} Cutscene; /* 0x17E8 */

extern s16 script_course;    /* the script looked for: course, scene, part */
extern s16 script_scene;
extern s16 script_part;
extern s32 cutscene_test_course;    /* the test loop's course and scene */
extern s32 cutscene_test_scene;
extern s16 cutscene_course;    /* the course whose scene is shown */
extern s16 cutscene_scene;    /* which of its scenes */
extern s32 pads_held[];  /* the buttons just pressed */
extern s32 pads_pressed[];  /* the buttons held */

/* where overlay D lies in the ROM and in memory */
extern u8 cutscene_overlay_rom[], cutscene_overlay_rom_end[];
extern u8 CutsceneCommandFind[], cutscene_code[], cutscene_code_end[], cutscene_data[];
extern u8 cutscene_data_end[], cutscene_copy_full[], cutscene_bss_end[];

void PlaceLight(Place *place, Light *lights, u8 *ambient);
void PlaceDrawTaskMake(Stage *stage, Place *place);
void FrontFlowStart(void);
void RomLoadOverlay(void *rom, void *rom_end, void *start, void *text, void *text_end, void *data, void *data_end, void *bss, void *bss_end);
void SongFadeOut(s32 frames);
void MusicStopSounds(s32 frames);
void SceneStart(void (*update)(void), u8 priority);
void SceneStartChild(void (*update)(void), u8 priority);
void SceneEnd(void (*on_end)(void));
void SceneSetResult(s16 result);
void SceneSetStep(void (*update)(void));
void SceneMakeTasks(s32 kind0, s32 kind1, s32 kind2, s32 kind3, s32 kind4, s32 kind5, s32 kind6, s32 kind7);
void TaskEndKind(u8 kind);
void XformOrbit(Xform *to, s32 x, s32 y, s32 z, s16 turn_x, s16 turn_y, s16 turn_z);
void PictureRateSet(s32 on);
void ViewSetPlace(View *view, s32 x, s32 y, s32 left, s32 top, s32 right, s32 bottom);
void ViewSetScale(View *view, f32 x, f32 y);
void ViewSetLens(View *view, f32 angle, f32 aspect, f32 near, f32 far);
void ViewAdd(View *view, View *parent, s32 number, s32 order, s32 deep);
void ViewGroupSetCamera(u16 view, Xform *eye);
void ViewFade(View *view, s32 to, s32 frames);
void ViewSetFadeColour(View *view, s32 red, s32 green, s32 blue);
void ViewSetGroup(View *view, s32 id);
void ViewRemove(View *view);
void CutscenePlayerInit(Stage *stage, View *view, View *over, View *behind);
void CutscenePlayerFree(Stage *stage);
void CutsceneFiguresDisplayOff(Stage *stage);
void CutscenePlayerStart(Stage *stage, View *view, Light *lights, u8 *ambient, s16 from, u8 paused);
s32 CutscenePlayerUpdate(Stage *stage);
s16 CutsceneScriptCount(s16 course, s16 scene);
u8 CutsceneScriptTitle(void);
void *CutsceneScriptLoad(s16 course, s16 scene, s16 part);
s32 CutsceneScriptTake(void *script);
void CutsceneScriptInit(Stage *stage);
void CutsceneScriptFree(void);
void CutsceneTitleShow(s32 kind, s8 course, u8 count);
void FadingRowStart(s8 *answer);

void CutsceneSetUp(void);
void CutsceneNextPart(void);
void CutscenePlayPart(void);
void CutsceneWaitAnswer(void);
void CutsceneOver(void);
void CutsceneTestShow(void);
void CutsceneTestWait(void);
void CutsceneTestLeave(void);

/*
 * @routine 80003450 CutsceneChoose
 * WHAT IT DOES: Chooses the scene of the story that is shown next.
 * HOW: Stores the course and which of its scenes.
 * Entry: the course, 0 before the race, 1 or 2 after it. Exit: nothing.
 */
void CutsceneChoose(s16 course, s16 scene) {
    cutscene_course = course;
    cutscene_scene = scene;
}

/*
 * @routine 80003464 CutsceneAnswerNo
 * WHAT IT DOES: Tells its callers no; what they ask is not known.
 * HOW: A constant.
 * Entry: nothing. Exit: 0.
 */
s32 CutsceneAnswerNo(void) {
    return 0;
}

/*
 * @routine 8000346C CutsceneNoteScript
 * WHAT IT DOES: Notes which part of which script is looked for.
 * HOW: Stores the three.
 * Entry: the course, the scene, the part. Exit: nothing.
 */
void CutsceneNoteScript(s16 course, s16 scene, s16 part) {
    script_course = course;
    script_scene = scene;
    script_part = part;
}

/*
 * @routine 80003488 CutsceneStart
 * WHAT IT DOES: Starts the scene of the story: loads its code.
 * HOW: Overlay D, with the player for scripts and the scripts themselves.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneStart(void) {
    RomLoadOverlay(cutscene_overlay_rom, cutscene_overlay_rom_end, CutsceneCommandFind, cutscene_code, cutscene_code_end, cutscene_data, cutscene_data_end, cutscene_copy_full, cutscene_bss_end);
    SceneSetStep(CutsceneSetUp);
}

/*
 * @routine 80003508 CutsceneSetUp
 * WHAT IT DOES: Sets a scene of the story up.
 * HOW: Makes its tasks and three views of the whole screen: one with depth for the stage and two flat ones that lighten from black.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneSetUp(void) {
    Xform eye;
    Cutscene *w;

    w = SceneGetMemory(sizeof(Cutscene));
    w->step = STEP_FIND;
    w->part = 0;
    w->skipped = 0;
    SceneMakeTasks(64, 48, 4, 4, 4, 0, 0, 0);
    ViewAdd(&w->view, NULL, 0, 10, 1);
    ViewSetScale(&w->view, 1.0f, 1.0f);
    ViewSetGroup(&w->view, 1);
    ViewSetPlace(&w->view, 0, 0, -160, -120, 159, 119);
    ViewSetLens(&w->view, 40.0f, 1.3333334f, 10.0f, 10000.0f);
    XformOrbit(&eye, 0, 0, 0x1000000, 0, 0, 0);
    ViewGroupSetCamera(w->view.id, &eye);
    ViewFade(NULL, 0, 0);
    ViewAdd(&w->over, NULL, 1, 11, 0);
    ViewSetScale(&w->over, 1.0f, 1.0f);
    ViewSetGroup(&w->over, 1);
    ViewSetPlace(&w->over, 0, 0, -160, -120, 159, 119);
    ViewSetFadeColour(&w->over, 0, 0, 0);
    ViewFade(&w->over, 255, 0);
    ViewFade(&w->over, 0, 8);
    ViewAdd(&w->behind, NULL, 3, 8, 0);
    ViewSetScale(&w->behind, 1.0f, 1.0f);
    ViewSetGroup(&w->behind, 1);
    ViewSetPlace(&w->behind, 0, 0, -160, -120, 159, 119);
    ViewSetFadeColour(&w->behind, 0, 0, 0);
    ViewFade(&w->behind, 255, 0);
    ViewFade(&w->behind, 0, 8);
    SceneSetStep(CutsceneNextPart);
}

/*
 * @routine 8000378C CutsceneNextPart
 * WHAT IT DOES: Goes on to the next part of a scene of the story, or ends it.
 * HOW: Ends when all parts were played or it was skipped. The second scene of course 11 asks the player something first.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneNextPart(void) {
    Cutscene *w;

    w = SceneMemory();
    if (w->part >= CutsceneScriptCount(cutscene_course, cutscene_scene) || w->skipped) {
        if (cutscene_course == 11 && cutscene_scene == 1) {
            ViewFade(&w->over, 0, 0);
            FadingRowStart(&w->answer);
            SceneSetStep(CutsceneWaitAnswer);
        } else {
            SongFadeOut(2);
            ViewRemove(&w->behind);
            ViewRemove(&w->over);
            ViewRemove(&w->view);
            SceneEnd(CutsceneOver);
        }
    } else {
        CutsceneNoteScript(cutscene_course, cutscene_scene, w->part);
        w->part++;
        CutsceneScriptInit(&w->stage);
        SceneSetStep(CutscenePlayPart);
    }
}

/*
 * @routine 80003898 CutscenePlayPart
 * WHAT IT DOES: Plays one part of a scene of the story.
 * HOW: Finds the script, sets the stage up, waits four frames and plays. START skips: sound and views go dark in 16 frames and no other part is played. At the end all tasks and the stage go.
 * Entry: nothing. Exit: nothing.
 */
void CutscenePlayPart(void) {
    Cutscene *w;

    w = SceneMemory();
    switch (w->step) {
    case STEP_FIND:
        w->delay = 4;
        w->script = CutsceneScriptLoad(script_course, script_scene, script_part);
        if (w->script != NULL) {
            w->step = STEP_CHECK;
        } else {
            w->step = STEP_DONE;
        }
        break;
    case STEP_CHECK:
        if (CutsceneScriptTake(w->script) == 0) {
            w->step = STEP_CLEAR;
        } else {
            w->step = STEP_SET_UP;
        }
        break;
    case STEP_SET_UP:
        CutscenePlayerInit(&w->stage, &w->view, &w->over, &w->behind);
        CutsceneFiguresDisplayOff(&w->stage);
        w->step = STEP_WAIT;
        break;
    case STEP_WAIT:
        if (w->delay == 0) {
            w->step = STEP_START;
        } else {
            w->delay--;
        }
        break;
    case STEP_START:
        if (cutscene_scene == 0 && w->part == 1) {
            CutsceneTitleShow(1, cutscene_course, CutsceneScriptTitle());
        }
        PlaceDrawTaskMake(&w->stage, &w->stage.place);
        PlaceLight(&w->stage.place, w->lights, w->ambient);
        PictureRateSet(0);
        CutscenePlayerStart(&w->stage, &w->view, w->lights, w->ambient, 0, 0);
        w->step = STEP_PLAY;
        /* and plays the first frame at once */
    case STEP_PLAY:
        if (CutscenePlayerUpdate(&w->stage) == 0) {
            w->step = STEP_CLEAR;
        }
        if (pads_pressed[0] & PAD_START) {
            w->step = STEP_SKIP;
        }
        break;
    case STEP_SKIP:
        if (CutscenePlayerUpdate(&w->stage) == 0) {
            w->step = STEP_CLEAR;
        }
        w->fade = 16;
        SongFadeOut(16);
        MusicStopSounds(16);
        ViewSetFadeColour(&w->view, 0, 0, 0);
        ViewFade(&w->view, 255, 16);
        ViewSetFadeColour(&w->over, 0, 0, 0);
        ViewFade(&w->over, 255, 16);
        ViewSetFadeColour(&w->behind, 0, 0, 0);
        ViewFade(&w->behind, 255, 16);
        w->skipped = 1;
        w->step = STEP_FADE;
        break;
    case STEP_FADE:
        if (CutscenePlayerUpdate(&w->stage) == 0) {
            w->step = STEP_CLEAR;
        }
        if (w->fade == 0) {
            w->step = STEP_CLEAR;
        }
        w->fade--;
        break;
    case STEP_CLEAR:
        TaskEndKind(0);
        TaskEndKind(2);
        TaskEndKind(3);
        TaskEndKind(1);
        w->step = STEP_CLEAR_WAIT;
        break;
    case STEP_CLEAR_WAIT:
        w->step = STEP_FREE;
        break;
    case STEP_FREE:
        CutscenePlayerFree(&w->stage);
        w->step = STEP_DONE;
        break;
    case STEP_DONE:
    default:
        PictureRateSet(0);
        ViewSetPlace(&w->view, 0, 0, -160, -120, 159, 119);
        ViewSetPlace(&w->over, 0, 0, -160, -120, 159, 119);
        ViewSetPlace(&w->behind, 0, 0, -160, -120, 159, 119);
        w->step = STEP_FIND;
        MusicStopSounds(2);
        CutsceneScriptFree();
        SceneSetStep(CutsceneNextPart);
        break;
    }
}

/*
 * @routine 80003C34 CutsceneWaitAnswer
 * WHAT IT DOES: Waits for the player's answer after a scene and ends it.
 * HOW: The question's own task writes the answer.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneWaitAnswer(void) {
    Cutscene *w;

    w = SceneMemory();
    if (w->answer != 0) {
        ViewRemove(&w->behind);
        ViewRemove(&w->over);
        ViewRemove(&w->view);
        SceneEnd(CutsceneOver);
    }
}

/*
 * @routine 80003C88 CutsceneOver
 * WHAT IT DOES: Tells the scene that asked for the story that it is over.
 * HOW: Gives it the result 1.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneOver(void) {
    SceneSetResult(1);
}

/*
 * @routine 80003CA4 CutsceneTestStart
 * WHAT IT DOES: Starts a loop that shows scenes of the story one after another, made for testing. Nothing is known to reach it.
 * HOW: Goes on to CutsceneTestShow.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneTestStart(void) {
    SceneSetStep(CutsceneTestShow);
}

/*
 * @routine 80003CC4 CutsceneTestShow
 * WHAT IT DOES: Shows the scene the test loop has come to.
 * HOW: Course 5 has no first one, so its second is taken.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneTestShow(void) {
    if (cutscene_test_course == 5 && cutscene_test_scene == 0) {
        cutscene_test_scene = 1;
    }
    CutsceneChoose(cutscene_test_course, cutscene_test_scene);
    SceneStartChild(CutsceneStart, 100);
    SceneSetStep(CutsceneTestWait);
}

/*
 * @routine 80003D30 CutsceneTestWait
 * WHAT IT DOES: Waits for a scene to end, then goes on with the test loop, or leaves it when B is held.
 * HOW: Counts to the next scene and course, and then sets both back to course 0, scene 2, so the loop only ever shows that one: a leftover of the makers' tests.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneTestWait(void) {
    if (SceneTakeResult() != 0) {
        if (pads_held[0] & PAD_B) {
            SceneEnd(CutsceneTestLeave);
        } else {
            if (cutscene_test_scene == 2) {
                cutscene_test_course = (cutscene_test_course + 1) % COURSES;
            }
            cutscene_test_scene++;
            if (cutscene_test_scene >= PARTS) {
                cutscene_test_scene = 0;
            }
            cutscene_test_course = 0;
            cutscene_test_scene = 2;
            SceneSetStep(CutsceneTestShow);
        }
    }
}

/*
 * @routine 80003E10 CutsceneTestLeave
 * WHAT IT DOES: Goes back to the game after the test loop.
 * HOW: Makes the scene of FrontFlowStart.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneTestLeave(void) {
    SceneStart(FrontFlowStart, 200);
}
