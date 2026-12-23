/* The screen where the players choose who they ride as: what it shows beside the
 * scene itself. Each player's mark on the rider he points at, the riders, the
 * background and the small signs. */
#include "sbk2.h"
#include "menu.h"

#define PLAYERS_MOST MENU_PLAYERS
#define FAR_BACK -0x700000    /* the places of the back row have this z */
#define FAR_BACK_HEIGHT -0x180000
#define ALPHA_FULL 0xFF
#define LOCKED -1             /* a hidden rider not found yet */
#define NOBODY 99
#define BLINK_STEPS 30
#define FADE 8                /* how much a mark that blinks fades in a step */

enum { CHARACTERS_OPEN = 7, CHARACTER_4 = 4, CHARACTER_6 = 6, CHARACTER_7 = 7, CHARACTER_8 = 8, MODEL_LOCKED = 0xF, MODEL_FIRST = 0x32 };
/* RiderChoice.state, for each player */
enum { PLAYER_CHOOSING = 0, PLAYER_CHOSEN = 1, PLAYER_ASKED = 2, PLAYER_READY = 3, PLAYER_MARKED = 10 };
/* CharacterModel.kind */
enum { MODEL_RIDER = 0, MODEL_SHAPE = 1, MODEL_ABSENT = 2 };
/* CharacterModel.motion */
enum { MOTION_STAND = 0, MOTION_CHOSEN = 1, MOTION_STAYS = 2, MOTION_BACK = 3, MOTION_SHAPE = 0x90 };
enum { VIEW_BACK = 9, VIEW_SPRITES = 8 };
enum { BUTTON_UP = 0x800, BUTTON_DOWN = 0x400, BUTTON_LEFT = 0x200, BUTTON_RIGHT = 0x100, BUTTON_A = 0x8000 };
enum { PLACES = CHOICE_RIDERS, FIRST_BELOW = 4 };       /* 0 to 3 stand above, 4 to 8 below */
enum { TAP_WIDTH = 40, ABOVE_HEIGHT = 92, BELOW_HEIGHT = 102 };

typedef struct Spot {
    s16 x;
    s16 y;
} Spot;

/* the task of the players' marks */
typedef struct PlayerMarks {
    LitSprite sprites[PLAYERS_MOST];
    u8 frames[PLAYERS_MOST];
} PlayerMarks;

/* the task of a mark to try places with */
typedef struct PlaceFinder {
    s16 x;
    s16 y;
    Label numbers;
    Label cross;
    char text[0x14];
} PlaceFinder;

/* the task of the background */
typedef struct Background {
    TileMap map;
    const TileMapFile *file;
} Background;

TASK_FITS(PlayerMarks);
TASK_FITS(CharacterModel);
TASK_FITS(PlaceFinder);
TASK_FITS(Background);

extern s32 pads_held[]; /* the buttons held, for each controller */
extern const ModelLists character_mark_lists; /* the piece of scenery */
extern u8 character_mark_repeats[];   /* how often a rider goes through his motion before the next */
extern Spot character_places[]; /* where the riders stand */
extern Spot character_mark_places[]; /* where their marks are on the screen */
extern u16 character_mark_pictures[];  /* the picture of a mark: 4 for each number of players at one rider, by the turn among them */

/*
 * @routine 830B00C0 CharacterMarksRank
 * WHAT IT DOES: Gives the players who point at the same rider their turns, so that their marks lie beside one another.
 * HOW: For each player the ones at his rider are gathered and put in the order of the turns they had; then they are counted anew from 1.
 * Entry: nothing. Exit: nothing; RiderChoice.same.
 */
void CharacterMarksRank(void) {
    u8 order[PLAYERS_MOST];
    RiderChoice *scene;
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
            if (scene->at[i] == scene->at[j]) {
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
                if (scene->same[first] > scene->same[second]) {
                    order[k] = first;
                    order[j] = second;
                }
            }
        }
        for (j = 0; j < count; j++) {
            scene->same[order[j]] = j + 1;
        }
    }
}

/*
 * @routine 830B0218 CharacterMarkPlace
 * WHAT IT DOES: Puts a player's mark at the rider he points at.
 * HOW: The marks at one rider lie two by two; of three the last lies one lower. The picture shows whose mark it is.
 * Entry: the mark, the player. Exit: nothing; its place and picture.
 */
void CharacterMarkPlace(LitSprite *mark, u8 player) {
    RiderChoice *scene;
    s16 last_x;
    s16 last_y;
    s32 i;
    u8 same;

    scene = SceneMemory();
    last_x = mark->x;
    last_y = mark->y;
    mark->x = character_mark_places[scene->at[player]].x;
    mark->y = character_mark_places[scene->at[player]].y;
    if (scene->same[player] >= 3) {
        mark->x += 0x10;
    }
    if (!(scene->same[player] & 1)) {
        mark->y += 0x10;
    }
    same = 0;
    for (i = 0; i < session->players; i++) {
        if (scene->at[player] == scene->at[i]) {
            same++;
        }
    }
    if (scene->same[player] == 3 && same == 3) {
        mark->y += 0x10;
    }
    if (mark->x != last_x || mark->y != last_y) {
        DrawCut(mark);
    }
    same--;
    mark->frame = character_mark_pictures[same * 4 + scene->same[player]] + player;
}

/*
 * @routine 830B0368 CharacterModelStart
 * WHAT IT DOES: Makes one of the riders to be chosen, at his place in the row.
 * HOW: Of the hidden riders one is not there at all until he is found, and two are a dark shape. Everybody looks to the middle of the screen;
 *   some places and sizes are set right by hand. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with the rider's number. Exit: nothing.
 */
void CharacterModelStart(CharacterModel *work) {
    RiderChoice *scene;
    u16 number;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    number = work->character + MODEL_FIRST;
    work->kind = MODEL_RIDER;
    if (work->character == CHARACTER_6 && scene->open[8] == LOCKED) {
        work->kind = MODEL_ABSENT;
    }
    if (work->character == CHARACTER_7 && scene->open[4] == LOCKED) {
        work->kind = MODEL_SHAPE;
        number = MODEL_LOCKED;
    }
    if (work->character == CHARACTER_8 && scene->open[3] == LOCKED) {
        work->kind = MODEL_SHAPE;
        number = MODEL_LOCKED;
    }
    work->model = ActorMakePlain(number, &scene->camera[0]);
    work->place = identity_matrix;
    work->place.t.x = character_places[work->character].x * 0x10000;
    work->place.t.z = character_places[work->character].y * 0x10000;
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
 * WHAT IT DOES: One step between the making of a rider and his first motion.
 * HOW: Rider 6 clears a mark of the scene.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelFirstFrame(CharacterModel *work) {
    RiderChoice *scene;

    if (!TickLast()) {
        return;
    }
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
    if (TickWhole()) {
        ActorSetPlace(work->model, &work->place);
        if (work->kind != MODEL_ABSENT) {
            ActorPlay(work->model, work->motion);
        }
    }
    if (work->kind != MODEL_ABSENT) {
        ActorDraw(work->model);
    }
    if (TickLast()) {
        TaskSetStep(CharacterModelWait);
    }
}

/*
 * @routine 830B0638 CharacterModelWait
 * WHAT IT DOES: A rider waits to be chosen.
 * HOW: Runs his motion; when a player has chosen him, he goes on to CharacterModelChosen.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelWait(CharacterModel *work) {
    RiderChoice *scene;
    s32 i;
    u8 state;

    scene = SceneMemory();
    if (work->kind != MODEL_ABSENT) {
        ActorSetPlace(work->model, &work->place);
        ActorStep(work->model);
        ActorDraw(work->model);
    }
    if (TickLast() && work->kind == MODEL_RIDER) {
        for (i = 0; i < session->players; i++) {
            if (session->riders[i] == work->character) {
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
 * HOW: The motion he stands in goes on for a number of steps that differs from rider to rider, then come the one for the chosen and the one he
 *   stays in. When no player has him any more he goes back.
 * Entry: the task. Exit: nothing.
 */
void CharacterModelChosen(CharacterModel *work) {
    RiderChoice *scene;
    s32 ended;
    s32 i;
    u16 character;
    u8 state;

    scene = SceneMemory();
    ended = ActorStep(work->model);
    if (!TickLast()) {
        ActorDraw(work->model);
        return;
    }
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
        if (session->riders[i] == work->character) {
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
 * WHAT IT DOES: Names the riders the first player can tap.
 * HOW: A rider and the place of his mark, which is over the upper row and under the lower one. The cursor goes by up and
 *   down to the other row first and then along it, so each rider's next step is found anew in every tick.
 * Entry: the scene. Exit: nothing.
 */
static void CharacterTaps(RiderChoice *scene) {
    TapPlace place;
    s32 middle_x;
    s32 middle_y;
    s32 at;
    s32 i;

    at = scene->at[0];
    ViewMiddle(VIEW_SPRITES, &middle_x, &middle_y);
    for (i = 0; i < PLACES; i++) {
        if (scene->open[i] == LOCKED) {
            continue;
        }
        place.left = middle_x + character_mark_places[i].x - 4;
        place.right = place.left + TAP_WIDTH;
        place.top = middle_y + character_mark_places[i].y;
        place.bottom = place.top + ABOVE_HEIGHT;
        if (i >= FIRST_BELOW) {
            place.bottom = place.top + 0x20;
            place.top = place.bottom - BELOW_HEIGHT;
        }
        place.buttons = BUTTON_A;
        place.row = i;
        place.cursor = at == i ? i : -1;
        place.back = 0;
        if ((at < FIRST_BELOW) != (i < FIRST_BELOW)) {
            place.on = at < FIRST_BELOW ? BUTTON_DOWN : BUTTON_UP;
        } else {
            place.on = i < at ? BUTTON_LEFT : BUTTON_RIGHT;
        }
        if (MachineTapGoes(&place)) {   /* (what was tapped is the choice at once) */
            place.cursor = i;
            if (at != i) {
                at = i;
                scene->at[0] = i;
                scene->same[0] = 0;
            }
        }
        MachineTapPlace(&place);
    }
}

/*
 * @routine 830B0980 CharacterMarksStart
 * WHAT IT DOES: Makes the players' marks.
 * HOW: Loads their pictures and puts each at the rider its player points at. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void CharacterMarksStart(PlayerMarks *work) {
    const SpriteSheet *sheet;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_WINDOW_MARKS);
    for (i = 0; i < session->players; i++) {
        work->sprites[i].sheet = sheet;
        work->sprites[i].bright = ALPHA_FULL;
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
 * HOW: The mark of one who still chooses fades out and in again in BLINK_STEPS steps; that of one in PLAYER_MARKED changes its colours by the
 *   scene's counter; any other stays as it is.
 * Entry: the task. Exit: nothing.
 */
void CharacterMarksUpdate(PlayerMarks *work) {
    RiderChoice *scene;
    s32 i;

    scene = SceneMemory();
    CharacterMarksRank();
    for (i = 0; i < session->players; i++) {
        CharacterMarkPlace(&work->sprites[i], i);
        if (scene->state[i] == PLAYER_MARKED) {
            work->sprites[i].bright = ALPHA_FULL;
            work->frames[i] = 0;
            if (scene->blink[i] & 1) {
                work->sprites[i].palette = 0xFF;
            } else {
                work->sprites[i].palette = 0;
            }
        } else if (scene->state[i] == PLAYER_CHOOSING) {
            work->frames[i] %= BLINK_STEPS;
            work->sprites[i].bright += TickPart(work->frames[i] < BLINK_STEPS / 2 ? -FADE : FADE);
            if (TickLast()) {
                work->frames[i]++;
            }
        } else {
            work->frames[i] = 0;
            work->sprites[i].bright = ALPHA_FULL;
        }
        if (scene->state[i] == PLAYER_ASKED) {
            scene->blink[i] = 0;
            work->sprites[i].palette = 0;
            work->frames[i] = 0;
            work->sprites[i].bright = ALPHA_FULL;
        }
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDrawLit, &work->sprites[i]);
    }
    if (scene->state[0] == PLAYER_CHOOSING) {
        CharacterTaps(scene);
    } else {
        MachineTouchScreen(TOUCH_MENU, 0);      /* nothing to tap while the others choose, but a way back */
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
 * HOW: One dot in each step a button is held.
 * Entry: the task. Exit: nothing.
 */
void PlaceFinderUpdate(PlaceFinder *work) {
    if (pads_held[0] & BUTTON_UP) {
        work->y -= TickPart(1);
    }
    if (pads_held[0] & BUTTON_DOWN) {
        work->y += TickPart(1);
    }
    if (pads_held[0] & BUTTON_RIGHT) {
        work->x += TickPart(1);
    }
    if (pads_held[0] & BUTTON_LEFT) {
        work->x -= TickPart(1);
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
 * HOW: The next step sets it up.
 * Entry: the task. Exit: nothing.
 */
void CharacterBackgroundLoad(Background *work) {
    if (!TickLast()) {
        return;
    }
    work->file = LoadPacked(FILE_CHARACTER_CHOICE_BACKDROP);
    TaskSetEnd(CharacterBackgroundEnd);
    TaskSetStep(CharacterBackgroundSetUp);
}

/*
 * @routine 830B0DD0 CharacterBackgroundSetUp
 * WHAT IT DOES: Sets the background up from its file.
 * HOW: The steps after draw it.
 * Entry: the task. Exit: nothing.
 */
void CharacterBackgroundSetUp(Background *work) {
    if (!TickLast()) {
        return;
    }
    TileMapInit(&work->map, work->file);
    TaskSetStep(CharacterBackgroundDraw);
}

/*
 * @routine 830B0DF8 CharacterBackgroundDraw
 * WHAT IT DOES: Draws the background, over the whole window.
 * HOW: Puts it on the list of its own view.
 * Entry: the task. Exit: nothing.
 */
void CharacterBackgroundDraw(Background *work) {
    DrawAdd(VIEW_BACK, 0, BackdropPictureDraw, &work->map);
}

/*
 * @routine 830B0E24 CharacterReadySignStart
 * WHAT IT DOES: Makes the sign shown while the first player is ready.
 * HOW: It is drawn at once.
 * Entry: the task. Exit: nothing.
 */
void CharacterReadySignStart(Sprite *work) {
    const SpriteSheet *sheet;

    sheet = LoadPacked(FILE_WINDOW_MARKS);
    work->x = -0x2C;
    work->y = -0x14;
    work->frame = 0xD;
    work->sheet = sheet;
    TaskSetEnd(CharacterReadySignEnd);
    TaskRunStep(CharacterReadySignDraw);
}

/*
 * @routine 830B0E94 CharacterReadySignDraw
 * WHAT IT DOES: Draws the sign, and ends when the first player is no longer ready.
 * HOW: Looks at his state in each tick.
 * Entry: the task. Exit: nothing.
 */
void CharacterReadySignDraw(Sprite *work) {
    RiderChoice *scene;

    scene = SceneMemory();
    if (scene->state[0] == PLAYER_READY) {
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDraw, work);
        TapButton(VIEW_SPRITES, work->x, work->y, 88, 40, BUTTON_A);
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
 * HOW: It is drawn at once.
 * Entry: the task. Exit: nothing.
 */
void CharacterAskedSignStart(Sprite *work) {
    const SpriteSheet *sheet;

    sheet = LoadPacked(FILE_WINDOW_MARKS);
    work->x = -0x4C;
    work->y = -8;
    work->frame = 0xC;
    work->sheet = sheet;
    TaskSetEnd(CharacterAskedSignEnd);
    TaskRunStep(CharacterAskedSignDraw);
}

/*
 * @routine 830B0F88 CharacterAskedSignDraw
 * WHAT IT DOES: Draws the sign, and ends when the first player has left that state.
 * HOW: Looks at his state in each tick.
 * Entry: the task. Exit: nothing.
 */
void CharacterAskedSignDraw(Sprite *work) {
    RiderChoice *scene;

    scene = SceneMemory();
    if (scene->state[0] == PLAYER_ASKED) {
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDraw, work);
        TapButton(VIEW_SPRITES, work->x, work->y - 8, 152, 32, BUTTON_A);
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
 * HOW: Loads its two files and puts it at its place, turned a little. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void CharacterSceneryStart(Model *work) {
    if (!TickLast()) {
        return;
    }
    work->shapes = LoadPlain(FILE_CHARACTER_MARKS_SHAPES);
    work->pictures = LoadPlain(FILE_CHARACTER_MARKS_PICTURES);
    TaskSetEnd(CharacterSceneryEnd);
    work->at = identity_matrix;
    work->lists = &character_mark_lists;
    work->paint = NULL;
    work->at.t.x = 0x2C0000;
    work->at.t.z = -0x610000;
    work->at.t.y = -0xC0000;
    TurnZ(&work->at, 0x1F50);
    TaskSetStep(CharacterSceneryDraw);
}

/*
 * @routine 830B10D4 CharacterSceneryDraw
 * WHAT IT DOES: Draws the piece of scenery.
 * HOW: In the first view.
 * Entry: the task. Exit: nothing.
 */
void CharacterSceneryDraw(Model *work) {
    FullModelShow(0, work);
}

/*
 * @routine 830B1104 CharacterSceneryEnd
 * WHAT IT DOES: Gives the files of the piece of scenery back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CharacterSceneryEnd(Model *work) {
    work->shapes = BlockFree(work->shapes);
    work->pictures = BlockFree(work->pictures);
}
