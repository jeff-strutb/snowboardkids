/* The race panel: what stands on the screen while riding: clocks, coins, laps,
 * place, the held shot and item, and the markers that show who is how far. */
#include "sbk.h"
#include "save.h"

#define PANEL_SHEET 31 /* the segments that hold the panel's pictures */
#define COIN_SHEET 28

#define SECOND 0x6400 /* 100 hundredths in 8.8 */
#define MINUTE (60 * SECOND)
#define FRAME_TIME 0x358 /* two fields of a 60 Hz screen, a little short */

#define GLYPH(c) ((c) - 5) /* a digit's picture in the panel's sheet */

enum {
    PANEL_ONE,          /* one rider's whole screen */
    PANEL_TWO,          /* halves */
    PANEL_THREE,        /* quarters, the course map in the fourth */
    PANEL_FOUR,
    PANEL_TIME_ATTACK,
    PANEL_SPEED_GAME,
    PANEL_SHOT_GAME,
    PANEL_TRICK_GAME,
    PANEL_SHORT
};

typedef struct CourseInfo {
    /* 0x00 */ s16 end_segment;
    /* 0x02 */ u8 pad02[0x3A];
    /* 0x3C */ s16 lap_length;
    /* 0x3E */ s16 last_cell;
    /* 0x40 */ u8 pad40[8];
} CourseInfo; /* 0x48 */

typedef struct DrawList {
    void *first;
    s32 pad04[3];
} DrawList; /* 0x10 */

extern u8 panel_sprites_file[];      /* the panel's sheet in the ROM */
extern u8 opening_scene_inputs_file[];      /* and its end */
extern CourseInfo course_info[];
extern u8 shot_pictures[8];     /* the first picture of each shot */
extern u8 item_pictures[8];     /* the picture of each item */
extern RaceTime speed_game_targets[10]; /* the speed game's target, by course */
extern RaceTime shot_game_limits[10]; /* the shot game's limit, by course */
extern RaceTime trick_game_limit;     /* the trick game's limit */
extern u16 marker_pictures[36];      /* a rider's marker: six pictures each */
extern u16 marker_palettes[6];       /* and its palette when it is lit */
extern u8 menu_mode;           /* 0 a race, 1 a skill game, 2 time attack */
extern s16 loaded_blocks[];        /* the segment each sheet was loaded to */
extern s16 course;          /* the course */
extern s16 lap_count;          /* its laps */
extern u8 player_count;           /* how many play */
extern u8 race_paused;           /* the clocks stand */
extern u8 lesson_tried;
extern u8 lesson_shown;
extern u8 skill_game;           /* which skill game: speed, shot, trick */
extern s16 panel_kind;          /* which panel is shown */
extern s16 coin_frame;          /* the turning coin, 0 to 11 */
extern RaceTime clock_up;     /* the clock that runs up */
extern RaceTime clock_down;     /* the clock that runs down */
extern RaceTime lap_time;     /* the last lap's time */
extern u8 lap_timed;           /* the lap was timed */
extern u8 time_up;           /* the time is up */
extern s32 scene_signal;          /* bits 0 and 1: the race is held */
extern DrawList front_draw_list;
extern DrawList view_front_draw_list;
extern DrawList view_text_list;
extern u8 view_number;           /* whose part of the screen is drawn */
extern s16 frames_built;          /* counts frames */

int sprintf(char *text, const char *format, ...);
void *MemoryAddress(s32 segment);
void FileLoadPacked(u8 *rom, u8 *rom_end, s32 sheet);
void SpriteDraw(s16 x, s16 y, void *sheet, u16 picture);
void SpriteDrawRecoloured(s16 x, s16 y, void *sheet, u16 picture, u16 palette);
void SpriteDrawShrunk(s16 x, s16 y, void *sheet, u16 picture, s32 scale);
void SmallLetterDraw(s16 x, s16 y, u8 letter, s32 colour);
void SmallLettersWrite(s16 x, s16 y, char *text, u16 colour);
s32 DrawQueueAdd();
void ItemFlashMake(s16 x, s16 y, s16 view, s32 small, s32 which);
void RecordBannerInit();
Object *ObjectMake();
s32 TimeCompare(RaceTime *a, RaceTime *b, RaceTime *difference);
void RaceAlongGet(s32 player, s32 *progress, s32 *rest);

/*
 * @routine 80078430 PanelInit
 * WHAT IT DOES: Loads the panel's pictures and chooses the panel for the coming
 *   race.
 * HOW: By the number of players, and for one player by the mode and the skill
 *   game, which also set the clock that runs down. Either of lesson_tried and
 *   lesson_shown brings the short panel instead.
 * Entry: nothing. Exit: panel_kind the panel; the clocks at their start.
 */
void PanelInit(void) {
    FileLoadPacked(panel_sprites_file, opening_scene_inputs_file, PANEL_SHEET);
    panel_kind = -1;
    coin_frame = 0;
    if (player_count == 1) {
        if (menu_mode == 0) {
            panel_kind = PANEL_ONE;
        }
        if (menu_mode == 2) {
            panel_kind = PANEL_TIME_ATTACK;
        }
        if (menu_mode == 1) {
            if (skill_game == 0) {
                panel_kind = PANEL_SPEED_GAME;
            }
            if (skill_game == 1) {
                panel_kind = PANEL_SHOT_GAME;
                clock_down = shot_game_limits[course];
            }
            if (skill_game == 2) {
                panel_kind = PANEL_TRICK_GAME;
                clock_down = trick_game_limit;
            }
        }
    } else {
        panel_kind = player_count - 1;
    }
    if (lesson_tried != 0 || lesson_shown != 0) {
        panel_kind = PANEL_SHORT;
    }
    clock_up.minutes = 0;
    clock_up.seconds = 0;
    clock_up.fraction = 0;
    lap_timed = 0;
    time_up = 0;
}

/*
 * @routine 80078568 PanelTrickGameDraw
 * WHAT IT DOES: Draws the trick game's panel: the time left, the tricks and the
 *   points.
 * HOW: Text is printed to a buffer and drawn digit by digit. The clock blinks
 *   below ten seconds. Up to nine tricks stand as a row of pictures, more as a
 *   number.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelTrickGameDraw(void *unused) {
    char text[12];
    s32 x;
    s32 i;
    s32 palette;

    palette = 12;
    if (clock_down.minutes == 0 && clock_down.seconds < 10 && (frames_built & 1)) {
        palette = 16;
    }
    sprintf(text, "%2.2d", clock_down.minutes);
    x = 64;
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        x += 8;
    }
    x += 8;
    sprintf(text, "%2.2d", clock_down.seconds);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        x += 8;
    }
    x += 8;
    sprintf(text, "%2.2d", clock_down.fraction >> 8);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        x += 8;
    }
    SpriteDrawRecoloured(80, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x36, palette);
    SpriteDrawRecoloured(104, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x35, palette);
    if (riders[0].trick_count < 10) {
        x = -144;
        for (i = 0; i < riders[0].trick_count; i++) {
            SpriteDrawShrunk(x, -104, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x26, 1);
            x += 8;
        }
    } else {
        SpriteDraw(-132, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x26);
    }
    x = 100;
    sprintf(text, "%4d", riders[0].trick_points);
    for (i = 0; i < 4; i++) {
        if (text[i] != ' ') {
            SpriteDraw(x, -88, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]));
        }
        x += 8;
    }
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x27);
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x28);
    if (time_up != 0) {
        SpriteDraw(64, 84, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x4F);
    }
    if (riders[0].trick_count >= 10) {
        sprintf(text, "%2d", riders[0].trick_count);
        SpriteDraw(-100, -89, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[0]));
        SpriteDraw(-92, -89, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[1]));
    }
}

/*
 * @routine 80078974 PanelTrickGameWords
 * WHAT IT DOES: Writes the trick game's words.
 * HOW: Two lines of text, on the list drawn after the pictures.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelTrickGameWords(void *unused) {
    SmallLettersWrite(96, -97, "Point", 5);
    SmallLettersWrite(56, 71, "Time Limit", 5);
}

/*
 * @routine 800789C0 PanelShotGameDraw
 * WHAT IT DOES: Draws the shot game's panel: the time left, the targets hit and
 *   the shots left.
 * HOW: As PanelTrickGameDraw; the shots stand as a row of pictures.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelShotGameDraw(void *unused) {
    char text[12];
    s32 x;
    s32 i;
    s32 palette;

    palette = 12;
    if (clock_down.minutes == 0 && clock_down.seconds < 10 && (frames_built & 1)) {
        palette = 16;
    }
    sprintf(text, "%2.2d", clock_down.minutes);
    x = 64;
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        x += 8;
    }
    x += 8;
    sprintf(text, "%2.2d", clock_down.seconds);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        x += 8;
    }
    x += 8;
    sprintf(text, "%2.2d", clock_down.fraction >> 8);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        x += 8;
    }
    SpriteDrawRecoloured(80, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x36, palette);
    SpriteDrawRecoloured(104, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x35, palette);
    SpriteDraw(104, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x20);
    sprintf(text, "%2d", riders[0].targets_hit);
    x = 0;
    for (i = 0; i < 2; i++) {
        if (text[i] != ' ') {
            SpriteDraw(x + 96, -80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]));
        }
        x += 8;
    }
    x = 0;
    for (i = 0; i < riders[0].shots_left; i++) {
        SpriteDraw(x - 136, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x21);
        x += 8;
    }
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x22);
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x23);
    if (time_up != 0) {
        SpriteDraw(64, 84, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x4F);
    }
}

/*
 * @routine 80078D3C PanelShotGameWords
 * WHAT IT DOES: Writes the shot game's words and how many targets there are.
 * HOW: Two lines of text, on the list drawn after the pictures.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelShotGameWords(void *unused) {
    char text[32];

    SmallLettersWrite(56, 71, "Time Limit", 5);
    sprintf(text, "/%d", riders[0].targets_in_all);
    SmallLettersWrite(112, -72, text, 6);
}

/*
 * @routine 80078D9C PanelSpeedGameDraw
 * WHAT IT DOES: Draws the speed game's panel: the clock, the first item's
 *   picture and the coins taken.
 * HOW: As PanelTrickGameDraw, with the clock that runs up and no blinking.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelSpeedGameDraw(void *unused) {
    char text[12];
    s32 x;
    s32 i;

    sprintf(text, "%2.2d", clock_up.minutes);
    x = 72;
    for (i = 0; i < 2; i++) {
        SpriteDraw(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]));
        x += 8;
    }
    x += 8;
    sprintf(text, "%2.2d", clock_up.seconds);
    for (i = 0; i < 2; i++) {
        SpriteDraw(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]));
        x += 8;
    }
    x += 8;
    sprintf(text, "%2.2d", clock_up.fraction >> 8);
    for (i = 0; i < 2; i++) {
        SpriteDraw(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]));
        x += 8;
    }
    SpriteDraw(88, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x36);
    SpriteDraw(112, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x35);
    if (time_up != 0) {
        SpriteDraw(72, 84, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x4F);
    }
    SpriteDraw(-136, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[1]);
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x24);
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x25);
    sprintf(text, "%d", riders[0].fans_taken);
    SpriteDraw(-96, -80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[0]));
    if (text[1] != 0) {
        SpriteDraw(-88, -80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[1]));
    }
}

/*
 * @routine 80079068 PanelSpeedGameWords
 * WHAT IT DOES: Writes the speed game's words, the target time and how many
 *   coins there are.
 * HOW: The count taken is printed too, then blanked: PanelSpeedGameDraw draws it in
 *   larger digits at the same place.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelSpeedGameWords(void *unused) {
    char text[32];
    RaceTime *target;

    SmallLettersWrite(72, 71, "Lap Time", 5);
    SmallLettersWrite(50, -96, "Target Time", 7);
    target = &speed_game_targets[course];
    sprintf(text, "%2.2d'%2.2d\"%2.2d", target->minutes, target->seconds, target->fraction >> 8);
    SmallLettersWrite(72, -87, text, 7);
    sprintf(text, "*%d/%d", riders[0].fans_taken, riders[0].fans_in_all);
    text[1] = ' ';
    if (text[2] != '/') {
        text[2] = ' ';
    }
    SmallLettersWrite(-104, -72, text, 6);
}

/*
 * @routine 80079154 PanelTimeAttackDraw
 * WHAT IT DOES: Draws the time attack's panel: the lap's clock and the item
 *   held.
 * HOW: As PanelSpeedGameDraw.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelTimeAttackDraw(void *unused) {
    char text[12];
    s32 x;
    s32 i;

    sprintf(text, "%2.2d", clock_up.minutes);
    x = 72;
    for (i = 0; i < 2; i++) {
        SpriteDraw(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]));
        x += 8;
    }
    x += 8;
    sprintf(text, "%2.2d", clock_up.seconds);
    for (i = 0; i < 2; i++) {
        SpriteDraw(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]));
        x += 8;
    }
    x += 8;
    sprintf(text, "%2.2d", clock_up.fraction >> 8);
    for (i = 0; i < 2; i++) {
        SpriteDraw(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]));
        x += 8;
    }
    SpriteDraw(88, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x36);
    SpriteDraw(112, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x35);
    if (riders[0].item != 0) {
        SpriteDraw(-16, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[riders[0].item]);
    }
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x24);
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x2A);
}

/*
 * @routine 80079394 PanelTimeAttackWords
 * WHAT IT DOES: Writes the time attack's words and the course's best lap.
 * HOW: The best lap comes from the save data.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelTimeAttackWords(void *unused) {
    char text[32];
    s32 x;

    x = 72;
    SmallLettersWrite(x, 71, "Lap Time", 5);
    SmallLettersWrite(x, -97, "Best Lap", 7);
    sprintf(text, "%2.2d'%2.2d\"%2.2d", save_records[0].trial_times[course][0].minutes, save_records[0].trial_times[course][0].seconds, save_records[0].trial_times[course][0].fraction >> 8);
    SmallLettersWrite(x, -88, text, 7);
}

/*
 * @routine 80079438 PanelOneDraw
 * WHAT IT DOES: Draws the panel of a race with one player: coins, shot, item,
 *   place and lap.
 * HOW: The coins change palette below 100. A shot or an item just taken is drawn
 *   at the scale of its count while that runs down.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelOneDraw(void *unused) {
    s32 x;
    s32 i;
    s32 palette;
    char text[32];

    sprintf(text, "%5ld", riders[0].coins);
    x = 80;
    if (riders[0].coins < 100) {
        palette = 16;
    } else {
        palette = 14;
    }
    for (i = 0; i < 5; i++) {
        if (text[i] != ' ') {
            SpriteDrawRecoloured(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        }
        x += 8;
    }
    SpriteDraw(120, 80, MemoryAddress(loaded_blocks[COIN_SHEET]), (coin_frame >> 1) + 4);
    if (riders[0].shot_new != 0) {
        SpriteDrawShrunk(-32, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), shot_pictures[riders[0].shot] + riders[0].shot_count - 1, riders[0].shot_new);
    } else {
        SpriteDraw(-32, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), shot_pictures[riders[0].shot] - 1 + riders[0].shot_count);
    }
    if (riders[0].item_new != 0) {
        SpriteDrawShrunk(0, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[riders[0].item], riders[0].item_new);
    } else {
        SpriteDraw(0, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[riders[0].item]);
    }
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), riders[0].place);
    SpriteDraw(-136, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x39);
    SpriteDrawRecoloured(-104, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), riders[0].lap + 0x2C, 14);
    SpriteDraw(-92, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x38);
    SpriteDrawRecoloured(-80, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), lap_count + 0x2B, 14);
}

/*
 * @routine 80079750 PanelOneWords
 * WHAT IT DOES: Nothing: a race with one player has no words on its panel.
 * HOW: Returns.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelOneWords(void *unused) {
}

/*
 * @routine 80079758 PanelShortDraw
 * WHAT IT DOES: Draws the short panel: coins, shot and item.
 * HOW: As PanelOneDraw without the place and the laps.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelShortDraw(void *unused) {
    s32 x;
    s32 i;
    s32 palette;
    char text[32];

    sprintf(text, "%5ld", riders[0].coins);
    x = 80;
    if (riders[0].coins < 100) {
        palette = 16;
    } else {
        palette = 14;
    }
    for (i = 0; i < 5; i++) {
        if (text[i] != ' ') {
            SpriteDrawRecoloured(x, 80, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        }
        x += 8;
    }
    SpriteDraw(120, 80, MemoryAddress(loaded_blocks[COIN_SHEET]), (coin_frame >> 1) + 4);
    if (riders[0].shot_new != 0) {
        SpriteDrawShrunk(-32, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), shot_pictures[riders[0].shot] + riders[0].shot_count - 1, riders[0].shot_new);
    } else {
        SpriteDraw(-32, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), shot_pictures[riders[0].shot] - 1 + riders[0].shot_count);
    }
    if (riders[0].item_new != 0) {
        SpriteDrawShrunk(0, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[riders[0].item], riders[0].item_new);
    } else {
        SpriteDraw(0, -96, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[riders[0].item]);
    }
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x24);
    SpriteDraw(-136, 64, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x29);
}

/*
 * @routine 800799DC PanelHalfDraw
 * WHAT IT DOES: Draws one half of the panel of a race with two players: coins,
 *   shot, item and place.
 * HOW: As PanelOneDraw for the rider whose half is drawn. The coins and the lap
 *   stand at the outer edge of each half.
 * Entry: its word, unused; view_number the half. Exit: nothing.
 */
void PanelHalfDraw(void *unused) {
    s32 y;
    s32 x;
    s32 i;
    s32 palette;
    char text[32];

    if (view_number == 0) {
        y = -40;
    } else {
        y = 26;
    }
    sprintf(text, "%5ld", riders[view_number].coins);
    x = 80;
    if (riders[view_number].coins < 100) {
        palette = 16;
    } else {
        palette = 14;
    }
    for (i = 0; i < 5; i++) {
        if (text[i] != ' ') {
            SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[PANEL_SHEET]), GLYPH(text[i]), palette);
        }
        x += 8;
    }
    SpriteDraw(120, y, MemoryAddress(loaded_blocks[COIN_SHEET]), (coin_frame >> 1) + 4);
    if (riders[view_number].shot_new != 0) {
        SpriteDrawShrunk(-136, -48, MemoryAddress(loaded_blocks[PANEL_SHEET]), shot_pictures[riders[view_number].shot] - 1 + riders[view_number].shot_count, riders[view_number].shot_new);
    } else {
        SpriteDraw(-136, -48, MemoryAddress(loaded_blocks[PANEL_SHEET]), shot_pictures[riders[view_number].shot] + riders[view_number].shot_count - 1);
    }
    if (riders[view_number].item_new != 0) {
        SpriteDrawShrunk(-104, -48, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[riders[view_number].item], riders[view_number].item_new);
    } else {
        SpriteDraw(-104, -48, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[riders[view_number].item]);
    }
    SpriteDraw(-136, 18, MemoryAddress(loaded_blocks[PANEL_SHEET]), riders[view_number].place);
    if (view_number == 0) {
        y = -48;
    } else {
        y = 42;
    }
    SpriteDraw(88, y, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x1A);
}

/*
 * @routine 80079E48 PanelHalfWords
 * WHAT IT DOES: Writes the lap on one half of the panel of a race with two
 *   players.
 * HOW: Three letters: the lap, a stroke, how many there are.
 * Entry: its word, unused; view_number the half. Exit: nothing.
 */
void PanelHalfWords(void *unused) {
    s32 y;

    if (view_number == 0) {
        y = -48;
    } else {
        y = 42;
    }
    SmallLetterDraw(112, y, riders[view_number].lap + '1', 2);
    SmallLetterDraw(120, y, '/', 2);
    SmallLetterDraw(128, y, lap_count + '0', 2);
}

/*
 * @routine 80079F04 PanelQuarterDraw
 * WHAT IT DOES: Draws one quarter of the panel of a race with three or four
 *   players.
 * HOW: Everything goes through the scaled draw, at one more than the count that
 *   runs down. The last picture stands on the outer side.
 * Entry: its word, unused; view_number the quarter. Exit: nothing.
 */
void PanelQuarterDraw(void *unused) {
    SpriteDrawShrunk(56, 36, MemoryAddress(loaded_blocks[COIN_SHEET]), (coin_frame >> 1) + 4, 1);
    SpriteDrawShrunk(-24, -56, MemoryAddress(loaded_blocks[PANEL_SHEET]), shot_pictures[riders[view_number].shot] + riders[view_number].shot_count - 1, riders[view_number].shot_new + 1);
    SpriteDrawShrunk(-8, -56, MemoryAddress(loaded_blocks[PANEL_SHEET]), item_pictures[riders[view_number].item], riders[view_number].item_new + 1);
    SpriteDrawShrunk(-76, 24, MemoryAddress(loaded_blocks[PANEL_SHEET]), riders[view_number].place, 1);
    if (view_number < 2) {
        SpriteDraw(-68, -48, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x1A);
    } else {
        SpriteDraw(20, -48, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x1A);
    }
}

/*
 * @routine 8007A108 PanelQuarterWords
 * WHAT IT DOES: Writes the coins and the lap on one quarter of the panel of a
 *   race with three or four players.
 * HOW: The coins change colour below 100.
 * Entry: its word, unused; view_number the quarter. Exit: nothing.
 */
void PanelQuarterWords(void *unused) {
    s32 x;
    s32 y;
    char text[32];
    s32 colour;

    sprintf(text, "%5ld", riders[view_number].coins);
    if (riders[view_number].coins < 100) {
        colour = 1;
    } else {
        colour = 2;
    }
    SmallLettersWrite(20, 40, text, colour);
    y = -48;
    if (view_number < 2) {
        x = -44;
    } else {
        x = 44;
    }
    SmallLetterDraw(x, y, riders[view_number].lap + '1', 2);
    SmallLetterDraw(x + 8, y, '/', 2);
    SmallLetterDraw(x + 16, y, lap_count + '0', 2);
}

/*
 * @routine 8007A278 PanelEmptyQuarterDraw
 * WHAT IT DOES: Draws the picture that fills the fourth quarter when three play.
 * HOW: One picture of the panel's sheet.
 * Entry: its word, unused. Exit: nothing.
 */
void PanelEmptyQuarterDraw(void *unused) {
    SpriteDraw(12, 44, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x90);
}

/*
 * @routine 8007A2B8 ClockUpStep
 * WHAT IT DOES: Runs the clock that counts up by one frame.
 * HOW: Carries by hand and stops at 99'59"99. A carry drops what the fraction
 *   had left over.
 * Entry: nothing. Exit: clock_up.
 */
void ClockUpStep(void) {
    if (race_paused == 0) {
        clock_up.fraction += FRAME_TIME;
        if (clock_up.fraction > SECOND) {
            clock_up.fraction = 0;
            clock_up.seconds++;
            if (clock_up.seconds >= 60) {
                clock_up.seconds = 0;
                clock_up.minutes++;
                if (clock_up.minutes >= 99) {
                    clock_up.fraction = 99 << 8;
                    clock_up.seconds = 59;
                    clock_up.minutes = 99;
                }
            }
        }
    }
}

/*
 * @routine 8007A350 ClockDownStep
 * WHAT IT DOES: Runs the clock that counts down by one frame.
 * HOW: Borrows by hand and stops at zero.
 * Entry: nothing. Exit: clock_down.
 */
void ClockDownStep(void) {
    if (race_paused == 0) {
        clock_down.fraction -= FRAME_TIME;
        if (clock_down.fraction < 0) {
            clock_down.fraction = 0x60F8;
            clock_down.seconds--;
            if (clock_down.seconds < 0) {
                clock_down.seconds = 59;
                clock_down.minutes--;
                if (clock_down.minutes < 0) {
                    clock_down.fraction = 0;
                    clock_down.seconds = 0;
                    clock_down.minutes = 0;
                }
            }
        }
    }
}

/*
 * @routine 8007A3D8 ProgressMarkersDraw
 * WHAT IT DOES: Draws the course's line and on it a marker for each rider, the
 *   leader's last so that it lies on top.
 * HOW: Sorts the riders by place, then draws from the last to the first. A rider
 *   with bit 21 of flags set unfolds its marker over six pictures and keeps the
 *   fifth; when the bit goes, the marker folds. It is drawn 8 to the left while
 *   unfolded, and in its own palette while ghost_count runs. For any other panel than
 *   the first four the place is never set.
 * Entry: its word, unused. Exit: nothing.
 */
void ProgressMarkersDraw(void *unused) {
    s32 i;
    s32 j;
    s32 other;
    s32 order[4];
    s16 x;
    s16 y;

    order[0] = 0;
    order[1] = 1;
    order[2] = 2;
    order[3] = 3;
    for (i = 0; i < 3; i++) {
        for (j = i + 1; j < 4; j++) {
            if (riders[order[j]].place < riders[order[i]].place) {
                other = order[i];
                order[i] = order[j];
                order[j] = other;
            }
        }
    }
    if (panel_kind == PANEL_ONE) {
        x = 120;
        y = -86;
    }
    if (panel_kind == PANEL_TWO) {
        x = 120;
        y = -72;
    }
    if (panel_kind == PANEL_THREE || panel_kind == PANEL_FOUR) {
        x = -8;
        y = -72;
    }
    SpriteDraw(x + 4, y + 4, MemoryAddress(loaded_blocks[PANEL_SHEET]), 0x50);
    for (i = 3; i >= 0; i--) {
        if ((riders[order[i]].flags & 0x200000) || riders[order[i]].marker_frame != 0) {
            riders[order[i]].marker_frame++;
        }
        if ((riders[order[i]].flags & 0x200000) && riders[order[i]].marker_frame >= 5) {
            riders[order[i]].marker_frame = 4;
        }
        if (riders[order[i]].marker_frame >= 6) {
            riders[order[i]].marker_frame = 0;
        }
        if (riders[order[i]].marker_frame != 0) {
            if (riders[order[i]].ghost_count != 0) {
                SpriteDrawRecoloured(x - 8, riders[order[i]].marker_y + y, MemoryAddress(loaded_blocks[PANEL_SHEET]), marker_pictures[riders[order[i]].character * 6 + riders[order[i]].marker_frame], marker_palettes[riders[order[i]].character]);
            } else {
                SpriteDraw(x - 8, riders[order[i]].marker_y + y, MemoryAddress(loaded_blocks[PANEL_SHEET]), marker_pictures[riders[order[i]].character * 6 + riders[order[i]].marker_frame]);
            }
        } else {
            if (riders[order[i]].ghost_count != 0) {
                SpriteDrawRecoloured(x, riders[order[i]].marker_y + y, MemoryAddress(loaded_blocks[PANEL_SHEET]), marker_pictures[riders[order[i]].character * 6 + riders[order[i]].marker_frame], marker_palettes[riders[order[i]].character]);
            } else {
                SpriteDraw(x, riders[order[i]].marker_y + y, MemoryAddress(loaded_blocks[PANEL_SHEET]), marker_pictures[riders[order[i]].character * 6 + riders[order[i]].marker_frame]);
            }
        }
    }
}

/*
 * @routine 8007A8EC ProgressMarkersStep
 * WHAT IT DOES: Works out how far each rider's marker has come and has the line
 *   drawn.
 * HOW: The way behind a rider over the course's length, as 0 to 128 pixels.
 * Entry: nothing. Exit: marker_y of each rider.
 */
void ProgressMarkersStep(void) {
    s32 i;
    s32 progress;
    s32 rest;
    s32 unused;

    for (i = 0; i < 4; i++) {
        RaceAlongGet(i, &progress, &rest);
        if (progress < 0) {
            progress = 0;
        }
        riders[i].marker_y = (progress << 7) / (course_info[course].end_segment << 3);
        if (riders[i].marker_y > 128) {
            riders[i].marker_y = 128;
        }
    }
    if (panel_kind == PANEL_ONE) {
        DrawQueueAdd(&view_front_draw_list, ProgressMarkersDraw, NULL);
    } else {
        DrawQueueAdd(&front_draw_list, ProgressMarkersDraw, NULL);
    }
}

/*
 * @routine 8007AA50 PanelStep
 * WHAT IT DOES: One frame of the panel: turns the coin, runs the clocks and has
 *   the chosen panel drawn.
 * HOW: A switch over the panel. A shot or an item just taken starts an effect on
 *   its picture when its count stands at four. In time attack the lap's time is taken once, when
 *   the rider is past the lap's length. Four players' case only does the fourth
 *   rider and falls into that of three.
 * Entry: nothing. Exit: lap_time and lap_timed the lap's time, time_up set
 *   when the time is up.
 */
void PanelStep(void) {
    s32 i;
    s32 progress;
    s32 rest;
    RaceTime difference;

    coin_frame++;
    if (coin_frame >= 12) {
        coin_frame = 0;
    }
    switch (panel_kind) {
    case PANEL_ONE:
        if (riders[0].shot_new != 0) {
            if (riders[0].shot_new == 4) {
                ItemFlashMake(-32, -96, 0, 0, 0);
            }
            riders[0].shot_new--;
        }
        if (riders[0].item_new != 0) {
            if (riders[0].item_new == 4) {
                ItemFlashMake(0, -96, 0, 0, 1);
            }
            riders[0].item_new--;
        }
        DrawQueueAdd(&view_front_draw_list, PanelOneDraw, NULL);
        DrawQueueAdd(&view_text_list, PanelOneWords, NULL);
        ProgressMarkersStep();
        break;
    case PANEL_TWO:
        for (i = 0; i < 2; i++) {
            if (riders[i].shot_new != 0) {
                if (riders[i].shot_new == 4) {
                    ItemFlashMake(-136, -48, i, 0, 0);
                }
                riders[i].shot_new--;
            }
            if (riders[i].item_new != 0) {
                if (riders[i].item_new == 4) {
                    ItemFlashMake(-104, -48, i, 0, 1);
                }
                riders[i].item_new--;
            }
        }
        DrawQueueAdd(&view_front_draw_list, PanelHalfDraw, NULL);
        DrawQueueAdd(&view_text_list, PanelHalfWords, NULL);
        ProgressMarkersStep();
        break;
    case PANEL_FOUR:
        if (riders[3].shot_new != 0) {
            if (riders[3].shot_new == 4) {
                ItemFlashMake(-16, -48, 3, 1, 0);
            }
            riders[3].shot_new--;
        }
        if (riders[3].item_new != 0) {
            if (riders[3].item_new == 4) {
                ItemFlashMake(0, -48, 3, 1, 1);
            }
            riders[3].item_new--;
        }
        /* fall through */
    case PANEL_THREE:
        for (i = 0; i < 3; i++) {
            if (riders[i].shot_new != 0) {
                if (riders[i].shot_new == 4) {
                    ItemFlashMake(-16, -48, i, 1, 0);
                }
                riders[i].shot_new--;
            }
            if (riders[i].item_new != 0) {
                if (riders[i].item_new == 4) {
                    ItemFlashMake(0, -48, i, 1, 1);
                }
                riders[i].item_new--;
            }
        }
        DrawQueueAdd(&view_front_draw_list, PanelQuarterDraw, NULL);
        DrawQueueAdd(&view_text_list, PanelQuarterWords, NULL);
        ProgressMarkersStep();
        if (panel_kind == PANEL_THREE) {
            DrawQueueAdd(&front_draw_list, PanelEmptyQuarterDraw, NULL);
        }
        break;
    case PANEL_TIME_ATTACK:
        if ((scene_signal & 3) == 0) {
            ClockUpStep();
            if (lap_timed == 0) {
                RaceAlongGet(0, &progress, &rest);
                if (course_info[course].lap_length << 3 < progress) {
                    lap_time = clock_up;
                    lap_timed = 1;
                    ObjectMake(RecordBannerInit, 0, 0);
                }
            }
        }
        DrawQueueAdd(&view_front_draw_list, PanelTimeAttackDraw, NULL);
        DrawQueueAdd(&view_text_list, PanelTimeAttackWords, NULL);
        break;
    case PANEL_SPEED_GAME:
        if ((scene_signal & 3) == 0) {
            ClockUpStep();
        }
        if (TimeCompare(&speed_game_targets[course], &clock_up, &difference) != 0) {
            time_up = 1;
        }
        DrawQueueAdd(&view_front_draw_list, PanelSpeedGameDraw, NULL);
        DrawQueueAdd(&view_text_list, PanelSpeedGameWords, NULL);
        break;
    case PANEL_SHOT_GAME:
        if ((scene_signal & 3) == 0) {
            ClockDownStep();
        }
        if (clock_down.minutes == 0 && clock_down.seconds == 0 && clock_down.fraction == 0) {
            time_up = 1;
        }
        DrawQueueAdd(&view_front_draw_list, PanelShotGameDraw, NULL);
        DrawQueueAdd(&view_text_list, PanelShotGameWords, NULL);
        break;
    case PANEL_TRICK_GAME:
        if ((scene_signal & 3) == 0) {
            ClockDownStep();
        }
        if (clock_down.minutes == 0 && clock_down.seconds == 0 && clock_down.fraction == 0) {
            time_up = 1;
        }
        DrawQueueAdd(&view_front_draw_list, PanelTrickGameDraw, NULL);
        DrawQueueAdd(&view_text_list, PanelTrickGameWords, NULL);
        break;
    case PANEL_SHORT:
        if (riders[0].shot_new != 0) {
            if (riders[0].shot_new == 4) {
                ItemFlashMake(-32, -96, 0, 0, 0);
            }
            riders[0].shot_new--;
        }
        if (riders[0].item_new != 0) {
            if (riders[0].item_new == 4) {
                ItemFlashMake(0, -96, 0, 0, 1);
            }
            riders[0].item_new--;
        }
        DrawQueueAdd(&view_front_draw_list, PanelShortDraw, NULL);
        break;
    }
}

/*
 * @routine 8007B130 TimeCompare
 * WHAT IT DOES: Compares two times and gives how far apart they are.
 * HOW: Makes each a count of hundredths in 8.8, without the part below a
 *   hundredth, and splits the difference again. The minutes are taken modulo 99.
 * Entry: the times a and b, where the difference goes. Exit: 1 when a is the
 *   shorter, else 0.
 */
s32 TimeCompare(RaceTime *a, RaceTime *b, RaceTime *difference) {
    s32 shorter;
    s32 left;
    s32 right;

    left = (a->fraction & 0xFF00) + a->seconds * SECOND + a->minutes * MINUTE;
    right = (b->fraction & 0xFF00) + b->seconds * SECOND + b->minutes * MINUTE;
    if (left >= right) {
        shorter = 0;
        left = left - right;
    } else {
        shorter = 1;
        left = right - left;
    }
    difference->fraction = left % SECOND;
    left /= SECOND;
    difference->seconds = left % 60;
    left /= 60;
    difference->minutes = left % 99;
    return shorter;
}
