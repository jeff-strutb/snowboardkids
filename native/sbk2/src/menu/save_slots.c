/* The screen with the three saved games: reading them from the cartridge, choosing
 * one to play or to save over, and the windows that ask first. */
#include "sbk2.h"
#include "menu.h"

enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000, BUTTON_START = 0x1000 };
#define PRESS_UP 0x10800 /* the pad or the stick */
#define PRESS_DOWN 0x20400

#define NO_SLOT 99          /* nothing is marked while the screen fades out */
#define NEW_GAME SAVE_SLOTS /* the panel and the place of the game being played */
#define NO_CHOICE 99        /* an empty slot was taken, not a line of a window */
#define CHECKED_BYTES ((s32)sizeof(SaveData) - 4)
#define MOST_MONEY 9999999

enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

/* the kinds of the tasks: what stays, the game being written, the rows of the slots */
enum { TASKS_STAY = 0, TASKS_NEW_GAME = 1, TASKS_ROWS = 2 };

/* SaveSlots.window: which one is open */
enum { WINDOW_BEGIN = 0, WINDOW_SAVE = 1, WINDOW_SAVE_ENDING = 2, WINDOW_NOT_WRITTEN = 6, WINDOW_NO_MEMORY = 8,
       WINDOW_FAILED = 9, WINDOW_AGAIN = 10 };

#define SLIDE_STEP 32
#define NAME_STEP 30
#define NAME_REST (-40)
#define SHUT_STEP 3

extern const u8 save_mark[8];   /* "SNOW2EEP" */
extern s32 pads_pressed[];      /* the buttons pressed since the last step, by pad */

/*
 * WHAT IT DOES: Puts the three panels where the slide has them, every other one from the other side.
 * HOW: Moves their views. In a window wider than the console's screen the views stay, open to the window's sides, and what
 *      stands in them moves (shift), from beyond the window's own edge.
 */
static void SlotPanelsPlace(SaveSlots *scene) {
    s32 i;
    s16 x;

    for (i = 0; i < SAVE_SLOTS; i++) {
        x = i & 1 ? -scene->slide : scene->slide;
        scene->shift[i] = 0;
        if (ScreenLeft() < 0.0f) {
            scene->shift[i] = x * ScreenRight() / 320.0f;
            x = 0;
        }
        ViewSetPlace(&scene->views[i + 1], x, i * 56 - 48, -160, -24, 160, 24);
    }
}

/*
 * WHAT IT DOES: Starts what a slot's row shows: its course marks and numbers, or the words of an empty one.
 * Entry: the slot, whether it is used, the tasks' kind, number and priority.
 */
static void SlotRowStart(s32 slot, s32 used, s32 kind, s32 id, s32 priority) {
    SlotRow *row;
    SlotNumbers *numbers;

    numbers = NULL;
    if (used) {
        row = TaskStart(SlotMarksInit, kind, id, priority);
        numbers = TaskStart(SlotNumbersInit, kind, id, priority);
    } else {
        row = TaskStart(SlotEmptyInit, kind, id, priority);
    }
    if (row != NULL) {
        row->slot = slot;
    }
    if (numbers != NULL) {
        numbers->slot = slot;
    }
}

/*
 * WHAT IT DOES: Slides the three panels in, in every tick, and opens the first window when they have come.
 */
static void SlotPanelsSlideIn(SaveSlots *scene) {
    scene->slide += TickPart(SLIDE_STEP);
    if (TickLast() && scene->slide == 0) {
        scene->state = SLOTS_WINDOW_OPEN;
        if (scene->tries >= SLOTS_SAVE_FAILED && scene->saving == 0) {
            if (scene->tries == SLOTS_SAVE_FAILED) {
                scene->window = WINDOW_FAILED;
            } else {
                scene->window = WINDOW_NO_MEMORY;
            }
        } else if (scene->saving == 0) {
            scene->message = 0;
            scene->window = WINDOW_BEGIN;
            scene->choice = scene->used_count != 0 ? 1 : 0;
        } else {
            scene->message = 9;
            scene->window = session->story_over == 0 ? WINDOW_SAVE : WINDOW_SAVE_ENDING;
            scene->choice = 0;
        }
        TaskStart(SlotTitleInit, TASKS_STAY, 0, 0x59);
    }
    SlotPanelsPlace(scene);
}

/*
 * WHAT IT DOES: Lets the window with the words come down, in every tick, until it is in its place.
 */
static void SlotNameRise(SaveSlots *scene) {
    scene->name_y += TickPart(NAME_STEP);
    if (scene->name_y >= NAME_REST) {
        scene->name_y = NAME_REST;
        scene->name_rest = NAME_REST;
        scene->state = SLOTS_NAME_WAIT;
        scene->timer = 0;
    }
}

/*
 * WHAT IT DOES: Goes on once the panel of the game being written is shut and the writing is over.
 * HOW: Tells how it went. When it failed the slot shows again what stood in it.
 */
static void SlotWriteEnd(SaveSlots *scene) {
    if (!TickLast() || scene->slide != 0 || scene->written == 0) {
        return;
    }
    scene->state = SLOTS_WINDOW_OPEN;
    if (scene->written == 1) {
        scene->message = 8;
    } else {
        scene->message = 14;
        scene->used[scene->slot] = scene->used[NEW_GAME];
        scene->slots[scene->slot] = scene->slots[NEW_GAME];
        TaskEndKindId(TASKS_ROWS, scene->slot);
        SlotRowStart(scene->slot, scene->used[scene->slot], TASKS_ROWS, scene->slot, 0x5B);
    }
    TaskEndKind(TASKS_NEW_GAME);
}

/*
 * @routine 8001C920 SaveSlotsInit
 * WHAT IT DOES: Opens the screen of the three saved games.
 * HOW: Sets up its memory, files, views and tasks and asks the cartridge's memory up to three times whether it is there. The mark in the save data in use tells whether a game is being played already, which is then to be saved; its own panel shows it.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsInit(void) {
    SaveSlots *scene;
    SlotLabel *label;
    SlotRow *row;
    s32 i;
    s32 answer;

    scene = SceneGetMemory(sizeof(SaveSlots));
    SceneMakeTasks(20, 20, 20, 0, 0, 0, 0, 0);
    memset(scene, 0, sizeof(SaveSlots));
    scene->state = SLOTS_READ;
    scene->acted = SLOTS_READ;
    scene->slot = SAVE_SLOTS;
    scene->slide = -320;
    scene->name_x = -88;
    scene->timer = 0;
    scene->used_count = 0;
    scene->name_y = -224;
    scene->target = 0;
    scene->window_step = 0;
    scene->window_size = 0;
    scene->window = WINDOW_BEGIN;
    scene->choice = 0;
    scene->files[0] = LoadPacked(FILE_COURSE_MARKS);
    scene->files[3] = LettersLoad(1);
    scene->files[4] = LoadPacked(FILE_COIN_PICTURE);
    scene->files[1] = LoadPacked(FILE_WINDOW_MARKS);
    scene->files[2] = LoadPacked(FILE_DESIGN_PICTURES);
    MenuViewFullScreen(&scene->views[0], 8, 10, 1);
    for (i = 0; i < SAVE_SLOTS; i++) {
        ViewAdd(&scene->views[i + 1], NULL, i + 9, 5, 0);
        ViewSetGroup(&scene->views[i + 1], i + 10);
        ViewFade(&scene->views[i + 1], 0, 0);
        ViewFade(NULL, 0, 0);
        scene->used[i] = 0;
    }
    SlotPanelsPlace(scene);
    for (i = 0; i < 3; i++) {
        EepromLookAsk();
        answer = EepromLookAnswer();
        if (answer == 1) {
            scene->tries = 0;
            break;
        }
        if (answer == 0 || answer == 2) {
            scene->tries = SLOTS_READ_FAILED;
            break;
        }
        scene->tries++;
    }
    for (i = 0; i < SAVE_SLOTS; i++) {
        label = TaskStart(SlotLabelInit, TASKS_STAY, 0, 0x5A);
        label->slot = i;
        if (scene->tries != 0) {
            row = TaskStart(SlotEmptyInit, TASKS_STAY, 0, 0x5B);
            row->slot = i;
        }
    }
    if (scene->tries != 0) {
        scene->state = SLOTS_SLIDE_IN;
    } else {
        TaskStart(SlotPointerInit, TASKS_STAY, 0, 0x5B);
    }
    scene->saving = 0;
    for (i = 0; i < 8; i++) {
        if (saved_game->mark[i] != 0) {
            scene->saving = 1;
            break;
        }
    }
    TaskStart(SlotMoneyInit, TASKS_STAY, 0, 0x5B);
    TaskStart(SlotWaitPictureInit, TASKS_STAY, 0, 0x5B);
    TaskStart(SlotQuestionInit, TASKS_STAY, 0, 0x5B);
    if (scene->saving == 1) {
        label = TaskStart(SlotLabelInit, TASKS_STAY, 0, 0x5A);
        label->slot = NEW_GAME;
        scene->used[NEW_GAME] = 0;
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
 * HOW: Runs for one step before the screen itself does.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsMarkCurrent(void) {
    SaveSlots *scene;

    if (!TickWhole()) {
        return;
    }
    scene = SceneMemory();
    scene->slot = session->slot;
    SceneSetStep(SaveSlotsUpdate);
}

/*
 * @routine 8001CD90 SaveSlotsUpdate
 * WHAT IT DOES: Runs the screen of the saved games.
 * HOW: By state: the three slots are read one after the other, the panels slide in, a slot is chosen, and then it is loaded, or the game being played is written into it while its panel moves there. The windows are drawn by a task that reads window and choice; when one shuts, what was chosen in it decides where to go on. When there is no memory to save in, the window leads to SLOTS_NO_MEMORY, which nothing here handles, so the screen stays as it is.
 *      All of it runs on whole steps but what slides, which goes on in the step's other tick.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsUpdate(void) {
    SaveSlots *scene;
    SlotArrows *sparks;
    s32 i;
    s32 old;
    s32 last;
    s32 answer;

    scene = SceneMemory();
    if (!TickWhole()) {
        /* the step's other tick: only what moves goes on */
        switch (scene->acted) {
        case SLOTS_SLIDE_IN:
            SlotPanelsSlideIn(scene);
            break;
        case SLOTS_NAME_RISE:
            SlotNameRise(scene);
            break;
        case SLOTS_WRITE:
            SaveSlotsShutPanel();
            break;
        case SLOTS_WRITING:
            SaveSlotsShutPanel();
            SlotWriteEnd(scene);
            break;
        }
        return;
    }
    scene->acted = scene->state;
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
            SlotRowStart(scene->timer, scene->used[scene->timer], TASKS_ROWS, scene->timer, 0x5B);
        }
        scene->timer++;
        if (scene->timer == SAVE_SLOTS) {
            scene->timer = 0;
            scene->state = SLOTS_SLIDE_IN;
        } else {
            scene->state = SLOTS_READ;
        }
        break;
    case SLOTS_SLIDE_IN:
        SlotPanelsSlideIn(scene);
        break;
    case SLOTS_CHOOSE:
        old = scene->slot;
        if (pads_pressed[0] & PRESS_UP) {
            if (old != 0) {
                scene->slot = old - 1;
            }
        } else if (pads_pressed[0] & PRESS_DOWN) {
            if (old < SAVE_SLOTS - 1) {
                scene->slot = old + 1;
            }
        } else if (pads_pressed[0] & BUTTON_A) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            if (scene->saving == 0 && scene->used[scene->slot] != 1) {
                scene->choice = NO_CHOICE;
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
                scene->window = WINDOW_BEGIN;
                scene->choice = 1;
                scene->message = 0;
            } else {
                scene->message = 9;
                if (session->story_over == 0) {
                    scene->window = WINDOW_SAVE;
                } else {
                    scene->window = WINDOW_SAVE_ENDING;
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
            if (scene->slots[scene->slot].courses[11] == SAVED_WON && scene->saving == 0 && session->mode == PLAY_STORY) {
                scene->state = SLOTS_WINDOW_OPEN;
                scene->window = WINDOW_AGAIN;
                scene->message = 11;
                scene->choice = 0;
            } else {
                if (scene->saving == 0) {
                    scene->window = WINDOW_BEGIN;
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
                scene->used[NEW_GAME] = scene->used[scene->slot];
                scene->slots[NEW_GAME] = scene->slots[scene->slot];
                scene->slots[scene->slot] = *saved_game;
                scene->target = scene->slot + 1;
                if (scene->used[scene->slot] == 0) {
                    scene->used[scene->slot] = 1;
                    scene->used_count++;
                } else {
                    scene->used[NEW_GAME] = 1;
                }
                EepromSaveAsk(scene->slot);
                scene->tries = 0;
                scene->written = 0;
                SlotRowStart(NEW_GAME, scene->used[NEW_GAME], TASKS_NEW_GAME, 0, 0x5A);
                for (i = 0; i < 2; i++) {
                    TaskRoom(0);
                    sparks = TaskStart(SlotSparksInit, TASKS_NEW_GAME, 0, 0x59);
                    if (sparks != NULL) {
                        sparks->right = i;
                    }
                }
                scene->slide = 120;
                ViewSetPlace(&scene->views[4], 0, scene->slot * 56 - 48, -120, -24, scene->slide, 24);
                ViewKeepColour(&scene->views[4]);
            }
        } else if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            if (scene->window == WINDOW_AGAIN) {
                session->again = 0;
                scene->state = SLOTS_WINDOW_OPEN;
                scene->message = 11;
            } else {
                scene->state = SLOTS_CHOOSE;
            }
        }
        break;
    case SLOTS_NAME_START:
        TaskStart(SlotPakWindowInit, TASKS_STAY, 0, 0x5A);
        scene->state = SLOTS_NAME_RISE;
        break;
    case SLOTS_NAME_RISE:
        SlotNameRise(scene);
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
            scene->slot = SAVE_SLOTS + 1;
        } else if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            if (scene->choice != NO_CHOICE) {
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
            TaskEndKindId(TASKS_ROWS, scene->slot);
            SlotRowStart(scene->slot, TRUE, TASKS_ROWS, scene->slot, 0x5B);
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
        SlotWriteEnd(scene);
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
            if (session->story_over == 0) {
                scene->window = WINDOW_SAVE;
            } else {
                scene->window = WINDOW_SAVE_ENDING;
            }
            scene->slot = scene->kept_slot;
        }
        break;
    case SLOTS_WINDOW_OPEN:
        if (scene->window == WINDOW_AGAIN) {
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
            } else if (scene->tries == SLOTS_READ_FAILED) {
                scene->state = SLOTS_NO_MEMORY;
            } else {
                scene->state = SLOTS_WINDOW_NOTE;
            }
        }
        break;
    case SLOTS_WINDOW:
        old = scene->choice;
        last = 2;
        if (scene->window == WINDOW_AGAIN || scene->window == WINDOW_SAVE_ENDING) {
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
            if (scene->window == WINDOW_AGAIN) {
                scene->state = SLOTS_CHOOSE;
                scene->message = 10;
                scene->window_step = 0;
                scene->window_size = 0;
            } else if (session->story_over != 0) {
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
        if (scene->window == WINDOW_AGAIN) {
            scene->window_size -= 3;
        } else {
            scene->window_size -= 2;
        }
        scene->window_step--;
        if (scene->window_step == 0) {
            if (scene->tries == SLOTS_SAVE_FAILED) {
                scene->state = SLOTS_NAME_START;
                scene->message = 2;
                scene->slot = SAVE_SLOTS + 1;
            } else {
                scene->state = SLOTS_WINDOW_DONE;
            }
        }
        break;
    case SLOTS_WINDOW_DONE:
        if (scene->saving == 0) {
            if (scene->window == WINDOW_AGAIN) {
                scene->state = SLOTS_ASK;
                if (scene->choice == 0) {
                    session->again = 1;
                    scene->message = 12;
                } else {
                    session->again = 0;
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
        } else if (scene->window == WINDOW_SAVE_ENDING) {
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
                scene->window = WINDOW_NOT_WRITTEN;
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
            for (i = 0; i < SAVE_SLOTS; i++) {
                ViewRemove(&scene->views[i + 1]);
            }
            for (i = 0; i < 8; i++) {
                saved_game->mark[i] = save_mark[i];
            }
        } else {
            for (i = 0; i < SAVE_SLOTS + 1; i++) {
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
 * HOW: Up and down by two dots for 15 of every 25 steps.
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
                    if (scene->slot >= SAVE_SLOTS) {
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
        data->courses[0] = SAVED_OPEN;
        mended = 1;
    }
    for (i = 0; i < 3; i++) {
        if (data->battle_courses[i] == 0) {
            data->battle_courses[i] = SAVED_OPEN;
            mended = 1;
        }
        if (data->battle_courses[i + 4] == 0) {
            data->battle_courses[i + 4] = SAVED_OPEN;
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
    if (data->specials[0] >= 2) {
        data->specials[0] = 0;
        mended = 1;
    }
    if (data->specials[1] >= 2) {
        data->specials[1] = 0;
        mended = 1;
    }
    if (data->specials[2] >= 2) {
        data->specials[2] = 0;
        mended = 1;
    }
    if (data->scene_due >= 2) {
        data->scene_due = 0;
        mended = 1;
    }
    return mended;
}

/*
 * @routine 8001E320 SaveSlotsVerifyWrite
 * WHAT IT DOES: Reads the slot just written back and checks it.
 * HOW: Up to three times until the reading succeeds, then by the sum of the bytes.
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
        answer = EepromReadAnswer();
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
 * HOW: Takes three dots a step off each side of its view until nothing is left. It is called in every tick.
 * Entry: nothing. Exit: nothing.
 */
void SaveSlotsShutPanel(void) {
    SaveSlots *scene;

    scene = SceneMemory();
    if (scene->slide != 0) {
        scene->slide += TickPart(-SHUT_STEP);
        ViewSetPlace(&scene->views[4], 0, scene->slot * 56 - 48, -scene->slide, -24, scene->slide, 24);
    }
}
