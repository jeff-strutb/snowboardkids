/* What comes over the screen once the game is won: a sign that unfolds, and
 * the panel with the bonus. */
#include "sbk2.h"

/* A picture on the screen. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 shade;
    /* 0xB */ u8 padB;
} Sprite; /* 0xC */

typedef struct {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ s16 wait;
} UnfoldingSign;

/* A panel that comes up: a picture that can be seen through, and a number. */
typedef struct {
    /* 0x00 */ s16 x, y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ s16 pad0A;
    /* 0x0C */ u8 flip;
    /* 0x0D */ u8 palette;
    /* 0x0E */ u8 alpha;
    /* 0x0F */ u8 pad0F;
    /* 0x10 */ void *letters;
    /* 0x14 */ s32 seen; /* how much of it is seen, up to 0xFF */
} BonusPanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x46];
    /* 0x5A */ u8 hits;
    /* 0x5B */ u8 pad5B[0x1F];
    /* 0x7A */ u8 mode;
} RaceScene;

enum { MODE_CLOCK = 4, MODE_TRICKS = 6 };

extern u8 number_letters_file[]; /* the numbers' file in the ROM */
extern u8 number_letters_file_end[];

int sprintf(void *to, const char *format, ...);
void SheetSpriteDraw();
void SheetSpriteDrawFaded();
void MarkTextDraw(void *text, s16 x, s16 y, s16 shade, void *letters, s16 layer, s16 order);
void PrizePanelClear(BonusPanel *panel);
void CoinTotalInit();
void *CourseThingsLoadLargeFile(void);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void UnfoldingSignShow(UnfoldingSign *sign);
void UnfoldingSignEnd(UnfoldingSign *sign);
void BonusPanelShow(BonusPanel *panel);
void BonusPanelEnd(BonusPanel *panel);

/*
 * @routine 8004F084 UnfoldingSignWait
 * WHAT IT DOES: Waits, then starts the sign that unfolds.
 * HOW: Counts the frames down and loads the picture at nothing.
 * Entry: the sign, its wait already set. Exit: nothing.
 */
void UnfoldingSignWait(UnfoldingSign *sign) {
    if (sign->wait == 0) {
        sign->sprite.sheet = CourseThingsLoadLargeFile();
        sign->sprite.frame = 30;
        sign->sprite.x = -0x48;
        sign->sprite.y = -0x10;
        sign->wait = 1;
        TaskSetEnd(UnfoldingSignEnd);
        TaskSetStep(UnfoldingSignShow);
    } else {
        sign->wait--;
    }
}

/*
 * @routine 8004F104 UnfoldingSignShow
 * WHAT IT DOES: Shows the sign as it unfolds.
 * HOW: A new picture every other frame until the fifth, which stays.
 * Entry: the sign. Exit: nothing.
 */
void UnfoldingSignShow(UnfoldingSign *sign) {
    if (sign->wait == 0) {
        sign->wait = 1;
        if (sign->sprite.frame != 34) {
            sign->sprite.frame++;
        }
    } else {
        sign->wait--;
    }
    DrawAdd(8, 0, SheetSpriteDraw, sign);
}

/*
 * @routine 8004F168 UnfoldingSignEnd
 * WHAT IT DOES: Ends the sign that unfolds.
 * HOW: Gives its pictures back.
 * Entry: the sign. Exit: nothing.
 */
void UnfoldingSignEnd(UnfoldingSign *sign) {
    sign->sprite.sheet = BlockFree(sign->sprite.sheet);
}

/*
 * @routine 8004F194 UnfoldingSignMake
 * WHAT IT DOES: Shows the sign that unfolds after some frames.
 * HOW: Makes its task.
 * Entry: how many frames to wait. Exit: nothing.
 */
void UnfoldingSignMake(s32 wait) {
    UnfoldingSign *sign;

    sign = TaskStart(UnfoldingSignWait, 1, 1, 0xE6);
    if (sign != NULL) {
        sign->wait = wait;
    }
}

/*
 * @routine 8004F1D4 BonusPanelInit
 * WHAT IT DOES: Starts the panel with the bonus.
 * HOW: Like the panel with the coins won; it stands higher in the race against the clock.
 * Entry: the panel. Exit: nothing.
 */
void BonusPanelInit(BonusPanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->seen = 0;
    panel->sheet = CourseThingsLoadLargeFile();
    PrizePanelClear(panel);
    panel->frame = 36;
    panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    if (race->mode == MODE_CLOCK) {
        panel->x = 12;
        panel->y = -0x3C;
    } else {
        panel->x = 12;
        panel->y = -0x20;
    }
    TaskSetEnd(BonusPanelEnd);
    TaskSetStep(BonusPanelShow);
}

/*
 * @routine 8004F27C BonusPanelShow
 * WHAT IT DOES: Shows the bonus, and brings the panel with the coins there are now when it is up.
 * HOW: Against the clock it is 5000; for tricks 5000 from 300 points on; for shooting 10000 when all twenty are hit, and 20000 when ten shots are left as well. The number is put in the middle.
 * Entry: the panel. Exit: nothing.
 */
void BonusPanelShow(BonusPanel *panel) {
    u8 text[24];
    RaceScene *race;
    s32 number; /* the bonus, then how many letters it has */
    u8 *letter;
    s32 x;
    s32 y;

    race = SceneMemory();
    if (panel->seen != 0xFF) {
        panel->seen += 0x10;
        if (panel->seen >= 0x100) {
            panel->seen = 0xFF;
            TaskStart(CoinTotalInit, 1, 0, 0xE6);
        }
    }
    panel->alpha = panel->seen;
    DrawAdd(8, 6, SheetSpriteDrawFaded, panel);
    number = 0;
    switch (race->mode) {
    case MODE_CLOCK:
        number = 5000;
        break;
    case MODE_TRICKS:
        if (race->riders->points >= 300) {
            number = 5000;
        }
        break;
    default:
        if (race->hits == 20) {
            if (race->riders->weapon_shots == 10) {
                number = 20000;
            } else {
                number = 10000;
            }
        }
        break;
    }
    sprintf(text, "\002%dG", number);
    number = 0;
    for (letter = text + 1; *letter != 0; letter++) {
        number++;
    }
    y = panel->y + 0x14;
    x = panel->x + ((0x50 - number * 8) >> 1);
    MarkTextDraw(text, x, y, panel->seen, panel->letters, 8, 6);
}

/*
 * @routine 8004F3EC BonusPanelEnd
 * WHAT IT DOES: Ends the panel with the bonus.
 * HOW: Gives its picture and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void BonusPanelEnd(BonusPanel *panel) {
    panel->sheet = BlockFree(panel->sheet);
    panel->letters = BlockFree(panel->letters);
}
