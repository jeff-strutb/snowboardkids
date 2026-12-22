/* The skill games' menu: the picture caption's start and the text that tells
 * what a level asks for. */
#include "sbk.h"

enum { SKILL_SLIDE, SKILL_SNOWMEN, SKILL_HALFPIPE };
enum { TEXT_WAIT, TEXT_FADE_IN, TEXT_HOLD, TEXT_LEAVE, TEXT_AWAY, TEXT_RETURN, TEXT_DECIDED, TEXT_END, TEXT_GONE };

#define TEXT_HOME_X -0x84
#define OPAQUE 0x100

typedef struct LevelText {
    OBJECT_HEAD(LevelText);
    /* 0x18 */ s16 x;
    /* 0x1A */ s16 y;
    /* 0x1C */ s16 alpha;
    /* 0x1E */ u8 state;
    /* 0x1F */ u8 timer;
} LevelText;

extern u16 slide_level_texts[3][58]; /* "SLIDE DOWN FAST. SPEED FAN: 10 ..." */
extern u16 snowmen_level_texts[3][48]; /* "SNOWMEN: 30 ..." */
extern u16 halfpipe_level_texts[2][56]; /* "HALFPIPE TO DO TRICKS. ..." */
extern u16 skill_return_text[];      /* "RETURN TO THE SKILL GAME SELECT SCREEN." */
extern s16 course;
extern u8 skill_game;
extern void *front_draw_list;

void TextDrawColour(s16 x, s16 y, u16 *text, u8 small, u16 alpha, u16 arg);
void CourseTextUpdate(Object *arg);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));

/*
 * @routine 8002215C SkillCaptionInit
 * WHAT IT DOES: Starts the text above the skill games' menu.
 * HOW: Puts it at its place, clear, and hands it to CourseTextUpdate.
 * Entry: the object. Exit: nothing.
 */
void SkillCaptionInit(Object *arg) {
    LevelText *o = (LevelText *)arg;

    o->x = TEXT_HOME_X;
    o->y = -0x14;
    o->alpha = 0;
    o->state = TEXT_WAIT;
    ObjectSetUpdate(arg, CourseTextUpdate);
}

/*
 * @routine 80022198 SkillLevelTextDraw
 * WHAT IT DOES: Writes what the skill game's level under the cursor asks for.
 * HOW: The slide and the snowmen have three levels, the halfpipe one. The entry
 *   after the last one is the way back and has a text of its own.
 * Entry: the text object. Exit: nothing.
 */
void SkillLevelTextDraw(Object *arg) {
    LevelText *o = (LevelText *)arg;
    s32 last;
    u16 level;
    u16 *text;

    if (skill_game < SKILL_HALFPIPE) {
        last = 2;
    } else {
        last = 0;
    }
    if (course <= last) {
        level = course;
        if (skill_game == SKILL_SLIDE) {
            text = slide_level_texts[level];
        } else if (skill_game == SKILL_SNOWMEN) {
            text = snowmen_level_texts[level];
        } else {
            text = halfpipe_level_texts[level];
        }
    } else {
        text = skill_return_text;
    }
    TextDrawColour(o->x, o->y, text, 1, o->alpha, 0);
}

/*
 * @routine 80022274 SkillLevelTextUpdate
 * WHAT IT DOES: Runs the skill level's text: fades it in, moves it out to the
 *   left when a level is chosen, back when the choice is taken back.
 * HOW: Steps by its state and by the menu's step in the first rider's menu_stage.
 * Entry: the object. Exit: nothing; the object is freed once the menu ends.
 */
void SkillLevelTextUpdate(Object *arg) {
    LevelText *o = (LevelText *)arg;

    switch (o->state) {
    case TEXT_WAIT:
        o->timer++;
        if (o->timer == 2) {
            o->state = TEXT_FADE_IN;
            o->timer = 0;
        }
        break;
    case TEXT_FADE_IN:
        o->alpha += 0x30;
        if (o->alpha >= OPAQUE) {
            o->alpha = OPAQUE;
            o->state = TEXT_HOLD;
        }
        break;
    case TEXT_HOLD:
        if (riders[0].menu_stage == 7 || riders[0].menu_stage == 1) {
            o->state = TEXT_LEAVE;
        }
        break;
    case TEXT_LEAVE:
        o->x -= 0x20;
        if (o->x <= -0x120) {
            if (riders[0].menu_stage == 7) {
                o->state = TEXT_END;
            } else {
                o->state = TEXT_AWAY;
            }
        }
        break;
    case TEXT_AWAY:
        if (riders[0].menu_stage == 5) {
            o->state = TEXT_RETURN;
        }
        break;
    case TEXT_RETURN:
        o->x += 0x20;
        if (o->x >= TEXT_HOME_X) {
            o->state = TEXT_HOLD;
        }
        break;
    case TEXT_DECIDED:
        if (riders[0].menu_stage == 7) {
            o->state = TEXT_LEAVE;
        }
        if (riders[0].menu_stage == 0) {
            o->state = TEXT_HOLD;
        }
        break;
    case TEXT_END:
        o->state = TEXT_GONE;
        break;
    }
    if (o->state == TEXT_GONE) {
        ObjectFree(arg);
    } else {
        DrawQueueAdd(&front_draw_list, SkillLevelTextDraw, arg);
    }
}

/*
 * @routine 80022464 SkillLevelTextInit
 * WHAT IT DOES: Starts the skill level's text.
 * HOW: Puts it at its place, clear, and hands it to SkillLevelTextUpdate.
 * Entry: the object. Exit: nothing.
 */
void SkillLevelTextInit(Object *arg) {
    LevelText *o = (LevelText *)arg;

    o->x = TEXT_HOME_X;
    o->y = 0xC;
    o->alpha = 0;
    o->state = TEXT_WAIT;
    ObjectSetUpdate(arg, SkillLevelTextUpdate);
}
