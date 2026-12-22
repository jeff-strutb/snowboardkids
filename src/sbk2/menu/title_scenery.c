/* What stands on the title screen: the backdrop, the menu's lines, the blinking
 * prompt and the light on the riders. */
#include "sbk2.h"

typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the title menu's own memory */
typedef struct TitleMenu {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ Camera front;
    /* 0x3B0 */ void *backdrop;
    /* 0x3B4 */ void *letters;
    /* 0x3B8 */ u16 timer;
    /* 0x3BA */ u8 pad3BA;
    /* 0x3BB */ u8 cursor;
    /* 0x3BC */ u8 line_count;
    /* 0x3BD */ u8 page;          /* 0 the modes, 1 new game or saved game */
    /* 0x3BE */ u8 pad3BE;
    /* 0x3BF */ u8 code_a;        /* how far each of the two button codes has come */
    /* 0x3C0 */ u8 code_b;
    /* 0x3C1 */ u8 music_wait;
    /* 0x3C2 */ u8 pad3C2[6];
} TitleMenu; /* 0x3C8 */
/* a picture out of a sheet and its place, as the drawing routines take it */
typedef struct Sprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 frame;
    /* 0x0A */ s16 pad0A;
} Sprite; /* 0x0C */

/* the big picture behind the menu */
typedef struct Backdrop {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ u8 pad04[0x34];
    /* 0x38 */ void *picture;
} Backdrop;

/* a line of the menu: a picture that can be darkened */
typedef struct MenuLine {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 frame;
    /* 0x0A */ s16 light;
    /* 0x0C */ u8 flip;
    /* 0x0D */ u8 palette;
    /* 0x0E */ u8 alpha;
    /* 0x0F */ u8 pad0F;
} MenuLine; /* 0x10 */

typedef struct MenuLines {
    /* 0x00 */ MenuLine line[6]; /* four modes; new game and saved game */
    /* 0x60 */ Sprite rights[2]; /* the two lines under the menu */
} MenuLines;

typedef struct Prompt {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 frame;
    /* 0x0A */ u8 pad0A[2];
    /* 0x0C */ u8 wait;
    /* 0x0D */ u8 step;
    /* 0x0E */ u8 bright;
} Prompt;

typedef struct SceneLight {
    /* 0x00 */ u8 color[4];
    /* 0x04 */ s8 direction[4];
} SceneLight; /* 0x08 */

extern u8 pads_present;

/* files in the cartridge */
extern u8 title_backdrop_file[];
extern u8 title_letters_file[], intro_snapshots_rom_end_end[];
extern u8 title_letters_file_end[];

void TitleBackdropDraw(Backdrop *backdrop);
void TitleBackdropReady(Backdrop *backdrop);
void TitleLinesDraw(MenuLines *lines);
void TitleLinesEnd(MenuLines *lines);
void TitleBlinkUpdate(Prompt *prompt);
void TitleBlinkEnd(Prompt *prompt);
void TitlePlaceDraw(void *light);
void TitlePlaceEnd(void *light);

void PlaceLight();
void PlaceOpen();
void PlaceClose();
void PlaceDraw();
void SheetSpriteDraw(void);
void SheetSpriteDrawFaded(void);
void TileMapDraw(void);
void TileMapInit();
void TaskSetStep();
void TaskSetEnd();
void DrawAdd();

/*
 * @routine 800163A0 TitleBackdropEnd
 * WHAT IT DOES: Gives the backdrop's file back.
 * HOW: Frees it when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBackdropEnd(Backdrop *backdrop) {
    backdrop->picture = BlockFree(backdrop->picture);
}

/*
 * @routine 800163CC TitleBackdropDraw
 * WHAT IT DOES: Shows the title's backdrop.
 * HOW: Hands it to the drawing of its camera each frame.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBackdropDraw(Backdrop *backdrop) {
    DrawAdd(8, 0, TileMapDraw, backdrop);
}

/*
 * @routine 800163F8 TitleBackdropReady
 * WHAT IT DOES: Gets the backdrop ready when its file is there.
 * HOW: Reads the picture's head and moves it 16 lines down.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBackdropReady(Backdrop *backdrop) {
    TileMapInit(backdrop, backdrop->picture);
    backdrop->y = 16;
    TaskSetStep(TitleBackdropDraw);
}

/*
 * @routine 80016434 TitleBackdropStart
 * WHAT IT DOES: Starts the title's backdrop.
 * HOW: Loads its file.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBackdropStart(Backdrop *backdrop) {
    backdrop->picture = LoadPacked(title_backdrop_file, intro_snapshots_rom_end_end, 0x7B50);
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
    void *sheet = LoadPacked(title_letters_file, title_letters_file_end, 0x2238);
    s32 i;

    TaskSetEnd(TitleLinesEnd);
    for (i = 0; i < menu->line_count; i++) {
        lines->line[i].x = -56;
        lines->line[i].y = i * 16 + 38;
        lines->line[i].palette = 0;
        lines->line[i].sheet = sheet;
        lines->line[i].frame = i;
        lines->line[i].light = 0x80;
        lines->line[i].alpha = 0xF0;
        lines->line[i].flip = 0;
    }
    for (i = 0; i < 2; i++) {
        lines->line[i + 4].x = -56;
        lines->line[i + 4].y = i * 18 + 46;
        lines->line[i + 4].palette = 0;
        lines->line[i + 4].sheet = sheet;
        lines->line[i + 4].frame = i + 3;
        lines->line[i + 4].light = 0x80;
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
    s32 count;
    s32 i;

    if (pads_present != 0) {
        if (menu->page == 0) {
            count = menu->line_count;
        } else {
            count = 2;
        }
        for (i = 0; i < count; i++) {
            if (i == menu->cursor) {
                lines->line[i + menu->page * 4].light = 0xFF;
            } else {
                lines->line[i + menu->page * 4].light = 0x80;
            }
            DrawAdd(8, 1, SheetSpriteDrawFaded, &lines->line[i + menu->page * 4]);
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
 * HOW: Loads its sheet and waits half a second before the first blink.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBlinkStart(Prompt *prompt) {
    void *sheet = LoadPacked(title_letters_file, title_letters_file_end, 0x2238);

    TaskSetEnd(TitleBlinkEnd);
    prompt->x = 88;
    prompt->y = 48;
    prompt->frame = 7;
    prompt->sheet = sheet;
    prompt->wait = 30;
    prompt->bright = 0;
    prompt->step = 0;
    TaskSetStep(TitleBlinkUpdate);
}

/*
 * @routine 800167B0 TitleBlinkUpdate
 * WHAT IT DOES: Blinks the small picture.
 * HOW: Sixteen frames of changing between two pictures every second frame, then half a second of rest.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBlinkUpdate(Prompt *prompt) {
    if (prompt->wait == 0) {
        prompt->step++;
        if ((prompt->step & 1) == 0) {
            prompt->bright = (prompt->bright + 1) & 1;
            prompt->frame = prompt->bright + 7;
        }
        if (prompt->step == 16) {
            prompt->step = 0;
            prompt->wait = 30;
        }
    } else {
        prompt->wait--;
    }
    DrawAdd(8, 1, SheetSpriteDraw, prompt);
}

/*
 * @routine 80016834 TitleBlinkEnd
 * WHAT IT DOES: Gives the small picture's sheet back.
 * HOW: Frees it when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TitleBlinkEnd(Prompt *prompt) {
    prompt->sheet = BlockFree(prompt->sheet);
}

/*
 * @routine 80016860 TitlePlaceStart
 * WHAT IT DOES: Makes the scenery behind the title's riders, with its light.
 * HOW: Place 2 of the table of places; its light is set on the front camera.
 * Entry: the task's work. Exit: nothing.
 */
void TitlePlaceStart(void *place) {
    TitleMenu *menu = SceneMemory();
    SceneLight light[3];
    u8 ambient[4];

    PlaceOpen(place, 2, &menu->front);
    TaskSetEnd(TitlePlaceEnd);
    PlaceLight(place, light, ambient);
    TaskSetStep(TitlePlaceDraw);
}

/*
 * @routine 800168BC TitlePlaceDraw
 * WHAT IT DOES: Shows the scenery each frame.
 * HOW: Hands it on.
 * Entry: the task's work. Exit: nothing.
 */
void TitlePlaceDraw(void *place) {
    PlaceDraw(place);
}

/*
 * @routine 800168D8 TitlePlaceEnd
 * WHAT IT DOES: Gives the scenery's files back.
 * HOW: Hands it on when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TitlePlaceEnd(void *place) {
    PlaceClose(place);
}
