/* The credits: the words of the song, a line at a time, with the letters changing
 * colour as they are sung. */
#include "sbk2.h"

#define NO_MORE 30000          /* a frame the credits never get to */
#define FADE_STEP 0x800000
#define FADE_FULL 0xFF0000
#define LETTER_WIDTH 0x100000  /* 16 dots */
#define LETTER_HEIGHT 16
#define CAPTION_Y 0x58
#define STANDS -1              /* Credits.step: the edge does not move */
/* a time in the song's file */
#define TIME_PAUSE 0x80        /* no letter belongs to it */
#define TIME_FRAMES 0x7F

/* a part of the screen something is drawn in */
typedef struct View {
    s32 pad000[0x76];
} View; /* 0x1D8 */

/* the song's file (song_words.c) */
typedef struct SongWords SongWords;

/* a line of text and how it is written */
typedef struct Caption {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *text;
    /* 0x08 */ void *font;
    /* 0x0C */ s16 shade;
    /* 0x0E */ s16 alpha;
    /* 0x10 */ u8 palette;
} Caption; /* 0x14 */

/* the memory of the credits, as far as it is used here */
typedef struct Credits {
    /* 0x000 */ s16 pad000;
    /* 0x002 */ s16 frame;
    /* 0x004 */ u8 pad004[0x3B4];
    /* 0x3B8 */ View whole;       /* covers the whole line, */
    /* 0x590 */ View uncovered;   /* and this one what the edge has gone over */
    /* 0x768 */ u8 pad768[0x1F4];
    /* 0x95C */ SongWords *words;
    /* 0x960 */ void *font;
    /* 0x964 */ void *texts;
    /* 0x968 */ s32 pad968;
    /* 0x96C */ Caption below;
    /* 0x980 */ Caption above;
    /* 0x994 */ s32 fade;
    /* 0x998 */ s32 step;         /* how far the edge goes in a frame */
    /* 0x99C */ s32 edge;
    /* 0x9A0 */ s16 line;
    /* 0x9A2 */ s16 pad9A2;
    /* 0x9A4 */ s16 timer;
    /* 0x9A6 */ s16 entry;        /* of the song's file */
    /* 0x9A8 */ s16 width;
    /* 0x9AA */ s16 pad9AA;
    /* 0x9AC */ s16 next_frame;   /* when the next entry begins */
    /* 0x9AE */ s16 time_left;    /* for this letter */
    /* 0x9B0 */ s16 position;
    /* 0x9B2 */ s16 letters;
    /* 0x9B4 */ s16 hold;
} Credits;

void *MessageFind();
s16 MessageWidth();
s32 SongWordsCount(SongWords *words);
s16 SongWordsFrame(SongWords *words, s32 line);
u8 *SongWordsTimes(SongWords *words, s32 line);
s16 SongWordsLength(SongWords *words, s32 line);
void ViewSetPlace(View *view, s16 x, s16 y, s16 left, s16 top, s16 right, s16 bottom);
void LettersWrite(void *font, void *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 view, u8 priority);

/*
 * @routine 850B02E0 CreditsSongStart
 * WHAT IT DOES: Sets the song's words up, before the first line.
 * HOW: Two copies of the text in two palettes, one over the other.
 * Entry: the credits, with its font, texts and times. Exit: nothing.
 */
void CreditsSongStart(Credits *credits) {
    credits->line = -1;
    credits->below.x = 0;
    credits->below.y = 0;
    credits->below.font = credits->font;
    credits->below.shade = 0xFF;
    credits->below.alpha = 0xFF;
    credits->below.palette = 0;
    credits->above.x = 0;
    credits->above.y = 0;
    credits->above.font = credits->font;
    credits->above.text = MessageFind(credits->texts, credits->line, 0);
    credits->above.shade = 0xFF;
    credits->above.alpha = 0xFF;
    credits->above.palette = 2;
    credits->timer = 0;
    credits->entry = 0;
    credits->next_frame = 0;
    credits->edge = 0;
    credits->step = 0;
    credits->position = 0;
    credits->letters = 0;
    credits->time_left = 0;
    credits->fade = 0;
}

/*
 * @routine 850B0388 CreditsSongUpdate
 * WHAT IT DOES: Runs the song's words for one frame: the next line when its time comes, the fading, and the edge up to which the line is in
 *   its second palette. Nothing is known to reach it.
 * HOW: An entry of the song's file is a row of times, one for each letter, with TIME_PAUSE set in those that belong to none; in its time the edge
 *   goes over one letter. An entry may be empty: then nothing is written until the next. The text is drawn twice, in a view as wide as
 *   the line and in one that ends at the edge.
 * Entry: the credits. Exit: nothing.
 */
void CreditsSongUpdate(Credits *credits) {
    s32 shown;
    s32 left;

    if (credits->frame >= credits->next_frame) {
        credits->position = 0;
        credits->letters = 0;
        credits->timer = 0;
        credits->edge = 0;
        credits->step = 0;
        credits->time_left = 0;
        credits->hold = 0;
        credits->entry++;
        if (SongWordsTimes(credits->words, credits->entry) != NULL) {
            credits->line++;
        }
        if (credits->entry < SongWordsCount(credits->words) - 1) {
            credits->next_frame = SongWordsFrame(credits->words, credits->entry + 1);
        } else {
            credits->next_frame = NO_MORE;
        }
    } else if (credits->frame >= credits->next_frame - 2) {
        credits->fade -= FADE_STEP;
        if (credits->fade < 0) {
            credits->fade = 0;
        }
    } else {
        credits->fade += FADE_STEP;
        if (credits->fade > FADE_FULL) {
            credits->fade = FADE_FULL;
        }
    }
    if (SongWordsTimes(credits->words, credits->entry) != NULL) {
        if (credits->hold == 0) {
            if (credits->time_left != 0) {
                if (credits->letters != 0 && credits->step != STANDS) {
                    credits->edge += credits->step;
                }
                credits->time_left--;
            }
        } else {
            credits->hold--;
        }
        while (credits->time_left == 0 && credits->position < SongWordsLength(credits->words, credits->entry)) {
            credits->time_left = SongWordsTimes(credits->words, credits->entry)[credits->position];
            credits->edge = credits->letters * LETTER_WIDTH;
            if (credits->time_left & TIME_PAUSE) {
                credits->time_left &= TIME_FRAMES;
                credits->step = STANDS;
            } else {
                if (credits->time_left != 0) {
                    credits->step = LETTER_WIDTH / credits->time_left;
                } else {
                    credits->step = STANDS;
                }
                credits->letters++;
            }
            credits->position++;
        }
        if (credits->timer == 0) {
            credits->below.text = MessageFind(credits->texts, credits->line, 0);
            credits->above.text = MessageFind(credits->texts, credits->line, 0);
            credits->width = MessageWidth(credits->below.text);
        }
        left = -(credits->width / 2);
        shown = (s16)(credits->edge >> 16);
        if (shown > credits->width) {
            shown = credits->width;
        }
        if (credits->step == 0) {
            shown = 0;
        }
        ViewSetPlace(&credits->whole, left, CAPTION_Y, 0, 0, credits->width, LETTER_HEIGHT);
        ViewSetPlace(&credits->uncovered, left, CAPTION_Y, 0, 0, shown, LETTER_HEIGHT);
        credits->below.alpha = credits->fade >> 16;
        credits->above.alpha = credits->fade >> 16;
        LettersWrite(credits->below.font, credits->below.text, credits->below.x, credits->below.y, credits->below.shade, credits->below.alpha,
                      credits->below.palette, 2, 0);
        LettersWrite(credits->above.font, credits->above.text, credits->above.x, credits->above.y, credits->above.shade, credits->above.alpha,
                      credits->above.palette, 3, 1);
    }
    credits->timer++;
}
