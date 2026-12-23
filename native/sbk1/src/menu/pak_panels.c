/* What the screen that checks the Controller Paks shows: a panel for each
 * player with the money, the rank and the medals of the game on the pak, a
 * window over it that says what the pak was found to be, and the two answers
 * to a question. */
#include "menu.h"
#include "save.h"

#define PLAYERS 4
#define COURSES 11

#define SLOT_ICONS 0x1F
#define SLOT_SPRITES 0x21

#define FULL 0x20              /* a sprite's scale: drawn as it is */
#define BRIGHT 0x100
#define DIM 0x60

#define SPRITE_BUTTON 5        /* the A button, and pressed */
#define SPRITE_WINDOW_LEFT 8
#define SPRITE_WINDOW_RIGHT 9
#define SPRITE_PANEL_LEFT 10
#define SPRITE_PANEL_MIDDLE 11
#define SPRITE_PANEL_RIGHT 12
#define SPRITE_HAND 18
#define SPRITE_STAR 25
#define SPRITE_COURSE 26       /* one for each course */
#define SPRITE_NOBODY 0x90     /* in the icons: nobody plays here */

/* what a pad's pak is found to be: the number of the text in its window */
#define PAK_ASK_AGAIN 4
#define PAK_GO_ON 5
#define PAK_UNREADABLE 7
#define PAK_LOADED 8
#define PAK_ABSENT 10
#define PAK_DONE 18
#define PAK_NOT_SHOWN 19

/* a player's step through a question: 1 while the answers come, 3 or 4 the
 * one that is lit, 5 or 6 while they go */
#define ANSWER_1 3
#define ANSWER_2 4
#define ANSWERED 5

/* the panels */
#define PANELS_ARRIVE 0
#define PANELS_STAND 1
#define PANELS_MOVE 2
#define PANELS_THERE 3

/* a player's window */
#define WINDOW_OPEN 0
#define WINDOW_OPENING 1
#define WINDOW_CLOSING 2
#define WINDOW_CLOSED 3

#define TEXT_READY 8           /* the state of the window above: gone */
#define LEAVE 99               /* in scene_signal: the panels are done with */

typedef struct PakPanels {
    OBJECT_HEAD(PakPanels);
    s16 x[PLAYERS];
    s16 y[PLAYERS];
    u16 across;      /* the slope they come in on */
    u16 down;
    u16 error;
    s16 pad2E;
    u8 state;
} PakPanels;
OBJECT_FITS(PakPanels);

typedef struct PakResults {
    OBJECT_HEAD(PakResults);
    s16 x[PLAYERS];  /* the panels' places */
    s16 y[PLAYERS];
    s16 star_x;      /* from there */
    s16 star_y;
    s16 course_x;
    s16 course_y;
} PakResults;
OBJECT_FITS(PakResults);

typedef struct PakWindows {
    OBJECT_HEAD(PakWindows);
    s16 x[PLAYERS];
    s16 y[PLAYERS];
    s16 bright[PLAYERS];
    u8 blink;
    u8 state[PLAYERS];
    u16 coming[PLAYERS]; /* what to say when it opens again */
} PakWindows;
OBJECT_FITS(PakWindows);

typedef struct PakAnswers {
    OBJECT_HEAD(PakAnswers);
    s16 x[PLAYERS];
    s16 first_y[PLAYERS];
    s16 second_y[PLAYERS];
    s16 open[PLAYERS];        /* how far they have come out, 0 to 32 */
    u16 answer[PLAYERS];
    u16 hand_bright[PLAYERS];
    u16 pulse[PLAYERS];
} PakAnswers;
OBJECT_FITS(PakAnswers);

extern u16 pak_window_texts[][38];     /* the windows' texts, by finding */
extern u8 pak_absent_text[];          /* the one in ASCII: no controller pak */
extern u8 pak_answer_sprites[];          /* the answers' sprites, two by finding from the seventh */
extern s16 pak_findings[PLAYERS];  /* what each pad's pak is found to be */
extern s16 menu_question_step[PLAYERS];  /* each player's step through a question */
extern s16 pak_window_x[PLAYERS];  /* where the panels are */
extern s16 pak_window_y[PLAYERS];
extern u8 player_count;            /* how many play */
extern s32 scene_signal;

/*
 * @routine 80015CBC PakPanelsDraw
 * WHAT IT DOES: Draws the four panels: the player's number and money.
 * HOW: The places of those who do not play are dim, with a picture over them
 *   instead of the money.
 * Entry: the object. Exit: nothing.
 */
void PakPanelsDraw(Object *arg) {
    PakPanels *o = (PakPanels *)arg;
    s32 i;
    char text[20];
    s32 bright;

    for (i = 0; i < PLAYERS; i++) {
        if (player_count - 1 < i) {
            bright = 0x50;
        } else {
            bright = BRIGHT;
        }
        SheetSpriteDrawLit(o->x[i], o->y[i], MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_PANEL_LEFT, FULL, FULL, 0, bright, (i + 1) & 0xFF);
        SheetSpriteDrawLit(o->x[i] + 64, o->y[i], MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_PANEL_MIDDLE, FULL, FULL, 0, bright, (i + 1) & 0xFF);
        SheetSpriteDrawLit(o->x[i] + 128, o->y[i], MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_PANEL_RIGHT, FULL, FULL, 0, bright, (i + 1) & 0xFF);
        sprintf(text, "%d", i + 1);
        AsciiTextDraw(o->x[i] + 50, o->y[i] + 2, text, 0, bright);
        if (bright == BRIGHT) {
            sprintf(text, "%6d", riders[i].money);
            AsciiTextDraw(o->x[i] + 68, o->y[i] + 27, text, 0, bright);
        } else {
            SheetSpriteDrawLit(o->x[i] + 2, o->y[i] + 20, MemoryAddress(loaded_blocks[SLOT_ICONS]), SPRITE_NOBODY, FULL, FULL, 0, 0xF0, 0);
        }
    }
}

/*
 * @routine 80015F4C PakPanelsUpdate
 * WHAT IT DOES: Moves the four panels: in from the corners of the screen, and
 *   later the lower two down out of the way.
 * HOW: They come in on a slope, 16 steps a frame: one across each step, and
 *   one down whenever the sum of the slope passes its width. The state and
 *   the places are kept in pak_check_menu, pak_window_x and pak_window_y for the
 *   other objects of the screen.
 * Entry: the object. Exit: nothing; frees itself and clears scene_signal when
 *   that is 99.
 */
void PakPanelsUpdate(PakPanels *o) {
    s32 step;
    s32 i;
    s16 step_x;
    s16 step_y;

    if (pak_check_menu.panels != o->state) {
        o->state = pak_check_menu.panels;
    }
    switch (o->state) {
    case PANELS_ARRIVE:
        for (step = 0; step < TickStep(16); step++) {
            for (i = 0; i < PLAYERS; i++) {
                if (i < 2) {
                    step_x = 1;
                } else {
                    step_x = -1;
                }
                if (i & 1) {
                    step_y = -1;
                } else {
                    step_y = 1;
                }
                o->x[i] += step_x;
                if (i == 0) {
                    o->error += o->down;
                }
                if (o->error >= o->across) {
                    o->y[i] += step_y;
                    if (i == 3) {
                        o->error -= o->across;
                    }
                }
            }
            if (o->x[0] == -136) {
                o->state = PANELS_STAND;
                break;
            }
        }
        break;
    case PANELS_STAND:
        break;
    case PANELS_MOVE:
        o->y[1] += TickStep(16);
        o->y[3] += TickStep(16);
        if (o->y[1] == 36) {
            o->state = PANELS_THERE;
        }
        break;
    case PANELS_THERE:
        break;
    }
    pak_check_menu.panels = o->state;
    for (i = 0; i < PLAYERS; i++) {
        pak_window_x[i] = o->x[i];
        pak_window_y[i] = o->y[i];
    }
    if (scene_signal == LEAVE) {
        ObjectFree(o);
        scene_signal = 0;
    } else {
        DrawQueueAdd(&front_draw_list, PakPanelsDraw, o);
    }
}

/*
 * @routine 8001621C PakPanelsInit
 * WHAT IT DOES: Sets the four panels up, each off a corner of the screen.
 * HOW: Goes on with PakPanelsUpdate from the next tick.
 * Entry: the object. Exit: nothing.
 */
void PakPanelsInit(PakPanels *o) {
    o->x[0] = -276;
    o->y[0] = -164;
    o->x[1] = -276;
    o->y[1] = 72;
    o->x[2] = 144;
    o->y[2] = -164;
    o->x[3] = 144;
    o->y[3] = 72;
    o->across = 140;
    o->down = 68;
    o->state = PANELS_ARRIVE;
    ObjectSetUpdate(o, PakPanelsUpdate);
}

/*
 * @routine 80016284 PakRanksDraw
 * WHAT IT DOES: Draws the rank and the medals of each player's game on the
 *   panels.
 * HOW: A row of stars, one more than the rank, the last one dim, but three at
 *   the most. Under it a mark for each course the rank opens, six to nine, in
 *   the colour of the medal, or dim without one.
 * Entry: the object. Exit: nothing.
 */
void PakRanksDraw(Object *arg) {
    PakResults *o = (PakResults *)arg;
    s32 i;
    s32 count;
    s32 j;
    s32 bright;
    s32 palette;
    s16 *order;

    for (i = 0; i < player_count; i++) {
        if (pak_findings[i] != PAK_NOT_SHOWN) {
            if (save_records[i].courses_open == 3) {
                count = 3;
            } else {
                count = save_records[i].courses_open + 1;
            }
            for (j = 0; j < count; j++) {
                if (save_records[i].courses_open < j + 1) {
                    bright = 0x70;
                } else {
                    bright = BRIGHT;
                }
                SheetSpriteDrawLit(o->x[i] + o->star_x + j * 16, o->y[i] + o->star_y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_STAR, FULL, FULL, 0, bright, 9 - j);
            }
            count = 6;
            if (save_records[i].courses_open == 1) {
                count = 7;
            } else if (save_records[i].courses_open == 2) {
                count = 8;
            } else if (save_records[i].courses_open == 3) {
                count = 9;
            }
            order = course_lists[3];
            for (j = 0; j < count; j++) {
                bright = 0x70;
                palette = save_records[i].best_place[order[j]];
                if (palette != 0) {
                    bright = BRIGHT;
                    palette += 6;
                } else {
                    palette = 9;
                }
                SheetSpriteDrawLit(o->x[i] + o->course_x + j * 14, o->y[i] + o->course_y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), j + SPRITE_COURSE, FULL, FULL, 0, bright, palette);
            }
        }
    }
}

/*
 * @routine 80016560 PakRanksUpdate
 * WHAT IT DOES: Keeps the ranks and medals on the panels and has them drawn.
 * HOW: Copies the panels' places.
 * Entry: the object. Exit: nothing.
 */
void PakRanksUpdate(PakResults *o) {
    s32 i;

    for (i = 0; i < PLAYERS; i++) {
        o->x[i] = pak_window_x[i];
        o->y[i] = pak_window_y[i];
    }
    DrawQueueAdd(&front_draw_list, PakRanksDraw, o);
}

/*
 * @routine 800165F0 PakRanksInit
 * WHAT IT DOES: Sets the ranks and medals up.
 * HOW: Goes on with PakRanksUpdate from the next tick.
 * Entry: the object. Exit: nothing.
 */
void PakRanksInit(PakResults *o) {
    o->x[0] = -276;
    o->y[0] = -164;
    o->x[1] = -276;
    o->y[1] = 72;
    o->x[2] = 144;
    o->y[2] = -164;
    o->x[3] = 144;
    o->y[3] = 72;
    o->star_x = 4;
    o->star_y = 17;
    o->course_x = 2;
    o->course_y = 39;
    ObjectSetUpdate(o, PakRanksUpdate);
}

/*
 * @routine 80016664 PakWindowsDraw
 * WHAT IT DOES: Draws the players' windows with what was found about their
 *   paks, and the A button where one is awaited.
 * HOW: Two sprites make a window, the text follows from the finding. Only the
 *   text fades; the window itself fades with it once the game goes on. A
 *   player whose game was loaded has no window.
 * Entry: the object. Exit: nothing.
 */
void PakWindowsDraw(Object *arg) {
    PakWindows *o = (PakWindows *)arg;
    QuestionBox *box = (QuestionBox *)menu_object_a;
    s32 i;
    s32 bright;
    u16 *text;

    for (i = 0; i < player_count; i++) {
        if (pak_findings[i] != PAK_LOADED) {
            if (pak_findings[i] == PAK_GO_ON) {
                bright = (u16)o->bright[i];
            } else {
                bright = BRIGHT;
            }
            SheetSpriteDrawLit(o->x[i] - 2, o->y[i] + 12, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_WINDOW_LEFT, FULL, FULL, 0, bright, 0);
            SheetSpriteDrawLit(o->x[i] + 62, o->y[i] + 12, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_WINDOW_RIGHT, FULL, FULL, 0, bright, 0);
            if (pak_findings[i] == PAK_ABSENT) {
                AsciiTextDraw(o->x[i] + 2, o->y[i] + 16, pak_absent_text, 7, o->bright[i]);
            } else {
                text = pak_window_texts[pak_findings[i]];
                TextDrawColour(o->x[i] + 2, o->y[i] + 16, TextWithButtons(text, 14, 3), 1, o->bright[i], 0);
            }
            if (o->bright[i] == BRIGHT && box->state == TEXT_READY && (pak_findings[i] == PAK_ASK_AGAIN || (pak_findings[i] >= PAK_UNREADABLE && pak_findings[i] != PAK_DONE && menu_question_step[i] == 0))) {
                if (i == 0) {
                    GoOnDraw(o->x[i] + 112, o->y[i] + 32, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_BUTTON, o->blink >= TICKS(8));
                } else {
                    SheetSpriteDraw(o->x[i] + 112, o->y[i] + 32, MemoryAddress(loaded_blocks[SLOT_SPRITES]), (o->blink >= TICKS(8)) + SPRITE_BUTTON, FULL, FULL, 0, 0);
                }
            }
        }
    }
}

/*
 * @routine 80016948 PakWindowsUpdate
 * WHAT IT DOES: Keeps the windows on the panels, and fades a window's text out
 *   and in again with a new one when the task asks for it.
 * HOW: The state of each is kept in pak_check_menu, through which the task changes
 *   it. When the text is dark the new finding takes effect.
 * Entry: the object. Exit: nothing; frees itself once every window is closed
 *   for good.
 */
void PakWindowsUpdate(Object *arg) {
    PakWindows *o = (PakWindows *)arg;
    s32 i;
    s32 sum;
    PakPanels *panels;

    panels = (PakPanels *)menu_object_b;
    for (i = 0; i < player_count; i++) {
        o->x[i] = panels->x[i];
        o->y[i] = panels->y[i];
        if (pak_check_menu.window[i] != o->state[i]) {
            o->state[i] = pak_check_menu.window[i];
            o->coming[i] = pak_check_menu.next[i];
        }
        switch (o->state[i]) {
        case WINDOW_OPENING:
            o->bright[i] += TickStep(38);
            if (o->bright[i] >= BRIGHT) {
                o->bright[i] = BRIGHT;
                o->state[i] = WINDOW_OPEN;
            }
            break;
        case WINDOW_CLOSING:
            o->bright[i] -= TickStep(38);
            if (o->bright[i] <= 0) {
                o->bright[i] = 0;
                o->state[i] = WINDOW_OPENING;
                pak_findings[i] = o->coming[i];
            }
            break;
        case WINDOW_OPEN:
        case WINDOW_CLOSED:
            break;
        }
        pak_check_menu.window[i] = o->state[i];
    }
    o->blink = (o->blink + 1) % TICKS(16);
    sum = 0;
    for (i = 0; i < player_count; i++) {
        sum += o->state[i];
    }
    if (sum == player_count * WINDOW_CLOSED) {
        ObjectFree(arg);
    } else {
        DrawQueueAdd(&front_draw_list, PakWindowsDraw, arg);
    }
}

/*
 * @routine 80016B54 PakWindowsInit
 * WHAT IT DOES: Sets the windows up on the panels, open.
 * HOW: Goes on with PakWindowsUpdate from the next tick.
 * Entry: the object. Exit: nothing.
 */
void PakWindowsInit(Object *arg) {
    PakWindows *o = (PakWindows *)arg;
    s32 i;

    o->x[0] = -276;
    o->y[0] = -164;
    o->x[1] = -276;
    o->y[1] = 72;
    o->x[2] = 144;
    o->y[2] = -164;
    o->x[3] = 144;
    o->y[3] = 72;
    for (i = 0; i < player_count; i++) {
        o->bright[i] = BRIGHT;
        o->state[i] = WINDOW_OPEN;
    }
    ObjectSetUpdate(arg, PakWindowsUpdate);
}

/*
 * @routine 80016BE8 PakAnswersDraw
 * WHAT IT DOES: Draws the two answers to each player's question and the hand
 *   beside the lit one, and passes the answer on when they have gone.
 * HOW: The question's step is odd when the first answer is lit. Once the
 *   answers are back in the panel the window is told to close and to open
 *   with the answer's finding.
 * Entry: the object. Exit: nothing; pak_check_menu and menu_question_step.
 */
void PakAnswersDraw(Object *arg) {
    PakAnswers *o = (PakAnswers *)arg;
    QuestionBox *box = (QuestionBox *)menu_object_a;
    s32 i;
    s32 bright;

    if (box->state == TEXT_READY) {
        for (i = 0; i < player_count; i++) {
            if (pak_check_menu.answer[i] != o->answer[i]) {
                o->answer[i] = pak_check_menu.answer[i];
            }
            if (menu_question_step[i] != 0) {
                if (!(menu_question_step[i] & 1)) {
                    bright = BRIGHT;
                } else {
                    bright = DIM;
                }
                SheetSpriteDrawLit(o->x[i], o->second_y[i], MemoryAddress(loaded_blocks[SLOT_SPRITES]), pak_answer_sprites[(pak_findings[i] - PAK_UNREADABLE) * 2 + 1], FULL, FULL, 0, bright, 0);
                if (bright == BRIGHT) {
                    bright = DIM;
                } else {
                    bright = BRIGHT;
                }
                SheetSpriteDrawLit(o->x[i], o->first_y[i], MemoryAddress(loaded_blocks[SLOT_SPRITES]), pak_answer_sprites[(pak_findings[i] - PAK_UNREADABLE) * 2], FULL, FULL, 0, bright, 0);
                if (i == 0 && (menu_question_step[i] == ANSWER_1 || menu_question_step[i] == ANSWER_2)) {
                    menu_question_step[i] = ANSWER_1 + TapRows(2, menu_question_step[i] - ANSWER_1, o->x[i], o->first_y[i], 16, 0x60, TAP_TAKES);
                }
                if (menu_question_step[i] == ANSWER_1 || menu_question_step[i] == ANSWER_2) {
                    SheetSpriteDrawLit(o->x[i], o->first_y[i] + menu_question_step[i] * 16 - 48, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HAND, FULL, FULL, 0, o->hand_bright[i], i + 7);
                }
            }
            if (menu_question_step[i] >= ANSWERED && o->open[i] == 0) {
                pak_check_menu.next[i] = o->answer[i];
                pak_check_menu.window[i] = WINDOW_CLOSING;
                menu_question_step[i] = 0;
            }
        }
    }
}

/*
 * @routine 80016E40 PakAnswersUpdate
 * WHAT IT DOES: Slides the answers out of the panels and back, and lets the
 *   hand glow.
 * HOW: 8 pixels a frame over 32. The second answer goes all the way, the first
 *   one stops 16 earlier.
 * Entry: the object. Exit: nothing; menu_question_step goes on to the choice when the
 *   answers are out.
 */
void PakAnswersUpdate(Object *arg) {
    PakAnswers *o = (PakAnswers *)arg;
    s32 i;
    s32 direction;
    s32 move;

    for (i = 0; i < player_count; i++) {
        if (pak_check_menu.answer[i] != o->answer[i]) {
            o->answer[i] = pak_check_menu.answer[i];
        }
        if (menu_question_step[i] != 0 && menu_question_step[i] != ANSWER_1 && menu_question_step[i] != ANSWER_2) {
            if (menu_question_step[i] < ANSWERED) {
                direction = 1;
            } else {
                direction = -1;
            }
            move = TickStep(8);
            o->open[i] += direction * move;
            if (o->open[i] == 32) {
                menu_question_step[i] += 2;
                o->pulse[i] = 0;
                o->hand_bright[i] = BRIGHT;
            }
            if (direction == 1) {
                if (o->open[i] <= 16) {
                    o->first_y[i] += move;
                }
                o->second_y[i] += move;
            } else {
                if (o->open[i] < 16) {
                    o->first_y[i] -= move;
                }
                o->second_y[i] -= move;
            }
        }
        if (menu_question_step[i] == ANSWER_1 || menu_question_step[i] == ANSWER_2) {
            if (o->pulse[i] < TICKS(16)) {
                o->hand_bright[i] -= TickStep(9);
            } else {
                o->hand_bright[i] += TickStep(9);
            }
            o->pulse[i] = (o->pulse[i] + 1) % TICKS(32);
        }
    }
    DrawQueueAdd(&front_draw_list, PakAnswersDraw, arg);
}

/*
 * @routine 80017014 PakAnswersInit
 * WHAT IT DOES: Sets the answers up inside the four panels.
 * HOW: Goes on with PakAnswersUpdate from the next tick.
 * Entry: the object. Exit: nothing.
 */
void PakAnswersInit(PakAnswers *o) {
    o->x[0] = -112;
    o->first_y[0] = -52;
    o->second_y[0] = -52;
    o->x[1] = -112;
    o->first_y[1] = 48;
    o->second_y[1] = 48;
    o->x[2] = 28;
    o->first_y[2] = -52;
    o->second_y[2] = -52;
    o->x[3] = 28;
    o->first_y[3] = 48;
    o->second_y[3] = 48;
    ObjectSetUpdate(o, PakAnswersUpdate);
}
