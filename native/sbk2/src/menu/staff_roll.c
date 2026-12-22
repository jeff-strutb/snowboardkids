/* The staff roll: pictures that fade in and out behind, a lighter copy that
 * glows over them, and pages of names, all led by a list of cues. */
#include "sbk2.h"
#include "menu.h"

#define FULL 0xFF0000       /* the strongest a fade gets; the upper half is what is drawn */

/* What happens at a frame of the staff roll. */
typedef struct Cue {
    /* 0x0 */ s16 frame;
    /* 0x2 */ s8 what;
    /* 0x3 */ s8 value;
} Cue;

enum { CUE_SHEET = 0, CUE_GLOW = 1, CUE_PICTURE = 2, CUE_PAGE = 3, CUE_TEXT = 4 };
enum { FADE_OUT = 0, FADE_IN = 1 };

extern const Cue staff_roll_cues[];
extern const s16 staff_roll_cue_count;
extern const s32 staff_roll_picture_speeds[2];
extern const s32 staff_roll_glow_speeds[2];
extern const s32 staff_roll_text_speeds[2];

/*
 * @routine 850B0760 StaffRollInit
 * WHAT IT DOES: Sets the staff roll up: the two layers of the picture, the tinted colours and the first page of names.
 * HOW: Fills 18 strips for the picture and 18 for its glow, makes a tinted copy of each of the six sheets, and centres the first line of the page for all eight lines.
 * Entry: the staff roll. Exit: nothing.
 */
void StaffRollInit(Credits *roll) {
    s32 i;

    roll->picture_shown = 0;
    roll->cue = 0;
    roll->picture_fade = 0;
    roll->cue_frame = 0;
    roll->picture_waits = 0;
    for (i = 0; i < STAFF_PIECES; i++) {
        roll->picture[i].x = 0;
        roll->picture[i].y = i * 8 - 0x60;
        roll->picture[i].sheet = roll->pictures[roll->picture_shown];
        roll->picture[i].frame = i;
        roll->picture[i].scale_x = roll->picture[i].scale_y = 0x400;
        roll->picture[i].turn = 0;
        roll->picture[i].bright = 0xFF;
        roll->picture[i].flip = 0;
        roll->picture[i].palette = 0;
        roll->picture[i].alpha = 0;
        roll->glow[i].x = 0;
        roll->glow[i].y = i * 8 - 0x60;
        roll->glow[i].sheet = &roll->tinted[roll->picture_shown].sheet;
        roll->glow[i].frame = i;
        roll->glow[i].scale_x = roll->glow[i].scale_y = 0x400;
        roll->glow[i].turn = 0;
        roll->glow[i].bright = 0x64;
        roll->glow[i].flip = 0;
        roll->glow[i].palette = 0x11;
        roll->glow[i].alpha = 0;
    }
    for (i = 0; i < CREDITS_PICTURES; i++) {
        PaletteTintOpen(&roll->tinted[i], roll->pictures[i]);
        PaletteTintApply(&roll->tinted[i], 0xF00000, 0xB80000, 0x800000, 0x640000);
    }
    roll->glow_fade = 0;
    roll->glow_speed = 0;
    roll->page = 0;
    roll->text_fade = 0;
    roll->text_speed = 0;
    roll->page_waits = 0;
    for (i = 0; i < STAFF_LINES; i++) {
        roll->lines[i] = MessageFind(roll->staff_texts, roll->page, 0);
        roll->line_x[i] = -(MessageWidth(roll->lines[i]) / 2);
        roll->line_y[i] = -0x18;
    }
}

/*
 * @routine 850B0930 StaffRollUpdate
 * WHAT IT DOES: Runs the staff roll for one tick: takes the cues that are due, fades the picture, its glow and the names, and draws them.
 * HOW: A cue starts a fade; a new sheet or page is put in when the old one has faded out. The names are drawn line by line, centred.
 * Entry: the staff roll. Exit: nothing.
 */
void StaffRollUpdate(Credits *roll) {
    s32 i;
    s32 glow;
    s32 show;
    s32 top;
    const Cue *cue;

    show = 1;
    while (TickWhole() && roll->frame == roll->cue_frame) {
        if (roll->cue >= staff_roll_cue_count) {
            break;
        }
        cue = &staff_roll_cues[roll->cue];
        switch (cue->what) {
        case CUE_SHEET:
            roll->picture_shown = cue->value;
            roll->picture_waits = 1;
            roll->picture_speed = staff_roll_picture_speeds[FADE_OUT];
            break;
        case CUE_GLOW:
            roll->glow_speed = staff_roll_glow_speeds[cue->value];
            break;
        case CUE_PICTURE:
            roll->picture_speed = staff_roll_picture_speeds[cue->value];
            roll->picture_waits = 0;
            break;
        case CUE_PAGE:
            roll->page = cue->value;
            roll->text_speed = staff_roll_text_speeds[FADE_OUT];
            roll->page_waits = 1;
            break;
        case CUE_TEXT:
            roll->text_speed = staff_roll_text_speeds[cue->value];
            break;
        }
        roll->cue++;
        if (roll->cue >= staff_roll_cue_count) {
            break;
        }
        cue = &staff_roll_cues[roll->cue];
        roll->cue_frame = cue->frame;
    }

    roll->picture_fade += TickPart(roll->picture_speed);
    if (roll->picture_fade > FULL) {
        roll->picture_fade = FULL;
    } else if (roll->picture_fade < 0) {
        roll->picture_fade = 0;
        if (roll->picture_waits && TickLast()) {
            for (i = 0; i < STAFF_PIECES; i++) {
                roll->picture[i].sheet = roll->pictures[roll->picture_shown];
                roll->glow[i].sheet = &roll->tinted[roll->picture_shown].sheet;
            }
            roll->picture_speed = staff_roll_picture_speeds[FADE_IN];
            roll->picture_waits = 0;
            roll->glow_fade = 0;
            roll->glow_speed = 0;
        }
    }

    if ((s16)(roll->picture_fade >> 16) != 0) {
        roll->glow_fade += TickPart(roll->glow_speed);
        if (roll->glow_fade > FULL) {
            roll->glow_fade = FULL;
        }
        if (roll->glow_fade < 0) {
            roll->glow_fade = 0;
        }
        glow = 0;
        if (roll->glow_fade != 0) {
            glow = (((s16)(roll->picture_fade >> 16) * (roll->glow_fade >> 8)) / 255) << 8;
            if (glow > FULL) {
                glow = FULL;
            }
            if (glow < 0) {
                glow = 0;
            }
        }
        for (i = 0; i < STAFF_PIECES; i++) {
            if (glow != 0) {
                roll->glow[i].alpha = glow >> 16;
                DrawAdd(0, 2, SheetSpriteDrawScaledFaded, &roll->glow[i]);
            }
            if (roll->picture_speed < 0) {
                if (roll->glow_fade == FULL) {
                    show = 0;
                }
            }
            if (show) {
                roll->picture[i].alpha = roll->picture_fade >> 16;
                DrawAdd(0, 2, SheetSpriteDrawScaledFaded, &roll->picture[i]);
            }
        }
    }

    roll->text_fade += TickPart(roll->text_speed);
    if (roll->text_fade > FULL) {
        roll->text_fade = FULL;
    } else if (roll->text_fade < 0) {
        roll->text_fade = 0;
        if (roll->page_waits && TickLast()) {
            for (i = 0, top = -0x18; i < STAFF_LINES; i++) {
                roll->lines[i] = MessageFind(roll->staff_texts, roll->page, i);
                if (roll->lines[i] == NULL) {
                    break;
                }
                roll->line_x[i] = -(MessageWidth(roll->lines[i]) / 2);
                roll->line_y[i] = top - (MessageGroupCount(roll->staff_texts, roll->page, i) + 1) * 8;
                roll->text_speed = staff_roll_picture_speeds[FADE_IN];
                top += 16;
            }
            roll->page_waits = 0;
        }
    }
    if ((s16)(roll->text_fade >> 16) != 0) {
        for (i = 0; i < STAFF_LINES; i++) {
            if (roll->lines[i] == NULL) {
                break;
            }
            LettersWrite(roll->font, roll->lines[i], roll->line_x[i], roll->line_y[i], 0xFF, (u8)(roll->text_fade >> 16), 0, 1, 4);
        }
    }
}
