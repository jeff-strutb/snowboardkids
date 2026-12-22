/* The screen with the three saved games: reading them from the cartridge, choosing
 * one to play or to save over, and the windows that ask first. */
#include "sbk2.h"

enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000, BUTTON_START = 0x1000 };
#define PRESS_UP 0x10800 /* the pad or the stick */
#define PRESS_DOWN 0x20400

#define SLOTS 3
#define NO_SLOT 99       /* nothing is marked while the screen fades out */
#define NEW_GAME 3       /* the window's own panel: the game being played */
#define READ_FAILED 99   /* tries, when the cartridge does not answer */
#define SAVE_FAILED 98
#define CHECKED_BYTES (sizeof(SaveData) - 4)
#define MOST_MONEY 9999999

enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

enum {
    SLOTS_SLIDE_IN = 0,
    SLOTS_CHOOSE = 1,
    SLOTS_CHOSEN = 2,
    SLOTS_ASK = 3,
    SLOTS_NAME_START = 5,
    SLOTS_NAME_RISE = 6,
    SLOTS_NAME_WAIT = 7,
    SLOTS_NAME_SHOW = 8,
    SLOTS_NAME_TAKEN = 9,
    SLOTS_NAME_BACK = 10,
    SLOTS_NAME_AGAIN = 11,
    SLOTS_LEAVE = 12,
    SLOTS_WRITE = 20,
    SLOTS_WRITING = 21,
    SLOTS_WRITTEN = 22,
    SLOTS_GO_ON = 23,
    SLOTS_COPY = 24,
    SLOTS_READ = 40,
    SLOTS_READING = 41,
    SLOTS_WINDOW_OPEN = 50,
    SLOTS_WINDOW = 51,
    SLOTS_WINDOW_CHOSEN = 52,
    SLOTS_WINDOW_NOTE = 53,
    SLOTS_WINDOW_SHUT = 55,
    SLOTS_WINDOW_DONE = 56,
    SLOTS_CONFIRM = 60
};

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

typedef struct SaveData {
    /* 0x00 */ u8 mark[8]; /* "SNOW2EEP" */
    /* 0x08 */ s32 checksum;
    /* 0x0C */ s32 money;
    /* 0x10 */ u8 courses[16];
    /* 0x20 */ u8 battle_courses[4];
    /* 0x24 */ u8 more_battle_courses[12];
    /* 0x30 */ u8 boards[18];
    /* 0x42 */ u8 new_boards[9];
    /* 0x4B */ u8 new_specials[3];
    /* 0x4E */ u8 seventh_rider_open;
    /* 0x4F */ u8 eighth_rider_open;
    /* 0x50 */ u8 ninth_rider_open;
    /* 0x51 */ u8 ending_scene_due;
    /* 0x52 */ u8 pad52[10];
} SaveData; /* 0x5C */

typedef struct SaveSlots {
    /* 0x000 */ View views[5]; /* the backdrop, a panel for each slot, the new game's */
    /* 0x938 */ SaveData slots[SLOTS];
    /* 0xA4C */ SaveData before; /* what stood in the slot that is written */
    /* 0xAA8 */ void *files[5];
    /* 0xABC */ s16 slide;
    /* 0xABE */ s16 window_x;
    /* 0xAC0 */ s16 name_y;
    /* 0xAC2 */ s16 name_rest;
    /* 0xAC4 */ u16 timer;       /* also the slot being read */
    /* 0xAC6 */ u16 state;
    /* 0xAC8 */ u8 slot;
    /* 0xAC9 */ u8 saving;       /* a game is being played already */
    /* 0xACA */ u8 written;      /* 1 well, 2 not */
    /* 0xACB */ u8 message;
    /* 0xACC */ u8 used_count;
    /* 0xACD */ u8 tries;
    /* 0xACE */ u8 used[SLOTS];
    /* 0xAD1 */ u8 was_used;
    /* 0xAD2 */ u8 target;
    /* 0xAD3 */ u8 window_size;
    /* 0xAD4 */ u8 window_step;
    /* 0xAD5 */ u8 window;       /* which one is open */
    /* 0xAD6 */ u8 choice;
    /* 0xAD7 */ u8 kept_slot;
    /* 0xAD8 */ u8 wait;
    /* 0xAD9 */ u8 padAD9[7];
} SaveSlots; /* 0xAE0 */

typedef struct Game {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 mode; /* 0 alone */
    /* 0x05 */ u8 pad05[0x19];
    /* 0x1E */ u8 slot;
    /* 0x1F */ u8 pad1F[5];
    /* 0x24 */ u8 expert;
    /* 0x25 */ u8 ending_seen;
} Game;

typedef struct SlotTask {
    /* 0x00 */ u8 pad00[0x1C];
    /* 0x1C */ u8 mark_slot;
    /* 0x1D */ u8 pad1D[0x2B];
    /* 0x48 */ u8 side;
    /* 0x49 */ u8 pad49[0x87];
    /* 0xD0 */ u8 panel_slot;
    /* 0xD1 */ u8 padD1[0x1F];
    /* 0xF0 */ u8 face_slot;
} SlotTask;

extern u8 save_mark[];  /* "SNOW2EEP" */
extern SaveData *saved_game;
extern Game *session;
extern u32 pads_pressed[]; /* the buttons pressed in this frame, by pad */
extern u8 coin_file[], coin_file_end[], window_marks_sheet[], window_marks_sheet_end[], designs_sheet[], designs_sheet_end[], course_marks_file[], course_marks_file_end[];

void BytesClear();
void MenuViewFullScreen();
void SlotLabelInit();
void SlotPakWindowInit();
void SlotMarksInit();
void SlotEmptyInit();
void SlotNumbersInit();
void SlotTitleInit();
void SlotMoneyInit();
void SlotWaitPictureInit();
void SlotSparksInit();
void SlotQuestionInit();
void SlotPointerInit();
void *LettersLoad();
void EepromLookAsk(void);
s32 EepromLookAnswer(void);
void EepromReadAsk(u8 slot, SaveData *data);
s32 EepromReadAnswer(void);
void EepromSaveAsk(u8 slot);
s32 EepromSaveAnswer(void);
void SongFadeOut();
void SoundOnceFullLowEcho();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
s16 TaskRoom(s32 kind);
void TaskEndKind(u8 kind);
void TaskEndKindId(u8 kind, u8 id);
void ViewSetPlace(View *view, s16 x, s16 y, s16 left, s16 top, s16 right, s16 bottom);
void ViewAdd(View *view, View *after, u16 id, s32 depth, s32 kind);
void ViewFade();
s32 ViewFadeLeft();
void ViewClearColour();
void ViewKeepColour();
void ViewSetGroup(View *view, u16 id);
void ViewRemove();
void SaveSlotsMarkCurrent(void);
void SaveSlotsUpdate(void);
void SaveSlotsClose(void);
void SaveSlotsReturnOn(void);
void SaveSlotsReturnBack(void);
void SaveSlotsShakePanel(void);
void SaveSlotsCheckRead(u16 slot, s32 failed);
u8 SaveDataMend(SaveData *data);
void SaveSlotsVerifyWrite(void);
void SaveSlotsShutPanel(void);

/*
 * @routine 8001C920 SaveSlotsInit
 * WHAT IT DOES: Opens the screen of the three saved games.
 * HOW: Sets up its memory, files, views and tasks and asks the cartridge's memory up to three times whether it is there. The mark in the save data in use tells whether a game is being played already, which is then to be saved; its own panel shows it.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsInit(void) {
    SaveSlots *scene;
    SlotTask *task;
    s32 i;
    s32 answer;
    s16 x;

    scene = SceneGetMemory(sizeof(SaveSlots));
    SceneMakeTasks(20, 20, 20, 0, 0, 0, 0, 0);
    BytesClear(scene, sizeof(SaveSlots));
    scene->state = SLOTS_READ;
    scene->slot = SLOTS;
    scene->slide = -320;
    scene->window_x = -88;
    scene->timer = 0;
    scene->used_count = 0;
    scene->name_y = -224;
    scene->target = 0;
    scene->window_step = 0;
    scene->window_size = 0;
    scene->window = 0;
    scene->choice = 0;
    scene->files[0] = LoadPacked(course_marks_file, course_marks_file_end, 0x2278);
    scene->files[3] = LettersLoad(1);
    scene->files[4] = LoadPacked(coin_file, coin_file_end, 0x388);
    scene->files[1] = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    scene->files[2] = LoadPacked(designs_sheet, designs_sheet_end, 0x9488);
    MenuViewFullScreen(&scene->views[0], 8, 10, 1);
    for (i = 0; i < SLOTS; i++) {
        ViewAdd(&scene->views[i + 1], NULL, i + 9, 5, 0);
        ViewSetGroup(&scene->views[i + 1], i + 10);
        if (i & 1) {
            x = scene->slide * -1;
        } else {
            x = scene->slide;
        }
        ViewSetPlace(&scene->views[i + 1], x, i * 56 - 48, -160, -24, 160, 24);
        ViewFade(&scene->views[i + 1], 0, 0);
        ViewFade(NULL, 0, 0);
        scene->used[i] = 0;
    }
    for (i = 0; i < 3; i++) {
        EepromLookAsk();
        do {
            answer = EepromLookAnswer();
        } while (answer == -1);
        if (answer == 1) {
            scene->tries = 0;
            break;
        }
        if (answer == 2) {
            scene->tries = READ_FAILED;
            break;
        }
        if (answer == 0) {
            scene->tries = READ_FAILED;
            break;
        }
        scene->tries++;
    }
    for (i = 0; i < SLOTS; i++) {
        task = TaskStart(SlotLabelInit, 0, 0, 0x5A);
        task->panel_slot = i;
        if (scene->tries != 0) {
            task = TaskStart(SlotEmptyInit, 0, 0, 0x5B);
            task->mark_slot = i;
        }
    }
    if (scene->tries != 0) {
        scene->state = SLOTS_SLIDE_IN;
    } else {
        TaskStart(SlotPointerInit, 0, 0, 0x5B);
    }
    scene->saving = 0;
    for (i = 0; i < 8; i++) {
        if (saved_game->mark[i] != 0) {
            scene->saving = 1;
            break;
        }
    }
    TaskStart(SlotMoneyInit, 0, 0, 0x5B);
    TaskStart(SlotWaitPictureInit, 0, 0, 0x5B);
    TaskStart(SlotQuestionInit, 0, 0, 0x5B);
    if (scene->saving == 1) {
        task = TaskStart(SlotLabelInit, 0, 0, 0x5A);
        task->panel_slot = NEW_GAME;
        scene->was_used = 0;
        ViewAdd(&scene->views[4], NULL, 12, 6, 0);
        ViewSetGroup(&scene->views[4], 13);
        ViewSetPlace(&scene->views[4], -320, -48, -160, -24, 160, 24);
        saved_game->money = session->money;
        SceneSetStep(SaveSlotsMarkCurrent);
    } else {
        SceneSetStep(SaveSlotsUpdate);
    }
    TaskRoom(0);
}

/*
 * @routine 8001CD58 SaveSlotsMarkCurrent
 * WHAT IT DOES: Puts the mark on the slot of the game being played.
 * HOW: Runs for one frame before the screen itself does.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsMarkCurrent(void) {
    SaveSlots *scene;

    scene = SceneMemory();
    scene->slot = session->slot;
    SceneSetStep(SaveSlotsUpdate);
}

/*
 * @routine 8001CD90 SaveSlotsUpdate
 * WHAT IT DOES: Runs the screen of the saved games.
 * HOW: By state: the three slots are read one after the other, the panels slide in, a slot is chosen, and then it is loaded, or the game being played is written into it while its panel moves there. The windows are drawn by a task that reads window and choice; when one shuts, what was chosen in it decides where to go on. When the cartridge did not answer, the window leads to state 54, which nothing here handles, so the screen stays as it is.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsUpdate(void) {
    SaveSlots *scene;
    SlotTask *mark;
    SlotTask *face;
    SlotTask *side;
    s32 i;
    u32 old;
    s32 last;
    s32 answer;
    s16 x;

    scene = SceneMemory();
    switch (scene->state) {
    case SLOTS_READ:
        EepromReadAsk(scene->timer, &scene->slots[scene->timer]);
        scene->state = SLOTS_READING;
        break;
    case SLOTS_READING:
        answer = EepromReadAnswer();
        if (answer == -1) {
            break;
        }
        SaveSlotsCheckRead(scene->timer, answer);
        if (scene->tries == 0) {
            face = NULL;
            if (scene->used[scene->timer] != 0) {
                mark = TaskStart(SlotMarksInit, 2, scene->timer, 0x5B);
                face = TaskStart(SlotNumbersInit, 2, scene->timer, 0x5B);
            } else {
                mark = TaskStart(SlotEmptyInit, 2, scene->timer, 0x5B);
            }
            if (mark != NULL) {
                mark->mark_slot = scene->timer;
            }
            if (face != NULL) {
                face->face_slot = scene->timer;
            }
        }
        scene->timer++;
        if (scene->timer == SLOTS) {
            scene->timer = 0;
            scene->state = SLOTS_SLIDE_IN;
        } else {
            scene->state = SLOTS_READ;
        }
        break;
    case SLOTS_SLIDE_IN:
        scene->slide += 32;
        if (scene->slide == 0) {
            if (scene->tries >= SAVE_FAILED && scene->saving == 0) {
                scene->state = SLOTS_WINDOW_OPEN;
                if (scene->tries == SAVE_FAILED) {
                    scene->window = 9;
                } else {
                    scene->window = 8;
                }
            } else {
                scene->state = SLOTS_WINDOW_OPEN;
                if (scene->saving == 0) {
                    scene->message = 0;
                    scene->window = 0;
                    if (scene->used_count != 0) {
                        scene->choice = 1;
                    } else {
                        scene->choice = 0;
                    }
                } else {
                    scene->message = 9;
                    if (session->ending_seen == 0) {
                        scene->window = 1;
                    } else {
                        scene->window = 2;
                    }
                    scene->choice = 0;
                }
            }
            TaskStart(SlotTitleInit, 0, 0, 0x59);
        }
        for (i = 0; i < SLOTS; i++) {
            if (i & 1) {
                x = scene->slide * -1;
            } else {
                x = scene->slide;
            }
            ViewSetPlace(&scene->views[i + 1], x, i * 56 - 48, -160, -24, 160, 24);
        }
        break;
    case SLOTS_CHOOSE:
        old = scene->slot;
        if (pads_pressed[0] & PRESS_UP) {
            if (old != 0) {
                scene->slot = old - 1;
            }
        } else if (pads_pressed[0] & PRESS_DOWN) {
            if (old < SLOTS - 1) {
                scene->slot = old + 1;
            }
        } else if (pads_pressed[0] & BUTTON_A) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            if (scene->saving == 0 && scene->used[scene->slot] != 1) {
                scene->choice = 99;
                scene->message = 2;
                scene->state = SLOTS_CONFIRM;
            } else {
                scene->state = SLOTS_CHOSEN;
                scene->timer = 0;
            }
        } else if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            if (scene->saving == 0) {
                scene->state = SLOTS_WINDOW_OPEN;
                scene->window = 0;
                scene->choice = 1;
                scene->message = 0;
            } else {
                scene->message = 9;
                if (session->ending_seen == 0) {
                    scene->window = 1;
                } else {
                    scene->window = 2;
                }
                scene->state = SLOTS_WINDOW_OPEN;
            }
        }
        if (old != scene->slot) {
            SoundOnceFullLowEcho(SOUND_MOVE);
        }
        break;
    case SLOTS_CHOSEN:
        scene->timer++;
        if (scene->timer == 17) {
            scene->timer = 0;
            if (scene->slots[scene->slot].courses[11] == 1 && scene->saving == 0 && session->mode == 0) {
                scene->state = SLOTS_WINDOW_OPEN;
                scene->window = 10;
                scene->message = 11;
                scene->choice = 0;
            } else {
                if (scene->saving == 0) {
                    scene->window = 0;
                }
                scene->state = SLOTS_ASK;
            }
        }
        break;
    case SLOTS_ASK:
        if (pads_pressed[0] & BUTTON_A) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            if (scene->saving == 0) {
                session->slot = scene->slot;
                scene->message = 1;
                scene->state = SLOTS_NAME_START;
                *saved_game = scene->slots[scene->slot];
                session->money = scene->slots[scene->slot].money;
            } else {
                session->slot = scene->slot;
                scene->state = SLOTS_COPY;
                scene->wait = 3;
                scene->was_used = scene->used[scene->slot];
                scene->before = scene->slots[scene->slot];
                scene->slots[scene->slot] = *saved_game;
                scene->target = scene->slot + 1;
                if (scene->used[scene->slot] == 0) {
                    scene->used[scene->slot] = 1;
                    scene->used_count++;
                } else {
                    scene->was_used = 1;
                }
                face = NULL;
                EepromSaveAsk(scene->slot);
                scene->tries = 0;
                scene->written = 0;
                if (scene->was_used != 0) {
                    mark = TaskStart(SlotMarksInit, 1, 0, 0x5A);
                    face = TaskStart(SlotNumbersInit, 1, 0, 0x5A);
                } else {
                    mark = TaskStart(SlotEmptyInit, 1, 0, 0x5A);
                }
                if (mark != NULL) {
                    mark->mark_slot = NEW_GAME;
                }
                if (face != NULL) {
                    face->face_slot = NEW_GAME;
                }
                for (i = 0; i < 2; i++) {
                    TaskRoom(0);
                    side = TaskStart(SlotSparksInit, 1, 0, 0x59);
                    if (side != NULL) {
                        side->side = i;
                    }
                }
                scene->slide = 120;
                ViewSetPlace(&scene->views[4], 0, scene->slot * 56 - 48, -120, -24, scene->slide, 24);
                ViewKeepColour(&scene->views[4]);
            }
        } else if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            if (scene->window == 10) {
                session->expert = 0;
                scene->state = SLOTS_WINDOW_OPEN;
                scene->message = 11;
            } else {
                scene->state = SLOTS_CHOOSE;
            }
        }
        break;
    case SLOTS_NAME_START:
        TaskStart(SlotPakWindowInit, 0, 0, 0x5A);
        scene->state = SLOTS_NAME_RISE;
        break;
    case SLOTS_NAME_RISE:
        scene->name_y += 30;
        if (scene->name_y >= -40) {
            scene->name_y = -40;
            scene->name_rest = -40;
            scene->state = SLOTS_NAME_WAIT;
            scene->timer = 0;
        }
        break;
    case SLOTS_NAME_WAIT:
        scene->timer++;
        if (scene->timer == 5) {
            scene->timer = 0;
            scene->state = SLOTS_NAME_SHOW;
        }
        break;
    case SLOTS_NAME_SHOW:
        SaveSlotsShakePanel();
        if (pads_pressed[0] & BUTTON_A) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            scene->state = SLOTS_NAME_TAKEN;
            scene->timer = 0;
            scene->name_y = scene->name_rest;
        }
        break;
    case SLOTS_NAME_TAKEN:
    case SLOTS_NAME_BACK:
        scene->timer++;
        if (scene->timer == 16) {
            scene->timer = 0;
            if (scene->state == SLOTS_NAME_BACK) {
                scene->timer = 1;
                scene->state = SLOTS_LEAVE;
            } else {
                scene->state = SLOTS_NAME_AGAIN;
            }
        }
        break;
    case SLOTS_NAME_AGAIN:
        SaveSlotsShakePanel();
        if (pads_pressed[0] & BUTTON_A) {
            scene->timer = 0;
            scene->name_y = scene->name_rest;
            SoundOnceFullLowEcho(SOUND_DECIDE);
            scene->state = SLOTS_NAME_BACK;
        }
        break;
    case SLOTS_CONFIRM:
        if (pads_pressed[0] & (BUTTON_A | BUTTON_START)) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            scene->state = SLOTS_NAME_START;
            scene->slot = SLOTS + 1;
        } else if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            if (scene->choice != 99) {
                scene->state = SLOTS_WINDOW_OPEN;
                scene->message = 0;
                scene->slot = scene->kept_slot;
            } else {
                scene->state = SLOTS_CHOOSE;
                scene->message = 10;
            }
        }
        break;
    case SLOTS_WRITE:
        EepromSaveAsk(scene->slot);
        SaveSlotsShutPanel();
        scene->state = SLOTS_WRITING;
        break;
    case SLOTS_COPY:
        scene->wait--;
        if (scene->wait == 0) {
            SoundOnceFullLowEcho(0xB);
            scene->state = SLOTS_WRITING;
            TaskEndKindId(2, scene->slot);
            mark = TaskStart(SlotMarksInit, 2, scene->slot, 0x5B);
            face = TaskStart(SlotNumbersInit, 2, scene->slot, 0x5B);
            if (mark != NULL) {
                mark->mark_slot = scene->slot;
            }
            if (face != NULL) {
                face->face_slot = scene->slot;
            }
            ViewClearColour(&scene->views[4], 0, 0, 0);
        }
        break;
    case SLOTS_WRITING:
        if (scene->written == 0) {
            if (EepromSaveAnswer() != -1) {
                SaveSlotsVerifyWrite();
                if (scene->timer != 0) {
                    scene->tries++;
                    if (scene->tries < 3) {
                        scene->state = SLOTS_WRITE;
                    } else {
                        scene->tries = 0;
                        scene->written = 2;
                    }
                } else {
                    scene->written = 1;
                }
            }
        }
        SaveSlotsShutPanel();
        if (scene->slide == 0 && scene->written != 0) {
            scene->state = SLOTS_WINDOW_OPEN;
            if (scene->written == 1) {
                scene->message = 8;
            } else {
                scene->message = 14;
                scene->used[scene->slot] = scene->was_used;
                scene->slots[scene->slot] = scene->before;
                TaskEndKindId(2, scene->slot);
                face = NULL;
                if (scene->used[scene->slot] != 0) {
                    mark = TaskStart(SlotMarksInit, 2, scene->slot, 0x5B);
                    face = TaskStart(SlotNumbersInit, 2, scene->slot, 0x5B);
                } else {
                    mark = TaskStart(SlotEmptyInit, 2, scene->slot, 0x5B);
                }
                if (mark != NULL) {
                    mark->mark_slot = scene->slot;
                }
                if (face != NULL) {
                    face->face_slot = scene->slot;
                }
            }
            TaskEndKind(1);
        }
        break;
    case SLOTS_WRITTEN:
        if (pads_pressed[0] & BUTTON_A) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            scene->state = SLOTS_GO_ON;
            scene->message = 7;
        }
        break;
    case SLOTS_GO_ON:
        if (pads_pressed[0] & BUTTON_A) {
            SoundOnceFullLowEcho(SOUND_DECIDE);
            scene->state = SLOTS_LEAVE;
            scene->timer = 0;
            scene->slot = NO_SLOT;
        } else if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            scene->message = 9;
            scene->state = SLOTS_WINDOW_OPEN;
            if (session->ending_seen == 0) {
                scene->window = 1;
            } else {
                scene->window = 2;
            }
            scene->slot = scene->kept_slot;
        }
        break;
    case SLOTS_WINDOW_OPEN:
        if (scene->window == 10) {
            last = 4;
            scene->window_size += 3;
        } else {
            last = 6;
            scene->window_size += 2;
        }
        scene->window_step++;
        if (scene->window_step == last) {
            if (scene->tries == 0) {
                scene->state = SLOTS_WINDOW;
            } else if (scene->tries == READ_FAILED) {
                scene->state = 54;
            } else {
                scene->state = SLOTS_WINDOW_NOTE;
            }
        }
        break;
    case SLOTS_WINDOW:
        old = scene->choice;
        last = 2;
        if (scene->window == 10 || scene->window == 2) {
            last = 1;
        }
        if (pads_pressed[0] & PRESS_UP) {
            if (old != 0) {
                scene->choice = old - 1;
            }
        } else if (pads_pressed[0] & PRESS_DOWN) {
            if (old != last) {
                scene->choice = old + 1;
            }
        }
        if (old != scene->choice) {
            SoundOnceFullLowEcho(SOUND_MOVE);
        } else if (pads_pressed[0] & (BUTTON_A | BUTTON_START)) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            scene->state = SLOTS_WINDOW_CHOSEN;
            scene->timer = 0;
        } else if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            if (scene->window == 10) {
                scene->state = SLOTS_CHOOSE;
                scene->message = 10;
                scene->window_step = 0;
                scene->window_size = 0;
            } else if (session->ending_seen != 0) {
                scene->message = 7;
                scene->state = SLOTS_GO_ON;
                scene->kept_slot = scene->slot;
                scene->slot = NO_SLOT;
                scene->window_step = 0;
                scene->window_size = 0;
            } else {
                scene->state = SLOTS_LEAVE;
                scene->slot = NO_SLOT;
                if (scene->saving == 0) {
                    scene->timer = 0;
                } else {
                    scene->timer = 1;
                }
            }
        }
        break;
    case SLOTS_WINDOW_CHOSEN:
        scene->timer++;
        if (scene->timer == 17) {
            scene->timer = 0;
            scene->state = SLOTS_WINDOW_SHUT;
        }
        break;
    case SLOTS_WINDOW_SHUT:
        if (scene->window == 10) {
            scene->window_size -= 3;
        } else {
            scene->window_size -= 2;
        }
        scene->window_step--;
        if (scene->window_step == 0) {
            if (scene->tries == SAVE_FAILED) {
                scene->state = SLOTS_NAME_START;
                scene->message = 2;
                scene->slot = SLOTS + 1;
            } else {
                scene->state = SLOTS_WINDOW_DONE;
            }
        }
        break;
    case SLOTS_WINDOW_DONE:
        if (scene->saving == 0) {
            if (scene->window == 10) {
                scene->state = SLOTS_ASK;
                if (scene->choice == 0) {
                    session->expert = 1;
                    scene->message = 12;
                } else {
                    session->expert = 0;
                    scene->message = 13;
                }
            } else if (scene->choice == 0) {
                scene->state = SLOTS_CONFIRM;
                scene->message = 2;
                scene->kept_slot = scene->slot;
                scene->slot = NO_SLOT;
            } else if (scene->choice == 1) {
                if (scene->used_count == 0) {
                    scene->state = SLOTS_CONFIRM;
                    scene->message = 2;
                } else {
                    scene->state = SLOTS_CHOOSE;
                    scene->message = 10;
                }
            } else {
                scene->state = SLOTS_LEAVE;
                scene->timer = 0;
                scene->slot = NO_SLOT;
            }
        } else if (scene->window == 2) {
            if (scene->choice == 0) {
                scene->state = SLOTS_CHOOSE;
                scene->message = 6;
            } else {
                scene->message = 7;
                scene->state = SLOTS_GO_ON;
                scene->kept_slot = scene->slot;
                scene->slot = NO_SLOT;
            }
        } else if (scene->choice == 0) {
            if (scene->tries == 0) {
                scene->state = SLOTS_CHOOSE;
                scene->message = 6;
            } else {
                scene->state = SLOTS_WINDOW_OPEN;
                scene->window = 6;
            }
        } else if (scene->choice == 1) {
            SoundOnceFullLowEcho(SOUND_DECIDE);
            scene->state = SLOTS_LEAVE;
            scene->timer = 1;
            scene->slot = NO_SLOT;
        } else {
            scene->message = 7;
            scene->state = SLOTS_GO_ON;
            scene->kept_slot = scene->slot;
            scene->slot = NO_SLOT;
        }
        break;
    case SLOTS_WINDOW_NOTE:
        if (pads_pressed[0] & (BUTTON_A | BUTTON_START)) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            scene->state = SLOTS_WINDOW_SHUT;
        }
        break;
    }
    if (scene->state == SLOTS_LEAVE) {
        ViewFade(NULL, 0xFF, 16);
        SceneSetStep(SaveSlotsClose);
    }
}

/*
 * @routine 8001DD54 SaveSlotsClose
 * WHAT IT DOES: Closes the screen once it is dark.
 * HOW: Ends its views, gives its files back and, for a game just begun, puts the mark into the save data in use. The timer tells whether the player goes on or back.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsClose(void) {
    SaveSlots *scene;
    s32 i;

    scene = SceneMemory();
    if (ViewFadeLeft(NULL) == 0) {
        ViewRemove(&scene->views[0]);
        scene->files[0] = BlockFree(scene->files[0]);
        scene->files[1] = BlockFree(scene->files[1]);
        scene->files[2] = BlockFree(scene->files[2]);
        scene->files[3] = BlockFree(scene->files[3]);
        scene->files[4] = BlockFree(scene->files[4]);
        if (scene->saving == 0) {
            for (i = 0; i < SLOTS; i++) {
                ViewRemove(&scene->views[i + 1]);
            }
            for (i = 0; i < 8; i++) {
                saved_game->mark[i] = save_mark[i];
            }
        } else {
            for (i = 0; i < SLOTS + 1; i++) {
                ViewRemove(&scene->views[i + 1]);
            }
        }
        if (scene->timer == 1) {
            SceneEnd(SaveSlotsReturnOn);
        } else {
            SceneEnd(SaveSlotsReturnBack);
        }
    }
}

/*
 * @routine 8001DE84 SaveSlotsReturnOn
 * WHAT IT DOES: Tells the scene that opened the screen to go on.
 * HOW: Its result is 1.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsReturnOn(void) {
    SceneSetResult(1);
}

/*
 * @routine 8001DEA0 SaveSlotsReturnBack
 * WHAT IT DOES: Tells the scene that opened the screen that the player went back.
 * HOW: Its result is 0xFE.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsReturnBack(void) {
    SceneSetResult(0xFE);
}

/*
 * @routine 8001DEBC SaveSlotsShakePanel
 * WHAT IT DOES: Shakes the panel that waits for the player, then lets it rest.
 * HOW: Up and down by two pixels for 15 of every 25 frames.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsShakePanel(void) {
    SaveSlots *scene;
    u16 next;

    scene = SceneMemory();
    if (scene->timer < 15) {
        if (scene->timer & 1) {
            scene->name_y = scene->name_rest - 2;
        } else {
            scene->name_y = scene->name_rest + 2;
        }
    }
    next = scene->timer + 1;
    scene->timer = next % 25;
    if (scene->timer == 15) {
        scene->name_y = scene->name_rest;
    }
}

/*
 * @routine 8001DF5C SaveSlotsCheckRead
 * WHAT IT DOES: Decides whether a slot that was read holds a good game.
 * HOW: The mark must be there and the sum of the bytes must agree; one with values that had to be mended counts as empty. A slot that does not pass is read again, up to three times: the caller counts its number up, so it is counted down here.
 * Entry: the slot, 0 when the reading went well. Exit: nothing.
 */
void SaveSlotsCheckRead(u16 slot, s32 failed) {
    SaveSlots *scene;
    s32 i;
    s32 sum;
    s32 kept;
    s32 size;
    u8 mended;
    u8 *bytes;

    scene = SceneMemory();
    if (failed == 0) {
        for (i = 0; i < 8; i++) {
            if (scene->slots[slot].mark[i] != save_mark[i]) {
                scene->tries++;
                break;
            }
        }
        if (i == 8) {
            size = CHECKED_BYTES;
            bytes = (u8 *)&scene->slots[slot];
            kept = scene->slots[slot].checksum;
            sum = 0;
            scene->slots[slot].checksum = 0;
            for (i = 0; i < size; i++) {
                sum += *bytes++;
            }
            if (sum != kept) {
                scene->tries++;
            } else {
                mended = SaveDataMend(&scene->slots[slot]);
                scene->tries = 0;
                if (mended == 0) {
                    scene->used_count++;
                    scene->used[slot] = 1;
                    if (scene->slot >= SLOTS) {
                        scene->slot = slot;
                    }
                } else {
                    scene->used[slot] = 0;
                }
            }
        }
    } else {
        scene->tries++;
    }
    if (scene->tries != 0) {
        if (scene->tries < 3) {
            scene->timer--;
        } else {
            scene->tries = 0;
            scene->used[slot] = 0;
        }
    }
}

/*
 * @routine 8001E104 SaveDataMend
 * WHAT IT DOES: Mends a saved game whose values cannot be.
 * HOW: Every value past its bounds is set back: money, the state of each course, the boards, the riders' equipment and four switches. The first course and the first boards must be there.
 * Entry: the save data. Exit: 1 when anything had to be mended.
 */
u8 SaveDataMend(SaveData *data) {
    s32 i;
    u8 mended;

    mended = 0;
    if (data->money > MOST_MONEY) {
        data->money = MOST_MONEY;
        mended = 1;
    } else if (data->money < 0) {
        data->money = 0;
        mended = 1;
    }
    for (i = 0; i < 16; i++) {
        if (data->courses[i] >= 6) {
            data->courses[i] = 0;
            mended = 1;
        }
        if (data->battle_courses[i] >= 6) {
            data->battle_courses[i] = 0;
            mended = 1;
        }
    }
    if (data->courses[0] == 0) {
        data->courses[0] = 5;
        mended = 1;
    }
    for (i = 0; i < 3; i++) {
        if (data->battle_courses[i] == 0) {
            data->battle_courses[i] = 5;
            mended = 1;
        }
        if (data->more_battle_courses[i] == 0) {
            data->more_battle_courses[i] = 5;
            mended = 1;
        }
    }
    for (i = 0; i < 18; i++) {
        if (data->boards[i] >= 26) {
            data->boards[i] = 0;
            mended = 1;
        }
    }
    for (i = 0; i < 3; i++) {
        if (data->boards[i * 3] == 0) {
            data->boards[i * 3] = i + 1;
            mended = 1;
        }
    }
    for (i = 0; i < 18; i++) {
        if (data->boards[i] >= 26) {
            data->boards[i] = 1;
            mended = 1;
        }
    }
    for (i = 0; i < 9; i++) {
        if (data->new_boards[i] >= 18) {
            data->new_boards[i] = 17;
            mended = 1;
        }
    }
    for (i = 0; i < 3; i++) {
        if (data->new_specials[i] >= 16) {
            data->new_specials[i] = 15;
            mended = 1;
        }
    }
    if (data->seventh_rider_open >= 2) {
        data->seventh_rider_open = 0;
        mended = 1;
    }
    if (data->eighth_rider_open >= 2) {
        data->eighth_rider_open = 0;
        mended = 1;
    }
    if (data->ninth_rider_open >= 2) {
        data->ninth_rider_open = 0;
        mended = 1;
    }
    if (data->ending_scene_due >= 2) {
        data->ending_scene_due = 0;
        mended = 1;
    }
    return mended;
}

/*
 * @routine 8001E320 SaveSlotsVerifyWrite
 * WHAT IT DOES: Reads the slot just written back and checks it.
 * HOW: Up to three times until the reading succeeds, then by the sum of the bytes. Waits for the cartridge's memory each time.
 * Entry: nothing. Exit: the scene's timer: 0 when the slot is good.
 */
void SaveSlotsVerifyWrite(void) {
    SaveData data;
    SaveSlots *scene;
    s32 sum;
    s32 i;
    s32 answer;
    s32 kept;
    s32 size;
    u8 *bytes;

    scene = SceneMemory();
    scene->timer = 0;
    sum = 0;
    for (i = 0; i < 3; i++) {
        EepromReadAsk(scene->slot, &data);
        do {
            answer = EepromReadAnswer();
        } while (answer == -1);
        if (answer == 0) {
            break;
        }
    }
    if (i < 3) {
        size = CHECKED_BYTES;
        kept = data.checksum;
        data.checksum = 0;
        bytes = (u8 *)&data;
        for (i = 0; i < size; i++) {
            sum += *bytes++;
        }
        if (sum == kept) {
            scene->timer = 0;
        } else {
            scene->timer = 1;
        }
    } else {
        scene->timer = 1;
    }
}

/*
 * @routine 8001E3E8 SaveSlotsShutPanel
 * WHAT IT DOES: Shuts the panel of the game being written a little further.
 * HOW: Takes three pixels off each side of its view until nothing is left.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsShutPanel(void) {
    SaveSlots *scene;

    scene = SceneMemory();
    if (scene->slide != 0) {
        scene->slide -= 3;
        ViewSetPlace(&scene->views[4], 0, scene->slot * 56 - 48, -scene->slide, -24, scene->slide, 24);
    }
}
