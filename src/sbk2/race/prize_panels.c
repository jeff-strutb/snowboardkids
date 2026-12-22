/* The panels at the end of a race: the place, the coins won, the coins there
 * are now, and the rounds a rider has won. They come up out of nothing. */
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
    /* 0x0C */ Player *rider;
} PlaceSign;

/* A panel that comes up: a picture that can be seen through, and a number. */
typedef struct {
    /* 0x00 */ s16 x, y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ s16 bright;
    /* 0x0C */ u8 flip;
    /* 0x0D */ u8 palette;
    /* 0x0E */ u8 alpha;
    /* 0x0F */ u8 pad0F;
    /* 0x10 */ void *letters;
    /* 0x14 */ s32 seen; /* how much of it is seen, up to 0xFF */
    /* 0x18 */ union {
        s32 amount;
        Player *rider;
    } u;
} PrizePanel;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x46];
    /* 0x5A */ u8 hits;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x1D];
    /* 0x7A */ u8 mode;
} RaceScene;

typedef struct {
    /* 0x00 */ u8 pad00[0x1A];
    /* 0x1A */ u8 rounds_won[4];
} GameState;

enum { MODE_CLOCK = 4, MODE_SHOOTING = 5, MODE_TRICKS = 6 };

extern u8 places_large_file[]; /* the places' file in the ROM */
extern u8 places_large_file_end[];
extern u8 number_letters_file[]; /* the numbers' file in the ROM */
extern u8 number_letters_file_end[];
extern s32 first_prizes[16]; /* what the first wins on each course */
extern s32 second_prizes[16]; /* the second */
extern s32 third_prizes[16]; /* the third */
extern s32 frame_made;     /* the frames since the start */
extern GameState *session;

int sprintf(void *to, const char *format, ...);
void SheetSpriteDraw();
void SheetSpriteDrawFaded();
s32 PlayerMoneyGet(void);
void MarkTextDraw(void *text, s16 x, s16 y, s16 shade, void *letters, s16 layer, s16 order);
void BonusPanelInit();
void *CourseThingsLoadLargeFile(void);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void GoalPlaceShow(PlaceSign *sign);
void GoalPlaceEnd(PlaceSign *sign);
void CoinsWonShow(PrizePanel *panel);
void CoinsWonEnd(PrizePanel *panel);
void CoinTotalInit(PrizePanel *panel);
void CoinTotalShow(PrizePanel *panel);
void CoinTotalEnd(PrizePanel *panel);
void RoundsWonShow(PrizePanel *panel);
void RoundsWonEnd(PrizePanel *panel);

/*
 * @routine 8004D8E4 GoalPlaceInit
 * WHAT IT DOES: Starts the sign that shows the player's place when he is over the goal.
 * HOW: Loads the large pictures; the player is the first rider.
 * Entry: the sign. Exit: nothing.
 */
void GoalPlaceInit(PlaceSign *sign) {
    RaceScene *race;

    race = SceneMemory();
    sign->rider = race->riders;
    sign->sprite.sheet = LoadPacked(places_large_file, places_large_file_end, 0x888);
    sign->sprite.x = -0x48;
    sign->sprite.y = -0x38;
    TaskSetEnd(GoalPlaceEnd);
    TaskSetStep(GoalPlaceShow);
}

/*
 * @routine 8004D954 GoalPlaceShow
 * WHAT IT DOES: Shows the player's place.
 * HOW: The place is the picture's number.
 * Entry: the sign. Exit: nothing.
 */
void GoalPlaceShow(PlaceSign *sign) {
    sign->sprite.frame = sign->rider->rank;
    DrawAdd(8, 6, SheetSpriteDraw, sign);
}

/*
 * @routine 8004D98C GoalPlaceEnd
 * WHAT IT DOES: Ends the sign that shows the player's place.
 * HOW: Gives its pictures back.
 * Entry: the sign. Exit: nothing.
 */
void GoalPlaceEnd(PlaceSign *sign) {
    sign->sprite.sheet = BlockFree(sign->sprite.sheet);
}

/*
 * @routine 8004D9B8 PrizePanelClear
 * WHAT IT DOES: Makes a panel that cannot be seen yet.
 * HOW: Clears its flip, palette and alpha.
 * Entry: the panel. Exit: nothing.
 */
void PrizePanelClear(PrizePanel *panel) {
    panel->flip = 0;
    panel->palette = 0;
    panel->alpha = 0;
    panel->bright = 0xFF;
}

/*
 * @routine 8004D9D0 CoinsWonInit
 * WHAT IT DOES: Starts the panel that shows the coins won.
 * HOW: Shooting snowmen gives 300 for each hit, tricks 50 for each point. In a race the place and the course give the prize, and the coins picked up are added, up to 99999.
 * Entry: the panel. Exit: nothing.
 */
void CoinsWonInit(PrizePanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->seen = 0;
    panel->sheet = CourseThingsLoadLargeFile();
    PrizePanelClear(panel);
    panel->frame = 20;
    panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    switch (race->mode) {
    case MODE_SHOOTING:
        panel->u.amount = race->hits * 300;
        panel->x = 0x10;
        panel->y = -0x48;
        break;
    case MODE_TRICKS:
        panel->u.amount = race->riders->points * 50;
        panel->x = 0x10;
        panel->y = -0x48;
        break;
    default:
        switch (race->riders->rank) {
        case 0:
            panel->u.amount = first_prizes[race->course];
            break;
        case 1:
            panel->u.amount = second_prizes[race->course];
            break;
        case 2:
            panel->u.amount = third_prizes[race->course];
            break;
        default:
            panel->u.amount = 0;
            break;
        }
        panel->x = 0x10;
        panel->y = -0x3C;
        panel->u.amount += race->riders->coins;
        if (panel->u.amount > 99999) {
            panel->u.amount = 99999;
        }
        break;
    }
    TaskSetEnd(CoinsWonEnd);
    TaskSetStep(CoinsWonShow);
}

/*
 * @routine 8004DB98 CoinsWonShow
 * WHAT IT DOES: Shows the coins won, and brings the next panel when it is up.
 * HOW: After shooting or tricks the next is the bonus, else the coins there are now. The number is put in the middle: 72 points less eight for each letter, halved; the first character is only its color.
 * Entry: the panel. Exit: nothing.
 */
void CoinsWonShow(PrizePanel *panel) {
    u8 text[24];
    RaceScene *race;
    void (*next)();
    u8 *letter;
    s32 length;
    s32 x;
    s32 y;

    race = SceneMemory();
    if (panel->seen != 0xFF) {
        panel->seen += 0x10;
        if (panel->seen >= 0x100) {
            panel->seen = 0xFF;
            switch (race->mode) {
            case MODE_SHOOTING:
            case MODE_TRICKS:
                TaskStart(BonusPanelInit, 1, 0, 0xE6);
                break;
            default:
                TaskStart(CoinTotalInit, 1, 0, 0xE6);
                break;
            }
        }
    }
    panel->alpha = panel->seen;
    DrawAdd(8, 6, SheetSpriteDrawFaded, panel);
    sprintf(text, "\002%dG", panel->u.amount);
    length = 0;
    for (letter = text + 1; *letter != 0; letter++) {
        length++;
    }
    y = panel->y + 0x14;
    x = panel->x + ((0x48 - length * 8) >> 1);
    MarkTextDraw(text, x, y, panel->seen, panel->letters, 8, 6);
}

/*
 * @routine 8004DCC4 CoinsWonEnd
 * WHAT IT DOES: Ends the panel that shows the coins won.
 * HOW: Gives its picture and the letters back.
 * Entry: the panel. Exit: nothing.
 */
void CoinsWonEnd(PrizePanel *panel) {
    panel->sheet = BlockFree(panel->sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004DCFC CoinTotalInit
 * WHAT IT DOES: Starts the panel that shows the coins there are now.
 * HOW: It stands lower where a bonus is shown above it.
 * Entry: the panel. Exit: nothing.
 */
void CoinTotalInit(PrizePanel *panel) {
    RaceScene *race;

    race = SceneMemory();
    panel->seen = 0;
    panel->sheet = CourseThingsLoadLargeFile();
    PrizePanelClear(panel);
    panel->frame = 21;
    panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    switch (race->mode) {
    case MODE_SHOOTING:
        panel->x = 0x10;
        panel->y = 8;
        break;
    case MODE_TRICKS:
        panel->x = 0x10;
        panel->y = 8;
        break;
    case MODE_CLOCK:
    default:
        panel->x = 0x10;
        panel->y = -0x10;
        break;
    }
    TaskSetEnd(CoinTotalEnd);
    TaskSetStep(CoinTotalShow);
}

/*
 * @routine 8004DDD0 CoinTotalShow
 * WHAT IT DOES: Shows the coins there are now.
 * HOW: As CoinsWonShow; the number is asked for each frame.
 * Entry: the panel. Exit: nothing.
 */
void CoinTotalShow(PrizePanel *panel) {
    u8 text[24];
    u8 *letter;
    s32 length;
    s32 x;
    s32 y;

    if (panel->seen != 0xFF) {
        panel->seen += 0x10;
        if (panel->seen >= 0x100) {
            panel->seen = 0xFF;
        }
    }
    panel->alpha = panel->seen;
    DrawAdd(8, 6, SheetSpriteDrawFaded, panel);
    sprintf(text, "\002%dG", PlayerMoneyGet());
    length = 0;
    for (letter = text + 1; *letter != 0; letter++) {
        length++;
    }
    y = panel->y + 0x14;
    x = panel->x + ((0x48 - length * 8) >> 1);
    MarkTextDraw(text, x, y, panel->seen, panel->letters, 8, 6);
}

/*
 * @routine 8004DEC0 CoinTotalEnd
 * WHAT IT DOES: Ends the panel that shows the coins there are now.
 * HOW: Gives its picture and the letters back.
 * Entry: the panel. Exit: nothing.
 */
void CoinTotalEnd(PrizePanel *panel) {
    panel->sheet = BlockFree(panel->sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004DEF8 RoundsWonInit
 * WHAT IT DOES: Starts the panel that shows how many rounds a rider has won.
 * HOW: A number of one digit stands four points further left.
 * Entry: the panel, its rider already set. Exit: nothing.
 */
void RoundsWonInit(PrizePanel *panel) {
    SceneMemory();
    panel->seen = 0;
    panel->sheet = CourseThingsLoadLargeFile();
    PrizePanelClear(panel);
    panel->frame = 22;
    panel->x = 0;
    if (session->rounds_won[panel->u.rider->rider_number] < 10) {
        panel->x = -4;
    }
    panel->y = 0x10;
    panel->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    TaskSetEnd(RoundsWonEnd);
    TaskSetStep(RoundsWonShow);
}

/*
 * @routine 8004DFA0 RoundsWonShow
 * WHAT IT DOES: Shows how many rounds a rider has won.
 * HOW: The number of the one who came first changes its color every frame.
 * Entry: the panel. Exit: nothing.
 */
void RoundsWonShow(PrizePanel *panel) {
    char text[16];

    if (panel->seen != 0xFF) {
        panel->seen += 0x10;
        if (panel->seen >= 0x100) {
            panel->seen = 0xFF;
        }
    }
    if (panel->u.rider->rank == 0 && (frame_made & 1)) {
        sprintf(text, "%2d", session->rounds_won[panel->u.rider->rider_number]);
    } else {
        sprintf(text, "\002%2d", session->rounds_won[panel->u.rider->rider_number]);
    }
    panel->alpha = panel->seen;
    DrawAdd(panel->u.rider->rider_number + 8, 6, SheetSpriteDrawFaded, panel);
    MarkTextDraw(text, panel->x - 0x18, panel->y, panel->seen, panel->letters, panel->u.rider->rider_number + 8, 6);
}

/*
 * @routine 8004E0BC RoundsWonEnd
 * WHAT IT DOES: Ends the panel that shows how many rounds a rider has won.
 * HOW: Gives its picture and the letters back.
 * Entry: the panel. Exit: nothing.
 */
void RoundsWonEnd(PrizePanel *panel) {
    panel->sheet = BlockFree(panel->sheet);
    panel->letters = BlockFree(panel->letters);
}

/*
 * @routine 8004E0F4 RoundsWonMake
 * WHAT IT DOES: Shows how many rounds a rider has won.
 * HOW: Makes the panel's task.
 * Entry: the rider. Exit: nothing.
 */
void RoundsWonMake(Player *rider) {
    PrizePanel *panel;

    panel = TaskStart(RoundsWonInit, 1, 0, 0xE6);
    if (panel != NULL) {
        panel->u.rider = rider;
    }
}
