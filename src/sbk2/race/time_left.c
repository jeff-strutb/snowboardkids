/* The time that runs down in the games of shooting and of tricks. */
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
    /* 0x0C */ void *letters;
    /* 0x10 */ s16 left; /* frames, thirty a second */
} TimePanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x46];
    /* 0x5A */ u8 hits;
    /* 0x5B */ u8 pad5B[0x1B];
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[2];
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 pad7B[2];
    /* 0x7D */ u8 time_is_up;
} RaceScene;

enum { MODE_TRICKS = 6 };
enum { AT_THE_GOAL = 0x80000 };

extern u8 number_letters_file[]; /* the numbers' file in the ROM */
extern u8 number_letters_file_end[];

int sprintf(char *to, const char *format, ...);
void SheetSpriteDraw();
void MarkTextDraw(char *text, s16 x, s16 y, s16 shade, void *letters, s16 layer, s16 order);
void *CourseThingsLoadLargeFile(void);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void TimeLeftRun(TimePanel *panel);
void TimeLeftEnd(TimePanel *panel);

/*
 * @routine 8004EE24 TimeLeftInit
 * WHAT IT DOES: Starts the panel with the time that runs down.
 * HOW: 90 seconds for tricks, 150 for shooting.
 * Entry: the panel. Exit: nothing.
 */
void TimeLeftInit(TimePanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    if (race->mode == MODE_TRICKS) {
        panel->left = 90 * 30;
    } else {
        panel->left = 150 * 30;
    }
    panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    panel->sign.sheet = CourseThingsLoadLargeFile();
    panel->sign.frame = 35;
    panel->sign.x = 0x68;
    panel->sign.y = 0x48;
    TaskSetEnd(TimeLeftEnd);
    TaskSetStep(TimeLeftRun);
}

/*
 * @routine 8004EEB4 TimeLeftRun
 * WHAT IT DOES: Runs the time down and shows it as minutes, seconds and hundredths.
 * HOW: It stands still while the race is paused or the rider is over the goal. The last thirty seconds have another color. At nothing it marks the scene.
 * Entry: the panel. Exit: nothing.
 */
void TimeLeftRun(TimePanel *panel) {
    char text[16];
    RaceScene *race;
    s32 minutes;
    s32 seconds;
    s32 hundredths;
    s32 rest;

    race = SceneMemory();
    if (race->waiting == 0 && race->paused == 0 && !(race->riders->rider_flags & AT_THE_GOAL) && panel->left != 0) {
        panel->left--;
        if (panel->left == 0) {
            race->time_is_up = 1;
        }
    }
    minutes = panel->left / 1800;
    rest = panel->left - minutes * 1800;
    seconds = rest / 30;
    hundredths = (rest - seconds * 30) * 100 / 30;
    if (panel->left < 900) {
        sprintf(text, "\001%2.2d'%2.2d\"%2.2d", minutes, seconds, hundredths);
    } else {
        sprintf(text, "\003%2.2d'%2.2d\"%2.2d", minutes, seconds, hundredths);
    }
    DrawAdd(8, 0, SheetSpriteDraw, panel);
    MarkTextDraw(text, 0x48, 0x50, 0xFF, panel->letters, 8, 0);
}

/*
 * @routine 8004F04C TimeLeftEnd
 * WHAT IT DOES: Ends the panel with the time that runs down.
 * HOW: Gives its picture and the numbers back.
 * Entry: the panel. Exit: nothing.
 */
void TimeLeftEnd(TimePanel *panel) {
    panel->sign.sheet = BlockFree(panel->sign.sheet);
    panel->letters = BlockFree(panel->letters);
}
