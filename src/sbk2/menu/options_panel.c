/* What the options screen shows: the title, a name for each row, the two words
 * of each switch, and the frames round the switches of the chosen row. */
#include "sbk2.h"

enum { ROWS = 4, SWITCH_ROWS = 3 };
enum { OPTIONS_CHOOSE = 0, OPTIONS_LEAVE = 1 };

/* A picture on the screen that can be turned over and tinted. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 picture;
    /* 0xA */ u16 shade;
    /* 0xC */ u8 flip;
    /* 0xD */ u8 color;
    /* 0xE */ u8 alpha;
    /* 0xF */ u8 padF;
} Sprite; /* 0x10 */

/* A line in the game's own letters. */
typedef struct {
    /* 0x00 */ s16 x, y;
    /* 0x04 */ u16 *text;
    /* 0x08 */ void *sheet;
    /* 0x0C */ u16 shade;
    /* 0x0E */ u16 alpha;
    /* 0x10 */ u8 palette;
    /* 0x11 */ u8 limit;
} Letters; /* 0x14 */

typedef struct {
    /* 0x000 */ u8 view[0x1D8];
    /* 0x1D8 */ void *sheet;
    /* 0x1DC */ void *letters;
    /* 0x1E0 */ u16 timer;
    /* 0x1E2 */ u16 state;
    /* 0x1E4 */ u8 blink[ROWS];
    /* 0x1E8 */ u8 glow[ROWS];
    /* 0x1EC */ u8 row;
} OptionsScene;

typedef struct {
    /* 0x00 */ u8 pad00[0x1F];
    /* 0x1F */ u8 no_coins;
    /* 0x20 */ u8 no_shops;
    /* 0x21 */ u8 choose_laps;
} GameSetup;

typedef struct {
    /* 0x00 */ Letters title;
    /* 0x14 */ Sprite ends[2];
} OptionsTitle;

typedef struct {
    /* 0x00 */ Sprite boxes[2 * SWITCH_ROWS];
    /* 0x60 */ Letters words[2 * SWITCH_ROWS];
    /* 0xD8 */ void *letters;
} OptionsSwitches;

typedef struct {
    /* 0x00 */ Sprite boxes[ROWS];
    /* 0x40 */ Letters names[ROWS];
    /* 0x90 */ void *letters;
} OptionsNames;

typedef struct {
    /* 0x00 */ Sprite frames[2];
} OptionsFrames;

/* packed pictures in the cartridge, each from its start to its end */
extern u8 options_sheet_file[];
extern u8 options_sheet_file_end[];
extern u8 shop_letters_sheet[];
extern u8 shop_letters_sheet_end[];

extern GameSetup *session;
extern u16 options_title[];
extern u16 options_word_first[];
extern u16 options_word_second[];
extern u16 options_word_third[];
extern u16 options_word_fourth[];
extern u16 *options_names[];

void SheetSpriteDrawLit();
void SheetSpriteDrawFlash();
void LettersDrawLine();
void LettersWritePlain(void *sheet, u16 *text, s16 x, s16 y, u8 shade, u8 palette, u8 layer, u8 priority);
void *LettersLoad(u8 which);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 priority, void (*draw)(), void *data);

void OptionsTitleDraw(OptionsTitle *title);
void OptionsTitleEnd(OptionsTitle *title);
void OptionsSwitchesDraw(OptionsSwitches *switches);
void OptionsSwitchesEnd(OptionsSwitches *switches);
void OptionsRowNamesDraw(OptionsNames *names);
void OptionsRowNamesEnd(OptionsNames *names);
void OptionsFrameDraw(OptionsFrames *frames);
void OptionsFrameEnd(OptionsFrames *frames);

/*
 * @routine 80037710 OptionsTitleInit
 * WHAT IT DOES: Starts the options' title with a picture at each side.
 * HOW: Both are the same picture, the left one turned over.
 * Entry: the title. Exit: nothing.
 */
void OptionsTitleInit(OptionsTitle *title) {
    void *letters;
    void *sheet;

    letters = LettersLoad(1);
    sheet = LoadPacked(options_sheet_file, options_sheet_file_end, 0xBB8);
    TaskSetEnd(OptionsTitleEnd);
    title->title.x = -80;
    title->title.y = -88;
    title->title.text = options_title;
    title->title.sheet = letters;
    title->title.shade = 0xFF;
    title->title.alpha = 0xFF;
    title->title.palette = 0;
    title->ends[0].x = -144;
    title->ends[0].y = -96;
    title->ends[0].sheet = sheet;
    title->ends[0].picture = 2;
    title->ends[0].shade = 0xFF;
    title->ends[0].flip = 1;
    title->ends[0].color = 0;
    title->ends[1].x = 88;
    title->ends[1].y = -96;
    title->ends[1].sheet = sheet;
    title->ends[1].picture = 2;
    title->ends[1].shade = 0xFF;
    title->ends[1].flip = 0;
    title->ends[1].color = 0;
    TaskSetStep(OptionsTitleDraw);
}

/*
 * @routine 800377FC OptionsTitleDraw
 * WHAT IT DOES: Draws the title.
 * HOW: Puts the line and the two pictures in the draw queue.
 * Entry: the title. Exit: nothing.
 */
void OptionsTitleDraw(OptionsTitle *title) {
    s32 i;

    DrawAdd(8, 0, LettersDrawLine, &title->title);
    for (i = 0; i < 2; i++) {
        DrawAdd(8, 0, SheetSpriteDrawLit, &title->ends[i]);
    }
}

/*
 * @routine 80037874 OptionsTitleEnd
 * WHAT IT DOES: Ends the title.
 * HOW: Gives the letters and the pictures back.
 * Entry: the title. Exit: nothing.
 */
void OptionsTitleEnd(OptionsTitle *title) {
    title->title.sheet = BlockFree(title->title.sheet);
    title->ends[0].sheet = BlockFree(title->ends[0].sheet);
}

/*
 * @routine 800378AC OptionsSwitchesInit
 * WHAT IT DOES: Starts the two words of each switch.
 * HOW: The one that holds gets the brighter colour. The third switch is kept the other way round than
 *      the first two and has words of its own.
 * Entry: the switches. Exit: nothing.
 */
void OptionsSwitchesInit(OptionsSwitches *switches) {
    void *sheet;
    s32 on;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(options_sheet_file, options_sheet_file_end, 0xBB8);
    switches->letters = LettersLoad(1);
    TaskSetEnd(OptionsSwitchesEnd);
    for (i = 0; i < 2 * SWITCH_ROWS; i++) {
        switches->boxes[i].x = (i & 1) * 56 + 24;
        switches->boxes[i].y = i / 2 * 32 - 32;
        switches->boxes[i].sheet = sheet;
        switches->boxes[i].picture = 1;
        switches->boxes[i].shade = 0;
        switches->boxes[i].flip = 0;
        if (i < 2) {
            on = session->no_coins;
        } else if (i < 4) {
            on = session->no_shops;
        } else {
            on = (session->choose_laps + 1) & 1;
        }
        switches->boxes[i].color = ((on + (i & 1)) & 1) | 2;
        switches->words[i].x = (i & 1) * 58 + 22;
        switches->words[i].y = switches->boxes[i].y + 2;
        switches->words[i].sheet = switches->letters;
        switches->words[i].shade = 0;
        switches->words[i].alpha = 0xFF;
        switches->words[i].palette = 5;
        if (i < 4) {
            if (i & 1) {
                switches->words[i].text = options_word_second;
            } else {
                switches->words[i].text = options_word_first;
            }
        } else {
            if (i & 1) {
                switches->words[i].text = options_word_fourth;
            } else {
                switches->words[i].text = options_word_third;
            }
        }
    }
    TaskSetStep(OptionsSwitchesDraw);
}

/*
 * @routine 80037A64 OptionsSwitchesDraw
 * WHAT IT DOES: Draws the words of the switches.
 * HOW: The word that holds in the chosen row takes the row's glow.
 * Entry: the switches. Exit: nothing.
 */
void OptionsSwitchesDraw(OptionsSwitches *switches) {
    OptionsScene *scene;
    s32 on;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < 2 * SWITCH_ROWS; i++) {
        if (i < 2) {
            on = session->no_coins;
        } else if (i < 4) {
            on = session->no_shops;
        } else {
            on = (session->choose_laps + 1) & 1;
        }
        switches->boxes[i].color = ((on + (i & 1)) & 1) | 2;
        if (scene->state == OPTIONS_CHOOSE) {
            if (on + scene->row * 2 == i) {
                switches->boxes[i].shade = scene->glow[scene->row];
                switches->words[i].shade = scene->glow[scene->row];
            } else {
                switches->boxes[i].shade = 0;
                switches->words[i].shade = 0;
            }
        } else {
            switches->boxes[i].shade = 0;
            switches->words[i].shade = 0;
        }
        DrawAdd(8, 0, SheetSpriteDrawFlash, &switches->boxes[i]);
        LettersWritePlain(switches->letters, switches->words[i].text, switches->words[i].x, switches->words[i].y,
                      switches->words[i].shade, switches->words[i].palette, 8, 1);
    }
}

/*
 * @routine 80037BC4 OptionsSwitchesEnd
 * WHAT IT DOES: Ends the switches.
 * HOW: Gives the letters and the pictures back.
 * Entry: the switches. Exit: nothing.
 */
void OptionsSwitchesEnd(OptionsSwitches *switches) {
    switches->letters = BlockFree(switches->letters);
    switches->boxes[0].sheet = BlockFree(switches->boxes[0].sheet);
}

/*
 * @routine 80037BFC OptionsRowNamesInit
 * WHAT IT DOES: Starts the names of the four rows.
 * HOW: Three stand below one another at the left; the last, the way out, is moved to the middle below.
 * Entry: the names. Exit: nothing.
 */
void OptionsRowNamesInit(OptionsNames *names) {
    void *sheet;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(options_sheet_file, options_sheet_file_end, 0xBB8);
    names->letters = LettersLoad(1);
    TaskSetEnd(OptionsRowNamesEnd);
    for (i = 0; i < ROWS; i++) {
        names->boxes[i].x = -128;
        names->boxes[i].y = i * 32 - 32;
        names->boxes[i].sheet = sheet;
        names->boxes[i].picture = 0;
        names->boxes[i].shade = 0;
        names->boxes[i].flip = 0;
        names->boxes[i].color = 1;
        names->names[i].x = -124;
        names->names[i].y = names->boxes[i].y;
        names->names[i].text = options_names[i];
        names->names[i].sheet = names->letters;
        names->names[i].shade = 0;
        names->names[i].alpha = 0xFF;
        names->names[i].palette = 5;
    }
    names->boxes[3].x = -68;
    names->boxes[3].y = 72;
    names->names[3].x = -64;
    names->names[3].y = names->boxes[3].y + 2;
    TaskSetStep(OptionsRowNamesDraw);
}

/*
 * @routine 80037D18 OptionsRowNamesDraw
 * WHAT IT DOES: Draws the names of the rows.
 * HOW: The chosen row glows; when the screen is left it flashes.
 * Entry: the names. Exit: nothing.
 */
void OptionsRowNamesDraw(OptionsNames *names) {
    OptionsScene *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < ROWS; i++) {
        if (scene->state == OPTIONS_CHOOSE) {
            if (scene->row == i) {
                names->boxes[i].shade = scene->glow[i];
                names->names[i].shade = scene->glow[i];
            } else {
                names->boxes[i].shade = 0;
                names->names[i].shade = 0;
            }
        } else {
            if (scene->state == OPTIONS_LEAVE && scene->row == i) {
                if (scene->timer & 1) {
                    names->boxes[i].color = 0xFF;
                } else {
                    names->boxes[i].color = 1;
                }
            } else {
                names->boxes[i].color = 1;
            }
            names->boxes[i].shade = 0;
            names->names[i].shade = 0;
        }
        DrawAdd(8, 0, SheetSpriteDrawFlash, &names->boxes[i]);
        LettersWritePlain(names->letters, names->names[i].text, names->names[i].x, names->names[i].y,
                      names->names[i].shade, names->names[i].palette, 8, 1);
    }
}

/*
 * @routine 80037E40 OptionsRowNamesEnd
 * WHAT IT DOES: Ends the names.
 * HOW: Gives the letters and the pictures back.
 * Entry: the names. Exit: nothing.
 */
void OptionsRowNamesEnd(OptionsNames *names) {
    names->names[0].sheet = BlockFree(names->names[0].sheet);
    names->boxes[0].sheet = BlockFree(names->boxes[0].sheet);
}

/*
 * @routine 80037E78 OptionsFrameInit
 * WHAT IT DOES: Starts the frame round the chosen row, made of two halves.
 * HOW: Loads its pictures and puts the halves side by side.
 * Entry: the frame. Exit: nothing.
 */
void OptionsFrameInit(OptionsFrames *frames) {
    void *sheet;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(shop_letters_sheet, shop_letters_sheet_end, 0x8A08);
    TaskSetEnd(OptionsFrameEnd);
    for (i = 0; i < 2; i++) {
        frames->frames[i].x = i * 120 + 8;
        frames->frames[i].y = -32;
        frames->frames[i].sheet = sheet;
        frames->frames[i].picture = i;
        frames->frames[i].shade = 0;
        frames->frames[i].color = 0;
        frames->frames[i].flip = 0;
    }
    TaskSetStep(OptionsFrameDraw);
}

/*
 * @routine 80037F14 OptionsFrameDraw
 * WHAT IT DOES: Draws the frame round the chosen row's switch.
 * HOW: With the row's glow; the last row has none.
 * Entry: the frame. Exit: nothing.
 */
void OptionsFrameDraw(OptionsFrames *frames) {
    OptionsScene *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < 2; i++) {
        if (scene->state == OPTIONS_CHOOSE && scene->row < SWITCH_ROWS) {
            frames->frames[i].y = scene->row * 32 - 32;
            frames->frames[i].shade = scene->glow[scene->row];
            DrawAdd(8, 0, SheetSpriteDrawFlash, &frames->frames[i]);
        }
    }
}

/*
 * @routine 80037FB0 OptionsFrameEnd
 * WHAT IT DOES: Ends the frame.
 * HOW: Gives its pictures back.
 * Entry: the frame. Exit: nothing.
 */
void OptionsFrameEnd(OptionsFrames *frames) {
    frames->frames[0].sheet = BlockFree(frames->frames[0].sheet);
}
