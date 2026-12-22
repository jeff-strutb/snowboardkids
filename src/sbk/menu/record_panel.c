/* The panel with a course's five best results, and the START GAME sign below
 * it. */
#include "sbk.h"
#include "save.h"

enum { MODE_SKILL = 1, MODE_TIME = 2 };
enum { SKILL_SLIDE, SKILL_SNOWMEN, SKILL_HALFPIPE };
enum { PANEL_ENTER, PANEL_HOLD, PANEL_LEAVE, PANEL_END, PANEL_GONE };
enum { SIGN_ENTER, SIGN_STILL, SIGN_WAIT, SIGN_STEADY, SIGN_CHOSEN, SIGN_LEAVE, SIGN_GONE };

#define PLACES 5
#define COURSES 11
#define ROW 0x14
#define SHEET_SMALL 0x1F
#define SHEET_SELECT 0x21
#define SHEET_WINDOW 0x24
#define FULL_SIZE 0x20
#define OPAQUE 0x100
#define FRAME_DIGIT 0x2B
#define FRAME_BOARD 0x51
#define FRAME_PLACE 0x77
#define FRAME_CHARACTER 0x7C

typedef struct RecordPanel {
    OBJECT_HEAD(RecordPanel);
    /* 0x18 */ s16 x;
    /* 0x1A */ s16 y;
    /* 0x1C */ u8 state;
} RecordPanel;

typedef struct StartSign {
    OBJECT_HEAD(StartSign);
    /* 0x18 */ s16 x;
    /* 0x1A */ s16 y;
    /* 0x1C */ s16 pad1C;
    /* 0x1E */ u8 state;
    /* 0x1F */ u8 tick;
} StartSign;

typedef struct SignState {
    u8 pad0;
    u8 confirm;
    u8 pad2[0x5];
    u8 confirm_phase;
} SignState;

extern s16 course_lists[4][11]; /* the menu's entries as courses, by how many are open */
extern s16 skill_course_list[];
extern s16 trick_course_list[];
extern u16 start_game_text[];      /* "START GAME" */
extern u8 menu_mode;
extern Object *menu_object_b;
extern u8 extra_courses;
extern SignState course_menu;
extern s16 loaded_blocks[];
extern s16 course;
extern u8 player_count;
extern u8 skill_game;
extern void *front_draw_list;

void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u8 color);
void TextDrawColour(s16 x, s16 y, u16 *text, u8 small, u16 alpha, u16 arg);
void AsciiTextDraw(s16 x, s16 y, char *text, u16 color, u16 alpha);
void RecordTimeDraw(RaceTime *time, s32 x, s32 y, s32 color);
void *MemoryAddress(s32 handle);
void SpriteDrawRecoloured(s16 x, s16 y, void *sheet, u16 n, u16 color);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));
int sprintf(char *out, const char *format, ...);

/*
 * @routine 800227D8 RecordPanelDraw
 * WHAT IT DOES: Draws the five places; with one player also each place's result
 *   and who made it: the time, the snowmen hit, or the points for tricks.
 * HOW: The entry under the cursor is turned into a course through a table that
 *   fits the menu. The first three places have another colour. Points are
 *   written from the last digit on.
 * Entry: the panel. Exit: nothing.
 */
void RecordPanelDraw(Object *arg) {
    RecordPanel *o = (RecordPanel *)arg;
    s32 i;
    s32 unused[6];
    s16 *courses;
    s32 back;
    s32 points;
    u16 digits[2];
    u8 digit_color;
    u8 unused2;
    u8 color;
    s32 unused3;

    if (menu_mode == MODE_TIME) {
        courses = course_lists[extra_courses];
    } else if (skill_game < SKILL_HALFPIPE) {
        courses = skill_course_list;
    } else {
        courses = trick_course_list;
    }
    for (i = 0; i < PLACES; i++) {
        if (i < 3) {
            color = 6;
        } else {
            color = 4;
        }
        SheetSpriteDraw(o->x, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), i + FRAME_PLACE, FULL_SIZE, FULL_SIZE, 0, 0);
        if (player_count == 1) {
            if (menu_mode != MODE_TIME) {
                if (skill_game == SKILL_SLIDE) {
                    if (i < 3) {
                        color = 0xC;
                    } else {
                        color = 0xD;
                    }
                    RecordTimeDraw(&save_records[0].speed_times[courses[course]][i], o->x + 0x14, o->y + i * ROW, color);
                    SheetSpriteDraw(o->x + 0x54, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), (save_records[0].speed_riders[courses[course]][i] & 7) + FRAME_BOARD, FULL_SIZE, FULL_SIZE, 0, 0);
                    SheetSpriteDraw(o->x + 0x65, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), (save_records[0].speed_riders[courses[course]][i] >> 3) + FRAME_CHARACTER, FULL_SIZE, FULL_SIZE, 0, 0);
                } else if (skill_game == SKILL_SNOWMEN) {
                    if (i < 3) {
                        digit_color = 0xC;
                    } else {
                        digit_color = 0xD;
                    }
                    digits[0] = save_records[0].shots[courses[course]][i] / 10;
                    if (digits[0] != 0) {
                        SheetSpriteDraw(o->x + 0x18, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), digits[0] + FRAME_DIGIT, FULL_SIZE, FULL_SIZE, 0, digit_color + 1);
                    }
                    digits[1] = save_records[0].shots[courses[course]][i] % 10;
                    SheetSpriteDraw(o->x + 0x20, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), digits[1] + FRAME_DIGIT, FULL_SIZE, FULL_SIZE, 0, digit_color + 1);
                    AsciiTextDraw(o->x + 0x28, o->y + i * ROW + 8, "HIT", color, OPAQUE);
                    SheetSpriteDraw(o->x + 0x48, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), (save_records[0].shot_riders[courses[course]][i] & 7) + FRAME_BOARD, FULL_SIZE, FULL_SIZE, 0, 0);
                    SheetSpriteDraw(o->x + 0x60, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), (save_records[0].shot_riders[courses[course]][i] >> 3) + FRAME_CHARACTER, FULL_SIZE, FULL_SIZE, 0, 0);
                } else {
                    if (i < 3) {
                        digit_color = 0xC;
                    } else {
                        digit_color = 0xD;
                    }
                    points = save_records[0].trick_points[7][i];
                    for (back = 0;;) {
                        SheetSpriteDraw(o->x - back + 0x38, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), points % 10 + FRAME_DIGIT, FULL_SIZE, FULL_SIZE, 0, digit_color + 1);
                        points /= 10;
                        back += 8;
                        if (points == 0) {
                            break;
                        }
                    }
                    AsciiTextDraw(o->x + 0x40, o->y + i * ROW + 8, "P", color, OPAQUE);
                    SheetSpriteDraw(o->x + 0x4C, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), (save_records[0].trick_riders[7][i] & 7) + FRAME_BOARD, FULL_SIZE, FULL_SIZE, 0, 0);
                    SheetSpriteDraw(o->x + 0x60, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), (save_records[0].trick_riders[7][i] >> 3) + FRAME_CHARACTER, FULL_SIZE, FULL_SIZE, 0, 0);
                }
            } else {
                if (i < 3) {
                    color = 0xC;
                } else {
                    color = 0xD;
                }
                RecordTimeDraw(&save_records[0].trial_times[courses[course]][i], o->x + 0x14, o->y + i * ROW, color);
                SheetSpriteDraw(o->x + 0x54, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), (save_records[0].trial_riders[courses[course]][i] & 7) + FRAME_BOARD, FULL_SIZE, FULL_SIZE, 0, 0);
                SheetSpriteDraw(o->x + 0x65, o->y + i * ROW, MemoryAddress(loaded_blocks[SHEET_SMALL]), (save_records[0].trial_riders[courses[course]][i] >> 3) + FRAME_CHARACTER, FULL_SIZE, FULL_SIZE, 0, 0);
            }
        }
    }
}

/*
 * @routine 80023198 RecordPanelUpdate
 * WHAT IT DOES: Moves the panel in from the left and out again.
 * HOW: It stops two dots further left when it shows times. When it is out the
 *   menu's step in the first rider's menu_stage becomes 4.
 * Entry: the panel. Exit: nothing; the panel is freed at the end.
 */
void RecordPanelUpdate(Object *arg) {
    RecordPanel *o = (RecordPanel *)arg;
    s32 stop;
    s32 skill;

    switch (o->state) {
    case PANEL_ENTER:
        skill = skill_game;
        if (menu_mode == MODE_TIME || (menu_mode == MODE_SKILL && skill == SKILL_SLIDE)) {
            stop = -0x8A;
        } else {
            stop = -0x88;
        }
        o->x += 0x20;
        if (o->x >= stop) {
            o->x = stop;
            o->state = PANEL_HOLD;
        }
        break;
    case PANEL_HOLD:
        if (riders[0].menu_stage == 3 || riders[0].menu_stage == 7) {
            o->state = PANEL_LEAVE;
        }
        break;
    case PANEL_LEAVE:
        o->x -= 0x20;
        if (o->x <= -0xF0) {
            o->x = -0xF0;
            o->state = PANEL_END;
        }
        break;
    case PANEL_END:
        o->state = PANEL_GONE;
        break;
    case PANEL_GONE:
        break;
    }
    if (o->state == PANEL_GONE) {
        ObjectFree(arg);
        riders[0].menu_stage = 4;
    } else {
        DrawQueueAdd(&front_draw_list, RecordPanelDraw, arg);
    }
}

/*
 * @routine 800232F4 RecordPanelInit
 * WHAT IT DOES: Starts the panel of results, out at the left.
 * HOW: Sets its place and hands it to RecordPanelUpdate.
 * Entry: the object. Exit: nothing.
 */
void RecordPanelInit(Object *arg) {
    RecordPanel *o = (RecordPanel *)arg;

    o->x = -0xF0;
    o->y = -0x40;
    o->state = PANEL_ENTER;
    ObjectSetUpdate(arg, RecordPanelUpdate);
}

/*
 * @routine 8002332C StartSignDraw
 * WHAT IT DOES: Draws the START GAME sign and, once it stands, its text and the
 *   button beside it.
 * HOW: The button goes up and down with the sign's tick.
 * Entry: the sign. Exit: nothing.
 */
void StartSignDraw(Object *arg) {
    StartSign *o = (StartSign *)arg;

    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x28, FULL_SIZE, FULL_SIZE, 0, 0);
    if (o->state > SIGN_ENTER) {
        TextDrawColour(o->x + 4, o->y + 4, start_game_text, 1, OPAQUE, 0);
        SheetSpriteDraw(o->x + 0x64, o->y + 4, MemoryAddress(loaded_blocks[SHEET_WINDOW]), (o->tick >= 8) + 5, FULL_SIZE, FULL_SIZE, 0, 0);
    }
}

/*
 * @routine 80023434 StartSignUpdate
 * WHAT IT DOES: Runs the START GAME sign: in from the left, waiting, out.
 * HOW: Its state and tick are shared with the menu through course_menu; when the
 *   menu changed the state there, the sign takes both over first.
 * Entry: the sign. Exit: nothing; course_menu is brought up to date, and menu_object_b is
 *   cleared when the sign is freed.
 */
void StartSignUpdate(Object *arg) {
    StartSign *o = (StartSign *)arg;

    if (course_menu.confirm != o->state) {
        o->state = course_menu.confirm;
        o->tick = course_menu.confirm_phase;
    }
    switch (o->state) {
    case SIGN_ENTER:
        o->x += 0x20;
        if (o->x >= -0x88) {
            o->x = -0x88;
            o->state = SIGN_WAIT;
        }
        break;
    case SIGN_STILL:
        break;
    case SIGN_WAIT:
        o->tick = (o->tick + 1) & 0xF;
        if (riders[0].menu_stage == 3) {
            o->state = SIGN_LEAVE;
        }
        break;
    case SIGN_STEADY:
        o->tick = 0;
        break;
    case SIGN_CHOSEN:
        o->tick++;
        if (riders[0].menu_stage == 3 || riders[0].menu_stage == 7) {
            o->state = SIGN_LEAVE;
        }
        break;
    case SIGN_LEAVE:
        o->x -= 0x20;
        if (o->x <= -0x108) {
            o->state = SIGN_GONE;
        }
        break;
    }
    course_menu.confirm = o->state;
    course_menu.confirm_phase = o->tick;
    if (o->state == SIGN_GONE) {
        ObjectFree(arg);
        menu_object_b = NULL;
        course_menu.confirm = SIGN_ENTER;
        course_menu.confirm_phase = 0;
    } else {
        DrawQueueAdd(&front_draw_list, StartSignDraw, arg);
    }
}

/*
 * @routine 800235E0 StartSignInit
 * WHAT IT DOES: Starts the START GAME sign, out at the left.
 * HOW: Sets its place and hands it to StartSignUpdate.
 * Entry: the object. Exit: nothing.
 */
void StartSignInit(Object *arg) {
    StartSign *o = (StartSign *)arg;

    o->x = -0x108;
    o->y = 0x28;
    o->state = SIGN_ENTER;
    ObjectSetUpdate(arg, StartSignUpdate);
}

/*
 * @routine 80023618 RecordTimeDraw
 * WHAT IT DOES: Writes a time as minutes, seconds and hundredths.
 * HOW: Each part is printed in two digits and drawn digit by digit, eight dots
 *   apart. The mark after the minutes takes six dots where the panel is narrow.
 * Entry: the time, its place, the digits' colour. Exit: nothing.
 */
void RecordTimeDraw(RaceTime *time, s32 x, s32 y, s32 color) {
    s32 i;
    char text[100];

    sprintf(text, "%2.2d", time->minutes);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[SHEET_SMALL]), text[i] - 5, color);
        x += 8;
    }
    SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[SHEET_SMALL]), 0x36, color);
    if (menu_mode == MODE_TIME || (menu_mode == MODE_SKILL && skill_game == SKILL_SLIDE)) {
        x += 6;
    } else {
        x += 8;
    }
    sprintf(text, "%2.2d", time->seconds);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[SHEET_SMALL]), text[i] - 5, color);
        x += 8;
    }
    SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[SHEET_SMALL]), 0x35, color);
    x += 8;
    sprintf(text, "%2.2d", time->fraction >> 8);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[SHEET_SMALL]), text[i] - 5, color);
        x += 8;
    }
}
