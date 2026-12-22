/* The title screen's menu: the modes, and new or saved game for the story. */
#include "sbk2.h"

/* what the game carries from screen to screen */
typedef struct GameInfo {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 mode;       /* 0 the story; the title sets 0xFE and 0xFF for two others */
    /* 0x05 */ u8 pad05[2];
    /* 0x07 */ u8 course;
    /* 0x08 */ u8 player_count;
    /* 0x09 */ u8 rider[4];
    /* 0x0D */ u8 pad0D[8];
    /* 0x15 */ u8 pad15[4];   /* one for each player, 0 when the rider changes */
    /* 0x19 */ u8 pad19;
    /* 0x1A */ u8 wins[4];
    /* 0x1E */ u8 pad1E[5];
    /* 0x23 */ u8 scene;      /* a scene to be shown, 0 for none */
    /* 0x24 */ u8 pad24;
    /* 0x25 */ u8 pad25;
} GameInfo;
extern GameInfo *session;
typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the title menu's own memory */
typedef struct TitleMenu {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ Camera front;
    /* 0x3B0 */ void *backdrop;
    /* 0x3B4 */ void *letters;
    /* 0x3B8 */ u16 timer;
    /* 0x3BA */ u8 pad3BA;
    /* 0x3BB */ u8 cursor;
    /* 0x3BC */ u8 line_count;
    /* 0x3BD */ u8 page;          /* 0 the modes, 1 new game or saved game */
    /* 0x3BE */ u8 cleared_at_start;
    /* 0x3BF */ u8 code_a;        /* how far each of the two button codes has come */
    /* 0x3C0 */ u8 code_b;
    /* 0x3C1 */ u8 music_wait;
    /* 0x3C2 */ u8 pad3C2[6];
} TitleMenu; /* 0x3C8 */
/* the buttons newly pressed, for each player; the stick counts as the cross */
extern s32 pads_pressed[];
#define PRESSED_A 0x8000
#define PRESSED_B 0x4000
#define PRESSED_START 0x1000
#define PRESSED_UP 0x10800
#define PRESSED_DOWN 0x20400
#define PRESSED_RIGHT 0x40100
#define PRESSED_LEFT 0x80200
extern s32 pads_held[]; /* the buttons newly pressed, without the stick's part taken for the cross */
enum { SOUND_MOVE = 0x2B, SOUND_CHOOSE = 0x2C, SOUND_GO = 0x2D, SOUND_BACK = 0x2E };

/* the lines of the first page */
enum { LINE_STORY = 0, LINE_SECOND = 1, LINE_LAST = 3 };

/* a rider who stands on the title */
typedef struct TitleRider {
    /* 0x00 */ u8 pad00[0x2F];
    /* 0x2F */ u8 who;
} TitleRider;

extern u8 title_choice;  /* what the menu tells its parent */
extern u8 story_quit;
extern u8 town_visited;
extern Xform title_front_place;

/* files in the cartridge */
extern u8 title_backdrop_file[];
extern u8 title_letters_file[];
extern u8 intro_snapshots_rom_end_end[];
extern u8 title_letters_file_end[];

void TitleMenuLeave(void);
void TitleMenuUpdate(void);
void TitleMenuBegin(void);
void TitleMenuWaitLoad(void);
void TitleCodeShorter(void);
void TitleCodeLonger(void);
void ProgressOpenAll(void);
void ProgressOpenMost(void);
void ProgressNew(void);
void TitleBackdropStart(void *);
void TitleLinesStart(void *);
void TitleBlinkStart(void *);
void TitlePlaceStart(void *);
void TitleRiderStart(void *);

s32 CutsceneAnswerNo(void);
void SheetSpriteMakeWhitePalette(void);
void MenuViewFullScreen();
void EepromWriteAllAsk(u8 *data);
s32 EepromWriteAllAnswer(void);
s32 RomLoadsLeft(void);
void PushStartMake();
void SongPlay();
void SongFadeOut();
void ChannelPlayFullLowEcho();
void SoundOnceFullLowEcho();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneRunStep();
void SceneMakeTasks();
void *TaskStart();
void ViewSetPlace();
void ViewSetLens(Camera *camera, f32 angle, f32 aspect, f32 near, f32 far);
void ViewAdd();
void ViewGroupSetCamera(u16 camera, void *view);
void ViewFade();
s32 ViewFadeLeft();
void ViewSetFadeColour();
void ViewRemove();

/*
 * @routine 800154E0 TitleMenuTell
 * WHAT IT DOES: Tells the parent scene what was chosen on the title.
 * HOW: Passes the mark on.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuTell(void) {
    SceneSetResult(title_choice);
}

/*
 * @routine 80015504 TitleMenuLeave
 * WHAT IT DOES: Leaves the title menu once it is dark.
 * HOW: Turns the line chosen into the game's mode and the mark for the parent (1 for the story and the last line, 2 for the second, 3 for the third, 4 when nothing was pressed for a long time),
 *      then gives the memory back.
 * Entry: nothing. Exit: the mode and the course.
 */
void TitleMenuLeave(void) {
    TitleMenu *menu = SceneMemory();

    if (ViewFadeLeft(0) == 0) {
        ViewFade(0, 0, 0);
        title_choice = 1;
        if (menu->cursor == LINE_LAST) {
            session->mode = 0xFF;
        } else if (menu->page == 1) {
            session->mode = menu->cursor;
            session->course = 0;
        } else if (menu->cursor == LINE_SECOND) {
            title_choice = 2;
        } else {
            title_choice = 3;
            session->mode = 0xFE;
        }
        if (menu->timer == 900) {
            session->mode = 0;
            session->course = 0;
            title_choice = 4;
        }
        ViewRemove(&menu->camera);
        ViewRemove(&menu->front);
        menu->backdrop = BlockFree(menu->backdrop);
        menu->letters = BlockFree(menu->letters);
        SceneEnd(TitleMenuTell);
    }
}

/*
 * @routine 8001563C TitleMenuSendBlock
 * WHAT IT DOES: Sends a cleared block through a slow transfer, waits for the answer and goes to the menu. Nothing is known to reach it.
 * HOW: Asks until there is an answer and plays one of two sounds for it.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuSendBlock(void) {
    u8 block[0x200];
    s32 answer;
    s32 i;

    for (i = 0x1FF; i >= 0; i--) {
        block[i] = 0;
    }
    EepromWriteAllAsk(block);
    do {
        answer = EepromWriteAllAnswer();
    } while (answer == -1);
    if (answer == 0) {
        SoundOnceFullLowEcho(SOUND_CHOOSE);
    } else {
        SoundOnceFullLowEcho(SOUND_MOVE);
    }
    SceneSetStep(TitleMenuUpdate);
}

/*
 * @routine 800156AC TitleMenuUpdate
 * WHAT IT DOES: Runs the title menu.
 * HOW: Moves the cursor on the page shown and takes the line; the story opens the second page. Fifteen seconds without a button end it.
 *      While a debug mark is set, two buttons held open everything in the saved game.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuUpdate(void) {
    TitleMenu *menu = SceneMemory();
    u16 unused;
    s16 old;

    if (menu->music_wait != 0) {
        menu->music_wait--;
        if (menu->music_wait == 0) {
            SongPlay(0x1C);
        }
    }
    if (!(pads_pressed[0] & 0x20) || !(pads_pressed[3] & 0x10)) {
        switch (menu->page) {
        case 0:
            old = menu->cursor;
            if (pads_pressed[0] & PRESSED_UP) {
                if (old != 0) {
                    menu->cursor = old - 1;
                } else {
                    menu->cursor = menu->line_count - 1;
                }
            } else if (pads_pressed[0] & PRESSED_DOWN) {
                if (old < menu->line_count - 1) {
                    menu->cursor = old + 1;
                } else {
                    menu->cursor = 0;
                }
            }
            menu->timer++;
            if (old != menu->cursor) {
                ChannelPlayFullLowEcho(SOUND_MOVE, 1);
                if (menu->timer > 720) {
                    menu->timer = 720;
                }
            }
            if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
                ChannelPlayFullLowEcho(SOUND_CHOOSE, 1);
                if (menu->cursor == LINE_STORY) {
                    menu->page = 1;
                } else {
                    SongFadeOut(0x20);
                    ViewFade(0, 0xFF, 0x10);
                    SceneRunStep(TitleMenuLeave);
                }
            } else if (menu->timer == 900) {
                SongFadeOut(0x20);
                ViewFade(0, 0xFF, 0x10);
                SceneRunStep(TitleMenuLeave);
            }
            break;
        case 1:
            old = menu->cursor;
            if (pads_pressed[0] & PRESSED_UP) {
                if (old != 0) {
                    menu->cursor = old - 1;
                } else {
                    menu->cursor = 1;
                }
            } else if (pads_pressed[0] & PRESSED_DOWN) {
                if (old < 1) {
                    menu->cursor = old + 1;
                } else {
                    menu->cursor = 0;
                }
            }
            if (old != menu->cursor) {
                ChannelPlayFullLowEcho(SOUND_MOVE, 1);
            }
            if (pads_pressed[0] & PRESSED_B) {
                SoundOnceFullLowEcho(SOUND_BACK);
                menu->cursor = 0;
                menu->page = 0;
            } else if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
                if (story_quit != 0) {
                    if (pads_held[0] & 0x100) {
                        ProgressOpenAll();
                    } else if (pads_held[0] & 0x200) {
                        ProgressOpenMost();
                    }
                }
                ChannelPlayFullLowEcho(SOUND_CHOOSE, 1);
                SongFadeOut(0x20);
                ViewFade(0, 0xFF, 8);
                SceneRunStep(TitleMenuLeave);
            }
            break;
        }
    }
    TitleCodeShorter();
    TitleCodeLonger();
}

/*
 * @routine 80015960 TitleMenuBegin
 * WHAT IT DOES: Starts the menu once the title has come up.
 * HOW: Waits for the fade, plays the title's call.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuBegin(void) {
    if (ViewFadeLeft(0) == 0) {
        ViewSetFadeColour(0, 0, 0, 0);
        ChannelPlayFullLowEcho(0x135, 0);
        SceneSetStep(TitleMenuUpdate);
    }
}

/*
 * @routine 800159AC TitleMenuWaitLoad
 * WHAT IT DOES: Lets the title come up when all of it is loaded.
 * HOW: Waits three frames and then for the loads, and starts the fade.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuWaitLoad(void) {
    TitleMenu *menu = SceneMemory();

    menu->timer++;
    if (menu->timer >= 3) {
        menu->timer = 2;
        if (RomLoadsLeft() == 0) {
            menu->timer = 0;
            ViewFade(0, 0, 0x10);
            SceneSetStep(TitleMenuBegin);
        }
    }
}

/*
 * @routine 80015A18 TitleMenuStart
 * WHAT IT DOES: Makes the title screen.
 * HOW: Two cameras, the files, a new saved game in memory, and the tasks: backdrop, lines, prompt, seven riders and their light.
 *      The cursor starts on the mode that was played last.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuStart(void) {
    TitleMenu *menu = SceneGetMemory(sizeof(TitleMenu));
    TitleRider *rider;
    void *letters;
    s32 i;

    ViewFade(0, 0xFF, 0);
    SheetSpriteMakeWhitePalette();
    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    ViewAdd(&menu->camera, 0, 8, 10, 0);
    ViewSetPlace(&menu->camera, 0, 0, -160, -120, 159, 119);
    MenuViewFullScreen(&menu->front, 0, 8, 0);
    ViewSetLens(&menu->front, 40.0f, 1.3333334f, 10.0f, 10000.0f);
    ViewGroupSetCamera(menu->front.id, &title_front_place);
    menu->backdrop = LoadPacked(title_backdrop_file, intro_snapshots_rom_end_end, 0x7B50);
    letters = LoadPacked(title_letters_file, title_letters_file_end, 0x2238);
    menu->cursor = 0;
    menu->line_count = 0;
    menu->page = 0;
    menu->cleared_at_start = 0;
    menu->music_wait = 60;
    menu->code_a = 0;
    menu->code_b = 0;
    menu->letters = letters;
    menu->timer = 0;
    if (session->mode == 0xFE) {
        menu->cursor = 2;
    } else if (session->course == 15) {
        menu->cursor = 1;
    }
    ProgressNew();
    for (i = 0; i < 4; i++) {
        session->wins[i] = 0;
    }
    town_visited = 0;
    if (CutsceneAnswerNo() == 0) {
        menu->line_count = 3;
    } else {
        menu->line_count = 4;
    }
    TaskStart(TitleBackdropStart, 0, 0, 0x64);
    TaskStart(TitleLinesStart, 0, 0, 0x62);
    TaskStart(TitleBlinkStart, 0, 0, 0x62);
    for (i = 0; i < 7; i++) {
        rider = TaskStart(TitleRiderStart, 0, 0, 0x62);
        if (rider != NULL) {
            rider->who = i;
        }
    }
    TaskStart(TitlePlaceStart, 0, 0, 0x62);
    PushStartMake(1, 0x20, 0, 0, 8, 7);
    SceneSetStep(TitleMenuWaitLoad);
}
