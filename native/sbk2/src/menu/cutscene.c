/* The scenes that tell the story between races: a script of one or more parts
 * for each course, played with actors on a stage. */
#include "sbk2.h"
#include "cutscene.h"

enum { TEST_COURSES = 14, TEST_SCENES = 3 };
enum { PAD_START = 0x1000, PAD_B = 0x4000 };
enum {
    STEP_FIND = 0, STEP_CHECK = 1, STEP_SET_UP = 2, STEP_START = 3, STEP_WAIT = 4, STEP_PLAY = 5,
    STEP_SKIP = 6, STEP_FADE = 7, STEP_CLEAR = 8, STEP_CLEAR_WAIT = 9, STEP_FREE = 10, STEP_DONE = 11
};

typedef struct Cutscene {
    s16 part;                   /* the part being played, 0 before the first */
    u8 step;
    u8 skipped;
    s8 asked_to_skip;           /* START was pressed in this step */
    View view;
    View over;
    View behind;
    LightSource lights[3];
    u8 ambient[4];
    CutscenePlayer stage;
    CutsceneScript *script;
    s16 fade;                   /* steps the picture still darkens */
    s16 delay;
    FadingRow answer;
} Cutscene;

extern s16 script_course;    /* the script looked for: course, scene, part */
extern s16 script_scene;
extern s16 script_part;
extern s32 cutscene_test_course;    /* the test loop's course and scene */
extern s32 cutscene_test_scene;
extern s16 cutscene_course;    /* the course whose scene is shown */
extern s16 cutscene_scene;    /* which of its scenes */
extern s32 pads_held[4];
extern s32 pads_pressed[4];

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
 * WHAT IT DOES: Starts the scene of the story.
 * HOW: The overlay with the player for scripts and the scripts themselves: its variables begin anew.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneStart(void) {
    OverlayEnter(OVERLAY_CUTSCENE);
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
    ViewGroupSetCamera(w->view.group, &eye);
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
    MachineTouchScreen(TOUCH_SCENE, 0);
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
 * WHAT IT DOES: Goes on with the script by a tick.
 * HOW: The last tick of the script's last step brings the clearing.
 * Entry: the scene. Exit: nothing.
 */
static void StageUpdate(Cutscene *w) {
    if (CutscenePlayerUpdate(&w->stage) == 0 && TickLast()) {
        w->step = STEP_CLEAR;
    }
}

/*
 * WHAT IT DOES: Lets a view go dark.
 * Entry: the view, the steps. Exit: nothing.
 */
static void ViewDarken(View *view, u8 steps) {
    ViewSetFadeColour(view, 0, 0, 0);
    ViewFade(view, 255, steps);
}

/*
 * @routine 80003898 CutscenePlayPart
 * WHAT IT DOES: Plays one part of a scene of the story.
 * HOW: Finds the script, sets the stage up, waits four steps and plays, in every tick. START skips: sound and views go dark in 16 steps and no other part is played. At the end all tasks and the stage go. Its state changes between whole steps only.
 * Entry: nothing. Exit: nothing.
 */
void CutscenePlayPart(void) {
    Cutscene *w;

    w = SceneMemory();
    MachineTouchScreen(w->skipped ? TOUCH_MENU : TOUCH_SCENE, w->skipped ? TOUCH_NO_BACK : 0);
    if (!TickWhole() && w->step != STEP_PLAY && w->step != STEP_SKIP && w->step != STEP_FADE) {
        return;
    }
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
        PlaceDrawTaskMake(&w->stage, &w->stage.set);
        PlaceLight(&w->stage.set, w->lights, w->ambient);
        CutscenePlayerStart(&w->stage, &w->view, w->lights, w->ambient, 0, 0);
        w->step = STEP_PLAY;
        /* and plays the first frame at once */
    case STEP_PLAY:
        if (TickWhole()) {
            w->asked_to_skip = (pads_pressed[0] & PAD_START) != 0;
        }
        StageUpdate(w);
        if (TickLast() && w->asked_to_skip) {
            w->step = STEP_SKIP;
        }
        break;
    case STEP_SKIP:
        StageUpdate(w);
        if (TickWhole()) {
            w->fade = 16;
            SongFadeOut(16);
            MusicStopSounds(16);
            ViewDarken(&w->view, 16);
            ViewDarken(&w->over, 16);
            ViewDarken(&w->behind, 16);
            w->skipped = 1;
        }
        if (TickLast()) {
            w->step = STEP_FADE;
        }
        break;
    case STEP_FADE:
        StageUpdate(w);
        if (TickLast()) {
            if (w->fade == 0) {
                w->step = STEP_CLEAR;
            }
            w->fade--;
        }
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
    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    if (w->answer.ended != 0) {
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
                cutscene_test_course = (cutscene_test_course + 1) % TEST_COURSES;
            }
            cutscene_test_scene++;
            if (cutscene_test_scene >= TEST_SCENES) {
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
