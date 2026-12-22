/* The game's texts with the first player's own keys or buttons in them. They name the
 * console's: "PRESS A", "THE A BUTTON", "PRESS START", "THE C BUTTONS". */
#include "sbk.h"

#define TEXT_END 0xFFFF
#define TEXT_SPACE 0xFFFE
#define TEXT_NEWLINE 0xFFFD
#define TEXT_COLOUR 0xFFFC      /* the palette follows */
#define TEXT_PAGE 0xFFFB
#define FIRST_CAPITAL 10        /* the figures come first */
#define LETTERS 36              /* figures and capitals */

#define ROOM 256
#define WORD 12
#define NAME 32
#define C_BUTTONS 0x000F

/* a text being made */
typedef struct Made {
    u16 text[ROOM];
    s32 length;
    s32 failed;                 /* it has no room, or a name has letters the alphabet has not */
} Made;

static void Add(Made *made, u16 code) {
    if (made->length >= ROOM - 1) {
        made->failed = TRUE;
    } else {
        made->text[made->length++] = code;
    }
}

static void AddName(Made *made, const char *name) {
    for (; *name != 0; name++) {
        if (*name >= '0' && *name <= '9') {
            Add(made, *name - '0');
        } else if (*name >= 'A' && *name <= 'Z') {
            Add(made, FIRST_CAPITAL + *name - 'A');
        } else if (*name == ' ') {
            Add(made, TEXT_SPACE);
        } else {
            made->failed = TRUE;
        }
    }
}

/*
 * WHAT IT DOES: Reads the word that begins at a place in a text.
 * HOW: Letters and figures; a colour in the middle of it is passed over.
 * Entry: the place, room for WORD letters. Exit: how many codes it takes, 0 when none begins
 *   there; the word, cut to its room.
 */
static s32 WordRead(const u16 *text, char *word) {
    s32 count = 0;
    s32 i = 0;

    while (text[i] < LETTERS) {
        if (count < WORD - 1) {
            word[count++] = text[i] < FIRST_CAPITAL ? '0' + text[i] : 'A' + text[i] - FIRST_CAPITAL;
        }
        i++;
    }
    word[count] = 0;
    return i;
}

/*
 * WHAT IT DOES: Finds the next word after a place, past spaces, new lines and colours.
 * Entry: the place, room for the word. Exit: how far off it begins; the word, "" when
 *   something else comes first.
 */
static s32 WordNext(const u16 *text, char *word) {
    s32 i = 0;

    while (text[i] == TEXT_SPACE || text[i] == TEXT_NEWLINE || text[i] == TEXT_COLOUR) {
        i += text[i] == TEXT_COLOUR ? 2 : 1;
    }
    WordRead(&text[i], word);
    return i;
}

/*
 * WHAT IT DOES: Tells which of the console's buttons a word means, if any.
 * HOW: A is mostly no button ("DO A TRICK"): it is one before BUTTON and after the words
 *   that go before a button.
 * Entry: the word, the one before it and the one after. Exit: the button, or 0.
 */
static s32 WordButton(const char *word, const char *before, const char *after) {
    static const char *const doing[] = { "PRESS", "PRESSING", "TAP", "TAPPING", "HOLD", "DOWN", "RELEASE", "LET", "THE" };
    s32 done = strcmp(after, "BUTTON") == 0;
    u32 i;

    for (i = 0; i < sizeof(doing) / sizeof(doing[0]); i++) {
        if (strcmp(before, doing[i]) == 0) {
            done = TRUE;
        }
    }
    if (strcmp(word, "C") == 0 && strcmp(after, "BUTTONS") == 0) return C_BUTTONS;
    if (strcmp(word, "B") == 0 && (done || strcmp(before, "USE") == 0)) return 0x4000;
    if (!done) return 0;
    if (strcmp(word, "A") == 0) return 0x8000;
    if (strcmp(word, "Z") == 0) return 0x2000;
    if (strcmp(word, "START") == 0) return 0x1000;
    return 0;
}

#define SAID 6                  /* words of a rule at most */

/* What is said to one who plays with his fingers: words of a text, and what stands for each
 * of them; "" for none. The first that fits is taken. */
static const struct { const char *is[SAID + 1], *becomes[SAID]; } finger_words[] = {
    { { "PRESS", "START", "AND" }, { "TAP", "", "THEN" } },
    { { "PRESS", "START" }, { "TAP", "" } },
    { { "PRESSING", "START" }, { "TAPPING", "" } },
    { { "PRESS", "BUTTON" }, { "TAP", "" } },
    { { "PRESS", "THE", "A", "REPEATEDLY" }, { "TAP", "", "JUMP", "REPEATEDLY" } },
    { { "SELECT", "ONE", "OF", "THE", "C", "BUTTONS" }, { "SWIPE", "ANY", "WAY", "ON THE", "RIGHT", "" } },
    { { "USE", "B" }, { "TAP", "BLUE" } },
    { { "IS", "PRESSED" }, { "IS", "HELD" } },
    { { "PRESSING" }, { "TAPPING" } },
    { { "PRESS" }, { "TAP" } },
};

/*
 * WHAT IT DOES: Says a page of a text for one who has no buttons to press: "PRESS" is "TAP".
 * HOW: By finger_words. What stands between the words stays, colours too; before a word that
 *   goes, a space or new line goes with it.
 * Entry: the text; the copy to make. Exit: TRUE when anything of it is another.
 */
static s32 FingerWordsSay(const u16 *text, Made *made) {
    char word[WORD];
    s32 found = FALSE;
    s32 taken;
    s32 fits;
    s32 i = 0;
    s32 k;
    s32 at;
    u32 rule;

    made->length = 0;
    made->failed = FALSE;
    while (text[i] != TEXT_END && text[i] != TEXT_PAGE && !made->failed) {
        taken = WordRead(&text[i], word);
        if (taken == 0) {
            Add(made, text[i]);
            if (text[i++] == TEXT_COLOUR) {
                Add(made, text[i++]);
            }
            continue;
        }
        fits = FALSE;
        for (rule = 0; rule < sizeof(finger_words) / sizeof(finger_words[0]) && !fits; rule++) {
            at = i;
            fits = TRUE;
            for (k = 0; finger_words[rule].is[k] != NULL && fits; k++) {
                at += k > 0 ? WordNext(&text[at], word) : 0;
                at += WordRead(&text[at], word);
                fits = strcmp(word, finger_words[rule].is[k]) == 0;
            }
        }
        if (!fits) {
            while (taken-- > 0) {
                Add(made, text[i++]);
            }
            continue;
        }
        found = TRUE;
        rule--;
        for (k = 0; finger_words[rule].is[k] != NULL; k++) {
            while (k > 0 && text[i] >= LETTERS) {
                if (text[i] == TEXT_COLOUR) {
                    Add(made, text[i++]);
                    Add(made, text[i++]);
                } else {
                    if (finger_words[rule].becomes[k][0] != 0) {
                        Add(made, text[i]);
                    }
                    i++;
                }
            }
            AddName(made, finger_words[rule].becomes[k]);
            i += WordRead(&text[i], word);
        }
    }
    made->text[made->length] = text[i];
    return found && !made->failed;
}

/*
 * WHAT IT DOES: Finds the longest line of a text and counts its lines.
 */
static s32 LongestLine(const u16 *text, s32 length, s32 *lines) {
    s32 longest = 0;
    s32 column = 0;
    s32 i;

    *lines = 1;
    for (i = 0; i < length; i++) {
        if (text[i] == TEXT_NEWLINE) {
            column = 0;
            (*lines)++;
        } else if (text[i] == TEXT_COLOUR) {
            i++;
        } else if (++column > longest) {
            longest = column;
        }
    }
    return longest;
}

/*
 * WHAT IT DOES: Lays a text out anew in lines no longer than so many letters.
 */
static void LinesLay(Made *made, s32 width) {
    s32 column = 0;
    s32 word;
    s32 i;
    s32 k;

    for (i = 0; i < made->length; i++) {
        if (made->text[i] == TEXT_COLOUR) {
            i++;
        } else if (made->text[i] == TEXT_SPACE || made->text[i] == TEXT_NEWLINE) {
            word = 0;
            for (k = i + 1; k < made->length && made->text[k] != TEXT_SPACE && made->text[k] != TEXT_NEWLINE; k++) {
                if (made->text[k] == TEXT_COLOUR) {
                    k++;
                } else {
                    word++;
                }
            }
            if (column + 1 + word > width) {
                made->text[i] = TEXT_NEWLINE;
                column = 0;
            } else {
                made->text[i] = TEXT_SPACE;
                column++;
            }
        } else {
            column++;
        }
    }
}

/*
 * WHAT IT DOES: Makes the text TextWithButtons gives.
 * HOW: When a line gets too long the page is laid out anew.
 * Entry: as there, and 1 for the shortest names. Exit: the same; NULL when it has too many
 *   lines.
 */
static const u16 *TextMake(const u16 *text, s32 width, s32 most, s32 brief) {
    static Made made;
    static Made said;
    const u16 *own = text;
    char before[WORD];
    char word[WORD];
    char after[WORD];
    char name[NAME];
    s32 found;
    s32 button;
    s32 lines;
    s32 taken;
    s32 kind;
    s32 i;

    made.length = 0;
    made.failed = FALSE;
    before[0] = 0;
    found = FALSE;
    if (MachineTouched() && FingerWordsSay(text, &said)) {
        text = said.text;
        found = TRUE;
    }
    i = 0;
    while (text[i] != TEXT_END && text[i] != TEXT_PAGE && !made.failed) {
        taken = WordRead(&text[i], word);
        if (taken == 0) {
            Add(&made, text[i]);
            if (text[i] == TEXT_COLOUR) {
                i++;
                Add(&made, text[i]);
            } else if (text[i] < TEXT_PAGE) {
                before[0] = 0;          /* (a stop or a comma) */
            }
            i++;
            continue;
        }
        WordNext(&text[i + taken], after);
        button = WordButton(word, before, after);
        kind = button != 0 ? MachineButtonName(button, name, NAME, brief) : BUTTON_AS_IT_IS;
        strcpy(before, word);
        if (kind == BUTTON_AS_IT_IS) {
            while (taken-- > 0) {
                Add(&made, text[i++]);
            }
            continue;
        }
        found = TRUE;
        AddName(&made, name);
        i += taken;
        if (button == C_BUTTONS || (kind == BUTTON_IS_KEY && strcmp(after, "BUTTON") == 0)) {
            /* the word for them goes too, the colours before it stay */
            taken = WordNext(&text[i], after);
            for (; taken > 0; taken--, i++) {
                if (text[i] == TEXT_COLOUR) {
                    Add(&made, TEXT_COLOUR);
                    Add(&made, text[++i]);
                    taken--;
                }
            }
            i += WordRead(&text[i], after);
            Add(&made, TEXT_SPACE);
            AddName(&made, button == C_BUTTONS && kind == BUTTON_IS_PADS ? "WAYS" : button == C_BUTTONS ? "KEYS" : "KEY");
        }
    }
    if (!found || made.failed) {
        return own;
    }
    if (LongestLine(made.text, made.length, &lines) > width) {
        LinesLay(&made, width);
        if (LongestLine(made.text, made.length, &lines) > width || lines > most) {
            return NULL;
        }
    }
    made.text[made.length] = text[i];
    return made.text;
}

/*
 * WHAT IT DOES: Gives a text, or a page of one, with the first player's own keys or buttons.
 * HOW: By what he used last, his keys or his game controller. One that has no room for their
 *   names takes shorter ones, and when that does not help it stays as it was.
 * Entry: the text; how many letters go on a line and how many lines on a page. Exit: the text itself when nothing of it is
 *   another, else a copy up to the end of the text or page, good until the next call.
 */
const u16 *TextWithButtons(const u16 *text, s32 width, s32 most) {
    const u16 *made = TextMake(text, width, most, 0);

    if (made == NULL) {
        made = TextMake(text, width, most, 1);
    }
    return made != NULL ? made : text;
}

/*
 * WHAT IT DOES: Gives a text that tells what to press, in other words where the player uses his
 *   fingers.
 * Entry: the text; the other words, capitals, with a / where a new line begins; and as
 *   TextWithButtons. Exit: as there.
 */
const u16 *TextForFingers(const u16 *text, const char *words, s32 width, s32 most) {
    static Made made;
    char part[2] = { 0, 0 };

    if (!MachineTouched()) {
        return TextWithButtons(text, width, most);
    }
    made.length = 0;
    made.failed = FALSE;
    for (; *words != 0; words++) {
        if (*words == '/') {
            Add(&made, TEXT_NEWLINE);
        } else {
            part[0] = *words;
            AddName(&made, part);
        }
    }
    made.text[made.length] = TEXT_END;
    return made.text;
}

/*
 * WHAT IT DOES: Draws the mark that a window waits: the A button going down and up, or, where
 *   the player uses his fingers, a blinking word for that.
 * Entry: where the button is, from the middle of the view; the sheet and the first of its two
 *   pictures; whether the second is due. Exit: nothing.
 */
void GoOnDraw(s16 x, s16 y, const SpriteSheet *sheet, u16 button, s32 second) {
    if (MachineTouched()) {
        AsciiTextDraw(x - 9, y + 5, (const u8 *)"TAP", 0, second ? 0x60 : 0x100);
    } else {
        SheetSpriteDraw(x, y, sheet, button + (second != 0), 0x20, 0x20, 0, 0);
    }
}
