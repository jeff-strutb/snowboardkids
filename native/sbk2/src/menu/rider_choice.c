/* The choice of the riders: nine of them in two rows, for up to four players
 * at once. */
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
enum { SOUND_MOVE = 0x2B, SOUND_CHOOSE = 0x2C, SOUND_GO = 0x2D, SOUND_BACK = 0x2E };

#define RIDERS CHOICE_RIDERS
#define WAYS_IN_ROW 5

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
extern u16 choice_faces[]; /* the order the riders are made in */

/*
 * @routine 8001AFA0 RiderChoiceLoad
 * WHAT IT DOES: Gets the part that draws the choice of the riders ready.
 * HOW: Sets its variables back to what they were at first.
 * Entry: nothing. Exit: nothing.
 */
void RiderChoiceLoad(void) {
    OverlayEnter(OVERLAY_RIDER_CHOICE);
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
    CharacterModel *model;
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
    ViewFade(NULL, 0xFF, 0);
    XformOrbit(&view, 0, 0x80000, 0x60000, 0, 0, 0);
    ViewGroupSetCamera(choice->camera[0].group, &view);
    for (i = 0; i < session->players; i++) {
        choice->state[i] = CHOICE_OPEN;
        choice->blink[i] = 0;
        choice->at[i] = place_of_rider[session->riders[i]];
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
        if (saved_game->specials[0] == 0) {
            choice->open[8] = -1;
        }
        if (saved_game->specials[1] == 0) {
            choice->open[4] = -1;
        }
        if (saved_game->specials[2] == 0) {
            choice->open[3] = -1;
        }
    }
    for (i = 0; i < RIDERS; i++) {
        model = TaskStart(CharacterModelStart, 1, 0, 0x5A);
        model->character = choice_faces[i];
        choice->said[i] = 0;
    }
    TaskStart(CharacterSceneryStart, 1, 0, 0x5A);
    choice->files[0] = LoadPacked(FILE_WINDOW_MARKS);
    choice->files[1] = LoadPacked(FILE_CHARACTER_CHOICE_BACKDROP);
    TaskStart(CharacterMarksStart, 1, 0, 0x5A);
    TaskStart(CharacterBackgroundLoad, 1, 0, 0x5A);
    for (i = 0; i < session->players; i++) {
        choice->was[i] = session->riders[i];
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

    if (TickWhole() && choice->loading == 0 && RomLoadsLeft() == 0) {
        ViewFade(NULL, 0, 0x10);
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
    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
        SceneSetStep(RiderChoiceUpdate);
    }
}

/*
 * @routine 8001B3E8 RiderChoiceUpdate
 * WHAT IT DOES: Lets the players choose their riders.
 * HOW: All of it goes by whole steps. Each player's pad moves his cursor over the two rows, past the closed riders; A takes the rider under it, who calls out a little later, and B lets go.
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

    if (!TickWhole()) {
        return;
    }
    for (i = 0; i < session->players; i++) {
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
                for (j = 0; j < session->players; j++) {
                    if (at == choice->at[j]) {
                        choice->same[i]++;
                    }
                }
            }
            if (pads_pressed[i] & PRESSED_A) {
                session->riders[i] = rider_at_place[choice->at[i]];
                choice->state[i] = CHOICE_BLINK;
                choice->blink[i] = 0;
                choice->wait[i] = 0;
                ChannelPlayFullLowEcho(rider_taken_sounds[at], i + 8);
            } else if (pads_pressed[i] & PRESSED_B) {
                SoundOnceFullLowEcho(SOUND_BACK);
                for (k = 0; k < session->players; k++) {
                    session->riders[k] = choice->was[k];
                    if (town_visited != 0) {
                        choice->state[i] = CHOICE_QUIT;
                    } else {
                        choice->state[k] = CHOICE_ASK_QUIT;
                    }
                }
                TaskStart(CharacterAskedSignStart, 0, 0, 0x5B);
                i = session->players;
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
            if (i == session->players - 1) {
                k = 0;
                for (j = 0; j < session->players; j++) {
                    k += choice->state[j] == CHOICE_TAKEN;
                }
                if (k == session->players) {
                    for (j = 0; j < session->players; j++) {
                        choice->state[j] = CHOICE_ASK_GO;
                        TaskStart(CharacterReadySignStart, 0, 0, 0x5B);
                    }
                }
            }
            break;
        case CHOICE_ASK_QUIT:
            if (pads_pressed[i] & PRESSED_A) {
                quit = 1;
                i = session->players;
            } else if (pads_pressed[i] & PRESSED_B) {
                SoundOnceFullLowEcho(SOUND_BACK);
                for (k = 0; k < session->players; k++) {
                    choice->state[k] = CHOICE_OPEN;
                }
                i = session->players;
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
                for (k = 0; k < session->players; k++) {
                    if (i == k) {
                        choice->state[i] = CHOICE_OPEN;
                    } else {
                        choice->state[k] = CHOICE_TAKEN;
                    }
                }
                i = session->players;
            } else if (pads_pressed[i] & PRESSED_A) {
                go = 1;
                i = session->players;
                SoundOnceFullLowEcho(SOUND_GO);
            }
            break;
        case CHOICE_QUIT:
            quit = 1;
            i = session->players;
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
            for (i = 0; i < session->players; i++) {
                if (choice->was[i] != session->riders[i]) {
                    session->colors[i] = 0;
                }
            }
        }
        ViewFade(NULL, 0xFF, speed);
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

    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
        ViewRemove(&choice->camera[0]);
        ViewRemove(&choice->camera[1]);
        ViewRemove(&choice->camera[2]);
        choice->files[0] = BlockFree(choice->files[0]);
        choice->files[1] = BlockFree(choice->files[1]);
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

    if (session->mode == 0 && saved_game->courses[0] == 5) {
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
        for (i = 0; i < session->players; i++) {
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
