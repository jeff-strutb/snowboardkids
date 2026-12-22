/* The other things on the screen where a saved game is picked: the boards with
 * the money, the sliding arrows, the question window and its pointer. */
#include "sbk2.h"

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

/* A plain picture on the screen. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 picture;
    /* 0xA */ u8 shade;
    /* 0xB */ u8 padB;
} Picture; /* 0xC */

/* A picture that can also be made larger and turned round. */
typedef struct {
    /* 0x00 */ s16 x, y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 picture;
    /* 0x0A */ u16 scale_x;
    /* 0x0C */ u16 scale_y;
    /* 0x0E */ u16 turn;
    /* 0x10 */ u16 shade;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 color;
} ScaledSprite; /* 0x14 */

/* A line in the small letters. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ u16 color;
    /* 0x6 */ u16 shade;
    /* 0x8 */ char *text;
} SmallText; /* 0xC */

/* What the screen shows of one saved game. */
typedef struct {
    /* 0x00 */ u8 pad00[0xC];
    /* 0x0C */ s32 money;
    /* 0x10 */ u8 courses[16];
    /* 0x20 */ u8 pad20[0x3C];
} Slot; /* 0x5C */

typedef struct {
    /* 0x000 */ u8 pad000[0x938];
    /* 0x938 */ Slot slots[4];
    /* 0xAA8 */ u8 padAA8[0x14];
    /* 0xABC */ s16 slide_x;
    /* 0xABE */ s16 field_x;
    /* 0xAC0 */ s16 field_y;
    /* 0xAC2 */ s16 moved_y;
    /* 0xAC4 */ u16 frame;
    /* 0xAC6 */ u16 state;
    /* 0xAC8 */ u8 slot;       /* the one the cursor is on */
    /* 0xAC9 */ u8 padAC9[4];
    /* 0xACD */ u8 failure;
    /* 0xACE */ u8 used[4];
    /* 0xAD2 */ u8 padAD2;
    /* 0xAD3 */ u8 columns;    /* the question window's */
    /* 0xAD4 */ u8 rows;
    /* 0xAD5 */ u8 question;
    /* 0xAD6 */ u8 answer;     /* the line the pointer is on */
} SlotScene;

typedef struct {
    /* 0x00 */ ScaledSprite coins[4];
    /* 0x50 */ SmallText amounts[4];
    /* 0x80 */ char digits[4][10];
    /* 0xA8 */ u8 wait[4];
} SlotMoney;

typedef struct {
    /* 0x00 */ Picture arrows[4];
    /* 0x30 */ u8 pad30[0x18];
    /* 0x48 */ u8 right; /* on the right side, else on the left */
    /* 0x49 */ u8 wait;
} SlotArrows;

typedef struct {
    /* 0x0 */ void *paper;
    /* 0x4 */ void *letters;
    /* 0x8 */ s16 x, y;
} QuestionWindow;

typedef struct {
    /* 0x00 */ Sprite hand;
    /* 0x10 */ u8 step;
    /* 0x11 */ u8 wait;
} QuestionPointer;

/* packed pictures in the cartridge, each from its start to its end */
extern u8 coin_file[];
extern u8 coin_file_end[];
extern u8 window_marks_sheet[];
extern u8 window_marks_sheet_end[];
extern u8 designs_sheet[];
extern u8 designs_sheet_end[];
extern u8 course_marks_file[];
extern u8 course_marks_file_end[];

extern s16 slot_arrows_x[];
extern s16 slot_arrows_y[];
extern u16 slot_hand_pictures[];
extern u16 slot_window_title[];
extern u16 *slot_window_texts[]; /* three lines a question, then one for each failure */
extern u16 *slot_window_answers[];

s32 sprintf(char *to, const char *format, ...);
void SheetSpriteDraw();
void SheetSpriteDrawPalette();
void SheetSpriteDrawScaledLit();
void SheetSpriteDrawLit();
void SmallLettersDrawDark();
void LettersWrite(void *sheet, u16 *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 layer, u8 priority);
void *LettersLoad(u8 which);
void *CourseThingsLoadFirstSmall(void);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void WindowFrameDraw(void *paper, s16 x, s16 y, s16 columns, s16 rows, u8 unk5, u8 unk6, u8 unk7, u8 unk8, u8 unk9);
void DrawAdd(u16 layer, s32 priority, void (*draw)(), void *data);

void SlotMoneyDraw(SlotMoney *money);
void SlotMoneyEnd(SlotMoney *money);
void SlotWaitPictureDraw(Picture *picture);
void SlotWaitPictureEnd(Picture *picture);
void SlotSparksDraw(SlotArrows *arrows);
void SlotSparksEnd(SlotArrows *arrows);
void SlotQuestionDraw(QuestionWindow *window);
void SlotQuestionEnd(QuestionWindow *window);
void SlotPointerDraw(QuestionPointer *pointer);
void SlotPointerEnd(QuestionPointer *pointer);

/*
 * @routine 8003466C SlotMoneyInit
 * WHAT IT DOES: Starts the four slots' money: a coin and an amount each.
 * HOW: Loads the coin's pictures, drawn at a third of their size, and sets up both parts of each slot.
 * Entry: the coins and amounts. Exit: nothing.
 */
void SlotMoneyInit(SlotMoney *money) {
    void *sheet;
    s32 i;

    sheet = LoadPacked(coin_file, coin_file_end, 0x388);
    TaskSetEnd(SlotMoneyEnd);
    for (i = 0; i < 4; i++) {
        money->amounts[i].x = 24;
        money->amounts[i].y = 12;
        money->amounts[i].color = 0;
        money->amounts[i].shade = 0xFF;
        money->amounts[i].text = money->digits[i];
        money->coins[i].x = 92;
        money->coins[i].y = 16;
        money->coins[i].sheet = sheet;
        money->coins[i].picture = 0;
        money->coins[i].scale_x = 0x555;
        money->coins[i].scale_y = 0x555;
        money->coins[i].turn = 0;
        money->coins[i].shade = 0xFF;
        money->coins[i].color = 0;
        money->coins[i].flip = 0;
        money->wait[i] = 0;
    }
    TaskSetStep(SlotMoneyDraw);
}

/*
 * @routine 80034750 SlotMoneyDraw
 * WHAT IT DOES: Draws the money of every slot in use.
 * HOW: The picked slot's coin turns, a picture every second frame; a chosen slot flashes. The other
 *      slots are dim, all but the last. The picked slot's amount is left out in state 24.
 * Entry: the coins and amounts. Exit: nothing.
 */
void SlotMoneyDraw(SlotMoney *money) {
    SlotScene *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < 4; i++) {
        if (scene->used[i]) {
            if (scene->state >= 50) {
                money->amounts[i].x = 29;
                money->amounts[i].shade = 0x60;
                money->coins[i].picture = 0;
                money->coins[i].shade = 0x60;
            } else if (i == scene->slot) {
                money->amounts[i].x = 24;
                money->amounts[i].shade = 0xFF;
                money->coins[i].shade = 0xFF;
                if (scene->state < 2) {
                    money->wait[i]++;
                    if (money->wait[i] == 2) {
                        money->wait[i] = 0;
                        money->coins[i].picture++;
                        if (money->coins[i].picture >= 6) {
                            money->coins[i].picture = 0;
                        }
                    }
                } else {
                    money->coins[i].picture = 0;
                    money->coins[i].color = 0;
                    money->amounts[i].color = 0;
                    if (scene->state == 2 && (scene->frame & 1)) {
                        money->coins[i].color = 0xFF;
                        money->amounts[i].color = 0xFF;
                    }
                }
            } else {
                if (i < 3) {
                    money->amounts[i].x = 29;
                    money->amounts[i].shade = 0x60;
                    money->coins[i].picture = 0;
                    money->coins[i].shade = 0x60;
                } else {
                    money->amounts[i].x = 23;
                    money->amounts[i].shade = 0xFF;
                    money->coins[i].picture = 0;
                    money->coins[i].shade = 0xFF;
                }
                money->wait[i] = 0;
            }
            sprintf(money->digits[i], "%7d", scene->slots[i].money);
            if (scene->state != 24 || scene->slot != i) {
                DrawAdd(i + 9, 7, SmallLettersDrawDark, &money->amounts[i]);
            }
            DrawAdd(i + 9, 0, SheetSpriteDrawScaledLit, &money->coins[i]);
        }
    }
}

/*
 * @routine 8003498C SlotMoneyEnd
 * WHAT IT DOES: Ends the money.
 * HOW: Gives the coin's pictures back.
 * Entry: the coins and amounts. Exit: nothing.
 */
void SlotMoneyEnd(SlotMoney *money) {
    money->coins[0].sheet = BlockFree(money->coins[0].sheet);
}

/*
 * @routine 800349B8 SlotWaitPictureInit
 * WHAT IT DOES: Starts the picture that is up while the screen waits.
 * HOW: Loads it and puts it near the middle.
 * Entry: the picture. Exit: nothing.
 */
void SlotWaitPictureInit(Picture *picture) {
    void *sheet;

    sheet = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    TaskSetEnd(SlotWaitPictureEnd);
    picture->x = -44;
    picture->y = -20;
    picture->picture = 13;
    picture->sheet = sheet;
    TaskSetStep(SlotWaitPictureDraw);
}

/*
 * @routine 80034A30 SlotWaitPictureDraw
 * WHAT IT DOES: Draws the picture in the states that wait.
 * HOW: Those are 3, 60 and 23.
 * Entry: the picture. Exit: nothing.
 */
void SlotWaitPictureDraw(Picture *picture) {
    SlotScene *scene;

    scene = SceneMemory();
    if (scene->state == 3 || scene->state == 60 || scene->state == 23) {
        DrawAdd(8, 7, SheetSpriteDraw, picture);
    }
}

/*
 * @routine 80034A94 SlotWaitPictureEnd
 * WHAT IT DOES: Ends the picture.
 * HOW: Gives it back.
 * Entry: the picture. Exit: nothing.
 */
void SlotWaitPictureEnd(Picture *picture) {
    picture->sheet = BlockFree(picture->sheet);
}

/*
 * @routine 80034AC0 SlotSparksInit
 * WHAT IT DOES: Starts the four sparks at one side of the slot that slides in.
 * HOW: Their places go by the slide and by the slot, with a small offset each.
 * Entry: the sparks, with their side set. Exit: nothing.
 */
void SlotSparksInit(SlotArrows *arrows) {
    SlotScene *scene;
    void *sheet;
    s16 x;
    s16 y;
    s32 i;

    scene = SceneMemory();
    sheet = LoadPacked(designs_sheet, designs_sheet_end, 0x9488);
    TaskSetEnd(SlotSparksEnd);
    arrows->wait = 0;
    x = scene->slide_x - 6;
    y = scene->slot * 56 - 60;
    if (!arrows->right) {
        x *= -1;
    }
    for (i = 0; i < 4; i++) {
        arrows->arrows[i].x = x + slot_arrows_x[i];
        arrows->arrows[i].y = y + slot_arrows_y[i];
        arrows->arrows[i].picture = i % 8 + 16;
        arrows->arrows[i].shade = 18;
        arrows->arrows[i].sheet = sheet;
    }
    TaskSetStep(SlotSparksDraw);
}

/*
 * @routine 80034BD8 SlotSparksDraw
 * WHAT IT DOES: Moves the sparks along with the slide and draws them.
 * HOW: Each goes through eight pictures, one every second frame. When the slide is over they end.
 * Entry: the sparks. Exit: nothing.
 */
void SlotSparksDraw(SlotArrows *arrows) {
    SlotScene *scene;
    s16 x;
    s32 i;

    scene = SceneMemory();
    if (scene->slide_x != 0) {
        x = scene->slide_x;
        if (!arrows->right) {
            x *= -1;
        }
        arrows->wait = (arrows->wait + 1) & 1;
        for (i = 0; i < 4; i++) {
            arrows->arrows[i].x = x + slot_arrows_x[i];
            if (arrows->wait == 0) {
                arrows->arrows[i].picture++;
                if (arrows->arrows[i].picture >= 24) {
                    arrows->arrows[i].picture = 16;
                }
            }
            DrawAdd(8, 0, SheetSpriteDrawPalette, &arrows->arrows[i]);
        }
    } else {
        TaskEnd();
    }
}

/*
 * @routine 80034CD0 SlotSparksEnd
 * WHAT IT DOES: Ends the sparks.
 * HOW: Gives their pictures back.
 * Entry: the sparks. Exit: nothing.
 */
void SlotSparksEnd(SlotArrows *arrows) {
    arrows->arrows[0].sheet = BlockFree(arrows->arrows[0].sheet);
}

/*
 * @routine 80034CFC SlotQuestionInit
 * WHAT IT DOES: Starts the window for questions and failures.
 * HOW: Loads the window's paper and the letters.
 * Entry: the window. Exit: nothing.
 */
void SlotQuestionInit(QuestionWindow *window) {
    SceneMemory();
    window->paper = CourseThingsLoadFirstSmall();
    window->letters = LettersLoad(1);
    TaskSetEnd(SlotQuestionEnd);
    window->x = 0;
    window->y = 0;
    TaskSetStep(SlotQuestionDraw);
}

/*
 * @routine 80034D58 SlotQuestionDraw
 * WHAT IT DOES: Draws the window and what it says from state 50 on.
 * HOW: The window opens from the middle with the scene's rows and columns. Questions 0 to 7 have a
 *      heading and two or three answers, question 10 two answers without one, and the numbers between
 *      say what went wrong. The answer pointed at is bright and flashes in state 52.
 * Entry: the window. Exit: nothing.
 */
void SlotQuestionDraw(QuestionWindow *window) {
    SlotScene *scene;
    s32 count;
    s32 shade;
    s32 palette;
    s16 x;
    s32 i;

    scene = SceneMemory();
    if (scene->state >= 50) {
        if (scene->question == 10) {
            window->x = -(scene->rows * 24);
        } else {
            window->x = -(scene->rows * 16);
        }
        window->y = -(scene->rows * 8);
        WindowFrameDraw(window->paper, window->x, window->y, scene->columns, scene->rows, 0, 0x60, 0xB0, 8, 0);
        if (scene->state >= 51 && scene->state <= 54) {
            if (scene->question < 8) {
                LettersWrite(window->letters, slot_window_title, -36, -48, 0xFF, 0xFF, 5, 8, 7);
                count = scene->question != 2 ? 3 : 2;
                for (i = 0; i < count; i++) {
                    palette = 5;
                    if (scene->answer == i) {
                        shade = 0xFF;
                        if (scene->state == 52) {
                            palette = (scene->frame & 1) ? 0xFF : 5;
                        }
                    } else {
                        shade = 0x60;
                    }
                    LettersWrite(window->letters, slot_window_texts[scene->question * 3 + i], -64, i * 24 - 16, shade,
                                  0xFF, palette, 8, 7);
                }
            } else if (scene->question == 10) {
                for (i = 0; i < 2; i++) {
                    palette = 5;
                    if (scene->answer == i) {
                        shade = 0xFF;
                        if (scene->state == 52) {
                            palette = (scene->frame & 1) ? 0xFF : 5;
                        }
                    } else {
                        shade = 0x60;
                    }
                    LettersWrite(window->letters, slot_window_answers[i], -64, i * 24 - 16, shade, 0xFF, palette, 8, 7);
                }
            } else {
                x = scene->failure != 98 ? -88 : -96;
                LettersWrite(window->letters, slot_window_texts[scene->question], x, -32, 0xFF, 0xFF, 5, 8, 7);
            }
        }
    }
}

/*
 * @routine 80035074 SlotQuestionEnd
 * WHAT IT DOES: Ends the window.
 * HOW: Gives the paper and the letters back.
 * Entry: the window. Exit: nothing.
 */
void SlotQuestionEnd(QuestionWindow *window) {
    window->paper = BlockFree(window->paper);
    window->letters = BlockFree(window->letters);
}

/*
 * @routine 800350AC SlotPointerInit
 * WHAT IT DOES: Starts the pointer beside the window's answers.
 * HOW: Loads the screen's pictures and sets it up.
 * Entry: the pointer. Exit: nothing.
 */
void SlotPointerInit(QuestionPointer *pointer) {
    void *sheet;

    sheet = LoadPacked(course_marks_file, course_marks_file_end, 0x2278);
    TaskSetEnd(SlotPointerEnd);
    pointer->hand.x = -82;
    pointer->hand.y = -20;
    pointer->hand.picture = 10;
    pointer->step = 0;
    pointer->wait = 0;
    pointer->hand.sheet = sheet;
    pointer->hand.shade = 0xFF;
    pointer->hand.color = 0;
    pointer->hand.flip = 0;
    TaskSetStep(SlotPointerDraw);
}

/*
 * @routine 8003513C SlotPointerDraw
 * WHAT IT DOES: Draws the pointer at the answer in states 51 and 52.
 * HOW: In state 51 it changes its picture every fourth frame, in state 52 it flashes.
 * Entry: the pointer. Exit: nothing.
 */
void SlotPointerDraw(QuestionPointer *pointer) {
    SlotScene *scene;

    scene = SceneMemory();
    if (scene->state >= 51 && scene->state <= 52) {
        pointer->hand.y = scene->answer * 24 - 20;
        if (scene->state == 52) {
            if (scene->frame & 1) {
                pointer->hand.color = 0xFF;
            } else {
                pointer->hand.color = 0;
            }
        } else {
            pointer->hand.color = 0;
        }
        DrawAdd(8, 1, SheetSpriteDrawLit, &pointer->hand);
        if (scene->state == 51) {
            pointer->wait = (pointer->wait + 1) & 3;
            if (pointer->wait == 0) {
                pointer->step = (pointer->step + 1) & 3;
                pointer->hand.picture = slot_hand_pictures[pointer->step];
            }
            return;
        }
    }
    pointer->wait = 0;
    pointer->step = 0;
    pointer->hand.picture = 10;
}

/*
 * @routine 80035234 SlotPointerEnd
 * WHAT IT DOES: Ends the pointer.
 * HOW: Gives the pictures back.
 * Entry: the pointer. Exit: nothing.
 */
void SlotPointerEnd(QuestionPointer *pointer) {
    pointer->hand.sheet = BlockFree(pointer->hand.sheet);
}
