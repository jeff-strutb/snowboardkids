/* The page of the guide that shows all shots and items to choose one from. */
#include "sbk.h"

#define FILE_ICONS 31
#define FILE_LABELS 40
#define FILE_WINDOW 42
#define FILE_LETTERS 0x29
#define SHOTS 5
#define ITEMS 6
#define GUIDE_EXIT 12         /* lesson_shown: 1 to 5 a shot, 6 to 11 an item */

#define PAD_UP 0x10800        /* the stick or the pad */
#define PAD_DOWN 0x20400
#define PAD_RIGHT 0x40100
#define PAD_LEFT 0x80200
#define PAD_B 0x4000
#define PAD_CHOOSE 0xD000     /* A, B or Start */
#define SOUND_CHOOSE 0x18
#define SOUND_MOVE 0x19

typedef struct ItemGuide {
    OBJECT_HEAD(ItemGuide);
    s32 glow;                 /* how bright the chosen one is lit */
} ItemGuide;

extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u16 item_guide_text[];      /* "Use the stick and press A" */
extern u8 shot_icons[SHOTS];  /* the shots' icons */
extern u8 item_icons[ITEMS];  /* the items' icons */
extern u8 item_guide_above[];       /* for each choice, the one above it */
extern u8 item_guide_below[];       /* below */
extern u8 item_guide_left[];       /* to its left */
extern u8 item_guide_right[];       /* to its right */
extern u8 lesson_shown;         /* the choice */
extern u8 menu_answer;         /* something was chosen */
extern s16 screen_dark;        /* how dark the screen is; 0 when a fade is over */
extern s16 frame_counter;        /* counts frames */
extern s32 buttons_pressed[];      /* the buttons just pressed, per controller */
extern void *front_draw_list;

void *MemoryAddress(s32 handle);
void SheetSpriteDraw(s16 x, s16 y, void *file, u16 index, s32 width, s32 height, s32 flip, s32 palette);
void TextDrawAlphabetColour(s16 x, s16 y, u16 *text, u8 narrow, s32 scale, s32 palette, s32 file);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void SpriteDrawGlowing(s16 x, s16 y, void *file, u16 index);
void BoxFill(s16 x, s16 y, s16 width, s16 height, s32 red, s32 green, s32 blue);
void SpriteDrawRecoloured(s16 x, s16 y, void *file, u16 index, s32 palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectSetUpdate(void *o, void (*update)());
s32 SoundPlay(s16 sound, s16 priority);

/*
 * @routine 80050FF0 ItemGuideDrawWindow
 * WHAT IT DOES: Draws the window with what to do, at the top of the page.
 * HOW: Corners, edges and filling are 32 by 32 tiles laid 16 apart.
 * Entry: the page, not used. Exit: nothing.
 */
void ItemGuideDrawWindow(ItemGuide *o) {
    s32 i;
    s32 j;

    SheetSpriteDraw(-0x84, -0x64, MemoryAddress(loaded_blocks[FILE_WINDOW]), 2, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(0x78, -0x64, MemoryAddress(loaded_blocks[FILE_WINDOW]), 4, 0x20, 0x20, 0, 0);
    for (i = 0; i < 15; i++) {
        SheetSpriteDraw(i * 0x10 - 0x74, -0x64, MemoryAddress(loaded_blocks[FILE_WINDOW]), 3, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(i * 0x10 - 0x74, -0x3C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 8, 0x20, 0x20, 0, 0);
    }
    SheetSpriteDraw(-0x84, -0x3C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 7, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(0x78, -0x3C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 9, 0x20, 0x20, 0, 0);
    for (i = 0; i < 2; i++) {
        SheetSpriteDraw(-0x84, i * 0x10 - 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 5, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(0x78, i * 0x10 - 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 6, 0x20, 0x20, 0, 0);
    }
    for (i = 0; i < 15; i++) {
        for (j = 0; j < 2; j++) {
            SheetSpriteDraw(i * 0x10 - 0x74, j * 0x10 - 0x54, MemoryAddress(loaded_blocks[FILE_WINDOW]), 0xB, 0x20, 0x20, 0, 0);
        }
    }
    TextDrawAlphabetColour(-0x68, -0x58, item_guide_text, 0, 0x100, 5, FILE_LETTERS);
}

/*
 * @routine 80051308 ItemGuideDrawItems
 * WHAT IT DOES: Draws the shots in a row, the items in a row below, and the way
 *   out. The chosen one glows.
 * HOW: Two boxes stand behind each icon, a dark and a bright one: red with the
 *   glow in green for the shots, blue for the items.
 * Entry: the page. Exit: nothing.
 */
void ItemGuideDrawItems(ItemGuide *o) {
    s32 i;
    s32 x;
    s32 glow;

    x = -0x6E;
    for (i = 0; i < SHOTS; i++) {
        glow = 0;
        if (lesson_shown == i + 1) {
            glow = o->glow;
        }
        BoxFill(x + 10, -0x16, 0x22, 0x22, 0x40, glow / 4, 0);
        BoxFill(x + 4, -0x1C, 0x22, 0x22, 0xFF, glow, 0);
        SpriteDraw(x + 5, -0x1B, MemoryAddress(loaded_blocks[FILE_ICONS]), shot_icons[i]);
        x += 0x2C;
    }
    x = -0x84;
    for (i = 0; i < ITEMS; i++) {
        glow = 0;
        if (i + 6 == lesson_shown) {
            glow = o->glow;
        }
        BoxFill(x + 10, 0x1E, 0x22, 0x22, 0, glow / 4, 0x40);
        BoxFill(x + 4, 0x18, 0x22, 0x22, 0, glow, 0xFF);
        SpriteDraw(x + 5, 0x19, MemoryAddress(loaded_blocks[FILE_ICONS]), item_icons[i]);
        x += 0x2C;
    }
    if (lesson_shown == GUIDE_EXIT) {
        if (o->glow != 0) {
            SpriteDraw(-0x30, 0x4D, MemoryAddress(loaded_blocks[FILE_LABELS]), 2);
            SpriteDrawGlowing(-0x30, 0x4D, MemoryAddress(loaded_blocks[FILE_LABELS]), 3);
        } else {
            SpriteDrawRecoloured(-0x30, 0x4D, MemoryAddress(loaded_blocks[FILE_LABELS]), 2, 1);
            SpriteDrawGlowing(-0x30, 0x4D, MemoryAddress(loaded_blocks[FILE_LABELS]), 3);
        }
    } else {
        SpriteDrawRecoloured(-0x30, 0x4D, MemoryAddress(loaded_blocks[FILE_LABELS]), 2, 1);
    }
}

/*
 * @routine 800515F0 ItemGuideUpdate
 * WHAT IT DOES: Runs the page: moves the choice, takes it, and works out the glow.
 * HOW: Four tables say where each direction leads. B goes to the way out. The
 *   glow swells over 16 frames, and flickers once something is chosen.
 * Entry: the page. Exit: lesson_shown the choice, menu_answer 1 when it is made.
 */
void ItemGuideUpdate(ItemGuide *o) {
    if (screen_dark == 0 && menu_answer == 0) {
        if (buttons_pressed[0] & PAD_UP) {
            if (lesson_shown != item_guide_above[lesson_shown]) {
                lesson_shown = item_guide_above[lesson_shown];
                SoundPlay(SOUND_MOVE, 0x32);
            }
        } else if (buttons_pressed[0] & PAD_DOWN) {
            if (lesson_shown != item_guide_below[lesson_shown]) {
                lesson_shown = item_guide_below[lesson_shown];
                SoundPlay(SOUND_MOVE, 0x32);
            }
        } else if (buttons_pressed[0] & PAD_RIGHT) {
            if (lesson_shown != item_guide_right[lesson_shown]) {
                lesson_shown = item_guide_right[lesson_shown];
                SoundPlay(SOUND_MOVE, 0x32);
            }
        } else if (buttons_pressed[0] & PAD_LEFT) {
            if (lesson_shown != item_guide_left[lesson_shown]) {
                lesson_shown = item_guide_left[lesson_shown];
                SoundPlay(SOUND_MOVE, 0x32);
            }
        }
        if (buttons_pressed[0] & PAD_CHOOSE) {
            menu_answer = 1;
            if (buttons_pressed[0] & PAD_B) {
                lesson_shown = GUIDE_EXIT;
            }
            SoundPlay(SOUND_CHOOSE, 0x32);
        }
    }
    if (menu_answer == 0) {
        o->glow = frame_counter & 0xF;
        if (o->glow > 8) {
            o->glow = 0x10 - o->glow;
        }
        o->glow = o->glow * 16 + 0x7F;
    } else {
        if (frame_counter & 1) {
            o->glow = 0;
        } else {
            o->glow = 0xFF;
        }
    }
    DrawQueueAdd(&front_draw_list, ItemGuideDrawWindow, o);
    DrawQueueAdd(&front_draw_list, ItemGuideDrawItems, o);
}

/*
 * @routine 80051854 ItemGuideInit
 * WHAT IT DOES: Starts the page.
 * HOW: It runs from the next frame on.
 * Entry: the page. Exit: nothing.
 */
void ItemGuideInit(ItemGuide *o) {
    ObjectSetUpdate(o, ItemGuideUpdate);
}
