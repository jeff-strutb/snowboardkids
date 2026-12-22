/* The main menu's list: the names of the five things to do. */
#include "sbk.h"

#define MODES 5
#define SPRITES MemoryAddress(loaded_blocks[0x21])   /* the menu's sprite sheet */
#define X_HIDDEN (-0x104)
#define X_SHOWN (-0x7C)

typedef struct ModeNames {
    OBJECT_HEAD(ModeNames);
    s16 x[MODES];   /* 0x18: each name slides in by itself */
    s16 y;          /* 0x22: of the first */
    u8 state;       /* 0x24 */
    u8 timer;       /* 0x25 */
    u8 count;       /* 0x26: how many names have been let in */
} ModeNames;

enum { SLIDE_IN, WAIT, SLIDE_OUT, GONE };

extern s16 loaded_blocks[];    /* what each loaded file is known by */
extern u8 choice_blink;       /* the blink after a choice, 1 to 7 */
extern u8 menu_mode;       /* the mode the cursor is on */
extern u8 menu_cancelled;       /* 1: the menu was left with B */
extern void *front_draw_list;    /* the list of things to draw */

void SheetSpriteDraw(s16 x, s16 y, void *sprites, u16 frame, s32 scaleX, s32 scaleY, s32 flip, s32 colour);
void *MemoryAddress(s32 file);
Object *ObjectMake();
void ObjectSetUpdate();
void ObjectFree();
void DrawQueueAdd();
void ModePictureRaceInit();
void ModePictureSkillInit();
void ModePictureTimeAttackInit();
void ModePictureShopInit();
void ModePictureSaveInit();

/*
 * @routine 800191D0 ModeNamesDraw
 * WHAT IT DOES: Draws the names of the main menu's modes.
 * HOW: One sprite a name, 20 lines apart. The chosen one blinks on every other
 *   frame after A was pressed.
 * Entry: the list. Exit: nothing.
 */
void ModeNamesDraw(Object *object) {
    ModeNames *o = (ModeNames *)object;
    s32 i;
    u16 colour;

    for (i = 0; i < o->count; i++) {
        colour = 0;
        if (choice_blink != 0 && choice_blink < 8 && menu_cancelled == 0 && i == menu_mode && (choice_blink & 1)) {
            colour = 0xFF;
        }
        SheetSpriteDraw(o->x[i], o->y + i * 20, SPRITES, i + 8, 0x20, 0x20, 0, colour);
    }
}

/*
 * @routine 80019314 ModeNamesUpdate
 * WHAT IT DOES: Moves the main menu's names in, waits for a choice and moves
 *   them out again.
 * HOW: A name more is let in every second frame. When all stand still the
 *   five pictures are made. When the menu is left all names slide out at once.
 * Entry: the list. Exit: nothing; it frees itself when the names are gone.
 */
void ModeNamesUpdate(Object *object) {
    ModeNames *o = (ModeNames *)object;
    s32 i;
    s32 moving;

    switch (o->state) {
    case SLIDE_IN:
        moving = 0;
        for (i = 0; i < o->count; i++) {
            if (o->x[i] < X_SHOWN) {
                o->x[i] += 0x10;
                moving++;
                if (o->x[i] >= X_SHOWN) {
                    o->x[i] = X_SHOWN;
                }
            }
        }
        o->timer++;
        if ((o->timer & 1) == 0 && o->count < MODES) {
            o->count++;
        }
        if (moving == 0) {
            o->state = WAIT;
            ObjectMake(ModePictureRaceInit, 0, 0x5F);
            ObjectMake(ModePictureSkillInit, 0, 0x60);
            ObjectMake(ModePictureTimeAttackInit, 0, 0x61);
            ObjectMake(ModePictureShopInit, 0, 0x62);
            ObjectMake(ModePictureSaveInit, 0, 0x63);
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == 1) {
            o->state = SLIDE_OUT;
        }
        break;
    case SLIDE_OUT:
        for (i = 0; i < MODES; i++) {
            o->x[i] -= 0x20;
        }
        if (o->x[0] < -0x103) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModeNamesDraw, o);
    }
}

/*
 * @routine 8001952C ModeNamesInit
 * WHAT IT DOES: Sets up the main menu's list of names, all off the screen.
 * HOW: Fills in the record and goes on as ModeNamesUpdate.
 * Entry: the list. Exit: nothing.
 */
void ModeNamesInit(ModeNames *o) {
    s32 i;

    for (i = 0; i < MODES; i++) { o->x[i] = X_HIDDEN; }
    o->y = -0x60;
    o->timer = 0;
    o->count = 1;
    o->state = SLIDE_IN;
    ObjectSetUpdate(o, ModeNamesUpdate);
}
