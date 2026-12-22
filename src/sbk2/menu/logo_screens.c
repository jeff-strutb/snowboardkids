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

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* a picture made of tiles, as TileMapDraw draws it */
typedef struct TileMap {
    /* 0x00 */ s16 pad00[8];
    /* 0x10 */ s16 x;
    /* 0x12 */ s16 y;
    /* 0x14 */ s16 pad14[12];
} TileMap; /* 0x2C */

/* a sprite, as SheetSpriteDrawScaledFaded draws it */
typedef struct Letter {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 picture;
    /* 0x0A */ s16 scale_x;
    /* 0x0C */ s16 scale_y;
    /* 0x0E */ s16 angle;
    /* 0x10 */ s16 alpha;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
    /* 0x14 */ u8 light;
} Letter; /* 0x18 */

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
    /* 0x008 */ View view __attribute__((aligned(8)));
    /* 0x1E0 */ void *first_file;
    /* 0x1E4 */ void *second_file;
    /* 0x1E8 */ void *letters_file;
    /* 0x1EC */ TileMap first;
    /* 0x218 */ TileMap second;
    /* 0x244 */ Letter letters[LETTERS];
    /* 0x2D4 */ s32 lights[LETTERS]; /* 16.16 */
} Logos; /* 0x2F0 */

extern LetterPlace logo_letter_places[LETTERS];
extern u8 first_logo_file_end[], second_logo_file_end[];     /* the ends of the first two files */
extern u8 first_logo_file[], second_logo_file[], logo_letters_file[], logo_letters_file_end[]; /* the three files in the ROM */

void SheetSpriteDrawScaledFaded();
void TileMapDraw();
void TileMapInit(TileMap *map, void *file);
void SceneEnd(void (*on_end)(void));
void SceneSetResult(s16 result);
void SceneSetStep();
void XformOrbit(Xform *to, s32 x, s32 y, s32 z, s32 distance, s32 pitch, s32 yaw);
void ViewSetPlace(View *view, s32 x, s32 y, s32 left, s32 top, s32 right, s32 bottom);
void ViewSetScale(View *view, f32 x, f32 y);
void ViewAdd(View *view, void *parent, u16 number, u8 priority, u8 kind);
void ViewGroupSetCamera(u16 id, Xform *camera);
void ViewFade(View *view, s32 fade, s32 step);
void ViewSetFadeColour(View *view, s32 red, s32 green, s32 blue);
void ViewSetGroup(View *view, u16 id);
void ViewRemove(View *view);
void DrawAdd(u16 view, s32 priority, void (*draw)(), void *work);

void LogoSceneOpen(void);
void LogoSceneUpdate(void);
void LogoSceneLeave(void);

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
 * HOW: The letters' places come from a table; they are black.
 * Entry: the scene's memory. Exit: nothing.
 */
void LogoReady(Logos *logos) {
    s32 i;

    TileMapInit(&logos->first, logos->first_file);
    TileMapInit(&logos->second, logos->second_file);
    logos->first.x = 0;
    logos->first.y = 0;
    logos->second.x = 0;
    logos->second.y = 0;
    for (i = 0; i < LETTERS; i++) {
        logos->letters[i].x = logo_letter_places[i].x;
        logos->letters[i].y = logo_letter_places[i].y;
        logos->letters[i].sheet = logos->letters_file;
        logos->letters[i].picture = logo_letter_places[i].picture;
        logos->letters[i].scale_x = 0x400;
        logos->letters[i].scale_y = 0x400;
        logos->letters[i].angle = 0;
        logos->letters[i].alpha = 0xFF;
        logos->letters[i].flip = 0;
        logos->letters[i].palette = 0;
        logos->letters[i].light = 0;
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
 * HOW: Fades out in the last frames.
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
 * HOW: One every six frames, from 75 to 51; at 40 the letters are done.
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
 * HOW: Fades out in the last frames.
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
    logos->first_file = LoadPacked(first_logo_file, first_logo_file_end, 0x6350);
    logos->second_file = LoadPacked(second_logo_file, second_logo_file_end, 0x4320);
    logos->letters_file = LoadPacked(logo_letters_file, logo_letters_file_end, 0x1A68);
    ViewAdd(&logos->view, NULL, 0, 10, 0);
    ViewSetScale(&logos->view, 1.0f, 1.0f);
    ViewSetPlace(&logos->view, 0, 0, -160, -120, 159, 119);
    ViewSetGroup(&logos->view, 1);
    XformOrbit(&camera, 0, 0, 0x1000000, 0, 0, 0);
    ViewGroupSetCamera(logos->view.id, &camera);
    ViewSetFadeColour(&logos->view, 0, 0, 0);
    ViewFade(&logos->view, BLACK, 0);
    SceneSetStep(LogoSceneUpdate);
}

/*
 * @routine 8000D974 LogoSceneUpdate
 * WHAT IT DOES: Runs the logos' scene and draws it.
 * HOW: Each step has a routine of its own. The letters that have come up grow brighter until they are at full light.
 * Entry: nothing. Exit: nothing.
 */
void LogoSceneUpdate(void) {
    Logos *logos;
    s32 i;

    logos = SceneMemory();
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
    switch (logos->step) {
    case LOGO_FIRST_SHOWN:
        DrawAdd(0, 4, TileMapDraw, &logos->first);
        break;
    case LOGO_SECOND_IN:
    case LOGO_LETTERS:
    case LOGO_SECOND_OUT:
        DrawAdd(0, 4, TileMapDraw, &logos->second);
        for (i = 0; i < logos->letters_on; i++) {
            logos->lights[i] += LETTER_LIGHT_STEP;
            if (logos->lights[i] >= LETTER_LIGHT_FULL + 0x10000) {
                logos->lights[i] = LETTER_LIGHT_FULL;
            }
            logos->letters[i].light = logos->lights[i] >> 16;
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
