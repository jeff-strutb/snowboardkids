/* The first scene: gets ready what every later scene uses, then makes way for the next. */
#include "sbk2.h"

enum { NEXT_PRIORITY = 200 };

typedef struct FirstScene {
    const SpriteSheet *letters;
} FirstScene;

/*
 * @routine 80067FB0 FirstSceneStart
 * WHAT IT DOES: The first scene's start: loads the race's counters and the small letters.
 * HOW: Enters their overlay, which stays for good, and asks for the letters' file.
 * Entry: nothing. Exit: nothing.
 */
void FirstSceneStart(void) {
    FirstScene *scene;

    scene = SceneGetMemory(sizeof(FirstScene));
    OverlayEnter(OVERLAY_COUNTERS);
    scene->letters = LoadPacked(FILE_FIRST_LETTERS);
    SceneSetStep(FirstSceneReady);
}

/*
 * @routine 80068060 FirstSceneReady
 * WHAT IT DOES: The first scene once the letters are there: hands them on and ends.
 * HOW: The scene does not run while it waits for a load. The letters are never given back.
 * Entry: nothing. Exit: nothing.
 */
void FirstSceneReady(void) {
    FirstScene *scene;

    scene = SceneMemory();
    SmallLettersSet(scene->letters);
    SceneEnd(FirstSceneNext);
}

/*
 * @routine 80068090 FirstSceneEndOnResult
 * WHAT IT DOES: Ends the scene once a child scene has left a result. Nothing is known to reach it.
 * HOW: Takes the result and looks whether it is 0.
 * Entry: nothing. Exit: nothing.
 */
void FirstSceneEndOnResult(void) {
    if (SceneTakeResult() != 0) {
        SceneEnd(FirstSceneNext);
    }
}

/*
 * @routine 800680C4 FirstSceneNext
 * WHAT IT DOES: Starts the scene that follows the first one.
 * HOW: Makes it when the first one is gone.
 * Entry: nothing. Exit: nothing.
 */
void FirstSceneNext(void) {
    SceneStart(FrontFlowStart, NEXT_PRIORITY);
}
