/* The two logos shown one after the other when the game starts. The second one
 * has six letters that come up one by one. */
#include "sbk2.h"

enum { LOGO_READY = 0, LOGO_FIRST = 1, LOGO_FIRST_SHOWN = 2, LOGO_SECOND = 3, LOGO_SECOND_IN = 4, LOGO_LETTERS = 5, LOGO_SECOND_OUT = 6, LOGO_END = 7 };

#define SHOW_FRAMES 100
#define FADE_OUT_AT 15
#define FADE_STEP 15
#define BLACK 0xFF
#define LETTERS 6
#define LETTER_LIGHT_STEP 0x330000
#define LETTER_LIGHT_FULL 0xFF0000

typedef struct LetterPlace {
    s16 x;
    s16 y;
    s16 picture;
    s16 pad;
} LetterPlace;

typedef struct Logos {
    /* 0x000 */ s8 step;
    /* 0x001 */ s8 letters_on;  /* how many have come up */
    /* 0x002 */ s16 time;
    /* 0x008 */ View view;
    /* 0x1E0 */ const TileMapFile *first_file;
    /* 0x1E4 */ const TileMapFile *second_file;
    /* 0x1E8 */ const SpriteSheet *letters_file;
    /* 0x1EC */ TileMap first;
    /* 0x218 */ TileMap second;
    /* 0x244 */ ScaledSprite letters[LETTERS];
    /* 0x2D4 */ s32 lights[LETTERS]; /* 16.16 */
} Logos; /* 0x2F0 */

extern LetterPlace logo_letter_places[LETTERS];

/*
 * @routine 8000D490 LogoFadeOut
 * WHAT IT DOES: Fades the logo out to black.
 * HOW: Sets where the view's fade goes and its step.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoFadeOut(Logos *logos) {
    ViewSetFadeColour(&logos->view, 0, 0, 0);
    ViewFade(&logos->view, BLACK, FADE_STEP);
}

/*
 * @routine 8000D4D4 LogoFadeIn
 * WHAT IT DOES: Fades the logo in from black.
 * HOW: Sets where the view's fade goes and its step.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoFadeIn(Logos *logos) {
    ViewSetFadeColour(&logos->view, 0, 0, 0);
    ViewFade(&logos->view, 0, FADE_STEP);
}

/*
 * @routine 8000D518 LogoReady
 * WHAT IT DOES: Makes the logos and the letters ready.
 * HOW: The letters' places come from a table; none can be seen yet.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoReady(Logos *logos) {
    s32 i;

    TileMapInit(&logos->first, logos->first_file);
    TileMapInit(&logos->second, logos->second_file);
    logos->first.window_x = 0;
    logos->first.window_y = 0;
    logos->second.window_x = 0;
    logos->second.window_y = 0;
    for (i = 0; i < LETTERS; i++) {
        logos->letters[i].x = logo_letter_places[i].x;
        logos->letters[i].y = logo_letter_places[i].y;
        logos->letters[i].sheet = logos->letters_file;
        logos->letters[i].frame = logo_letter_places[i].picture;
        logos->letters[i].scale_x = 0x400;
        logos->letters[i].scale_y = 0x400;
        logos->letters[i].turn = 0;
        logos->letters[i].bright = 0xFF;
        logos->letters[i].flip = 0;
        logos->letters[i].palette = 0;
        logos->letters[i].alpha = 0;
        logos->lights[i] = 0;
    }
    logos->step = LOGO_FIRST;
}

/*
 * @routine 8000D5F0 LogoFirstBegin
 * WHAT IT DOES: Begins the first logo.
 * HOW: Fades in and sets the time.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoFirstBegin(Logos *logos) {
    LogoFadeIn(logos);
    logos->time = SHOW_FRAMES;
    logos->step = LOGO_FIRST_SHOWN;
}

/*
 * @routine 8000D624 LogoFirstShow
 * WHAT IT DOES: Shows the first logo for its time.
 * HOW: Fades out in the last steps.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoFirstShow(Logos *logos) {
    logos->time--;
    if (logos->time == FADE_OUT_AT) {
        LogoFadeOut(logos);
    } else if (logos->time == 0) {
        LogoFadeIn(logos);
        logos->step = LOGO_SECOND;
    }
}

/*
 * @routine 8000D68C LogoSecondBegin
 * WHAT IT DOES: Begins the second logo.
 * HOW: Fades in and sets the time.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoSecondBegin(Logos *logos) {
    LogoFadeIn(logos);
    logos->time = SHOW_FRAMES;
    logos->step = LOGO_SECOND_IN;
}

/*
 * @routine 8000D6C0 LogoSecondShow
 * WHAT IT DOES: Shows the second logo without its letters, then starts the first one.
 * HOW: Counts the time down to 80.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoSecondShow(Logos *logos) {
    logos->time--;
    if (logos->time == 80) {
        logos->step = LOGO_LETTERS;
        logos->letters_on++;
    }
}

/*
 * @routine 8000D6F8 LogoLettersCome
 * WHAT IT DOES: Starts the other letters.
 * HOW: One every six steps, from 75 to 51; at 40 the letters are done.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoLettersCome(Logos *logos) {
    logos->time--;
    switch (logos->time) {
    case 75:
    case 69:
    case 63:
    case 57:
    case 51:
        logos->letters_on++;
        break;
    case 40:
        logos->step = LOGO_SECOND_OUT;
        break;
    }
}

/*
 * @routine 8000D750 LogoSecondEnd
 * WHAT IT DOES: Shows the second logo to its end.
 * HOW: Fades out in the last steps.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoSecondEnd(Logos *logos) {
    logos->time--;
    if (logos->time == FADE_OUT_AT) {
        LogoFadeOut(logos);
    } else if (logos->time == 0) {
        logos->step = LOGO_END;
    }
}

/*
 * @routine 8000D7A0 LogoSceneClose
 * WHAT IT DOES: Ends the logos' scene.
 * HOW: Gives the files back and closes the view.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoSceneClose(Logos *logos) {
    logos->first_file = BlockFree(logos->first_file);
    logos->second_file = BlockFree(logos->second_file);
    logos->letters_file = BlockFree(logos->letters_file);
    ViewRemove(&logos->view);
    SceneEnd(LogoSceneLeave);
}

/*
 * @routine 8000D7F8 LogoSceneStart
 * WHAT IT DOES: The logos' scene, its first frame.
 * HOW: Goes on to LogoSceneOpen in the next one.
 * Entry: nothing. Exit: nothing.
 */
void LogoSceneStart(void) {
    SceneSetStep(LogoSceneOpen);
}

/*
 * @routine 8000D818 LogoSceneOpen
 * WHAT IT DOES: Opens the logos' scene.
 * HOW: Loads the three files and opens one view over the whole screen, black at once.
 * Entry: nothing. Exit: nothing.
 */
void LogoSceneOpen(void) {
    Logos *logos;
    Xform camera;

    logos = SceneGetMemory(sizeof(Logos));
    logos->step = LOGO_READY;
    logos->time = 0;
    logos->letters_on = 0;
    logos->first_file = LoadPacked(FILE_FIRST_LOGO);
    logos->second_file = LoadPacked(FILE_SECOND_LOGO);
    logos->letters_file = LoadPacked(FILE_LOGO_LETTERS);
    ViewAdd(&logos->view, NULL, 0, 10, 0);
    ViewSetScale(&logos->view, 1.0f, 1.0f);
    ViewSetPlace(&logos->view, 0, 0, -160, -120, 159, 119);
    ViewSetGroup(&logos->view, 1);
    XformOrbit(&camera, 0, 0, 0x1000000, 0, 0, 0);
    ViewGroupSetCamera(logos->view.group, &camera);
    ViewSetFadeColour(&logos->view, 0, 0, 0);
    ViewFade(&logos->view, BLACK, 0);
    SceneSetStep(LogoSceneUpdate);
}

/*
 * @routine 8000D974 LogoSceneUpdate
 * WHAT IT DOES: Runs the logos' scene and draws it.
 * HOW: Each step has a routine of its own, which counts the time in the game's whole steps. The letters that have come up
 *      grow clearer in every tick until they are all there. The logos keep their shape in the middle; their ground is the
 *      black that the whole window has, for all but the letters of the pictures is see-through.
 * Entry: nothing. Exit: nothing.
 */
void LogoSceneUpdate(void) {
    Logos *logos;
    s32 i;

    logos = SceneMemory();
    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    if (TickWhole()) {
        switch (logos->step) {
        case LOGO_READY:
            LogoReady(logos);
            break;
        case LOGO_FIRST:
            LogoFirstBegin(logos);
            break;
        case LOGO_FIRST_SHOWN:
            LogoFirstShow(logos);
            break;
        case LOGO_SECOND:
            LogoSecondBegin(logos);
            break;
        case LOGO_SECOND_IN:
            LogoSecondShow(logos);
            break;
        case LOGO_LETTERS:
            LogoLettersCome(logos);
            break;
        case LOGO_SECOND_OUT:
            LogoSecondEnd(logos);
            break;
        case LOGO_END:
        default:
            LogoSceneClose(logos);
            return;
        }
    }
    switch (logos->step) {
    case LOGO_FIRST_SHOWN:
        DrawAdd(0, 4, TileMapDraw, &logos->first);
        break;
    case LOGO_SECOND_IN:
    case LOGO_LETTERS:
    case LOGO_SECOND_OUT:
        DrawAdd(0, 4, TileMapDraw, &logos->second);
        for (i = 0; i < logos->letters_on; i++) {
            logos->lights[i] += TickPart(LETTER_LIGHT_STEP);
            if (logos->lights[i] >= LETTER_LIGHT_FULL + 0x10000) {
                logos->lights[i] = LETTER_LIGHT_FULL;
            }
            logos->letters[i].alpha = logos->lights[i] >> 16;
            DrawAdd(0, 3, SheetSpriteDrawScaledFaded, &logos->letters[i]);
        }
        break;
    }
}

/*
 * @routine 8000DB4C LogoSceneLeave
 * WHAT IT DOES: Tells the scene that started the logos that they are over.
 * HOW: Leaves it the result 1.
 * Entry: nothing. Exit: nothing.
 */
void LogoSceneLeave(void) {
    SceneSetResult(1);
}
