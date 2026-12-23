/* The other things on the screen where a saved game is picked: the boards with
 * the money, the sliding arrows, the question window and its pointer. */
#include "sbk2.h"
#include "menu.h"

typedef struct SlotMoney {
    /* 0x00 */ ScaledSprite coins[4];
    /* 0x50 */ Label amounts[4];
    /* 0x80 */ char digits[4][10];
    /* 0xA8 */ u8 wait[4];
} SlotMoney;
TASK_FITS(SlotMoney);

TASK_FITS(SlotArrows);

typedef struct QuestionWindow {
    /* 0x0 */ const SpriteSheet *paper;
    /* 0x4 */ const SpriteSheet *letters;
    /* 0x8 */ s16 x, y;
} QuestionWindow;
TASK_FITS(QuestionWindow);

typedef struct QuestionPointer {
    /* 0x00 */ LitSprite hand;
    /* 0x10 */ u8 step;
    /* 0x11 */ u8 wait;
} QuestionPointer;
TASK_FITS(QuestionPointer);

enum { QUESTIONS_WITH_TITLE = 8, QUESTION_AGAIN = 10, WINDOW_TEXTS = 10 };
enum { TAP_A = 0x8000, WAIT_WIDTH = 88, WAIT_HEIGHT = 40, ANSWER_WIDTH = 192, ANSWER_HEIGHT = 24 };

extern s16 slot_arrows_x[];
extern s16 slot_arrows_y[];
extern u16 slot_hand_pictures[4];
extern const u16 slot_window_title[];
extern const u16 *slot_window_texts[WINDOW_TEXTS]; /* three lines a question, then one for each failure */
extern const u16 *slot_window_answers[2];
extern const u16 *slot_row_texts[15];

/* A line of a question. Question 6, which comes when nothing could be written, has none of its own: its lines
 * are texts of the rows, which stand behind the window's texts and the two answers on the cartridge. */
static const u16 *QuestionLine(s32 number) {
    if (number < WINDOW_TEXTS) {
        return slot_window_texts[number];
    }
    return slot_row_texts[number - WINDOW_TEXTS - 2];
}

/* The window is up: names an answer, which the cursor goes to with up and down. */
static void AnswerTap(SaveSlots *scene, s32 answer) {
    if (scene->state == SLOTS_WINDOW) {
        if (TapRow(8, -ANSWER_WIDTH / 2, answer * ANSWER_HEIGHT - 20, ANSWER_WIDTH, ANSWER_HEIGHT, answer, scene->choice, TAP_A)) {
            scene->choice = answer;
        }
    }
}

/* Whether B leads back, now or as soon as what moves has come to rest: not while it speaks of the Rumble Pak,
 * reads or writes. */
static s32 SlotsTakeB(const SaveSlots *scene) {
    switch (scene->state) {
    case SLOTS_NAME_START:
    case SLOTS_NAME_RISE:
    case SLOTS_NAME_WAIT:
    case SLOTS_NAME_SHOW:
    case SLOTS_NAME_TAKEN:
    case SLOTS_NAME_BACK:
    case SLOTS_NAME_AGAIN:
    case SLOTS_LEAVE:
    case SLOTS_WRITE:
    case SLOTS_WRITING:
    case SLOTS_WRITTEN:
    case SLOTS_COPY:
    case SLOTS_READ:
    case SLOTS_READING:
    case SLOTS_WINDOW_NOTE:
    case SLOTS_NO_MEMORY:
        return FALSE;
    }
    return TRUE;
}

/*
 * @routine 8003466C SlotMoneyInit
 * WHAT IT DOES: Starts the four slots' money: a coin and an amount each.
 * HOW: Loads the coin's pictures, drawn at a third of their size, and sets up both parts of each slot.
 * Entry: the coins and amounts. Exit: nothing.
 */
void SlotMoneyInit(SlotMoney *money) {
    const SpriteSheet *sheet;
    s32 i;

    sheet = LoadPacked(FILE_COIN_PICTURE);
    TaskSetEnd(SlotMoneyEnd);
    for (i = 0; i < 4; i++) {
        money->amounts[i].x = 24;
        money->amounts[i].y = 12;
        money->amounts[i].palette = 0;
        money->amounts[i].bright = 0xFF;
        money->amounts[i].text = money->digits[i];
        money->coins[i].x = 92;
        money->coins[i].y = 16;
        money->coins[i].sheet = sheet;
        money->coins[i].frame = 0;
        money->coins[i].scale_x = 0x555;
        money->coins[i].scale_y = 0x555;
        money->coins[i].turn = 0;
        money->coins[i].bright = 0xFF;
        money->coins[i].palette = 0;
        money->coins[i].flip = 0;
        money->wait[i] = 0;
    }
    TaskSetStep(SlotMoneyDraw);
}

/*
 * @routine 80034750 SlotMoneyDraw
 * WHAT IT DOES: Draws the money of every slot in use.
 * HOW: The picked slot's coin turns, a picture every second step; a chosen slot flashes. The other
 *      slots are dim, all but the last. The picked slot's amount is left out in state SLOTS_COPY.
 * Entry: the coins and amounts. Exit: nothing.
 */
void SlotMoneyDraw(SlotMoney *money) {
    SaveSlots *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < 4; i++) {
        if (scene->used[i]) {
            if (scene->state >= SLOTS_WINDOW_OPEN) {
                money->amounts[i].x = 29;
                money->amounts[i].bright = 0x60;
                money->coins[i].frame = 0;
                money->coins[i].bright = 0x60;
            } else if (i == scene->slot) {
                money->amounts[i].x = 24;
                money->amounts[i].bright = 0xFF;
                money->coins[i].bright = 0xFF;
                if (scene->state < SLOTS_CHOSEN) {
                    money->wait[i] += TickWhole();
                    if (money->wait[i] == 2) {
                        money->wait[i] = 0;
                        money->coins[i].frame++;
                        if (money->coins[i].frame >= 6) {
                            money->coins[i].frame = 0;
                        }
                    }
                } else {
                    money->coins[i].frame = 0;
                    money->coins[i].palette = 0;
                    money->amounts[i].palette = 0;
                    if (scene->state == SLOTS_CHOSEN && (scene->timer & 1)) {
                        money->coins[i].palette = 0xFF;
                        money->amounts[i].palette = 0xFF;
                    }
                }
            } else {
                if (i < 3) {
                    money->amounts[i].x = 29;
                    money->amounts[i].bright = 0x60;
                    money->coins[i].frame = 0;
                    money->coins[i].bright = 0x60;
                } else {
                    money->amounts[i].x = 23;
                    money->amounts[i].bright = 0xFF;
                    money->coins[i].frame = 0;
                    money->coins[i].bright = 0xFF;
                }
                money->wait[i] = 0;
            }
            money->amounts[i].x += scene->shift[i];
            money->coins[i].x = 92 + scene->shift[i];
            sprintf(money->digits[i], "%7d", scene->slots[i].money);
            if (scene->state != SLOTS_COPY || scene->slot != i) {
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
void SlotWaitPictureInit(Sprite *picture) {
    const SpriteSheet *sheet;

    sheet = LoadPacked(FILE_WINDOW_MARKS);
    TaskSetEnd(SlotWaitPictureEnd);
    picture->x = -44;
    picture->y = -20;
    picture->frame = 13;
    picture->sheet = sheet;
    TaskSetStep(SlotWaitPictureDraw);
}

/*
 * @routine 80034A30 SlotWaitPictureDraw
 * WHAT IT DOES: Draws the picture in the states that wait.
 * HOW: Those are SLOTS_ASK, SLOTS_CONFIRM and SLOTS_GO_ON.
 * Entry: the picture. Exit: nothing.
 */
void SlotWaitPictureDraw(Sprite *picture) {
    SaveSlots *scene;

    scene = SceneMemory();
    if (scene->state == SLOTS_ASK || scene->state == SLOTS_CONFIRM || scene->state == SLOTS_GO_ON) {
        DrawAdd(8, 7, SheetSpriteDraw, picture);
        TapButton(8, picture->x, picture->y, WAIT_WIDTH, WAIT_HEIGHT, TAP_A);
    }
    if (!SlotsTakeB(scene)) {
        MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    }
}

/*
 * @routine 80034A94 SlotWaitPictureEnd
 * WHAT IT DOES: Ends the picture.
 * HOW: Gives it back.
 * Entry: the picture. Exit: nothing.
 */
void SlotWaitPictureEnd(Sprite *picture) {
    picture->sheet = BlockFree(picture->sheet);
}

/*
 * @routine 80034AC0 SlotSparksInit
 * WHAT IT DOES: Starts the four sparks at one side of the slot that slides in.
 * HOW: Their places go by the slide and by the slot, with a small offset each.
 * Entry: the sparks, with their side set. Exit: nothing.
 */
void SlotSparksInit(SlotArrows *arrows) {
    SaveSlots *scene;
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s32 i;

    scene = SceneMemory();
    sheet = LoadPacked(FILE_DESIGN_PICTURES);
    TaskSetEnd(SlotSparksEnd);
    arrows->wait = 0;
    x = scene->slide - 6;
    y = scene->slot * 56 - 60;
    if (!arrows->right) {
        x *= -1;
    }
    for (i = 0; i < 4; i++) {
        arrows->arrows[i].x = x + slot_arrows_x[i];
        arrows->arrows[i].y = y + slot_arrows_y[i];
        arrows->arrows[i].frame = i % 8 + 16;
        arrows->arrows[i].palette = 18;
        arrows->arrows[i].sheet = sheet;
    }
    TaskSetStep(SlotSparksDraw);
}

/*
 * @routine 80034BD8 SlotSparksDraw
 * WHAT IT DOES: Moves the sparks along with the slide and draws them.
 * HOW: Each goes through eight pictures, one every second step. When the slide is over they end.
 * Entry: the sparks. Exit: nothing.
 */
void SlotSparksDraw(SlotArrows *arrows) {
    SaveSlots *scene;
    s16 x;
    s32 i;

    scene = SceneMemory();
    if (scene->slide != 0) {
        x = scene->slide;
        if (!arrows->right) {
            x *= -1;
        }
        if (TickWhole()) {
            arrows->wait = (arrows->wait + 1) & 1;
        }
        for (i = 0; i < 4; i++) {
            arrows->arrows[i].x = x + slot_arrows_x[i];
            if (TickWhole() && arrows->wait == 0) {
                arrows->arrows[i].frame++;
                if (arrows->arrows[i].frame >= 24) {
                    arrows->arrows[i].frame = 16;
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
 * WHAT IT DOES: Draws the window and what it says while one is up.
 * HOW: The window opens from the middle with the scene's step and size. Questions 0 to 7 have a
 *      heading and two or three answers, question 10 two answers without one, and the numbers between
 *      say what went wrong. The answer pointed at is bright and flashes once it is chosen.
 * Entry: the window. Exit: nothing.
 */
void SlotQuestionDraw(QuestionWindow *window) {
    SaveSlots *scene;
    s32 count;
    s32 shade;
    s32 palette;
    s16 x;
    s32 i;

    scene = SceneMemory();
    if (scene->state >= SLOTS_WINDOW_OPEN) {
        MenuRoomBegin(MENU_QUESTION);
        if (scene->window == QUESTION_AGAIN) {
            window->x = -(scene->window_step * 24);
        } else {
            window->x = -(scene->window_step * 16);
        }
        window->y = -(scene->window_step * 8);
        WindowFrameDraw(window->paper, window->x, window->y, scene->window_size, scene->window_step, 0, 0x60, 0xB0, 8, 0);
        if (scene->state >= SLOTS_WINDOW && scene->state <= SLOTS_NO_MEMORY) {
            if (scene->window < QUESTIONS_WITH_TITLE) {
                LettersWrite(window->letters, slot_window_title, -36, -48, 0xFF, 0xFF, 5, 8, 7);
                count = scene->window != 2 ? 3 : 2;
                for (i = 0; i < count; i++) {
                    palette = 5;
                    if (scene->choice == i) {
                        shade = 0xFF;
                        if (scene->state == SLOTS_WINDOW_CHOSEN) {
                            palette = (scene->timer & 1) ? 0xFF : 5;
                        }
                    } else {
                        shade = 0x60;
                    }
                    LettersWrite(window->letters, QuestionLine(scene->window * 3 + i), -64, i * 24 - 16, shade,
                                  0xFF, palette, 8, 7);
                    AnswerTap(scene, i);
                }
            } else if (scene->window == QUESTION_AGAIN) {
                for (i = 0; i < 2; i++) {
                    palette = 5;
                    if (scene->choice == i) {
                        shade = 0xFF;
                        if (scene->state == SLOTS_WINDOW_CHOSEN) {
                            palette = (scene->timer & 1) ? 0xFF : 5;
                        }
                    } else {
                        shade = 0x60;
                    }
                    LettersWrite(window->letters, slot_window_answers[i], -64, i * 24 - 16, shade, 0xFF, palette, 8, 7);
                    AnswerTap(scene, i);
                }
            } else {
                x = scene->tries != SLOTS_SAVE_FAILED ? -88 : -96;
                LettersWrite(window->letters, slot_window_texts[scene->window], x, -32, 0xFF, 0xFF, 5, 8, 7);
            }
        }
        MenuRoomEnd();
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
    const SpriteSheet *sheet;

    sheet = LoadPacked(FILE_COURSE_MARKS);
    TaskSetEnd(SlotPointerEnd);
    pointer->hand.x = -82;
    pointer->hand.y = -20;
    pointer->hand.frame = 10;
    pointer->step = 0;
    pointer->wait = 0;
    pointer->hand.sheet = sheet;
    pointer->hand.bright = 0xFF;
    pointer->hand.palette = 0;
    pointer->hand.flip = 0;
    TaskSetStep(SlotPointerDraw);
}

/*
 * @routine 8003513C SlotPointerDraw
 * WHAT IT DOES: Draws the pointer at the answer while the window asks.
 * HOW: It changes its picture every fourth step, and flashes once an answer is chosen.
 * Entry: the pointer. Exit: nothing.
 */
void SlotPointerDraw(QuestionPointer *pointer) {
    SaveSlots *scene;
    s16 y;

    scene = SceneMemory();
    if (scene->state == SLOTS_WINDOW || scene->state == SLOTS_WINDOW_CHOSEN) {
        y = scene->choice * 24 - 20;
        if (pointer->hand.y != y) {
            pointer->hand.y = y;
            DrawCut(&pointer->hand);
        }
        if (scene->state == SLOTS_WINDOW_CHOSEN && (scene->timer & 1)) {
            pointer->hand.palette = 0xFF;
        } else {
            pointer->hand.palette = 0;
        }
        MenuRoomBegin(MENU_QUESTION);
        DrawAdd(8, 1, SheetSpriteDrawLit, &pointer->hand);
        MenuRoomEnd();
        if (scene->state == SLOTS_WINDOW) {
            if (TickWhole()) {
                pointer->wait = (pointer->wait + 1) & 3;
                if (pointer->wait == 0) {
                    pointer->step = (pointer->step + 1) & 3;
                    pointer->hand.frame = slot_hand_pictures[pointer->step];
                }
            }
            return;
        }
    }
    pointer->wait = 0;
    pointer->step = 0;
    pointer->hand.frame = 10;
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
