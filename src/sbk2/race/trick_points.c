/* The panel with the points altogether in the game of tricks, and the sign in
 * the corner that three of the special games have. */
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
    /* 0x00 */ void *letters;
    /* 0x04 */ Sprite sign;
    /* 0x10 */ s16 blink;
    /* 0x12 */ s16 shown;
    /* 0x14 */ s16 at_goal;
} PointPanel;

typedef struct {
    /* 0x00 */ Sprite under;
    /* 0x0C */ Sprite over;
} CornerSign;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x66];
    /* 0x7A */ u8 mode;
} RaceScene;

enum { MODE_CLOCK = 4, MODE_SHOOTING = 5, MODE_TRICKS = 6 };

extern u8 number_letters_file[]; /* the numbers' file in the ROM */
extern u8 number_letters_file_end[];

int sprintf(void *to, const char *format, ...);
void SheetSpriteDraw();
void MarkTextDraw(void *text, s16 x, s16 y, s16 shade, void *letters, s16 layer, s16 order);
void *CourseThingsLoadSecondSmall(void);
void *CourseThingsLoadThirdSmall(void);
void *CourseThingsLoadFourthSmall(void);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void TrickPointsShow(PointPanel *panel);
void TrickPointsEnd(PointPanel *panel);
void CornerSignShow(CornerSign *sign);
void CornerSignEnd(CornerSign *sign);

/*
 * @routine 8004FD30 TrickPointsInit
 * WHAT IT DOES: Starts the panel with the points altogether.
 * HOW: During the game it stands at the top, at the goal in the middle.
 * Entry: the panel, its at_goal already set. Exit: nothing.
 */
void TrickPointsInit(PointPanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->shown = race->riders->points;
    panel->sign.sheet = CourseThingsLoadFourthSmall();
    panel->sign.frame = 3;
    if (panel->at_goal == 0) {
        panel->sign.x = -0x10;
        panel->sign.y = -0x60;
    } else {
        panel->sign.x = -0x48;
        panel->sign.y = -0x30;
    }
    panel->blink = 0;
    panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    TaskSetEnd(TrickPointsEnd);
    TaskSetStep(TrickPointsShow);
}

/*
 * @routine 8004FDD0 TrickPointsShow
 * WHAT IT DOES: Shows the points altogether.
 * HOW: For nine frames after new points the number changes its color every frame. It is put in the middle; the character that gives the color is not counted.
 * Entry: the panel. Exit: nothing.
 */
void TrickPointsShow(PointPanel *panel) {
    u8 text[16];
    RaceScene *race;
    u8 *letter;
    s32 length;
    s32 x;

    race = SceneMemory();
    DrawAdd(8, 0, SheetSpriteDraw, &panel->sign);
    if (panel->shown != race->riders->points) {
        panel->blink = 9;
        panel->shown = race->riders->points;
    }
    if (panel->blink & 1) {
        sprintf(text, "%d", race->riders->points);
        length = 0;
        for (letter = text; *letter != 0; letter++) {
            length++;
        }
    } else {
        sprintf(text, "\002%d", race->riders->points);
        length = 0;
        for (letter = text; *letter != 0; letter++) {
            length++;
        }
        length--;
    }
    if (panel->blink != 0) {
        panel->blink--;
    }
    x = panel->sign.x + 0x10;
    x = x - (length << 2);
    MarkTextDraw(text, x, panel->sign.y + 8, 0xFF, panel->letters, 8, 1);
}

/*
 * @routine 8004FF28 TrickPointsEnd
 * WHAT IT DOES: Ends the panel with the points altogether.
 * HOW: Gives the picture and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void TrickPointsEnd(PointPanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004FF60 TrickPointsMake
 * WHAT IT DOES: Shows the points altogether.
 * HOW: Makes the panel's task; the one at the goal is of another kind, so it stays when the race's panels end.
 * Entry: 0 during the game, 1 at the goal. Exit: nothing.
 */
void TrickPointsMake(s16 at_goal) {
    PointPanel *panel;

    if (at_goal == 0) {
        panel = TaskStart(TrickPointsInit, 0, 1, 0xE6);
    } else {
        panel = TaskStart(TrickPointsInit, 1, 1, 0xE6);
    }
    if (panel != NULL) {
        panel->at_goal = at_goal;
    }
}

/*
 * @routine 8004FFB8 CornerSignInit
 * WHAT IT DOES: Starts the sign in the corner of the special games.
 * HOW: Each of the three games has its own sheet; the sign is two pictures at one place.
 * Entry: the sign. Exit: nothing.
 */
void CornerSignInit(CornerSign *sign) {
    RaceScene *race;

    race = SceneMemory();
    switch (race->mode) {
    case MODE_CLOCK:
        sign->under.sheet = CourseThingsLoadThirdSmall();
        sign->under.frame = 0;
        sign->over.frame = 1;
        break;
    case MODE_SHOOTING:
        sign->under.sheet = CourseThingsLoadSecondSmall();
        sign->under.frame = 4;
        sign->over.frame = 5;
        break;
    case MODE_TRICKS:
        sign->under.sheet = CourseThingsLoadFourthSmall();
        sign->under.frame = 0;
        sign->over.frame = 1;
        break;
    }
    sign->under.x = -0x88;
    sign->under.y = 0x40;
    sign->over.x = -0x88;
    sign->over.y = 0x40;
    sign->over.sheet = sign->under.sheet;
    TaskRunStep(CornerSignShow);
    TaskSetEnd(CornerSignEnd);
}

/*
 * @routine 80050098 CornerSignShow
 * WHAT IT DOES: Draws the sign in the corner.
 * HOW: Asks for both pictures.
 * Entry: the sign. Exit: nothing.
 */
void CornerSignShow(CornerSign *sign) {
    DrawAdd(8, 0, SheetSpriteDraw, &sign->over);
    DrawAdd(8, 0, SheetSpriteDraw, &sign->under);
}

/*
 * @routine 800500F0 CornerSignEnd
 * WHAT IT DOES: Ends the sign in the corner.
 * HOW: Gives its sheet back.
 * Entry: the sign. Exit: nothing.
 */
void CornerSignEnd(CornerSign *sign) {
    sign->under.sheet = BlockFree(sign->under.sheet);
}
