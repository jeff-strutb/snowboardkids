/* What is drawn flat on the screen where riders and boards are chosen: the
 * names and marks of the boards, their qualities as bars, letters and numbers,
 * the arrows, the entries, the pictures of the riders and the background. */
#include "sbk2.h"

#define PLAYERS 4
#define KINDS 3    /* the qualities of a board */
#define ENTRIES 3
#define BLINK 32   /* frames of a blink; the first half goes down */
#define OPAQUE 0xFF
#define DIM 0x50
#define SPECIAL_KIND 3 /* the kind of the boards that stand alone, 9 and up */
#define FIRST_SPECIAL 9
#define BOARDS_IN_KIND 3

/* the files these tasks load */
#define SHEET_MARKS shop_letters_sheet, shop_letters_sheet_end, 0x8A08
#define SHEET_PLAYERS window_marks_sheet, window_marks_sheet_end, 0x1B48
#define FILE_BACKGROUND choice_background_file, choice_background_file_end, 0xAE0

/* What a player is doing (ChoiceScene.state). */
enum {
    CHOOSE_GO = 0,
    CHOOSE_ASKED = 2,
    CHOOSE_KIND = 3,
    CHOOSE_KIND_MOVED = 4,
    CHOOSE_KIND_TAKEN = 5,
    CHOOSE_BOARD = 6,
    CHOOSE_BOARD_MOVED = 9,
    CHOOSE_LEFT = 10,
    CHOOSE_COLOR = 15,
    CHOOSE_NEW_COLOR = 16,
    CHOOSE_COLOR_DONE = 17,
    CHOOSE_HELP_IN = 26,
    CHOOSE_HELP = 27,
    CHOOSE_HELP_OUT = 30
};

typedef struct ChoiceScene {
    /* 0x0000 */ u8 views[0x17F8];
    /* 0x17F8 */ Xform stage[PLAYERS];
    /* 0x1878 */ u8 pad1878[0x20];
    /* 0x1898 */ u16 state[PLAYERS];
    /* 0x18A0 */ u16 timer[PLAYERS];
    /* 0x18A8 */ u8 kind[PLAYERS];
    /* 0x18AC */ u8 old_kind[PLAYERS];
    /* 0x18B0 */ u8 item[PLAYERS];     /* which of its kind */
    /* 0x18B4 */ u8 old_item[PLAYERS];
    /* 0x18B8 */ u8 pad18B8[0x10];
    /* 0x18C8 */ u8 shade[PLAYERS];    /* how a player's window is lit: 0 fully, 1 dim, else flat */
    /* 0x18CC */ u8 choices;
    /* 0x18CD */ u8 pad18CD[5];
    /* 0x18D2 */ u8 choice[PLAYERS];
    /* 0x18D6 */ u8 pad18D6[0xA];
} ChoiceScene; /* 0x18E0 */

/* The board a player's window shows. */
#define BOARD_SHOWN(scene, player) ((scene)->item[player] + (scene)->kind[player] * BOARDS_IN_KIND)

typedef struct GameChoice {
    /* 0x00 */ u8 pad00[4];
    /* 0x04 */ u8 mode; /* 0: the game with a story */
    /* 0x05 */ u8 pad05[3];
    /* 0x08 */ u8 players;
    /* 0x09 */ u8 riders[PLAYERS];
    /* 0x0D */ u8 boards[PLAYERS];
} GameChoice;

/* What the drawing routines take: a picture of a sheet and its place. */
typedef struct Picture {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 frame;
    /* 0x0A */ u8 palette;
    /* 0x0B */ u8 pad0B;
} Picture; /* 0x0C */

/* One that can be seen through and glow. */
typedef struct GlowPicture {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 frame;
    /* 0x0A */ s16 alpha;
    /* 0x0C */ u8 flip;
    /* 0x0D */ u8 glow;
    /* 0x0E */ u8 pad0E[2];
} GlowPicture; /* 0x10 */

/* One that can be stretched, cut and turned over. */
typedef struct BarPicture {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 frame;
    /* 0x0A */ s16 scale_x;
    /* 0x0C */ s16 scale_y;
    /* 0x0E */ u16 width; /* how much of it is drawn */
    /* 0x10 */ s16 height;
    /* 0x12 */ u8 turned;
    /* 0x13 */ u8 palette;
} BarPicture; /* 0x14 */

typedef struct SheetFrame {
    /* 0x00 */ void *pixels;
    /* 0x04 */ void *colors;
    /* 0x08 */ u16 width;
    /* 0x0A */ u16 height;
} SheetFrame;

typedef struct TextLine {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ s16 palette;
    /* 0x06 */ s16 pad06;
    /* 0x08 */ u8 *text;
} TextLine; /* 0x0C */

/* Where some things in a row stand: the first one, and the way to the next. */
typedef struct RowPlace { s16 x, y, step; } RowPlace;
typedef struct Place { s16 x, y; } Place;

/* The tasks. */
typedef struct QualityBars {
    /* 0x00 */ BarPicture bars[4];
    /* 0x50 */ u8 shown;
    /* 0x51 */ u8 wait;
    /* 0x52 */ u8 player;
    /* 0x53 */ u8 delay;
} QualityBars;

typedef struct QualityMarks {
    /* 0x00 */ Picture marks[KINDS];
    /* 0x24 */ u8 player;
} QualityMarks;

typedef struct EntryList {
    /* 0x00 */ GlowPicture entries[ENTRIES];
    /* 0x30 */ u8 blink[ENTRIES];
    /* 0x33 */ u8 count;
    /* 0x34 */ u8 player;
} EntryList;

typedef struct QualityNames {
    /* 0x00 */ Picture names[KINDS];
} QualityNames;

typedef struct ArrowPairs {
    /* 0x00 */ GlowPicture arrows[PLAYERS * 2];
    /* 0x80 */ u8 blink[PLAYERS];
} ArrowPairs;

typedef struct KindNames {
    /* 0x00 */ GlowPicture names[PLAYERS];
} KindNames;

typedef struct ItemNames {
    /* 0x00 */ GlowPicture names[PLAYERS];
    /* 0x40 */ Picture back;
} ItemNames;

typedef struct PlayerMarks {
    /* 0x00 */ Picture marks[PLAYERS];
} PlayerMarks;

typedef struct HelpWindow {
    /* 0x00 */ Picture parts[3];
    /* 0x24 */ u8 player;
} HelpWindow;

typedef struct QualityNumbers {
    /* 0x00 */ Picture digits[KINDS * 2]; /* for one player */
    /* 0x48 */ TextLine lines[KINDS];     /* for more */
    /* 0x6C */ u8 text[KINDS][3];
    /* 0x75 */ u8 player;
} QualityNumbers;

typedef struct Background {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ u8 map_rest[0x28];
    /* 0x2C */ void *file;
} Background;

typedef struct ShownBoard {
    /* 0x00 */ u8 pad00[0x34];
    /* 0x34 */ u8 light[3];
    /* 0x37 */ u8 pad37;
    /* 0x38 */ u8 dark[3];
} ShownBoard;

extern u8 shop_letters_sheet[]; /* files in the cartridge: where each begins and ends */
extern u8 shop_letters_sheet_end[];
extern u8 window_marks_sheet[];
extern u8 window_marks_sheet_end[];
extern u8 choice_background_file[];
extern u8 choice_background_file_end[];
extern GameChoice *session;
extern RowPlace choice_entry_places[]; /* the entries, by players */
extern RowPlace choice_story_entry_place;   /* the entries of the game with a story */
extern RowPlace quality_mark_places[]; /* the quality marks, by players */
extern u8 board_qualities[];       /* the boards' qualities, 1 to 10, three for each */
extern RowPlace quality_name_places[]; /* the names of the qualities, by players */
extern Place window_mark_places[];    /* the players' marks, by players */
extern RowPlace quality_bar_places[]; /* the quality bars, by players */
extern s16 quality_bar_lengths[];      /* how long the bar of a quality is */
extern s16 quality_bar_colors[];      /* the bars' colors */
extern RowPlace board_arrow_places[]; /* the arrows at the kind and the board, by players */
extern s16 board_arrow_drops[];      /* how much lower the ones at the board are */
extern RowPlace color_arrow_places[]; /* the arrows at the color */
extern Place board_kind_taken_places[];    /* the name of the kind that is taken, by players */
extern Place board_kind_choice_places[];    /* the name of the kind while it is chosen */
extern s16 lone_board_name_halves[];      /* half the width of a lone board's name, by board */
extern Place board_name_taken_places[];    /* the name of the board that is taken */
extern Place board_name_choice_places[];    /* the name of the board while it is chosen */
extern RowPlace quality_number_places[]; /* the quality numbers, by players */

void *LettersLoad(u8 which);
s32 RiderBoardsCount(u8 kind);
s32 sprintf(u8 *to, char *form, ...);
void SheetFindPicture(void *sheet, u16 frame, SheetFrame *found);
void TileMapInit(Background *w, void *file);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void DrawAdd(u16 view, s32 layer, void *draw, void *what);
void SheetSpriteDrawPart();
void SheetSpriteDrawPalette();
void SheetSpriteDrawLit();
void SheetSpriteDraw();
void SheetSpriteDrawScaledFaded();
void SmallLettersDraw();
void TileMapDraw();

void QualityBarsWait(QualityBars *w);
void QualityBarsGrow(QualityBars *w);
void QualityBarsFollow(QualityBars *w);
void QualityBarsEnd(QualityBars *w);
void QualityMarksDraw(QualityMarks *w);
void QualityMarksUnknown(QualityMarks *w);
void QualityMarksTaken(QualityMarks *w);
void QualityMarksEnd(QualityMarks *w);
void ChoiceEntriesDraw(EntryList *w);
void ChoiceEntriesFlash(EntryList *w);
void ChoiceEntriesEnd(EntryList *w);
void QualityNamesDraw(QualityNames *w);
void QualityNamesEnd(QualityNames *w);
void BoardArrowsDraw(ArrowPairs *w);
void BoardArrowsEnd(ArrowPairs *w);
void ColorArrowsDraw(ArrowPairs *w);
void ColorArrowsEnd(ArrowPairs *w);
void BoardKindNamesDraw(KindNames *w);
void BoardKindNamesEnd(KindNames *w);
void BoardNamesDraw(ItemNames *w);
void BoardNamesEnd(ItemNames *w);
void WindowMarksDraw(PlayerMarks *w);
void WindowMarksEnd(PlayerMarks *w);
void BoardKindPictureDraw(Picture *w);
void BoardKindPictureEnd(Picture *w);
void DropWindowWait(HelpWindow *w);
void DropWindowPlace(HelpWindow *w);
void DropWindowComeDown(HelpWindow *w);
void DropWindowGoUp(HelpWindow *w);
void DropWindowEnd(HelpWindow *w);
void QualityNumbersDraw(QualityNumbers *w);
void QualityNumbersEnd(QualityNumbers *w);
void ChoiceBackgroundSetUp(Background *w);
void ChoiceBackgroundSlide(Background *w);
void ChoiceBackgroundEnd(Background *w);
void MiddlePictureDraw(BarPicture *w);
void MiddlePictureEnd(BarPicture *w);

/*
 * @routine 8002529C QualityBarsInit
 * WHAT IT DOES: Sets up the bars that show a board's three qualities: the task's first run.
 * HOW: Puts them in a column at the place for the number of players, at half the size for one player, each with a color of its own and no width yet.
 * Entry: the task, with its player. Exit: nothing.
 */
void QualityBarsInit(QualityBars *w) {
    SheetFrame frame;
    void *sheet;
    s16 x;
    s16 y;
    s16 step;
    s16 scale_x;
    s16 scale_y;
    s32 i;

    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(QualityBarsEnd);
    SheetFindPicture(sheet, 11, &frame);
    x = *&quality_bar_places[session->players].x;
    y = *&quality_bar_places[session->players].y;
    step = *&quality_bar_places[session->players].step;
    if (session->players == 1) {
        scale_x = 0x200;
        scale_y = 0x200;
    } else {
        scale_x = 0x400;
        scale_y = 0x400;
    }
    for (i = 0; i < KINDS; i++) {
        w->bars[i].x = x;
        w->bars[i].y = y + i * step;
        w->bars[i].frame = 11;
        w->bars[i].palette = quality_bar_colors[i] + 1;
        w->bars[i].turned = 0;
        w->bars[i].scale_x = scale_x;
        w->bars[i].scale_y = scale_y;
        w->bars[i].sheet = sheet;
        w->bars[i].width = 0;
        w->bars[i].height = frame.height;
    }
    w->shown = 1;
    w->wait = 0;
    w->delay = 8;
    TaskSetStep(QualityBarsWait);
}

/*
 * @routine 800253E0 QualityBarsWait
 * WHAT IT DOES: Waits a few frames before the bars grow.
 * HOW: Counts down.
 * Entry: the task. Exit: nothing.
 */
void QualityBarsWait(QualityBars *w) {
    if (--w->delay == 0) {
        TaskSetStep(QualityBarsGrow);
    }
}

/*
 * @routine 80025418 QualityBarsGrow
 * WHAT IT DOES: Lets the quality bars grow to the length for the board.
 * HOW: Each grows by 8 a frame, by 12 from 16 on. The second and third start four frames after the one before. When none grows any more, or the board is changed, they follow the board at once.
 * Entry: the task. Exit: nothing.
 */
void QualityBarsGrow(QualityBars *w) {
    ChoiceScene *scene;
    s32 growing;
    s32 i;

    scene = SceneMemory();
    growing = 0;
    for (i = 0; i < w->shown; i++) {
        if (w->bars[i].width < quality_bar_lengths[board_qualities[(u8)BOARD_SHOWN(scene, w->player) * KINDS + i]]) {
            if (w->bars[i].width < 16) {
                w->bars[i].width += 8;
            } else {
                w->bars[i].width += 12;
            }
            growing++;
        }
    }
    if (w->shown < KINDS) {
        w->wait = (w->wait + 1) & 3;
        if (w->wait == 0) {
            w->shown++;
        }
    } else if (growing == 0) {
        TaskSetStep(QualityBarsFollow);
    }
    for (i = 0; i < KINDS; i++) {
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPart, &w->bars[i]);
    }
    if (scene->state[w->player] == CHOOSE_BOARD_MOVED) {
        TaskSetStep(QualityBarsFollow);
    }
}

/*
 * @routine 800255A0 QualityBarsFollow
 * WHAT IT DOES: Draws the quality bars of the board in the window.
 * HOW: Sets the length of each from the board's qualities.
 * Entry: the task. Exit: nothing.
 */
void QualityBarsFollow(QualityBars *w) {
    ChoiceScene *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < KINDS; i++) {
        w->bars[i].width = quality_bar_lengths[board_qualities[(u8)BOARD_SHOWN(scene, w->player) * KINDS + i]];
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPart, &w->bars[i]);
    }
}

/*
 * @routine 8002567C QualityBarsEnd
 * WHAT IT DOES: Gives the bars' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void QualityBarsEnd(QualityBars *w) {
    w->bars[0].sheet = BlockFree(w->bars[0].sheet);
}

/*
 * @routine 800256A8 QualityMarksInit
 * WHAT IT DOES: Sets up the marks for the three qualities of the board a player has now: the task's first run.
 * HOW: Two qualities share a picture, five pictures in all; there is a larger set for one player.
 * Entry: the task, with its player. Exit: nothing.
 */
void QualityMarksInit(QualityMarks *w) {
    void *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 first;
    s32 i;

    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(QualityMarksEnd);
    first = 12;
    if (session->players == 1) {
        first = 17;
    }
    x = *&quality_mark_places[session->players].x;
    y = *&quality_mark_places[session->players].y;
    step = *&quality_mark_places[session->players].step;
    for (i = 0; i < KINDS; i++) {
        w->marks[i].x = x;
        w->marks[i].y = y + i * step;
        w->marks[i].frame = first + (board_qualities[session->boards[w->player] * KINDS + i] - 1) / 2;
        w->marks[i].palette = (u8)((board_qualities[session->boards[w->player] * KINDS + i] - 1) / 2 + 7) % 11;
        w->marks[i].sheet = sheet;
    }
    TaskSetStep(QualityMarksDraw);
}

/*
 * @routine 80025824 QualityMarksDraw
 * WHAT IT DOES: Draws the marks of a board's qualities.
 * HOW: When the player goes to choose a board they all become the mark for one that is not known yet.
 * Entry: the task. Exit: nothing.
 */
void QualityMarksDraw(QualityMarks *w) {
    ChoiceScene *scene;
    s32 first;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < KINDS; i++) {
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPalette, &w->marks[i]);
    }
    if (scene->state[w->player] == CHOOSE_KIND) {
        first = 13;
        if (session->players == 1) {
            first = 18;
        }
        for (i = 0; i < KINDS; i++) {
            w->marks[i].frame = first;
            w->marks[i].palette = 8;
        }
        TaskSetStep(QualityMarksUnknown);
    }
}

/*
 * @routine 80025904 QualityMarksUnknown
 * WHAT IT DOES: Draws the marks while a player looks among the boards.
 * HOW: When a board is taken they show its qualities; when the player goes back they show those of the board in the window.
 * Entry: the task. Exit: nothing.
 */
void QualityMarksUnknown(QualityMarks *w) {
    ChoiceScene *scene;
    s32 first;
    u8 board;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < KINDS; i++) {
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPalette, &w->marks[i]);
    }
    if (scene->state[w->player] == CHOOSE_LEFT) {
        TaskSetStep(QualityMarksTaken);
    } else if (scene->state[w->player] < CHOOSE_KIND) {
        first = 12;
        if (session->players == 1) {
            first = 17;
        }
        board = BOARD_SHOWN(scene, w->player);
        for (i = 0; i < KINDS; i++) {
            w->marks[i].frame = first + (board_qualities[board * KINDS + i] - 1) / 2;
            w->marks[i].palette = (u8)((board_qualities[board * KINDS + i] - 1) / 2 + 7) % 11;
        }
        TaskSetStep(QualityMarksDraw);
    }
}

/*
 * @routine 80025A88 QualityMarksTaken
 * WHAT IT DOES: Draws the marks for the board that has been taken, while its owner may still change it.
 * HOW: Sets them each frame from the board in the window; back at the kinds they become the mark for one that is not known yet.
 * Entry: the task. Exit: nothing.
 */
void QualityMarksTaken(QualityMarks *w) {
    ChoiceScene *scene;
    s32 first;
    u8 board;
    s32 i;

    scene = SceneMemory();
    first = 12;
    if (session->players == 1) {
        first = 17;
    }
    board = BOARD_SHOWN(scene, w->player);
    for (i = 0; i < KINDS; i++) {
        w->marks[i].frame = first + (board_qualities[board * KINDS + i] - 1) / 2;
        w->marks[i].palette = (u8)((board_qualities[board * KINDS + i] - 1) / 2 + 7) % 11;
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPalette, &w->marks[i]);
    }
    if (scene->state[w->player] == CHOOSE_KIND) {
        first = 13;
        if (session->players == 1) {
            first = 18;
        }
        for (i = 0; i < KINDS; i++) {
            w->marks[i].frame = first;
            w->marks[i].palette = 8;
        }
        TaskSetStep(QualityMarksUnknown);
    }
}

/*
 * @routine 80025C38 QualityMarksEnd
 * WHAT IT DOES: Gives the marks' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void QualityMarksEnd(QualityMarks *w) {
    w->marks[0].sheet = BlockFree(w->marks[0].sheet);
}

/*
 * @routine 80025C64 ChoiceEntriesInit
 * WHAT IT DOES: Sets up the entries a player goes through: the task's first run.
 * HOW: Three of them in a row at the place for the number of players; two others in the game with a story.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceEntriesInit(EntryList *w) {
    void *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 first;
    s32 i;

    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(ChoiceEntriesEnd);
    first = 8;
    if (session->players == 1) {
        first = 5;
    }
    w->count = 3;
    if (session->mode == 0) {
        x = choice_story_entry_place.x;
        y = choice_story_entry_place.y;
        step = choice_story_entry_place.step;
        first = 6;
        w->count = 2;
    } else {
        x = *&choice_entry_places[session->players].x;
        y = *&choice_entry_places[session->players].y;
        step = *&choice_entry_places[session->players].step;
    }
    for (i = 0; i < w->count; i++) {
        w->entries[i].x = x + i * step;
        w->entries[i].y = y;
        w->entries[i].frame = first + i;
        w->entries[i].glow = 0;
        w->entries[i].flip = 0;
        w->entries[i].alpha = OPAQUE;
        w->entries[i].sheet = sheet;
        w->blink[i] = 0;
    }
    TaskSetStep(ChoiceEntriesDraw);
}

/*
 * @routine 80025DAC ChoiceEntriesDraw
 * WHAT IT DOES: Draws the entries, with the one a player is at blinking.
 * HOW: That one fades down and up again in 32 frames while the choice is open, the others are half seen.
 * Entry: the task. Exit: nothing.
 */
void ChoiceEntriesDraw(EntryList *w) {
    ChoiceScene *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < w->count; i++) {
        if (scene->choice[w->player] == i) {
            if (scene->state[w->player] == CHOOSE_GO) {
                w->blink[i]++;
                if (w->blink[i] < 17) {
                    w->entries[i].alpha = OPAQUE - w->blink[i] * 8;
                } else {
                    w->entries[i].alpha = w->blink[i] * 8 - 1;
                }
                w->blink[i] &= BLINK - 1;
            } else {
                w->blink[i] = 0;
                w->entries[i].alpha = OPAQUE;
            }
        } else {
            w->entries[i].alpha = DIM;
            w->blink[i] = 0;
        }
        DrawAdd(w->player + 12, 0, SheetSpriteDrawLit, &w->entries[i]);
    }
    if (scene->state[w->player] == CHOOSE_ASKED) {
        TaskRunStep(ChoiceEntriesFlash);
    }
}

/*
 * @routine 80025EE4 ChoiceEntriesFlash
 * WHAT IT DOES: Draws the entries after one was taken, with that one flashing.
 * HOW: It glows every other frame, by the player's timer.
 * Entry: the task. Exit: nothing.
 */
void ChoiceEntriesFlash(EntryList *w) {
    ChoiceScene *scene;
    s32 taken;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < w->count; i++) {
        w->blink[i] = 0;
        if (scene->choice[w->player] == i) {
            w->entries[i].alpha = OPAQUE;
            taken = i;
            if (scene->timer[w->player] & 1) {
                w->entries[i].glow = 0xFF;
            } else {
                w->entries[i].glow = 0;
            }
        } else {
            w->entries[i].alpha = DIM;
        }
        DrawAdd(w->player + 12, 0, SheetSpriteDrawLit, &w->entries[i]);
    }
    if (scene->state[w->player] != CHOOSE_ASKED) {
        w->entries[taken].glow = 0;
        TaskRunStep(ChoiceEntriesDraw);
    }
}

/*
 * @routine 80025FFC ChoiceEntriesEnd
 * WHAT IT DOES: Gives the entries' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void ChoiceEntriesEnd(EntryList *w) {
    w->entries[0].sheet = BlockFree(w->entries[0].sheet);
}

/*
 * @routine 80026028 QualityNamesInit
 * WHAT IT DOES: Sets up the names of the three qualities: the task's first run.
 * HOW: Puts them in a column at the place for the number of players.
 * Entry: the task. Exit: nothing.
 */
void QualityNamesInit(QualityNames *w) {
    void *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 i;

    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(QualityNamesEnd);
    x = *&quality_name_places[session->players].x;
    y = *&quality_name_places[session->players].y;
    step = *&quality_name_places[session->players].step;
    for (i = 0; i < KINDS; i++) {
        w->names[i].x = x;
        w->names[i].y = y + i * step;
        w->names[i].frame = i + 2;
        w->names[i].sheet = sheet;
    }
    TaskSetStep(QualityNamesDraw);
}

/*
 * @routine 800260EC QualityNamesDraw
 * WHAT IT DOES: Draws the names of the qualities in every player's window.
 * HOW: The same three in each window's view.
 * Entry: the task. Exit: nothing.
 */
void QualityNamesDraw(QualityNames *w) {
    s32 player;
    s32 i;

    for (player = 0; player < session->players; player++) {
        for (i = 0; i < KINDS; i++) {
            DrawAdd(player + 8, 7, SheetSpriteDraw, &w->names[i]);
        }
    }
}

/*
 * @routine 80026190 QualityNamesEnd
 * WHAT IT DOES: Gives the names' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void QualityNamesEnd(QualityNames *w) {
    w->names[0].sheet = BlockFree(w->names[0].sheet);
}

/*
 * @routine 800261BC BoardArrowsInit
 * WHAT IT DOES: Sets up the arrows with which kinds and boards are changed: the task's first run.
 * HOW: Two for each player, at the places for the number of players.
 * Entry: the task. Exit: nothing.
 */
void BoardArrowsInit(ArrowPairs *w) {
    void *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 player;
    s32 side;

    SceneMemory();
    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(BoardArrowsEnd);
    x = *&board_arrow_places[session->players].x;
    y = *&board_arrow_places[session->players].y;
    step = *&board_arrow_places[session->players].step;
    for (player = 0; player < session->players; player++) {
        for (side = 0; side < 2; side++) {
            w->arrows[player * 2 + side].x = x + side * step;
            w->arrows[player * 2 + side].y = y;
            w->arrows[player * 2 + side].frame = side;
            w->arrows[player * 2 + side].sheet = sheet;
            w->arrows[player * 2 + side].alpha = OPAQUE;
            w->arrows[player * 2 + side].glow = 0;
            w->arrows[player * 2 + side].flip = 0;
        }
        w->blink[player] = 0;
    }
    TaskSetStep(BoardArrowsDraw);
}

/*
 * @routine 800262D4 BoardArrowsDraw
 * WHAT IT DOES: Draws the arrows of the players who are choosing a kind or a board.
 * HOW: They blink in 32 frames, and stand lower for the board than for the kind. They stay lit during a move, and also when the kind holds one board only. That last mark is not set back between players, so it holds for the ones after too.
 * Entry: the task. Exit: nothing.
 */
void BoardArrowsDraw(ArrowPairs *w) {
    ChoiceScene *scene;
    u8 many;
    s16 y;
    s32 player;
    s32 side;

    scene = SceneMemory();
    many = 1;
    for (player = 0; player < session->players; player++) {
        if (scene->state[player] >= CHOOSE_KIND && scene->state[player] <= CHOOSE_LEFT) {
            y = *&board_arrow_places[session->players].y;
            if (scene->state[player] >= CHOOSE_BOARD) {
                y += board_arrow_drops[session->players];
                if (RiderBoardsCount(scene->kind[player]) == 1) {
                    many = 0;
                }
            }
            w->blink[player]++;
            for (side = 0; side < 2; side++) {
                w->arrows[player * 2 + side].y = y;
                if (scene->state[player] != CHOOSE_KIND_MOVED && scene->state[player] != CHOOSE_BOARD_MOVED && many) {
                    if (w->blink[player] < 17) {
                        w->arrows[player * 2 + side].alpha -= 8;
                    } else {
                        w->arrows[player * 2 + side].alpha += 8;
                    }
                    if (w->blink[player] == BLINK) {
                        w->arrows[player * 2 + side].alpha = OPAQUE;
                    }
                } else {
                    w->blink[player] = 0;
                    w->arrows[player * 2 + side].alpha = OPAQUE;
                }
                DrawAdd(player + 12, 0, SheetSpriteDrawLit, &w->arrows[player * 2 + side]);
            }
        } else {
            w->blink[player] = 0;
            w->arrows[player * 2].alpha = OPAQUE;
            w->arrows[player * 2 + 1].alpha = OPAQUE;
        }
        w->blink[player] &= BLINK - 1;
    }
}

/*
 * @routine 80026538 BoardArrowsEnd
 * WHAT IT DOES: Gives the arrows' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void BoardArrowsEnd(ArrowPairs *w) {
    w->arrows[0].sheet = BlockFree(w->arrows[0].sheet);
}

/*
 * @routine 80026564 ColorArrowsInit
 * WHAT IT DOES: Sets up the arrows with which a rider's color is changed: the task's first run.
 * HOW: Two for each player, at the places for the number of players.
 * Entry: the task. Exit: nothing.
 */
void ColorArrowsInit(ArrowPairs *w) {
    void *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 player;
    s32 side;

    SceneMemory();
    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(ColorArrowsEnd);
    x = *&color_arrow_places[session->players].x;
    y = *&color_arrow_places[session->players].y;
    step = *&color_arrow_places[session->players].step;
    for (player = 0; player < session->players; player++) {
        w->blink[player] = 0;
        for (side = 0; side < 2; side++) {
            w->arrows[player * 2 + side].x = x + side * step;
            w->arrows[player * 2 + side].y = y;
            w->arrows[player * 2 + side].frame = side;
            w->arrows[player * 2 + side].sheet = sheet;
            w->arrows[player * 2 + side].alpha = OPAQUE;
            w->arrows[player * 2 + side].glow = 0;
            w->arrows[player * 2 + side].flip = 0;
        }
    }
    TaskSetStep(ColorArrowsDraw);
}

/*
 * @routine 8002667C ColorArrowsDraw
 * WHAT IT DOES: Draws the arrows of the players who are choosing a color.
 * HOW: They blink in 32 frames and stay lit while the rider changes.
 * Entry: the task. Exit: nothing.
 */
void ColorArrowsDraw(ArrowPairs *w) {
    ChoiceScene *scene;
    s32 player;
    s32 side;

    scene = SceneMemory();
    for (player = 0; player < session->players; player++) {
        if (scene->state[player] >= CHOOSE_COLOR && scene->state[player] <= CHOOSE_COLOR_DONE) {
            w->blink[player]++;
            for (side = 0; side < 2; side++) {
                if (scene->state[player] != CHOOSE_NEW_COLOR) {
                    if (w->blink[player] < 17) {
                        w->arrows[player * 2 + side].alpha -= 8;
                    } else {
                        w->arrows[player * 2 + side].alpha += 8;
                    }
                    if (w->blink[player] == BLINK) {
                        w->arrows[player * 2 + side].alpha = OPAQUE;
                    }
                } else {
                    w->blink[player] = 0;
                    w->arrows[player * 2 + side].alpha = OPAQUE;
                }
                DrawAdd(player + 12, 0, SheetSpriteDrawLit, &w->arrows[player * 2 + side]);
            }
        } else {
            w->blink[player] = 0;
            w->arrows[player * 2].alpha = OPAQUE;
            w->arrows[player * 2 + 1].alpha = OPAQUE;
        }
        w->blink[player] &= BLINK - 1;
    }
}

/*
 * @routine 80026834 ColorArrowsEnd
 * WHAT IT DOES: Gives the arrows' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void ColorArrowsEnd(ArrowPairs *w) {
    w->arrows[0].sheet = BlockFree(w->arrows[0].sheet);
}

/*
 * @routine 80026860 BoardKindNamesInit
 * WHAT IT DOES: Sets up the name of the kind of board each player has: the task's first run.
 * HOW: A board that stands alone has a picture of its own name instead, set by its width. The place moved for one player's lone board stays moved for the players after.
 * Entry: the task. Exit: nothing.
 */
void BoardKindNamesInit(KindNames *w) {
    ChoiceScene *scene;
    void *sheet;
    s16 x;
    s16 y;
    s32 frame;
    s32 i;

    scene = SceneMemory();
    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(BoardKindNamesEnd);
    x = *&board_kind_taken_places[session->players].x;
    y = *&board_kind_taken_places[session->players].y;
    for (i = 0; i < session->players; i++) {
        if (scene->kind[i] == SPECIAL_KIND) {
            if (session->players == 1) {
                x += 24;
                frame = session->boards[i] + 48;
            } else {
                x = *&board_name_taken_places[session->players].x - lone_board_name_halves[session->boards[i]];
                frame = session->boards[i] + 35;
            }
            w->names[i].frame = frame;
        } else {
            frame = 29;
            if (session->players == 1) {
                frame = 54;
            }
            w->names[i].frame = scene->kind[i] + frame;
        }
        w->names[i].glow = 0;
        w->names[i].flip = 0;
        w->names[i].x = x;
        w->names[i].y = y;
        w->names[i].alpha = OPAQUE;
        w->names[i].sheet = sheet;
    }
    TaskSetStep(BoardKindNamesDraw);
}

/*
 * @routine 800269C8 BoardKindNamesDraw
 * WHAT IT DOES: Draws the name of each player's kind of board.
 * HOW: While a kind is chosen the name in the window's middle, before and after it the taken one; none during a move. It flashes every other frame once the kind is taken.
 * Entry: the task. Exit: nothing.
 */
void BoardKindNamesDraw(KindNames *w) {
    ChoiceScene *scene;
    s16 x;
    s16 y;
    u8 board;
    s16 frame;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < session->players; i++) {
        if (scene->state[i] != CHOOSE_KIND_MOVED) {
            if (!(scene->state[i] >= CHOOSE_KIND && scene->state[i] <= CHOOSE_LEFT)) {
                x = *&board_kind_taken_places[session->players].x;
                board = session->boards[i];
                y = *&board_kind_taken_places[session->players].y;
                if (board >= FIRST_SPECIAL) {
                    if (session->players == 1) {
                        frame = board + 48;
                        x += 24;
                    } else {
                        x = *&board_name_taken_places[session->players].x - lone_board_name_halves[board];
                        frame = board + 35;
                    }
                    w->names[i].frame = frame;
                } else {
                    frame = 29;
                    if (session->players == 1) {
                        frame = 54;
                    }
                    w->names[i].frame = frame + scene->kind[i];
                }
            } else {
                x = *&board_kind_choice_places[session->players].x;
                y = *&board_kind_choice_places[session->players].y;
                w->names[i].frame = scene->kind[i] + 29;
            }
            w->names[i].x = x;
            w->names[i].y = y;
            if (scene->state[i] == CHOOSE_KIND_TAKEN || scene->state[i] == CHOOSE_BOARD) {
                if (scene->timer[i] & 1) {
                    w->names[i].glow = 0xFF;
                } else {
                    w->names[i].glow = 0;
                }
            } else {
                w->names[i].glow = 0;
            }
            DrawAdd(i + 12, 0, SheetSpriteDrawLit, &w->names[i]);
        }
    }
}

/*
 * @routine 80026BAC BoardKindNamesEnd
 * WHAT IT DOES: Gives the kinds' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void BoardKindNamesEnd(KindNames *w) {
    w->names[0].sheet = BlockFree(w->names[0].sheet);
}

/*
 * @routine 80026BD8 BoardNamesInit
 * WHAT IT DOES: Sets up the name of the board each player has: the task's first run.
 * HOW: One picture stands for all the boards that stand alone. For one player there is a plate behind the name too.
 * Entry: the task. Exit: nothing.
 */
void BoardNamesInit(ItemNames *w) {
    ChoiceScene *scene;
    void *sheet;
    s16 x;
    s16 y;
    s32 frame;
    s32 i;

    scene = SceneMemory();
    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(BoardNamesEnd);
    x = *&board_name_taken_places[session->players].x;
    y = *&board_name_taken_places[session->players].y;
    for (i = 0; i < session->players; i++) {
        if (session->boards[i] >= FIRST_SPECIAL) {
            frame = 53;
        } else {
            frame = 36;
            if (session->players == 1) {
                frame = 67;
            }
            frame += scene->item[i];
        }
        w->names[i].glow = 0;
        w->names[i].flip = 0;
        w->names[i].x = x;
        w->names[i].y = y;
        w->names[i].alpha = OPAQUE;
        w->names[i].frame = frame;
        w->names[i].sheet = sheet;
    }
    if (session->players == 1) {
        w->back.x = 56;
        w->back.y = -88;
        w->back.sheet = sheet;
        w->back.frame = 66;
        if (session->boards[0] >= FIRST_SPECIAL) {
            w->back.x = 80;
        }
    }
    TaskSetStep(BoardNamesDraw);
}

/*
 * @routine 80026D34 BoardNamesDraw
 * WHAT IT DOES: Draws the name of each player's board, where there is one to show.
 * HOW: While a board is chosen the name in the window's middle, else the taken one, which has the plate behind it when it stands at the screen's top. It flashes every other frame once the board is taken.
 * Entry: the task. Exit: nothing.
 */
void BoardNamesDraw(ItemNames *w) {
    ChoiceScene *scene;
    s16 x;
    s16 left;
    s16 y;
    s16 frame;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < session->players; i++) {
        if (scene->state[i] < CHOOSE_KIND || scene->state[i] == CHOOSE_LEFT || scene->state[i] == CHOOSE_BOARD
            || scene->state[i] > CHOOSE_LEFT) {
            if (!(scene->state[i] >= CHOOSE_KIND && scene->state[i] <= CHOOSE_LEFT)) {
                left = *&board_name_taken_places[session->players].x;
                y = *&board_name_taken_places[session->players].y;
                x = left;
                if (session->players == 1) {
                    frame = scene->item[i] + 67;
                } else {
                    if (session->boards[i] < FIRST_SPECIAL) {
                        frame = scene->item[i] + 36;
                    } else {
                        frame = 53;
                    }
                }
            } else {
                left = *&board_name_choice_places[session->players].x;
                y = *&board_name_choice_places[session->players].y;
                if (scene->kind[i] == SPECIAL_KIND) {
                    frame = scene->item[i] + 44;
                    x = *&board_kind_choice_places[session->players].x;
                } else {
                    x = left;
                    frame = scene->item[i] + 36;
                }
            }
            w->names[i].x = x;
            w->names[i].y = y;
            w->names[i].frame = frame;
            if (scene->state[i] == CHOOSE_BOARD) {
                if (scene->timer[i] & 1) {
                    w->names[i].glow = 0xFF;
                } else {
                    w->names[i].glow = 0;
                }
            } else {
                w->names[i].glow = 0;
            }
            if (y == -88) {
                if (session->boards[i] < FIRST_SPECIAL) {
                    DrawAdd(i + 12, 0, SheetSpriteDrawLit, &w->names[i]);
                    w->back.x = 56;
                    DrawAdd(i + 12, 0, SheetSpriteDraw, &w->back);
                } else {
                    w->back.x = 80;
                    DrawAdd(i + 12, 0, SheetSpriteDraw, &w->back);
                }
            } else {
                DrawAdd(i + 12, 0, SheetSpriteDrawLit, &w->names[i]);
            }
        }
    }
}

/*
 * @routine 80026FC8 BoardNamesEnd
 * WHAT IT DOES: Gives the names' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void BoardNamesEnd(ItemNames *w) {
    w->names[0].sheet = BlockFree(w->names[0].sheet);
}

/*
 * @routine 80026FF4 WindowMarksInit
 * WHAT IT DOES: Sets up the marks that tell the players' windows apart: the task's first run.
 * HOW: One for each player, all at the same place in their windows; a smaller set for three and four players.
 * Entry: the task. Exit: nothing.
 */
void WindowMarksInit(PlayerMarks *w) {
    void *sheet;
    s16 x;
    s16 y;
    s32 first;
    s32 i;

    sheet = LoadPacked(SHEET_PLAYERS);
    TaskSetEnd(WindowMarksEnd);
    first = 0;
    if (session->players >= 3) {
        first = 8;
    }
    x = *&window_mark_places[session->players].x;
    y = *&window_mark_places[session->players].y;
    for (i = 0; i < session->players; i++) {
        w->marks[i].x = x;
        w->marks[i].y = y;
        w->marks[i].frame = first + i;
        w->marks[i].sheet = sheet;
    }
    TaskSetStep(WindowMarksDraw);
}

/*
 * @routine 800270B8 WindowMarksDraw
 * WHAT IT DOES: Draws each player's mark in the player's window.
 * HOW: One in each view.
 * Entry: the task. Exit: nothing.
 */
void WindowMarksDraw(PlayerMarks *w) {
    s32 i;

    for (i = 0; i < session->players; i++) {
        DrawAdd(i + 12, 0, SheetSpriteDraw, &w->marks[i]);
    }
}

/*
 * @routine 8002712C WindowMarksEnd
 * WHAT IT DOES: Gives the marks' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void WindowMarksEnd(PlayerMarks *w) {
    w->marks[0].sheet = BlockFree(w->marks[0].sheet);
}

/*
 * @routine 80027158 BoardKindPictureInit
 * WHAT IT DOES: Sets up a picture for the first player's kind of board: the task's first run. Nothing is known to reach it.
 * HOW: Loads the sheet and takes the picture by the kind.
 * Entry: the task. Exit: nothing.
 */
void BoardKindPictureInit(Picture *w) {
    ChoiceScene *scene;
    void *sheet;

    scene = SceneMemory();
    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(BoardKindPictureEnd);
    w->x = -32;
    w->y = 8;
    w->frame = scene->kind[0] + 22;
    w->sheet = sheet;
    TaskSetStep(BoardKindPictureDraw);
}

/*
 * @routine 800271E4 BoardKindPictureDraw
 * WHAT IT DOES: Draws the picture of the kind while the first player chooses one.
 * HOW: Follows the kind.
 * Entry: the task. Exit: nothing.
 */
void BoardKindPictureDraw(Picture *w) {
    ChoiceScene *scene;

    scene = SceneMemory();
    if (scene->state[0] == CHOOSE_KIND) {
        w->frame = scene->kind[0] + 22;
        DrawAdd(12, 0, SheetSpriteDraw, w);
    }
}

/*
 * @routine 8002723C BoardKindPictureEnd
 * WHAT IT DOES: Gives the picture of the kind back when its task ends.
 * HOW: Frees the sheet.
 * Entry: the task. Exit: nothing.
 */
void BoardKindPictureEnd(Picture *w) {
    w->sheet = BlockFree(w->sheet);
}

/*
 * @routine 80027268 DropWindowInit
 * WHAT IT DOES: Sets up the window that comes down over a player's own: the task's first run.
 * HOW: It is made of three parts for two players and of two for others.
 * Entry: the task, with its player. Exit: nothing.
 */
void DropWindowInit(HelpWindow *w) {
    void *sheet;
    s32 count;
    s32 i;

    sheet = LoadPacked(SHEET_MARKS);
    if (session->players == 2) {
        count = 3;
    } else {
        count = 2;
    }
    for (i = 0; i < count; i++) {
        w->parts[i].sheet = sheet;
    }
    TaskSetEnd(DropWindowEnd);
    TaskSetStep(DropWindowWait);
}

/*
 * @routine 800272FC DropWindowWait
 * WHAT IT DOES: Waits until the window is called for.
 * HOW: Watches the player's state.
 * Entry: the task. Exit: nothing.
 */
void DropWindowWait(HelpWindow *w) {
    ChoiceScene *scene;

    scene = SceneMemory();
    if (scene->state[w->player] == CHOOSE_HELP_IN) {
        TaskRunStep(DropWindowPlace);
    }
}

/*
 * @routine 80027348 DropWindowPlace
 * WHAT IT DOES: Puts the parts of the window above the player's own.
 * HOW: One below the other for two players, side by side for others.
 * Entry: the task. Exit: nothing.
 */
void DropWindowPlace(HelpWindow *w) {
    s16 x;
    s16 y;
    s16 step_x;
    s16 step_y;
    s32 first;
    u8 count;
    s32 i;

    if (session->players == 2) {
        x = -88;
        y = -100;
        step_x = 0;
        step_y = 16;
        first = 39;
        count = 3;
    } else {
        x = -56;
        y = -92;
        step_x = 56;
        step_y = 0;
        first = 42;
        count = 2;
    }
    for (i = 0; i < count; i++) {
        w->parts[i].x = x + i * step_x;
        w->parts[i].y = y + i * step_y;
        w->parts[i].frame = first + i;
        w->parts[i].palette = 12;
    }
    TaskSetStep(DropWindowComeDown);
}

/*
 * @routine 80027400 DropWindowComeDown
 * WHAT IT DOES: Lets the window come down and holds it there.
 * HOW: Moves the parts while the player's state says so, and moves the state on when they are in place. When the player is through with it, it goes up again.
 * Entry: the task. Exit: nothing.
 */
void DropWindowComeDown(HelpWindow *w) {
    ChoiceScene *scene;
    s16 end;
    s32 speed;
    u8 count;
    s32 i;

    scene = SceneMemory();
    if (session->players == 2) {
        end = -20;
        speed = 20;
        count = 3;
    } else {
        end = -16;
        speed = 19;
        count = 2;
    }
    if (scene->state[w->player] != CHOOSE_HELP_IN) {
        speed = 0;
    }
    for (i = 0; i < count; i++) {
        w->parts[i].y += speed;
        DrawAdd(w->player + 12, 0, SheetSpriteDrawPalette, &w->parts[i]);
    }
    if (scene->state[w->player] == CHOOSE_HELP_IN) {
        if (w->parts[0].y == end) {
            scene->state[w->player] = CHOOSE_HELP;
        }
    } else if (scene->state[w->player] == CHOOSE_HELP_OUT) {
        TaskSetStep(DropWindowGoUp);
    }
}

/*
 * @routine 80027544 DropWindowGoUp
 * WHAT IT DOES: Lets the window go up again.
 * HOW: Moves the parts until they are out of sight, then opens the player's choice.
 * Entry: the task. Exit: nothing.
 */
void DropWindowGoUp(HelpWindow *w) {
    ChoiceScene *scene;
    s16 end;
    s32 speed;
    u8 count;
    s32 i;

    scene = SceneMemory();
    if (session->players == 2) {
        end = -100;
        count = 3;
        speed = -20;
    } else {
        end = -92;
        count = 2;
        speed = -19;
    }
    for (i = 0; i < count; i++) {
        w->parts[i].y += speed;
        DrawAdd(w->player + 12, 0, SheetSpriteDrawPalette, &w->parts[i]);
    }
    if (w->parts[0].y == end) {
        scene->state[w->player] = CHOOSE_GO;
        TaskSetStep(DropWindowWait);
    }
}

/*
 * @routine 8002764C DropWindowEnd
 * WHAT IT DOES: Gives the window's pictures back when its task ends.
 * HOW: Frees the sheet its parts share.
 * Entry: the task. Exit: nothing.
 */
void DropWindowEnd(HelpWindow *w) {
    w->parts[0].sheet = BlockFree(w->parts[0].sheet);
}

/*
 * @routine 80027678 QualityNumbersInit
 * WHAT IT DOES: Sets up the numbers for a board's three qualities: the task's first run.
 * HOW: Two pictures of digits each for one player, a line of text each for more. The first digit holds the sheet in either case, for its giving back.
 * Entry: the task, with its player. Exit: nothing.
 */
void QualityNumbersInit(QualityNumbers *w) {
    void *sheet;
    s16 step;
    s32 i;

    sheet = LettersLoad(0);
    TaskSetEnd(QualityNumbersEnd);
    step = *&quality_number_places[session->players].step;
    w->digits[0].sheet = sheet;
    for (i = 0; i < KINDS; i++) {
        if (session->players == 1) {
            w->digits[i * 2].x = *&quality_number_places[session->players].x;
            w->digits[i * 2 + 1].x = *&quality_number_places[session->players].x + 8;
            w->digits[i * 2].y = *&quality_number_places[session->players].y + i * step;
            w->digits[i * 2 + 1].y = *&quality_number_places[session->players].y + i * step;
            w->digits[i * 2].sheet = sheet;
            w->digits[i * 2 + 1].sheet = sheet;
        } else {
            w->lines[i].x = *&quality_number_places[session->players].x;
            w->lines[i].y = *&quality_number_places[session->players].y + i * step;
            w->lines[i].palette = 0;
        }
    }
    TaskSetStep(QualityNumbersDraw);
}

/*
 * @routine 800277F4 QualityNumbersDraw
 * WHAT IT DOES: Draws the numbers for the qualities of the board in the window; none while a kind is being chosen.
 * HOW: Writes each as two places, then draws the digits one by one or the text as a line.
 * Entry: the task. Exit: nothing.
 */
void QualityNumbersDraw(QualityNumbers *w) {
    ChoiceScene *scene;
    s32 board;
    s32 first;
    s32 i;
    s32 place;

    scene = SceneMemory();
    first = scene->kind[w->player] * BOARDS_IN_KIND;
    board = scene->item[w->player] + first;
    if (scene->state[w->player] != CHOOSE_KIND && scene->state[w->player] != CHOOSE_KIND_MOVED) {
        for (i = 0; i < KINDS; i++) {
            sprintf(w->text[i], "%2d", board_qualities[board * KINDS + i]);
            if (session->players == 1) {
                for (place = 0; place < 2; place++) {
                    if (w->text[i][place] != ' ') {
                        w->digits[i * 2 + place].frame = w->text[i][place] - '0';
                        DrawAdd(w->player + 8, 7, SheetSpriteDraw, &w->digits[i * 2 + place]);
                    }
                }
            } else {
                w->lines[i].text = w->text[i];
                DrawAdd(w->player + 8, 7, SmallLettersDraw, &w->lines[i]);
            }
        }
    }
}

/*
 * @routine 800279A8 QualityNumbersEnd
 * WHAT IT DOES: Gives the digits' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void QualityNumbersEnd(QualityNumbers *w) {
    w->digits[0].sheet = BlockFree(w->digits[0].sheet);
}

/*
 * @routine 800279D4 ChoiceBackgroundInit
 * WHAT IT DOES: Loads the background of the screen: the task's first run.
 * HOW: Holds its file.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBackgroundInit(Background *w) {
    w->file = LoadPacked(FILE_BACKGROUND);
    TaskSetEnd(ChoiceBackgroundEnd);
    TaskSetStep(ChoiceBackgroundSetUp);
}

/*
 * @routine 80027A28 ChoiceBackgroundSetUp
 * WHAT IT DOES: Sets the background up once its file is there.
 * HOW: Has its record filled in from the file.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBackgroundSetUp(Background *w) {
    TileMapInit(w, w->file);
    TaskSetStep(ChoiceBackgroundSlide);
}

/*
 * @routine 80027A50 ChoiceBackgroundSlide
 * WHAT IT DOES: Draws the background, sliding.
 * HOW: Moves it one to the right and down each frame, round in 1024.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBackgroundSlide(Background *w) {
    w->x++;
    w->y++;
    w->x &= 0x3FF;
    w->y &= 0x3FF;
    DrawAdd(7, 0, TileMapDraw, w);
}

/*
 * @routine 80027AAC ChoiceBackgroundEnd
 * WHAT IT DOES: Gives the background's file back when its task ends.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBackgroundEnd(Background *w) {
    w->file = BlockFree(w->file);
}

/* The mark in the middle, with how much of it is seen. */
typedef struct MiddleMark {
    /* 0x00 */ BarPicture picture;
    /* 0x14 */ u8 alpha;
} MiddleMark;

/*
 * @routine 80027AD8 MiddlePictureInit
 * WHAT IT DOES: Sets up a picture in the middle of the screen, three quarters of the size and half seen: the task's first run. Nothing is known to reach it.
 * HOW: Loads the sheet and sets the picture's record.
 * Entry: the task. Exit: nothing.
 */
void MiddlePictureInit(MiddleMark *w) {
    void *sheet;

    sheet = LoadPacked(SHEET_MARKS);
    TaskSetEnd(MiddlePictureEnd);
    w->picture.x = 0;
    w->picture.y = 0;
    w->picture.frame = 6;
    w->picture.scale_x = 0x300;
    w->picture.scale_y = 0x300;
    w->picture.width = 0;
    w->picture.height = 0xFF;
    w->picture.palette = 0;
    w->picture.turned = 0;
    w->alpha = 0x80;
    w->picture.sheet = sheet;
    TaskSetStep(MiddlePictureDraw);
}

/*
 * @routine 80027B70 MiddlePictureDraw
 * WHAT IT DOES: Draws the picture in the middle of the screen.
 * HOW: Hands its record to the drawing.
 * Entry: the task. Exit: nothing.
 */
void MiddlePictureDraw(BarPicture *w) {
    DrawAdd(12, 7, SheetSpriteDrawScaledFaded, w);
}

/*
 * @routine 80027B9C MiddlePictureEnd
 * WHAT IT DOES: Gives the picture in the middle back when its task ends.
 * HOW: Frees the sheet.
 * Entry: the task. Exit: nothing.
 */
void MiddlePictureEnd(BarPicture *w) {
    w->sheet = BlockFree(w->sheet);
}

/*
 * @routine 80027BC8 ChoiceBoardSetLight
 * WHAT IT DOES: Sets the light on a player's board to that of the player's window.
 * HOW: Dim for 1; for 0 bright with a shaded side; bright all over for any other.
 * Entry: the board's task, the player. Exit: nothing.
 */
void ChoiceBoardSetLight(ShownBoard *w, u8 player) {
    ChoiceScene *scene;

    scene = SceneMemory();
    if (scene->shade[player] == 1) {
        w->light[0] = DIM;
        w->light[1] = DIM;
        w->light[2] = DIM;
        w->dark[0] = DIM;
        w->dark[1] = DIM;
        w->dark[2] = DIM;
    } else if (scene->shade[player] == 0) {
        w->light[0] = 0xFF;
        w->light[1] = 0xFF;
        w->light[2] = 0xFF;
        w->dark[0] = 0x80;
        w->dark[1] = 0x80;
        w->dark[2] = 0x80;
    } else {
        w->light[0] = 0xFF;
        w->light[1] = 0xFF;
        w->light[2] = 0xFF;
        w->dark[0] = 0xFF;
        w->dark[1] = 0xFF;
        w->dark[2] = 0xFF;
    }
}

/*
 * @routine 80027C44 BoardFirstQuality
 * WHAT IT DOES: Tells a board's first quality.
 * HOW: Reads it from the table of three for each board.
 * Entry: the board. Exit: 1 to 10.
 */
u8 BoardFirstQuality(u8 board) {
    return board_qualities[board * KINDS];
}

/*
 * @routine 80027C60 BoardSecondQuality
 * WHAT IT DOES: Tells a board's second quality.
 * HOW: Reads it from the table of three for each board.
 * Entry: the board. Exit: 1 to 10.
 */
u8 BoardSecondQuality(u8 board) {
    return board_qualities[board * KINDS + 1];
}

/*
 * @routine 80027C7C BoardThirdQuality
 * WHAT IT DOES: Tells a board's third quality.
 * HOW: Reads it from the table of three for each board.
 * Entry: the board. Exit: 1 to 10.
 */
u8 BoardThirdQuality(u8 board) {
    return board_qualities[board * KINDS + 2];
}
