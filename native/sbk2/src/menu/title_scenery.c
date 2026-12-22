/* What stands on the title screen: the backdrop, the menu's lines, the blinking
 * prompt and the light on the riders. */
#include "sbk2.h"
#include "menu.h"
#include "cutscene.h"

/* the game's name: a picture made of tiles, all but the letters see-through */
typedef struct TitleBackdrop {
    TileMap map;
    const TileMapFile *file;
} TitleBackdrop;
TASK_FITS(TitleBackdrop);

typedef struct MenuLines {
    /* 0x00 */ LitSprite line[6];   /* four modes; new game and saved game */
    /* 0x60 */ Sprite rights[2];    /* the two lines under the menu */
} MenuLines;
TASK_FITS(MenuLines);

typedef struct Prompt {
    /* 0x00 */ Sprite picture;
    /* 0x0C */ u8 wait;
    /* 0x0D */ u8 step;
    /* 0x0E */ u8 second;           /* which of the two pictures it shows */
} Prompt;
TASK_FITS(Prompt);

TASK_FITS(Backdrop);                /* the scenery */

enum { TAP_A = 0x8000, LINE_WIDTH = 112, LINE_HEIGHT = 16 };

extern u8 pads_present;

/*
 * @routine 800163A0 TitleBackdropEnd
 * WHAT IT DOES: Gives the backdrop's file back.
 * HOW: Frees it when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBackdropEnd(TitleBackdrop *backdrop) {
    backdrop->file = BlockFree(backdrop->file);
}

/*
 * @routine 800163CC TitleBackdropDraw
 * WHAT IT DOES: Shows the title's backdrop: the game's name, over the scenery.
 * HOW: Hands it to the drawing of its view in each tick. It keeps its shape in the middle of the window;
 *      what fills the window is the scenery behind it.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBackdropDraw(TitleBackdrop *backdrop) {
    DrawAdd(8, 0, TileMapDraw, &backdrop->map);
}

/*
 * @routine 800163F8 TitleBackdropReady
 * WHAT IT DOES: Gets the backdrop ready when its file is there.
 * HOW: Reads the picture's head and moves it 16 lines down.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBackdropReady(TitleBackdrop *backdrop) {
    TileMapInit(&backdrop->map, backdrop->file);
    backdrop->map.y = 16;
    TaskSetStep(TitleBackdropDraw);
}

/*
 * @routine 80016434 TitleBackdropStart
 * WHAT IT DOES: Starts the title's backdrop.
 * HOW: Loads its file.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBackdropStart(TitleBackdrop *backdrop) {
    backdrop->file = LoadPacked(FILE_TITLE_BACKDROP);
    TaskSetEnd(TitleBackdropEnd);
    TaskSetStep(TitleBackdropReady);
}

/*
 * @routine 80016488 TitleLinesStart
 * WHAT IT DOES: Makes the lines of the title menu.
 * HOW: One for each mode there is, two for the second page and two below.
 * Entry: the task's work. Exit: nothing.
 */
void TitleLinesStart(MenuLines *lines) {
    TitleMenu *menu = SceneMemory();
    const SpriteSheet *sheet = LoadPacked(FILE_TITLE_LETTERS);
    s32 i;

    TaskSetEnd(TitleLinesEnd);
    for (i = 0; i < menu->line_count; i++) {
        lines->line[i].x = -56;
        lines->line[i].y = i * 16 + 38;
        lines->line[i].palette = 0;
        lines->line[i].sheet = sheet;
        lines->line[i].frame = i;
        lines->line[i].bright = 0x80;
        lines->line[i].alpha = 0xF0;
        lines->line[i].flip = 0;
    }
    for (i = 0; i < 2; i++) {
        lines->line[i + 4].x = -56;
        lines->line[i + 4].y = i * 18 + 46;
        lines->line[i + 4].palette = 0;
        lines->line[i + 4].sheet = sheet;
        lines->line[i + 4].frame = i + 3;
        lines->line[i + 4].bright = 0x80;
        lines->line[i + 4].alpha = 0xF0;
        lines->line[i + 4].flip = 0;
    }
    lines->rights[0].x = -72;
    lines->rights[0].y = 85;
    lines->rights[0].sheet = sheet;
    lines->rights[0].frame = 5;
    lines->rights[1].x = -72;
    lines->rights[1].y = lines->rights[0].y + 14;
    lines->rights[1].sheet = sheet;
    lines->rights[1].frame = 6;
    TaskSetStep(TitleLinesDraw);
}

/*
 * @routine 800165D8 TitleLinesDraw
 * WHAT IT DOES: Shows the lines of the title menu.
 * HOW: The page shown gives which ones; the cursor's line is bright, the others dark.
 * Entry: the task's work. Exit: nothing.
 */
void TitleLinesDraw(MenuLines *lines) {
    TitleMenu *menu = SceneMemory();
    LitSprite *line;
    s32 count;
    s32 i;

    if (menu->page == 0) {
        MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    }
    if (pads_present != 0) {
        if (menu->page == 0) {
            count = menu->line_count;
        } else {
            count = 2;
        }
        for (i = 0; i < count; i++) {
            if (i == menu->cursor) {
                lines->line[i + menu->page * 4].bright = 0xFF;
            } else {
                lines->line[i + menu->page * 4].bright = 0x80;
            }
            line = &lines->line[i + menu->page * 4];
            DrawAdd(8, 1, SheetSpriteDrawFaded, line);
            TapRow(8, line->x, line->y, LINE_WIDTH, LINE_HEIGHT, i, menu->cursor, TAP_A);
        }
    }
    DrawAdd(8, 1, SheetSpriteDraw, &lines->rights[0]);
    DrawAdd(8, 1, SheetSpriteDraw, &lines->rights[1]);
}

/*
 * @routine 800166FC TitleLinesEnd
 * WHAT IT DOES: Gives the lines' sheet back.
 * HOW: Frees it when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TitleLinesEnd(MenuLines *lines) {
    lines->line[0].sheet = BlockFree(lines->line[0].sheet);
}

/*
 * @routine 80016728 TitleBlinkStart
 * WHAT IT DOES: Starts the small picture that blinks beside the menu.
 * HOW: Loads its sheet and waits 30 steps before the first blink.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBlinkStart(Prompt *prompt) {
    const SpriteSheet *sheet = LoadPacked(FILE_TITLE_LETTERS);

    TaskSetEnd(TitleBlinkEnd);
    prompt->picture.x = 88;
    prompt->picture.y = 48;
    prompt->picture.frame = 7;
    prompt->picture.sheet = sheet;
    prompt->wait = 30;
    prompt->second = 0;
    prompt->step = 0;
    TaskSetStep(TitleBlinkUpdate);
}

/*
 * @routine 800167B0 TitleBlinkUpdate
 * WHAT IT DOES: Blinks the small picture.
 * HOW: Sixteen steps of changing between two pictures in every second one, then 30 steps of rest.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBlinkUpdate(Prompt *prompt) {
    if (!TickWhole()) {
        /* nothing changes between two steps */
    } else if (prompt->wait == 0) {
        prompt->step++;
        if ((prompt->step & 1) == 0) {
            prompt->second = (prompt->second + 1) & 1;
            prompt->picture.frame = prompt->second + 7;
        }
        if (prompt->step == 16) {
            prompt->step = 0;
            prompt->wait = 30;
        }
    } else {
        prompt->wait--;
    }
    DrawAdd(8, 1, SheetSpriteDraw, &prompt->picture);
}

/*
 * @routine 80016834 TitleBlinkEnd
 * WHAT IT DOES: Gives the small picture's sheet back.
 * HOW: Frees it when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBlinkEnd(Prompt *prompt) {
    prompt->picture.sheet = BlockFree(prompt->picture.sheet);
}

/*
 * @routine 80016860 TitlePlaceStart
 * WHAT IT DOES: Makes the scenery behind the title's riders, with its light.
 * HOW: Place 2 of the table of places; its light is set on the front camera.
 * Entry: the task's work. Exit: nothing.
 */
void TitlePlaceStart(Backdrop *place) {
    TitleMenu *menu = SceneMemory();
    LightSource light[3];
    u8 ambient[4];

    PlaceOpen(place, 2, &menu->front);
    TaskSetEnd(TitlePlaceEnd);
    PlaceLight(place, light, ambient);
    TaskSetStep(TitlePlaceDraw);
}

/*
 * @routine 800168BC TitlePlaceDraw
 * WHAT IT DOES: Shows the scenery in each tick.
 * HOW: Hands it on.
 * Entry: the task's work. Exit: nothing.
 */
void TitlePlaceDraw(Backdrop *place) {
    PlaceDraw(place);
}

/*
 * @routine 800168D8 TitlePlaceEnd
 * WHAT IT DOES: Gives the scenery's files back.
 * HOW: Hands it on when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TitlePlaceEnd(Backdrop *place) {
    PlaceClose(place);
}
