/* The choice of the riders: nine of them in two rows, for up to four players
 * at once. */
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
    /* 0x15 */ u8 colors[4];   /* one for each player, 0 when the rider changes */
    /* 0x19 */ u8 pad19;
    /* 0x1A */ u8 pad1A[4];
    /* 0x1E */ u8 pad1E[5];
    /* 0x23 */ u8 scene;      /* a scene to be shown, 0 for none */
    /* 0x24 */ u8 pad24;
    /* 0x25 */ u8 pad25;
} GameInfo;
extern GameInfo *session;
/* what is saved */
typedef struct Progress {
    /* 0x00 */ u8 pad00[8];
    /* 0x08 */ s32 pad08;
    /* 0x0C */ s32 pad0C;
    /* 0x10 */ u8 course[16];      /* 0 closed, 1 won, 4 lost, 5 newly open */
    /* 0x20 */ u8 course_seen[16]; /* not 0: it may be chosen outside the story */
    /* 0x30 */ u8 board[18];       /* the boards owned, from 1 on, 0 for none */
    /* 0x42 */ u8 more_board[9];
    /* 0x4B */ u8 special_board[3];
    /* 0x4E */ u8 rider_open[3];
    /* 0x51 */ u8 pad51;
    /* 0x52 */ u8 pad52[8];
} Progress;
extern Progress *saved_game;
typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the buttons newly pressed, for each player; the stick counts as the cross */
extern s32 pads_pressed[];
#define PRESSED_A 0x8000
#define PRESSED_B 0x4000
#define PRESSED_START 0x1000
#define PRESSED_UP 0x10800
#define PRESSED_DOWN 0x20400
#define PRESSED_RIGHT 0x40100
#define PRESSED_LEFT 0x80200
enum { SOUND_MOVE = 0x2B, SOUND_CHOOSE = 0x2C, SOUND_GO = 0x2D, SOUND_BACK = 0x2E };

#define RIDERS 9
#define WAYS_IN_ROW 5

/* 0x5C8 */
typedef struct RiderChoice {
    /* 0x000 */ Camera camera[3];
    /* 0x588 */ void *window_marks;
    /* 0x58C */ void *mark_pictures;
    /* 0x590 */ u16 quit;
    /* 0x592 */ u16 at[4];         /* where each player's cursor is */
    /* 0x59A */ u8 state[4];
    /* 0x59E */ u8 cleared_at_start[4];
    /* 0x5A2 */ u8 same[4];        /* how many cursors stand there with it */
    /* 0x5A6 */ u8 was[4];         /* the riders before the choice */
    /* 0x5AA */ s8 open[RIDERS];   /* -1 for those not yet earned */
    /* 0x5B3 */ u8 loading;
    /* 0x5B4 */ u8 wait[4];
    /* 0x5B8 */ u8 said[RIDERS];   /* the rider has called out */
    /* 0x5C1 */ u8 blink[4];
    /* 0x5C5 */ u8 pad5C5[3];
} RiderChoice;

/* a rider's picture; made by the choice's own program */
typedef struct RiderFace {
    /* 0x00 */ u8 pad00[0x24];
    /* 0x24 */ u16 rider;
} RiderFace;

/* what RiderChoice.state holds */
enum {
    CHOICE_OPEN = 0, CHOICE_TAKEN = 1, CHOICE_ASK_QUIT = 2, CHOICE_ASK_GO = 3, CHOICE_QUIT = 4, CHOICE_BLINK = 10
};

extern u8 town_visited;   /* the walker has been in the town */
extern u8 rider_at_place[]; /* who stands at each place */
extern u8 place_of_rider[]; /* and where each one stands */
extern u16 rider_call_sounds[]; /* what each one calls out */
extern u16 rider_taken_sounds[]; /* the sound of taking each one */
extern u8 rider_call_delays[]; /* how long after it he calls out */
extern u16 choice_faces[];

/* the bounds of the choice's program in memory */
extern u8 rider_choice_code[];
extern u8 character_mark_lists[], rider_choice_code_end[];
extern u8 rider_choice_data_end[], rider_choice_bss[], rider_choice_bss_end[];
extern u8 rider_choice_overlay_rom[], rider_choice_overlay_rom_end[]; /* and in the cartridge */

/* files in the cartridge */
extern u8 window_marks_sheet[];
extern u8 character_marks_file[];
extern u8 window_marks_sheet_end[];
extern u8 character_marks_file_end[];

void RiderChoiceStart(void);
void RiderChoiceWaitLoad(void);
void RiderChoiceBegin(void);
void RiderChoiceUpdate(void);
void RiderChoiceClose(void);
void RiderChoiceTellDone(void);
void RiderChoiceTellBack(void);
void RiderChoiceVoicesFree(void);
void RiderChoiceSkipClosed(s8 *at);

void MenuViewFullScreen();
s32 RomLoadsLeft(void);
void RomLoadOverlay();
void SongPlay();
void SongFadeOut();
void ChannelPlayFullLowEcho();
void SoundOnceFullLowEcho();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart();
void XformOrbit();
void PictureRateSet();
void ViewGroupSetCamera(u16 camera, void *view);
void ViewFade();
s32 ViewFadeLeft();
void ViewRemove();
void CharacterMarksRank(void *);
void CharacterModelStart(void *);
void CharacterMarksStart(void *);
void CharacterBackgroundLoad(void *);
void CharacterReadySignStart(void *);
void CharacterAskedSignStart(void *);
void CharacterSceneryStart(void *);

/*
 * @routine 8001AFA0 RiderChoiceLoad
 * WHAT IT DOES: Loads the program that draws the choice of the riders.
 * HOW: Its place in the cartridge and its bounds in memory.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceLoad(void) {
    RomLoadOverlay(rider_choice_overlay_rom, rider_choice_overlay_rom_end, CharacterMarksRank, rider_choice_code, rider_choice_code_end, character_mark_lists, rider_choice_data_end, rider_choice_bss, rider_choice_bss_end);
    SceneSetStep(RiderChoiceStart);
}

/*
 * @routine 8001B020 RiderChoiceStart
 * WHAT IT DOES: Makes the choice of the riders.
 * HOW: Puts each player's cursor on the rider he has, closes the riders not yet earned, and makes the pictures and the first tasks. In the story the three hidden ones are always closed.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceStart(void) {
    Xform view;
    RiderChoice *choice;
    RiderFace *face;
    s32 i;
    s32 j;

    choice = SceneGetMemory(sizeof(RiderChoice));
    SongPlay(0x19);
    SceneMakeTasks(20, 20, 0, 0, 0, 0, 0, 0);
    choice->quit = 0;
    choice->loading = 1;
    MenuViewFullScreen(&choice->camera[0], 0, 10, 0);
    MenuViewFullScreen(&choice->camera[1], 8, 20, 1);
    MenuViewFullScreen(&choice->camera[2], 9, 5, 1);
    ViewFade(0, 0xFF, 0);
    XformOrbit(&view, 0, 0x80000, 0x60000, 0, 0, 0);
    ViewGroupSetCamera(choice->camera[0].id, &view);
    PictureRateSet(0);
    for (i = 0; i < session->player_count; i++) {
        choice->cleared_at_start[i] = 0;
        choice->state[i] = CHOICE_OPEN;
        choice->blink[i] = 0;
        choice->at[i] = place_of_rider[session->rider[i]];
        choice->same[i] = 0;
        for (j = 0; j < i + 1; j++) {
            if (choice->at[i] == choice->at[j]) {
                choice->same[i]++;
            }
        }
    }
    choice->open[0] = 0;
    choice->open[1] = 0;
    choice->open[2] = 0;
    choice->open[3] = 0;
    choice->open[4] = 0;
    choice->open[5] = 0;
    choice->open[6] = 0;
    choice->open[7] = 0;
    choice->open[8] = 0;
    if (session->mode == 0) {
        choice->open[8] = -1;
        choice->open[4] = -1;
        choice->open[3] = -1;
    } else {
        if (saved_game->rider_open[0] == 0) {
            choice->open[8] = -1;
        }
        if (saved_game->rider_open[1] == 0) {
            choice->open[4] = -1;
        }
        if (saved_game->rider_open[2] == 0) {
            choice->open[3] = -1;
        }
    }
    for (i = 0; i < RIDERS; i++) {
        face = TaskStart(CharacterModelStart, 1, 0, 0x5A);
        face->rider = choice_faces[i];
        choice->said[i] = 0;
    }
    TaskStart(CharacterSceneryStart, 1, 0, 0x5A);
    choice->window_marks = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    choice->mark_pictures = LoadPacked(character_marks_file, character_marks_file_end, 0x13FF0);
    TaskStart(CharacterMarksStart, 1, 0, 0x5A);
    TaskStart(CharacterBackgroundLoad, 1, 0, 0x5A);
    for (i = 0; i < session->player_count; i++) {
        choice->was[i] = session->rider[i];
    }
    SceneSetStep(RiderChoiceWaitLoad);
}

/*
 * @routine 8001B368 RiderChoiceWaitLoad
 * WHAT IT DOES: Lets the choice come up when all of it is loaded.
 * HOW: Waits for the pictures and the loads and starts the fade.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceWaitLoad(void) {
    RiderChoice *choice = SceneMemory();

    if (choice->loading == 0 && RomLoadsLeft() == 0) {
        ViewFade(0, 0, 0x10);
        SceneSetStep(RiderChoiceBegin);
    }
}

/*
 * @routine 8001B3B8 RiderChoiceBegin
 * WHAT IT DOES: Gives the cursors to the players when the fade is over.
 * HOW: Waits for it.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceBegin(void) {
    if (ViewFadeLeft(0) == 0) {
        SceneSetStep(RiderChoiceUpdate);
    }
}

/*
 * @routine 8001B3E8 RiderChoiceUpdate
 * WHAT IT DOES: Lets the players choose their riders.
 * HOW: Each player's pad moves his cursor over the two rows, past the closed riders; A takes the rider under it, who calls out a little later, and B lets go.
 *      When all have taken one they are asked whether to go, by one task for each player; B with an open cursor asks whether to leave.
 *      While the question of leaving is made with the walker already in the town, the state is set for the one who pressed B, over and over, and not for all.
 * Entry: nothing. Exit: the riders in the game's memory.
 */
void RiderChoiceUpdate(void) {
    s8 at;
    RiderChoice *choice = SceneMemory();
    s8 quit = 0;
    u8 diagonal = 0;
    u8 go = 0;
    s8 across;
    s8 down;
    s32 i;
    s32 j;
    s32 k;
    s32 speed;

    for (i = 0; i < session->player_count; i++) {
        switch (choice->state[i]) {
        case CHOICE_OPEN:
            down = 0;
            across = 0;
            at = choice->at[i];
            if (pads_pressed[i] & PRESSED_RIGHT) {
                across = 1;
            } else if (pads_pressed[i] & PRESSED_LEFT) {
                across = -1;
            }
            if (pads_pressed[i] & PRESSED_UP) {
                if (at != 8) {
                    down = -(WAYS_IN_ROW - 1);
                } else {
                    down = -WAYS_IN_ROW;
                }
            } else if (pads_pressed[i] & PRESSED_DOWN) {
                down = WAYS_IN_ROW;
            }
            if (across != 0 && down != 0) {
                if (across < 0 && down < 0) {
                    down = -WAYS_IN_ROW;
                } else if (across < 0 && down > 0) {
                    down = WAYS_IN_ROW - 1;
                } else if (across > 0 && down < 0) {
                    down = -(WAYS_IN_ROW - 1);
                } else {
                    down = WAYS_IN_ROW;
                }
                across = 0;
                diagonal = 1;
            }
            at += across + down;
            if (at < 0 || at >= RIDERS || (at == 4 && choice->at[i] == 3) || (at == 3 && choice->at[i] == 4)
                || (at == 4 && choice->at[i] == 8) || (at == 8 && choice->at[i] == 4)) {
                at = choice->at[i];
            }
            if (choice->open[at] == -1) {
                if (across == 0 && diagonal == 0) {
                    RiderChoiceSkipClosed(&at);
                } else {
                    at = choice->at[i];
                }
            }
            if (choice->at[i] != at) {
                choice->same[i] = 0;
                ChannelPlayFullLowEcho(SOUND_MOVE, i);
            }
            choice->at[i] = at;
            if (choice->same[i] == 0) {
                for (j = 0; j < session->player_count; j++) {
                    if (at == choice->at[j]) {
                        choice->same[i]++;
                    }
                }
            }
            if (pads_pressed[i] & PRESSED_A) {
                session->rider[i] = rider_at_place[choice->at[i]];
                choice->state[i] = CHOICE_BLINK;
                choice->blink[i] = 0;
                choice->wait[i] = 0;
                ChannelPlayFullLowEcho(rider_taken_sounds[at], i + 8);
            } else if (pads_pressed[i] & PRESSED_B) {
                SoundOnceFullLowEcho(SOUND_BACK);
                for (k = 0; k < session->player_count; k++) {
                    session->rider[k] = choice->was[k];
                    if (town_visited != 0) {
                        choice->state[i] = CHOICE_QUIT;
                    } else {
                        choice->state[k] = CHOICE_ASK_QUIT;
                    }
                }
                TaskStart(CharacterAskedSignStart, 0, 0, 0x5B);
                i = session->player_count;
            }
            break;
        case CHOICE_TAKEN:
            if (pads_pressed[i] & PRESSED_B) {
                ChannelPlayFullLowEcho(SOUND_BACK, i);
                choice->state[i] = CHOICE_OPEN;
            }
            if (choice->wait[i] < rider_call_delays[choice->at[i]]) {
                choice->wait[i]++;
                if (choice->wait[i] == rider_call_delays[choice->at[i]] && choice->said[choice->at[i]] == 0) {
                    choice->said[choice->at[i]] = 1;
                    ChannelPlayFullLowEcho(rider_call_sounds[choice->at[i]], i + 4);
                }
            }
            if (i == session->player_count - 1) {
                k = 0;
                for (j = 0; j < session->player_count; j++) {
                    k += choice->state[j] == CHOICE_TAKEN;
                }
                if (k == session->player_count) {
                    for (j = 0; j < session->player_count; j++) {
                        choice->state[j] = CHOICE_ASK_GO;
                        TaskStart(CharacterReadySignStart, 0, 0, 0x5B);
                    }
                }
            }
            break;
        case CHOICE_ASK_QUIT:
            if (pads_pressed[i] & PRESSED_A) {
                quit = 1;
                i = session->player_count;
            } else if (pads_pressed[i] & PRESSED_B) {
                SoundOnceFullLowEcho(SOUND_BACK);
                for (k = 0; k < session->player_count; k++) {
                    choice->state[k] = CHOICE_OPEN;
                }
                i = session->player_count;
            }
            break;
        case CHOICE_ASK_GO:
            if (choice->wait[i] < rider_call_delays[choice->at[i]]) {
                choice->wait[i]++;
                if (choice->wait[i] == rider_call_delays[choice->at[i]] && choice->said[choice->at[i]] == 0) {
                    choice->said[choice->at[i]] = 1;
                    ChannelPlayFullLowEcho(rider_call_sounds[choice->at[i]], i + 4);
                }
            }
            if (pads_pressed[i] & PRESSED_B) {
                ChannelPlayFullLowEcho(SOUND_BACK, i);
                for (k = 0; k < session->player_count; k++) {
                    if (i == k) {
                        choice->state[i] = CHOICE_OPEN;
                    } else {
                        choice->state[k] = CHOICE_TAKEN;
                    }
                }
                i = session->player_count;
            } else if (pads_pressed[i] & PRESSED_A) {
                go = 1;
                i = session->player_count;
                SoundOnceFullLowEcho(SOUND_GO);
            }
            break;
        case CHOICE_QUIT:
            quit = 1;
            i = session->player_count;
            break;
        case CHOICE_BLINK:
            choice->blink[i]++;
            if (choice->blink[i] == 17) {
                choice->blink[i] = 0;
                choice->state[i] = CHOICE_TAKEN;
            }
            break;
        }
    }
    if (go || quit) {
        choice->quit = quit;
        if (quit) {
            speed = 8;
        } else {
            speed = 14;
            for (i = 0; i < session->player_count; i++) {
                if (choice->was[i] != session->rider[i]) {
                    session->colors[i] = 0;
                }
            }
        }
        ViewFade(0, 0xFF, speed);
        SongFadeOut(10);
        SceneSetStep(RiderChoiceClose);
    }
    RiderChoiceVoicesFree();
}

/*
 * @routine 8001BBE8 RiderChoiceClose
 * WHAT IT DOES: Takes the choice down when the fade is over.
 * HOW: Ends the three cameras and gives the two files back.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceClose(void) {
    RiderChoice *choice = SceneMemory();

    if (ViewFadeLeft(0) == 0) {
        ViewRemove(&choice->camera[0]);
        ViewRemove(&choice->camera[1]);
        ViewRemove(&choice->camera[2]);
        PictureRateSet(0);
        choice->window_marks = BlockFree(choice->window_marks);
        choice->mark_pictures = BlockFree(choice->mark_pictures);
        if (choice->quit != 0) {
            SceneEnd(RiderChoiceTellBack);
        } else {
            SceneEnd(RiderChoiceTellDone);
        }
    }
}

/*
 * @routine 8001BC78 RiderChoiceTellDone
 * WHAT IT DOES: Tells the parent scene that the riders were chosen.
 * HOW: Result 1, or 0x44 in a new story, which has not been to its first course.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceTellDone(void) {
    s32 told = 1;

    if (session->mode == 0 && saved_game->course[0] == 5) {
        told = 0x44;
    }
    SceneSetResult(told);
}

/*
 * @routine 8001BCC0 RiderChoiceTellBack
 * WHAT IT DOES: Tells the parent scene that the choice was left.
 * HOW: Result 0xFF.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceTellBack(void) {
    SceneSetResult(0xFF);
}

/*
 * @routine 8001BCDC RiderChoiceVoicesFree
 * WHAT IT DOES: Lets the riders call out again.
 * HOW: Meant for each rider nobody holds, but it never looks which rider a player has: all nine are freed only when no player holds any.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceVoicesFree(void) {
    RiderChoice *choice = SceneMemory();
    s32 rider;
    s32 i;
    u8 count;

    for (rider = 0; rider < RIDERS; rider++) {
        count = 0;
        for (i = 0; i < session->player_count; i++) {
            if (choice->state[i] == CHOICE_TAKEN || choice->state[i] == CHOICE_ASK_GO) {
                count++;
            }
        }
        if (count == 0) {
            choice->said[rider] = 0;
        }
    }
}

/*
 * @routine 8001BD74 RiderChoiceSkipClosed
 * WHAT IT DOES: Finds the neighbor of a closed place.
 * HOW: 3 to 2, 8 to 7, 4 to 0.
 * Entry: the place. Exit: the place, moved.
 */
void RiderChoiceSkipClosed(s8 *at) {
    if (*at == 3) {
        *at = 2;
    } else if (*at == 8) {
        *at = 7;
    } else if (*at == 4) {
        *at = 0;
    }
}
