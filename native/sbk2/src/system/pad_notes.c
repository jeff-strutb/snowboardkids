/* What the game tells about the controllers and the cartridge did not: whose is whose, for a
 * moment after one comes or goes, and which key or button a text means. */
#include "sbk2.h"

enum { PADS = 4, LETTER = 8, LINE = 48, NAME = 37 };
enum { LOOK_TICKS = 15, SETTLE_TICKS = 120, SHOWN_TICKS = 180 };   /* 60 a second */
enum { MARGIN = 8 };

/* the letters of the game's texts: numbers, capitals, small ones */
enum { FIRST_CAPITAL = 0x0A, FIRST_SMALL = 0x2E, LETTER_COMMA = 0x4E, NARROW = 0x8000 };
enum { TEXTS = 8, TEXT_ROOM = 256, OWN_NAME = 24 };

extern Gfx draw_list_start[];

static struct {
    char lines[PADS][LINE];
    s32 count;          /* of the lines */
    s32 ticks;          /* since the game began */
    s32 left;           /* how long they are still shown */
} notes;

/*
 * WHAT IT DOES: Looks whose controller is whose.
 * HOW: A line for the first player always, for the others while they have a controller; the names in
 *   the capitals the small letters have. Those that are there when the game begins are not news.
 * Entry: nothing. Exit: the lines, and how long they are shown.
 */
static void NotesLook(void) {
    char lines[PADS][LINE];
    char name[NAME];
    s32 count;
    s32 pad;
    s32 i;

    memset(lines, 0, sizeof(lines));
    count = 0;
    for (pad = 0; pad < PADS; pad++) {
        if (!MachinePadName(pad, name, NAME)) {
            if (pad != 0) {
                continue;
            }
            strcpy(name, "KEYBOARD");
        }
        for (i = 0; name[i] != 0; i++) {
            if (name[i] >= 'a' && name[i] <= 'z') {
                name[i] -= 'a' - 'A';
            } else if (name[i] < ' ' || name[i] > '_') {
                name[i] = ' ';
            }
        }
        sprintf(lines[count++], "PLAYER %d: %s", (int)pad + 1, name);
    }
    if (memcmp(lines, notes.lines, sizeof(lines)) != 0) {
        memcpy(notes.lines, lines, sizeof(lines));
        notes.count = count;
        if (notes.ticks >= SETTLE_TICKS) {
            notes.left = SHOWN_TICKS;
        }
    }
}

/*
 * WHAT IT DOES: Draws a line of the small letters on a black strip.
 */
static void NoteDraw(s32 x, s32 y, const char *text) {
    Label label;

    gxClearColour(draw_list_end++, x - 2, y - 1, x + (s32)strlen(text) * LETTER + 1, y + LETTER + 1, 0, 0, 0);
    label.x = x;
    label.y = y;
    label.palette = 0;
    label.bright = 0xFF;
    label.text = text;
    SmallLettersDraw(&label);
}

/*
 * WHAT IT DOES: Draws the lines about the controllers over the finished picture, at its top left, and the pictures a
 *   second at its top right when they are asked for.
 * HOW: On a black strip each, over all views and their fades.
 * Entry: nothing. Exit: draw_list_end moves on.
 */
void PadNotesDraw(void) {
    char fps[LINE];
    s32 fps_shown;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 over;
    s32 under;
    s32 i;

    if (!MachineControlsShown()) {
        return;
    }
    if (notes.ticks % LOOK_TICKS == 0) {
        NotesLook();
    }
    notes.ticks++;
    fps_shown = MachineFpsShown();
    /* the pause menu has its own words there, and names the controller itself: a line waits until it is closed */
    if ((notes.left == 0 && !fps_shown) || PauseMenuShown() || !SmallLettersThere()) {
        return;
    }
    MachinePictureEdges(&left, &top, &right, &bottom);
    MachinePictureHidden(&over, &under);
    gSPDisplayList(draw_list_end++, draw_list_start);
    gDPSetScissor(draw_list_end++, G_SC_NON_INTERLACE, left, top, right, bottom);
    gxSpriteOf(draw_list_end++, &notes, 0);
    clip_edges.left = left;
    clip_edges.top = top;
    clip_edges.right = right;
    clip_edges.bottom = bottom;
    clip_middle.x = 0;
    clip_middle.y = 0;
    view_now_kind = 0;
    drawn_last = -1;
    if (fps_shown) {
        sprintf(fps, "%d FPS", (int)MachineFps());
        NoteDraw(right - MARGIN - (s32)strlen(fps) * LETTER, top + over + MARGIN, fps);
    }
    if (notes.left != 0) {
        notes.left--;
        for (i = 0; i < notes.count; i++) {
            NoteDraw(left + MARGIN, top + over + MARGIN + i * (LETTER + 2), notes.lines[i]);
        }
    }
}

/*
 * WHAT IT DOES: Adds a word to a text of the game's letters.
 * Entry: where it goes. Exit: where the next goes.
 */
static u16 *TextAdd(u16 *to, const char *word) {
    for (; *word != 0; word++) {
        if (*word >= '0' && *word <= '9') {
            *to++ = *word - '0';
        } else if (*word >= 'A' && *word <= 'Z') {
            *to++ = FIRST_CAPITAL + *word - 'A';
        } else if (*word >= 'a' && *word <= 'z') {
            *to++ = NARROW | (FIRST_SMALL + *word - 'a');
        } else {
            return NULL;
        }
    }
    return to;
}

/*
 * WHAT IT DOES: Tells whether a text goes on with " Button" or " button".
 */
static s32 ButtonFollows(const u16 *text) {
    static const char rest[] = "utton";
    s32 i;

    if ((text[0] != TEXT_SPACE && text[0] != TEXT_THIN_SPACE) ||
        (text[1] != FIRST_CAPITAL + 'B' - 'A' && text[1] != (NARROW | (FIRST_SMALL + 'b' - 'a')))) {
        return FALSE;
    }
    for (i = 0; rest[i] != 0; i++) {
        if (text[2 + i] != (NARROW | (FIRST_SMALL + rest[i] - 'a'))) {
            return FALSE;
        }
    }
    return TRUE;
}

/* what a text says of the console's buttons, and what it says when the game is played by touch: the
 * colours the buttons on the screen have. A line's end is '|'. The first that fits is taken. */
static const struct {
    const char *says;
    const char *instead;
} by_touch[] = {
    { "pressing the|A Button", "tapping the|green button" },
    { "Press A Button", "Tap the screen" },             /* the town's: a tap anywhere is its A */
    { "press A Button", "tap the screen" },
    { "Press B button", "Tap the blue button" },
    { "Press the B Button", "Tap the blue button" },
    { "Press the Z Button", "Tap the red button" },
    { "Press the R button", "Hold the top arrow" },     /* the look back lasts as long as it is held */
    /* a grab is the joystick's, with the jump's button held */
    { "Press any C Button while|in the air to do this trick", "Hold the green button and|the joystick in the air" },
    { "Tap other C Buttons", "Hold it another way" },
    { "Press the C Button|while doing spinning tricks", "Do a grab after|a spinning trick" },
    { "Release the A Button, then|tap the A Button repeatedly", "Release it and tap it|again and again" },
    { "the Control Stick", "the joystick" },
    { "the Control|Stick", "the|joystick" },
    { "the A Button", "the green button" }              /* in "press and hold", "release" and "tap" */
};

/*
 * WHAT IT DOES: Tells whether a text goes on with some words.
 * HOW: Letters are the same in any width, and so are the two spaces.
 * Entry: the text, the words. Exit: how many of the text's codes they take, 0 when it goes on otherwise.
 */
static s32 WordsFollow(const u16 *text, const char *words) {
    s32 i;
    u16 code;

    for (i = 0; words[i] != 0; i++) {
        code = text[i];
        if (words[i] == ' ') {
            if (code != TEXT_SPACE && code != TEXT_THIN_SPACE) {
                return 0;
            }
        } else if (words[i] == '|') {
            if (code != TEXT_NEW_LINE) {
                return 0;
            }
        } else if (words[i] == ',') {
            if (code >= TEXT_CODES || (code & 0xFFF) != LETTER_COMMA) {
                return 0;
            }
        } else if (code >= TEXT_CODES ||
                   (code & 0xFFF) != (words[i] >= 'a' ? FIRST_SMALL + words[i] - 'a' : FIRST_CAPITAL + words[i] - 'A')) {
            return 0;
        }
    }
    return i;
}

/*
 * WHAT IT DOES: Adds to a text what is said by touch in place of the words it goes on with.
 * Entry: where it goes, the text; the count to add the codes to that were taken. Exit: where the
 *   next goes, NULL when the words name no button.
 */
static u16 *TouchWordsAdd(u16 *to, const u16 *text, s32 *taken) {
    const char *from;
    char letter[2];
    s32 count;
    s32 i;

    for (i = 0; i < (s32)(sizeof(by_touch) / sizeof(by_touch[0])); i++) {
        count = WordsFollow(text, by_touch[i].says);
        if (count != 0) {
            *taken += count;
            letter[1] = 0;
            for (from = by_touch[i].instead; *from != 0; from++) {
                letter[0] = *from;
                if (*from == ' ') {
                    *to++ = TEXT_THIN_SPACE;
                } else if (*from == '|') {
                    *to++ = TEXT_NEW_LINE;
                } else {
                    to = TextAdd(to, letter);
                }
            }
            return to;
        }
    }
    return NULL;
}

/*
 * WHAT IT DOES: Gives a text of the game with the first player's own buttons in it.
 * HOW: By touch the words of the table above change. Else "A Button" and the same with B, Z and R becomes the name of what he presses for it, a key's or
 *   his controller's, by what he used last. A text without them is given back as it is, else a copy,
 *   which keeps its place as long as the text is asked for. A name that has no letters leaves the text alone.
 * Entry: the text or NULL. Exit: the text to show.
 */
const u16 *TextWithButtons(const u16 *text) {
    static struct {
        const u16 *text;
        u16 own[TEXT_ROOM];
    } made[TEXTS];
    static s32 oldest;
    static const struct {
        char letter;
        u16 button;
    } known[] = { { 'A', 0x8000 }, { 'B', 0x4000 }, { 'Z', 0x2000 }, { 'R', 0x0010 } };
    u16 own[TEXT_ROOM];
    char name[OWN_NAME];
    u16 *to;
    u16 *next;
    s32 found;
    s32 touch;
    s32 kind;
    s32 i;
    s32 k;

    if (text == NULL || !MachineControlsShown()) {
        return text;
    }
    to = own;
    found = FALSE;
    touch = MachineTouchShown();
    for (i = 0; text[i] != TEXT_END; i++) {
        if (to > own + TEXT_ROOM - 2 * OWN_NAME) {
            return text;
        }
        next = touch ? TouchWordsAdd(to, &text[i], &i) : NULL;
        if (next != NULL) {
            found = TRUE;
            to = next;
            i--;
            continue;
        }
        for (k = 0; k < 4; k++) {
            if (text[i] == FIRST_CAPITAL + known[k].letter - 'A' && ButtonFollows(&text[i + 1])) {
                break;
            }
        }
        kind = k < 4 ? MachineControlPrompt(known[k].button, name, OWN_NAME - 8) : PROMPT_NONE;
        if (kind == PROMPT_NONE) {
            /* the words that belong to a code go along unread */
            for (k = text[i] == TEXT_COLOUR ? 1 : text[i] == TEXT_SKIP ? 3 : 0; k > 0; k--) {
                *to++ = text[i++];
            }
            *to++ = text[i];
            continue;
        }
        found = TRUE;
        to = TextAdd(to, name);
        if (to == NULL) {
            return text;
        }
        *to++ = TEXT_SPACE;
        to = TextAdd(to, kind == PROMPT_KEY ? "key" : "Button");
        i += 7;
    }
    if (!found) {
        return text;
    }
    *to++ = TEXT_END;
    for (i = 0; i < TEXTS && made[i].text != text; i++) {
    }
    if (i == TEXTS) {
        i = oldest;
        oldest = (oldest + 1) % TEXTS;
        made[i].text = text;
    }
    memcpy(made[i].own, own, (to - own) * sizeof(u16));
    return made[i].own;
}
