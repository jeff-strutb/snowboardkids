/* The staff roll: pictures that fade in and out behind, a lighter copy that
 * glows over them, and pages of names, all led by a list of cues. */
#include "sbk2.h"

/* A picture of a sheet on the screen, as SheetSpriteDrawScaledFaded draws it. */
typedef struct Sprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 picture;
    /* 0x0A */ s16 scale_x;
    /* 0x0C */ s16 scale_y;
    /* 0x0E */ s16 turn;
    /* 0x10 */ s16 bright;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
    /* 0x14 */ u8 alpha;
    /* 0x15 */ u8 pad15[3];
} Sprite; /* 0x18 */

#define PIECES 18           /* a picture is 18 strips, one over the other */
#define SHEETS 6
#define LINES 8
#define FULL 0xFF0000       /* the strongest a fade gets; the upper half is what is drawn */

/* A sheet's colours and a changed copy of them. */
typedef struct TintedSheet {
    /* 0x00 */ void *sheet;
    /* 0x04 */ void *to;
    /* 0x08 */ void *from;
} TintedSheet; /* 0x0C */

typedef struct StaffRoll {
    /* 0x000 */ s8 state;
    /* 0x002 */ s16 frame;
    /* 0x004 */ u8 pad004[0x95C];
    /* 0x960 */ void *font;
    /* 0x964 */ void *pad964;
    /* 0x968 */ void *text;
    /* 0x96C */ u8 pad96C[0x4C];
    /* 0x9B8 */ void *sheets[SHEETS];
    /* 0x9D0 */ Sprite picture[PIECES];
    /* 0xB80 */ Sprite glow[PIECES];
    /* 0xD30 */ s32 picture_fade;
    /* 0xD34 */ s32 picture_speed;
    /* 0xD38 */ s16 cue_frame;
    /* 0xD3A */ s16 sheet;
    /* 0xD3C */ TintedSheet tinted[SHEETS];
    /* 0xD84 */ s32 glow_fade;
    /* 0xD88 */ s32 glow_speed;
    /* 0xD8C */ s16 cue;
    /* 0xD8E */ s8 sheet_waits;
    /* 0xD8F */ s8 page_waits;
    /* 0xD90 */ u16 *lines[LINES];
    /* 0xDB0 */ s16 line_x[LINES];
    /* 0xDC0 */ s16 line_y[LINES];
    /* 0xDD0 */ s16 line_cleared[LINES];
    /* 0xDE0 */ s16 page;
    /* 0xDE4 */ s32 text_fade;
    /* 0xDE8 */ s32 text_speed;
} StaffRoll;

/* What happens at a frame of the staff roll. */
typedef struct Cue {
    /* 0x0 */ s16 frame;
    /* 0x2 */ s8 what;
    /* 0x3 */ s8 value;
} Cue;

enum { CUE_SHEET = 0, CUE_GLOW = 1, CUE_PICTURE = 2, CUE_PAGE = 3, CUE_TEXT = 4 };
enum { FADE_OUT = 0, FADE_IN = 1 };

extern Cue staff_roll_cues[];
extern s16 staff_roll_cue_count;
extern s32 staff_roll_picture_speeds[2];
extern s32 staff_roll_glow_speeds[2];
extern s32 staff_roll_text_speeds[2];

u16 *MessageFind(void *text, s32 page, s32 line);
s16 MessageWidth(u16 *line);
s16 MessageGroupCount(void *text, s32 page, s32 line);
void PaletteTintOpen();
void PaletteTintApply();
void SheetSpriteDrawScaledFaded();
void LettersWrite();
void DrawAdd();

/*
 * @routine 850B0760 StaffRollInit
 * WHAT IT DOES: Sets the staff roll up: the two layers of the picture, the tinted colours and the first page of names.
 * HOW: Fills 18 strips for the picture and 18 for its glow, makes a tinted copy of each of the six sheets, and centres the first line of the page for all eight lines.
 * Entry: the staff roll. Exit: nothing.
 */
void StaffRollInit(StaffRoll *roll) {
    s32 i;

    roll->sheet = 0;
    roll->cue = 0;
    roll->picture_fade = 0;
    roll->cue_frame = 0;
    roll->sheet_waits = 0;
    for (i = 0; i < PIECES; i++) {
        roll->picture[i].x = 0;
        roll->picture[i].y = i * 8 - 0x60;
        roll->picture[i].sheet = roll->sheets[roll->sheet];
        roll->picture[i].picture = i;
        roll->picture[i].scale_x = roll->picture[i].scale_y = 0x400;
        roll->picture[i].turn = 0;
        roll->picture[i].bright = 0xFF;
        roll->picture[i].flip = 0;
        roll->picture[i].palette = 0;
        roll->picture[i].alpha = 0;
        roll->glow[i].x = 0;
        roll->glow[i].y = i * 8 - 0x60;
        roll->glow[i].sheet = roll->sheets[roll->sheet];
        roll->glow[i].picture = i;
        roll->glow[i].scale_x = roll->glow[i].scale_y = 0x400;
        roll->glow[i].turn = 0;
        roll->glow[i].bright = 0x64;
        roll->glow[i].flip = 0;
        roll->glow[i].palette = 0x11;
        roll->glow[i].alpha = 0;
    }
    for (i = 0; i < SHEETS; i++) {
        PaletteTintOpen(&roll->tinted[i], roll->sheets[i]);
        PaletteTintApply(&roll->tinted[i], 0xF00000, 0xB80000, 0x800000, 0x640000);
    }
    roll->glow_fade = 0;
    roll->glow_speed = 0;
    roll->page = 0;
    roll->text_fade = 0;
    roll->text_speed = 0;
    roll->page_waits = 0;
    for (i = 0; i < LINES; i++) {
        roll->lines[i] = MessageFind(roll->text, roll->page, 0);
        roll->line_x[i] = -(MessageWidth(roll->lines[i]) / 2);
        roll->line_y[i] = -0x18;
        roll->line_cleared[i] = 0;
    }
}

/*
 * @routine 850B0930 StaffRollUpdate
 * WHAT IT DOES: Runs the staff roll for one frame: takes the cues that are due, fades the picture, its glow and the names, and draws them.
 * HOW: A cue starts a fade; a new sheet or page is put in when the old one has faded out. The names are drawn line by line, centred. The glow's strength is not set on the way where its fade is 0, so what the register held is used: a bug.
 * Entry: the staff roll. Exit: nothing.
 */
void StaffRollUpdate(StaffRoll *roll) {
    s32 i;
    s32 glow;
    s32 show;
    s32 top;
    Cue *cue;

    show = 1;
    while (roll->frame == roll->cue_frame) {
        if (roll->cue >= staff_roll_cue_count) {
            break;
        }
        cue = &staff_roll_cues[roll->cue];
        switch (cue->what) {
        case CUE_SHEET:
            roll->sheet = cue->value;
            roll->sheet_waits = 1;
            roll->picture_speed = staff_roll_picture_speeds[FADE_OUT];
            break;
        case CUE_GLOW:
            roll->glow_speed = staff_roll_glow_speeds[cue->value];
            break;
        case CUE_PICTURE:
            roll->picture_speed = staff_roll_picture_speeds[cue->value];
            roll->sheet_waits = 0;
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

    roll->picture_fade += roll->picture_speed;
    if (roll->picture_fade > FULL) {
        roll->picture_fade = FULL;
    } else if (roll->picture_fade < 0) {
        roll->picture_fade = 0;
        if (roll->sheet_waits) {
            for (i = 0; i < PIECES; i++) {
                roll->picture[i].sheet = roll->sheets[roll->sheet];
                roll->glow[i].sheet = roll->sheets[roll->sheet];
            }
            roll->picture_speed = staff_roll_picture_speeds[FADE_IN];
            roll->sheet_waits = 0;
            roll->glow_fade = 0;
            roll->glow_speed = 0;
        }
    }

    if ((s16)(roll->picture_fade >> 16) != 0) {
        roll->glow_fade += roll->glow_speed;
        if (roll->glow_fade > FULL) {
            roll->glow_fade = FULL;
        }
        if (roll->glow_fade < 0) {
            roll->glow_fade = 0;
        }
        if (roll->glow_fade != 0) {
            glow = (((s16)(roll->picture_fade >> 16) * (roll->glow_fade >> 8)) / 255) << 8;
            if (glow > FULL) {
                glow = FULL;
            }
            if (glow < 0) {
                glow = 0;
            }
        }
        for (i = 0; i < PIECES; i++) {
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

    roll->text_fade += roll->text_speed;
    if (roll->text_fade > FULL) {
        roll->text_fade = FULL;
    } else if (roll->text_fade < 0) {
        roll->text_fade = 0;
        if (roll->page_waits) {
            for (i = 0, top = -0x18; i < LINES; i++) {
                roll->lines[i] = MessageFind(roll->text, roll->page, i);
                if (roll->lines[i] == NULL) {
                    break;
                }
                roll->line_x[i] = -(MessageWidth(roll->lines[i]) / 2);
                roll->line_y[i] = top - (MessageGroupCount(roll->text, roll->page, i) + 1) * 8;
                roll->text_speed = staff_roll_picture_speeds[FADE_IN];
                top += 16;
            }
            roll->page_waits = 0;
        }
    }
    if ((s16)(roll->text_fade >> 16) != 0) {
        for (i = 0; i < LINES; i++) {
            if (roll->lines[i] == NULL) {
                break;
            }
            LettersWrite(roll->font, roll->lines[i], roll->line_x[i], roll->line_y[i], 0xFF, (u8)(roll->text_fade >> 16), 0, 1, 4);
        }
    }
}
