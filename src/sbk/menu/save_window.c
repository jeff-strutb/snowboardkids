/* The window that saves the game to a Controller Pak: the save as a card
 * ("game note"), the heading, the words that say what goes on, and the small
 * picture with the choices beside it. */
#include "sbk.h"
#include "save.h"

#define FULL_BRIGHT 0x100
#define PICK_OVER 0x14  /* choice_blink when the frames after a pick are over */
#define CARD_X (-0x44)
#define CARD_X_OUT (-0x118)

enum { SHEET_MENU = 33 };

/* what the window says, pak_findings[0]; a text of its own for each */
enum { SAYS_INSERT = 4, SAYS_FINISHED = 5, SAYS_ERROR = 7, SAYS_NOTHING = 8 };
#define SAYS_LENGTH 38

#define MONEY riders[0].money /* the first rider's, in G */

enum { CARD_COME_IN, CARD_WAIT, CARD_LEAVE, CARD_GONE };
enum { FOOT_FADE_IN, FOOT_READY, FOOT_WAIT, FOOT_LEAVE, FOOT_GONE };
enum { WORDS_START, WORDS_SHOW, WORDS_FADE_IN, WORDS_FADE_OUT, WORDS_LEAVE, WORDS_GONE };
enum { TITLE_FADE_IN, TITLE_WAIT, TITLE_LEAVE, TITLE_GONE = 4 };

/* the words' state, shared with the choices */
typedef struct {
    u8 state;
    s16 bright; /* 2 */
    u16 next;   /* 4: what to say when these have faded out */
} WordsState;

typedef struct SaveCard {
    OBJECT_HEAD(SaveCard);
    s16 x;    /* 0x18 */
    s16 y;    /* 0x1A */
    u8 state; /* 0x1C */
} SaveCard;

typedef struct SaveFoot {
    OBJECT_HEAD(SaveFoot);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 bright; /* 0x1C */
    u8 pad1E;
    u8 state;   /* 0x1F */
} SaveFoot;

typedef struct SaveWords {
    OBJECT_HEAD(SaveWords);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 bright; /* 0x1C */
    u16 then;   /* 0x1E: what to say when faded out */
    u8 state;   /* 0x20 */
    u8 blink;   /* 0x21: 0 to 15, for the button to press */
} SaveWords;

typedef struct SaveChoices {
    OBJECT_HEAD(SaveChoices);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A: the upper choice */
    s16 low_y;  /* 0x1C: the lower one */
    s16 open;   /* 0x1E: 0 shut to 0x20 open */
    u16 answer; /* 0x20: what the window says next, 0 for the start */
    u16 bright; /* 0x22: the cursor's */
    u16 phase;  /* 0x24: of its glow */
} SaveChoices;

typedef struct SaveTitle {
    OBJECT_HEAD(SaveTitle);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 bright; /* 0x1C */
    u8 state;   /* 0x1E */
} SaveTitle;

extern u8 choice_blink;     /* frames since the pick */
extern s16 pak_findings[];  /* what the window says */
extern s16 menu_question_step[];  /* the choices: 0 none, 1 and 2 opening, 3 and 4 the cursor's place, 5 and more picked */
extern Object *menu_object_b;  /* the foot */
extern Object *menu_object_c;  /* the words */
extern WordsState save_window_words_state;
extern u16 save_window_answer;    /* what the pick asks to say next */
extern s16 loaded_blocks[];  /* the pictures' sheets as loaded, by number */
extern void *front_draw_list;  /* the frame's list of things to draw */
extern s16 course_shown_order[];  /* the courses in the order they are shown */
extern u16 save_window_texts[][SAYS_LENGTH];
extern u8 save_window_choice_pictures[][2]; /* the two choices' pictures for each text */
extern u16 save_window_title_text[];  /* "DATA SAVE" */

void ObjectFree();
void ObjectSetUpdate();
void DrawQueueAdd();
Object *ObjectMake();
void *MemoryAddress(s32 sheet);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 flash);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, u16 bright, s32 palette);
void TextDraw(s16 x, s16 y, u16 *text, s32 small, s32 bright);
void TextDrawColour(s16 x, s16 y, u16 *text, s32 small, s32 bright, s32 palette);
void AsciiTextDraw(s16 x, s16 y, char *text, u8 palette, s32 bright);
int sprintf(char *out, const char *format, ...);
void SaveWindowPlateInit();
void SaveWindowWordsInit();
void SaveWindowTitleInit();

/*
 * @routine 8002B560 SaveWindowCardDraw
 * WHAT IT DOES: Draws the save as a card: player 1, the money, how far the
 *   courses are open, and a medal for each of them.
 * HOW: Three pictures make the card. One mark for each level, up to three,
 *   lit when reached; then 6 to 9 courses by level, each dark or in its
 *   medal's colour.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowCardDraw(SaveCard *o) {
    s32 i;
    s32 count;
    s32 x;
    void *sheet;
    char text[16];
    s32 bright;
    s32 palette;

    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDraw(o->x, o->y, sheet, 0xA, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDraw(o->x + 0x40, o->y, sheet, 0xB, 0x20, 0x20, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
    SheetSpriteDraw(o->x + 0x80, o->y, sheet, 0xC, 0x20, 0x20, 0, 0);
    text[0] = '1';
    text[1] = 0;
    AsciiTextDraw(o->x + 0x32, o->y + 2, text, 0, FULL_BRIGHT);
    sprintf(text, "%6d", MONEY);
    AsciiTextDraw(o->x + 0x44, o->y + 0x1B, text, 0, FULL_BRIGHT);
    if (save_records[0].courses_open == 3) {
        count = 3;
    } else {
        count = save_records[0].courses_open + 1;
    }
    for (i = 0; i < count; i++) {
        if (save_records[0].courses_open < i + 1) {
            bright = 0x70;
        } else {
            bright = FULL_BRIGHT;
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
        SheetSpriteDrawLit(o->x + i * 16 + 4, o->y + 0x11, sheet, 0x19, 0x20, 0x20, 0, bright, 9 - i);
    }
    count = 6;
    if (save_records[0].courses_open == 1) {
        count = 7;
    } else if (save_records[0].courses_open == 2) {
        count = 8;
    } else if (save_records[0].courses_open == 3) {
        count = 9;
    }
    for (i = 0, x = 0; i < count; x += 14, i++) {
        bright = 0x70;
        palette = save_records[0].best_place[course_shown_order[i]];
        if (palette != 0) {
            bright = FULL_BRIGHT;
            palette += 6;
        } else {
            palette = 9;
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
        SheetSpriteDrawLit(o->x + x + 4, o->y + 0x27, sheet, i + 0x1A, 0x20, 0x20, 0, bright, palette);
    }
}

/*
 * @routine 8002B8B4 SaveWindowCardUpdate
 * WHAT IT DOES: Moves the save card in, makes the rest of the window, and
 *   moves the card out at the end.
 * HOW: In from the right 0x20 a frame to x -0x44. Leaves when something is
 *   being said and the frames after a pick are over.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowCardUpdate(SaveCard *o) {
    switch (o->state) {
    case CARD_COME_IN:
        o->x -= 0x20;
        if (o->x <= CARD_X) {
            o->x = CARD_X;
            o->state = CARD_WAIT;
            menu_object_b = ObjectMake(SaveWindowPlateInit, 0, 0x62);
            ObjectMake(SaveWindowTitleInit, 0, 0x63);
        }
        break;
    case CARD_WAIT:
        if (pak_findings[0] != 0 && choice_blink == PICK_OVER) {
            o->state = CARD_LEAVE;
        }
        break;
    case CARD_LEAVE:
        o->x -= 0x20;
        if (o->x <= CARD_X_OUT) {
            o->state = CARD_GONE;
        }
        break;
    case CARD_GONE:
        break;
    }
    if (o->state == CARD_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SaveWindowCardDraw, o);
    }
}

/*
 * @routine 8002BA00 SaveWindowCardInit
 * WHAT IT DOES: Starts the save card, right of the screen.
 * HOW: Sets the record and hands over to SaveWindowCardUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SaveWindowCardInit(SaveCard *o) {
    o->x = 0x90;
    o->y = -0x20;
    o->state = CARD_COME_IN;
    ObjectSetUpdate(o, SaveWindowCardUpdate);
}

/*
 * @routine 8002BA38 SaveWindowPlateDraw
 * WHAT IT DOES: Draws the plate the words of the save window stand on.
 * HOW: Two pictures side by side, as bright as the fade says; none while
 *   nothing is said.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowPlateDraw(SaveFoot *o) {
    void *sheet;
    u16 bright;

    if (pak_findings[0] != SAYS_NOTHING) {
        bright = o->bright;
        sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
        SheetSpriteDrawLit(o->x - 2, o->y + 0xC, sheet, 8, 0x20, 0x20, 0, bright, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
        SheetSpriteDrawLit(o->x + 0x3E, o->y + 0xC, sheet, 9, 0x20, 0x20, 0, bright, 0);
    }
}

/*
 * @routine 8002BB24 SaveWindowPlateUpdate
 * WHAT IT DOES: Fades the plate in, makes the words on it, and moves it out
 *   at the end.
 * HOW: Leaves when the window says it is finished and the frames after a pick
 *   are over, 0x20 a frame to the left.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowPlateUpdate(SaveFoot *o) {
    switch (o->state) {
    case FOOT_FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = FOOT_READY;
            menu_object_c = ObjectMake(SaveWindowWordsInit, 0, 0x63);
        }
        break;
    case FOOT_READY:
        o->state = FOOT_WAIT;
        break;
    case FOOT_WAIT:
        if (pak_findings[0] == SAYS_FINISHED && choice_blink == PICK_OVER) {
            o->state = FOOT_LEAVE;
        }
        break;
    case FOOT_LEAVE:
        o->x -= 0x20;
        if (o->x <= CARD_X_OUT) {
            o->state = FOOT_GONE;
        }
        break;
    case FOOT_GONE:
        break;
    }
    if (o->state == FOOT_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SaveWindowPlateDraw, o);
    }
}

/*
 * @routine 8002BC60 SaveWindowPlateInit
 * WHAT IT DOES: Starts the plate for the words, dark.
 * HOW: Sets the record and hands over to SaveWindowPlateUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SaveWindowPlateInit(SaveFoot *o) {
    o->x = -0x44;
    o->y = -0x1E;
    o->bright = 0;
    o->state = FOOT_FADE_IN;
    ObjectSetUpdate(o, SaveWindowPlateUpdate);
}

/*
 * @routine 8002BC9C SaveWindowWordsDraw
 * WHAT IT DOES: Draws what the save window says.
 * HOW: A text from a table, 38 codes each. When it asks to insert a Pak or
 *   tells of an error, no choices are open and the fade is done, a button
 *   blinks beside it, one picture for 8 frames and another for 8.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowWordsDraw(SaveWords *o) {
    void *sheet;
    u16 *text;

    if (pak_findings[0] != SAYS_NOTHING) {
        text = save_window_texts[pak_findings[0]];
        TextDrawColour(o->x, o->y, text, 1, o->bright, 0);
        if ((pak_findings[0] == SAYS_INSERT || pak_findings[0] >= SAYS_ERROR) && menu_question_step[0] == 0 && o->bright == FULL_BRIGHT) {
            sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
            SheetSpriteDraw(o->x + 0x70, o->y + 0x10, sheet, (o->blink >= 8) + 5, 0x20, 0x20, 0, 0);
        }
    }
}

/*
 * @routine 8002BDAC SaveWindowWordsUpdate
 * WHAT IT DOES: Runs the words: fades them out and the next ones in, and
 *   takes them away when saving is over.
 * HOW: Its state is kept in a global too, which the choices set; a change
 *   there is taken over first. When the old words are dark the new ones take
 *   their place and the choices are closed.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowWordsUpdate(Object *arg) {
    SaveWords *o = (SaveWords *)arg;

    if (save_window_words_state.state != o->state) {
        o->state = save_window_words_state.state;
        o->bright = save_window_words_state.bright;
        o->then = save_window_words_state.next;
    }
    switch (o->state) {
    case WORDS_START:
        o->state = WORDS_SHOW;
        break;
    case WORDS_SHOW:
        if (pak_findings[0] == SAYS_FINISHED && choice_blink == PICK_OVER) {
            o->state = WORDS_LEAVE;
        }
        break;
    case WORDS_FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = WORDS_SHOW;
        }
        break;
    case WORDS_FADE_OUT:
        o->bright -= 0x26;
        if (o->bright <= 0) {
            o->bright = 0;
            o->state = WORDS_FADE_IN;
            menu_question_step[0] = 0;
            pak_findings[0] = o->then;
        }
        break;
    case WORDS_LEAVE:
        o->x -= 0x20;
        if (o->x <= CARD_X_OUT) {
            o->state = WORDS_GONE;
        }
        break;
    }
    o->blink = (o->blink + 1) & 0xF;
    save_window_words_state.state = o->state;
    if (o->state == WORDS_GONE) {
        ObjectFree(arg);
    } else {
        DrawQueueAdd(&front_draw_list, SaveWindowWordsDraw, arg);
    }
}

/*
 * @routine 8002BF54 SaveWindowWordsInit
 * WHAT IT DOES: Starts the words of the save window at full brightness, in
 *   the global state too.
 * HOW: Sets the record and hands over to SaveWindowWordsUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SaveWindowWordsInit(SaveWords *o) {
    o->x = -0x42;
    o->y = -0xE;
    o->bright = FULL_BRIGHT;
    save_window_words_state.bright = FULL_BRIGHT;
    o->state = WORDS_START;
    ObjectSetUpdate(o, SaveWindowWordsUpdate);
}

/*
 * @routine 8002BF9C SaveWindowChoicesDraw
 * WHAT IT DOES: Draws the two choices of the save window with the cursor, and
 *   when they have shut after a pick sets what comes next.
 * HOW: The picture the cursor is on is full bright, the other one dark. The
 *   cursor is on the upper choice in state 3 and on the lower in 4. Shut again,
 *   the words are told to fade to the answer; answer 0 leaves them as they
 *   are, and the window says 0 at once.
 * Entry: o, the choices. Exit: the state of the words, pak_findings and
 *   menu_question_step.
 */
void SaveWindowChoicesDraw(Object *arg) {
    SaveChoices *o = (SaveChoices *)arg;
    void *sheet;
    u16 bright;

    if (menu_question_step[0] != 0) {
        if ((menu_question_step[0] & 1) == 0) {
            bright = FULL_BRIGHT;
        } else {
            bright = 0x60;
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
        SheetSpriteDrawLit(o->x, o->low_y, sheet, save_window_choice_pictures[pak_findings[0]][1], 0x20, 0x20, 0, bright, 0);
        if (bright == FULL_BRIGHT) {
            bright = 0x60;
        } else {
            bright = FULL_BRIGHT;
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
        SheetSpriteDrawLit(o->x, o->y, sheet, save_window_choice_pictures[pak_findings[0]][0], 0x20, 0x20, 0, bright, 0);
        if (menu_question_step[0] == 3 || menu_question_step[0] == 4) {
            sheet = MemoryAddress(loaded_blocks[SHEET_MENU]);
            SheetSpriteDrawLit(o->x, menu_question_step[0] * 16 + o->y - 0x30, sheet, 0x12, 0x20, 0x20, 0, o->bright, 7);
        }
    }
    if (menu_question_step[0] >= 5 && o->open == 0) {
        save_window_words_state.next = o->answer;
        save_window_words_state.state = WORDS_FADE_OUT;
        menu_question_step[0] = 0;
        if (o->answer == 0) {
            save_window_words_state.bright = FULL_BRIGHT;
            save_window_words_state.state = WORDS_SHOW;
            pak_findings[0] = o->answer;
        }
    }
}

/*
 * @routine 8002C18C SaveWindowChoicesUpdate
 * WHAT IT DOES: Opens and shuts the two choices of the save window and lets
 *   the cursor glow.
 * HOW: They move apart 8 a frame below state 5 and together from state 5 on;
 *   the lower one moves the whole way, the upper one only part of it. Fully
 *   open, the state goes up by 2 and the cursor may move.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowChoicesUpdate(SaveChoices *o) {
    s32 way;
    s32 move;

    if (save_window_answer != o->answer) {
        o->answer = save_window_answer;
    }
    if (menu_question_step[0] != 0 && menu_question_step[0] != 3 && menu_question_step[0] != 4) {
        if (menu_question_step[0] < 5) {
            way = 1;
        } else {
            way = -1;
        }
        move = way * 8;
        o->open += move;
        if (o->open == 0x20) {
            menu_question_step[0] += 2;
            o->phase = 0;
            o->bright = FULL_BRIGHT;
        }
        if (move == 8) {
            if (o->open < 0x18) {
                o->y += 8;
            }
            o->low_y += 8;
        } else {
            if (o->open < 0x10) {
                o->y -= 8;
            }
            o->low_y -= 8;
        }
    }
    if (menu_question_step[0] == 3 || menu_question_step[0] == 4) {
        if (o->phase < 0x10) {
            o->bright -= 9;
        } else {
            o->bright += 9;
        }
        o->phase = (o->phase + 1) & 0x1F;
    }
    DrawQueueAdd(&front_draw_list, SaveWindowChoicesDraw, o);
}

/*
 * @routine 8002C318 SaveWindowChoicesInit
 * WHAT IT DOES: Starts the two choices of the save window, shut. The rest of
 *   the record is 0 already.
 * HOW: Sets the record and hands over to SaveWindowChoicesUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SaveWindowChoicesInit(SaveChoices *o) {
    o->x = -0x28;
    o->y = 0xC;
    o->low_y = 0xC;
    ObjectSetUpdate(o, SaveWindowChoicesUpdate);
}

/*
 * @routine 8002C350 SaveWindowTitleDraw
 * WHAT IT DOES: Draws the heading of the save window, "DATA SAVE".
 * HOW: As bright as the fade says.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowTitleDraw(SaveTitle *o) {
    TextDraw(o->x, o->y, save_window_title_text, 1, o->bright);
}

/*
 * @routine 8002C390 SaveWindowTitleUpdate
 * WHAT IT DOES: Fades the heading in and moves it out when saving is over.
 * HOW: Leaves 0x20 a frame to the left when the window says it is finished
 *   and the frames after a pick are over.
 * Entry: o, the object. Exit: nothing.
 */
void SaveWindowTitleUpdate(SaveTitle *o) {
    switch (o->state) {
    case TITLE_FADE_IN:
        o->bright += 0x26;
        if (o->bright >= FULL_BRIGHT) {
            o->bright = FULL_BRIGHT;
            o->state = TITLE_WAIT;
        }
        break;
    case TITLE_WAIT:
        if (pak_findings[0] == SAYS_FINISHED && choice_blink == PICK_OVER) {
            o->state = TITLE_LEAVE;
        }
        break;
    case TITLE_LEAVE:
        o->x -= 0x20;
        if (o->x <= -0xD8) {
            o->state = TITLE_GONE;
        }
        break;
    }
    if (o->state == TITLE_GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SaveWindowTitleDraw, o);
    }
}

/*
 * @routine 8002C498 SaveWindowTitleInit
 * WHAT IT DOES: Starts the heading of the save window, dark.
 * HOW: Sets the record and hands over to SaveWindowTitleUpdate.
 * Entry: o, a new object. Exit: nothing.
 */
void SaveWindowTitleInit(SaveTitle *o) {
    o->x = -0x24;
    o->y = -0x38;
    o->bright = 0;
    o->state = TITLE_FADE_IN;
    ObjectSetUpdate(o, SaveWindowTitleUpdate);
}
