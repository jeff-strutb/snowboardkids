/* The boards of the shooting course: flat pictures that turn to the view, change
 * their picture when a shot hits them for the first time and are counted. */
#include "course_things.h"

typedef struct Boards {
    /* 0x00 */ Mtx *matrices;               /* one for each board */
    /* 0x08 */ TargetBoardPlace *places;    /* state: 0 whole, 1 hit; the picture too */
    /* 0x0C */ const SpriteSheet *sheet;
    /* 0x10 */ const TargetBoardsFile *file;  /* the places as they are loaded, until the boards are set up */
    /* 0x14 */ s16 kind;
    /* 0x16 */ s16 count;
} Boards;
TASK_FITS(Boards);

extern Vtx target_board_corners[];
extern Gfx picture_setup[];      /* set up for flat pictures */

/*
 * @routine 890BB2B0 TargetBoardsLoad
 * WHAT IT DOES: Loads what the boards need.
 * HOW: The sheet of their pictures and the list of the places; the rest is done in the next step.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsLoad(Boards *boards) {
    boards->sheet = CourseThingsLoadSecondSmall();
    boards->file = LoadPacked(FILE_TARGET_BOARDS);
    boards->matrices = NULL;
    boards->places = NULL;
    TaskSetEnd(TargetBoardsEnd);
    TaskSetStep(TargetBoardsSetUp);
}

/*
 * @routine 890BB310 TargetBoardsSetUp
 * WHAT IT DOES: Sets the boards up.
 * HOW: Copies the list of the places, for it is written in, makes a matrix for each and lets the race know the boards.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsSetUp(Boards *boards) {
    Race *race;
    s32 i;

    race = SceneMemory();
    boards->count = boards->file->count;
    boards->places = TaskGetBlock(boards->count * sizeof(TargetBoardPlace));
    boards->matrices = TaskGetBlock(boards->count * sizeof(Mtx));
    for (i = 0; i < boards->count; i++) {
        boards->places[i] = boards->file->places[i];
        boards->places[i].state = 0;
        unturned_place.t = boards->places[i].at;
        MatrixFromXform(&unturned_place, &boards->matrices[i]);
    }
    boards->file = BlockFree(boards->file);
    race->boards = boards;
    TaskSetStep(TargetBoardsRun);
}

/*
 * @routine 890BB428 TargetBoardsRun
 * WHAT IT DOES: Lets the boards block the riders and draws them in the four views.
 * HOW: Each is a post of radius 0x180000 and height 0x300000.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsRun(Boards *boards) {
    s32 i;

    for (i = 0; i < boards->count; i++) {
        TouchHitByPost(&boards->places[i].at, 0x180000, 0x300000);
    }
    for (i = 0; i < VIEWS; i++) {
        DrawAdd(i, 4, TargetBoardsDraw, boards);
    }
}

/*
 * @routine 890BB4B8 TargetBoardsEnd
 * WHAT IT DOES: Ends the boards.
 * HOW: Takes them from the race and gives their memory back.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsEnd(Boards *boards) {
    Race *race;

    race = SceneMemory();
    race->boards = NULL;
    boards->matrices = BlockFree(boards->matrices);
    boards->sheet = BlockFree(boards->sheet);
    boards->file = BlockFree(boards->file);
    boards->places = BlockFree(boards->places);
}

/*
 * @routine 890BB504 TargetBoardsHitTest
 * WHAT IT DOES: Tells whether a shot hits a board, and counts it when it is the first hit.
 * HOW: The middle of a board is 0x180000 above its place. A box is tried before the distance.
 * Entry: the shot's place, its radius. Exit: 0 for no hit, 1 for a board hit for the first time, 2 for one that was hit before.
 */
s32 TargetBoardsHitTest(const Vec3i *at, s32 radius) {
    Race *race;
    Boards *boards;
    Vec3i away;
    s32 reach;
    s32 i;

    race = SceneMemory();
    boards = race->boards;
    if (boards == NULL) {
        return 0;
    }
    reach = radius + 0x140000;
    for (i = 0; i < boards->count; i++) {
        away = *at;
        away.x -= boards->places[i].at.x;
        away.y -= boards->places[i].at.y + 0x180000;
        away.z -= boards->places[i].at.z;
        if (-reach < away.x && away.x < reach && -reach < away.y && away.y < reach && -reach < away.z && away.z < reach) {
            if (LengthOfLine(away.x, away.y, away.z) < reach) {
                if (boards->places[i].state == 0) {
                    boards->places[i].state = 1;
                    race->targets_hit++;
                    VoiceWhenFreeFourth(race->riders);
                    return 1;
                }
                return 2;
            }
        }
    }
    return 0;
}

/*
 * @routine 890BB690 TargetBoardsDraw
 * WHAT IT DOES: Draws the boards that can be seen.
 * HOW: A picture and its palette are loaded only when they differ from the last board's.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsDraw(Boards *boards) {
    FoundPicture picture;
    s32 last;
    s32 i;

    last = -1;
    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    for (i = 0; i < boards->count; i++) {
        if (PlaceTooFar(&boards->places[i].at) == 0) {
            if (last != boards->places[i].state) {
                last = boards->places[i].state;
                SheetFindPicture(boards->sheet, last, &picture);
                gDPLoadTextureBlock_4b(draw_list_end++, picture.image, G_IM_FMT_CI, picture.width, picture.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(draw_list_end++, 0, picture.palette);
            }
            gSPMatrixOf(draw_list_end++, &boards->matrices[i], G_MTX_LOAD, &boards->matrices[i], 0);
            gSPMatrixFacing(draw_list_end++);
            gSPVertex(draw_list_end++, target_board_corners, 4, 0);
            gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
        }
    }
}

/*
 * @routine 890BBA50 TargetBoardsMake
 * WHAT IT DOES: Makes the boards of the shooting course.
 * HOW: Makes their task and leaves it a number nothing here reads.
 * Entry: the number. Exit: nothing.
 */
void TargetBoardsMake(s16 kind) {
    Boards *boards;

    boards = TaskStart(TargetBoardsLoad, 0, 0, 0x32);
    if (boards != NULL) {
        boards->kind = kind;
    }
}
