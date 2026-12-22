/* The credits: the words of the song, a line at a time, with the letters changing
 * colour as they are sung. */
#include "sbk2.h"
#include "menu.h"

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
    credits->below.sheet = credits->font;
    credits->below.bright = 0xFF;
    credits->below.alpha = 0xFF;
    credits->below.palette = 0;
    credits->above.x = 0;
    credits->above.y = 0;
    credits->above.sheet = credits->font;
    credits->above.text = MessageFind(credits->song_texts, credits->line, 0);
    credits->above.bright = 0xFF;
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
 * WHAT IT DOES: Runs the song's words for one tick: the next line when its time comes, the fading, and the edge up to which the line is in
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
    } else if (credits->timer == 0) {
        /* the rest of the step an entry begins in */
    } else if (credits->frame >= credits->next_frame - 2) {
        credits->fade -= TickPart(FADE_STEP);
        if (credits->fade < 0) {
            credits->fade = 0;
        }
    } else {
        credits->fade += TickPart(FADE_STEP);
        if (credits->fade > FADE_FULL) {
            credits->fade = FADE_FULL;
        }
    }
    if (SongWordsTimes(credits->words, credits->entry) != NULL) {
        if (credits->timer != 0) {
            if (credits->hold == 0) {
                if (credits->time_left != 0 && credits->letters != 0 && credits->step != STANDS) {
                    credits->edge += TickPart(credits->step);
                }
                if (credits->time_left != 0 && TickLast()) {
                    credits->time_left--;
                }
            } else if (TickLast()) {
                credits->hold--;
            }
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
            credits->below.text = MessageFind(credits->song_texts, credits->line, 0);
            credits->above.text = MessageFind(credits->song_texts, credits->line, 0);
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
        ViewSetPlace(&credits->views[2], left, CAPTION_Y, 0, 0, credits->width, LETTER_HEIGHT);
        ViewSetPlace(&credits->views[3], left, CAPTION_Y, 0, 0, shown, LETTER_HEIGHT);
        credits->below.alpha = credits->fade >> 16;
        credits->above.alpha = credits->fade >> 16;
        LettersWrite(credits->below.sheet, credits->below.text, credits->below.x, credits->below.y, credits->below.bright, credits->below.alpha,
                      credits->below.palette, 2, 0);
        LettersWrite(credits->above.sheet, credits->above.text, credits->above.x, credits->above.y, credits->above.bright, credits->above.alpha,
                      credits->above.palette, 3, 1);
    }
    if (TickLast()) {
        credits->timer++;
    }
}
