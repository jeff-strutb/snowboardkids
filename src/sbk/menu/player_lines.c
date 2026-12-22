/* How many play: the window that asks, the four lines to choose from, and the
 * hand that points at one. The window also serves the pak screen after it. */
#include "sbk.h"

#define SLOT_ICONS 0x1F
#define SLOT_SPRITES 0x21
#define SLOT_WINDOW 0x29

/* the window's pieces, each 16 by 16 */
#define WINDOW_TOP_LEFT 2
#define WINDOW_TOP 3
#define WINDOW_TOP_RIGHT 4
#define WINDOW_LEFT 5
#define WINDOW_RIGHT 6
#define WINDOW_BOTTOM_LEFT 7
#define WINDOW_BOTTOM 8
#define WINDOW_BOTTOM_RIGHT 9
#define WINDOW_INSIDE 11
#define WINDOW_WIDTH 224       /* inside its edges */
#define WINDOW_HEIGHT 48
#define EDGE 4                 /* how far the edges stand out */
#define RIGHT_EDGE 212
#define BOTTOM_EDGE 36

#define FULL 0x20              /* a sprite's scale: drawn as it is */
#define BRIGHT 0x100
#define DIM 0x60

#define SPRITE_LINE 3          /* the plate a line stands on */
#define SPRITE_HAND 4
#define SPRITE_BUTTON 5        /* the A button, and pressed */
#define SPRITE_HEAD 7          /* one for each player */

#define SND_SLIDE 1
#define VOLUME 50
#define CHOSEN 0x13            /* the blinking of the line chosen is over */

/* a line of the choice */
#define LINE_ARRIVE 0
#define LINE_STAND 1
#define LINE_LEAVE 2

/* the window */
#define BOX_FADE_IN 0
#define BOX_ASK 1
#define BOX_RISE 2
#define BOX_WAIT 3
#define BOX_SINK 4
#define BOX_GONE 8

/* the task's step, as this menu tells it */
#define STEP_CHOOSE 1          /* everything stands: a line may be chosen */
#define STEP_LEFT 2            /* the lines have gone */

/* one of the game's tasks: what a menu keeps while it is up */
typedef struct Task {
    u8 pad0[0x18];
    s32 fade;
    s32 step;    /* 0x1C */
} Task;

/* a line of the choice; each makes the one below it */
typedef struct PlayerLine {
    OBJECT_HEAD(PlayerLine);
    s16 x;       /* 0x18 */
    s16 y;
    u8 state;    /* 0x1C */
    struct PlayerLine *below; /* 0x20 */
} PlayerLine;

typedef struct QuestionBox {
    OBJECT_HEAD(QuestionBox);
    s16 x;       /* 0x18 */
    s16 y;
    s16 bright;  /* 0x1C */
    u8 state;    /* 0x1E */
    u8 blink;
    PlayerLine *lines; /* 0x20: the first of them */
} QuestionBox;

typedef struct PlayerHand {
    OBJECT_HEAD(PlayerHand);
    s16 x;       /* 0x18 */
    s16 y;
    u16 bright;  /* 0x1C */
} PlayerHand;

/* what the objects of this menu and the pak screen tell their tasks */
typedef struct PakScreen {
    u8 state;       /* 0x00: the window's */
    u8 blink;
    s16 bright;     /* 0x02: and its brightness */
    u8 panels;      /* 0x04 */
    u16 answer[4];  /* 0x06 */
    u8 window[4];   /* 0x0E */
    u16 next[4];    /* 0x12 */
} PakScreen;

extern u16 question_box_texts[5][52];   /* the window's texts */
extern u16 one_player_text[];        /* what each line says */
extern u16 two_player_text[];
extern u16 three_player_text[];
extern u16 four_player_text[];
extern u8 choice_blink;           /* counts from 1 once a line is chosen */
extern PakScreen pak_check_menu;
extern s16 loaded_blocks[];        /* what each loaded file is known by */
extern u8 player_count;           /* how many play */
extern s32 scene_signal;          /* 1 when the hand may go */
extern Task *current_task;        /* the task being run */
extern void *front_draw_list;        /* what is to be drawn in front this frame */

s32 SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 sprite, u16 scale_x, u16 scale_y, s32 flip_x, s32 flip_y);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 sprite, u16 scale_x, u16 scale_y, s32 flip, s32 bright, s32 palette);
void SheetSpriteDrawHalfLit(s16 x, s16 y, void *sheet, u16 sprite, s32 bright);
void TextDraw(s16 x, s16 y, u16 *text, u8 small, s32 bright);
void TextDrawColour(s16 x, s16 y, u16 *text, u8 small, s32 bright, u16 palette);
void *MemoryAddress(s32 file);
void DrawQueueAdd();
void *ObjectMake();
void ObjectFree();
void ObjectSetUpdate();
s32 SoundPlay(s16 sound, s16 volume);

void QuestionBoxUpdate(Object *arg);
void OnePlayerLineUpdate(PlayerLine *o);
void OnePlayerLineInit(PlayerLine *o);
void TwoPlayerLineUpdate(PlayerLine *o);
void TwoPlayerLineInit(PlayerLine *o);
void ThreePlayerLineUpdate(PlayerLine *o);
void ThreePlayerLineInit(PlayerLine *o);
void FourPlayerLineUpdate(PlayerLine *o);
void FourPlayerLineInit(PlayerLine *o);
void PlayerHandUpdate(PlayerHand *o);
void PlayerHandInit(PlayerHand *o);

/*
 * @routine 80014600 QuestionBoxDraw
 * WHAT IT DOES: Draws the window with its text, and the A button when it waits
 *   for one.
 * HOW: Corners, then the top and bottom edges, then the three rows with their
 *   ends. The text follows from the state and from whether one plays or more.
 * Entry: the object. Exit: nothing.
 */
void QuestionBoxDraw(QuestionBox *o) {
    s32 i;
    s32 j;
    s32 text;

    SheetSpriteDrawLit(o->x - EDGE, o->y - EDGE, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_TOP_LEFT, FULL, FULL, 0, o->bright, 0);
    SheetSpriteDrawLit(o->x + RIGHT_EDGE, o->y - EDGE, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_TOP_RIGHT, FULL, FULL, 0, o->bright, 0);
    for (i = 0; i < WINDOW_WIDTH; i += 16) {
        SheetSpriteDrawLit(o->x + i, o->y - EDGE, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_TOP, FULL, FULL, 0, o->bright, 0);
        SheetSpriteDrawLit(o->x + i, o->y + BOTTOM_EDGE, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_BOTTOM, FULL, FULL, 0, o->bright, 0);
    }
    SheetSpriteDrawLit(o->x - EDGE, o->y + BOTTOM_EDGE, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_BOTTOM_LEFT, FULL, FULL, 0, o->bright, 0);
    SheetSpriteDrawLit(o->x + RIGHT_EDGE, o->y + BOTTOM_EDGE, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_BOTTOM_RIGHT, FULL, FULL, 0, o->bright, 0);
    for (i = 0; i < WINDOW_HEIGHT; i += 16) {
        SheetSpriteDrawLit(o->x - EDGE, o->y + i, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_LEFT, FULL, FULL, 0, o->bright, 0);
        SheetSpriteDrawLit(o->x + RIGHT_EDGE, o->y + i, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_RIGHT, FULL, FULL, 0, o->bright, 0);
        for (j = 0; j < WINDOW_WIDTH; j += 16) {
            SheetSpriteDrawLit(o->x + j, o->y + i, MemoryAddress(loaded_blocks[SLOT_WINDOW]), WINDOW_INSIDE, FULL, FULL, 0, o->bright, 0);
        }
    }
    if (o->state < 3) {
        text = 0;
    } else if (o->state < 5) {
        if (player_count == 1) {
            text = 1;
        } else {
            text = 2;
        }
    } else {
        text = o->state - 2;
        if (text >= 5) {
            text = 4;
        }
    }
    i = text;
    TextDrawColour(o->x, o->y, question_box_texts[i], 0, o->bright, 0);
    if (o->state == 1 || o->state == 6) {
        SheetSpriteDraw(o->x + 208, o->y + 32, MemoryAddress(loaded_blocks[SLOT_SPRITES]), (o->blink >= 8) + SPRITE_BUTTON, FULL, FULL, 0, 0);
    }
}

/*
 * @routine 80014AA4 QuestionBoxUpdate
 * WHAT IT DOES: Runs the window: it fades in and asks how many play, rises off
 *   the screen while the lines come and go, sinks back for the pak screen,
 *   and fades out in the end.
 * HOW: The state and the brightness are kept in pak_check_menu as well, through
 *   which the menu changes them. Fading takes every state but the first out;
 *   at full brightness each state does its own work.
 * Entry: the object. Exit: nothing; the state and brightness in pak_check_menu.
 */
void QuestionBoxUpdate(Object *arg) {
    QuestionBox *o = (QuestionBox *)arg;
    if (pak_check_menu.state != o->state) {
        o->state = pak_check_menu.state;
        o->bright = pak_check_menu.bright;
    }
    if (o->bright != BRIGHT) {
        if (o->state == BOX_FADE_IN) {
            o->bright += 0x20;
            if (o->bright == BRIGHT) {
                o->state = BOX_ASK;
            }
        } else {
            o->bright -= 0x30;
            if (o->bright <= 0) {
                o->bright = 0;
            }
        }
    } else {
        switch (o->state) {
        case BOX_ASK:
        case 6:
            o->blink = (o->blink + 1) & 0xF;
            break;
        case BOX_RISE:
            o->y -= 16;
            if (o->y == -92) {
                o->lines = ObjectMake(OnePlayerLineInit, 0, 99);
                SoundPlay(SND_SLIDE, VOLUME);
                o->state = BOX_WAIT;
            }
            break;
        case BOX_WAIT:
            if (current_task->step == STEP_LEFT) {
                o->state = BOX_SINK;
            }
            break;
        case BOX_SINK:
            o->y += 16;
            if (o->y == -28) {
                o->state = 5;
            }
            break;
        case 5:
        case 7:
        case BOX_GONE:
            break;
        }
    }
    if (o->bright == 0) {
        o->state = BOX_GONE;
    }
    pak_check_menu.state = o->state;
    pak_check_menu.bright = o->bright;
    if (o->state != BOX_GONE) {
        DrawQueueAdd(&front_draw_list, QuestionBoxDraw, o);
    }
}

/*
 * @routine 80014C7C QuestionBoxInit
 * WHAT IT DOES: Sets the window up in the middle of the screen, still dark.
 * HOW: Goes on with QuestionBoxUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void QuestionBoxInit(QuestionBox *o) {
    o->x = -112;
    o->y = -28;
    o->bright = 0;
    o->state = BOX_FADE_IN;
    ObjectSetUpdate(o, QuestionBoxUpdate);
}

/*
 * @routine 80014CB8 OnePlayerLineDraw
 * WHAT IT DOES: Draws the line for one player.
 * HOW: The plate, the number, the words and one head. The number is at three quarters
 *   size while the line arrives, then full size when it is the one pointed
 *   at, and half size and dim when it is not. The chosen line blinks by
 *   leaving out all but the heads every other frame.
 * Entry: the object. Exit: nothing.
 */
void OnePlayerLineDraw(PlayerLine *o) {
    s32 i;
    s16 bright;
    s16 scale;
    s16 number_x;
    s16 number_y;

    if (o->state == LINE_ARRIVE) {
        bright = BRIGHT;
        scale = 24;
        number_x = 16;
        number_y = 0;
    } else if (player_count == 1) {
        bright = BRIGHT;
        scale = 32;
        number_x = 12;
        number_y = 8;
    } else {
        bright = DIM;
        scale = 16;
        number_x = 20;
        number_y = -4;
    }
    if (choice_blink == 0 || (choice_blink & 1) || player_count != 1) {
        SheetSpriteDrawLit(o->x, o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_LINE, FULL, FULL, 0, bright, 0);
        if (scale == 32) {
            SheetSpriteDrawLit(o->x + number_x, o->y - number_y, MemoryAddress(loaded_blocks[SLOT_ICONS]), 0, scale, scale, 0, bright, 0);
        } else {
            SheetSpriteDrawHalfLit(o->x + number_x, o->y - number_y, MemoryAddress(loaded_blocks[SLOT_ICONS]), 0, bright);
        }
        TextDraw(o->x + 48, o->y + 4, one_player_text, 1, bright);
    }
    SheetSpriteDrawLit(o->x + 128, o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HEAD, FULL, FULL, 0, bright, 0);
}

/*
 * @routine 80014EF0 OnePlayerLineUpdate
 * WHAT IT DOES: The first line: it comes in from the right and stands, and
 *   once a line has been chosen goes out to the left.
 * HOW: 32 pixels a frame. On its way in it makes the line below, on its way
 *   out it sends it after, each two frames behind. When the chosen line is
 *   this one or the next, scene_signal lets the hand leave with it.
 * Entry: the object. Exit: nothing; scene_signal.
 */
void OnePlayerLineUpdate(PlayerLine *o) {
    PlayerLine *below;

    switch (o->state) {
    case LINE_ARRIVE:
        o->x -= 32;
        if (o->x == 112) {
            o->below = ObjectMake(TwoPlayerLineInit, 0, 99);
            SoundPlay(SND_SLIDE, VOLUME);
        }
        if (o->x == -80) {
            o->state = LINE_STAND;
        }
        break;
    case LINE_STAND:
        if (choice_blink == CHOSEN) {
            o->state = LINE_LEAVE;
            if (player_count == 1) {
                scene_signal = 1;
            }
        }
        break;
    case LINE_LEAVE:
        o->x -= 32;
        if (o->x == -112) {
            below = o->below;
            below->state = LINE_LEAVE;
            if (player_count == 2) {
                scene_signal = 1;
            }
        }
        break;
    }
    if (o->x < -264) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, OnePlayerLineDraw, o);
    }
}

/*
 * @routine 80015054 OnePlayerLineInit
 * WHAT IT DOES: Sets the first line up, off the screen to the right.
 * HOW: Goes on with OnePlayerLineUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void OnePlayerLineInit(PlayerLine *o) {
    o->x = 144;
    o->y = -24;
    o->state = LINE_ARRIVE;
    ObjectSetUpdate(o, OnePlayerLineUpdate);
}

/*
 * @routine 8001508C TwoPlayerLineDraw
 * WHAT IT DOES: Draws the line for two players.
 * HOW: As OnePlayerLineDraw, with two heads. The number is at three quarters
 *   size while the line arrives, then full size when it is the one pointed
 *   at, and half size and dim when it is not. The chosen line blinks by
 *   leaving out all but the heads every other frame.
 * Entry: the object. Exit: nothing.
 */
void TwoPlayerLineDraw(PlayerLine *o) {
    s32 i;
    s16 bright;
    s16 scale;
    s16 number_x;
    s16 number_y;

    if (o->state == LINE_ARRIVE) {
        bright = BRIGHT;
        scale = 24;
        number_x = 16;
        number_y = 0;
    } else if (player_count == 2) {
        bright = BRIGHT;
        scale = 32;
        number_x = 12;
        number_y = 8;
    } else {
        bright = DIM;
        scale = 16;
        number_x = 20;
        number_y = -4;
    }
    if (choice_blink == 0 || (choice_blink & 1) || player_count != 2) {
        SheetSpriteDrawLit(o->x, o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_LINE, FULL, FULL, 0, bright, 2);
        if (scale == 32) {
            SheetSpriteDrawLit(o->x + number_x, o->y - number_y, MemoryAddress(loaded_blocks[SLOT_ICONS]), 1, scale, scale, 0, bright, 0);
        } else {
            SheetSpriteDrawHalfLit(o->x + number_x, o->y - number_y, MemoryAddress(loaded_blocks[SLOT_ICONS]), 1, bright);
        }
        TextDraw(o->x + 48, o->y + 4, two_player_text, 1, bright);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawLit(o->x + i * 20 + 128, o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HEAD, FULL, FULL, 0, bright, 0);
    }
}

/*
 * @routine 800152D0 TwoPlayerLineUpdate
 * WHAT IT DOES: The second line: it comes in from the right, stands
 *   until the one above has left, and follows it.
 * HOW: 32 pixels a frame. On its way in it makes the line below, on its way
 *   out it sends it after, each two frames behind. When the chosen line is
 *   the next, scene_signal lets the hand leave with it.
 * Entry: the object. Exit: nothing; scene_signal.
 */
void TwoPlayerLineUpdate(PlayerLine *o) {
    PlayerLine *below;

    switch (o->state) {
    case LINE_ARRIVE:
        o->x -= 32;
        if (o->x == 112) {
            o->below = ObjectMake(ThreePlayerLineInit, 0, 99);
            SoundPlay(SND_SLIDE, VOLUME);
        }
        if (o->x == -80) {
            o->state = LINE_STAND;
        }
        break;
    case LINE_STAND:
        break;
    case LINE_LEAVE:
        o->x -= 32;
        if (o->x == -112) {
            below = o->below;
            below->state = LINE_LEAVE;
            if (player_count == 3) {
                scene_signal = 1;
            }
        }
        break;
    }
    if (o->x < -264) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, TwoPlayerLineDraw, o);
    }
}

/*
 * @routine 80015404 TwoPlayerLineInit
 * WHAT IT DOES: Sets the second line up, off the screen to the right.
 * HOW: Goes on with TwoPlayerLineUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void TwoPlayerLineInit(PlayerLine *o) {
    o->x = 144;
    o->y = 8;
    o->state = LINE_ARRIVE;
    ObjectSetUpdate(o, TwoPlayerLineUpdate);
}

/*
 * @routine 8001543C ThreePlayerLineDraw
 * WHAT IT DOES: Draws the line for three players.
 * HOW: As OnePlayerLineDraw, with three heads. The number is at three quarters
 *   size while the line arrives, then full size when it is the one pointed
 *   at, and half size and dim when it is not. The chosen line blinks by
 *   leaving out all but the heads every other frame.
 * Entry: the object. Exit: nothing.
 */
void ThreePlayerLineDraw(PlayerLine *o) {
    s32 i;
    s16 bright;
    s16 scale;
    s16 number_x;
    s16 number_y;

    if (o->state == LINE_ARRIVE) {
        bright = BRIGHT;
        scale = 24;
        number_x = 16;
        number_y = 0;
    } else if (player_count == 3) {
        bright = BRIGHT;
        scale = 32;
        number_x = 12;
        number_y = 8;
    } else {
        bright = DIM;
        scale = 16;
        number_x = 20;
        number_y = -4;
    }
    if (choice_blink == 0 || (choice_blink & 1) || player_count != 3) {
        SheetSpriteDrawLit(o->x, o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_LINE, FULL, FULL, 0, bright, 3);
        if (scale == 32) {
            SheetSpriteDrawLit(o->x + number_x, o->y - number_y, MemoryAddress(loaded_blocks[SLOT_ICONS]), 2, scale, scale, 0, bright, 0);
        } else {
            SheetSpriteDrawHalfLit(o->x + number_x, o->y - number_y, MemoryAddress(loaded_blocks[SLOT_ICONS]), 2, bright);
        }
        TextDraw(o->x + 48, o->y + 4, three_player_text, 1, bright);
    }
    for (i = 0; i < 3; i++) {
        SheetSpriteDrawLit(o->x + i * 20 + 128, o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HEAD, FULL, FULL, 0, bright, 0);
    }
}

/*
 * @routine 80015680 ThreePlayerLineUpdate
 * WHAT IT DOES: The third line: it comes in from the right, stands
 *   until the one above has left, and follows it.
 * HOW: 32 pixels a frame. On its way in it makes the line below, on its way
 *   out it sends it after, each two frames behind. When the chosen line is
 *   the next, scene_signal lets the hand leave with it.
 * Entry: the object. Exit: nothing; scene_signal.
 */
void ThreePlayerLineUpdate(PlayerLine *o) {
    PlayerLine *below;

    switch (o->state) {
    case LINE_ARRIVE:
        o->x -= 32;
        if (o->x == 112) {
            o->below = ObjectMake(FourPlayerLineInit, 0, 99);
            SoundPlay(SND_SLIDE, VOLUME);
        }
        if (o->x == -80) {
            o->state = LINE_STAND;
        }
        break;
    case LINE_STAND:
        break;
    case LINE_LEAVE:
        o->x -= 32;
        if (o->x == -112) {
            below = o->below;
            below->state = LINE_LEAVE;
            if (player_count == 4) {
                scene_signal = 1;
            }
        }
        break;
    }
    if (o->x < -264) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ThreePlayerLineDraw, o);
    }
}

/*
 * @routine 800157B4 ThreePlayerLineInit
 * WHAT IT DOES: Sets the third line up, off the screen to the right.
 * HOW: Goes on with ThreePlayerLineUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void ThreePlayerLineInit(PlayerLine *o) {
    o->x = 144;
    o->y = 40;
    o->state = LINE_ARRIVE;
    ObjectSetUpdate(o, ThreePlayerLineUpdate);
}

/*
 * @routine 800157EC FourPlayerLineDraw
 * WHAT IT DOES: Draws the line for four players.
 * HOW: As OnePlayerLineDraw, with four heads. The number is at three quarters
 *   size while the line arrives, then full size when it is the one pointed
 *   at, and half size and dim when it is not. The chosen line blinks by
 *   leaving out all but the heads every other frame.
 * Entry: the object. Exit: nothing.
 */
void FourPlayerLineDraw(PlayerLine *o) {
    s32 i;
    s16 bright;
    s16 scale;
    s16 number_x;
    s16 number_y;

    if (o->state == LINE_ARRIVE) {
        bright = BRIGHT;
        scale = 24;
        number_x = 16;
        number_y = 0;
    } else if (player_count == 4) {
        bright = BRIGHT;
        scale = 32;
        number_x = 12;
        number_y = 8;
    } else {
        bright = DIM;
        scale = 16;
        number_x = 20;
        number_y = -4;
    }
    if (choice_blink == 0 || (choice_blink & 1) || player_count != 4) {
        SheetSpriteDrawLit(o->x, o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_LINE, FULL, FULL, 0, bright, 4);
        if (scale == 32) {
            SheetSpriteDrawLit(o->x + number_x, o->y - number_y, MemoryAddress(loaded_blocks[SLOT_ICONS]), 3, scale, scale, 0, bright, 0);
        } else {
            SheetSpriteDrawHalfLit(o->x + number_x, o->y - number_y, MemoryAddress(loaded_blocks[SLOT_ICONS]), 3, bright);
        }
        TextDraw(o->x + 48, o->y + 4, four_player_text, 1, bright);
    }
    for (i = 0; i < 4; i++) {
        SheetSpriteDrawLit(o->x + i * 20 + 128, o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HEAD, FULL, FULL, 0, bright, 0);
    }
}

/*
 * @routine 80015A30 FourPlayerLineUpdate
 * WHAT IT DOES: The fourth line: as the third, but it makes the hand once it
 *   stands, and tells the menu when it has left.
 * HOW: 32 pixels a frame.
 * Entry: the object. Exit: nothing; the task's step.
 */
void FourPlayerLineUpdate(PlayerLine *o) {
    switch (o->state) {
    case LINE_ARRIVE:
        o->x -= 32;
        if (o->x == -80) {
            o->state = LINE_STAND;
            ObjectMake(PlayerHandInit, 0, 99);
        }
        break;
    case LINE_STAND:
        break;
    case LINE_LEAVE:
        o->x -= 32;
        break;
    }
    if (o->x < -264) {
        ObjectFree(o);
        current_task->step = STEP_LEFT;
    } else {
        DrawQueueAdd(&front_draw_list, FourPlayerLineDraw, o);
    }
}

/*
 * @routine 80015B20 FourPlayerLineInit
 * WHAT IT DOES: Sets the fourth line up, off the screen to the right.
 * HOW: Goes on with FourPlayerLineUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void FourPlayerLineInit(PlayerLine *o) {
    o->x = 144;
    o->y = 72;
    o->state = LINE_ARRIVE;
    ObjectSetUpdate(o, FourPlayerLineUpdate);
}

/*
 * @routine 80015B58 PlayerHandDraw
 * WHAT IT DOES: Draws the hand beside the line for as many as play.
 * HOW: The lines are 32 apart.
 * Entry: the object. Exit: nothing.
 */
void PlayerHandDraw(PlayerHand *o) {
    SheetSpriteDrawLit(o->x, o->y + player_count * 32 - 32, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HAND, FULL, FULL, 0, o->bright, 0);
}

/*
 * @routine 80015BD8 PlayerHandUpdate
 * WHAT IT DOES: Fades the hand in, tells the menu that a line may be chosen,
 *   and takes the hand out to the left with the chosen line.
 * HOW: scene_signal says when that line leaves.
 * Entry: the object. Exit: nothing; the task's step.
 */
void PlayerHandUpdate(PlayerHand *o) {
    if (o->bright != BRIGHT) {
        o->bright += 0x28;
        if (o->bright >= BRIGHT) {
            o->bright = BRIGHT;
            current_task->step = STEP_CHOOSE;
        }
    } else if (scene_signal != 0) {
        o->x -= 32;
    }
    if (o->x < -144) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, PlayerHandDraw, o);
    }
}

/*
 * @routine 80015C84 PlayerHandInit
 * WHAT IT DOES: Sets the hand up beside the lines, still dark.
 * HOW: Goes on with PlayerHandUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void PlayerHandInit(PlayerHand *o) {
    o->x = -104;
    o->y = -20;
    o->bright = 0;
    ObjectSetUpdate(o, PlayerHandUpdate);
}
