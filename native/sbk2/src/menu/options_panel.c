/* What the options screen shows: the title, a name for each row, the two words
 * of each switch, and the frames round the switches of the chosen row. */
#include "sbk2.h"
#include "menu.h"

enum { ROWS = OPTION_ROWS_SHOWN, SWITCH_ROWS = 3 };
enum { OPTIONS_CHOOSE = 0, OPTIONS_LEAVE = 1 };
enum { TAP_A = 0x8000, TAP_RIGHT = 0x100 };
enum { BOX_WIDTH = 136, SWITCH_WIDTH = 48, BOX_HEIGHT = 16, ROW_AROUND = 4 };   /* a row is tapped a little beyond its boxes too */

typedef struct OptionsTitle {
    /* 0x00 */ Letters title;
    /* 0x14 */ LitSprite ends[2];
} OptionsTitle;
TASK_FITS(OptionsTitle);

typedef struct OptionsSwitches {
    /* 0x00 */ LitSprite boxes[2 * SWITCH_ROWS];
    /* 0x60 */ Letters words[2 * SWITCH_ROWS];
    /* 0xD8 */ const SpriteSheet *letters;
} OptionsSwitches;
TASK_FITS(OptionsSwitches);

typedef struct OptionsNames {
    /* 0x00 */ LitSprite boxes[OPTION_ROWS];
    /* 0x40 */ Letters names[OPTION_ROWS];
    /* 0x90 */ const SpriteSheet *letters;
    LitSprite controls_box;     /* the row of the controls */
    Letters controls_name;
} OptionsNames;
TASK_FITS(OptionsNames);

typedef struct OptionsFrames {
    /* 0x00 */ LitSprite frames[2];
} OptionsFrames;
TASK_FITS(OptionsFrames);

extern const u16 options_title[];
extern const u16 options_word_first[];
extern const u16 options_word_second[];
extern const u16 options_word_third[];
extern const u16 options_word_fourth[];
extern const u16 *options_names[OPTION_ROWS];

/* a letter of the game's own, as a text has them */
#define BIG(c) (0x0A + (c) - 'A')
#define SMALL(c) (0x802E + (c) - 'a')

static const u16 controls_word[] = { BIG('C'), SMALL('o'), SMALL('n'), SMALL('t'), SMALL('r'), SMALL('o'), SMALL('l'), SMALL('s'), TEXT_END };

/* a row's place in the order in which up and down go: the controls come before the way out */
static s32 RowInOrder(s32 row) {
    if (row == OPTION_CONTROLS) {
        return SWITCH_ROWS;
    }
    return row == SWITCH_ROWS && MachineControlsShown() ? row + 1 : row;
}

/*
 * @routine 80037710 OptionsTitleInit
 * WHAT IT DOES: Starts the options' title with a picture at each side.
 * HOW: Both are the same picture, the left one turned over.
 * Entry: the title. Exit: nothing.
 */
void OptionsTitleInit(OptionsTitle *title) {
    const SpriteSheet *letters;
    const SpriteSheet *sheet;

    letters = LettersLoad(1);
    sheet = LoadPacked(FILE_OPTIONS_SHEET);
    TaskSetEnd(OptionsTitleEnd);
    title->title.x = -80;
    title->title.y = -88;
    title->title.text = options_title;
    title->title.sheet = letters;
    title->title.bright = 0xFF;
    title->title.alpha = 0xFF;
    title->title.palette = 0;
    title->ends[0].x = -144;
    title->ends[0].y = -96;
    title->ends[0].sheet = sheet;
    title->ends[0].frame = 2;
    title->ends[0].bright = 0xFF;
    title->ends[0].flip = 1;
    title->ends[0].palette = 0;
    title->ends[1].x = 88;
    title->ends[1].y = -96;
    title->ends[1].sheet = sheet;
    title->ends[1].frame = 2;
    title->ends[1].bright = 0xFF;
    title->ends[1].flip = 0;
    title->ends[1].palette = 0;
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
    const SpriteSheet *sheet;
    s32 on;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(FILE_OPTIONS_SHEET);
    switches->letters = LettersLoad(1);
    TaskSetEnd(OptionsSwitchesEnd);
    for (i = 0; i < 2 * SWITCH_ROWS; i++) {
        switches->boxes[i].x = (i & 1) * 56 + 24;
        switches->boxes[i].y = i / 2 * 32 - 32;
        switches->boxes[i].sheet = sheet;
        switches->boxes[i].frame = 1;
        switches->boxes[i].bright = 0;
        switches->boxes[i].flip = 0;
        if (i < 2) {
            on = session->no_coins;
        } else if (i < 4) {
            on = session->no_shops;
        } else {
            on = (session->choose_laps + 1) & 1;
        }
        switches->boxes[i].palette = ((on + (i & 1)) & 1) | 2;
        switches->words[i].x = (i & 1) * 58 + 22;
        switches->words[i].y = switches->boxes[i].y + 2;
        switches->words[i].sheet = switches->letters;
        switches->words[i].bright = 0;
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
 * HOW: The word that holds in the chosen row takes the row's glow. A tap on the other word turns the switch.
 * Entry: the switches. Exit: nothing.
 */
void OptionsSwitchesDraw(OptionsSwitches *switches) {
    OptionsScene *scene;
    s32 on;
    s32 i;

    scene = SceneMemory();
    MenuRoomBegin(MENU_OPTIONS);
    for (i = 0; i < 2 * SWITCH_ROWS; i++) {
        if (i < 2) {
            on = session->no_coins;
        } else if (i < 4) {
            on = session->no_shops;
        } else {
            on = (session->choose_laps + 1) & 1;
        }
        switches->boxes[i].palette = ((on + (i & 1)) & 1) | 2;
        if (scene->state == OPTIONS_CHOOSE) {
            if (on + scene->row * 2 == i) {
                switches->boxes[i].bright = scene->glow[scene->row];
                switches->words[i].bright = scene->glow[scene->row];
            } else {
                switches->boxes[i].bright = 0;
                switches->words[i].bright = 0;
            }
            if (TapRow(8, switches->boxes[i].x, switches->boxes[i].y - ROW_AROUND, SWITCH_WIDTH, BOX_HEIGHT + 2 * ROW_AROUND, i / 2,
                       RowInOrder(scene->row), on == (i & 1) ? 0 : TAP_RIGHT)) {
                scene->row = i / 2;
            }
        } else {
            switches->boxes[i].bright = 0;
            switches->words[i].bright = 0;
        }
        DrawAdd(8, 0, SheetSpriteDrawFlash, &switches->boxes[i]);
        LettersWritePlain(switches->letters, switches->words[i].text, switches->words[i].x, switches->words[i].y,
                      switches->words[i].bright, switches->words[i].palette, 8, 1);
    }
    MenuRoomEnd();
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
 * WHAT IT DOES: Starts the names of the rows.
 * HOW: Three stand below one another at the left; the last, the way out, is moved to the middle below, and
 *      farther down when the row of the controls stands over it.
 * Entry: the names. Exit: nothing.
 */
void OptionsRowNamesInit(OptionsNames *names) {
    const SpriteSheet *sheet;
    LitSprite *box;
    Letters *name;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(FILE_OPTIONS_SHEET);
    names->letters = LettersLoad(1);
    TaskSetEnd(OptionsRowNamesEnd);
    for (i = 0; i < ROWS; i++) {
        box = i == OPTION_CONTROLS ? &names->controls_box : &names->boxes[i];
        name = i == OPTION_CONTROLS ? &names->controls_name : &names->names[i];
        box->x = -128;
        box->y = i * 32 - 32;
        box->sheet = sheet;
        box->frame = 0;
        box->bright = 0;
        box->flip = 0;
        box->palette = 1;
        name->x = -124;
        name->y = box->y;
        name->text = i == OPTION_CONTROLS ? controls_word : options_names[i];
        name->sheet = names->letters;
        name->bright = 0;
        name->alpha = 0xFF;
        name->palette = 5;
    }
    names->boxes[3].x = -68;
    names->boxes[3].y = MachineControlsShown() ? 92 : 72;
    names->names[3].x = -64;
    names->names[3].y = names->boxes[3].y + 2;
    names->controls_box.x = -68;
    names->controls_box.y = 66;
    names->controls_name.x = -38;
    names->controls_name.y = names->controls_box.y + 2;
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
    LitSprite *box;
    Letters *name;
    s32 i;

    scene = SceneMemory();
    MenuRoomBegin(MENU_OPTIONS);
    for (i = 0; i < ROWS; i++) {
        if (i == OPTION_CONTROLS && !MachineControlsShown()) {
            break;
        }
        box = i == OPTION_CONTROLS ? &names->controls_box : &names->boxes[i];
        name = i == OPTION_CONTROLS ? &names->controls_name : &names->names[i];
        if (scene->state == OPTIONS_CHOOSE) {
            if (scene->row == i) {
                box->bright = *OptionsRowGlow(scene, i);
                name->bright = *OptionsRowGlow(scene, i);
            } else {
                box->bright = 0;
                name->bright = 0;
            }
            if (TapRow(8, box->x, box->y - ROW_AROUND, BOX_WIDTH, BOX_HEIGHT + 2 * ROW_AROUND, RowInOrder(i), RowInOrder(scene->row),
                       i < SWITCH_ROWS ? 0 : TAP_A)) {
                scene->row = i;
            }
        } else {
            if (scene->state == OPTIONS_LEAVE && scene->row == i) {
                if (scene->timer & 1) {
                    box->palette = 0xFF;
                } else {
                    box->palette = 1;
                }
            } else {
                box->palette = 1;
            }
            box->bright = 0;
            name->bright = 0;
        }
        DrawAdd(8, 0, SheetSpriteDrawFlash, box);
        LettersWritePlain(names->letters, name->text, name->x, name->y,
                      name->bright, name->palette, 8, 1);
    }
    MenuRoomEnd();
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
    const SpriteSheet *sheet;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(OptionsFrameEnd);
    for (i = 0; i < 2; i++) {
        frames->frames[i].x = i * 120 + 8;
        frames->frames[i].y = -32;
        frames->frames[i].sheet = sheet;
        frames->frames[i].frame = i;
        frames->frames[i].bright = 0;
        frames->frames[i].palette = 0;
        frames->frames[i].flip = 0;
    }
    TaskSetStep(OptionsFrameDraw);
}

/*
 * @routine 80037F14 OptionsFrameDraw
 * WHAT IT DOES: Draws the frame round the chosen row's switch.
 * HOW: With the row's glow; the last row has none. From row to row it jumps.
 * Entry: the frame. Exit: nothing.
 */
void OptionsFrameDraw(OptionsFrames *frames) {
    OptionsScene *scene;
    s16 y;
    s32 i;

    scene = SceneMemory();
    MenuRoomBegin(MENU_OPTIONS);
    for (i = 0; i < 2; i++) {
        if (scene->state == OPTIONS_CHOOSE && scene->row < SWITCH_ROWS) {
            y = scene->row * 32 - 32;
            if (frames->frames[i].y != y) {
                frames->frames[i].y = y;
                DrawCut(&frames->frames[i]);
            }
            frames->frames[i].bright = scene->glow[scene->row];
            DrawAdd(8, 0, SheetSpriteDrawFlash, &frames->frames[i]);
        }
    }
    MenuRoomEnd();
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
