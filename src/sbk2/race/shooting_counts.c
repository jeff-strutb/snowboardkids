/* The two counts of the game of shooting snowmen: the shots left and the
 * hits. */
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
    /* 0x00 */ Sprite sign;
    /* 0x0C */ Sprite cross;
    /* 0x18 */ void *letters;
    /* 0x1C */ Player *rider;
} ShotCount;

typedef struct {
    /* 0x00 */ void *letters;
    /* 0x04 */ Sprite sign;
    /* 0x10 */ s16 blink;
    /* 0x12 */ s16 shown;
    /* 0x14 */ s16 at_goal;
} CountPanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x46];
    /* 0x5A */ u8 hits;
    /* 0x5B */ u8 pad5B[0x1B];
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[2];
    /* 0x79 */ u8 pad79;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 pad7B[2];
    /* 0x7D */ u8 time_is_up;
} RaceScene;

extern u8 number_letters_file[]; /* the numbers' file in the ROM */
extern u8 number_letters_file_end[];

int sprintf(char *to, const char *format, ...);
void SheetSpriteDraw();
void MarkTextDraw(char *text, s16 x, s16 y, s16 shade, void *letters, s16 layer, s16 order);
void *CourseThingsLoadSecondSmall(void);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void ShotCountShow(ShotCount *panel);
void ShotCountEnd(ShotCount *panel);
void HitCountShow(CountPanel *panel);
void HitCountEnd(CountPanel *panel);

/*
 * @routine 8004EA54 ShotCountInit
 * WHAT IT DOES: Starts the panel that shows how many shots are left.
 * HOW: Two pictures of one sheet, and the numbers.
 * Entry: the panel, its rider already set. Exit: nothing.
 */
void ShotCountInit(ShotCount *panel) {
    SceneMemory();
    panel->sign.sheet = CourseThingsLoadSecondSmall();
    panel->sign.frame = 2;
    panel->sign.x = -0x88;
    panel->sign.y = -0x60;
    panel->cross.sheet = panel->sign.sheet;
    panel->cross.frame = 3;
    panel->cross.x = -0x84;
    panel->cross.y = -0x54;
    panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    TaskSetEnd(ShotCountEnd);
    TaskSetStep(ShotCountShow);
}

/*
 * @routine 8004EAF0 ShotCountShow
 * WHAT IT DOES: Shows how many shots are left.
 * HOW: Writes the number and draws the two pictures.
 * Entry: the panel. Exit: nothing.
 */
void ShotCountShow(ShotCount *panel) {
    char text[16];

    sprintf(text, "%d", panel->rider->weapon_shots);
    MarkTextDraw(text, -0x70, -0x54, 0xFF, panel->letters, panel->rider->rider_number + 8, 0);
    DrawAdd(8, 0, SheetSpriteDraw, &panel->sign);
    DrawAdd(8, 0, SheetSpriteDraw, &panel->cross);
}

/*
 * @routine 8004EB90 ShotCountEnd
 * WHAT IT DOES: Ends the panel that shows how many shots are left.
 * HOW: Gives the pictures and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void ShotCountEnd(ShotCount *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004EBC8 ShotCountMake
 * WHAT IT DOES: Shows how many shots a rider has left.
 * HOW: Makes the panel's task.
 * Entry: the rider. Exit: nothing.
 */
void ShotCountMake(Player *rider) {
    ShotCount *panel;

    panel = TaskStart(ShotCountInit, 0, 1, 0xE6);
    if (panel != NULL) {
        panel->rider = rider;
    }
}

/*
 * @routine 8004EC08 HitCountInit
 * WHAT IT DOES: Starts the panel that counts the hits.
 * HOW: During the game it stands in a corner, at the goal in the middle.
 * Entry: the panel, its at_goal already set. Exit: nothing.
 */
void HitCountInit(CountPanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->shown = race->hits;
    panel->sign.sheet = CourseThingsLoadSecondSmall();
    panel->sign.frame = 1;
    if (panel->at_goal == 0) {
        panel->sign.x = 0x68;
        panel->sign.y = -0x60;
    } else {
        panel->sign.x = -0x48;
        panel->sign.y = -0x38;
    }
    panel->blink = 0;
    panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    TaskSetEnd(HitCountEnd);
    TaskSetStep(HitCountShow);
}

/*
 * @routine 8004ECA4 HitCountShow
 * WHAT IT DOES: Shows the count of hits.
 * HOW: For nine frames after a new hit the number changes its color every frame.
 * Entry: the panel. Exit: nothing.
 */
void HitCountShow(CountPanel *panel) {
    char text[16];
    RaceScene *race;

    race = SceneMemory();
    DrawAdd(8, 0, SheetSpriteDraw, &panel->sign);
    if (panel->shown != race->hits) {
        panel->blink = 9;
        panel->shown = race->hits;
    }
    if (panel->blink & 1) {
        sprintf(text, "%2d", race->hits);
    } else {
        sprintf(text, "\002%2d", race->hits);
    }
    if (panel->blink != 0) {
        panel->blink--;
    }
    MarkTextDraw(text, panel->sign.x + 0x10, panel->sign.y + 0x10, 0xFF, panel->letters, 8, 1);
}

/*
 * @routine 8004ED94 HitCountEnd
 * WHAT IT DOES: Ends the panel that counts the hits.
 * HOW: Gives the picture and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void HitCountEnd(CountPanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004EDCC HitCountMake
 * WHAT IT DOES: Shows the count of hits.
 * HOW: Makes the panel's task; the one at the goal is of another kind, so it stays when the race's panels end.
 * Entry: 0 during the game, 1 at the goal. Exit: nothing.
 */
void HitCountMake(s16 at_goal) {
    CountPanel *panel;

    if (at_goal == 0) {
        panel = TaskStart(HitCountInit, 0, 1, 0xE6);
    } else {
        panel = TaskStart(HitCountInit, 1, 1, 0xE6);
    }
    if (panel != NULL) {
        panel->at_goal = at_goal;
    }
}
