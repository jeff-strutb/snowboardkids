/* What the screen shows on which the players choose their riders: the window
 * with the question, the row of faces and the hands under it, a panel for
 * each player with the rider's ways, and the mark that flies to the panel once
 * a rider is taken. */
#include "sbk.h"
#include "save.h"

#define PLAYERS 4
#define RIDERS_OPEN 5          /* those everyone may choose */
#define HIDDEN_RIDER 5         /* one more, once a game has him */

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

#define SPRITE_BUTTON 5        /* the A button, and pressed */
#define SPRITE_PANEL_RIGHT 12
#define SPRITE_MARK 13         /* on the panel of a player who has chosen */
#define SPRITE_HAND 18
#define SPRITE_YES 23
#define SPRITE_NO 24
#define SPRITE_PANEL_LEFT 35
#define SPRITE_PANEL_MIDDLE 36
#define SPRITE_STAR 37
#define SPRITE_HALF_STAR 38
#define SPRITE_FACE 0x37       /* one for each rider */
#define SPRITE_FACE_SMILE 0x3D
#define SPRITE_FACE_TAKEN 0x41 /* these in the icons */
#define SPRITE_NAME 0x91
#define SPRITE_NOBODY 0x90

/* the window */
#define BOX_FADE_IN 0
#define BOX_CHOOSE 1
#define BOX_FADE_OUT 2
#define BOX_AWAY 3
#define BOX_IS_THIS_OK 4
#define BOX_GONE 8

/* the panels */
#define PANELS_MOVE 1
#define PANELS_THERE 2
#define PANELS_LEAVE 3
#define PANELS_GONE 4

/* the row of faces */
#define FACES_HIDDEN 0
#define FACES_ARRIVE 1
#define FACES_STAND 2

/* the mark */
#define MARK_NONE 0
#define MARK_START 1
#define MARK_FLY 2
#define MARK_THERE 3
#define MARK_X 56              /* where on the panel it comes to rest */
#define MARK_Y 24

typedef struct RiderBox {
    OBJECT_HEAD(RiderBox);
    s16 x;           /* 0x18 */
    s16 y;
    s16 bright;      /* 0x1C */
    s16 hand_bright;
    u8 state;        /* 0x20 */
    u8 blink;
    u8 answer;       /* 0 yes, 1 no */
    u8 pulse;
} RiderBox;

typedef struct RiderPanels {
    OBJECT_HEAD(RiderPanels);
    s16 x[PLAYERS];  /* 0x18 */
    s16 y[PLAYERS];  /* 0x20 */
    u16 across;      /* 0x28: the slope they leave on */
    u16 down;
    u16 error;
    u16 pad2E;
    u8 state;        /* 0x30 */
} RiderPanels;

typedef struct FaceRow {
    OBJECT_HEAD(FaceRow);
    s16 x;           /* 0x18 */
    s16 y;
    s16 rest_x;      /* 0x1C: where it stops */
    s16 unread_x; /* -72 and 18; set and never read */
    s16 unread_y;
    u8 hidden_open;  /* 0x22: the sixth face is shown */
    u8 last_open; /* 0x23: always 0: there is no seventh rider */
    u8 state;        /* 0x24 */
    u8 blink;
    s16 unread; /* 0x26: set and never read */
} FaceRow;

typedef struct RiderHands {
    OBJECT_HEAD(RiderHands);
    s16 x[PLAYERS];  /* 0x18 */
    s16 y;           /* 0x20 */
    s16 first_x;     /* 0x22: under the first face */
    s16 bright;      /* 0x24 */
    u8 state;        /* 0x26 */
    u8 pulse;
} RiderHands;

typedef struct RiderFacts {
    OBJECT_HEAD(RiderFacts);
    s16 x[PLAYERS];      /* 0x18: the panels' places */
    s16 y[PLAYERS];      /* 0x20 */
    u8 pad28[4];
    u8 blink[PLAYERS];   /* 0x2C */
    u8 smiles[PLAYERS];  /* 0x30 */
} RiderFacts;

typedef struct ChosenMarks {
    OBJECT_HEAD(ChosenMarks);
    s16 x[PLAYERS];        /* 0x18 */
    s16 y[PLAYERS];        /* 0x20 */
    s16 far_x[PLAYERS];    /* 0x28: the way it has to go */
    s16 far_y[PLAYERS];    /* 0x30 */
    s16 error[PLAYERS];    /* 0x38 */
    s16 size[PLAYERS];     /* 0x40: its scale, 32 for full */
    s16 step_x[PLAYERS];   /* 0x48: 1 or -1 */
    s16 steps[PLAYERS];    /* 0x50: made so far */
    s16 speed[PLAYERS];    /* 0x58: steps a frame */
    u8 steep[PLAYERS];     /* 0x60: it is further down than across */
    u8 grow_every[PLAYERS]; /* 0x64: steps between two sizes */
    u8 state[PLAYERS];     /* 0x68 */
} ChosenMarks;

/* what the objects of this screen and its task tell each other */
typedef struct RiderScreen {
    u8 box;             /* 0x00 */
    u8 panels;
    u8 hands;           /* 0x02: 0 not shown */
    u8 mark[PLAYERS];   /* 0x03 */
    s16 bright;         /* 0x08: the window's */
    s16 hand_bright;
    u8 answer;          /* 0x0C */
    u8 pulse;
    u8 first_open; /* 0x0E: the row's first place, the hidden rider's, may be taken */
    u8 last_open; /* and one past its last */
    u16 across;         /* 0x10 */
    u16 down;
} RiderScreen;

extern u16 rider_box_texts[2][28];     /* the window's two texts */
extern u8 rider_gifts[][3];        /* each rider's three gifts, in half stars */
extern u16 rider_ages[];          /* and age */
extern u16 rider_hand_sprites[PLAYERS][4]; /* the hands, by player and who shares the place */
extern FaceRow *menu_object_b;
extern RiderPanels *menu_object_c;
extern RiderHands *board_levels_object;
extern RiderScreen rider_menu;
extern s8 menu_places[PLAYERS];    /* the face each player's hand is under */
extern s16 loaded_blocks[];          /* what each loaded file is known by */
extern u8 player_count;             /* how many play */
extern s32 scene_signal;
extern void *front_draw_list;          /* what is to be drawn in front this frame */

void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 sprite, u16 scale_x, u16 scale_y, s32 flip_x, s32 flip_y);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 sprite, u16 scale_x, u16 scale_y, s32 flip, s32 bright, s32 palette);
void SheetSpriteDrawFull(s16 x, s16 y, void *sheet, u16 sprite, s32 flip, u16 bright);
void TextDrawColour(s16 x, s16 y, u16 *text, u8 small, s32 bright, u16 palette);
void AsciiTextDraw(s16 x, s16 y, u8 *text, u16 palette, s32 bright);
void *MemoryAddress(s32 file);
void DrawQueueAdd();
void ObjectSetUpdate();
int sprintf(char *out, const char *format, ...);

/*
 * @routine 800171F0 RiderBoxDraw
 * WHAT IT DOES: Draws the window with its text: that a rider is to be chosen,
 *   or whether this one is right, with the two answers and the hand.
 * HOW: As QuestionBoxDraw. The lit answer is bright and the other dim, unless
 *   the whole window is darker.
 * Entry: the object. Exit: nothing.
 */
void RiderBoxDraw(Object *arg) {
    RiderBox *o = (RiderBox *)arg;
    s32 i;
    s32 j;
    s32 text;
    u16 bright;

    if (o->state != BOX_AWAY) {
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
        } else {
            text = 1;
        }
        i = text;
        TextDrawColour(o->x, o->y, rider_box_texts[i], 0, o->bright, 0);
        if (o->state == BOX_IS_THIS_OK) {
            if (o->bright != BRIGHT) {
                bright = o->bright;
            } else if (o->answer != 0) {
                bright = DIM;
            } else {
                bright = BRIGHT;
            }
            SheetSpriteDrawLit(o->x + 76, o->y + 16, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_YES, FULL, FULL, 0, bright, 0);
            if (o->bright < DIM) {
                bright = o->bright;
            } else if (o->answer != 0) {
                bright = BRIGHT;
            } else {
                bright = DIM;
            }
            SheetSpriteDrawLit(o->x + 76, o->y + 32, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_NO, FULL, FULL, 0, bright, 0);
            if (o->bright != BRIGHT) {
                bright = o->bright;
            } else {
                bright = o->hand_bright;
            }
            SheetSpriteDrawLit(o->x + 76, o->y + o->answer * 16 + 16, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HAND, FULL, FULL, 0, bright, 0);
        }
        if (o->state == BOX_CHOOSE) {
            SheetSpriteDraw(o->x + 208, o->y + 32, MemoryAddress(loaded_blocks[SLOT_SPRITES]), (o->blink >= 8) + SPRITE_BUTTON, FULL, FULL, 0, 0);
        }
    }
}

/*
 * @routine 800177F8 RiderBoxUpdate
 * WHAT IT DOES: Runs the window: fades it in and out and lets its button blink
 *   or its hand glow. When it goes the first time it sends the panels down.
 * HOW: The task changes the state through rider_menu and gives the brightness
 *   and the glow to start from. The first frame of fading out is also its
 *   last: it is away from the next frame on, however bright it was.
 * Entry: the object. Exit: nothing; rider_menu, and 99 in scene_signal when it
 *   goes.
 */
void RiderBoxUpdate(Object *arg) {
    RiderBox *o = (RiderBox *)arg;

    if (rider_menu.box != o->state) {
        o->state = rider_menu.box;
        o->bright = rider_menu.bright;
        o->pulse = rider_menu.pulse;
        o->hand_bright = rider_menu.hand_bright;
    }
    if (rider_menu.answer != o->answer) {
        o->answer = rider_menu.answer;
    }
    if (o->bright != BRIGHT && o->state != BOX_FADE_IN) {
        if (o->state == BOX_IS_THIS_OK || o->state == BOX_CHOOSE) {
            o->bright += 0x30;
            if (o->bright >= BRIGHT) {
                o->bright = BRIGHT;
            }
        } else {
            o->bright -= 0x30;
            if (o->bright <= 0) {
                o->bright = 0;
            }
        }
    } else {
        switch (o->state) {
        case BOX_CHOOSE:
            o->blink = (o->blink + 1) & 0xF;
            break;
        case BOX_FADE_OUT:
            o->bright -= 0x25;
            if (o->bright <= 0) {
                o->bright = 0;
            }
            o->state = BOX_AWAY;
            rider_menu.panels = PANELS_MOVE;
            scene_signal = 99;
            break;
        case BOX_IS_THIS_OK:
            if (o->pulse < 16) {
                o->hand_bright -= 9;
            } else {
                o->hand_bright += 9;
            }
            o->pulse = (o->pulse + 1) & 0x1F;
            break;
        case BOX_FADE_IN:
        case BOX_AWAY:
            break;
        }
    }
    rider_menu.box = o->state;
    rider_menu.bright = o->bright;
    if (o->state != BOX_GONE) {
        DrawQueueAdd(&front_draw_list, RiderBoxDraw, o);
    }
}

/*
 * @routine 800179D4 RiderBoxInit
 * WHAT IT DOES: Sets the window up in the middle of the screen, still dark.
 * HOW: Goes on with RiderBoxUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void RiderBoxInit(RiderBox *o) {
    o->x = -112;
    o->y = -28;
    o->bright = 0;
    o->state = BOX_FADE_IN;
    ObjectSetUpdate(o, RiderBoxUpdate);
}

/*
 * @routine 80017A10 RiderPanelsDraw
 * WHAT IT DOES: Draws the four panels with the players' numbers.
 * HOW: The places of those who do not play are dim, with a picture over them.
 * Entry: the object. Exit: nothing.
 */
void RiderPanelsDraw(Object *arg) {
    RiderPanels *o = (RiderPanels *)arg;
    s32 i;
    s32 bright;
    char text[16];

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
            continue;
        }
        SheetSpriteDrawLit(o->x[i] + 2, o->y[i] + 20, MemoryAddress(loaded_blocks[SLOT_ICONS]), SPRITE_NOBODY, FULL, FULL, 0, 0xF0, 0);
    }
}

/*
 * @routine 80017C34 RiderPanelsUpdate
 * WHAT IT DOES: Moves the lower two panels down out of the way of the faces,
 *   and then has the faces come in.
 * HOW: 8 pixels a frame. The task changes the state through rider_menu. The
 *   way out is run by ChosenMarksUpdate.
 * Entry: the object. Exit: nothing; the state in rider_menu.
 */
void RiderPanelsUpdate(Object *arg) {
    RiderPanels *o = (RiderPanels *)arg;
    FaceRow *faces;

    faces = menu_object_b;
    if (rider_menu.panels != o->state) {
        o->state = rider_menu.panels;
        o->across = rider_menu.across;
        o->down = rider_menu.down;
    }
    switch (o->state) {
    case PANELS_MOVE:
        o->y[1] += 8;
        o->y[3] += 8;
        if (o->y[3] == 36) {
            o->state = PANELS_THERE;
            faces->state = FACES_ARRIVE;
        }
        break;
    case 0:
    case PANELS_THERE:
    case PANELS_LEAVE:
    case PANELS_GONE:
        break;
    }
    rider_menu.panels = o->state;
    DrawQueueAdd(&front_draw_list, RiderPanelsDraw, o);
}

/*
 * @routine 80017D08 RiderPanelsInit
 * WHAT IT DOES: Sets the four panels up where the pak screen left them.
 * HOW: Goes on with RiderPanelsUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void RiderPanelsInit(RiderPanels *o) {
    o->x[0] = -136;
    o->y[0] = -96;
    o->x[1] = -136;
    o->y[1] = 4;
    o->x[2] = 4;
    o->y[2] = -96;
    o->x[3] = 4;
    o->y[3] = 4;
    o->across = 140;
    o->down = 68;
    o->state = 0;
    ObjectSetUpdate(o, RiderPanelsUpdate);
}

/*
 * @routine 80017D6C FaceRowDraw
 * WHAT IT DOES: Draws the row of faces.
 * HOW: A rider who is taken has his own dim picture; the others change between
 *   two. The sixth stands to the left of the five when it is open.
 * Entry: the object. Exit: nothing.
 */
void FaceRowDraw(Object *arg) {
    FaceRow *o = (FaceRow *)arg;
    s32 i;
    s32 j;
    s32 unused[1];
    u16 bright;
    u16 sprite;
    u8 slot;

    if (o->state != FACES_HIDDEN) {
        for (i = 0; i < RIDERS_OPEN; i++) {
            bright = BRIGHT;
            for (j = 0; j < player_count; j++) {
                if (i == riders[j].chosen_character && riders[j].menu_stage != 0) {
                    bright = DIM;
                    sprite = i + SPRITE_FACE_TAKEN;
                    slot = SLOT_ICONS;
                    break;
                }
            }
            if (bright != DIM) {
                slot = SLOT_SPRITES;
                if (o->blink < 10) {
                    sprite = i + SPRITE_FACE;
                } else {
                    sprite = i + SPRITE_FACE_SMILE;
                }
            }
            SheetSpriteDrawFull(o->x + i * 32, o->y, MemoryAddress(loaded_blocks[slot]), sprite, 0, bright);
        }
        if (o->hidden_open != 0) {
            bright = BRIGHT;
            for (j = 0; j < player_count; j++) {
                if (riders[j].chosen_character == HIDDEN_RIDER && riders[j].menu_stage != 0) {
                    bright = DIM;
                    sprite = HIDDEN_RIDER + SPRITE_FACE_TAKEN;
                    slot = SLOT_ICONS;
                    break;
                }
            }
            if (bright != DIM) {
                slot = SLOT_SPRITES;
                if (o->blink < 10) {
                    sprite = HIDDEN_RIDER + SPRITE_FACE;
                } else {
                    sprite = HIDDEN_RIDER + SPRITE_FACE_SMILE;
                }
            }
            SheetSpriteDrawFull(o->x - 32, o->y, MemoryAddress(loaded_blocks[slot]), sprite, 0, bright);
        }
    }
}

/*
 * @routine 80017F94 FaceRowUpdate
 * WHAT IT DOES: Brings the row of faces in from the right and then lets the
 *   hands appear.
 * HOW: 16 pixels a frame. The faces change every 10 frames.
 * Entry: the object. Exit: nothing; the hands' state in rider_menu.
 */
void FaceRowUpdate(FaceRow *o) {
    switch (o->state) {
    case FACES_HIDDEN:
        break;
    case FACES_ARRIVE:
        o->x -= 16;
        if (o->x <= o->rest_x) {
            o->state = FACES_STAND;
            o->x = o->rest_x;
        }
        break;
    case FACES_STAND:
        rider_menu.hands = 1;
        break;
    case 3:
        break;
    }
    if (o->state != FACES_HIDDEN) {
        o->blink = (o->blink + 1) % 20;
    }
    DrawQueueAdd(&front_draw_list, FaceRowDraw, o);
}

/*
 * @routine 80018060 FaceRowInit
 * WHAT IT DOES: Sets the row of faces up, off the screen to the right.
 * HOW: The sixth rider is shown when any player's game has him; the row then
 *   stops 16 pixels further right. Goes on with FaceRowUpdate.
 * Entry: the object. Exit: nothing; rider_menu says whether the sixth is shown.
 */
void FaceRowInit(Object *arg) {
    FaceRow *o = (FaceRow *)arg;
    s32 i;

    o->rest_x = -80;
    o->x = 184;
    o->y = -16;
    o->unread_x = -72;
    o->unread_y = 18;
    o->unread = 0;
    o->state = FACES_HIDDEN;
    o->blink = 0;
    o->hidden_open = 0;
    o->last_open = 0;
    for (i = 0; i < player_count; i++) {
        o->hidden_open |= save_records[i].extras & 1;
        rider_menu.first_open = o->hidden_open;
        rider_menu.last_open = o->last_open;
    }
    if (o->hidden_open == 1) {
        o->rest_x = -64;
    } else {
        o->rest_x = -80;
    }
    ObjectSetUpdate(o, FaceRowUpdate);
}

/*
 * @routine 80018134 RiderHandsDraw
 * WHAT IT DOES: Draws each player's hand under the face it points at.
 * HOW: Full bright once the rider is taken, else glowing. Where hands share a
 *   face each has a picture that leaves room for the others: it follows from
 *   whether one of the first and third, and one of the second and fourth
 *   player is there too.
 * Entry: the object. Exit: nothing.
 */
void RiderHandsDraw(Object *arg) {
    RiderHands *o = (RiderHands *)arg;
    s32 i;
    s32 j;
    s32 with_odd;
    s32 with_even;
    u16 bright;

    if (o->state != 0) {
        for (i = 0; i < player_count; i++) {
            with_odd = 0;
            with_even = 0;
            if (riders[i].menu_stage != 0) {
                bright = BRIGHT;
            } else {
                bright = o->bright;
            }
            for (j = 0; j < player_count; j++) {
                if (j != i && menu_places[i] == menu_places[j]) {
                    if (!(j & 1)) {
                        with_odd = 1;
                    } else {
                        with_even = 2;
                    }
                }
            }
            SheetSpriteDrawLit(o->x[i], o->y, MemoryAddress(loaded_blocks[SLOT_SPRITES]), rider_hand_sprites[i][with_odd + with_even], FULL, FULL, 0, bright, 0);
        }
    }
}

/*
 * @routine 800182A4 RiderHandsUpdate
 * WHAT IT DOES: Puts each player's hand under the chosen face and lets the
 *   hands glow.
 * HOW: The faces are 32 apart; the sixth rider's hand is at the first place.
 *   The brightness goes 16 frames down and 16 up.
 * Entry: the object. Exit: nothing; the state in rider_menu.
 */
void RiderHandsUpdate(Object *arg) {
    RiderHands *o = (RiderHands *)arg;
    s32 i;

    if (rider_menu.hands != o->state) {
        o->state = rider_menu.hands;
    }
    if (o->state != 0) {
        for (i = 0; i < player_count; i++) {
            if (riders[i].chosen_character < RIDERS_OPEN) {
                o->x[i] = menu_places[i] * 32 + o->first_x;
            } else if (riders[i].chosen_character == HIDDEN_RIDER) {
                o->x[i] = o->first_x;
            }
        }
        if (o->pulse < 16) {
            o->bright -= 9;
        } else {
            o->bright += 9;
        }
        o->pulse = (o->pulse + 1) & 0x1F;
    }
    rider_menu.hands = o->state;
    DrawQueueAdd(&front_draw_list, RiderHandsDraw, o);
}

/*
 * @routine 800183DC RiderHandsInit
 * WHAT IT DOES: Sets the hands up, not shown yet.
 * HOW: 16 pixels further right when the games have the sixth rider and nothing
 *   else of the extras. FaceRowInit looks at the one bit only, so with
 *   more extras the hands are off by 16. Goes on with RiderHandsUpdate.
 * Entry: the object. Exit: nothing.
 */
void RiderHandsInit(Object *arg) {
    RiderHands *o = (RiderHands *)arg;
    s32 i;
    s32 extras;

    extras = 0;
    for (i = 0; i < player_count; i++) {
        extras |= save_records[i].extras;
    }
    if (extras == 1) {
        o->first_x = -96;
    } else {
        o->first_x = -112;
    }
    for (i = 0; i < player_count; i++) {
        o->x[i] = menu_places[i] * 32 + o->first_x;
    }
    o->y = -24;
    o->state = 0;
    o->bright = BRIGHT;
    ObjectSetUpdate(o, RiderHandsUpdate);
}

/*
 * @routine 800184C8 RiderFactsDraw
 * WHAT IT DOES: Draws on each player's panel the rider the hand points at:
 *   face, name, age, and three gifts in stars.
 * HOW: Only once the hands are shown. A gift is a number of half stars. The
 *   sixth rider's age is two question marks.
 * Entry: the object. Exit: nothing.
 */
void RiderFactsDraw(Object *arg) {
    RiderFacts *o = (RiderFacts *)arg;
    RiderHands *hands;
    s32 i;
    s32 j;
    s32 star_x;
    char text[4];
    u16 sprite;
    u8 slot;

    hands = board_levels_object;
    if (hands->state != 0) {
        for (i = 0; i < player_count; i++) {
            star_x = 0;
            j = 0;
            if (riders[i].menu_stage == 0) {
                slot = SLOT_SPRITES;
                if (o->blink[i] >= 11) {
                    o->smiles[i] = 1;
                } else {
                    o->smiles[i] = 0;
                }
                if (o->smiles[i] != 0) {
                    sprite = riders[i].chosen_character + SPRITE_FACE_SMILE;
                } else {
                    sprite = riders[i].chosen_character + SPRITE_FACE;
                }
            } else {
                slot = SLOT_ICONS;
                sprite = riders[i].chosen_character + SPRITE_FACE_TAKEN;
            }
            SheetSpriteDrawFull(o->x[i] + 6, o->y[i] + 13, MemoryAddress(loaded_blocks[slot]), sprite, 0, BRIGHT);
            SheetSpriteDraw(o->x[i] + 2, o->y[i] + 40, MemoryAddress(loaded_blocks[SLOT_ICONS]), riders[i].chosen_character + SPRITE_NAME, FULL, FULL, 0, 0);
            if (riders[i].chosen_character == HIDDEN_RIDER) {
                text[0] = '?';
                text[1] = '?';
                text[2] = 0;
            } else {
                sprintf(text, "%d", rider_ages[riders[i].chosen_character]);
            }
            AsciiTextDraw(o->x[i] + 112, o->y[i] + 13, text, 0, BRIGHT);
            for (; j < rider_gifts[riders[i].chosen_character][0] / 2; j++) {
                SheetSpriteDraw(o->x[i] + star_x + 93, o->y[i] + 22, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_STAR, FULL, FULL, 0, 0);
                star_x += 12;
            }
            if (rider_gifts[riders[i].chosen_character][0] & 1) {
                SheetSpriteDraw(o->x[i] + star_x + 93, o->y[i] + 22, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HALF_STAR, FULL, FULL, 0, 0);
            }
            star_x = 0;
            for (j = 0; j < rider_gifts[riders[i].chosen_character][1] / 2; j++) {
                SheetSpriteDraw(o->x[i] + star_x + 93, o->y[i] + 34, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_STAR, FULL, FULL, 0, 0);
                star_x += 12;
            }
            if (rider_gifts[riders[i].chosen_character][1] & 1) {
                SheetSpriteDraw(o->x[i] + star_x + 93, o->y[i] + 34, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HALF_STAR, FULL, FULL, 0, 0);
            }
            star_x = 0;
            for (j = 0; j < rider_gifts[riders[i].chosen_character][2] / 2; j++) {
                SheetSpriteDraw(o->x[i] + star_x + 93, o->y[i] + 46, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_STAR, FULL, FULL, 0, 0);
                star_x += 12;
            }
            if (rider_gifts[riders[i].chosen_character][2] & 1) {
                SheetSpriteDraw(o->x[i] + star_x + 93, o->y[i] + 46, MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_HALF_STAR, FULL, FULL, 0, 0);
            }
        }
    }
}

/*
 * @routine 80018AA0 RiderFactsUpdate
 * WHAT IT DOES: Keeps the riders' faces and facts on the panels.
 * HOW: Copies the panels' places; the face changes over 20 frames until the
 *   rider is taken.
 * Entry: the object. Exit: nothing.
 */
void RiderFactsUpdate(Object *arg) {
    RiderFacts *o = (RiderFacts *)arg;
    s32 i;
    s32 period;
    RiderPanels *panels;

    panels = menu_object_c;
    period = 20;
    for (i = 0; i < PLAYERS; i++) {
        o->x[i] = panels->x[i];
        o->y[i] = panels->y[i];
        if (riders[i].menu_stage == 0) {
            o->blink[i] = (o->blink[i] + 1) % period;
        }
    }
    DrawQueueAdd(&front_draw_list, RiderFactsDraw, o);
}

/*
 * @routine 80018B6C RiderFactsInit
 * WHAT IT DOES: Sets the riders' faces and facts up.
 * HOW: Goes on with RiderFactsUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void RiderFactsInit(RiderFacts *o) {
    o->x[0] = -136;
    o->y[0] = -96;
    o->x[1] = -136;
    o->y[1] = 36;
    o->x[2] = 4;
    o->y[2] = -96;
    o->x[3] = 4;
    o->y[3] = 36;
    ObjectSetUpdate(o, RiderFactsUpdate);
}

/*
 * @routine 80018BC0 ChosenMarksDraw
 * WHAT IT DOES: Draws the mark of each player who has chosen a rider.
 * HOW: At the size it has grown to.
 * Entry: the object. Exit: nothing.
 */
void ChosenMarksDraw(Object *arg) {
    ChosenMarks *o = (ChosenMarks *)arg;
    s32 i;

    for (i = 0; i < player_count; i++) {
        if (riders[i].menu_stage != 0) {
            SheetSpriteDraw(o->x[i], o->y[i], MemoryAddress(loaded_blocks[SLOT_SPRITES]), SPRITE_MARK, o->size[i], o->size[i], 0, 0);
        }
    }
}

/*
 * @routine 80018C80 ChosenMarksUpdate
 * WHAT IT DOES: Flies a mark from the rider just taken to the player's panel,
 *   growing on its way; and in the end takes panels and marks off the screen.
 * HOW: The way is a line drawn step by step: one along its longer side each
 *   step, one along the other when the error passes the longer side; a
 *   quarter of it a frame, one size more each 32nd. It ends early where the
 *   mark belongs on the panel. The task starts it with state 1 in rider_menu.
 *   The panels leave on their slope, 16 steps a frame, the way PakPanelsUpdate
 *   brought them in, with the marks kept in place on them.
 * Entry: the object. Exit: nothing; the marks' states in rider_menu, the
 *   panels moved.
 */
void ChosenMarksUpdate(Object *arg) {
    ChosenMarks *o = (ChosenMarks *)arg;
    s32 i;
    s32 j;
    s32 step;
    s16 end_x;
    s16 end_y;
    s16 start_x;
    s16 way;
    s16 step_x;
    s16 step_y;
    RiderPanels *panels;

    panels = menu_object_c;
    for (i = 0; i < player_count; i++) {
        if (rider_menu.mark[i] != o->state[i]) {
            o->state[i] = rider_menu.mark[i];
        }
        switch (o->state[i]) {
        case MARK_NONE:
            break;
        case MARK_START:
            if (riders[i].chosen_character < RIDERS_OPEN) {
                start_x = riders[i].chosen_character * 32 - 64;
            } else if (riders[i].chosen_character == HIDDEN_RIDER) {
                start_x = -112;
            } else {
                start_x = 80;
            }
            end_x = panels->x[i] + MARK_X;
            end_y = panels->y[i] + MARK_Y;
            o->far_x[i] = end_x - start_x;
            o->far_y[i] = end_y + 8;
            o->step_x[i] = 1;
            if (o->far_x[i] < 0) {
                o->far_x[i] *= -1;
                o->step_x[i] = -1;
            }
            if (o->far_y[i] < 0) {
                o->far_y[i] *= -1;
            }
            o->grow_every[i] = o->far_x[i] / 32;
            o->steep[i] = 0;
            o->speed[i] = o->far_x[i] / 4;
            if (o->far_x[i] < o->far_y[i]) {
                o->steep[i] = 1;
                o->grow_every[i] = o->far_y[i] / 32;
                o->speed[i] = o->far_y[i] / 4;
            }
            o->x[i] = start_x;
            o->y[i] = -8;
            o->size[i] = 1;
            o->steps[i] = 0;
            o->state[i] = MARK_FLY;
            break;
        case MARK_FLY:
            if (i & 1) {
                way = 1;
            } else {
                way = -1;
            }
            for (step = 0; step < o->speed[i]; step++) {
                if (o->steep[i] != 0) {
                    o->y[i] += way;
                    o->error[i] += o->far_x[i];
                    if (o->error[i] >= o->far_y[i]) {
                        o->x[i] += o->step_x[i];
                        o->error[i] -= o->far_y[i];
                    }
                } else {
                    o->x[i] += o->step_x[i];
                    o->error[i] += o->far_y[i];
                    if (o->error[i] >= o->far_x[i]) {
                        o->y[i] += way;
                        o->error[i] -= o->far_x[i];
                    }
                }
                o->steps[i]++;
                if (o->steps[i] % o->grow_every[i] == 0) {
                    o->size[i]++;
                }
                if (o->size[i] > FULL) {
                    o->size[i] = FULL;
                }
                if (o->x[i] == panels->x[i] + MARK_X && o->y[i] == panels->y[i] + MARK_Y) {
                    o->state[i] = MARK_THERE;
                    o->size[i] = FULL;
                    break;
                }
            }
            break;
        case MARK_THERE:
            break;
        }
        rider_menu.mark[i] = o->state[i];
    }
    if (panels->state == PANELS_LEAVE) {
        for (step = 0; step < 16; step++) {
            for (j = 0; j < PLAYERS; j++) {
                if (j < 2) {
                    step_x = -1;
                } else {
                    step_x = 1;
                }
                if (j & 1) {
                    step_y = 1;
                } else {
                    step_y = -1;
                }
                panels->x[j] += step_x;
                if (j == 0) {
                    panels->error += panels->down;
                }
                if (panels->error >= panels->across) {
                    panels->y[j] += step_y;
                    if (j == 3) {
                        panels->error -= panels->across;
                    }
                }
                o->x[j] = panels->x[j] + MARK_X;
                o->y[j] = panels->y[j] + MARK_Y;
            }
            if (panels->x[0] == -276) {
                panels->state = PANELS_GONE;
                break;
            }
        }
    }
    DrawQueueAdd(&front_draw_list, ChosenMarksDraw, o);
}

/*
 * @routine 800191A0 ChosenMarksInit
 * WHAT IT DOES: Starts the object of the chosen riders' marks.
 * HOW: Goes on with ChosenMarksUpdate from the next frame.
 * Entry: the object. Exit: nothing.
 */
void ChosenMarksInit(ChosenMarks *o) {
    ObjectSetUpdate(o, ChosenMarksUpdate);
}
