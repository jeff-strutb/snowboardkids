/* The first scene: gets ready what every later scene uses, then makes way for the next. */
#include "sbk2.h"

enum { NEXT_PRIORITY = 200, LETTERS_SIZE = 0x918 };

typedef struct FirstScene {
    /* 0x0 */ void *letters;
} FirstScene;

/* Places in the ROM, and the parts of the overlay with the race's counters. The original has a name for the end of
 * one part and another for the start of the next, though both are one place; so here one goes by the overlay's number and
 * one by the address it runs at. */
extern u8 random_overlay_rom[];
extern u8 random_overlay_rom_end[];
extern u8 first_letters_file[];
extern u8 first_letters_file_end[];
extern u8 random_overlay_start[];
extern u8 random_code_end[];
extern u8 random_table[];
extern u8 random_data_end[];
extern u8 random_place[];
void RandomRestart();
extern u8 random_bss_end[];

void FrontFlowStart(void);
void RomLoadOverlay(void *rom, void *rom_end, void *to, void *code, void *code_end, void *data, void *data_end, void *bss, void *bss_end);
void SmallLettersSet(void *sheet);
void SceneStart(void (*update)(void), u8 priority);
void SceneEnd(void (*on_end)(void));
void SceneSetStep(void (*update)(void));
void FirstSceneReady(void);
void FirstSceneNext(void);

/*
 * @routine 80067FB0 FirstSceneStart
 * WHAT IT DOES: The first scene's start: loads the race's counters and the small letters.
 * HOW: Copies the overlay in, which stays for good, and asks for the letters' file.
 * Entry: nothing. Exit: nothing.
 */
void FirstSceneStart(void) {
    FirstScene *scene;

    scene = SceneGetMemory(sizeof(FirstScene));
    RomLoadOverlay(random_overlay_rom, random_overlay_rom_end, random_overlay_start, RandomRestart, random_code_end, random_table, random_data_end, random_place, random_bss_end);
    scene->letters = LoadPacked(first_letters_file, first_letters_file_end, LETTERS_SIZE);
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
