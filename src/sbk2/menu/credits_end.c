/* The credits: the two pairs of pictures that come and go near their end. */
#include "sbk2.h"

#define SPEED 0xC0000      /* 12 of 256 steps in a frame */
#define LEVEL_FULL 0xFF0000
#define VIEW_PICTURES 1

/* the frames of the credits at which something changes */
enum { SECOND_COMES = 6690, SECOND_GOES = 6870, FIRST_COMES = 6960 };

/* a picture on the screen */
typedef struct Sprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 picture;
    /* 0x0A */ s16 alpha;
    /* 0x0C */ u8 flip;
    /* 0x0D */ u8 palette;
} Sprite; /* 0x10 */

/* how far a pair can be seen, and what is added in each frame */
typedef struct Fade {
    s32 level;
    s32 change;
} Fade;

/* the memory of the credits, as far as it is used here */
typedef struct Credits {
    /* 0x000 */ s16 pad000;
    /* 0x002 */ s16 frame;
    /* 0x004 */ u8 pad004[0xDE8];
    /* 0xDEC */ void *sheet;
    /* 0xDF0 */ Fade first;
    /* 0xDF8 */ Fade second;
    /* 0xE00 */ Sprite sprites[4]; /* two for each pair, one under the other */
} Credits;

void DrawAdd(u16 view, s32 priority, void (*draw)(), void *of);
void SheetSpriteDrawLit();

/*
 * @routine 850B00C0 CreditsEndPicturesStart
 * WHAT IT DOES: Sets the last pictures of the credits up, not yet to be seen.
 * HOW: Two pairs at the same place, each an upper and a lower half.
 * Entry: the credits. Exit: nothing.
 */
void CreditsEndPicturesStart(Credits *credits) {
    credits->first.level = 0;
    credits->first.change = 0;
    credits->second.level = 0;
    credits->second.change = 0;
    credits->sprites[0].x = -0x40;
    credits->sprites[0].y = -0x10;
    credits->sprites[0].sheet = credits->sheet;
    credits->sprites[0].picture = 0;
    credits->sprites[0].alpha = 0xFF;
    credits->sprites[0].flip = 0;
    credits->sprites[0].palette = 0;
    credits->sprites[1].x = -0x40;
    credits->sprites[1].y = 0;
    credits->sprites[1].sheet = credits->sheet;
    credits->sprites[1].picture = 1;
    credits->sprites[1].alpha = 0xFF;
    credits->sprites[1].flip = 0;
    credits->sprites[1].palette = 0;
    credits->sprites[2].x = -0x40;
    credits->sprites[2].y = -0x10;
    credits->sprites[2].sheet = credits->sheet;
    credits->sprites[2].picture = 2;
    credits->sprites[2].alpha = 0xFF;
    credits->sprites[2].flip = 0;
    credits->sprites[2].palette = 0;
    credits->sprites[3].x = -0x40;
    credits->sprites[3].y = 0;
    credits->sprites[3].sheet = credits->sheet;
    credits->sprites[3].picture = 3;
    credits->sprites[3].alpha = 0xFF;
    credits->sprites[3].flip = 0;
    credits->sprites[3].palette = 0;
}

/*
 * @routine 850B016C CreditsEndPicturesUpdate
 * WHAT IT DOES: Lets the second pair come and go, then the first come, and draws what can be seen of them.
 * HOW: At three frames of the credits a speed is set; the levels run between 0 and full.
 * Entry: the credits. Exit: nothing.
 */
void CreditsEndPicturesUpdate(Credits *credits) {
    switch (credits->frame) {
    case SECOND_COMES:
        credits->second.change = SPEED;
        break;
    case SECOND_GOES:
        credits->second.change = -SPEED;
        break;
    case FIRST_COMES:
        credits->first.change = SPEED;
        break;
    }
    if (credits->first.change != 0) {
        credits->first.level += credits->first.change;
        if (credits->first.level > LEVEL_FULL) {
            credits->first.level = LEVEL_FULL;
        }
        if (credits->first.level < 0) {
            credits->first.level = 0;
        }
    }
    if (credits->second.change != 0) {
        credits->second.level += credits->second.change;
        if (credits->second.level > LEVEL_FULL) {
            credits->second.level = LEVEL_FULL;
        }
        if (credits->second.level < 0) {
            credits->second.level = 0;
        }
    }
    if (credits->first.level != 0) {
        credits->sprites[0].alpha = credits->sprites[1].alpha = credits->first.level >> 16;
        DrawAdd(VIEW_PICTURES, 4, SheetSpriteDrawLit, &credits->sprites[0]);
        DrawAdd(VIEW_PICTURES, 4, SheetSpriteDrawLit, &credits->sprites[1]);
    }
    if (credits->second.level != 0) {
        credits->sprites[2].alpha = credits->sprites[3].alpha = credits->second.level >> 16;
        DrawAdd(VIEW_PICTURES, 4, SheetSpriteDrawLit, &credits->sprites[2]);
        DrawAdd(VIEW_PICTURES, 4, SheetSpriteDrawLit, &credits->sprites[3]);
    }
}
