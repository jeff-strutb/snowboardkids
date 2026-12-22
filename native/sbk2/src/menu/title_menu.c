/* The title screen's menu: the modes, and new or saved game for the story. */
#include "sbk2.h"
#include "menu.h"

/* the buttons newly pressed, for each player; the stick counts as the cross */
extern s32 pads_pressed[];
#define PRESSED_A 0x8000
#define PRESSED_B 0x4000
#define PRESSED_START 0x1000
#define PRESSED_UP 0x10800
#define PRESSED_DOWN 0x20400
#define PRESSED_RIGHT 0x40100
#define PRESSED_LEFT 0x80200
extern s32 pads_held[]; /* the buttons that are down */
enum { SOUND_MOVE = 0x2B, SOUND_CHOOSE = 0x2C, SOUND_GO = 0x2D, SOUND_BACK = 0x2E };

/* the lines of the first page */
enum { LINE_STORY = 0, LINE_SECOND = 1, LINE_LAST = 3 };
/* the third line of the second page: the port's own, the game over the network */
enum { LINE_NET = 2 };

#define IDLE_END 900        /* steps without a button until a demo is shown */
#define IDLE_MOVED 720      /* moving the cursor puts the count back to here at most */

extern u8 title_choice;  /* what the menu tells its parent */
extern u8 story_quit;
extern u8 town_visited;
extern Xform title_front_place;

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

    if (ViewFadeLeft(NULL) == 0) {
        ViewFade(NULL, 0, 0);
        title_choice = 1;
        if (menu->cursor == LINE_LAST) {
            session->mode = PLAY_HIDDEN_LINE;
        } else if (menu->page == 1) {
            session->mode = menu->cursor == LINE_NET ? PLAY_NET : menu->cursor;
            session->course = 0;
        } else if (menu->cursor == LINE_SECOND) {
            title_choice = 2;
        } else {
            title_choice = 3;
            session->mode = PLAY_OPTIONS;
        }
        if (menu->timer == IDLE_END) {
            session->mode = PLAY_STORY;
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
 * WHAT IT DOES: Clears all of the memory for saved games and goes to the menu. Nothing is known to reach it.
 * HOW: Writes a cleared block and plays one of two sounds for the answer.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuSendBlock(void) {
    u8 block[MACHINE_SAVE_BYTES];
    s32 answer;

    memset(block, 0, sizeof(block));
    EepromWriteAllAsk(block);
    answer = EepromWriteAllAnswer();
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
 *      All of it is counted and pressed and none of it is seen here, so it runs on whole steps.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuUpdate(void) {
    TitleMenu *menu = SceneMemory();
    s16 old;

    if (!TickWhole()) {
        return;
    }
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
                if (menu->timer > IDLE_MOVED) {
                    menu->timer = IDLE_MOVED;
                }
            }
            if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
                ChannelPlayFullLowEcho(SOUND_CHOOSE, 1);
                if (menu->cursor == LINE_STORY) {
                    menu->page = 1;
                } else {
                    SongFadeOut(0x20);
                    ViewFade(NULL, 0xFF, 0x10);
                    SceneRunStep(TitleMenuLeave);
                }
            } else if (menu->timer == IDLE_END) {
                SongFadeOut(0x20);
                ViewFade(NULL, 0xFF, 0x10);
                SceneRunStep(TitleMenuLeave);
            }
            break;
        case 1:
            old = menu->cursor;
            if (pads_pressed[0] & PRESSED_UP) {
                if (old != 0) {
                    menu->cursor = old - 1;
                } else {
                    menu->cursor = TitleSecondLines() - 1;
                }
            } else if (pads_pressed[0] & PRESSED_DOWN) {
                if (old < TitleSecondLines() - 1) {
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
                ViewFade(NULL, 0xFF, 8);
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
    if (ViewFadeLeft(NULL) == 0) {
        ViewSetFadeColour(NULL, 0, 0, 0);
        ChannelPlayFullLowEcho(0x135, 0);
        SceneSetStep(TitleMenuUpdate);
    }
}

/*
 * @routine 800159AC TitleMenuWaitLoad
 * WHAT IT DOES: Lets the title come up when all of it is loaded.
 * HOW: Waits three steps and then for the loads, and starts the fade.
 * Entry: nothing. Exit: nothing.
 */
void TitleMenuWaitLoad(void) {
    TitleMenu *menu = SceneMemory();

    if (!TickWhole()) {
        return;
    }
    menu->timer++;
    if (menu->timer >= 3) {
        menu->timer = 2;
        if (RomLoadsLeft() == 0) {
            menu->timer = 0;
            ViewFade(NULL, 0, 0x10);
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
    const SpriteSheet *letters;
    s32 i;

    ViewFade(NULL, 0xFF, 0);
    SheetSpriteMakeWhitePalette();
    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    ViewAdd(&menu->camera, NULL, 8, 10, 0);
    ViewSetPlace(&menu->camera, 0, 0, -160, -120, 159, 119);
    MenuViewFullScreen(&menu->front, 0, 8, 0);
    ViewSetLens(&menu->front, 40.0f, 1.3333334f, 10.0f, 10000.0f);
    ViewGroupSetCamera(menu->front.group, &title_front_place);
    menu->backdrop = LoadPacked(FILE_TITLE_BACKDROP);
    letters = LoadPacked(FILE_TITLE_LETTERS);
    menu->cursor = 0;
    menu->line_count = 0;
    menu->page = 0;
    menu->unk3BE = 0;
    menu->music_wait = 60;
    menu->code_a = 0;
    menu->code_b = 0;
    menu->letters = letters;
    menu->timer = 0;
    if (session->mode == PLAY_OPTIONS) {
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
