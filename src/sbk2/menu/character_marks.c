/* The screen where the players choose who they ride as: what it shows beside the
 * scene itself. Each player's mark on the rider he points at, the riders, the
 * background and the small signs. */
#include "sbk2.h"

#define PLAYERS_MOST 4
#define FAR_BACK 0xFF900000   /* the places of the back row have this z */
#define FAR_BACK_HEIGHT 0xFFE80000
#define ALPHA_FULL 0xFF
#define LOCKED -1             /* a hidden rider not found yet */
#define NOBODY 99
#define BLINK_FRAMES 30

enum { CHARACTERS_OPEN = 7, CHARACTER_4 = 4, CHARACTER_6 = 6, CHARACTER_7 = 7, CHARACTER_8 = 8, MODEL_LOCKED = 0xF, MODEL_FIRST = 0x32 };
/* ChoiceScene.state, for each player */
enum { PLAYER_CHOOSING = 0, PLAYER_CHOSEN = 1, PLAYER_ASKED = 2, PLAYER_READY = 3, PLAYER_MARKED = 10 };
/* CharacterModel.kind */
enum { MODEL_RIDER = 0, MODEL_SHAPE = 1, MODEL_ABSENT = 2 };
/* CharacterModel.motion */
enum { MOTION_STAND = 0, MOTION_CHOSEN = 1, MOTION_STAYS = 2, MOTION_BACK = 3, MOTION_SHAPE = 0x90 };
enum { VIEW_BACK = 9, VIEW_SPRITES = 8 };
enum { BUTTON_UP = 0x800, BUTTON_DOWN = 0x400, BUTTON_LEFT = 0x200, BUTTON_RIGHT = 0x100 };

/* the memory of the scene, as far as it is used here */
typedef struct ChoiceScene {
    /* 0x000 */ u8 pad000[0x592];
    /* 0x592 */ u16 pointed[PLAYERS_MOST]; /* who each player points at */
    /* 0x59A */ u8 state[PLAYERS_MOST];
    /* 0x59E */ u8 pad59E[4];
    /* 0x5A2 */ u8 rank[PLAYERS_MOST];     /* a player's turn among those at the same rider, from 1 */
    /* 0x5A6 */ u8 pad5A6[7];
    /* 0x5AD */ s8 character_8_lock;                 /* LOCKED while the last three riders are hidden */
    /* 0x5AE */ s8 character_7_lock;
    /* 0x5AF */ u8 pad5AF[3];
    /* 0x5B2 */ s8 character_6_lock;
    /* 0x5B3 */ u8 loading;
    /* 0x5B4 */ u8 pad5B4[0xD];
    /* 0x5C1 */ u8 blink[PLAYERS_MOST];
} ChoiceScene;

/* what the menus chose */
typedef struct Settings {
    /* 0x00 */ u8 pad00[8];
    /* 0x08 */ u8 players;
    /* 0x09 */ u8 characters[PLAYERS_MOST];
} Settings;

/* a picture on the screen */
typedef struct Sprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 picture;
    /* 0x0A */ s16 alpha;
    /* 0x0C */ u8 flip;
    /* 0x0D */ u8 palette;
} Sprite; /* 0x10 */

/* a line of text on the screen */
typedef struct Line {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ u16 palette;
    /* 0x08 */ char *text;
} Line; /* 0x0C */

typedef struct Spot {
    s16 x;
    s16 y;
} Spot;

/* the task of the players' marks */
typedef struct PlayerMarks {
    /* 0x00 */ Sprite sprites[PLAYERS_MOST];
    /* 0x40 */ u8 frames[PLAYERS_MOST];
} PlayerMarks;

/* the task of a rider standing there to be chosen */
typedef struct CharacterModel {
    /* 0x00 */ void *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ u16 character;
    /* 0x26 */ s16 motion;
    /* 0x28 */ u8 kind;
    /* 0x29 */ u8 repeats;
} CharacterModel;

/* the task of a mark to try places with */
typedef struct PlaceFinder {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ Line numbers;
    /* 0x10 */ Line cross;
    /* 0x1C */ char text[0x14];
} PlaceFinder;

/* the task of the background */
typedef struct Background {
    /* 0x00 */ u8 map[0x2C];
    /* 0x2C */ void *file;
} Background;

/* the task of the piece of scenery */
typedef struct Scenery {
    /* 0x00 */ Xform place;
    /* 0x20 */ void *lists;
    /* 0x24 */ void *points;
    /* 0x28 */ void *pictures;
    /* 0x2C */ void *colors;
} Scenery;

extern Settings *session;
extern s32 pads_held[]; /* the buttons held, for each controller */
extern Xform identity_matrix;
extern u8 character_mark_lists[];
extern u8 character_mark_repeats[];   /* how often a rider goes through his motion before the next */
extern Spot character_places[]; /* where the riders stand */
extern Spot character_mark_places[]; /* where their marks are on the screen */
extern u16 character_mark_pictures[];  /* the picture of a mark: 4 for each number of players at one rider, by the turn among them */
extern u8 window_marks_sheet[], character_marks_file[], window_marks_sheet_end[], choice_arrows_file[], character_marks_file_end[], choice_arrows_file_end[]; /* files in the ROM */
extern u8 character_marks_places_file[], character_marks_places_file_end[];

int sprintf(char *to, const char *format, ...);
void DrawAdd(u16 view, s32 priority, void (*draw)(), void *of);
void *ActorMakePlain(u16 number);
void ActorSetShadowHeight();
void ActorUseFlatShadow();
void ActorSetPlace();
void ActorSetFace();
void ActorFree();
void ActorPlay();
s32 ActorStep();
void ActorDraw();
s16 DirectionOfLine();
void TurnY(Xform *turn, u16 angle);
void TurnZ();
void TurnX();
void TurnScale(Xform *turn, s16 x, s16 y, s16 z);
void SheetSpriteDraw();
void SheetSpriteDrawLit();
void SmallLettersDraw();
void TileMapDraw();
void TileMapInit();
void FullModelShow();
void CharacterModelFirstFrame();
void CharacterModelBegin();
void CharacterModelWait();
void CharacterModelChosen();
void CharacterModelGoBack();
void CharacterModelEnd();
void CharacterMarksUpdate();
void CharacterMarksEnd();
void PlaceFinderUpdate();
void CharacterBackgroundEnd();
void CharacterBackgroundSetUp();
void CharacterBackgroundDraw();
void CharacterReadySignDraw();
void CharacterReadySignEnd();
void CharacterAskedSignDraw();
void CharacterAskedSignEnd();
void CharacterSceneryDraw();
void CharacterSceneryEnd();

/*
 * @routine 830B00C0 CharacterMarksRank
 * WHAT IT DOES: Gives the players who point at the same rider their turns, so that their marks lie beside one another.
 * HOW: For each player the ones at his rider are gathered and put in the order of the turns they had; then they are counted anew from 1.
 * Entry: nothing. Exit: nothing; ChoiceScene.rank.
 */
void CharacterMarksRank(void) {
    u8 order[PLAYERS_MOST];
    ChoiceScene *scene;
    s32 i;
    s32 j;
    s32 k;
    s32 first;
    s32 second;
    u8 count;
    u8 players;

    scene = SceneMemory();
    players = session->players;
    for (i = 0; i < players; i++) {
        k = 0;
        for (j = 0; j < players; j++) {
            if (scene->pointed[i] == scene->pointed[j]) {
                order[k] = j;
                k++;
            } else {
                order[j] = NOBODY;
            }
            count = k;
        }
        for (j = 0; j < count - 1; j++) {
            for (k = j + 1; k < count; k++) {
                first = order[j];
                second = order[k];
                if (*(scene->rank + first) > *(scene->rank + second)) {
                    order[k] = first;
                    order[j] = second;
                }
            }
        }
        for (j = 0; j < count; j++) {
            scene->rank[order[j]] = j + 1;
        }
    }
}

/*
 * @routine 830B0218 CharacterMarkPlace
 * WHAT IT DOES: Puts a player's mark at the rider he points at.
 * HOW: The marks at one rider lie two by two; of three the last lies one lower. The picture shows whose mark it is.
 * Entry: the mark, the player. Exit: nothing; its place and picture.
 */
void CharacterMarkPlace(Sprite *mark, u8 player) {
    Spot unused;
    ChoiceScene *scene;
    s32 i;
    u8 same;

    scene = SceneMemory();
    mark->x = character_mark_places[scene->pointed[player]].x;
    mark->y = character_mark_places[scene->pointed[player]].y;
    if (scene->rank[player] >= 3) {
        mark->x += 0x10;
    }
    if (!(scene->rank[player] & 1)) {
        mark->y += 0x10;
    }
    same = 0;
    for (i = 0; i < session->players; i++) {
        if (scene->pointed[player] == scene->pointed[i]) {
            same++;
        }
    }
    if (scene->rank[player] == 3 && same == 3) {
        mark->y += 0x10;
    }
    same--;
    mark->picture = character_mark_pictures[same * 4 + scene->rank[player]] + player;
}

/*
 * @routine 830B0368 CharacterModelStart
 * WHAT IT DOES: Makes one of the riders to be chosen, at his place in the row.
 * HOW: Of the hidden riders one is not there at all until he is found, and two are a dark shape. Everybody looks to the middle of the screen;
 *   some places and sizes are set right by hand.
 * Entry: the task, with the rider's number. Exit: nothing.
 */
void CharacterModelStart(CharacterModel *work) {
    Spot unused;
    ChoiceScene *scene;
    u16 number;

    scene = SceneMemory();
    number = work->character + MODEL_FIRST;
    work->kind = MODEL_RIDER;
    if (work->character == CHARACTER_6 && scene->character_6_lock == LOCKED) {
        work->kind = MODEL_ABSENT;
    }
    if (work->character == CHARACTER_7 && scene->character_7_lock == LOCKED) {
        work->kind = MODEL_SHAPE;
        number = MODEL_LOCKED;
    }
    if (work->character == CHARACTER_8 && scene->character_8_lock == LOCKED) {
        work->kind = MODEL_SHAPE;
        number = MODEL_LOCKED;
    }
    work->model = ActorMakePlain(number);
    work->place = identity_matrix;
    work->place.t.x = character_places[work->character].x << 16;
    work->place.t.z = character_places[work->character].y << 16;
    if (work->place.t.z == FAR_BACK) {
        work->place.t.y = FAR_BACK_HEIGHT;
    }
    TurnY(&work->place, DirectionOfLine(work->place.t.x, work->place.t.z));
    if (work->kind != MODEL_ABSENT) {
        ActorSetShadowHeight(work->model, work->place.t.y);
        ActorUseFlatShadow(work->model);
    }
    if (work->character == 0) {
        TurnX(&work->place, 0x100);
    } else if (work->character == CHARACTER_4) {
        work->place.t.z -= 0x10;
    } else if (work->character == CHARACTER_7) {
        if (work->kind == MODEL_RIDER) {
            work->place.t.z += 0x40000;
        }
    }
    if (work->kind == MODEL_RIDER) {
        work->motion = MOTION_STAND;
    } else {
        work->motion = MOTION_SHAPE;
    }
    if (work->character >= CHARACTERS_OPEN && work->kind != MODEL_RIDER) {
        if (work->character == CHARACTER_8) {
            TurnScale(&work->place, 0x1000, 0x1000, 0x1000);
            work->place.t.x += 0x80000;
        } else {
            TurnScale(&work->place, 0x800, 0x800, 0x800);
        }
    }
    TaskSetEnd(CharacterModelEnd);
    TaskSetStep(CharacterModelFirstFrame);
}

/*
 * @routine 830B0598 CharacterModelFirstFrame
 * WHAT IT DOES: One frame between the making of a rider and his first motion.
 * HOW: Rider 6 clears a mark of the scene.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelFirstFrame(CharacterModel *work) {
    ChoiceScene *scene;

    scene = SceneMemory();
    if (work->character == CHARACTER_6) {
        scene->loading = 0;
    }
    TaskSetStep(CharacterModelBegin);
}

/*
 * @routine 830B05DC CharacterModelBegin
 * WHAT IT DOES: Places a rider and starts the motion he waits in.
 * HOW: One who is not there has a place but no motion.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelBegin(CharacterModel *work) {
    ActorSetPlace(work->model, &work->place);
    if (work->kind != MODEL_ABSENT) {
        ActorPlay(work->model, work->motion);
        ActorDraw(work->model);
    }
    TaskSetStep(CharacterModelWait);
}

/*
 * @routine 830B0638 CharacterModelWait
 * WHAT IT DOES: A rider waits to be chosen.
 * HOW: Runs his motion; when a player has chosen him, he goes on to CharacterModelChosen.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelWait(CharacterModel *work) {
    ChoiceScene *scene;
    s32 i;
    u8 state;

    scene = SceneMemory();
    if (work->kind != MODEL_ABSENT) {
        ActorSetPlace(work->model, &work->place);
        ActorStep(work->model);
        ActorDraw(work->model);
    }
    if (work->kind == MODEL_RIDER) {
        for (i = 0; i < session->players; i++) {
            if (session->characters[i] == work->character) {
                state = scene->state[i];
                if (state == PLAYER_CHOSEN || state == PLAYER_READY) {
                    work->repeats = 0;
                    TaskSetStep(CharacterModelChosen);
                    break;
                }
            }
        }
    }
}

/*
 * @routine 830B0720 CharacterModelChosen
 * WHAT IT DOES: A chosen rider shows it for as long as somebody has him.
 * HOW: The motion he stands in goes on for a number of frames that differs from rider to rider, then come the one for the chosen and the one he
 *   stays in. When no player has him any more he goes back.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelChosen(CharacterModel *work) {
    ChoiceScene *scene;
    s32 ended;
    s32 i;
    u16 character;
    u8 state;

    scene = SceneMemory();
    ended = ActorStep(work->model);
    if (work->repeats < character_mark_repeats[work->character]) {
        work->repeats++;
        if (work->repeats == character_mark_repeats[work->character]) {
            work->motion = MOTION_CHOSEN;
            ActorPlay(work->model, MOTION_CHOSEN);
            character = work->character;
            if (character < 4 || character == CHARACTER_6) {
                ActorSetFace(work->model, 0);
            } else if (character == CHARACTER_4) {
                ActorSetFace(work->model, 4);
            } else {
                ActorSetFace(work->model, -1);
            }
        }
    } else if (ended != 0) {
        work->motion = MOTION_STAYS;
        ActorPlay(work->model, MOTION_STAYS);
    }
    ActorDraw(work->model);
    for (i = 0; i < session->players; i++) {
        if (session->characters[i] == work->character) {
            state = scene->state[i];
            if (state == PLAYER_CHOSEN || state == PLAYER_READY) {
                break;
            }
        }
    }
    if (i == session->players) {
        work->motion = MOTION_BACK;
        ActorPlay(work->model, MOTION_BACK);
        if (work->character == CHARACTER_6) {
            ActorSetFace(work->model, 2);
        } else if (work->character == CHARACTER_7) {
            ActorSetFace(work->model, 0);
        } else {
            ActorSetFace(work->model, -1);
        }
        TaskSetStep(CharacterModelGoBack);
    }
}

/*
 * @routine 830B08FC CharacterModelGoBack
 * WHAT IT DOES: A rider given up by his player goes back to waiting.
 * HOW: When the motion has ended he stands again.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelGoBack(CharacterModel *work) {
    s32 ended;

    ended = ActorStep(work->model);
    ActorDraw(work->model);
    if (ended != 0) {
        work->motion = MOTION_STAND;
        ActorPlay(work->model, MOTION_STAND);
        ActorSetFace(work->model, -1);
        TaskSetStep(CharacterModelWait);
    }
}

/*
 * @routine 830B0964 CharacterModelEnd
 * WHAT IT DOES: Gives a rider's model back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelEnd(CharacterModel *work) {
    ActorFree(work->model);
}

/*
 * @routine 830B0980 CharacterMarksStart
 * WHAT IT DOES: Makes the players' marks.
 * HOW: Loads their pictures and puts each at the rider its player points at.
 * Entry: the task. Exit: nothing.
 */
void CharacterMarksStart(PlayerMarks *work) {
    void *sheet;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    for (i = 0; i < session->players; i++) {
        work->sprites[i].sheet = sheet;
        work->sprites[i].alpha = ALPHA_FULL;
        work->sprites[i].palette = 0;
        work->sprites[i].flip = 0;
        work->frames[i] = 0;
        CharacterMarkPlace(&work->sprites[i], i);
    }
    TaskSetEnd(CharacterMarksEnd);
    TaskSetStep(CharacterMarksUpdate);
}

/*
 * @routine 830B0A54 CharacterMarksUpdate
 * WHAT IT DOES: Moves and draws the players' marks.
 * HOW: The mark of one who still chooses fades out and in again in BLINK_FRAMES frames; that of one in PLAYER_MARKED changes its colours by the
 *   scene's counter; any other stays as it is.
 * Entry: the task. Exit: nothing.
 */
void CharacterMarksUpdate(PlayerMarks *work) {
    ChoiceScene *scene;
    s32 i;

    scene = SceneMemory();
    CharacterMarksRank();
    for (i = 0; i < session->players; i++) {
        CharacterMarkPlace(&work->sprites[i], i);
        if (scene->state[i] == PLAYER_MARKED) {
            work->sprites[i].alpha = ALPHA_FULL;
            work->frames[i] = 0;
            if (scene->blink[i] & 1) {
                work->sprites[i].palette = 0xFF;
            } else {
                work->sprites[i].palette = 0;
            }
        } else if (scene->state[i] == PLAYER_CHOOSING) {
            work->frames[i] %= BLINK_FRAMES;
            if (work->frames[i] < BLINK_FRAMES / 2) {
                work->sprites[i].alpha -= 8;
            } else {
                work->sprites[i].alpha += 8;
            }
            work->frames[i]++;
        } else {
            work->frames[i] = 0;
            work->sprites[i].alpha = ALPHA_FULL;
        }
        if (scene->state[i] == PLAYER_ASKED) {
            scene->blink[i] = 0;
            work->sprites[i].palette = 0;
            work->frames[i] = 0;
            work->sprites[i].alpha = ALPHA_FULL;
        }
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDrawLit, &work->sprites[i]);
    }
}

/*
 * @routine 830B0BC0 CharacterMarksEnd
 * WHAT IT DOES: Gives the pictures of the players' marks back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CharacterMarksEnd(PlayerMarks *work) {
    work->sprites[0].sheet = BlockFree(work->sprites[0].sheet);
}

/*
 * @routine 830B0BEC PlaceFinderStart
 * WHAT IT DOES: Makes a cross that can be moved over the screen and the numbers of its place. Nothing is known to reach it.
 * HOW: The numbers written are 7 more than the corner of the cross.
 * Entry: the task. Exit: nothing.
 */
void PlaceFinderStart(PlaceFinder *work) {
    work->x = -7;
    work->y = -7;
    work->numbers.x = -0x78;
    work->numbers.y = -0x68;
    work->numbers.palette = 0;
    work->numbers.text = work->text;
    work->cross.x = work->x;
    work->cross.y = work->y;
    work->cross.palette = 0;
    work->cross.text = "+";
    TaskSetStep(PlaceFinderUpdate);
}

/*
 * @routine 830B0C54 PlaceFinderUpdate
 * WHAT IT DOES: Moves the cross with the first controller's cross of buttons and writes where it is.
 * HOW: One dot in each frame a button is held.
 * Entry: the task. Exit: nothing.
 */
void PlaceFinderUpdate(PlaceFinder *work) {
    if (pads_held[0] & BUTTON_UP) {
        work->y--;
    }
    if (pads_held[0] & BUTTON_DOWN) {
        work->y++;
    }
    if (pads_held[0] & BUTTON_RIGHT) {
        work->x++;
    }
    if (pads_held[0] & BUTTON_LEFT) {
        work->x--;
    }
    sprintf(work->text, "X=%d Y=%d  ", work->x + 7, work->y + 7);
    DrawAdd(0, 7, SmallLettersDraw, &work->numbers);
    work->cross.x = work->x;
    work->cross.y = work->y;
    DrawAdd(0, 7, SmallLettersDraw, &work->cross);
}

/*
 * @routine 830B0D4C CharacterBackgroundEnd
 * WHAT IT DOES: Gives the background's file back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CharacterBackgroundEnd(Background *work) {
    work->file = BlockFree(work->file);
}

/*
 * @routine 830B0D78 CharacterBackgroundLoad
 * WHAT IT DOES: Loads the background.
 * HOW: The next frame sets it up.
 * Entry: the task. Exit: nothing.
 */
void CharacterBackgroundLoad(Background *work) {
    work->file = LoadPacked(character_marks_file, character_marks_file_end, 0x13FF0);
    TaskSetEnd(CharacterBackgroundEnd);
    TaskSetStep(CharacterBackgroundSetUp);
}

/*
 * @routine 830B0DD0 CharacterBackgroundSetUp
 * WHAT IT DOES: Sets the background up from its file.
 * HOW: The frames after draw it.
 * Entry: the task. Exit: nothing.
 */
void CharacterBackgroundSetUp(Background *work) {
    TileMapInit(work, work->file);
    TaskSetStep(CharacterBackgroundDraw);
}

/*
 * @routine 830B0DF8 CharacterBackgroundDraw
 * WHAT IT DOES: Draws the background.
 * HOW: Puts it on the list of its own view.
 * Entry: the task. Exit: nothing.
 */
void CharacterBackgroundDraw(Background *work) {
    DrawAdd(VIEW_BACK, 0, TileMapDraw, work);
}

/*
 * @routine 830B0E24 CharacterReadySignStart
 * WHAT IT DOES: Makes the sign shown while the first player is ready.
 * HOW: It is drawn in the same frame.
 * Entry: the task. Exit: nothing.
 */
void CharacterReadySignStart(Sprite *work) {
    void *sheet;

    SceneMemory();
    sheet = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    work->x = -0x2C;
    work->y = -0x14;
    work->picture = 0xD;
    work->sheet = sheet;
    TaskSetEnd(CharacterReadySignEnd);
    TaskRunStep(CharacterReadySignDraw);
}

/*
 * @routine 830B0E94 CharacterReadySignDraw
 * WHAT IT DOES: Draws the sign, and ends when the first player is no longer ready.
 * HOW: Looks at his state in each frame.
 * Entry: the task. Exit: nothing.
 */
void CharacterReadySignDraw(Sprite *work) {
    ChoiceScene *scene;

    scene = SceneMemory();
    if (scene->state[0] == PLAYER_READY) {
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDraw, work);
    } else {
        TaskEnd();
    }
}

/*
 * @routine 830B0EEC CharacterReadySignEnd
 * WHAT IT DOES: Gives the sign's picture back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CharacterReadySignEnd(Sprite *work) {
    work->sheet = BlockFree(work->sheet);
}

/*
 * @routine 830B0F18 CharacterAskedSignStart
 * WHAT IT DOES: Makes the sign shown while the first player is in PLAYER_ASKED.
 * HOW: It is drawn in the same frame.
 * Entry: the task. Exit: nothing.
 */
void CharacterAskedSignStart(Sprite *work) {
    void *sheet;

    SceneMemory();
    sheet = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    work->x = -0x4C;
    work->y = -8;
    work->picture = 0xC;
    work->sheet = sheet;
    TaskSetEnd(CharacterAskedSignEnd);
    TaskRunStep(CharacterAskedSignDraw);
}

/*
 * @routine 830B0F88 CharacterAskedSignDraw
 * WHAT IT DOES: Draws the sign, and ends when the first player has left that state.
 * HOW: Looks at his state in each frame.
 * Entry: the task. Exit: nothing.
 */
void CharacterAskedSignDraw(Sprite *work) {
    ChoiceScene *scene;

    scene = SceneMemory();
    if (scene->state[0] == PLAYER_ASKED) {
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDraw, work);
    } else {
        TaskEnd();
    }
}

/*
 * @routine 830B0FE0 CharacterAskedSignEnd
 * WHAT IT DOES: Gives that sign's picture back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CharacterAskedSignEnd(Sprite *work) {
    work->sheet = BlockFree(work->sheet);
}

/*
 * @routine 830B100C CharacterSceneryStart
 * WHAT IT DOES: Makes the piece of scenery that belongs to this screen.
 * HOW: Loads its two files and puts it at its place, turned a little.
 * Entry: the task. Exit: nothing.
 */
void CharacterSceneryStart(Scenery *work) {
    void *points;
    void *pictures;

    points = LoadPlain(character_marks_places_file, character_marks_places_file_end);
    pictures = LoadPlain(choice_arrows_file, choice_arrows_file_end);
    TaskSetEnd(CharacterSceneryEnd);
    work->place = identity_matrix;
    work->lists = character_mark_lists;
    work->points = points;
    work->pictures = pictures;
    work->colors = NULL;
    work->place.t.x = 0x2C0000;
    work->place.t.z = 0xFF9F0000;
    work->place.t.y = 0xFFF40000;
    TurnZ(&work->place, 0x1F50);
    TaskSetStep(CharacterSceneryDraw);
}

/*
 * @routine 830B10D4 CharacterSceneryDraw
 * WHAT IT DOES: Draws the piece of scenery.
 * HOW: In the first view.
 * Entry: the task. Exit: nothing.
 */
void CharacterSceneryDraw(Scenery *work) {
    SceneMemory();
    FullModelShow(0, work);
}

/*
 * @routine 830B1104 CharacterSceneryEnd
 * WHAT IT DOES: Gives the files of the piece of scenery back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CharacterSceneryEnd(Scenery *work) {
    work->points = BlockFree(work->points);
    work->pictures = BlockFree(work->pictures);
}
