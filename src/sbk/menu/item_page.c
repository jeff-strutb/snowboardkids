/* The page of the guide that tells about one shot or item, letter by letter. */
#include "sbk.h"

#define FILE_ICONS 31
#define FILE_WINDOW 42
#define FILE_LETTERS 0x29
#define SHOTS 5
#define ITEMS 6

/* signs of the text that are no letters */
#define TEXT_PAGE 0xFFFB      /* the rest is another page */
#define TEXT_COLOUR 0xFFFC    /* a palette follows */
#define TEXT_LINE 0xFFFD
#define TEXT_END 0xFFFF

#define PAD_GO_ON 0x9000      /* A or Start */
#define SOUND_CHOOSE 0x18
#define SHOW_ALL 0xE7

enum { STATUS_WRITING, STATUS_END, STATUS_MORE };

typedef struct ItemPage {
    OBJECT_HEAD(ItemPage);
    s32 x;
    s32 y;
    u16 *text;
    u16 *next_text;           /* the page after this one */
    s16 wait;                 /* until the next letter */
    u8 shown;                 /* how many letters are written */
    u8 status;
} ItemPage;

extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u8 shot_icons[SHOTS];  /* the shots' icons */
extern u8 item_icons[ITEMS];  /* the items' icons */
extern u16 *item_descriptions[];     /* what each does, by choice */
extern u16 *item_titles[];     /* their names */
extern u8 lesson_shown;         /* the choice: 1 to 5 a shot, 6 to 11 an item */
extern u8 menu_answer;         /* the page was read to its end */
extern s16 frame_counter;        /* counts frames */
extern s32 buttons_pressed[];      /* the buttons just pressed, per controller */
extern void *front_draw_list;

void *MemoryAddress(s32 handle);
void SheetSpriteDraw(s16 x, s16 y, void *file, u16 index, s32 width, s32 height, s32 flip, s32 palette);
void TextDrawAlphabetColour(s16 x, s16 y, u16 *text, u8 narrow, s32 scale, s32 palette, s32 file);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
s32 SoundPlay(s16 sound, s16 priority);

/*
 * @routine 80051878 ItemPageDraw
 * WHAT IT DOES: Draws the window with the text written so far, the sign that
 *   there is more, the name and the icon.
 * HOW: Goes through the text from its start each time and stops at the last
 *   letter shown. Coming to the end or to a page's end on the way sets the
 *   status and, for a page, where the next one starts. The name and the icon
 *   move up as the window moves down.
 * Entry: the page. Exit: its status and next_text.
 */
void ItemPageDraw(Object *arg) {
    ItemPage *o = (ItemPage *)arg;
    u16 column;
    u16 row;
    s32 count;
    s32 i;
    u16 letter[2];
    s32 palette;
    u16 *name;

    SheetSpriteDraw(o->x - 4, o->y + 0x14, MemoryAddress(loaded_blocks[FILE_WINDOW]), 2, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0xF8, o->y + 0x14, MemoryAddress(loaded_blocks[FILE_WINDOW]), 4, 0x20, 0x20, 0, 0);
    for (i = 0; i < 15; i++) {
        SheetSpriteDraw(o->x + i * 0x10 + 0xC, o->y + 0x14, MemoryAddress(loaded_blocks[FILE_WINDOW]), 3, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(o->x + i * 0x10 + 0xC, o->y + 0x4C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 8, 0x20, 0x20, 0, 0);
    }
    SheetSpriteDraw(o->x - 4, o->y + 0x4C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 7, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0xF8, o->y + 0x4C, MemoryAddress(loaded_blocks[FILE_WINDOW]), 9, 0x20, 0x20, 0, 0);
    for (i = 0; i < 3; i++) {
        SheetSpriteDraw(o->x - 4, o->y + i * 0x10 + 0x24, MemoryAddress(loaded_blocks[FILE_WINDOW]), 5, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(o->x + 0xF8, o->y + i * 0x10 + 0x24, MemoryAddress(loaded_blocks[FILE_WINDOW]), 6, 0x20, 0x20, 0, 0);
    }
    letter[1] = TEXT_END;
    count = 0;
    i = 0;
    column = 0;
    row = 0;
    palette = 7;
    while (1) {
        if (count == o->shown) {
            count = 0;
            break;
        }
        letter[0] = o->text[i];
        i++;
        switch (letter[0]) {
        case TEXT_END:
            o->status = STATUS_END;
            count = o->shown;
            break;
        case TEXT_LINE:
            row += 0x10;
            column = 0;
            break;
        case TEXT_PAGE:
            o->status = STATUS_MORE;
            o->next_text = &o->text[i];
            count = o->shown;
            break;
        case TEXT_COLOUR:
            palette = o->text[i];
            i++;
            break;
        default:
            TextDrawAlphabetColour(o->x + column, o->y + row + 0x18, letter, 0, 0x100, palette, FILE_LETTERS);
            column += 0x10;
            count++;
            break;
        }
    }
    if (o->status != STATUS_WRITING && menu_answer == 0) {
        SheetSpriteDraw(o->x + 0xF4, o->y + 0x48, MemoryAddress(loaded_blocks[FILE_WINDOW]), (frame_counter >> 4) & 1, 0x20, 0x20, 0, 0);
    }
    name = item_titles[lesson_shown];
    i = 0;
    while (name[i] != TEXT_END) {
        count++;
        i++;
    }
    count = count * 16;
    count = -(count / 2);
    TextDrawAlphabetColour(count, -0x48 - o->y, name, 0, 0x100, 4, FILE_LETTERS);
    if (lesson_shown <= SHOTS) {
        SpriteDraw(-0x10, -0x30 - o->y, MemoryAddress(loaded_blocks[FILE_ICONS]), shot_icons[lesson_shown - 1]);
    } else {
        SpriteDraw(-0x10, -0x30 - o->y, MemoryAddress(loaded_blocks[FILE_ICONS]), item_icons[lesson_shown - 6]);
    }
}

/*
 * @routine 80051E80 ItemPageLeave
 * WHAT IT DOES: Moves the page off the screen after it was read, then frees it.
 * HOW: 0x10 down each frame.
 * Entry: the page. Exit: nothing.
 */
void ItemPageLeave(ItemPage *o) {
    o->y += 0x10;
    if (o->y > 0x78) {
        ObjectFree(o);
        return;
    }
    DrawQueueAdd(&front_draw_list, ItemPageDraw, o);
}

/*
 * @routine 80051ED4 ItemPageUpdate
 * WHAT IT DOES: Runs the page: one letter more every fifth frame, and what A or
 *   Start does.
 * HOW: While it is being written they show all of it at once; at a page's end
 *   they turn to the next, at the text's end they close it.
 * Entry: the page. Exit: menu_answer 1 when it was read to its end.
 */
void ItemPageUpdate(ItemPage *o) {
    if (o->wait == 0) {
        if (o->status == STATUS_WRITING) {
            o->shown++;
        }
        o->wait = 4;
    } else {
        o->wait--;
    }
    if (buttons_pressed[0] & PAD_GO_ON) {
        switch (o->status) {
        case STATUS_WRITING:
            o->shown = SHOW_ALL;
            break;
        case STATUS_END:
            menu_answer = 1;
            ObjectSetUpdate(o, ItemPageLeave);
            break;
        case STATUS_MORE:
            o->text = o->next_text;
            o->shown = 0;
            o->status = STATUS_WRITING;
            o->wait = 0;
            break;
        }
        SoundPlay(SOUND_CHOOSE, 0x32);
    }
    DrawQueueAdd(&front_draw_list, ItemPageDraw, o);
}

/*
 * @routine 80051FDC ItemPageInit
 * WHAT IT DOES: Starts the page of the shot or item that was chosen.
 * HOW: Takes its text by lesson_shown.
 * Entry: the page, its work cleared. Exit: nothing.
 */
void ItemPageInit(ItemPage *o) {
    o->x = -0x80;
    o->y = 4;
    o->status = STATUS_WRITING;
    o->wait = 0;
    o->text = item_descriptions[lesson_shown];
    ObjectSetUpdate(o, ItemPageUpdate);
}
